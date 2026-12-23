import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'named_values.dart';
import 'to_json.dart';

/// A helper for reading the output of `toString()`.
// The name is part of the public API, so it is kept for compatibility.
// ignore: camel_case_extensions
extension stringParsingExtension on String {
  /// What follows the first dot, for example "srcOver" for "BlendMode.srcOver".
  String stripFirstDot() => substring(indexOf('.') + 1);
}

/// Typed access to the values of a JSON map.
///
/// A value of the wrong type counts as missing, so that one mistake doesn't keep
/// everything else from loading.
extension _JsonValues on Map<dynamic, dynamic> {
  String? text(String key) => _read(this[key]);

  double? number(String key) => _toDouble(this[key]);

  bool? flag(String key) => _read(this[key]);

  Map<dynamic, dynamic>? object(String key) => _read(this[key]);

  List<dynamic>? list(String key) => _read(this[key]);

  /// The numbers of a list, without what is not a number.
  List<double>? numbers(String key) =>
      list(key)?.map(_toDouble).nonNulls.toList();

  /// Reads each map of a list with [parse], and leaves out what it can't read.
  List<T>? objects<T extends Object>(
      String key, T? Function(Map<dynamic, dynamic>? map) parse) {
    return list(key)
        ?.map((dynamic value) => parse(_read(value)))
        .nonNulls
        .toList();
  }
}

T? _read<T extends Object>(dynamic value) => value is T ? value : null;

/// JSON numbers can be int or double. Infinity is saved as text.
double? _toDouble(dynamic value) {
  if (value is num) return value.toDouble();
  return value is String ? double.tryParse(value) : null;
}

/// Returns the enum value named [string], or null if there is none.
T? _parseEnum<T extends Enum>(List<T> values, String? string) {
  // Versions up to 0.2.5 wrote a space in front of the tile mode of a blur.
  final String? name = string?.trim();
  for (final T value in values) {
    if (value.name == name) return value;
  }
  return null;
}

/// Reads a color saved by [ColorToJson], or written by hand.
///
/// Without a prefix, or with "0x", the digits mean the same as in
/// `Color(0xff2196f3)`: alpha, red, green and blue. That makes "2196f3"
/// transparent, like in Dart.
///
/// With a "#" in front, colors without alpha are opaque, like in CSS:
/// "#2196f3" and the short form "#29f". Eight digits start with alpha, as in
/// "#ff2196f3".
///
/// Returns white for anything else, and null for null.
Color? parseColor(String? string) {
  if (string == null) return null;
  String digits = string.trim();
  if (digits.startsWith("#")) {
    digits = digits.substring(1);
    if (digits.length == 3) {
      digits = digits.split("").map((String digit) => digit * 2).join();
    }
    if (digits.length == 6) digits = "ff$digits";
    if (digits.length != 8) digits = "";
  } else if (digits.startsWith("0x") || digits.startsWith("0X")) {
    digits = digits.substring(2);
  }
  return Color(int.tryParse(digits, radix: 16) ?? 0xFFFFFFFF);
}

/// The [Orientation] named [string], or null if there is none.
Orientation? parseOrientation(String? string) =>
    _parseEnum(Orientation.values, string);

/// The [BlendMode] named [string], or null if there is none.
BlendMode? parseBlendMode(String? string) =>
    _parseEnum(BlendMode.values, string);

/// The [TileMode] named [string], or null if there is none.
TileMode? parseTileMode(String? string) => _parseEnum(TileMode.values, string);

