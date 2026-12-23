import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_class_parser/flutter_class_parser.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// A color with a text that says nothing about it, like that of every color in a
/// release build.
class _SilentColor extends Color {
  const _SilentColor(super.value);

  @override
  String toString() => "Instance of 'Color'";
}

void main() {
  group('Color', () {
    test('serializes to eight lowercase ARGB hex digits', () {
      expect(const Color(0xff2196f3).toJson(), 'ff2196f3');
      expect(const Color(0x802196F3).toJson(), '802196f3');
      expect(const Color(0x0f000000).toJson(), '0f000000');
      expect(const Color(0x000000ff).toJson(), '000000ff');
      expect(const Color(0x00000000).toJson(), '00000000');
    });

    test('parses what earlier versions wrote without leading zeros', () {
      expect(parseColor('f000000'), const Color(0x0f000000));
      expect(parseColor('ffffff'), const Color(0x00ffffff));
      expect(parseColor('ff'), const Color(0x000000ff));
      expect(parseColor('0'), const Color(0x00000000));
    });

    test('converts wide gamut colors to sRGB', () {
      const Color color = Color.from(
          alpha: 1,
          red: 0.5,
          green: 0.2,
          blue: 0.2,
          colorSpace: ui.ColorSpace.displayP3);
      expect(color.toJson(), 'ff8a2c30');

      // Color.withValues turns these green before Flutter 3.44.
      for (final double value in const [0, 0.01, 0.2, 0.6, 1]) {
        final Color gray = Color.from(
            alpha: 0.4,
            red: value,
            green: value,
            blue: value,
            colorSpace: ui.ColorSpace.displayP3);
        final String channel =
            (value * 255).round().toRadixString(16).padLeft(2, '0');
        expect(gray.toJson(), '66$channel$channel$channel');
      }

      // This green is outside of sRGB, so its channels have to be limited.
      const Color green = Color.from(
          alpha: 1,
          red: 0,
          green: 1,
          blue: 0,
          colorSpace: ui.ColorSpace.displayP3);
      expect(green.toJson(), 'ff00ff00');
    });

    test('serializes a ColorSwatch as its primary color', () {
      const Color swatch = ColorSwatch(0xffffc107, <int, Color>{});
      expect(swatch.toJson(), 'ffffc107');
    });

    test('serializes colors created from floating point components', () {
      expect(const Color.from(alpha: 1, red: 1, green: 0, blue: 0).toJson(),
          'ffff0000');
      expect(const Color.fromARGB(0x80, 0x12, 0x34, 0x56).toJson(), '80123456');
    });

    test('round trips', () {
      for (final Color color in const [
        Color(0x00000000),
        Color(0x0000ff00),
        Color(0x1f000000),
        Color(0x802196f3),
        Color(0xffffc107),
        Color(0xffffffff),
      ]) {
        expect(parseColor(jsonRoundTrip(color.toJson())), color);
      }
    });

    test('parses padded and upper case hex', () {
      expect(parseColor('0000ff00'), const Color(0x0000ff00));
      expect(parseColor('FF2196F3'), const Color(0xff2196f3));
    });

    test('parses CSS colors as opaque unless they have alpha', () {
      expect(parseColor('#2196f3'), const Color(0xff2196f3));
      expect(parseColor('#FF0000'), const Color(0xffff0000));
      expect(parseColor('#29f'), const Color(0xff2299ff));
      expect(parseColor(' #2196f3 '), const Color(0xff2196f3));
      expect(parseColor('#802196f3'), const Color(0x802196f3));
      expect(parseColor('#00000000'), const Color(0x00000000));
    });

    test('parses colors written like in Dart', () {
      expect(parseColor('0xff2196f3'), const Color(0xff2196f3));
      expect(parseColor('0XFF2196F3'), const Color(0xff2196f3));
      expect(parseColor('0x2196f3'), const Color(0x002196f3));
    });

    test('parses null to null and invalid strings to white', () {
      expect(parseColor(null), isNull);
      expect(parseColor('not a color'), const Color(0xffffffff));
      expect(parseColor(''), const Color(0xffffffff));
      expect(parseColor('#'), const Color(0xffffffff));
      expect(parseColor('#12345'), const Color(0xffffffff));
      expect(parseColor('#red'), const Color(0xffffffff));
      expect(parseColor('0x'), const Color(0xffffffff));
    });
  });

  group('ColorFilter', () {
    test('serializes a mode filter', () {
      const ColorFilter filter =
          ColorFilter.mode(Color(0x802196f3), BlendMode.multiply);
      expect(filter.toJson(),
          {'color': '802196f3', 'mode': 'multiply', 'type': 'ColorFilter'});
      expect(json.encode(filter.toJson()),
          '{"color":"802196f3","mode":"multiply","type":"ColorFilter"}');
    });

    test('serializes the color as eight hex digits like older versions', () {
      // Before Flutter 3.27 the color was taken from the "Color(0x0000ff00)"
      // debug string, so it was always zero padded to eight digits.
      expect(
          const ColorFilter.mode(Color(0x0000ff00), BlendMode.src)
              .toJson()['color'],
          '0000ff00');
      expect(
          const ColorFilter.mode(Color(0x00000000), BlendMode.clear)
              .toJson()['color'],
          '00000000');
    });

    test('serializes the primary color of a ColorSwatch', () {
      const ColorFilter filter = ColorFilter.mode(
          ColorSwatch(0xffffc107, <int, Color>{}), BlendMode.color);
      expect(filter.toJson(),
          {'color': 'ffffc107', 'mode': 'color', 'type': 'ColorFilter'});
    });

    test('does not depend on the text of the color', () {
      const ColorFilter filter =
          ColorFilter.mode(_SilentColor(0xff2196f3), BlendMode.srcIn);
      expect(filter.toJson(),
          {'color': 'ff2196f3', 'mode': 'srcIn', 'type': 'ColorFilter'});
    });

    test('serializes a wide gamut color like the color itself', () {
      const Color color = Color.from(
          alpha: 1,
          red: 0.5,
          green: 0.2,
          blue: 0.2,
          colorSpace: ui.ColorSpace.displayP3);
      expect(const ColorFilter.mode(color, BlendMode.src).toJson()['color'],
          color.toJson());
    });

    test('round trips mode filters', () {
      for (final BlendMode mode in BlendMode.values) {
        for (final Color color in const [
          Color(0x00000000),
          Color(0x0000ff00),
          Color(0x802196f3),
          Color(0xffffc107),
        ]) {
          final ColorFilter filter = ColorFilter.mode(color, mode);
          expect(parseColorFilter(jsonRoundTrip(filter.toJson())), filter);
        }
      }
    });

    test('round trips matrix filters', () {
      const ColorFilter greyscale = ColorFilter.matrix(<double>[
        0.2126, 0.7152, 0.0722, 0, 0, //
        0.2126, 0.7152, 0.0722, 0, 0, //
        0.2126, 0.7152, 0.0722, 0, 0, //
        0, 0, 0, 1, 0, //
      ]);
      expect(greyscale.toJson()['type'], 'ColorFilter');
      expect(parseColorFilter(jsonRoundTrip(greyscale.toJson())), greyscale);

      const ColorFilter invert = ColorFilter.matrix(<double>[
        -1, 0, 0, 0, 255, //
        0, -1, 0, 0, 255, //
        0, 0, -1, 0, 255, //
        0, 0, 0, 1, 0, //
      ]);
      expect(parseColorFilter(jsonRoundTrip(invert.toJson())), invert);
    });

    test('parses JSON without a type', () {
      expect(parseColorFilter(const {'color': 'ff2196f3', 'mode': 'multiply'}),
          const ColorFilter.mode(Color(0xff2196f3), BlendMode.multiply));
    });

    test('parses JSON without a known color and mode to null', () {
      // These used to cover the image with the color, or to erase it.
      expect(parseColorFilter(const {'color': '#2196f3', 'mode': 'Multiply'}),
          isNull);
      expect(parseColorFilter(const {'color': '#2196f3'}), isNull);
      expect(parseColorFilter(const {'mode': 'multiply'}), isNull);
      expect(parseColorFilter(const {'color': null, 'mode': null}), isNull);
    });

    test('parses a matrix without twenty numbers to null', () {
      // Painting with it would end a release build.
      expect(
          parseColorFilter(const {
            'matrix': [1, 2, 3]
          }),
          isNull);
      expect(
          parseColorFilter({
            'matrix': [for (int i = 0; i < 19; i++) i, null]
          }),
          isNull);
    });

    test('parses null and empty JSON to null', () {
      expect(parseColorFilter(null), isNull);
      // Unsupported filters serialize to an empty map. Parsing it used to
      // return a transparent BlendMode.src filter that erased the image.
      const ColorFilter gamma = ColorFilter.linearToSrgbGamma();
      expect(gamma.toJson(), isEmpty);
      expect(parseColorFilter(jsonRoundTrip(gamma.toJson())), isNull);
      expect(parseColorFilter(const {}), isNull);
    });
  });

  group('ImageFilter', () {
    test('serializes a blur filter', () {
      final ui.ImageFilter filter = ui.ImageFilter.blur(
          sigmaX: 2, sigmaY: 3.5, tileMode: TileMode.mirror);
      expect(filter.toJson(), {
        'sigmaX': 2.0,
        'sigmaY': 3.5,
        'tileMode': 'mirror',
        'type': 'ImageFilter',
      });
      expect(json.encode(filter.toJson()),
          '{"sigmaX":2.0,"sigmaY":3.5,"tileMode":"mirror","type":"ImageFilter"}');
    });

    test('round trips blur filters', () {
      for (final TileMode tileMode in TileMode.values) {
        final ui.ImageFilter filter =
            ui.ImageFilter.blur(sigmaX: 1.25, sigmaY: 0, tileMode: tileMode);
        expect(parseImageFilter(jsonRoundTrip(filter.toJson())), filter);
      }
    });

    test('round trips a blur filter without a tile mode', () {
      final ui.ImageFilter filter = ui.ImageFilter.blur(sigmaX: 4, sigmaY: 4);
      expect(parseImageFilter(jsonRoundTrip(filter.toJson())), filter);
    });

    test('serializes and parses a ColorFilter used as an ImageFilter', () {
      const ui.ImageFilter filter =
          ColorFilter.mode(Color(0xff2196f3), BlendMode.color);
      expect(filter.toJson(),
          {'color': 'ff2196f3', 'mode': 'color', 'type': 'ColorFilter'});
      expect(parseImageFilter(jsonRoundTrip(filter.toJson())), filter);
    });

    test('serializes unsupported filters to an empty map', () {
      final ui.ImageFilter matrix =
          ui.ImageFilter.matrix(Matrix4.identity().storage);
      expect(matrix.toJson(), isEmpty);
      expect(parseImageFilter(matrix.toJson()), isNull);
      final ui.ImageFilter composed = ui.ImageFilter.compose(
          outer: ui.ImageFilter.blur(sigmaX: 1, sigmaY: 1), inner: matrix);
      expect(composed.toJson(), isEmpty);
    });

    test('parses hand written JSON with integer values', () {
      expect(
          parseImageFilter(const {
            'type': 'ImageFilter',
            'sigmaX': 2,
            'sigmaY': 3,
            'tileMode': 'decal',
          }),
          ui.ImageFilter.blur(sigmaX: 2, sigmaY: 3, tileMode: TileMode.decal));
      expect(parseImageFilter(const {'type': 'ImageFilter', 'sigmaX': 2}),
          ui.ImageFilter.blur(sigmaX: 2, sigmaY: 0, tileMode: TileMode.clamp));
      expect(parseImageFilter(const {'type': 'ImageFilter', 'sigmaY': 2}),
          ui.ImageFilter.blur(sigmaX: 0, sigmaY: 2, tileMode: TileMode.clamp));
    });

    test('parses null and unknown JSON to null', () {
      expect(parseImageFilter(null), isNull);
      expect(parseImageFilter(const {}), isNull);
      expect(parseImageFilter(const {'type': 'ImageFilter'}), isNull);
      expect(parseImageFilter(const {'type': 'Unknown', 'sigmaX': 1}), isNull);
    });
  });
}
