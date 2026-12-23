import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_class_parser/flutter_class_parser.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// Decorations and a text style that use everything that has a JSON.
const BoxDecoration network = BoxDecoration(
  color: Color(0xfff44336),
  gradient: LinearGradient(
    begin: AlignmentDirectional.topStart,
    colors: [Color(0xfff44336), Color(0xff2196f3)],
    stops: [0.25, 0.75],
    tileMode: TileMode.mirror,
    transform: GradientRotation(1),
  ),
  image: DecorationImage(
    image: NetworkImage('https://example.com/a.png', scale: 2),
    colorFilter: ColorFilter.mode(Color(0x802196f3), BlendMode.multiply),
    fit: BoxFit.cover,
    alignment: Alignment.topLeft,
    repeat: ImageRepeat.repeatX,
    scale: 2,
    centerSlice: Rect.fromLTRB(1, 2, 3, 4),
    matchTextDirection: true,
    opacity: 0.5,
    filterQuality: FilterQuality.none,
    invertColors: true,
    isAntiAlias: true,
  ),
  border: Border(
    top: BorderSide(
        color: Color(0xff2196f3),
        width: 2,
        strokeAlign: BorderSide.strokeAlignOutside),
    left: BorderSide(width: 3, style: BorderStyle.none),
  ),
  borderRadius: BorderRadius.only(topLeft: Radius.elliptical(4, 8)),
  boxShadow: [
    BoxShadow(
        color: Color(0x802196f3),
        offset: Offset(1, 2),
        blurRadius: 3,
        spreadRadius: 4,
        blurStyle: BlurStyle.outer),
    BoxShadow(blurRadius: 8),
  ],
  backgroundBlendMode: BlendMode.screen,
);

const BoxDecoration asset = BoxDecoration(
  gradient: RadialGradient(
    center: Alignment(0.25, 0.5),
    radius: 0.75,
    focal: Alignment.topLeft,
    focalRadius: 0.1,
    colors: [Color(0xfff44336), Color(0xff2196f3)],
  ),
  image: DecorationImage(
    image: AssetImage('a.png', package: 'images'),
    colorFilter: ColorFilter.matrix(
        [1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 1, 0, 0, 0, 0, 0, 0.5, 0]),
  ),
  border: BorderDirectional(start: BorderSide(width: 2)),
  shape: BoxShape.circle,
);

const TextStyle text = TextStyle(
  inherit: false,
  color: Color(0xff2196f3),
  backgroundColor: Color(0x1f000000),
  fontSize: 14.5,
  fontWeight: FontWeight.w600,
  fontStyle: FontStyle.italic,
  letterSpacing: 1.25,
  wordSpacing: 2,
  textBaseline: TextBaseline.ideographic,
  height: 1.5,
  leadingDistribution: TextLeadingDistribution.even,
  decoration: TextDecoration.underline,
  decorationColor: Color(0xfff44336),
  decorationStyle: TextDecorationStyle.wavy,
  decorationThickness: 3,
  fontFamily: 'Roboto',
  fontFamilyFallback: ['Noto Sans', 'Arial'],
  overflow: TextOverflow.fade,
  shadows: [
    Shadow(color: Color(0xfff44336), offset: Offset(1, 2), blurRadius: 3),
  ],
  fontFeatures: [FontFeature('ss01', 2)],
  fontVariations: [FontVariation('wght', 450)],
);

/// For each key in [json], at any depth: a copy where it has a value of the
/// wrong type, and a copy without it.
Iterable<(String, Object?, Object?)> mistakes(Object? json) sync* {
  if (json is Map<String, dynamic>) {
    for (final MapEntry(:String key, :dynamic value) in json.entries) {
      final Object wrong = value is bool ? 'text' : true;
      yield (key, {...json, key: wrong}, {...json}..remove(key));
      for (final (String path, Object? a, Object? b) in mistakes(value)) {
        yield ('$key.$path', {...json, key: a}, {...json, key: b});
      }
    }
  } else if (json is List<dynamic>) {
    for (final (int i, dynamic value) in json.indexed) {
      for (final (String path, Object? a, Object? b) in mistakes(value)) {
        yield ('$i.$path', [...json]..[i] = a, [...json]..[i] = b);
      }
    }
  }
}

void main() {
  group('a value of the wrong type counts as missing in', () {
    void check(Object? json, String deepPath,
        Object? Function(Map<dynamic, dynamic>? map) parse) {
      final Set<String> paths = {};
      for (final (String path, Object? wrong, Object? missing)
          in mistakes(jsonRoundTrip(json))) {
        paths.add(path);
        expect(parse(wrong! as Map<dynamic, dynamic>),
            parse(missing! as Map<dynamic, dynamic>),
            reason: path);
      }
      expect(paths, contains(deepPath));
    }

    test('a BoxDecoration', () {
      check(network.toJson(), 'boxShadow.0.offset.dx', parseBoxDecoration);
      check(asset.toJson(), 'image.colorFilter.matrix', parseBoxDecoration);
    });

    test('a TextStyle', () {
      check(text.toJson(), 'shadows.0.offset.dx', parseTextStyle);
    });

    test('an ImageFilter', () {
      final ui.ImageFilter blur = ui.ImageFilter.blur(sigmaX: 1, sigmaY: 2);
      check(blur.toJson(), 'sigmaX', parseImageFilter);
    });
  });

  test('keeps the rest of what an app stored next to it', () {
    // Version 0.2.6 did not know these keys, so an app may have used them.
    expect(
        parseBoxDecoration(
            const {'color': '#2196f3', 'borderRadius': 12, 'border': 'thin'}),
        const BoxDecoration(color: Color(0xff2196f3)));
    expect(parseTextStyle(const {'fontSize': 12, 'shadows': true}),
        const TextStyle(fontSize: 12, fontStyle: FontStyle.normal));
    // An image that can't be loaded does not take the color with it.
    expect(
        parseBoxDecoration(const {
          'color': '#2196f3',
          'image': {
            'image': {'type': 'NetworkImage', 'url': null}
          },
        }),
        const BoxDecoration(color: Color(0xff2196f3)));
  });

  test('reads maps that do not come from json.decode', () {
    // Platform channels and many databases give a Map<Object?, Object?>.
    Map<Object?, Object?> decode(Object? json) {
      const StandardMessageCodec codec = StandardMessageCodec();
      return codec.decodeMessage(codec.encodeMessage(json))!
          as Map<Object?, Object?>;
    }

    expect(decode(network.toJson()), isNot(isA<Map<String, dynamic>>()));
    expect(parseBoxDecoration(decode(network.toJson())), network);
    expect(parseBoxDecoration(decode(asset.toJson())), asset);
    expect(parseTextStyle(decode(text.toJson())), text);
  });
}
