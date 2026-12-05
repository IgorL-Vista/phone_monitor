import 'package:flutter_test/flutter_test.dart';
import 'package:phone_monitor/models/display_info.dart';

void main() {
  Map<String, dynamic> data() => {
    'name': 'Screen',
    'heightPixels': 2400,
    'widthPixels': 1080,
    'density': 3,
    'densityDpi': 480,
    'refreshRate': 60,
    'scaledDensity': 3.0,
    'xdpi': 400,
    'ydpi': 400.0,
    'isHdr': true,
  };

  test('parses platform numbers and preserves display data', () {
    final display = DisplayInfo.fromJson(data());
    expect(display.density, 3.0);
    expect(display.screenSize, 6.6);
    expect(DisplayInfo.fromJson(display.toJson()).toJson(), display.toJson());
  });

  test('reports unavailable size for invalid DPI', () {
    final json = data()..['xdpi'] = 0;
    expect(DisplayInfo.fromJson(json).screenSize, isNull);
  });
}
