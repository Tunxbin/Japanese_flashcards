import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:audioplayers/audioplayers.dart";
import "package:hifumi/abstractions/ui/font_sizes.dart";
import "package:hifumi/abstractions/@symbols.dart";
import "package:hifumi/services/app_localizations.dart";
import "package:hifumi/widgets/seasoning/snack_toast.dart";

final AudioPlayer _flashcardAudioPlayer = AudioPlayer();

/// Things one might want to sprinkle on a flashcard.
/// (i.e. {title + text} complex, as in `Kanji` : `新聞` for example)
class CardElement extends StatelessWidget {
  final String title;
  final String text;

  final double fontSize;
  final Color textColor;
  final bool fadeText;

  /// Writing system of [text]
  final Symbols symbols;
  final List<int>? audioBytes;
  final String? audioMimeType;

  const CardElement({
    Key? key,
    required this.title,
    required this.text,
    this.fontSize = 26.0,
    this.textColor = Colors.white,
    this.symbols = Symbols.latin,
    this.fadeText = false,
    this.audioBytes,
    this.audioMimeType,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          title.tr(context),
          style: TextStyle(
            fontSize: FontSizes.nitpick,
            color: textColor.withValues(alpha: .5),
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 4.0),
        Text(
          text,
          style: TextStyle(
            fontSize: fontSize,
            color: textColor.withValues(alpha: fadeText ? .5 : .8),
            fontVariations: (symbols == Symbols.japanese)
                ? [FontVariation('wght', 350.0)]
                : null,
            fontFamily: (symbols == Symbols.japanese) ? "NotoSansJP" : null,
            fontWeight: (symbols == Symbols.japanese)
                ? FontWeight.normal
                : null,
          ),
          textAlign: TextAlign.center,
        ),
        if (audioBytes != null)
          SizedBox(
            height: 32,
            child: IconButton(
              padding: EdgeInsets.zero,
              visualDensity: VisualDensity.compact,
              tooltip: "Play pronunciation".tr(context),
              icon: Icon(
                Icons.volume_up_rounded,
                size: 22,
                color: textColor.withValues(alpha: .8),
              ),
              onPressed: () async {
                try {
                  await _flashcardAudioPlayer.play(
                    BytesSource(
                      Uint8List.fromList(audioBytes!),
                      mimeType: audioMimeType ?? "audio/mpeg",
                    ),
                  );
                } on PlatformException {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackToast.bar(
                        text: "Could not play pronunciation".tr(context),
                      ),
                    );
                  }
                }
              },
            ),
          ),
      ],
    );
  }
}
