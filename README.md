# flutter_class_parser

[![pub package](https://img.shields.io/pub/v/flutter_class_parser.svg)](https://pub.dev/packages/flutter_class_parser)
[![CI](https://github.com/KevinVan720/flutter_class_parser/actions/workflows/ci.yml/badge.svg)](https://github.com/KevinVan720/flutter_class_parser/actions/workflows/ci.yml)

Save Flutter's colors, gradients, borders, shadows, text styles and other UI data classes as JSON, and load them again.

![A card next to the JSON it is made from](https://raw.githubusercontent.com/KevinVan720/flutter_class_parser/main/screenshots/playground.png)

* **For themes and editors:** load the look of an app from a server, or save what somebody made in it.
* **Easy to write by hand:** colors can be `"#ff8a00"`, and whatever is missing gets its default.
* **Old files keep working:** new versions still read the JSON of all earlier ones.
* **No dependency on a design library:** use it with `package:flutter/material.dart` or `package:material_ui`.

## Getting started

Everything is saved with `toJson()`, and loaded with a function that is named after the class:

```dart
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_class_parser/flutter_class_parser.dart';

const gradient = LinearGradient(
  colors: [Color(0xffff8a00), Color(0xffe52e71)],
);

final String saved = json.encode(gradient.toJson());
final Gradient? loaded = parseGradient(json.decode(saved));
```

## Recipes

### A class of your own

```dart
class CardLook {
  const CardLook({required this.decoration, required this.textStyle});

  factory CardLook.fromJson(Map<String, dynamic> json) {
    return CardLook(
      decoration: parseBoxDecoration(json['decoration']) ?? const BoxDecoration(),
      textStyle: parseTextStyle(json['textStyle']) ?? const TextStyle(),
    );
  }

  final BoxDecoration decoration;
  final TextStyle textStyle;

  Map<String, dynamic> toJson() => {
        'decoration': decoration.toJson(),
        'textStyle': textStyle.toJson(),
      };
}
```

### JSON written by hand

Leave out whatever should have its default:

```dart
final look = CardLook.fromJson(json.decode('''
{
  "decoration": {
    "gradient": {"colors": ["#ff8a00", "#e52e71"], "begin": "topLeft", "end": "bottomRight"},
    "borderRadius": {"topLeft": {"x": 24, "y": 24}, "bottomRight": {"x": 24, "y": 24}},
    "boxShadow": [{"color": "#66e52e71", "offset": {"dy": 8}, "blurRadius": 24}]
  },
  "textStyle": {"color": "#fff", "fontSize": 28, "fontWeight": "w700"}
}
'''));
```

### Colors

| JSON | Color |
| --- | --- |
| `"ff2196f3"` or `"0xff2196f3"` | `Color(0xff2196f3)`, which is what `toJson()` writes |
| `"#2196f3"` or `"#29f"` | Opaque, like in CSS |
| `"#802196f3"` | With alpha, which comes first like in Dart |
| `"2196f3"` | Transparent, like `Color(0x2196f3)`: don't forget the `#` |

## Supported classes

| Class | JSON |
| --- | --- |
| `Color` | `"ff2196f3"` |
| `Alignment`, `AlignmentDirectional` | `"topLeft"`, `"topStart"` or `"(0.1, 0.2)"` |
| `FontWeight` | `"w700"` |
| `TextDecoration` | `"underline"` or `"combine([underline, overline])"` |
| `Curve`, `SystemMouseCursor` | Its name in `Curves` or `SystemMouseCursors`: `"easeInOut"`, `"click"` |
| `Offset`, `Size`, `Rect`, `EdgeInsets`, `Radius` | `{"dx": 1.0, "dy": 2.0}` |
| `Matrix4` | A list of 16 numbers |
| `BorderRadius`, `BorderRadiusDirectional` | `{"topLeft": {"x": 8.0, "y": 8.0}, …}` |
| `BorderSide`, `Border`, `BorderDirectional` | `{"type": "Border", "top": {"color": "ff000000", "width": 1.0, "style": "solid"}}` |
| `Shadow`, `BoxShadow` | `{"color": "ff000000", "offset": {"dx": 0.0, "dy": 2.0}, "blurRadius": 4.0}` |
| `LinearGradient`, `RadialGradient`, `SweepGradient` | `{"type": "LinearGradient", "colors": ["ffff0000", "ff0000ff"], …}` |
| `ColorFilter`, `ImageFilter` | `{"type": "ColorFilter", "color": "ff2196f3", "mode": "srcOver"}` |
| `NetworkImage`, `AssetImage`, `DecorationImage` | `{"type": "NetworkImage", "url": "https://…", "scale": 1.0}` |
| `BoxDecoration`, `TextStyle` | The properties that are set |

These enums are saved by name, for example `"srcOver"`: `Axis`, `AxisDirection`, `BlendMode`, `BlurStyle`, `BorderStyle`, `BoxFit`, `BoxShape`, `Clip`, `CrossAxisAlignment`, `FilterQuality`, `FontStyle`, `ImageRepeat`, `MainAxisAlignment`, `MainAxisSize`, `Orientation`, `StackFit`, `StrokeCap`, `StrokeJoin`, `TextAlign`, `TextBaseline`, `TextDecorationStyle`, `TextDirection`, `TextLeadingDistribution`, `TextOverflow`, `TileMode`, `VerticalDirection`, `WrapAlignment`, `WrapCrossAlignment`.

Classes that also have a directional version are loaded with `parseAlignmentGeometry`, `parseBorderRadiusGeometry` and `parseBoxBorder`. `parseAlignment` and `parseBorderRadius` only know the plain one.

A `BoxShadow` is loaded with `parseBoxShadow`. `parseShadow` leaves out what a plain `Shadow` doesn't have.

## Good to know

* **Mistakes in the JSON:** a name that doesn't exist or a value of the wrong type counts as missing, so the rest still loads. A color that can't be read is white.
* **Text without a font style** is loaded as `FontStyle.normal`, so it is upright even inside italic text.
* **Not everything has a JSON.** These are left out:
  * curves, cursors, borders and gradient transforms of your own; a gradient class of your own is loaded as a `LinearGradient`
  * images other than `NetworkImage` and `AssetImage`, the `headers` of a `NetworkImage`, and the `placeholder` and `onError` of a `DecorationImage`
  * image filters other than a blur, the `bounds` of a blur, and the two gamma color filters
  * the `foreground`, `background` and `locale` of a `TextStyle`
  * `EdgeInsetsDirectional`
* **Flutter before 3.41:** release builds for phones and desktop can't save blurs and color matrices, only load them. Flutter has no way to read their values there.
* **Your own `toJson`:** if you have an extension for the same class, hide the one of this package: `import '…' hide BorderSideToJsonExtension;`.

## More

* The [example](https://github.com/KevinVan720/flutter_class_parser/tree/main/example) is a playground where you edit the JSON of a card and see it change.
* The [API reference](https://pub.dev/documentation/flutter_class_parser/latest/) describes the JSON of each class.
* Issues and pull requests are welcome on [GitHub](https://github.com/KevinVan720/flutter_class_parser/issues).
