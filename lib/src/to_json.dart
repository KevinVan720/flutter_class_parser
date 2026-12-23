import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'named_values.dart';
import 'parse_json.dart';

/// Helpers for building JSON maps.
extension MapToJsonTypeExtension<K, V> on Map<K, V> {
  /// The map itself, which can be encoded as it is.
  dynamic toJson() => this;

  /// Sets [key] to [value], unless [value] is null.
  ///
  /// Properties that are not set are left out of the JSON to save space. The
  /// parsers read a missing key like null.
  void updateNotNull(K key, V value) {
    if (value != null) this[key] = value;
  }
}

/// Saves a [Color], see [parseColor].
extension ColorToJson on Color {
  /// Eight lower case hex digits for alpha, red, green and blue, for example
  /// "ff2196f3".
  ///
  /// Colors of a wider color space are converted to sRGB.
  String toJson() {
    final Color color = _toSrgb(this);
    return [
      for (final double channel in [color.a, color.r, color.g, color.b])
        (channel * 255.0)
            .round()
            .clamp(0, 255)
            .toRadixString(16)
            .padLeft(2, "0"),
    ].join();
  }
}

/// Converts a Display P3 color to sRGB, which has the same white and the same
/// gamma curve.
///
/// Color.withValues can do that too, but gives wrong colors before Flutter 3.44:
/// grays turn green.
Color _toSrgb(Color color) {
  if (color.colorSpace != ColorSpace.displayP3) return color;
  double toLinear(double value) => value <= 0.04045
      ? value / 12.92
      : math.pow((value + 0.055) / 1.055, 2.4).toDouble();
  double fromLinear(double value) => value <= 0.0031308
      ? value * 12.92
      : 1.055 * math.pow(value, 1 / 2.4).toDouble() - 0.055;
  final double r = toLinear(color.r);
  final double g = toLinear(color.g);
  final double b = toLinear(color.b);
  return Color.from(
    alpha: color.a,
    red: fromLinear(r + 0.2249402 * (r - g)),
    green: fromLinear(g + 0.0420570 * (g - r)),
    blue: fromLinear(b + 0.0196376 * (b - r) + 0.0786507 * (b - g)),
  );
}

/// A number that can be encoded. JSON has no infinity, so that becomes text.
Object _number(double value) => value.isFinite ? value : value.toString();

