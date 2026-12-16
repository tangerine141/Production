import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum AppStyleId { neon, analog, light, synthwave, mono }

/// Các “design token” ngoài ColorScheme: nền, thẻ, hero, font tiêu đề…
@immutable
class StyleTokens extends ThemeExtension<StyleTokens> {
  final AppStyleId id;
  final String name;
  final String tagline;
  final Brightness brightness;
  final Color primary;
  final Color secondary;
  final Color tertiary;
  final Color text;
  final Color textMuted;
  final Gradient background;
  final Gradient hero;
  final Color onHero;
  final Color card;
  final Color cardHigh;
  final Color cardBorder;
  final List<BoxShadow> cardShadow;
  final double radius;
  final List<Color> levels;
  final String headingFont;
  final double headingLetterSpacing;
  final bool uppercaseLabels;
  final bool glow;

  const StyleTokens({
    required this.id,
    required this.name,
    required this.tagline,
    required this.brightness,
    required this.primary,
    required this.secondary,
    required this.tertiary,
    required this.text,
    required this.textMuted,
    required this.background,
    required this.hero,
    required this.onHero,
    required this.card,
    required this.cardHigh,
    required this.cardBorder,
    required this.cardShadow,
    required this.radius,
    required this.levels,
    required this.headingFont,
    this.headingLetterSpacing = 0,
    this.uppercaseLabels = false,
    this.glow = false,
  });

  Color levelColor(int i) => levels[i % levels.length];

  BoxDecoration cardDecoration({Color? color, Gradient? gradient, Color? border, double? radius}) => BoxDecoration(
    color: gradient == null ? (color ?? card) : null,
    gradient: gradient,
    borderRadius: BorderRadius.circular(radius ?? this.radius),
    border: Border.all(color: border ?? cardBorder, width: 1),
    boxShadow: cardShadow,
  );

  List<BoxShadow> glowOf(Color c, {double blur = 18}) =>
      glow ? [BoxShadow(color: c.withValues(alpha: 0.45), blurRadius: blur, spreadRadius: -2)] : const [];

  String label(String s) => uppercaseLabels ? s.toUpperCase() : s;

  @override
  StyleTokens copyWith() => this;

  @override
  StyleTokens lerp(covariant StyleTokens? other, double t) => t < 0.5 || other == null ? this : other;
}

extension StyleX on BuildContext {
  StyleTokens get style => Theme.of(this).extension<StyleTokens>()!;
}

// ======================================================================
const _studioNeon = StyleTokens(
  id: AppStyleId.neon,
  name: 'Studio Neon',
  tagline: 'Tối, phát sáng như màn hình DAW lúc 2 giờ sáng',
  brightness: Brightness.dark,
  primary: Color(0xFF22D3EE),
  secondary: Color(0xFFE879F9),
  tertiary: Color(0xFFA3E635),
  text: Color(0xFFE6EDF7),
  textMuted: Color(0xFF8B96B0),
  background: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF0B1022), Color(0xFF070912)]),
  hero: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF0891B2), Color(0xFF6D28D9), Color(0xFFC026D3)],
  ),
  onHero: Colors.white,
  card: Color(0xFF111729),
  cardHigh: Color(0xFF1A2238),
  cardBorder: Color(0x3322D3EE),
  cardShadow: [],
  radius: 18,
  levels: [Color(0xFF22D3EE), Color(0xFFFBBF24), Color(0xFFF472B6)],
  headingFont: 'SpaceGrotesk',
  headingLetterSpacing: -0.5,
  glow: true,
);

const _analogWarm = StyleTokens(
  id: AppStyleId.analog,
  name: 'Analog Warm',
  tagline: 'Ấm áp như bàn mixer cổ, băng từ và đèn VU',
  brightness: Brightness.dark,
  primary: Color(0xFFF2A541),
  secondary: Color(0xFF8CC0AE),
  tertiary: Color(0xFFE76F51),
  text: Color(0xFFF3E9DC),
  textMuted: Color(0xFFB4A48F),
  background: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF231A13), Color(0xFF15100C)]),
  hero: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFE9A23B), Color(0xFFC8553D)]),
  onHero: Color(0xFF1E140C),
  card: Color(0xFF2A2019),
  cardHigh: Color(0xFF362A20),
  cardBorder: Color(0xFF44362A),
  cardShadow: [BoxShadow(color: Color(0x66000000), blurRadius: 10, offset: Offset(0, 4))],
  radius: 14,
  levels: [Color(0xFF8CC0AE), Color(0xFFF2A541), Color(0xFFE76F51)],
  headingFont: 'Lora',
);

