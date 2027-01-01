import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

/// Every colour of the Layl theme. Values come from the design source.
@immutable
class Layl extends ThemeExtension<Layl> {
  const Layl({
    required this.isDay,
    required this.bg,
    required this.ink,
    required this.muted,
    required this.soft,
    required this.gold,
    required this.fill,
    required this.card,
    required this.cardOn,
    required this.line,
    required this.edge,
    required this.sheet,
    required this.nav,
    required this.ring,
    required this.blue,
    required this.dark,
    required this.cell,
    required this.lattice,
    required this.off,
    required this.star,
    required this.shade,
    required this.glow,
    required this.hill,
  });

  final bool isDay;
  final Color bg, ink, muted, soft, gold, fill, card, cardOn, line, edge;
  final Color sheet, nav, ring, blue, dark, cell, lattice, off, star, shade;
  final Color glow, hill;

  /// Behind a button that stands on the open sky.
  Color get control => isDay ? card : const Color(0xFF2C3870);

  /// Behind a button that stands on a card.
  Color get onCard => isDay ? const Color(0xFFEAF0F9) : const Color(0xFF374483);

  /// The top of a card, lighter than its foot.
  Color get cardTop => isDay ? card : const Color(0xFF2A3569);

  /// The thin gold line inside an arch.
  Color get goldline => isDay
      ? const Color.fromRGBO(237, 187, 76, .9)
      : const Color.fromRGBO(233, 200, 119, .45);

  /// The fill of the large arch at the head of a screen.
  List<Color> get hero =>
      isDay ? const [Color(0xFFFFFFFF), Color(0xFFE3EEFA)] : [control, shade];

  BoxShadow get shadow => isDay
      ? const BoxShadow(
          color: Color.fromRGBO(47, 98, 184, .16),
          offset: Offset(0, 8),
          blurRadius: 22,
        )
      : const BoxShadow(
          color: Color.fromRGBO(4, 7, 22, .45),
          offset: Offset(0, 10),
          blurRadius: 24,
        );

  /// A card: soft top to bottom, lifted from the sky.
  BoxDecoration surface({bool on = false, double radius = 20, Color? color}) =>
      BoxDecoration(
        color: color ?? (on ? cardOn : null),
        gradient: color != null || on
            ? null
            : LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [cardTop, card],
              ),
        borderRadius: BorderRadius.circular(radius),
        boxShadow: [shadow],
      );

  /// Friday in the calendar, apart from the colour of a special day.
  Color get friday => isDay ? const Color(0xFF0E7564) : blue;

  /// Text on a gold button, the same in both looks.
  static const onFill = Color(0xFF1A1A2E);

  static const night = Layl(
    isDay: false,
    bg: Color(0xFF0B1026),
    ink: Color(0xFFF3F0E6),
    muted: Color(0xFFB7BEDD),
    soft: Color(0xFFD5D9EC),
    gold: Color(0xFFE9C877),
    fill: Color(0xFFE9C877),
    card: Color(0xFF202A58),
    cardOn: Color(0xFF323E7A),
    line: Color.fromRGBO(243, 240, 230, .14),
    edge: Color.fromRGBO(243, 240, 230, .2),
    sheet: Color(0xFF141B3C),
    nav: Color(0xFF0E1430),
    ring: Color(0xFF4A568F),
    blue: Color(0xFF7FA8E8),
    dark: Color(0xFF1B2450),
    cell: Color.fromRGBO(233, 200, 119, .2),
    lattice: Color.fromRGBO(127, 168, 232, .2),
    off: Color(0xFF4A568F),
    star: Color(0xFFF3F0E6),
    shade: Color(0xFF111A40),
    glow: Color.fromRGBO(246, 223, 164, .5),
    hill: Color(0xFF121A3E),
  );

  static const day = Layl(
    isDay: true,
    bg: Color(0xFFF1F6FC),
    ink: Color(0xFF17204A),
    muted: Color(0xFF46527C),
    soft: Color(0xFF2F3B68),
    gold: Color(0xFF24509E),
    fill: Color(0xFFEDBB4C),
    card: Color(0xFFFFFFFF),
    cardOn: Color(0xFFE1ECFB),
    line: Color.fromRGBO(23, 32, 74, .15),
    edge: Color.fromRGBO(23, 32, 74, .2),
    sheet: Color(0xFFFFFFFF),
    nav: Color(0xFFFFFFFF),
    ring: Color(0xFF94B4DE),
    blue: Color(0xFF2F62B8),
    dark: Color(0xFF33437F),
    cell: Color(0xFFD6E6FA),
    lattice: Color.fromRGBO(47, 98, 184, .17),
    off: Color(0xFF7D8AB0),
    star: Color(0xFF1D3272),
    shade: Color(0xFFB4D3F2),
    glow: Color.fromRGBO(255, 255, 255, .95),
    hill: Color(0xFFC9DCF0),
  );

  static Layl of(BuildContext context) => Theme.of(context).extension<Layl>()!;

  @override
  Layl copyWith() => this;

  @override
  Layl lerp(Layl? other, double t) {
    if (other == null) return this;
    Color c(Color a, Color b) => Color.lerp(a, b, t)!;
    return Layl(
      isDay: t < .5 ? isDay : other.isDay,
      bg: c(bg, other.bg),
      ink: c(ink, other.ink),
      muted: c(muted, other.muted),
      soft: c(soft, other.soft),
      gold: c(gold, other.gold),
      fill: c(fill, other.fill),
      card: c(card, other.card),
      cardOn: c(cardOn, other.cardOn),
      line: c(line, other.line),
      edge: c(edge, other.edge),
      sheet: c(sheet, other.sheet),
      nav: c(nav, other.nav),
      ring: c(ring, other.ring),
      blue: c(blue, other.blue),
      dark: c(dark, other.dark),
      cell: c(cell, other.cell),
      lattice: c(lattice, other.lattice),
      off: c(off, other.off),
      star: c(star, other.star),
      shade: c(shade, other.shade),
      glow: c(glow, other.glow),
      hill: c(hill, other.hill),
    );
  }

  ThemeData get theme => ThemeData(
    useMaterial3: true,
    brightness: isDay ? Brightness.light : Brightness.dark,
    colorScheme: ColorScheme.fromSeed(
      seedColor: fill,
      brightness: isDay ? Brightness.light : Brightness.dark,
      surface: bg,
    ),
    scaffoldBackgroundColor: Colors.transparent,
    fontFamily: T.family(17),
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    extensions: [this],
  );
}

