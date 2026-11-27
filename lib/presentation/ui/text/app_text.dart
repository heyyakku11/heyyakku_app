import 'package:flutter/material.dart';
import 'package:yakku/presentation/ui/text/app_text_styles.dart';

/// Typed text widgets that apply [AppTextStyles].
class AppText extends StatelessWidget {
  const AppText(
    this.data, {
    super.key,
    required this.style,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
    this.upperCase = false,
  });

  const AppText.displayXl(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.displayXlDefault,
        upperCase = false;

  const AppText.h1(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.h1Default,
        upperCase = false;

  const AppText.cardQuestion(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.cardQuestionDefault,
        upperCase = false;

  const AppText.h2(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.h2Default,
        upperCase = false;

  const AppText.body(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.body,
        upperCase = false;

  const AppText.small(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.small,
        upperCase = false;

  const AppText.label(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.label,
        upperCase = false;

  const AppText.eyebrow(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.eyebrow,
        upperCase = true;

  const AppText.link(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.link,
        upperCase = false;

  const AppText.error(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.error,
        upperCase = false;

  const AppText.monoDigit(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.monoDigit,
        upperCase = false;

  const AppText.sticker(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.sticker,
        upperCase = false;

  const AppText.display(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.h1Default,
        upperCase = false;

  const AppText.displaySmall(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.h1Default,
        upperCase = false;

  const AppText.headline(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.h1Default,
        upperCase = false;

  const AppText.title(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.h2Default,
        upperCase = false;

  const AppText.titleMedium(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.titleMedium,
        upperCase = false;

  const AppText.bodyMedium(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.bodyMedium,
        upperCase = false;

  const AppText.bodyStrong(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.bodyStrong,
        upperCase = false;

  const AppText.caption(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.small,
        upperCase = false;

  const AppText.captionStrong(
    this.data, {
    super.key,
    this.color,
    this.textAlign,
    this.maxLines,
    this.overflow,
    this.softWrap,
  })  : style = AppTextStyles.captionStrong,
        upperCase = false;

  final String data;
  final TextStyle style;
  final Color? color;
  final TextAlign? textAlign;
  final int? maxLines;
  final TextOverflow? overflow;
  final bool? softWrap;
  final bool upperCase;

  @override
  Widget build(BuildContext context) {
    return Text(
      upperCase ? data.toUpperCase() : data,
      textAlign: textAlign,
      maxLines: maxLines,
      overflow: overflow,
      softWrap: softWrap,
      style: color == null ? style : style.copyWith(color: color),
    );
  }
}