/// Saves an [Orientation], see [parseOrientation].
extension OrientationToJson on Orientation {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [BlendMode], see [parseBlendMode].
extension BlendModeToJson on BlendMode {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [TileMode], see [parseTileMode].
extension TileModeToJson on TileMode {
  /// The name of the value.
  String toJson() => name;
}

/// Saves an [Alignment], see [parseAlignment].
extension AlignmentToJson on Alignment {
  /// The name of a predefined alignment, for example "topLeft", and "(x, y)"
  /// for others, for example "(0.1, 0.2)".
  String toJson() {
    return switch ((x, y)) {
      (-1.0, -1.0) => "topLeft",
      (0.0, -1.0) => "topCenter",
      (1.0, -1.0) => "topRight",
      (-1.0, 0.0) => "centerLeft",
      (0.0, 0.0) => "center",
      (1.0, 0.0) => "centerRight",
      (-1.0, 1.0) => "bottomLeft",
      (0.0, 1.0) => "bottomCenter",
      (1.0, 1.0) => "bottomRight",
      _ => "(${_alignmentComponentToJson(x)}, ${_alignmentComponentToJson(y)})",
    };
  }
}

/// Saves an [AlignmentGeometry], see [parseAlignmentGeometry].
extension AlignmentGeometryToJson on AlignmentGeometry {
  /// For an [Alignment] the same as [AlignmentToJson.toJson].
  ///
  /// An [AlignmentDirectional] is saved by name, for example "topStart", or as
  /// for example "AlignmentDirectional(0.1, 0.2)". A sum of both kinds, which
  /// Flutter also makes while it animates from one to the other, is saved the
  /// way it looks in left-to-right text.
  String toJson() {
    final AlignmentGeometry alignment = this;
    if (alignment is! AlignmentDirectional || alignment.start == 0) {
      return alignment.resolve(TextDirection.ltr).toJson();
    }
    for (final MapEntry<String, AlignmentDirectional> entry
        in directionalAlignmentsByName.entries) {
      if (entry.value == alignment) return entry.key;
    }
    return "AlignmentDirectional(${_alignmentComponentToJson(alignment.start)},"
        " ${_alignmentComponentToJson(alignment.y)})";
  }
}

/// Formats a value with one decimal like [Alignment.toString] does, so the
/// output stays the same as in older versions, unless that would lose
/// precision.
String _alignmentComponentToJson(double value) {
  final String fixed = value.toStringAsFixed(1);
  return double.parse(fixed) == value ? fixed : value.toString();
}

/// Saves a [BoxFit], see [parseBoxFit].
extension BoxFitToJson on BoxFit {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [BoxShape], see [parseBoxShape].
extension BoxShapeToJson on BoxShape {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [BlurStyle], see [parseBlurStyle].
extension BlurStyleToJson on BlurStyle {
  /// The name of the value.
  String toJson() => name;
}

/// Saves an [ImageRepeat], see [parseImageRepeat].
extension ImageRepeatToJson on ImageRepeat {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [FilterQuality], see [parseFilterQuality].
extension FilterQualityToJson on FilterQuality {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [StackFit], see [parseStackFit].
extension StackFitToJson on StackFit {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [FontWeight], see [parseFontWeight].
extension FontWeightToJson on FontWeight {
  /// "w100" to "w900" for the predefined weights, and for example
  /// "FontWeight(450)" for the others, which variable fonts support.
  ///
  /// Like [FontWeight.toString], FontWeight(1000) is saved as "w900".
  String toJson() {
    if (value % 100 != 0) return "FontWeight($value)";
    return "w${(value ~/ 100).clamp(1, 9) * 100}";
  }
}

/// Saves a [FontStyle], see [parseFontStyle].
extension FontStyleToJson on FontStyle {
  /// The name of the value.
  String toJson() => name;
}

/// Saves an [Axis], see [parseAxis].
extension AxisToJson on Axis {
  /// The name of the value.
  String toJson() => name;
}

/// Saves an [AxisDirection], see [parseAxisDirection].
extension AxisDirectionToJson on AxisDirection {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [TextOverflow], see [parseTextOverflow].
extension TextOverflowToJson on TextOverflow {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [TextDecoration], see [parseTextDecoration].
extension TextDecorationToJson on TextDecoration {
  /// The name of a single decoration, for example "underline", or for example
  /// "combine([underline, lineThrough])" for several.
  String toJson() {
    final List<String> names = [
      for (final MapEntry<String, TextDecoration> entry
          in textDecorationsByName.entries)
        if (contains(entry.value)) entry.key,
    ];
    if (names.isEmpty) return "none";
    if (names.length == 1) return names.single;
    return "combine([${names.join(", ")}])";
  }
}

/// Saves a [TextDirection], see [parseTextDirection].
extension TextDirectionToJson on TextDirection {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [TextDecorationStyle], see [parseTextDecorationStyle].
extension TextDecorationStyleToJson on TextDecorationStyle {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [TextLeadingDistribution], see [parseTextLeadingDistribution].
extension TextLeadingDistributionToJson on TextLeadingDistribution {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [Clip], see [parseClip].
extension ClipToJson on Clip {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [Curve], see [parseCurve].
extension CurveToJson on Curve {
  /// The name of one of the [Curves], for example "easeInOut".
  ///
  /// Other curves can't be saved and give an empty string.
  String toJson() {
    for (final MapEntry<String, Curve> entry in curvesByName.entries) {
      if (entry.value == this) return entry.key;
    }
    return "";
  }
}

/// Saves a [TextAlign], see [parseTextAlign].
extension TextAlignToJson on TextAlign {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [MainAxisAlignment], see [parseMainAxisAlignment].
extension MainAxisAlignmentToJson on MainAxisAlignment {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [CrossAxisAlignment], see [parseCrossAxisAlignment].
extension CrossAxisAlignmentToJson on CrossAxisAlignment {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [WrapAlignment], see [parseWrapAlignment].
extension WrapAlignmentToJson on WrapAlignment {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [WrapCrossAlignment], see [parseWrapCrossAlignment].
extension WrapCrossAlignmentToJson on WrapCrossAlignment {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [MainAxisSize], see [parseMainAxisSize].
extension MainAxisSizeToJson on MainAxisSize {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [TextBaseline], see [parseTextBaseline].
extension TextBaselineToJson on TextBaseline {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [VerticalDirection], see [parseVerticalDirection].
extension VerticalDirectionToJson on VerticalDirection {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [BorderStyle], see [parseBorderStyle].
extension BorderStyleToJson on BorderStyle {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [StrokeJoin], see [parseStrokeJoin].
extension StrokeJoinToJson on StrokeJoin {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [StrokeCap], see [parseStrokeCap].
extension StrokeCapToJson on StrokeCap {
  /// The name of the value.
  String toJson() => name;
}

/// Saves a [Matrix4], see [parseMatrix4].
extension Matrix4ToJson on Matrix4 {
  /// Its sixteen values, column by column.
  List<double> toJson() => storage.toList();
}

/// Saves a [SystemMouseCursor], see [parseSystemMouseCursor].
extension SystemMouseCursorsToJson on SystemMouseCursor {
  /// The name of one of the [SystemMouseCursors], for example "click".
  ///
  /// Other cursors can't be saved and give an empty string.
  String toJson() => systemMouseCursorsByName[kind] == this ? kind : "";
}

/// Saves an [Offset], see [parseOffset].
extension OffsetToJsonExtension on Offset {
  /// A map with "dx" and "dy".
  Map<String, dynamic> toJson() => {"dx": _number(dx), "dy": _number(dy)};
}

/// Saves a [Size], see [parseSize].
extension SizeToJsonExtension on Size {
  /// A map with "width" and "height".
  Map<String, dynamic> toJson() =>
      {"width": _number(width), "height": _number(height)};
}

/// Saves a [Rect], see [parseRect].
extension RectToJsonExtension on Rect {
  /// A map with "left", "right", "top" and "bottom".
  Map<String, dynamic> toJson() {
    return {
      "left": _number(left),
      "right": _number(right),
      "top": _number(top),
      "bottom": _number(bottom),
    };
  }
}

/// Saves [EdgeInsets], see [parseEdgeInsets].
extension EdgeInsetsToJsonExtension on EdgeInsets {
  /// A map with "left", "right", "top" and "bottom".
  Map<String, dynamic> toJson() =>
      {"left": left, "right": right, "top": top, "bottom": bottom};
}

/// Saves a [Radius], see [parseRadius].
extension RadiusToJsonExtension on Radius {
  /// A map with "x" and "y".
  Map<String, dynamic> toJson() => {"x": _number(x), "y": _number(y)};