/// Text styles. The letters are those of the phone itself: San Francisco on an
/// iPhone, Roboto on Android. Line height is shared above and below.
class T {
  static const _even = TextLeadingDistribution.even;

  /// Tests set this to measure with the iPhone letters.
  @visibleForTesting
  static bool? asApple;

  static bool get _apple =>
      asApple ?? defaultTargetPlatform == TargetPlatform.iOS;

  static String family(double size) => !_apple
      ? 'Roboto'
      : size < 20
      ? 'CupertinoSystemText'
      : 'CupertinoSystemDisplay';

  /// Apple's own spacing for each size. Flutter does not add it by itself.
  static double? _spacing(double size) => !_apple
      ? null
      : switch (size) {
          < 13 => 0,
          < 14 => -.08,
          < 15 => -.15,
          < 16 => -.23,
          < 17 => -.31,
          < 20 => -.43,
          // The display letters are drawn close already.
          < 28 => 0,
          _ => .2,
        };

  static TextStyle _style(
    double size,
    double height,
    Color? color,
    FontWeight weight,
  ) => TextStyle(
    fontFamily: family(size),
    fontSize: size,
    height: height,
    color: color,
    fontWeight: weight,
    letterSpacing: _spacing(size),
    leadingDistribution: _even,
    decoration: TextDecoration.none,
  );

  static TextStyle body(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w400,
    double height = 1.35,
  }) => _style(size, height, color, weight);

  static TextStyle arabic(double size, {Color? color, double height = 1.75}) =>
      TextStyle(
        fontFamily: 'IndoPak',
        fontFamilyFallback: const ['Amiri'],
        fontSize: size,
        height: height,
        color: color,
        leadingDistribution: _even,
        decoration: TextDecoration.none,
      );

  /// Titles.
  static TextStyle display(double size, {Color? color, double height = 1.2}) =>
      _style(
        size,
        height,
        color,
        size < 24 ? FontWeight.w600 : FontWeight.w700,
      );

  /// Times and counts. Every digit is as wide as the next, so columns line up
  /// and a running number does not shake.
  static TextStyle number(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w400,
    double height = 1.2,
  }) => _style(
    size,
    height,
    color,
    weight,
  ).copyWith(fontFeatures: const [FontFeature.tabularFigures()]);
}
