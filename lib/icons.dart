import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class StrokeIcon extends StatelessWidget {
  const StrokeIcon(
    this.path, {
    super.key,
    this.size = 22,
    this.color = const Color(0xFFCA873A),
    this.strokeWidth = 2,
    this.lineJoin = true,
  });

  final String path;
  final double size;
  final Color color;
  final double strokeWidth;
  final bool lineJoin;

  @override
  Widget build(BuildContext context) {
    final hex =
        '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';
    final join = lineJoin ? ' stroke-linejoin="round"' : '';
    final svg =
        '<svg xmlns="http://www.w3.org/2000/svg" width="$size" height="$size" '
        'viewBox="0 0 24 24" fill="none" stroke="$hex" stroke-width="$strokeWidth" '
        'stroke-linecap="round"$join><path d="$path"/></svg>';
    return SvgPicture.string(svg, width: size, height: size);
  }
}

class AppIcons {
  static const bell = 'M6 16V10a6 6 0 0 1 12 0v6l2 2H4zM10 21h4';
  static const refresh = 'M21 12a9 9 0 1 1-2.6-6.3M21 3v6h-6';
  static const filter = 'M3 6h18M7 12h10M10 18h4';
  static const home = 'M3 11l9-8 9 8M5 10v11h5v-6h4v6h5V10';
  static const dash = 'M4 4h7v7H4zM13 4h7v7h-7zM4 13h7v7H4zM13 13h7v7h-7z';
  static const profile =
      'M12 3a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM4 21c0-8 16-8 16 0';

  static const tiles = <String>[
    'M4 6h16v15H4zM4 10h16M8 3v5M16 3v5M9 15l2 2 4-4',
    'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM12 7v5l3 2',
    'M6 3h12v18l-3-2-3 2-3-2-3 2zM9 8h6M9 12h6',
    'M4 20h16M7 17v-5M12 17V6M17 17V9',
    'M12 3a4 4 0 1 0 0 8 4 4 0 0 0 0-8zM4 21c0-8 16-8 16 0',
    'M9 6h11M9 12h11M9 18h11M4 6h.01M4 12h.01M4 18h.01',
    'M12 21s-7-6-7-11a7 7 0 0 1 14 0c0 5-7 11-7 11zM12 8a2 2 0 1 0 0 4 2 2 0 0 0 0-4z',
    'M4 11h16v10H4zM3 7h18v4H3zM12 7v14M12 7C9 2 5 5 8 7M12 7c3-5 7-2 4 0',
    'M7 4h10M7 8h10M8 4c7 0 7 9 0 9H7l8 7',
  ];
}
