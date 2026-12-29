import 'package:flutter/material.dart';

// ── Paleta Trazos ────────────────────────────────────────────────────────────
// Tinta, hueso y un único acento: el rojo de la línea del logo. El rojo marca lo
// tuyo (tu territorio, tu carrera, tu siguiente acción); el resto es neutro.
abstract final class AppColors {
  static const background = Color(0xFF0A0A0B);
  static const surface = Color(0xFF151517);
  static const surfaceAlt = Color(0xFF1E1E21);
  static const border = Color(0xFF2C2C30);

  /// Rojo del trazo aclarado lo justo para cumplir AA sobre tinta y con tinta
  /// encima (5,6:1 en ambos casos).
  static const accent = Color(0xFFFF3A35);
  static const onAccent = Color(0xFF0A0A0B);

  /// Rojo exacto del logo. Solo para pintar líneas y rellenos, no para texto.
  static const trazo = Color(0xFFF01820);

  /// Avisos y latón (algo caduca, algo falta). Nunca para acciones.
  static const gold = Color(0xFFE0B56A);
  static const error = Color(0xFFFF9A8F);

  static const textPrimary = Color(0xFFF4EFE6);
  static const textSecondary = Color(0xFFA9A49B);
  static const textDisabled = Color(0xFF7D7972);