const _cleanLight = StyleTokens(
  id: AppStyleId.light,
  name: 'Clean Light',
  tagline: 'Sáng, tối giản, dễ đọc — như một ứng dụng học hiện đại',
  brightness: Brightness.light,
  primary: Color(0xFF4F46E5),
  secondary: Color(0xFF0EA5E9),
  tertiary: Color(0xFFF59E0B),
  text: Color(0xFF111827),
  textMuted: Color(0xFF6B7280),
  background: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFF5F3FF), Color(0xFFF8FAFC)]),
  hero: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF6366F1), Color(0xFF8B5CF6), Color(0xFFEC4899)],
  ),
  onHero: Colors.white,
  card: Colors.white,
  cardHigh: Color(0xFFF1F3F9),
  cardBorder: Color(0xFFE8E8F0),
  cardShadow: [BoxShadow(color: Color(0x14312E81), blurRadius: 20, offset: Offset(0, 6))],
  radius: 22,
  levels: [Color(0xFF10B981), Color(0xFFF59E0B), Color(0xFFEF4444)],
  headingFont: 'BeVietnamPro',
  headingLetterSpacing: -0.6,
);

const _synthwave = StyleTokens(
  id: AppStyleId.synthwave,
  name: 'Synthwave',
  tagline: 'Hoàng hôn retro thập niên 80, hồng – tím – xanh điện',
  brightness: Brightness.dark,
  primary: Color(0xFFFF3CAC),
  secondary: Color(0xFF2BD2FF),
  tertiary: Color(0xFFFFB86C),
  text: Color(0xFFFBEAFF),
  textMuted: Color(0xFFB79AD0),
  background: LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF2A0B45), Color(0xFF1A0730), Color(0xFF0D0420)],
  ),
  hero: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFF3CAC), Color(0xFF784BA0), Color(0xFF2B86C5)],
  ),
  onHero: Colors.white,
  card: Color(0xCC2A1147),
  cardHigh: Color(0xFF3A1760),
  cardBorder: Color(0x55FF3CAC),
  cardShadow: [],
  radius: 16,
  levels: [Color(0xFF2BD2FF), Color(0xFFFFB86C), Color(0xFFFF3CAC)],
  headingFont: 'ChakraPetch',
  uppercaseLabels: true,
  glow: true,
);

const _monoPro = StyleTokens(
  id: AppStyleId.mono,
  name: 'Mono Pro',
  tagline: 'Đen – trắng – xanh chanh, sắc nét như phần cứng chuyên nghiệp',
  brightness: Brightness.dark,
  primary: Color(0xFFC6F432),
  secondary: Color(0xFFF5F5F5),
  tertiary: Color(0xFFFF8A3D),
  text: Color(0xFFF2F2F2),
  textMuted: Color(0xFF8A8A8A),
  background: LinearGradient(colors: [Color(0xFF0A0A0A), Color(0xFF0A0A0A)]),
  hero: LinearGradient(colors: [Color(0xFFC6F432), Color(0xFFB4E21F)]),
  onHero: Color(0xFF0A0A0A),
  card: Color(0xFF141414),
  cardHigh: Color(0xFF1E1E1E),
  cardBorder: Color(0xFF2B2B2B),
  cardShadow: [],
  radius: 6,
  levels: [Color(0xFFC6F432), Color(0xFFFF8A3D), Color(0xFFFF4D6D)],
  headingFont: 'JetBrainsMono',
  headingLetterSpacing: -0.8,
  uppercaseLabels: true,
);

const Map<AppStyleId, StyleTokens> appStyles = {
  AppStyleId.neon: _studioNeon,
  AppStyleId.analog: _analogWarm,
  AppStyleId.light: _cleanLight,
  AppStyleId.synthwave: _synthwave,
  AppStyleId.mono: _monoPro,
};

