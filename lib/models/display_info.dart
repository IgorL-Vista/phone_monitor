import 'dart:math';

class DisplayInfo {
  DisplayInfo.fromJson(Map<String, dynamic> json)
    : name = json['name'] as String,
      heightPixels = json['heightPixels'] as int,
      widthPixels = json['widthPixels'] as int,
      density = (json['density'] as num).toDouble(),
      densityDpi = json['densityDpi'] as int,
      refreshRate = (json['refreshRate'] as num).toDouble(),
      scaledDensity = (json['scaledDensity'] as num).toDouble(),
      xdpi = (json['xdpi'] as num).toDouble(),
      ydpi = (json['ydpi'] as num).toDouble(),
      isHrd = json['isHdr'] as bool;

  final String name;
  final int heightPixels;
  final int widthPixels;
  final double density;
  final int densityDpi;
  final double refreshRate;
  final double scaledDensity;
  final double xdpi;
  final double ydpi;
  final bool isHrd;

  double? get screenSize {
    if (xdpi <= 0 || ydpi <= 0 || !xdpi.isFinite || !ydpi.isFinite) {
      return null;
    }
    final width = widthPixels / xdpi;
    final height = heightPixels / ydpi;
    return double.parse(
      sqrt(width * width + height * height).toStringAsPrecision(2),
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'heightPixels': heightPixels,
    'widthPixels': widthPixels,
    'density': density,
    'densityDpi': densityDpi,
    'refreshRate': refreshRate,
    'scaledDensity': scaledDensity,
    'xdpi': xdpi,
    'ydpi': ydpi,
    'isHdr': isHrd,
  };
}