/// Reads an alignment saved by [AlignmentToJson]: a name, for example
/// "topLeft", or "(x, y)".
///
/// Returns null if [string] is neither. For an [AlignmentDirectional], use
/// [parseAlignmentGeometry].
Alignment? parseAlignment(String? string) {
  if (string == null || string.startsWith(_directional)) return null;
  switch (string) {
    case 'topLeft':
      return Alignment.topLeft;
    case 'topCenter':
      return Alignment.topCenter;
    case 'topRight':
      return Alignment.topRight;
    case 'centerLeft':
      return Alignment.centerLeft;
    case 'center':
      return Alignment.center;
    case 'centerRight':
      return Alignment.centerRight;
    case 'bottomLeft':
      return Alignment.bottomLeft;
    case 'bottomCenter':
      return Alignment.bottomCenter;
    case 'bottomRight':
      return Alignment.bottomRight;
  }

  final (double, double)? point = _parsePoint(string);
  return point == null ? null : Alignment(point.$1, point.$2);
}

const String _directional = "AlignmentDirectional";

/// Reads the numbers between the parentheses of "(x, y)".
(double, double)? _parsePoint(String string) {
  final int start = string.indexOf("(");
  final int end = string.indexOf(")", start + 1);
  if (start < 0 || end < 0) return null;
  final List<String> values = string.substring(start + 1, end).split(",");
  if (values.length < 2) return null;
  final double? x = double.tryParse(values[0]);
  final double? y = double.tryParse(values[1]);
  return x == null || y == null ? null : (x, y);
}

/// Reads an alignment saved by [AlignmentGeometryToJson].
///
/// That is what [parseAlignment] reads, or an [AlignmentDirectional]: a name,
/// for example "topStart", or "AlignmentDirectional(x, y)".
AlignmentGeometry? parseAlignmentGeometry(String? string) {
  final AlignmentDirectional? named = directionalAlignmentsByName[string];
  if (named != null) return named;
  if (string == null || !string.startsWith(_directional)) {
    return parseAlignment(string);
  }
  final (double, double)? point = _parsePoint(string);
  return point == null ? null : AlignmentDirectional(point.$1, point.$2);
}

/// The [BoxFit] named [string], or null if there is none.
BoxFit? parseBoxFit(String? string) => _parseEnum(BoxFit.values, string);

/// The [BoxShape] named [string], or null if there is none.
BoxShape? parseBoxShape(String? string) => _parseEnum(BoxShape.values, string);

/// The [BlurStyle] named [string], or null if there is none.
BlurStyle? parseBlurStyle(String? string) =>
    _parseEnum(BlurStyle.values, string);

/// The [ImageRepeat] named [string], or null if there is none.
ImageRepeat? parseImageRepeat(String? string) =>
    _parseEnum(ImageRepeat.values, string);

/// The [FilterQuality] named [string], or null if there is none.
FilterQuality? parseFilterQuality(String? string) =>
    _parseEnum(FilterQuality.values, string);

/// The [StackFit] named [string], or null if there is none.
StackFit? parseStackFit(String? string) => _parseEnum(StackFit.values, string);

/// The [FontStyle] named [string], or null if there is none.
FontStyle? parseFontStyle(String? string) =>
    _parseEnum(FontStyle.values, string);

/// The [Axis] named [string], or null if there is none.
Axis? parseAxis(String? string) => _parseEnum(Axis.values, string);

/// The [AxisDirection] named [string], or null if there is none.
AxisDirection? parseAxisDirection(String? string) =>
    _parseEnum(AxisDirection.values, string);

/// Reads a decoration saved by [TextDecorationToJson]: a single one, for
/// example "underline", or several, for example
/// "combine([underline, lineThrough])".
///
/// Returns null if [string] is neither.
TextDecoration? parseTextDecoration(String? string) {
  if (string == null) return null;
  if (string == "none") return TextDecoration.none;
  final TextDecoration? decoration = textDecorationsByName[string];
  if (decoration != null) return decoration;

  final Match? combined = RegExp(r"^combine\(\[(.*)\]\)$").firstMatch(string);
  if (combined == null) return null;
  final List<TextDecoration> decorations = [];
  for (final String name in combined.group(1)!.split(",")) {
    final TextDecoration? decoration = textDecorationsByName[name.trim()];
    if (decoration == null) return null;
    decorations.add(decoration);
  }
  return TextDecoration.combine(decorations);
}