  /// The same as [parseRadius].
  static Radius? fromJson(Map<String, dynamic> map) => parseRadius(map);
}

/// Saves a [BorderRadius], see [parseBorderRadius].
extension BorderRadiusToJsonExtension on BorderRadius {
  /// A map with "topLeft", "topRight", "bottomLeft" and "bottomRight".
  Map<String, dynamic> toJson() {
    return {
      "topLeft": topLeft.toJson(),
      "topRight": topRight.toJson(),
      "bottomLeft": bottomLeft.toJson(),
      "bottomRight": bottomRight.toJson(),
    };
  }
}

/// Saves a [BorderRadiusGeometry], see [parseBorderRadiusGeometry].
extension BorderRadiusGeometryToJsonExtension on BorderRadiusGeometry {
  /// For a [BorderRadius] the same as [BorderRadiusToJsonExtension.toJson].
  ///
  /// A [BorderRadiusDirectional] gives a map with "topStart", "topEnd",
  /// "bottomStart" and "bottomEnd". A sum of both kinds, which Flutter also
  /// makes while it animates from one to the other, is saved the way it looks
  /// in left-to-right text.
  Map<String, dynamic> toJson() {
    final BorderRadiusGeometry radius = this;
    if (radius is! BorderRadiusDirectional) {
      return radius.resolve(TextDirection.ltr).toJson();
    }
    return {
      "topStart": radius.topStart.toJson(),
      "topEnd": radius.topEnd.toJson(),
      "bottomStart": radius.bottomStart.toJson(),
      "bottomEnd": radius.bottomEnd.toJson(),
    };
  }
}

/// Saves a [BorderSide], see [parseBorderSide].
extension BorderSideToJsonExtension on BorderSide {
  /// A map with "color", "width" and "style", and "strokeAlign" if the side is
  /// not drawn inside.
  Map<String, dynamic> toJson() {
    return {
      "color": color.toJson(),
      "width": width,
      "style": style.toJson(),
      if (strokeAlign != BorderSide.strokeAlignInside)
        "strokeAlign": strokeAlign,
    };
  }
}

/// Saves a [BoxBorder], see [parseBoxBorder].
extension BoxBorderToJsonExtension on BoxBorder {
  /// A map with the "type" and the sides that are not [BorderSide.none]: "top",
  /// "right", "bottom" and "left" of a [Border], or "top", "start", "end" and
  /// "bottom" of a [BorderDirectional].
  ///
  /// Other borders can't be saved and give an empty map.
  Map<String, dynamic> toJson() {
    final BoxBorder border = this;
    final Map<String, BorderSide> sides;
    if (border is Border) {
      sides = {
        "top": border.top,
        "right": border.right,
        "bottom": border.bottom,
        "left": border.left,
      };
    } else if (border is BorderDirectional) {
      sides = {
        "top": border.top,
        "start": border.start,
        "end": border.end,
        "bottom": border.bottom,
      };
    } else {
      return {};
    }
    return {
      "type": border is Border ? "Border" : "BorderDirectional",
      for (final MapEntry<String, BorderSide> side in sides.entries)
        if (side.value != BorderSide.none) side.key: side.value.toJson(),
    };
  }
}

/// Saves a [Gradient], see [parseGradient].
extension GradientToJsonExtension on Gradient {
  /// A map with all properties of a [LinearGradient], [RadialGradient] or
  /// [SweepGradient].
  ///
  /// The only transform that can be saved is a [GradientRotation]. A gradient of
  /// another class only keeps its colors and stops, and is loaded as a
  /// [LinearGradient].
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> rst = {};

