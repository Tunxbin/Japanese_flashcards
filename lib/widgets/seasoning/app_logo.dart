import "package:flutter/material.dart";
import "package:hifumi/abstractions/app_info.dart";

class AppLogo extends StatelessWidget {
  const AppLogo({
    Key? key,
  }) : super(key: key);

  static const double _logoHeight = 160.0;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: SizedBox(
        height: _logoHeight,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.auto_stories_rounded,
                size: 64,
                color: Color(0xFF4D4D4D),
              ),
              const SizedBox(width: 16),
              Text(
                AppInfo.name,
                style: const TextStyle(
                  color: Color(0xFF4D4D4D),
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  fontFamily: "Varela Round",
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
