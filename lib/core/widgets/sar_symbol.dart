import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Official Saudi Central Bank (SAMA) Saudi Riyal Currency Symbol (Vector SVG).
/// Renders consistently across all Android, iOS, and Web devices.
class SarSymbol extends StatelessWidget {
  final double size;
  final Color? color;

  const SarSymbol({
    super.key,
    this.size = 14,
    this.color,
  });

  static const String svgString = '''
<svg viewBox="0 0 1124.14 1256.39" xmlns="http://www.w3.org/2000/svg">
  <path fill="currentColor" d="M699.62,1113.02h0c-20.06,44.48-33.32,92.75-38.4,143.37l424.51-90.24c20.06-44.47,33.31-92.75,38.4-143.37l-424.51,90.24Z"/>
  <path fill="currentColor" d="M1085.73,895.8c20.06-44.47,33.32-92.75,38.4-143.37l-330.68,70.33v-135.2l292.27-62.11c20.06-44.47,33.32-92.75,38.4-143.37l-330.68,70.27V66.13c-50.67,28.45-95.67,66.32-132.25,110.99v403.35l-132.25,28.11V0c-50.67,28.44-95.67,66.32-132.25,110.99v525.69l-295.91,62.88c-20.06,44.47-33.33,92.75-38.42,143.37l334.33-71.05v170.26l-358.3,76.14c-20.06,44.47-33.32,92.75-38.4,143.37l375.04-79.7c30.53-6.35,56.77-24.4,73.83-49.24l68.78-101.97v-.02c7.14-10.55,11.3-23.27,11.3-36.97v-149.98l132.25-28.11v270.4l424.53-90.28Z"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? DefaultTextStyle.of(context).style.color ?? Theme.of(context).colorScheme.onSurface;
    return SvgPicture.string(
      svgString,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(effectiveColor, BlendMode.srcIn),
    );
  }
}

/// Inline price display combining formatted amount + official Saudi Riyal SVG icon.
class SarPriceText extends StatelessWidget {
  final String amountText;
  final TextStyle? style;
  final double? symbolSize;
  final Color? symbolColor;
  final String? prefix;

  const SarPriceText({
    super.key,
    required this.amountText,
    this.style,
    this.symbolSize,
    this.symbolColor,
    this.prefix,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveStyle = style ?? DefaultTextStyle.of(context).style;
    final resolvedSize = symbolSize ?? ((effectiveStyle.fontSize ?? 14) * 0.92);
    final resolvedColor = symbolColor ?? effectiveStyle.color;

    return Text.rich(
      TextSpan(
        style: effectiveStyle,
        children: [
          if (prefix != null && prefix!.isNotEmpty) TextSpan(text: prefix),
          TextSpan(text: amountText),
          const WidgetSpan(child: SizedBox(width: 4)),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: SarSymbol(size: resolvedSize, color: resolvedColor),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}
