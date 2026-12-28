import 'package:material_ui/material_ui.dart';

/// How much room the window gives. It goes by the window, not the device: an
/// app in a narrow half of an iPad gets the phone layout.
enum Room {
  /// One column over the tab bar. A phone on its side stays here too.
  phone,

  /// A tablet held upright: the side rail, and two columns where they fit.
  upright,

  /// A tablet on its side: the side rail and two columns that scroll apart.
  side;

  static Room of(BuildContext context) {
    final s = MediaQuery.sizeOf(context);
    if (s.width < 600 || s.height < 480) return phone;
    return s.width < 1000 ? upright : side;
  }

  bool get isTablet => this != phone;

  /// The margin left and right of a screen.
  double get margin => switch (this) {
    phone => 20,
    upright => 28,
    side => 32,
  };
}

/// The rail of tabs on a tablet.
const railWidth = 92.0;

/// The widest a single column gets on a tablet.
const columnWidth = 640.0;

/// A row of chips that scrolls sideways: edge to edge on a phone, inside its
/// column on a tablet.
class ChipRow extends StatelessWidget {
  const ChipRow({super.key, required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final tablet = Room.of(context).isTablet;
    final list = ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: EdgeInsets.symmetric(horizontal: tablet ? 0 : 20),
      itemCount: children.length,
      separatorBuilder: (_, _) => const SizedBox(width: 8),
      itemBuilder: (_, i) => children[i],
    );
    return SizedBox(
      height: 44,
      child: tablet
          ? list
          : OverflowBox(
              maxWidth: MediaQuery.sizeOf(context).width,
              child: list,
            ),
    );
  }
}
