import 'dart:ui';

extension HexColor on Color {
  static Color fromHex(String hex) {
    // Remove # if present
    hex = hex.replaceAll('#', '');

    // Handle 3-digit hex: #RGB → #RRGGBB
    if (hex.length == 3) {
      hex = hex.split('').map((c) => c + c).join('');
    }

    // If no alpha, prepend FF for full opacity
    if (hex.length == 6) {
      hex = 'FF$hex';
    }

    // Parse as integer
    return Color(int.parse(hex, radix: 16));
  }
}
