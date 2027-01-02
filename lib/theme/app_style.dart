import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/lang.dart';

enum AppStyleId { light, paper, mint, pastel, swiss }

/// Các “design token” ngoài ColorScheme: nền, thẻ, hero, font tiêu đề…
@immutable
class StyleTokens extends ThemeExtension<StyleTokens> {
  final AppStyleId id;
  final String name;
  final String _tagline;
  String get tagline => tr(_tagline);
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
    required this._tagline,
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

  /// Nền đặc nằm dưới các màu trong suốt, để bóng đổ không hắt qua làm thẻ bị sẫm.
  Color get solid => brightness == Brightness.light ? Colors.white : const Color(0xFF241836);

  Gradient _flat(Gradient g) => g is LinearGradient
      ? LinearGradient(begin: g.begin, end: g.end, stops: g.stops, colors: [for (final c in g.colors) Color.alphaBlend(c, solid)])
      : g;

  /// Màu dùng cho chữ: tự đậm lên (nền sáng) hoặc nhạt đi (nền tối) tới khi đọc rõ.
  Color ink(Color c) {
    final light = brightness == Brightness.light;
    final bg = solid.computeLuminance();
    var out = c;
    for (var i = 1; i <= 12; i++) {
      final l = out.computeLuminance();
      final ratio = light ? (bg + 0.05) / (l + 0.05) : (l + 0.05) / (bg + 0.05);
      if (ratio >= 5.5) break;
      out = Color.lerp(c, light ? Colors.black : Colors.white, i * 0.06)!;
    }
    return out;
  }

  BoxDecoration cardDecoration({Color? color, Gradient? gradient, Color? border, double? radius}) => BoxDecoration(
    color: gradient == null ? Color.alphaBlend(color ?? card, solid) : null,
    gradient: gradient == null ? null : _flat(gradient),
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
// Năm phong cách nền sáng.
const _cleanLight = StyleTokens(
  id: AppStyleId.light,
  name: 'Clean Light',
  tagline: 'Trắng, tối giản, điểm nhấn tím – hồng hiện đại',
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

const _paperWarm = StyleTokens(
  id: AppStyleId.paper,
  name: 'Paper Warm',
  tagline: 'Giấy kem, chữ có chân, màu đất nung — như một cuốn sổ tay âm nhạc',
  brightness: Brightness.light,
  primary: Color(0xFFC2410C),
  secondary: Color(0xFF4D7C0F),
  tertiary: Color(0xFFB45309),
  text: Color(0xFF292018),
  textMuted: Color(0xFF7C6F62),
  background: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFFBF6EE), Color(0xFFF6EFE3)]),
  hero: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFFD9622B), Color(0xFFB7410E)]),
  onHero: Color(0xFFFFF8EF),
  card: Color(0xFFFFFCF7),
  cardHigh: Color(0xFFF3EADC),
  cardBorder: Color(0xFFE6D9C6),
  cardShadow: [BoxShadow(color: Color(0x1A7C4A1E), blurRadius: 12, offset: Offset(0, 4))],
  radius: 12,
  levels: [Color(0xFF4D7C0F), Color(0xFFD97706), Color(0xFFB91C1C)],
  headingFont: 'Lora',
);

const _freshMint = StyleTokens(
  id: AppStyleId.mint,
  name: 'Fresh Mint',
  tagline: 'Xanh bạc hà tươi, thẻ nổi khối vui nhộn — học như chơi game',
  brightness: Brightness.light,
  primary: Color(0xFF0E9F6E),
  secondary: Color(0xFF3B82F6),
  tertiary: Color(0xFFF59E0B),
  text: Color(0xFF1F2937),
  textMuted: Color(0xFF6B7280),
  background: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFFECFDF5), Color(0xFFF7FEFB)]),
  hero: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF10B981), Color(0xFF059669)]),
  onHero: Colors.white,
  card: Colors.white,
  cardHigh: Color(0xFFF0FDF7),
  cardBorder: Color(0xFFD5EFE4),
  // Bóng đặc lệch xuống tạo cảm giác “nút bấm nổi khối”.
  cardShadow: [BoxShadow(color: Color(0xFFCDE9DC), offset: Offset(0, 4))],
  radius: 20,
  levels: [Color(0xFF10B981), Color(0xFF3B82F6), Color(0xFFA855F7)],
  headingFont: 'BeVietnamPro',
  headingLetterSpacing: -0.4,
);

const _pastelPop = StyleTokens(
  id: AppStyleId.pastel,
  name: 'Pastel Pop',
  tagline: 'Hồng – tím – đào pastel, thẻ kính mờ mềm mại và sáng tạo',
  brightness: Brightness.light,
  primary: Color(0xFFC81866),
  secondary: Color(0xFF7C3AED),
  tertiary: Color(0xFFF97316),
  text: Color(0xFF2A1B3D),
  textMuted: Color(0xFF584870),
  background: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFF1F6), Color(0xFFF5F0FF), Color(0xFFFFF6EC)],
  ),
  hero: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFDE3F86), Color(0xFF8450EC), Color(0xFFE5712F)],
  ),
  onHero: Colors.white,
  card: Color(0xD9FFFFFF),
  cardHigh: Color(0xFFF7EEFC),
  cardBorder: Color(0xFFF1DDF0),
  cardShadow: [BoxShadow(color: Color(0x1FA16BFE), blurRadius: 24, offset: Offset(0, 8))],
  radius: 24,
  levels: [Color(0xFF6D28D9), Color(0xFFB4530A), Color(0xFFBE125E)],
  headingFont: 'SpaceGrotesk',
  headingLetterSpacing: -0.6,
);