    rst.updateNotNull("stops", stops);
    rst["colors"] = [for (final Color color in colors) color.toJson()];
    final Gradient gradient = this;
    if (gradient is LinearGradient) {
      rst["type"] = "LinearGradient";
      rst["begin"] = gradient.begin.toJson();
      rst["end"] = gradient.end.toJson();
      rst["tileMode"] = gradient.tileMode.toJson();
    } else if (gradient is RadialGradient) {
      rst["type"] = "RadialGradient";
      rst["center"] = gradient.center.toJson();
      rst["radius"] = gradient.radius;
      rst["tileMode"] = gradient.tileMode.toJson();
      rst.updateNotNull("focal", gradient.focal?.toJson());
      if (gradient.focalRadius != 0) rst["focalRadius"] = gradient.focalRadius;
    } else if (gradient is SweepGradient) {
      rst["type"] = "SweepGradient";
      rst["center"] = gradient.center.toJson();
      rst["startAngle"] = gradient.startAngle;
      rst["endAngle"] = gradient.endAngle;
      rst["tileMode"] = gradient.tileMode.toJson();
    }
    final GradientTransform? transform = this.transform;
    if (transform is GradientRotation) {
      rst["transform"] = {
        "type": "GradientRotation",
        "radians": transform.radians,
      };
    }