/// The [TextDecorationStyle] named [string], or null if there is none.
TextDecorationStyle? parseTextDecorationStyle(String? string) =>
    _parseEnum(TextDecorationStyle.values, string);

/// The [TextLeadingDistribution] named [string], or null if there is none.
TextLeadingDistribution? parseTextLeadingDistribution(String? string) =>
    _parseEnum(TextLeadingDistribution.values, string);

/// The [Clip] named [string], or null if there is none.
Clip? parseClip(String? string) => _parseEnum(Clip.values, string);

/// The one of the predefined [Curves] named [string], or null if there is none.
Curve? parseCurve(String? string) => curvesByName[string];

/// The [TextOverflow] named [string], or null if there is none.
TextOverflow? parseTextOverflow(String? string) =>
    _parseEnum(TextOverflow.values, string);

/// The [TextDirection] named [string], or null if there is none.
TextDirection? parseTextDirection(String? string) =>
    _parseEnum(TextDirection.values, string);

/// The [TextAlign] named [string], or null if there is none.
TextAlign? parseTextAlign(String? string) =>
    _parseEnum(TextAlign.values, string);

/// The [TextBaseline] named [string], or null if there is none.
TextBaseline? parseTextBaseline(String? string) =>
    _parseEnum(TextBaseline.values, string);

/// Reads a weight saved by [FontWeightToJson]: "w100" to "w900", or for
/// example "FontWeight(450)".
///
/// Returns null if [string] is neither. Weights below 100 become 100, and
/// weights above 900 become 900.
FontWeight? parseFontWeight(String? string) {
  if (string == null) return null;
  for (final FontWeight weight in FontWeight.values) {
    if (weight.toJson() == string) return weight;
  }

  final Match? match = RegExp(r"^FontWeight\((\d+)\)$").firstMatch(string);
  final int? value = int.tryParse(match?.group(1) ?? "");
  if (value == null) return null;
  // The FontWeight constructor is not public in all supported Flutter
  // versions. Where it is, lerp creates the exact weight, otherwise the
  // closest predefined one.
  return FontWeight.lerp(
      FontWeight.w100, FontWeight.w900, (value - 100) / (900 - 100));
}

/// Reads a "left,top,right,bottom" string, for example "8,0,8,0".
///
/// Returns null if it doesn't start with four numbers, and ignores what follows
/// them. The insets that [EdgeInsetsToJsonExtension] saves are read by
/// [parseEdgeInsets].
EdgeInsetsGeometry? parseEdgeInsetsGeometry(String? string) {
  if (string == null) return null;
  final List<double> values = [];
  for (final String part in string.split(",").take(4)) {
    final double? value = double.tryParse(part);
    if (value == null) return null;
    values.add(value);
  }
  if (values.length < 4) return null;
  return EdgeInsets.fromLTRB(values[0], values[1], values[2], values[3]);
}

/// The [CrossAxisAlignment] named [string], or null if there is none.
CrossAxisAlignment? parseCrossAxisAlignment(String? string) =>
    _parseEnum(CrossAxisAlignment.values, string);

/// The [MainAxisAlignment] named [string], or null if there is none.
MainAxisAlignment? parseMainAxisAlignment(String? string) =>
    _parseEnum(MainAxisAlignment.values, string);

/// The [WrapAlignment] named [string], or null if there is none.
WrapAlignment? parseWrapAlignment(String? string) =>
    _parseEnum(WrapAlignment.values, string);

/// The [WrapCrossAlignment] named [string], or null if there is none.
WrapCrossAlignment? parseWrapCrossAlignment(String? string) =>
    _parseEnum(WrapCrossAlignment.values, string);

/// The [MainAxisSize] named [string], or null if there is none.
MainAxisSize? parseMainAxisSize(String? string) =>
    _parseEnum(MainAxisSize.values, string);

/// The [VerticalDirection] named [string], or null if there is none.
VerticalDirection? parseVerticalDirection(String? string) =>
    _parseEnum(VerticalDirection.values, string);

