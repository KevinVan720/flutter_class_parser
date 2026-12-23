import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:flutter_class_parser/flutter_class_parser.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

/// Makes values with a random choice of properties, from a fixed seed.
class RandomValues {
  RandomValues(int seed) : _random = math.Random(seed);

  final math.Random _random;

  bool flip() => _random.nextBool();

  T? maybe<T>(T Function() make) => flip() ? make() : null;

  T pick<T>(List<T> values) => values[_random.nextInt(values.length)];

  double number([double min = 0, double max = 100]) =>
      min + _random.nextDouble() * (max - min);

  Color color() =>
      Color(_random.nextInt(0x10000) << 16 | _random.nextInt(0x10000));

  Offset offset() => Offset(number(-20, 20), number(-20, 20));

  Radius radius() => pick([
        Radius.zero,
        Radius.circular(number()),
        Radius.elliptical(number(), number()),
      ]);

  AlignmentGeometry alignment() => pick([
        Alignment.topLeft,
        Alignment.bottomCenter,
        Alignment(number(-2, 2), number(-2, 2)),
        AlignmentDirectional.topStart,
        AlignmentDirectional.center,
        AlignmentDirectional.bottomEnd,
        AlignmentDirectional(number(-2, 2), number(-2, 2)),
      ]);

  BorderSide side() => pick([
        BorderSide.none,
        const BorderSide(),
        BorderSide(
          color: color(),
          width: number(),
          style: pick(BorderStyle.values),
          strokeAlign: pick([-1.0, 0.0, 1.0, 0.3]),
        ),
      ]);

  BoxBorder border() => flip()
      ? Border(top: side(), right: side(), bottom: side(), left: side())
      : BorderDirectional(
          top: side(), start: side(), end: side(), bottom: side());

  BorderRadiusGeometry borderRadius() => flip()
      ? BorderRadius.only(
          topLeft: radius(),
          topRight: radius(),
          bottomLeft: radius(),
          bottomRight: radius())
      : BorderRadiusDirectional.only(
          topStart: radius(),
          topEnd: radius(),
          bottomStart: radius(),
          bottomEnd: radius());

  Gradient gradient() {
    final int count = 2 + _random.nextInt(3);
    final List<Color> colors = List.generate(count, (_) => color());
    final List<double>? stops =
        maybe(() => List.generate(count, (int i) => i / (count - 1)));
    final TileMode tileMode = pick(TileMode.values);
    final GradientTransform? transform =
        maybe(() => GradientRotation(number(-7, 7)));
    return switch (_random.nextInt(3)) {
      0 => LinearGradient(
          begin: alignment(),
          end: alignment(),
          colors: colors,
          stops: stops,
          tileMode: tileMode,
          transform: transform),
      1 => RadialGradient(
          center: alignment(),
          radius: number(0, 2),
          focal: maybe(alignment),
          focalRadius: pick([0.0, 0.25]),
          colors: colors,
          stops: stops,
          tileMode: tileMode,
          transform: transform),
      _ => SweepGradient(
          center: alignment(),
          startAngle: number(0, 3),
          endAngle: number(3, 6),
          colors: colors,
          stops: stops,
          tileMode: tileMode,
          transform: transform),
    };
  }

  DecorationImage image() => DecorationImage(
        image: pick(const [
          NetworkImage('https://example.com/a.png', scale: 2),
          AssetImage('a.png', package: 'pkg'),
        ]),
        colorFilter:
            maybe(() => ColorFilter.mode(color(), pick(BlendMode.values))),
        fit: maybe(() => pick(BoxFit.values)),
        alignment: alignment(),
        centerSlice: maybe(() => Rect.fromLTRB(
            number(0, 9), number(0, 9), number(10, 20), number(10, 20))),
        repeat: pick(ImageRepeat.values),
        matchTextDirection: flip(),
        scale: number(1, 4),
        opacity: pick([0.0, 0.5, 1.0]),
        filterQuality: pick(FilterQuality.values),
        invertColors: flip(),
        isAntiAlias: flip(),
      );

  BoxDecoration decoration() {
    final Color? color = maybe(this.color);
    final Gradient? gradient = maybe(this.gradient);
    final bool circle = flip();
    return BoxDecoration(
      color: color,
      gradient: gradient,
      image: maybe(image),
      border: maybe(border),
      borderRadius: circle ? null : maybe(borderRadius),
      boxShadow: maybe(() => List.generate(
          _random.nextInt(3),
          (_) => BoxShadow(
              color: this.color(),
              offset: offset(),
              blurRadius: number(),
              spreadRadius: number(-5, 5),
              blurStyle: pick(BlurStyle.values)))),
      backgroundBlendMode: color == null && gradient == null
          ? null
          : maybe(() => pick(BlendMode.values)),
      shape: circle ? BoxShape.circle : BoxShape.rectangle,
    );
  }

  TextStyle textStyle() => TextStyle(
        inherit: flip(),
        color: maybe(color),
        backgroundColor: maybe(color),
        fontSize: maybe(number),
        fontWeight: maybe(() => pick(FontWeight.values)),
        // A missing font style is read as normal.
        fontStyle: pick(FontStyle.values),
        letterSpacing: maybe(number),
        wordSpacing: maybe(number),
        textBaseline: maybe(() => pick(TextBaseline.values)),
        height: maybe(number),
        leadingDistribution: maybe(() => pick(TextLeadingDistribution.values)),
        shadows: maybe(() => List.generate(
            _random.nextInt(3),
            (_) => Shadow(
                color: color(), offset: offset(), blurRadius: number()))),
        fontFeatures: maybe(() => const [
              FontFeature.tabularFigures(),
              FontFeature('ss01', 2),
            ]),
        fontVariations: maybe(() => [FontVariation('wght', number(100, 900))]),
        decoration: maybe(() => pick([
              TextDecoration.none,
              TextDecoration.underline,
              TextDecoration.combine(
                  [TextDecoration.overline, TextDecoration.lineThrough]),
            ])),
        decorationColor: maybe(color),
        decorationStyle: maybe(() => pick(TextDecorationStyle.values)),
        decorationThickness: maybe(number),
        fontFamily: maybe(() => 'Roboto'),
        fontFamilyFallback: maybe(() => const ['Noto', 'Arial']),
        overflow: maybe(() => pick(TextOverflow.values)),
      );
}

void main() {
  test('random decorations survive saving and loading', () {
    for (int seed = 0; seed < 1000; seed++) {
      final BoxDecoration decoration = RandomValues(seed).decoration();
      expect(parseBoxDecoration(jsonRoundTrip(decoration.toJson())), decoration,
          reason: 'seed $seed');
    }
  });

  test('random text styles survive saving and loading', () {
    for (int seed = 0; seed < 1000; seed++) {
      final TextStyle style = RandomValues(seed).textStyle();
      expect(parseTextStyle(jsonRoundTrip(style.toJson())), style,
          reason: 'seed $seed');
    }
  });
}
