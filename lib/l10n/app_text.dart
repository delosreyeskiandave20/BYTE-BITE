import 'package:flutter/material.dart';

import 'app_language.dart';

export 'app_language.dart' show tr, LanguageScope, appLanguage, AppLanguage;

/// A [Text] whose words follow the app language (English, Filipino or
/// Cebuano). Use it like `Text`; it can stay `const`.
class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    super.key,
    this.style,
    this.strutStyle,
    this.textAlign,
    this.softWrap,
    this.overflow,
    this.maxLines,
    this.semanticsLabel,
    this.textScaler,
  });

  /// The English text; also the key for its translations.
  final String data;
  final TextStyle? style;
  final StrutStyle? strutStyle;
  final TextAlign? textAlign;
  final bool? softWrap;
  final TextOverflow? overflow;
  final int? maxLines;
  final String? semanticsLabel;
  final TextScaler? textScaler;

  @override
  Widget build(BuildContext context) {
    LanguageScope.watch(context);
    return Text(
      tr(data),
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      softWrap: softWrap,
      overflow: overflow,
      maxLines: maxLines,
      semanticsLabel: semanticsLabel == null ? null : tr(semanticsLabel!),
      textScaler: textScaler,
    );
  }
}