/// The [BorderStyle] named [string], or null if there is none.
BorderStyle? parseBorderStyle(String? string) =>
    _parseEnum(BorderStyle.values, string);

/// The [StrokeJoin] named [string], or null if there is none.
StrokeJoin? parseStrokeJoin(String? string) =>
    _parseEnum(StrokeJoin.values, string);

/// The [StrokeCap] named [string], or null if there is none.
StrokeCap? parseStrokeCap(String? string) =>
    _parseEnum(StrokeCap.values, string);

/// Reads a radius saved by [RadiusToJsonExtension]. Missing values are zero.
Radius? parseRadius(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  final double x = map.number("x") ?? 0.0;
  final double y = map.number("y") ?? 0.0;
  return Radius.elliptical(x, y);
}

/// Reads a border radius saved by [BorderRadiusToJsonExtension]. Missing
/// corners are not rounded.
BorderRadius? parseBorderRadius(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  return BorderRadius.only(
    topLeft: parseRadius(map.object("topLeft")) ?? Radius.zero,
    topRight: parseRadius(map.object("topRight")) ?? Radius.zero,
    bottomLeft: parseRadius(map.object("bottomLeft")) ?? Radius.zero,
    bottomRight: parseRadius(map.object("bottomRight")) ?? Radius.zero,
  );
}

/// Reads a border radius saved by [BorderRadiusGeometryToJsonExtension].
/// Missing corners are not rounded.
///
/// Gives a [BorderRadiusDirectional] if [map] has one of its corners, for
/// example "topStart", and a [BorderRadius] otherwise.
BorderRadiusGeometry? parseBorderRadiusGeometry(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  const List<String> corners = [
    "topStart",
    "topEnd",
    "bottomStart",
    "bottomEnd"
  ];
  if (corners.every((String corner) => map[corner] == null)) {
    return parseBorderRadius(map);
  }
  return BorderRadiusDirectional.only(
    topStart: parseRadius(map.object("topStart")) ?? Radius.zero,
    topEnd: parseRadius(map.object("topEnd")) ?? Radius.zero,
    bottomStart: parseRadius(map.object("bottomStart")) ?? Radius.zero,
    bottomEnd: parseRadius(map.object("bottomEnd")) ?? Radius.zero,
  );
}

/// Reads a border side saved by [BorderSideToJsonExtension]. Missing values
/// are the defaults of [BorderSide.new]: black, 1 wide, solid and inside.
BorderSide? parseBorderSide(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  return BorderSide(
    color: parseColor(map.text("color")) ?? const Color(0xFF000000),
    width: map.number("width") ?? 1.0,
    style: parseBorderStyle(map.text("style")) ?? BorderStyle.solid,
    strokeAlign: map.number("strokeAlign") ?? BorderSide.strokeAlignInside,
  );
}

/// Reads a border saved by [BoxBorderToJsonExtension]. Missing sides are
/// [BorderSide.none].
///
/// The "type" can be left out: a map with a "start" or an "end" gives a
/// [BorderDirectional], and others give a [Border]. An empty map gives null.
BoxBorder? parseBoxBorder(Map<dynamic, dynamic>? map) {
  if (map == null || map.isEmpty) return null;
  final BorderSide top = parseBorderSide(map.object("top")) ?? BorderSide.none;
  final BorderSide bottom =
      parseBorderSide(map.object("bottom")) ?? BorderSide.none;
  final bool directional = map["start"] != null || map["end"] != null;
  if (map["type"] == "BorderDirectional" ||
      (map["type"] != "Border" && directional)) {
    return BorderDirectional(
      top: top,
      start: parseBorderSide(map.object("start")) ?? BorderSide.none,
      end: parseBorderSide(map.object("end")) ?? BorderSide.none,
      bottom: bottom,
    );
  }
  return Border(
    top: top,
    right: parseBorderSide(map.object("right")) ?? BorderSide.none,
    bottom: bottom,
    left: parseBorderSide(map.object("left")) ?? BorderSide.none,
  );
}