/// Pastel Pop phiên bản tối: nền tím mận đêm, thẻ kính mờ, điểm nhấn hồng neon.
const _pastelNight = StyleTokens(
  id: AppStyleId.pastel,
  name: 'Pastel Pop',
  tagline: 'Phiên bản tối: tím mận đêm, điểm nhấn hồng – đào phát sáng',
  brightness: Brightness.dark,
  primary: Color(0xFFFF5CA8),
  secondary: Color(0xFFA78BFA),
  tertiary: Color(0xFFFFA26B),
  text: Color(0xFFF6EEFF),
  textMuted: Color(0xFFB4A7CB),
  background: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF1C1029), Color(0xFF150F2A), Color(0xFF221223)],
  ),
  hero: LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFE9468F), Color(0xFF8B5CF6), Color(0xFFF0855A)],
  ),
  onHero: Colors.white,
  card: Color(0xCC2A1D3E),
  cardHigh: Color(0xFF34254B),
  cardBorder: Color(0xFF433160),
  cardShadow: [BoxShadow(color: Color(0x59000000), blurRadius: 24, offset: Offset(0, 8))],
  radius: 24,
  levels: [Color(0xFFA78BFA), Color(0xFFFFA26B), Color(0xFFFF5CA8)],
  headingFont: 'SpaceGrotesk',
  headingLetterSpacing: -0.6,
  glow: true,
);

/// Các style có phiên bản tối.
const Map<AppStyleId, StyleTokens> darkStyles = {AppStyleId.pastel: _pastelNight};

const _swissMono = StyleTokens(
  id: AppStyleId.swiss,
  name: 'Swiss Editorial',
  tagline: 'Trắng – đen – đỏ, góc vuông, chữ mono — tối giản kiểu tạp chí',
  brightness: Brightness.light,
  primary: Color(0xFFE5251C),
  secondary: Color(0xFF111111),
  tertiary: Color(0xFF1D4ED8),
  text: Color(0xFF111111),
  textMuted: Color(0xFF6E6E6E),
  background: LinearGradient(colors: [Color(0xFFF4F4F1), Color(0xFFF4F4F1)]),
  hero: LinearGradient(colors: [Color(0xFF111111), Color(0xFF111111)]),
  onHero: Colors.white,
  card: Colors.white,
  cardHigh: Color(0xFFEDEDEA),
  cardBorder: Color(0xFF111111),
  cardShadow: [],
  radius: 4,
  levels: [Color(0xFF111111), Color(0xFF1D4ED8), Color(0xFFE5251C)],
  headingFont: 'JetBrainsMono',
  headingLetterSpacing: -0.8,
  uppercaseLabels: true,
);

const Map<AppStyleId, StyleTokens> appStyles = {
  AppStyleId.light: _cleanLight,
  AppStyleId.paper: _paperWarm,
  AppStyleId.mint: _freshMint,
  AppStyleId.pastel: _pastelPop,
  AppStyleId.swiss: _swissMono,
};

/// Icon giờ/pin màu tối trên nền sáng và ngược lại.
SystemUiOverlayStyle systemBarsFor(Brightness brightness) =>
    (brightness == Brightness.dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark).copyWith(statusBarColor: Colors.transparent);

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
    surfaceContainerHighest: Color.lerp(t.cardHigh, t.text, dark ? 0.06 : 0.09),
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
      // Nền thanh trong suốt nên phải chỉ rõ màu icon của thanh trạng thái Android/iOS.
      systemOverlayStyle: systemBarsFor(t.brightness),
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
        foregroundColor: t.text,
        selectedBackgroundColor: Color.alphaBlend(t.primary.withValues(alpha: dark ? 0.32 : 0.12), t.solid),
        selectedForegroundColor: t.ink(t.primary),
        side: BorderSide(color: t.cardBorder),
      ),
    ),
    dialogTheme: DialogThemeData(backgroundColor: t.cardHigh),
    // Bề mặt nổi (bottom sheet, menu) cần nền đặc, không trong suốt như thẻ kính.
    canvasColor: t.cardHigh,
    bottomSheetTheme: BottomSheetThemeData(backgroundColor: t.cardHigh, surfaceTintColor: Colors.transparent),
    popupMenuTheme: PopupMenuThemeData(color: t.cardHigh),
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

  AppStyleId _id = AppStyleId.pastel;
  AppStyleId get id => _id;
  ThemeMode _mode = ThemeMode.light;

  /// Chế độ sáng/tối (chỉ có tác dụng với style có bản tối).
  ThemeMode get mode => _mode;
  bool get hasDark => darkStyles.containsKey(_id);
  ThemeMode get effectiveMode => hasDark ? _mode : ThemeMode.light;

  StyleTokens get tokens => appStyles[_id]!;
  StyleTokens get darkTokens => darkStyles[_id] ?? tokens;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString('style');
    // Cho phép xem trước qua URL (bản web): ?style=analog
    final fromUrl = kIsWeb ? Uri.base.queryParameters['style'] : null;
    final name = fromUrl ?? saved;
    _id = AppStyleId.values.firstWhere((e) => e.name == name, orElse: () => AppStyleId.pastel);
    final modeName = (kIsWeb ? Uri.base.queryParameters['mode'] : null) ?? prefs.getString('theme_mode');
    _mode = ThemeMode.values.firstWhere((e) => e.name == modeName, orElse: () => ThemeMode.light);
  }

  Future<void> setMode(ThemeMode m) async {
    _mode = m;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('theme_mode', m.name);
  }

  Future<void> set(AppStyleId id) async {
    _id = id;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('style', id.name);
  }
}