    return rst;
  }
}

/// Saves an [ImageFilter], see [parseImageFilter].
///
/// Flutter keeps the values of filters private. Before Flutter 3.41, blurs and
/// color matrices can only be saved in debug builds and on the web.
extension ImageFilterToJson on ImageFilter {
  /// Supports [ImageFilter.blur], without the `bounds` of newer Flutter versions,
  /// and what [ColorFilterToJsonExtension] supports.
  ///
  /// Other filters can't be saved and give an empty map.
  Map<String, dynamic> toJson() {
    final ImageFilter filter = this;
    if (filter is ColorFilter) return filter.toJson();

    final Match? blur = RegExp(
            r"^(?:ImageFilter\.)?blur\(\s*([^,\s]+)\s*,\s*([^,\s]+)\s*,\s*(\w+)")
        .firstMatch(_describe(filter));
    if (blur == null) return {};
    return {
      "sigmaX": double.tryParse(blur.group(1)!) ?? 0,
      "sigmaY": double.tryParse(blur.group(2)!) ?? 0,
      "tileMode": blur.group(3),
      "type": "ImageFilter",
    };
  }
}

/// Saves a [ColorFilter], see [parseColorFilter].
extension ColorFilterToJsonExtension on ColorFilter {
  /// Supports [ColorFilter.mode] and [ColorFilter.matrix], see
  /// [ImageFilterToJson] for matrices in older Flutter versions.
  ///
  /// Other filters can't be saved and give an empty map.
  Map<String, dynamic> toJson() {
    if (_readMode(this) case (final Color color, final BlendMode mode)) {
      return {
        "color": color.toJson(),
        "mode": mode.toJson(),
        "type": "ColorFilter",
      };
    }
    final List<double>? matrix = RegExp(r"^ColorFilter\.matrix\(\[([^\]]*)\]")
        .firstMatch(_describe(this))
        ?.group(1)!
        .split(",")
        .map(double.tryParse)
        .nonNulls
        .toList();
    if (matrix == null || matrix.length != 20) return {};
    return {"matrix": matrix, "type": "ColorFilter"};
  }
}

/// The values of a filter as text, for example
/// "ImageFilter.blur(2.0, 3.0, clamp)" or "blur(2.0, 3.0, clamp)".
String _describe(ImageFilter filter) {
  try {
    // Flutter has this getter since 3.41. Release builds keep it, but remove
    // the toString() of everything in dart:ui.
    return (filter as dynamic).debugShortDescription as String;
  } on NoSuchMethodError {
    return filter.toString();
  }
}

/// The color and the blend mode of a [ColorFilter.mode], or null for other
/// filters.
///
/// The text of a filter doesn't have the right color in dark mode, and none in
/// release builds. Comparing filters compares their colors, which is a way to get
/// the real one.
(Color, BlendMode)? _readMode(ColorFilter filter) {
  final _AnyColor any = _AnyColor();
  for (final BlendMode mode in BlendMode.values) {
    if (filter == ColorFilter.mode(any, mode)) return (any.other!, mode);
  }
  if (!kIsWeb) return null;
  // Before Flutter 3.38, filters can't be compared on the web. Their values are
  // public there.
  final dynamic values = filter;
  final Color? color = values.color;
  return color == null ? null : (color, values.blendMode as BlendMode);
}

/// A color that equals every other one, and remembers it.
class _AnyColor extends Color {
  _AnyColor() : super(0);

  Color? other;

  @override
  bool operator ==(Object other) {
    this.other = other as Color;
    return true;
  }