/// Reads a matrix saved by [Matrix4ToJson].
///
/// Returns null if [list] is not a list of sixteen numbers.
Matrix4? parseMatrix4(dynamic list) {
  if (list is! List || list.length != 16) return null;
  final List<double> values = list.map(_toDouble).nonNulls.toList();
  return values.length == 16 ? Matrix4.fromList(values) : null;
}

/// The one of the [SystemMouseCursors] named [string], or null if there is
/// none.
SystemMouseCursor? parseSystemMouseCursor(String? string) =>
    systemMouseCursorsByName[string];

/// Reads an offset saved by [OffsetToJsonExtension]. Missing values are zero.
Offset? parseOffset(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  final double dx = map.number("dx") ?? 0.0;
  final double dy = map.number("dy") ?? 0.0;
  return Offset(dx, dy);
}

/// Reads a size saved by [SizeToJsonExtension]. Missing values are zero.
Size? parseSize(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  final double width = map.number("width") ?? 0.0;
  final double height = map.number("height") ?? 0.0;
  return Size(width, height);
}

/// Reads a rectangle saved by [RectToJsonExtension]. Missing values are zero.
Rect? parseRect(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  final double left = map.number("left") ?? 0.0;
  final double right = map.number("right") ?? 0.0;
  final double top = map.number("top") ?? 0.0;
  final double bottom = map.number("bottom") ?? 0.0;
  return Rect.fromLTRB(left, top, right, bottom);
}

/// Reads insets saved by [EdgeInsetsToJsonExtension]. Missing values are zero.
EdgeInsets? parseEdgeInsets(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  final double left = map.number("left") ?? 0.0;
  final double right = map.number("right") ?? 0.0;
  final double top = map.number("top") ?? 0.0;
  final double bottom = map.number("bottom") ?? 0.0;
  return EdgeInsets.only(left: left, top: top, right: right, bottom: bottom);
}

/// Reads a filter saved by [ImageFilterToJson]: a blur or a color filter.
///
/// Returns null for anything else, such as the empty map that stands for
/// filters which can't be saved.
ImageFilter? parseImageFilter(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  if (map["type"] == "ColorFilter") return parseColorFilter(map);
  if (map["type"] != "ImageFilter") return null;
  final double? sigmaX = map.number("sigmaX");
  final double? sigmaY = map.number("sigmaY");
  if (sigmaX == null && sigmaY == null) return null;
  // A blur created without a tile mode uses a platform specific default since
  // Flutter 3.29.
  if (map["tileMode"] == "unspecified") {
    return ImageFilter.blur(sigmaX: sigmaX ?? 0, sigmaY: sigmaY ?? 0);
  }
  return ImageFilter.blur(
      sigmaX: sigmaX ?? 0,
      sigmaY: sigmaY ?? 0,
      tileMode: parseTileMode(map.text("tileMode")) ?? TileMode.clamp);
}

/// Reads a filter saved by [ColorFilterToJsonExtension]: a color with a blend
/// mode, or a matrix of twenty numbers.
///
/// Returns null for anything else, such as the empty map that stands for
/// filters which can't be saved.
ColorFilter? parseColorFilter(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  final List<double>? matrix = map.numbers("matrix");
  if (matrix != null) {
    // Flutter stops the whole app if there are not twenty.
    return matrix.length == 20 ? ColorFilter.matrix(matrix) : null;
  }
  final Color? color = parseColor(map.text("color"));
  final BlendMode? mode = parseBlendMode(map.text("mode"));
  // Without a known mode, any guess would cover or erase the image.
  return color == null || mode == null ? null : ColorFilter.mode(color, mode);
}

