import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';

/// Finalized HEER Beauty Saloon brand color palette:
/// Soft Luxury + Elegant Contrast.
class HeerColors {
  HeerColors._();

  static const Color warmCream = Color(0xFFFFF7F0);
  static const Color blushPink = Color(0xFFD88C95);
  static const Color dustyRose = Color(0xFFBD6877);
  static const Color dustyRoseHover = Color(0xFFA85564);
  static const Color dustyRosePressed = Color(0xFF924654);

  static const Color elegantGold = Color(0xFFC9913D);
  static const Color elegantGoldHover = Color(0xFFB57F2E);

  static const Color darkMocha = Color(0xFF49352E);
  static const Color mutedBrown = Color(0xFF80665A);
  static const Color softBeige = Color(0xFFE8DCCB);
  static const Color softRoseBorder = Color(0xFFD9B5B8);
  static const Color white = Color(0xFFFFFFFF);

  static const Color destructive = Color(0xFFB3261E);
  static const Color destructiveHover = Color(0xFF941D16);
  static const Color success = Color(0xFF2E7D5B);
  static const Color warning = Color(0xFFD97706);
  static const Color info = Color(0xFF2B6CB0);
}

/// Consistent, high-contrast button styles across mobile and web admin.
class HeerButtons {
  HeerButtons._();

  static ButtonStyle primary({double height = 52, double radius = 14}) {
    return ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, height)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      elevation: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return 0;
        if (states.contains(WidgetState.hovered)) return 3;
        return 1.5;
      }),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return HeerColors.softBeige;
        }
        if (states.contains(WidgetState.pressed)) {
          return HeerColors.dustyRosePressed;
        }
        if (states.contains(WidgetState.hovered)) {
          return HeerColors.dustyRoseHover;
        }
        return HeerColors.dustyRose;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return HeerColors.mutedBrown;
        }
        return HeerColors.white;
      }),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.6,
        ),
      ),
    );
  }

  static ButtonStyle secondary({double height = 50, double radius = 14}) {
    return ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, height)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      elevation: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) return 0;
        if (states.contains(WidgetState.hovered)) return 2.5;
        return 1;
      }),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return HeerColors.softBeige;
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed)) {
          return HeerColors.elegantGoldHover;
        }
        return HeerColors.elegantGold;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return HeerColors.mutedBrown;
        }
        return HeerColors.darkMocha;
      }),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  static ButtonStyle outlined({double height = 50, double radius = 14}) {
    return ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, height)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.hovered)) {
          return HeerColors.softBeige.withValues(alpha: 0.35);
        }
        return HeerColors.white;
      }),
      foregroundColor: const WidgetStatePropertyAll(HeerColors.darkMocha),
      side: const WidgetStatePropertyAll(
        BorderSide(color: HeerColors.darkMocha, width: 1.4),
      ),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  static ButtonStyle destructive({double height = 48, double radius = 12}) {
    return ButtonStyle(
      minimumSize: WidgetStatePropertyAll(Size(0, height)),
      padding: const WidgetStatePropertyAll(
        EdgeInsets.symmetric(horizontal: 18, vertical: 12),
      ),
      shape: WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(radius)),
      ),
      backgroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return HeerColors.softBeige;
        }
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed)) {
          return HeerColors.destructiveHover;
        }
        return HeerColors.destructive;
      }),
      foregroundColor: WidgetStateProperty.resolveWith((states) {
        if (states.contains(WidgetState.disabled)) {
          return HeerColors.mutedBrown;
        }
        return HeerColors.white;
      }),
      textStyle: const WidgetStatePropertyAll(
        TextStyle(
          fontSize: 14.5,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class HeerTheme {
  HeerTheme._();

  static ThemeData get lightTheme {
    final base = ThemeData(useMaterial3: true);
    return base.copyWith(
      scaffoldBackgroundColor: HeerColors.warmCream,
      primaryColor: HeerColors.dustyRose,
      colorScheme: ColorScheme.fromSeed(
        seedColor: HeerColors.dustyRose,
        primary: HeerColors.dustyRose,
        onPrimary: HeerColors.white,
        secondary: HeerColors.elegantGold,
        onSecondary: HeerColors.darkMocha,
        surface: HeerColors.white,
        onSurface: HeerColors.darkMocha,
        error: HeerColors.destructive,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: HeerColors.warmCream,
        foregroundColor: HeerColors.darkMocha,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: HeerColors.darkMocha,
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        iconTheme: IconThemeData(color: HeerColors.darkMocha),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: HeerButtons.primary(),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: HeerButtons.primary(),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: HeerButtons.outlined(),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: HeerColors.dustyRose,
          textStyle: const TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return HeerColors.dustyRose;
            }
            if (states.contains(WidgetState.disabled)) {
              return HeerColors.softBeige;
            }
            return HeerColors.white;
          }),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return HeerColors.white;
            }
            if (states.contains(WidgetState.disabled)) {
              return HeerColors.mutedBrown;
            }
            return HeerColors.darkMocha;
          }),
          iconColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.selected)) {
              return HeerColors.white;
            }
            return HeerColors.darkMocha;
          }),
          side: const WidgetStatePropertyAll(
            BorderSide(color: HeerColors.softRoseBorder, width: 1.2),
          ),
          textStyle: const WidgetStatePropertyAll(
            TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5),
          ),
        ),
      ),
      chipTheme: base.chipTheme.copyWith(
        backgroundColor: HeerColors.white,
        selectedColor: HeerColors.dustyRose,
        disabledColor: HeerColors.softBeige,
        labelStyle: const TextStyle(
          color: HeerColors.darkMocha,
          fontWeight: FontWeight.w600,
        ),
        secondaryLabelStyle: const TextStyle(
          color: HeerColors.white,
          fontWeight: FontWeight.w700,
        ),
        side: const BorderSide(color: HeerColors.softBeige, width: 1.1),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: HeerColors.warmCream,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        titleTextStyle: const TextStyle(
          color: HeerColors.darkMocha,
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
        contentTextStyle: const TextStyle(
          color: HeerColors.darkMocha,
          fontSize: 14,
          height: 1.4,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: HeerColors.white,
        hintStyle: const TextStyle(color: HeerColors.mutedBrown),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HeerColors.softRoseBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HeerColors.softRoseBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HeerColors.dustyRose, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HeerColors.destructive),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: HeerColors.destructive, width: 1.8),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: HeerColors.dustyRose,
        foregroundColor: HeerColors.white,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: HeerColors.white,
        indicatorColor: HeerColors.dustyRose.withValues(alpha: 0.16),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const IconThemeData(color: HeerColors.dustyRose);
          }
          return const IconThemeData(color: HeerColors.mutedBrown);
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return const TextStyle(
              color: HeerColors.dustyRose,
              fontWeight: FontWeight.w700,
              fontSize: 12,
            );
          }
          return const TextStyle(
            color: HeerColors.mutedBrown,
            fontWeight: FontWeight.w500,
            fontSize: 12,
          );
        }),
      ),
    );
  }
}