  static const gradientAccent = LinearGradient(
    colors: [Color(0xFFFF4B44), Color(0xFFFF3A35)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Colores de zona según propietario
  static const zoneFree = Color(0xFF55524D);
  static const zoneOwned = Color(0xFFFF3A35); // la del usuario
  static const zoneRival = Color(0xFF8F8A80);
  static const zoneClub = Color(0xFFE9E3D8);
  static const zoneExpiring = gold;

  /// Marca de Strava (su guía exige este naranja en el botón de conexión).
  static const strava = Color(0xFFFC4C02);
}

// ── TextStyles ────────────────────────────────────────────────────────────────
// Archivo variable. Titulares y cifras van condensados y muy pesados (eje wdth
// a 62-70); el texto corrido, a ancho normal.
abstract final class AppTextStyles {
  static const family = 'Archivo';

  static TextStyle _base({
    double size = 14,
    FontWeight weight = FontWeight.w400,
    Color color = AppColors.textPrimary,
    double? height,
    double letterSpacing = 0,
    double width = 100,
    bool tabular = false,
  }) =>
      TextStyle(
        fontFamily: family,
        fontSize: size,
        fontWeight: weight,
        fontVariations: [
          FontVariation('wdth', width),
          FontVariation('wght', weight.value.toDouble()),
        ],
        fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  /// Cifra o titular condensado al tamaño que pida la pantalla.
  static TextStyle cifra(
    double size, {
    Color color = AppColors.textPrimary,
    FontWeight weight = FontWeight.w900,
  }) =>
      _base(
        size: size,
        weight: weight,
        color: color,
        height: 0.95,
        width: 62,
        tabular: true,
      );

  static final displayLarge =
      _base(size: 42, weight: FontWeight.w900, height: 0.98, width: 62);
  static final displayMedium =
      _base(size: 32, weight: FontWeight.w900, height: 1.0, width: 64);
  static final headlineLarge =
      _base(size: 26, weight: FontWeight.w800, height: 1.05, width: 66);
  static final headlineMedium =
      _base(size: 21, weight: FontWeight.w800, height: 1.1, width: 70);
  static final titleLarge =
      _base(size: 17, weight: FontWeight.w700, height: 1.25, width: 88);
  static final titleMedium =
      _base(size: 15, weight: FontWeight.w600, height: 1.3);
  static final bodyLarge = _base(size: 16, height: 1.45);
  static final bodyMedium = _base(size: 14.5, height: 1.45);
  static final labelLarge = _base(size: 14, weight: FontWeight.w600);
  static final labelMedium = _base(size: 13, weight: FontWeight.w500);
  static final caption =
      _base(size: 12.5, height: 1.35, color: AppColors.textSecondary);

  static final statNumber = cifra(38);
  static final statLabel = _base(
    size: 12.5,
    weight: FontWeight.w500,
    color: AppColors.textSecondary,
  );
}

/// Forma de los botones: esquinas en chaflán, como los vértices del cerco.
const formaTrazo = BeveledRectangleBorder(
  borderRadius: BorderRadius.all(Radius.circular(9)),
);

// ── ThemeData ─────────────────────────────────────────────────────────────────
ThemeData buildAppTheme() {
  const colorScheme = ColorScheme(
    brightness: Brightness.dark,
    primary: AppColors.accent,
    onPrimary: AppColors.onAccent,
    secondary: AppColors.textPrimary,
    onSecondary: AppColors.background,
    error: AppColors.error,
    onError: AppColors.background,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
    onSurfaceVariant: AppColors.textSecondary,
    outline: AppColors.border,
  );

  final botonTexto = AppTextStyles.titleLarge.copyWith(height: 1.15);
  OutlineInputBorder borde(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(color: c, width: w),
      );

  return ThemeData(
    brightness: Brightness.dark,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: AppColors.background,
    fontFamily: AppTextStyles.family,
    appBarTheme: AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.textPrimary,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleTextStyle: AppTextStyles.headlineLarge,
      iconTheme: const IconThemeData(color: AppColors.textPrimary),
    ),
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: AppColors.onAccent,
        disabledBackgroundColor: AppColors.surfaceAlt,
        disabledForegroundColor: AppColors.textDisabled,
        elevation: 0,
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        minimumSize: const Size.fromHeight(54),
        shape: formaTrazo,
        textStyle: botonTexto,
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textPrimary,
        side: const BorderSide(color: Color(0xFF5A5752), width: 1.2),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        minimumSize: const Size.fromHeight(54),
        shape: formaTrazo,
        textStyle: botonTexto,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: AppColors.accent,
        minimumSize: const Size(48, 48),
        textStyle: AppTextStyles.labelLarge,
      ),
    ),
    iconButtonTheme: IconButtonThemeData(
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surfaceAlt,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      border: borde(const Color(0xFF45433F)),
      enabledBorder: borde(const Color(0xFF45433F)),
      focusedBorder: borde(AppColors.accent, 1.8),
      errorBorder: borde(AppColors.error),
      focusedErrorBorder: borde(AppColors.error, 1.8),
      hintStyle:
          AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
      labelStyle:
          AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
      prefixIconColor: AppColors.textSecondary,
      suffixIconColor: AppColors.textSecondary,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      dragHandleColor: Color(0xFF55524D),
      showDragHandle: true,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: AppColors.surface,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      titleTextStyle: AppTextStyles.headlineLarge,
      contentTextStyle:
          AppTextStyles.bodyMedium.copyWith(color: AppColors.textSecondary),
    ),
    // Los avisos van en hueso sobre tinta: se leen sobre cualquier pantalla y
    // no gastan el rojo.
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: AppColors.textPrimary,
      contentTextStyle: AppTextStyles.labelLarge
          .copyWith(color: AppColors.background, height: 1.35),
      actionTextColor: const Color(0xFFB3121A),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    // Pestañas subrayadas con la línea roja, sin pastillas.
    tabBarTheme: TabBarThemeData(
      indicator: const IndicadorTrazo(),
      indicatorSize: TabBarIndicatorSize.label,
      dividerColor: AppColors.border,
      labelStyle: AppTextStyles.titleLarge,
      unselectedLabelStyle: AppTextStyles.titleLarge,
      labelColor: AppColors.textPrimary,
      unselectedLabelColor: AppColors.textSecondary,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: AppColors.surfaceAlt,
      selectedColor: AppColors.textPrimary,
      labelStyle: AppTextStyles.labelMedium,
      secondaryLabelStyle:
          AppTextStyles.labelMedium.copyWith(color: AppColors.background),
      side: const BorderSide(color: AppColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: AppColors.accent,
      foregroundColor: AppColors.onAccent,
      elevation: 2,
      shape: formaTrazo,
    ),
    listTileTheme: ListTileThemeData(
      iconColor: AppColors.textSecondary,
      titleTextStyle: AppTextStyles.titleMedium,
      subtitleTextStyle: AppTextStyles.caption,
    ),
    switchTheme: SwitchThemeData(
      thumbColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? AppColors.background
              : AppColors.textSecondary),
      trackColor: WidgetStateProperty.resolveWith((s) =>
          s.contains(WidgetState.selected)
              ? AppColors.accent
              : AppColors.surfaceAlt),
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(
      color: AppColors.accent,
      linearTrackColor: AppColors.border,
    ),
    dividerTheme: const DividerThemeData(
      color: AppColors.border,
      thickness: 1,
      space: 1,
    ),
    useMaterial3: true,
  );
}

/// Subrayado de pestaña: línea roja con un nodo en cada extremo.
class IndicadorTrazo extends Decoration {
  const IndicadorTrazo();

  @override
  BoxPainter createBoxPainter([VoidCallback? onChanged]) => _PintorIndicador();
}

class _PintorIndicador extends BoxPainter {
  @override
  void paint(Canvas canvas, Offset offset, ImageConfiguration configuration) {
    final s = configuration.size ?? Size.zero;
    final y = offset.dy + s.height - 4;
    final a = Offset(offset.dx + 3, y), b = Offset(offset.dx + s.width - 3, y);
    final p = Paint()
      ..color = AppColors.trazo
      ..strokeWidth = 3;
    canvas.drawLine(a, b, p);
    canvas.drawCircle(a, 3.5, p);
    canvas.drawCircle(b, 3.5, p);
  }
}