  @override
  int get hashCode => 0;
}

/// Saves an [ImageProvider], see [parseImageProvider].
extension ImageProviderToJsonExtension on ImageProvider {
  /// Supports [NetworkImage], without its headers, and [AssetImage].
  ///
  /// Other providers can't be saved and give an empty map.
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> rst = {};
    final ImageProvider image = this;
    if (image is NetworkImage) {
      rst["type"] = "NetworkImage";
      rst["url"] = image.url;
      rst["scale"] = image.scale;
    }
    if (image is AssetImage) {
      rst["type"] = "AssetImage";
      rst["assetName"] = image.assetName;
      rst["package"] = image.package;
    }
    return rst;
  }
}

/// Saves a [Shadow] or a [BoxShadow], see [parseShadow] and [parseBoxShadow].
extension ShadowToJsonExtension on Shadow {
  /// A map with "color", "offset" and "blurRadius".
  ///
  /// A [BoxShadow] also has a "spreadRadius", and a "blurStyle" if it is not
  /// [BlurStyle.normal].
  Map<String, dynamic> toJson() {
    final Shadow shadow = this;
    return {
      "color": color.toJson(),
      "offset": offset.toJson(),
      "blurRadius": blurRadius,
      if (shadow is BoxShadow) ...{
        "spreadRadius": shadow.spreadRadius,
        if (shadow.blurStyle != BlurStyle.normal)
          "blurStyle": shadow.blurStyle.toJson(),
      },
    };
  }
}

/// Saves a [DecorationImage], see [parseDecorationImage].
extension DecorationImageToJsonExtension on DecorationImage {
  /// A map with all properties except [DecorationImage.onError] and the
  /// `placeholder` of newer Flutter versions.
  ///
  /// The image, the color filter, the fit, the alignment, the repeat and the
  /// scale are always there if they are set, the others only if they are not at
  /// their default.
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> rst = {};
    rst["image"] = image.toJson();
    rst.updateNotNull("colorFilter", colorFilter?.toJson());
    rst.updateNotNull("fit", fit?.toJson());
    rst["alignment"] = alignment.toJson();
    rst["repeat"] = repeat.toJson();
    rst["scale"] = scale;
    rst.updateNotNull("centerSlice", centerSlice?.toJson());
    if (matchTextDirection) rst["matchTextDirection"] = true;
    if (opacity != 1.0) rst["opacity"] = opacity;
    if (filterQuality != defaultFilterQuality) {
      rst["filterQuality"] = filterQuality.toJson();
    }
    if (invertColors) rst["invertColors"] = true;
    if (isAntiAlias) rst["isAntiAlias"] = true;

    return rst;
  }
}

/// Saves a [BoxDecoration], see [parseBoxDecoration].
extension BoxDecorationToJsonExtension on BoxDecoration {
  /// A map with the properties that are set.
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> rst = {};
    rst.updateNotNull("color", color?.toJson());
    rst.updateNotNull("gradient", gradient?.toJson());
    rst.updateNotNull("image", image?.toJson());
    rst.updateNotNull("border", border?.toJson());
    rst.updateNotNull("borderRadius", borderRadius?.toJson());
    rst.updateNotNull("boxShadow",
        boxShadow?.map((BoxShadow shadow) => shadow.toJson()).toList());
    rst.updateNotNull("backgroundBlendMode", backgroundBlendMode?.toJson());
    if (shape != BoxShape.rectangle) rst["shape"] = shape.toJson();
    return rst;
  }
}

/// Saves a [TextStyle], see [parseTextStyle].
extension TextStyleToJsonExtension on TextStyle {
  /// A map with the properties that are set.
  ///
  /// The [TextStyle.foreground] and [TextStyle.background] paints and the
  /// [TextStyle.locale] can't be saved and are left out.
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> rst = {};
    rst.updateNotNull("color", color?.toJson());
    rst.updateNotNull("backgroundColor", backgroundColor?.toJson());
    rst.updateNotNull("fontSize", fontSize);
    rst.updateNotNull("fontWeight", fontWeight?.toJson());
    rst.updateNotNull("fontStyle", fontStyle?.toJson());
    rst.updateNotNull("letterSpacing", letterSpacing);
    rst.updateNotNull("wordSpacing", wordSpacing);
    rst.updateNotNull("textBaseline", textBaseline?.toJson());
    rst.updateNotNull("height", height);
    rst.updateNotNull("decoration", decoration?.toJson());
    rst.updateNotNull("decorationColor", decorationColor?.toJson());
    rst.updateNotNull("decorationStyle", decorationStyle?.toJson());
    rst.updateNotNull("decorationThickness", decorationThickness);
    rst.updateNotNull("fontFamily", fontFamily);
    rst.updateNotNull("fontFamilyFallback", fontFamilyFallback);
    rst.updateNotNull("leadingDistribution", leadingDistribution?.toJson());
    rst.updateNotNull("overflow", overflow?.toJson());
    rst.updateNotNull(
        "shadows", shadows?.map((Shadow shadow) => shadow.toJson()).toList());
    rst.updateNotNull(
        "fontFeatures",
        fontFeatures
            ?.map((FontFeature e) => {"feature": e.feature, "value": e.value})
            .toList());
    rst.updateNotNull(
        "fontVariations",
        fontVariations
            ?.map((FontVariation e) => {"axis": e.axis, "value": e.value})
            .toList());
    if (!inherit) rst["inherit"] = false;

    return rst;
  }
}