/// Reads an image saved by [ImageProviderToJsonExtension]: a [NetworkImage] or
/// an [AssetImage].
///
/// Returns null for anything else, such as the empty map that stands for
/// images which can't be saved.
ImageProvider? parseImageProvider(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  final String? url = map.text("url");
  final String? assetName = map.text("assetName");
  if (map["type"] == "NetworkImage" && url != null) {
    return NetworkImage(url, scale: map.number("scale") ?? 1.0);
  }
  if (map["type"] == "AssetImage" && assetName != null) {
    return AssetImage(assetName, package: map.text("package"));
  }
  return null;
}

/// Reads an image saved by [DecorationImageToJsonExtension]. Missing values
/// are the defaults of [DecorationImage.new].
///
/// Returns null if there is no image that [parseImageProvider] can read.
DecorationImage? parseDecorationImage(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  // Versions up to 0.1.2 only saved the url of a NetworkImage.
  final ImageProvider? image = parseImageProvider(
      map.object("image") ?? {"type": "NetworkImage", "url": map["url"]});
  if (image == null) return null;
  return DecorationImage(
    image: image,
    colorFilter: parseColorFilter(map.object("colorFilter")),
    fit: parseBoxFit(map.text("fit")),
    alignment:
        parseAlignmentGeometry(map.text("alignment")) ?? Alignment.center,
    centerSlice: parseRect(map.object("centerSlice")),
    repeat: parseImageRepeat(map.text("repeat")) ?? ImageRepeat.noRepeat,
    matchTextDirection: map.flag("matchTextDirection") ?? false,
    scale: map.number("scale") ?? 1.0,
    opacity: map.number("opacity") ?? 1.0,
    filterQuality:
        parseFilterQuality(map.text("filterQuality")) ?? defaultFilterQuality,
    invertColors: map.flag("invertColors") ?? false,
    isAntiAlias: map.flag("isAntiAlias") ?? false,
  );
}

/// Reads a shadow saved by [ShadowToJsonExtension]. Missing values are the
/// defaults of [Shadow.new], so a missing color is black.
Shadow? parseShadow(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  return Shadow(
    color: parseColor(map.text("color")) ?? const Color(0xFF000000),
    offset: parseOffset(map.object("offset")) ?? Offset.zero,
    blurRadius: map.number("blurRadius") ?? 0.0,
  );
}

/// Reads a [BoxShadow] saved by [ShadowToJsonExtension]. Missing values are the
/// defaults of [BoxShadow.new], so a missing color is black.
BoxShadow? parseBoxShadow(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  return BoxShadow(
    color: parseColor(map.text("color")) ?? const Color(0xFF000000),
    offset: parseOffset(map.object("offset")) ?? Offset.zero,
    blurRadius: map.number("blurRadius") ?? 0.0,
    spreadRadius: map.number("spreadRadius") ?? 0.0,
    blurStyle: parseBlurStyle(map.text("blurStyle")) ?? BlurStyle.normal,
  );
}

/// Reads a gradient saved by [GradientToJsonExtension]. Missing values are the
/// defaults of its constructor, and a missing "type" is a [LinearGradient].
///
/// Returns null if there are no "colors". A single one fills the whole box, and
/// "stops" are ignored if there is not one for each color.
Gradient? parseGradient(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  final List<Color> colors = [
    for (final dynamic color in map.list("colors") ?? const [])
      parseColor(_read(color)) ?? const Color(0xFFFFFFFF),
  ];
  if (colors.isEmpty) return null;
  if (colors.length == 1) colors.add(colors.single);
  List<double>? stops = map.numbers("stops");
  if (stops?.length != colors.length) stops = null;
  final TileMode tileMode =
      parseTileMode(map.text("tileMode")) ?? TileMode.clamp;
  final GradientTransform? transform =
      _parseGradientTransform(map.object("transform"));
  if (map["type"] == "RadialGradient") {
    return RadialGradient(
        center: parseAlignmentGeometry(map.text("center")) ?? Alignment.center,
        radius: map.number("radius") ?? 0.5,
        colors: colors,
        stops: stops,
        tileMode: tileMode,
        focal: parseAlignmentGeometry(map.text("focal")),
        focalRadius: map.number("focalRadius") ?? 0.0,
        transform: transform);
  } else if (map["type"] == "SweepGradient") {
    return SweepGradient(
        center: parseAlignmentGeometry(map.text("center")) ?? Alignment.center,
        startAngle: map.number("startAngle") ?? 0.0,
        endAngle: map.number("endAngle") ?? math.pi * 2,
        colors: colors,
        stops: stops,
        tileMode: tileMode,
        transform: transform);
  } else {
    return LinearGradient(
        begin:
            parseAlignmentGeometry(map.text("begin")) ?? Alignment.centerLeft,
        end: parseAlignmentGeometry(map.text("end")) ?? Alignment.centerRight,
        colors: colors,
        stops: stops,
        tileMode: tileMode,
        transform: transform);
  }
}

