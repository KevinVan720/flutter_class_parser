import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter/widgets.dart';
import 'package:flutter_class_parser/flutter_class_parser.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// A transform of an app's own, which has no JSON.
class _Mirrored extends GradientTransform {
  const _Mirrored();

  @override
  Matrix4? transform(Rect bounds, {TextDirection? textDirection}) =>
      Matrix4.diagonal3Values(-1, 1, 1);
}

/// A border of an app's own, which has no JSON.
class _CustomBorder extends BoxBorder {
  const _CustomBorder();

  @override
  BorderSide get top => const BorderSide();

  @override
  BorderSide get bottom => const BorderSide();

  @override
  EdgeInsetsGeometry get dimensions => EdgeInsets.zero;

  @override
  bool get isUniform => true;

  @override
  BoxBorder scale(double t) => this;

  @override
  void paint(Canvas canvas, Rect rect,
      {TextDirection? textDirection,
      BoxShape shape = BoxShape.rectangle,
      BorderRadius? borderRadius}) {}
}

const Color red = Color(0xfff44336);
const Color blue = Color(0xff2196f3);
const Color translucent = Color(0x802196f3);

void main() {
  group('LinearGradient', () {
    test('serializes to JSON', () {
      expect(
          json.encode(const LinearGradient(colors: [red, blue]).toJson()),
          '{"colors":["fff44336","ff2196f3"],"type":"LinearGradient",'
          '"begin":"centerLeft","end":"centerRight","tileMode":"clamp"}');
      expect(
          json.encode(const LinearGradient(
            begin: Alignment(0.1, 0.2),
            end: Alignment.bottomRight,
            colors: [red, blue, translucent],
            stops: [0, 0.5, 1],
            tileMode: TileMode.mirror,
          ).toJson()),
          '{"stops":[0.0,0.5,1.0],"colors":["fff44336","ff2196f3","802196f3"],'
          '"type":"LinearGradient","begin":"(0.1, 0.2)","end":"bottomRight",'
          '"tileMode":"mirror"}');
    });

    test('round trips', () {
      for (final Gradient gradient in const [
        LinearGradient(colors: [red, blue]),
        LinearGradient(
          begin: Alignment(0.1, 0.2),
          end: Alignment(0.75, -1 / 3),
          colors: [red, blue, translucent],
          stops: [0, 0.25, 1],
          tileMode: TileMode.repeated,
        ),
      ]) {
        expect(parseGradient(jsonRoundTrip(gradient.toJson())), gradient);
      }
    });

    test('round trips directional alignments', () {
      const LinearGradient gradient = LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional(0.5, 1),
          colors: [red, blue]);
      expect(gradient.toJson()['begin'], 'topStart');
      expect(parseGradient(jsonRoundTrip(gradient.toJson())), gradient);
    });

    test('round trips a rotation', () {
      const LinearGradient gradient =
          LinearGradient(colors: [red, blue], transform: GradientRotation(0.5));
      expect(gradient.toJson()['transform'],
          {'type': 'GradientRotation', 'radians': 0.5});
      expect(parseGradient(jsonRoundTrip(gradient.toJson())), gradient);
    });

    test('drops a transform that cannot be serialized', () {
      const LinearGradient gradient =
          LinearGradient(colors: [red, blue], transform: _Mirrored());
      expect(gradient.toJson().containsKey('transform'), isFalse);
      expect(parseGradient(jsonRoundTrip(gradient.toJson())),
          const LinearGradient(colors: [red, blue]));
    });

    test('parses integer stops and missing values', () {
      expect(
          parseGradient(const {
            'colors': ['fff44336', 'ff2196f3'],
            'stops': [0, 1],
          }),
          const LinearGradient(colors: [red, blue], stops: [0, 1]));
      expect(
          parseGradient(const {
            'colors': ['fff44336', 'ff2196f3'],
            'transform': {'type': 'GradientRotation', 'radians': 1},
          }),
          const LinearGradient(
              colors: [red, blue], transform: GradientRotation(1)));
      expect(parseGradient(null), isNull);
    });

    test('parses JSON without colors to null', () {
      expect(parseGradient(const {}), isNull);
      expect(parseGradient(const {'type': 'LinearGradient'}), isNull);
      expect(parseGradient(const {'colors': <Object>[]}), isNull);
    });

    test('parses JSON that Flutter could not paint', () {
      expect(
          parseGradient(const {
            'colors': ['fff44336'],
            'stops': [0],
          }),
          const LinearGradient(colors: [red, red]));
      for (final List<Object?> stops in const [
        [0],
        [0, 0.5, 1],
        [0, null],
        ['first', 'last'],
      ]) {
        expect(
            parseGradient({
              'colors': const ['fff44336', 'ff2196f3'],
              'stops': stops,
            }),
            const LinearGradient(colors: [red, blue]));
      }
    });
  });

  group('RadialGradient', () {
    test('serializes to JSON', () {
      expect(
          json.encode(const RadialGradient(colors: [red, blue]).toJson()),
          '{"colors":["fff44336","ff2196f3"],"type":"RadialGradient",'
          '"center":"center","radius":0.5,"tileMode":"clamp"}');
    });

    test('round trips', () {
      for (final Gradient gradient in const [
        RadialGradient(colors: [red, blue]),
        RadialGradient(
          center: Alignment(-0.25, 0.5),
          radius: 2,
          colors: [red, blue, translucent],
          stops: [0, 0.25, 1],
          tileMode: TileMode.decal,
        ),
      ]) {
        expect(parseGradient(jsonRoundTrip(gradient.toJson())), gradient);
      }
    });

    test('parses integer and missing values', () {
      expect(
          parseGradient(const {
            'type': 'RadialGradient',
            'colors': ['fff44336', 'ff2196f3'],
            'radius': 1,
          }),
          const RadialGradient(colors: [red, blue], radius: 1));
      expect(
          parseGradient(const {
            'type': 'RadialGradient',
            'colors': ['fff44336', 'ff2196f3'],
          }),
          const RadialGradient(colors: [red, blue]));
    });
  });

  group('RadialGradient focus', () {
    test('is only serialized if it is set', () {
      final Map<String, dynamic> map =
          const RadialGradient(colors: [red, blue]).toJson();
      expect(map.containsKey('focal'), isFalse);
      expect(map.containsKey('focalRadius'), isFalse);
    });

    test('round trips', () {
      for (final AlignmentGeometry focal in const [
        Alignment(0.25, 0),
        AlignmentDirectional.topEnd,
      ]) {
        final RadialGradient gradient = RadialGradient(
            colors: const [red, blue], focal: focal, focalRadius: 0.25);
        expect(parseGradient(jsonRoundTrip(gradient.toJson())), gradient);
      }
    });
  });

  group('SweepGradient', () {
    test('serializes to JSON', () {
      expect(
          json.encode(const SweepGradient(
                  colors: [red, blue], startAngle: 0.5, endAngle: 3)
              .toJson()),
          '{"colors":["fff44336","ff2196f3"],"type":"SweepGradient",'
          '"center":"center","startAngle":0.5,"endAngle":3.0,'
          '"tileMode":"clamp"}');
    });

    test('round trips', () {
      for (final Gradient gradient in const [
        SweepGradient(colors: [red, blue]),
        SweepGradient(
          center: Alignment.topLeft,
          startAngle: 0.25,
          endAngle: math.pi,
          colors: [red, blue, translucent],
          stops: [0, 0.25, 1],
          tileMode: TileMode.mirror,
        ),
      ]) {
        expect(parseGradient(jsonRoundTrip(gradient.toJson())), gradient);
      }
    });

    test('parses integer and missing values', () {
      expect(
          parseGradient(const {
            'type': 'SweepGradient',
            'colors': ['fff44336', 'ff2196f3'],
            'startAngle': 1,
            'endAngle': 2,
          }),
          const SweepGradient(colors: [red, blue], startAngle: 1, endAngle: 2));
      expect(
          parseGradient(const {
            'type': 'SweepGradient',
            'colors': ['fff44336', 'ff2196f3'],
          }),
          const SweepGradient(colors: [red, blue]));
    });
  });

  group('Shadow', () {
    test('serializes to JSON', () {
      expect(
          json.encode(const Shadow(
                  color: translucent, offset: Offset(1, 2), blurRadius: 3)
              .toJson()),
          '{"color":"802196f3","offset":{"dx":1.0,"dy":2.0},"blurRadius":3.0}');
    });

    test('round trips', () {
      for (final Shadow shadow in const [
        Shadow(),
        Shadow(color: translucent, offset: Offset(1, -2), blurRadius: 3.5),
      ]) {
        expect(parseShadow(jsonRoundTrip(shadow.toJson())), shadow);
      }
    });

    test('parses a BoxShadow as a Shadow', () {
      const BoxShadow boxShadow = BoxShadow(
          color: red, offset: Offset(1, 2), blurRadius: 3, spreadRadius: 4);
      expect(parseShadow(jsonRoundTrip(boxShadow.toJson())),
          const Shadow(color: red, offset: Offset(1, 2), blurRadius: 3));
    });

    test('parses integer and missing values', () {
      expect(
          parseShadow(const {
            'offset': {'dx': 1, 'dy': 2},
            'blurRadius': 3,
          }),
          const Shadow(offset: Offset(1, 2), blurRadius: 3));
      expect(parseShadow(const {}), const Shadow());
      expect(parseShadow(null), isNull);
    });
  });

  group('BoxShadow', () {
    const BoxShadow boxShadow = BoxShadow(
        color: red, offset: Offset(1, 2), blurRadius: 3, spreadRadius: 4);

    test('serializes to JSON', () {
      const String expected =
          '{"color":"fff44336","offset":{"dx":1.0,"dy":2.0},"blurRadius":3.0,'
          '"spreadRadius":4.0}';
      expect(json.encode(boxShadow.toJson()), expected);
      // It should not matter how the variable is declared.
      const Shadow shadow = boxShadow;
      expect(json.encode(shadow.toJson()), expected);
    });

    test('round trips', () {
      for (final BoxShadow shadow in const [
        BoxShadow(),
        boxShadow,
        BoxShadow(color: translucent, spreadRadius: -2.5),
        BoxShadow(blurRadius: 8, blurStyle: BlurStyle.outer),
      ]) {
        expect(parseBoxShadow(jsonRoundTrip(shadow.toJson())), shadow);
      }
    });

    test('parses integer and missing values', () {
      expect(parseBoxShadow(const {'blurRadius': 4, 'spreadRadius': 1}),
          const BoxShadow(blurRadius: 4, spreadRadius: 1));
      expect(parseBoxShadow(const {}), const BoxShadow());
      expect(parseBoxShadow(null), isNull);
    });
  });

  group('BorderSide', () {
    test('serializes to JSON', () {
      expect(json.encode(const BorderSide(color: red, width: 2).toJson()),
          '{"color":"fff44336","width":2.0,"style":"solid"}');
      expect(
          const BorderSide(strokeAlign: BorderSide.strokeAlignOutside)
              .toJson()['strokeAlign'],
          1.0);
    });

    test('round trips', () {
      for (final BorderSide side in const [
        BorderSide.none,
        BorderSide(),
        BorderSide(color: translucent, width: 0.5),
        BorderSide(width: 0, strokeAlign: BorderSide.strokeAlignCenter),
      ]) {
        expect(parseBorderSide(jsonRoundTrip(side.toJson())), side);
      }
    });

    test('parses integer and missing values', () {
      expect(parseBorderSide(const {'width': 2}), const BorderSide(width: 2));
      expect(parseBorderSide(const {}), const BorderSide());
      expect(parseBorderSide(null), isNull);
    });
  });

  group('BoxBorder', () {
    const BorderSide side = BorderSide(color: red, width: 2);

    test('serializes the sides that are set', () {
      expect(
          json.encode(const Border(top: side).toJson()),
          '{"type":"Border",'
          '"top":{"color":"fff44336","width":2.0,"style":"solid"}}');
      expect(
          json.encode(const BorderDirectional(end: side).toJson()),
          '{"type":"BorderDirectional",'
          '"end":{"color":"fff44336","width":2.0,"style":"solid"}}');
    });

    test('round trips', () {
      for (final BoxBorder border in [
        const Border(),
        Border.all(color: translucent, width: 3),
        const Border(top: side, right: BorderSide(), left: side),
        const BorderDirectional(),
        const BorderDirectional(top: side, bottom: side),
        const BorderDirectional(start: side, end: BorderSide()),
      ]) {
        expect(parseBoxBorder(jsonRoundTrip(border.toJson())), border);
      }
    });

    test('parses hand written JSON without a type', () {
      expect(
          parseBoxBorder(const {
            'left': {'width': 2}
          }),
          const Border(left: BorderSide(width: 2)));
      expect(
          parseBoxBorder(const {
            'start': {'width': 2}
          }),
          const BorderDirectional(start: BorderSide(width: 2)));
    });

    test('reads null like a missing side', () {
      const Map<String, dynamic> map = {
        'left': {'width': 2},
        'start': null,
        'end': null,
      };
      expect(parseBoxBorder(map), const Border(left: BorderSide(width: 2)));
    });

    test('the type decides if there are sides of both kinds', () {
      const Map<String, dynamic> map = {
        'left': {'width': 2},
        'start': {'width': 3},
      };
      expect(parseBoxBorder({...map, 'type': 'Border'}),
          const Border(left: BorderSide(width: 2)));
      expect(parseBoxBorder({...map, 'type': 'BorderDirectional'}),
          const BorderDirectional(start: BorderSide(width: 3)));
    });

    test('drops a border that cannot be serialized', () {
      const BoxBorder border = _CustomBorder();
      expect(border.toJson(), isEmpty);
      expect(parseBoxBorder(border.toJson()), isNull);
      expect(parseBoxBorder(null), isNull);
    });
  });

  group('ImageProvider', () {
    test('serializes a NetworkImage', () {
      expect(
          json.encode(const NetworkImage('https://example.com/a.png', scale: 2)
              .toJson()),
          '{"type":"NetworkImage","url":"https://example.com/a.png",'
          '"scale":2.0}');
    });

    test('serializes an AssetImage', () {
      expect(
          json.encode(
              const AssetImage('images/a.png', package: 'pkg').toJson()),
          '{"type":"AssetImage","assetName":"images/a.png","package":"pkg"}');
      expect(json.encode(const AssetImage('images/a.png').toJson()),
          '{"type":"AssetImage","assetName":"images/a.png","package":null}');
    });

    test('round trips', () {
      for (final ImageProvider image in const [
        NetworkImage('https://example.com/a.png'),
        NetworkImage('https://example.com/a.png', scale: 2.5),
        AssetImage('images/a.png'),
        AssetImage('images/a.png', package: 'pkg'),
      ]) {
        expect(parseImageProvider(jsonRoundTrip(image.toJson())), image);
      }
    });

    test('parses an integer or missing NetworkImage scale', () {
      expect(
          parseImageProvider(const {
            'type': 'NetworkImage',
            'url': 'https://example.com/a.png',
            'scale': 2,
          }),
          const NetworkImage('https://example.com/a.png', scale: 2));
      expect(
          parseImageProvider(const {
            'type': 'NetworkImage',
            'url': 'https://example.com/a.png',
          }),
          const NetworkImage('https://example.com/a.png'));
    });

    test('serializes unsupported providers to an empty map', () {
      final ImageProvider image = MemoryImage(Uint8List(0));
      expect(image.toJson(), isEmpty);
      expect(parseImageProvider(image.toJson()), isNull);
      expect(parseImageProvider(null), isNull);
    });

    test('parses JSON without an address to null', () {
      expect(parseImageProvider(const {'type': 'NetworkImage', 'url': null}),
          isNull);
      expect(parseImageProvider(const {'type': 'AssetImage'}), isNull);
    });
  });

  group('DecorationImage', () {
    test('serializes to JSON', () {
      expect(
          json.encode(const DecorationImage(
            image: NetworkImage('https://example.com/a.png'),
          ).toJson()),
          '{"image":{"type":"NetworkImage","url":"https://example.com/a.png",'
          '"scale":1.0},"alignment":"center","repeat":"noRepeat","scale":1.0}');
      expect(
          json.encode(const DecorationImage(
            image: AssetImage('a.png'),
            colorFilter: ColorFilter.mode(red, BlendMode.color),
            fit: BoxFit.cover,
            alignment: Alignment(0.5, -0.5),
            repeat: ImageRepeat.repeatX,
            scale: 2,
          ).toJson()),
          '{"image":{"type":"AssetImage","assetName":"a.png","package":null},'
          '"colorFilter":{"color":"fff44336","mode":"color","type":"ColorFilter"},'
          '"fit":"cover","alignment":"(0.5, -0.5)","repeat":"repeatX",'
          '"scale":2.0}');
    });

    test('round trips', () {
      for (final DecorationImage image in const [
        DecorationImage(image: NetworkImage('https://example.com/a.png')),
        DecorationImage(
          image: AssetImage('a.png', package: 'pkg'),
          colorFilter: ColorFilter.mode(translucent, BlendMode.multiply),
          fit: BoxFit.fitHeight,
          alignment: Alignment.bottomLeft,
          repeat: ImageRepeat.repeat,
          scale: 0.5,
        ),
      ]) {
        expect(parseDecorationImage(jsonRoundTrip(image.toJson())), image);
      }
    });

    test('round trips every property', () {
      const DecorationImage image = DecorationImage(
        image: AssetImage('a.png'),
        alignment: AlignmentDirectional.centerStart,
        centerSlice: Rect.fromLTRB(1, 2, 3, 4),
        matchTextDirection: true,
        opacity: 0.5,
        filterQuality: FilterQuality.none,
        invertColors: true,
        isAntiAlias: true,
      );
      expect(
          json.encode(image.toJson()),
          '{"image":{"type":"AssetImage","assetName":"a.png","package":null},'
          '"alignment":"centerStart","repeat":"noRepeat","scale":1.0,'
          '"centerSlice":{"left":1.0,"right":3.0,"top":2.0,"bottom":4.0},'
          '"matchTextDirection":true,"opacity":0.5,"filterQuality":"none",'
          '"invertColors":true,"isAntiAlias":true}');
      expect(parseDecorationImage(jsonRoundTrip(image.toJson())), image);
    });

    test('drops a color filter that cannot be serialized', () {
      const DecorationImage image = DecorationImage(
        image: AssetImage('a.png'),
        colorFilter: ColorFilter.srgbToLinearGamma(),
      );
      expect(parseDecorationImage(jsonRoundTrip(image.toJson())),
          const DecorationImage(image: AssetImage('a.png')));
    });

    test('parses null and JSON without a supported image to null', () {
      expect(parseDecorationImage(null), isNull);
      expect(parseDecorationImage(const {}), isNull);
      expect(
          parseDecorationImage(jsonRoundTrip(
              DecorationImage(image: MemoryImage(Uint8List(0))).toJson())),
          isNull);
    });
  });

  group('BoxDecoration', () {
    test('serializes color, gradient and image', () {
      expect(json.encode(const BoxDecoration().toJson()), '{}');
      expect(json.encode(const BoxDecoration(color: red).toJson()),
          '{"color":"fff44336"}');
      expect(
          json.encode(const BoxDecoration(
            color: red,
            gradient: LinearGradient(colors: [red, blue]),
            image: DecorationImage(image: AssetImage('a.png')),
          ).toJson()),
          '{"color":"fff44336","gradient":{"colors":["fff44336","ff2196f3"],'
          '"type":"LinearGradient","begin":"centerLeft","end":"centerRight",'
          '"tileMode":"clamp"},"image":{"image":{"type":"AssetImage",'
          '"assetName":"a.png","package":null},"alignment":"center",'
          '"repeat":"noRepeat","scale":1.0}}');
    });

    test('serializes border, corners, shadows, blend mode and shape', () {
      expect(
          json.encode(const BoxDecoration(
            color: red,
            border: Border(top: BorderSide()),
            borderRadius: BorderRadius.only(topLeft: Radius.circular(4)),
            boxShadow: [BoxShadow(blurRadius: 2)],
            backgroundBlendMode: BlendMode.multiply,
          ).toJson()),
          '{"color":"fff44336","border":{"type":"Border",'
          '"top":{"color":"ff000000","width":1.0,"style":"solid"}},'
          '"borderRadius":{"topLeft":{"x":4.0,"y":4.0},'
          '"topRight":{"x":0.0,"y":0.0},"bottomLeft":{"x":0.0,"y":0.0},'
          '"bottomRight":{"x":0.0,"y":0.0}},'
          '"boxShadow":[{"color":"ff000000","offset":{"dx":0.0,"dy":0.0},'
          '"blurRadius":2.0,"spreadRadius":0.0}],'
          '"backgroundBlendMode":"multiply"}');
      expect(json.encode(const BoxDecoration(shape: BoxShape.circle).toJson()),
          '{"shape":"circle"}');
    });

    test('ignores a blend mode without anything to blend', () {
      expect(parseBoxDecoration(const {'backgroundBlendMode': 'multiply'}),
          const BoxDecoration());
    });

    test('round trips', () {
      for (final BoxDecoration decoration in const [
        BoxDecoration(),
        BoxDecoration(color: translucent),
        BoxDecoration(boxShadow: []),
        BoxDecoration(
            shape: BoxShape.circle,
            border: Border.fromBorderSide(BorderSide(color: blue, width: 4))),
        BoxDecoration(
          gradient: LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: [red, blue]),
          border: BorderDirectional(start: BorderSide(color: blue, width: 4)),
          borderRadius:
              BorderRadiusDirectional.only(topEnd: Radius.circular(8)),
          boxShadow: [BoxShadow(blurRadius: 2), BoxShadow(spreadRadius: 1)],
          backgroundBlendMode: BlendMode.screen,
        ),
        BoxDecoration(
          color: red,
          gradient: SweepGradient(colors: [red, blue]),
          image: DecorationImage(
            image: NetworkImage('https://example.com/a.png'),
            fit: BoxFit.contain,
          ),
        ),
      ]) {
        expect(
            parseBoxDecoration(jsonRoundTrip(decoration.toJson())), decoration);
      }
    });

    test('parses null to null', () {
      expect(parseBoxDecoration(null), isNull);
    });
  });
}
