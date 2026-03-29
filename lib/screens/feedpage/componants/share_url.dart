import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../constants/constants.dart';

class LinkText extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color textColor;

  LinkText({
    Key? key,
    required this.text,
    this.fontSize = 14,
    this.textColor = tBlack,
  }) : super(key: key);

  static final RegExp urlRegex = RegExp(
    r'((https?:\/\/)?(www\.)?[a-zA-Z0-9\-]+\.[a-zA-Z]{2,}(\S*)?)',
  );

  List<TextSpan> _buildTextSpans(String text) {
    final spans = <TextSpan>[];
    final matches = urlRegex.allMatches(text);

    int lastIndex = 0;
    for (final match in matches) {
      if (match.start > lastIndex) {
        spans.add(TextSpan(
          text: text.substring(lastIndex, match.start),
          style: GoogleFonts.mavenPro(
            fontSize: fontSize,
            color: textColor,
            fontWeight: FontWeight.w400,
          ),
        ));
      }

      final urlText = text.substring(match.start, match.end);
      spans.add(
        TextSpan(
          text: urlText,
          style: GoogleFonts.mavenPro(
            fontSize: fontSize,
            color: Colors.blue,
            decoration: TextDecoration.underline,
          ),
          recognizer: TapGestureRecognizer()
            ..onTap = () => _launchURL(
              urlText.startsWith('http')
                  ? urlText
                  : "https://$urlText",
            ),
        ),
      );

      lastIndex = match.end;
    }

    if (lastIndex < text.length) {
      spans.add(TextSpan(
        text: text.substring(lastIndex),
        style: GoogleFonts.mavenPro(
          fontSize: fontSize,
          color: textColor,
          fontWeight: FontWeight.w400,
        ),
      ));
    }

    return spans;
  }

  static Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      throw 'Could not launch $url';
    }
  }

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(children: _buildTextSpans(text)),
    );
  }
}
