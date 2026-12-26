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
    card: Color.fromRGBO(243, 240, 230, .05),
    cardOn: Color.fromRGBO(233, 200, 119, .14),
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
    gold: Color(0xFF7A4F08),
    fill: Color(0xFFEDBB4C),
    card: Color.fromRGBO(255, 255, 255, .78),
    cardOn: Color(0xFFFFF3D2),
    line: Color.fromRGBO(23, 32, 74, .15),
    edge: Color.fromRGBO(23, 32, 74, .2),
    sheet: Color(0xFFFFFFFF),
    nav: Color(0xFFFFFFFF),
    ring: Color(0xFF94B4DE),
    blue: Color(0xFF2F62B8),
    dark: Color(0xFF33437F),
    cell: Color(0xFFFFEBB8),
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
    fontFamily: 'Figtree',
    splashFactory: NoSplash.splashFactory,
    highlightColor: Colors.transparent,
    extensions: [this],
  );
}

/// Text styles. Line height is shared above and below, as a browser does it.
class T {
  static const _even = TextLeadingDistribution.even;

  static TextStyle body(
    double size, {
    Color? color,
    FontWeight weight = FontWeight.w400,
    double height = 1.4,
  }) => TextStyle(
    fontFamily: 'Figtree',
    fontSize: size,
    height: height,
    color: color,
    fontWeight: weight,
    leadingDistribution: _even,
    decoration: TextDecoration.none,
  );

  static TextStyle arabic(double size, {Color? color, double height = 1.75}) =>
      TextStyle(
        fontFamily: 'Amiri',
        fontSize: size,
        height: height,
        color: color,
        leadingDistribution: _even,
        decoration: TextDecoration.none,
      );

  static TextStyle display(double size, {Color? color, double height = 1.15}) =>
      TextStyle(
        fontFamily: 'Marcellus',
        fontSize: size,
        height: height,
        color: color,
        fontWeight: FontWeight.w400,
        leadingDistribution: _even,
        decoration: TextDecoration.none,
      );
}