/// Renders bundled asset images, uploaded base64 data-URI images, or network URLs.
class HeerImage extends StatelessWidget {
  final String source;
  final double? width;
  final double? height;
  final BoxFit fit;
  final AlignmentGeometry alignment;
  final int? cacheWidth;
  final IconData fallbackIcon;
  final double fallbackIconSize;

  const HeerImage(
    this.source, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.cacheWidth,
    this.fallbackIcon = Icons.spa_outlined,
    this.fallbackIconSize = 40,
  });

  static Uint8List? decodeDataUri(String uri) {
    final idx = uri.indexOf('base64,');
    if (idx == -1) return null;
    try {
      return base64Decode(uri.substring(idx + 7));
    } catch (_) {
      return null;
    }
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: HeerColors.softBeige,
      alignment: Alignment.center,
      child: Icon(
        fallbackIcon,
        size: fallbackIconSize,
        color: HeerColors.darkMocha,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = source.trim();
    if (trimmed.isEmpty) return _fallback();

    if (trimmed.startsWith('data:image')) {
      final bytes = decodeDataUri(trimmed);
      if (bytes == null) return _fallback();
      return Image.memory(
        bytes,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        cacheWidth: cacheWidth,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
      return Image.network(
        trimmed,
        width: width,
        height: height,
        fit: fit,
        alignment: alignment,
        cacheWidth: cacheWidth,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    return Image.asset(
      trimmed,
      width: width,
      height: height,
      fit: fit,
      alignment: alignment,
      cacheWidth: cacheWidth,
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }
}

ImageProvider heerImageProvider(String source) {
  final trimmed = source.trim();
  if (trimmed.startsWith('data:image')) {
    final bytes = HeerImage.decodeDataUri(trimmed);
    if (bytes != null) return MemoryImage(bytes);
  }
  if (trimmed.startsWith('http://') || trimmed.startsWith('https://')) {
    return NetworkImage(trimmed);
  }
  return AssetImage(
    trimmed.isEmpty ? 'assets/images/salon_lounge.jpg' : trimmed,
  );
}
