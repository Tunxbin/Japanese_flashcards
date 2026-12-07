import "dart:async";
import "dart:typed_data";
import "package:flutter/material.dart";
import "package:flutter/services.dart" show PlatformException;
import "package:hifumi/abstractions/abstractions_barrel.dart";
import "package:hifumi/services/services_barrel.dart";
import "package:hifumi/pages/settings/edition_picker.dart";
import "package:hifumi/pages/settings/language_picker.dart";
import "package:hifumi/widgets/seasoning/snack_toast.dart";
import "package:hifumi/pages/settings/side_picker.dart";
import "package:flutter_settings_ui/flutter_settings_ui.dart";
import "package:file_picker/file_picker.dart";
import "package:sqlite3/common.dart" show SqliteException;

/// The settings page.
class Settings extends StatefulWidget {
  final SPInterface st;
  final DSInterface ds;

  const Settings({
    Key? key,
    required this.st,
    required this.ds,
  }) : super(key: key);

  @override
  State<Settings> createState() => _SettingsState();
}

class _SettingsState extends State<Settings> {
  late UserPrefs _settingsFields;
  final Color _activeSwitchColor = LightTheme.blueBorder;
  // Used to preserve state without having to read the language from shared [shared_preferences] when the user stays on this page.
  late DSLanguage _selectedLanguage;
  late CorrectSide _selectedCorrectSide;
  late bool _performance;
  late bool _contrast;
  late bool _darkMode;

