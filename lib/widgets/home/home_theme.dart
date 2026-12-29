import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// Design tokens and asset helpers for the TechNova Christmas Home Screen.
class HomeDesignTokens {
  HomeDesignTokens._();

  static const Color primaryRed = Color(0xFFE8192C);
  static const Color darkGreen = Color(0xFF0B3B2E);
  static const Color purpleStart = Color(0xFF3B1C9E);
  static const Color purpleEnd = Color(0xFFA23BD6);
  static const Color pageBackground = Color(0xFFFAF7FD);
  static const Color darkText = Color(0xFF101828);
  static const Color mutedText = Color(0xFF667085);
  static const Color goldText = Color(0xFFFFD166);
  static const Color starOrange = Color(0xFFF59E0B);

  static const double maxContentWidth = 430;

  static TextStyle poppins({
    double? fontSize,
    FontWeight? fontWeight,
    Color? color,
    double? height,
    double? letterSpacing,
    FontStyle? fontStyle,
    TextDecoration? decoration,
  }) {
    return GoogleFonts.poppins(
      fontSize: fontSize,
      fontWeight: fontWeight,
      color: color,
      height: height,
      letterSpacing: letterSpacing,
      fontStyle: fontStyle,
      decoration: decoration,
    );
  }
}

/// Renders an asset from `assets/images/` and displays a labelled placeholder
/// if the file is missing, without substituting or cropping other artwork.
class LabelledAssetImage extends StatelessWidget {
  final String assetPath;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Alignment alignment;
  final String? placeholderLabel;
  final bool darkSurface;

  const LabelledAssetImage({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.alignment = Alignment.center,
    this.placeholderLabel,
    this.darkSurface = true,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      errorBuilder: (context, error, stackTrace) {
        final label = placeholderLabel ?? assetPath;
        final fg = darkSurface ? Colors.white : HomeDesignTokens.darkText;
        final bg = darkSurface
            ? Colors.white.withValues(alpha: 0.12)
            : Colors.black.withValues(alpha: 0.06);
        final border = darkSurface
            ? Colors.white.withValues(alpha: 0.35)
            : Colors.black.withValues(alpha: 0.22);

        return Container(
          width: width,
          height: height,
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border, width: 1.2),
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              if (constraints.maxHeight < 48 || constraints.maxWidth < 48) {
                return Center(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      size: 16,
                      color: fg.withValues(alpha: 0.85),
                    ),
                  ),
                );
              }
              return Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.image_not_supported_outlined,
                        size: 20,
                        color: fg.withValues(alpha: 0.85),
                      ),
                      const SizedBox(height: 4),
                      ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: constraints.maxWidth - 8,
                        ),
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: HomeDesignTokens.poppins(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: fg.withValues(alpha: 0.9),
                            height: 1.2,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}