ThemeData buildTheme(StyleTokens t) {
  final dark = t.brightness == Brightness.dark;
  final base = ColorScheme.fromSeed(seedColor: t.primary, brightness: t.brightness);
  final scheme = base.copyWith(
    primary: t.primary,
    onPrimary: _on(t.primary),
    secondary: t.secondary,
    onSecondary: _on(t.secondary),
    tertiary: t.tertiary,
    onTertiary: _on(t.tertiary),
    surface: t.card,
    onSurface: t.text,
    onSurfaceVariant: t.textMuted,
    surfaceContainerLowest: t.card,
    surfaceContainerLow: t.card,
    surfaceContainer: t.card,
    surfaceContainerHigh: t.cardHigh,
    surfaceContainerHighest: Color.lerp(t.cardHigh, t.text, dark ? 0.06 : 0.05),
    outline: t.textMuted.withValues(alpha: 0.6),
    outlineVariant: t.cardBorder,
    primaryContainer: Color.lerp(t.card, t.primary, dark ? 0.28 : 0.14),
    onPrimaryContainer: dark ? t.text : Color.lerp(t.primary, Colors.black, 0.4),
    secondaryContainer: Color.lerp(t.card, t.secondary, dark ? 0.25 : 0.14),
    onSecondaryContainer: t.text,
    tertiaryContainer: Color.lerp(t.card, t.tertiary, dark ? 0.25 : 0.16),
    onTertiaryContainer: t.text,
  );

  TextStyle h(double size, FontWeight w) => TextStyle(
    fontFamily: t.headingFont,
    fontSize: size,
    fontWeight: w,
    letterSpacing: t.headingLetterSpacing,
    color: t.text,
    height: 1.2,
  );
  final textTheme = ThemeData(brightness: t.brightness).textTheme
      .apply(fontFamily: 'BeVietnamPro', bodyColor: t.text, displayColor: t.text);
  final tt = textTheme.copyWith(
    displaySmall: h(34, FontWeight.w700),
    headlineLarge: h(30, FontWeight.w700),
    headlineMedium: h(26, FontWeight.w700),
    headlineSmall: h(22, FontWeight.w700),
    titleLarge: h(19, FontWeight.w700),
    titleMedium: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
    labelLarge: textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w600, letterSpacing: t.uppercaseLabels ? 0.8 : 0.1),
  );

  final shape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(t.radius));
  final btnShape = RoundedRectangleBorder(borderRadius: BorderRadius.circular(t.radius < 10 ? t.radius : 100));
  return ThemeData(
    useMaterial3: true,
    brightness: t.brightness,
    colorScheme: scheme,
    fontFamily: 'BeVietnamPro',
    textTheme: tt,
    scaffoldBackgroundColor: Colors.transparent,
    extensions: [t],
    cardTheme: CardThemeData(
      color: t.card,
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 6),
      shape: shape.copyWith(side: BorderSide(color: t.cardBorder)),
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      foregroundColor: t.text,
      elevation: 0,
      scrolledUnderElevation: 0,
      titleTextStyle: h(20, FontWeight.w700),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        shape: btnShape,
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
        textStyle: const TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w700),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        shape: btnShape,
        side: BorderSide(color: t.cardBorder, width: 1.4),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: t.cardHigh,
      side: BorderSide(color: t.cardBorder),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(t.radius < 10 ? 4 : 100)),
      labelStyle: TextStyle(color: t.text, fontFamily: 'BeVietnamPro', fontSize: 13),
    ),
    sliderTheme: SliderThemeData(activeTrackColor: t.primary, thumbColor: t.primary, inactiveTrackColor: t.cardHigh, trackHeight: 4),
    tabBarTheme: TabBarThemeData(
      labelColor: t.primary,
      unselectedLabelColor: t.textMuted,
      indicatorColor: t.primary,
      dividerColor: t.cardBorder,
      labelStyle: const TextStyle(fontFamily: 'BeVietnamPro', fontWeight: FontWeight.w700, fontSize: 13),
    ),
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Color.lerp(t.card, Colors.black, dark ? 0.25 : 0),
      indicatorColor: t.primary.withValues(alpha: 0.2),
      surfaceTintColor: Colors.transparent,
      labelTextStyle: WidgetStatePropertyAll(
        TextStyle(fontFamily: 'BeVietnamPro', fontSize: 12, color: t.text, fontWeight: FontWeight.w600),
      ),
      iconTheme: WidgetStateProperty.resolveWith((s) => IconThemeData(color: s.contains(WidgetState.selected) ? t.primary : t.textMuted)),
    ),
    navigationRailTheme: NavigationRailThemeData(
      backgroundColor: Color.lerp(t.card, Colors.black, dark ? 0.25 : 0),
      indicatorColor: t.primary.withValues(alpha: 0.2),
      selectedIconTheme: IconThemeData(color: t.primary),
      unselectedIconTheme: IconThemeData(color: t.textMuted),
    ),
    dividerTheme: DividerThemeData(color: t.cardBorder),
    progressIndicatorTheme: ProgressIndicatorThemeData(color: t.primary, linearTrackColor: t.cardHigh),
    segmentedButtonTheme: SegmentedButtonThemeData(
      style: SegmentedButton.styleFrom(
        selectedBackgroundColor: t.primary.withValues(alpha: 0.22),
        selectedForegroundColor: t.primary,
        side: BorderSide(color: t.cardBorder),
      ),
    ),
    dialogTheme: DialogThemeData(backgroundColor: t.cardHigh),
    searchBarTheme: SearchBarThemeData(
      backgroundColor: WidgetStatePropertyAll(t.card),
      elevation: const WidgetStatePropertyAll(0),
      side: WidgetStatePropertyAll(BorderSide(color: t.cardBorder)),
      shape: WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.circular(t.radius < 10 ? t.radius : 100))),
    ),
  );
}

Color _on(Color c) => c.computeLuminance() > 0.45 ? const Color(0xFF0A0A0A) : Colors.white;

/// Lưu và phát thông báo khi đổi style.
class StyleController extends ChangeNotifier {
  StyleController._();
  static final StyleController instance = StyleController._();

  AppStyleId _id = AppStyleId.neon;
  AppStyleId get id => _id;
  StyleTokens get tokens => appStyles[_id]!;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('style');
    // Cho phép xem trước qua URL (bản web): ?style=analog
    final fromUrl = kIsWeb ? Uri.base.queryParameters['style'] : null;
    final name = fromUrl ?? saved;
    _id = AppStyleId.values.firstWhere((e) => e.name == name, orElse: () => AppStyleId.neon);
  }

  Future<void> set(AppStyleId id) async {
    _id = id;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('style', id.name);
  }
}
