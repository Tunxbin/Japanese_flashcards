import argparse
from html.parser import HTMLParser
import json
from pathlib import Path
import re
import sqlite3
import tempfile
import zipfile


_FIELD_NAMES = {
    "index": "Bài và STT",
    "lesson": "Bài",
    "kana": "Từ vựng (Kana)",
    "kanji": "Từ vựng (Hán tự)",
    "han_viet": "Hán Việt",
    "vietnamese": "Nghĩa",
}

_MISSING_MEANING_OVERRIDES = {
    "Bài 06 - 03": "hút (thuốc)",
    "Bài 06 - 27": "sữa",
}


class _TextExtractor(HTMLParser):
    _BREAK_TAGS = {"br", "div", "li", "p"}

    def __init__(self):
        super().__init__(convert_charrefs=True)
        self.parts = []

    def handle_starttag(self, tag, attrs):
        if tag in self._BREAK_TAGS:
            self.parts.append("\n")

    def handle_endtag(self, tag):
        if tag in self._BREAK_TAGS:
            self.parts.append("\n")

    def handle_data(self, data):
        self.parts.append(data)


def _plain_text(value):
    parser = _TextExtractor()
    parser.feed(value or "")
    lines = (
        re.sub(r"\s+", " ", line).strip()
        for line in "".join(parser.parts).replace("\xa0", " ").splitlines()
    )
    return "\n".join(line for line in lines if line)


def _read_model_fields(connection):
    models_json = connection.execute("SELECT models FROM col").fetchone()[0]
    models = json.loads(models_json)
    if len(models) != 1:
        raise ValueError(f"Expected one Anki note type, found {len(models)}.")
    model_id, model = next(iter(models.items()))
    return int(model_id), {field["name"]: index for index, field in enumerate(model["flds"])}