GradientTransform? _parseGradientTransform(Map<dynamic, dynamic>? map) {
  if (map == null || map["type"] != "GradientRotation") return null;
  return GradientRotation(map.number("radians") ?? 0.0);
}

/// Reads a decoration saved by [BoxDecorationToJsonExtension].
BoxDecoration? parseBoxDecoration(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  final Color? color = parseColor(map.text("color"));
  final Gradient? gradient = parseGradient(map.object("gradient"));
  return BoxDecoration(
    color: color,
    gradient: gradient,
    image: parseDecorationImage(map.object("image")),
    border: parseBoxBorder(map.object("border")),
    borderRadius: parseBorderRadiusGeometry(map.object("borderRadius")),
    boxShadow: map.objects("boxShadow", parseBoxShadow),
    // There has to be something to blend.
    backgroundBlendMode: color == null && gradient == null
        ? null
        : parseBlendMode(map.text("backgroundBlendMode")),
    shape: parseBoxShape(map.text("shape")) ?? BoxShape.rectangle,
  );
}

/// Reads a text style saved by [TextStyleToJsonExtension].
///
/// A missing font style becomes [FontStyle.normal], every other missing value
/// stays unset. Font features and variations need a name with four letters.
TextStyle? parseTextStyle(Map<dynamic, dynamic>? map) {
  if (map == null) return null;
  return TextStyle(
    inherit: map.flag("inherit") ?? true,
    color: parseColor(map.text("color")),
    backgroundColor: parseColor(map.text("backgroundColor")),
    fontSize: map.number("fontSize"),
    fontWeight: parseFontWeight(map.text("fontWeight")),
    fontStyle: parseFontStyle(map.text("fontStyle")) ?? FontStyle.normal,
    letterSpacing: map.number("letterSpacing"),
    wordSpacing: map.number("wordSpacing"),
    textBaseline: parseTextBaseline(map.text("textBaseline")),
    height: map.number("height"),
    leadingDistribution:
        parseTextLeadingDistribution(map.text("leadingDistribution")),
    shadows: map.objects("shadows", parseShadow),
    fontFeatures: map.objects("fontFeatures", (Map<dynamic, dynamic>? map) {
      final String? feature = map?.text("feature");
      if (feature?.length != 4) return null;
      return FontFeature(feature!, map?.number("value")?.toInt() ?? 1);
    }),
    fontVariations: map.objects("fontVariations", (Map<dynamic, dynamic>? map) {
      final String? axis = map?.text("axis");
      if (axis?.length != 4) return null;
      return FontVariation(axis!, map?.number("value") ?? 0.0);
    }),
    decoration: parseTextDecoration(map.text("decoration")),
    decorationColor: parseColor(map.text("decorationColor")),
    decorationStyle: parseTextDecorationStyle(map.text("decorationStyle")),
    decorationThickness: map.number("decorationThickness"),
    fontFamily: map.text("fontFamily"),
    fontFamilyFallback:
        map.list("fontFamilyFallback")?.whereType<String>().toList(),
    overflow: parseTextOverflow(map.text("overflow")),
  );
}