  Future<void> _importAnkiPackage() async {
    FilePickerResult? result;
    try {
      result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: const ["apkg"],
        withData: true,
      );
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackToast.bar(text: "Could not read the file".tr(context)),
      );
      return;
    }
    if (!mounted) return;
    if (result == null || result.files.isEmpty) return;

    final Uint8List? bytes = result.files.single.bytes;
    if (bytes == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackToast.bar(text: "Could not read the file".tr(context)),
      );
      return;
    }

    try {
      final imported = await AnkiImporter.importPackageAsync(bytes);
      if (imported.isEmpty) {
        throw const FormatException(
          "No vocabulary cards with Japanese and meaning fields were found.",
        );
      }

      final List<Map<String, dynamic>> saved = widget.st
          .readImportedAnkiLessons();
      final int firstId = widget.ds.nextImportedLessonId;
      for (int i = 0; i < imported.length; i++) {
        final lesson = imported[i];
        final int id = firstId + i;
        saved.add({
          "id": id,
          "title": lesson.title,
          "words": [
            for (
              int wordIndex = 0;
              wordIndex < lesson.words.length;
              wordIndex++
            )
              {
                "id": [id, wordIndex + 1],
                "edition": [1, 2],
                "kanji": lesson.words[wordIndex]["kanji"],
                "kana": lesson.words[wordIndex]["kana"],
                "meaning": {"vi": lesson.words[wordIndex]["meaning"]},
                if (lesson.words[wordIndex]["audio"] != null)
                  "audio": lesson.words[wordIndex]["audio"],
                if (lesson.words[wordIndex]["audioName"] != null)
                  "audioName": lesson.words[wordIndex]["audioName"],
              },
          ],
        });
      }

      final bool stored = await widget.st.writeImportedAnkiLessons(saved);
      if (!stored) {
        throw const FormatException(
          "The imported deck could not be saved in local storage.",
        );
      }
      for (int i = 0; i < imported.length; i++) {
        widget.st.addSelectedLesson(firstId + i);
      }

      if (!mounted) return;
      Navigator.of(context).pushNamedAndRemoveUntil(
        "/",
        (Route<dynamic> _) => false,
      );
    } on FormatException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackToast.bar(
          text:
              "${"Could not import Anki file".tr(context)}: ${error.message.tr(context)}",
        ),
      );
    } on SqliteException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackToast.bar(
          text: "${"Could not import Anki file".tr(context)}: ${error.message}",
        ),
      );
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackToast.bar(text: "Could not import Anki file".tr(context)),
      );
    }
  }

  @override
  void initState() {
    super.initState();
    _settingsFields = widget.st.readUserPrefs();
    _selectedLanguage = _settingsFields.language;
    _selectedCorrectSide = _settingsFields.correctSide;
    _performance = _settingsFields.performance;
    _contrast = _settingsFields.contrast;
    _darkMode = _settingsFields.darkMode;
  }

  /// Since we need two of these (for the front and backside of the cards) I put the code in a helper function.
  /// * Relevant Decoding Flutter : https://www.youtube.com/watch?v=IOyq-eTRhvo
  SettingsSection _flashcardsSettings(BuildContext context, bool front) {
    return SettingsSection(
      title: Text(
        'Flashcards – ${front ? "Front" : "Back"}'.tr(context),
        style: cmonApplyTheFontPlease.copyWith(
          color: LightTheme.blue,
          fontWeight: FontWeight.bold,
        ),
      ),
      tiles: <SettingsTile>[
        SettingsTile.switchTile(
          activeSwitchColor: _activeSwitchColor,
          onToggle: (value) {
            widget.st.writeFlashcardPrefs(
              FlashcardElementType.kanji,
              front,
              value,
            );
            setState(() {
              front
                  ? _settingsFields.cardFrontKanji =
                        !(_settingsFields.cardFrontKanji)
                  : _settingsFields.cardBackKanji =
                        !(_settingsFields.cardBackKanji);
            });
          },
          initialValue: front
              ? _settingsFields.cardFrontKanji
              : _settingsFields.cardBackKanji,
          leading: Text(
            "字",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: LightTheme.textColorDim,
              fontSize: 23,
              fontFamily: "NewTegomin",
            ),
          ),
          title: const Text('Kanji', style: cmonApplyTheFontPlease),
        ),
        SettingsTile.switchTile(
          activeSwitchColor: _activeSwitchColor,
          onToggle: (value) {
            widget.st.writeFlashcardPrefs(
              FlashcardElementType.kana,
              front,
              value,
            );
            setState(() {
              front
                  ? _settingsFields.cardFrontKana =
                        !(_settingsFields.cardFrontKana)
                  : _settingsFields.cardBackKana =
                        !(_settingsFields.cardBackKana);
            });
          },
          initialValue: front
              ? _settingsFields.cardFrontKana
              : _settingsFields.cardBackKana,
          leading: Text(
            "あ",
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: LightTheme.textColorDim,
              fontSize: 23,
              fontFamily: "NotoSerifJP",
            ),
          ),
          title: const Text('Kana', style: cmonApplyTheFontPlease),
        ),
        if (widget.ds.hasRomaji)
          SettingsTile.switchTile(
            activeSwitchColor: _activeSwitchColor,
            onToggle: (value) {
              widget.st.writeFlashcardPrefs(
                FlashcardElementType.romaji,
                front,
                value,
              );
              setState(() {
                front
                    ? _settingsFields.cardFrontRomaji = value
                    : _settingsFields.cardBackRomaji = value;
              });
            },
            initialValue: front
                ? _settingsFields.cardFrontRomaji
                : _settingsFields.cardBackRomaji,
            leading: const Icon(Icons.font_download),
            title: Text('Rōmaji'.tr(context), style: cmonApplyTheFontPlease),
          ),
        if (widget.ds.hasHanViet)
          SettingsTile.switchTile(
            activeSwitchColor: _activeSwitchColor,
            onToggle: (value) {
              widget.st.writeFlashcardPrefs(
                FlashcardElementType.hanViet,
                front,
                value,
              );
              setState(() {
                front
                    ? _settingsFields.cardFrontHanViet = value
                    : _settingsFields.cardBackHanViet = value;
              });
            },
            initialValue: front
                ? _settingsFields.cardFrontHanViet
                : _settingsFields.cardBackHanViet,
            leading: const Icon(Icons.translate),
            title: const Text('Hán Việt', style: cmonApplyTheFontPlease),
          ),
        SettingsTile.switchTile(
          activeSwitchColor: _activeSwitchColor,
          onToggle: (value) {
            widget.st.writeFlashcardPrefs(
              FlashcardElementType.meaning,
              front,
              value,
            );
            setState(() {
              front
                  ? _settingsFields.cardFrontMeaning =
                        !(_settingsFields.cardFrontMeaning)
                  : _settingsFields.cardBackMeaning =
                        !(_settingsFields.cardBackMeaning);
            });
          },
          initialValue: front
              ? _settingsFields.cardFrontMeaning
              : _settingsFields.cardBackMeaning,
          leading: const Icon(Icons.translate),
          title: Text('Meaning'.tr(context), style: cmonApplyTheFontPlease),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Settings".tr(context)),
      ),
      body: SettingsList(
        platform: DevicePlatform.android,
        lightTheme: buildSettingsThemeData(),
        darkTheme: buildSettingsThemeData(),
        sections: [
          SettingsSection(
            title: Text(
              'Common'.tr(context),
              style: cmonApplyTheFontPlease.copyWith(
                color: LightTheme.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
            tiles: <SettingsTile>[
              SettingsTile.navigation(
                leading: const Icon(Icons.language),
                title: Text(
                  'Flashcard language'.tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                value: Text(_selectedLanguage.displayTranslated),
                onPressed: (context) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LanguagePicker(
                        st: widget.st,
                        ds: widget.ds,
                        onDone: () {
                          setState(
                            () {
                              _selectedLanguage = widget.st.readLanguage();
                            },
                          );
                          Navigator.of(context).pop();
                        },
                      ),
                      barrierDismissible: true,
                    ),
                  );
                },
              ),
              SettingsTile.navigation(
                leading: const Icon(Icons.translate),
                title: Text(
                  'Interface language'.tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                value: Text(
                  widget.st.readAppLanguage().display,
                  style: cmonApplyTheFontPlease,
                ),
                onPressed: (context) {
                  showDialog<void>(
                    context: context,
                    builder: (dialogContext) => SimpleDialog(
                      title: Text('Interface language'.tr(dialogContext)),
                      children: [
                        for (final AppLanguage language in AppLanguage.values)
                          SimpleDialogOption(
                            onPressed: () {
                              widget.st.writeAppLanguage(language);
                              appLocale.value = Locale(language.code);
                              Navigator.of(dialogContext).pop();
                            },
                            child: Row(
                              children: [
                                if (widget.st.readAppLanguage() == language)
                                  const Icon(Icons.check, size: 18)
                                else
                                  const SizedBox(width: 18),
                                const SizedBox(width: 10),
                                Text(language.display),
                              ],
                            ),
                          ),
                      ],
                    ),
                  );
                },
              ),
              SettingsTile.switchTile(
                activeSwitchColor: _activeSwitchColor,
                onToggle: (value) {
                  widget.st.writeDarkMode(value);
                  setState(() {
                    _darkMode = value;
                  });
                },
                initialValue: _darkMode,
                leading: const Icon(Icons.dark_mode_outlined),
                title: Text(
                  "Dark mode".tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                description: Text(
                  "Use a dark color scheme throughout the app".tr(context),
                  style: cmonApplyTheFontPlease,
                ),
              ),
              SettingsTile.navigation(
                leading: const Icon(Icons.check_box_rounded),
                title: Text('Side'.tr(context), style: cmonApplyTheFontPlease),
                value: Text(
                  _selectedCorrectSide.display.tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                onPressed: (context) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CorrectSidePicker(
                        st: widget.st,
                        onDone: () {
                          setState(
                            () {
                              _selectedCorrectSide = widget.st
                                  .readCorrectSide();
                            },
                          );
                          Navigator.of(context).pop();
                        },
                      ),
                      barrierDismissible: true,
                    ),
                  );
                },
              ),
              SettingsTile.navigation(
                leading: const Icon(Icons.new_label),
                title: Text(
                  'Edition'.tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                value: Text(
                  "Configure the edition for each book".tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                onPressed: (context) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => EditionPicker(
                        st: widget.st,
                        onDone: () {
                          Navigator.of(context).pushNamedAndRemoveUntil(
                            "/",
                            (Route<dynamic> _) => false,
                          );
                        },
                      ),
                      barrierDismissible: true,
                    ),
                  );
                },
              ),
              SettingsTile.switchTile(
                activeSwitchColor: _activeSwitchColor,
                onToggle: (value) {
                  setState(
                    () {
                      widget.st.writePerformanceMode(value);
                      _performance = value;
                    },
                  );
                },
                initialValue: _performance,
                leading: Transform.scale(
                  scale: 1.2,
                  child: const Icon(Icons.bolt_rounded),
                ),
                title: Text(
                  "Performance mode".tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                description: Text(
                  "Reduce the number of flashcards rendered at once".tr(
                    context,
                  ),
                  style: cmonApplyTheFontPlease,
                ),
              ),
              SettingsTile.switchTile(
                activeSwitchColor: _activeSwitchColor,
                onToggle: (value) {
                  setState(
                    () {
                      widget.st.writeHighContrastMode(value);
                      _contrast = value;
                    },
                  );
                },
                initialValue: _contrast,
                leading: const Icon(Icons.contrast),
                title: Text(
                  "High contrast".tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                description: Text(
                  "Remove lower-contrast flashcard colors".tr(context),
                  style: cmonApplyTheFontPlease,
                ),
              ),
            ],
          ),
          _flashcardsSettings(context, true),
          _flashcardsSettings(context, false),
          SettingsSection(
            title: Text(
              'Data'.tr(context),
              style: cmonApplyTheFontPlease.copyWith(
                color: LightTheme.blue,
                fontWeight: FontWeight.bold,
              ),
            ),
            tiles: <AbstractSettingsTile>[
              SettingsTile(
                leading: const Icon(Icons.library_add),
                title: Text(
                  "Import Anki deck".tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                value: Text(
                  "Add Anki decks as vocabulary lessons".tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                onPressed: (_) => _importAnkiPackage(),
              ),
              SettingsTile(
                leading: const Icon(Icons.cloud_upload_rounded),
                title: Text(
                  "Import".tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                value: Text(
                  "Import your progress from a file".tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                onPressed: (context) async {
                  await widget.st.importFromFile(widget.ds)
                      ? Navigator.of(context).pushNamedAndRemoveUntil(
                          "/",
                          (Route<dynamic> _) => false,
                        )
                      : ScaffoldMessenger.of(context).showSnackBar(
                          SnackToast.bar(
                            text: "Could not read the file".tr(context),
                          ),
                        );
                },
              ),
              SettingsTile(
                leading: const Icon(Icons.cloud_download_rounded),
                title: Text(
                  "Export".tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                value: Text(
                  "Export your progress to a file".tr(context),
                  style: cmonApplyTheFontPlease,
                ),
                onPressed: (context) {
                  widget.st.dumpToJSON();
                },
              ),
              CustomSettingsTile(child: _ResetSettingsTile(st: widget.st)),
              CustomSettingsTile(
                child: SizedBox(height: MediaQuery.of(context).padding.bottom),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Special [SettingsTile] that changes color when tapped, and trigger if a second tap happens soon enough.
class _ResetSettingsTile extends StatefulWidget {
  final SPInterface st;

  const _ResetSettingsTile({
    Key? key,
    required this.st,
  }) : super(key: key);

  @override
  State<_ResetSettingsTile> createState() => _ResetSettingsTileState();
}

class _ResetSettingsTileState extends State<_ResetSettingsTile> {
  late int _pressedHowManyTimes;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _pressedHowManyTimes = 0;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _tapHandler() {
    if (_pressedHowManyTimes == 0) {
      setState(() {
        _pressedHowManyTimes = 1;
      });
      // Timer duration can be changed here
      _timer = Timer(const Duration(seconds: 5), () {
        setState(() {
          _pressedHowManyTimes = 0;
        });
      });
    } else if (_pressedHowManyTimes == 1) {
      _onSecondTap.call();
      setState(() {
        _pressedHowManyTimes = 0;
      });
      _timer?.cancel();
    }
  }

  void _onSecondTap() {
    widget.st.clearData();
    Navigator.of(context).pushNamedAndRemoveUntil(
      "/",
      (Route<dynamic> route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool warn = _pressedHowManyTimes == 1;

    return SettingsTile(
      leading: warn
          ? Text(
              "(；'-' )",
              style: TextStyle(
                color: LightTheme.base.withValues(alpha: .4),
                fontWeight: FontWeight.bold,
                fontSize: FontSizes.big,
              ),
            )
          : Transform.scale(
              scale: 1.3,
              child: const Icon(Icons.rotate_left_rounded),
            ),
      title: warn
          ? Text(
              "Reset ?".tr(context),
              style: cmonApplyTheFontPlease.copyWith(
                color: LightTheme.base,
                fontWeight: FontWeight.bold,
              ),
            )
          : Text("Reset".tr(context), style: cmonApplyTheFontPlease),
      value: warn
          ? Text(
              "This cannot be undone".tr(context),
              style: cmonApplyTheFontPlease.copyWith(
                color: LightTheme.base,
              ),
            )
          : Text(
              "Reset your progress".tr(context),
              style: cmonApplyTheFontPlease,
            ),
      backgroundColor: warn ? LightTheme.redLight : null,
      onPressed: (_) => _tapHandler.call(),
    );
  }
}

SettingsThemeData buildSettingsThemeData() => SettingsThemeData(
  settingsListBackground: LightTheme.base,
  settingsSectionBackground: LightTheme.base,
  tileHighlightColor: LightTheme.baseAccent,
  tileDescriptionTextColor: LightTheme.textColorDimmer,
  settingsTileTextColor: LightTheme.textColorDim,
  titleTextColor: LightTheme.textColor,
  leadingIconsColor: LightTheme.textColorDim,
  dividerColor: LightTheme.baseAccent,
);

const TextStyle cmonApplyTheFontPlease = TextStyle(
  fontFamily: "Varela Round",
);