def _convert(input_path, output_path):
    lessons = {number: [] for number in range(1, 51)}
    seen_ids = set()

    with zipfile.ZipFile(input_path) as package:
        database_name = "collection.anki21" if "collection.anki21" in package.namelist() else "collection.anki2"
        with tempfile.TemporaryDirectory() as temp_dir:
            database_path = Path(temp_dir) / "collection.sqlite"
            database_path.write_bytes(package.read(database_name))
            connection = sqlite3.connect(database_path)
            try:
                model_id, field_indexes = _read_model_fields(connection)
                missing_fields = set(_FIELD_NAMES.values()) - set(field_indexes)
                if missing_fields:
                    raise ValueError(f"APKG is missing required fields: {sorted(missing_fields)}")

                notes = connection.execute(
                    "SELECT mid, flds FROM notes ORDER BY id"
                ).fetchall()
            finally:
                connection.close()

    for note_model_id, field_data in notes:
        if note_model_id != model_id:
            raise ValueError(f"Unexpected Anki note type: {note_model_id}")

        fields = [_plain_text(value) for value in field_data.split("\x1f")]
        if len(fields) != len(field_indexes):
            raise ValueError("Anki note field count does not match its note type.")
        values = {name: fields[index] for name, index in field_indexes.items()}

        index_label = values[_FIELD_NAMES["index"]]
        index_match = re.fullmatch(r"Bài\s*(\d{1,2})\s*[-–—]\s*(\d{1,3})", index_label)
        lesson_match = re.fullmatch(r"Bài\s*(\d{1,2})", values[_FIELD_NAMES["lesson"]])
        if not index_match or not lesson_match:
            raise ValueError(f"Cannot parse lesson and word number from {index_label!r}.")

        lesson_number, word_number = map(int, index_match.groups())
        if lesson_number != int(lesson_match.group(1)) or lesson_number not in lessons:
            raise ValueError(f"Inconsistent or unsupported lesson in {index_label!r}.")
        word_id = (lesson_number, word_number)
        if word_id in seen_ids:
            raise ValueError(f"Duplicate word ID: {index_label}")
        seen_ids.add(word_id)

        kana = values[_FIELD_NAMES["kana"]]
        if not kana:
            raise ValueError(f"Missing kana for {index_label}.")

        meaning = values[_FIELD_NAMES["vietnamese"]]
        if not meaning:
            meaning = _MISSING_MEANING_OVERRIDES.get(index_label, "")
        if not meaning:
            raise ValueError(f"Missing Vietnamese meaning for {index_label}.")

        lessons[lesson_number].append(
            {
                "id": [lesson_number, word_number],
                "edition": [1, 2],
                "kanji": values[_FIELD_NAMES["kanji"]] or None,
                "kana": kana,
                "romaji": None,
                "hanViet": values[_FIELD_NAMES["han_viet"]] or None,
                "meaning": {"vi": meaning},
            }
        )

    if len(seen_ids) != len(notes):
        raise ValueError("Some APKG notes were not converted.")
    if any(not words for words in lessons.values()):
        raise ValueError("The APKG must contain vocabulary for all 50 lessons.")

    dataset = {
        "languages": {"vi": "Tiếng Việt"},
        "lessons": [
            {"id": number, "key": f"lesson-{number:02d}"}
            for number in lessons
        ],
    }
    for lesson_number, words in lessons.items():
        words.sort(key=lambda word: word["id"][1])
        dataset[f"lesson-{lesson_number:02d}"] = words

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(
        json.dumps(dataset, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"Converted {len(seen_ids)} cards across {len(lessons)} lessons to {output_path}.")


def _convert_grammar(input_path, output_path):
    required_fields = {"nguPhap", "phanLoai", "viDu"}

    with zipfile.ZipFile(input_path) as package:
        database_name = "collection.anki21" if "collection.anki21" in package.namelist() else "collection.anki2"
        with tempfile.TemporaryDirectory() as temp_dir:
            database_path = Path(temp_dir) / "collection.sqlite"
            database_path.write_bytes(package.read(database_name))
            connection = sqlite3.connect(database_path)
            try:
                model_id, field_indexes = _read_model_fields(connection)
                missing_fields = required_fields - set(field_indexes)
                if missing_fields:
                    raise ValueError(f"Grammar APKG is missing required fields: {sorted(missing_fields)}")
                notes = connection.execute("SELECT mid, flds FROM notes ORDER BY id").fetchall()
            finally:
                connection.close()

    entries = []
    for note_model_id, field_data in notes:
        if note_model_id != model_id:
            raise ValueError(f"Unexpected grammar note type: {note_model_id}")

        fields = [_plain_text(value) for value in field_data.split("\x1f")]
        if len(fields) != len(field_indexes):
            raise ValueError("Grammar note field count does not match its note type.")
        values = {name: fields[index] for name, index in field_indexes.items()}

        if all(values[field].strip().casefold() == field.casefold() for field in required_fields):
            continue

        pattern = values["nguPhap"].strip()
        examples = values["viDu"].strip()
        if not pattern or not examples:
            raise ValueError(f"Grammar entry {len(entries) + 1} is missing its pattern or examples.")

        entries.append(
            {
                "id": len(entries) + 1,
                "pattern": pattern,
                "category": values["phanLoai"].strip(),
                "examples": examples,
            }
        )

    if not entries:
        raise ValueError("The grammar APKG contains no grammar entries.")

    output_path.parent.mkdir(parents=True, exist_ok=True)
    output_path.write_text(
        json.dumps({"entries": entries}, ensure_ascii=False, indent=2) + "\n",
        encoding="utf-8",
    )
    print(f"Converted {len(entries)} grammar entries to {output_path}.")


def main():
    project_dir = Path(__file__).resolve().parent.parent
    parser = argparse.ArgumentParser(description="Convert the project's Anki vocabulary deck to the app dataset format.")
    parser.add_argument(
        "--input",
        type=Path,
        default=project_dir / "T_vng_Minna_no_Nihongo_Trn_b_50_bi.apkg",
    )
    parser.add_argument(
        "--output",
        type=Path,
        default=project_dir / "assets" / "anki" / "minna-no-ds.json",
    )
    parser.add_argument(
        "--grammar-input",
        type=Path,
        help="Also convert a grammar APKG with nguPhap, phanLoai, and viDu fields.",
    )
    parser.add_argument(
        "--grammar-output",
        type=Path,
        default=project_dir / "assets" / "anki" / "grammar.json",
    )
    args = parser.parse_args()
    _convert(args.input, args.output)
    if args.grammar_input is not None:
        _convert_grammar(args.grammar_input, args.grammar_output)


if __name__ == "__main__":
    main()
