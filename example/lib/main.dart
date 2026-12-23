import 'dart:convert';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_class_parser/flutter_class_parser.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'flutter_class_parser example',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.indigo),
      darkTheme: ThemeData(
        colorSchemeSeed: Colors.indigo,
        brightness: Brightness.dark,
      ),
      home: const PlaygroundPage(),
    );
  }
}

/// How a card looks. An app could save this, or load it from a server.
class CardLook {
  const CardLook({
    this.decoration = const BoxDecoration(),
    this.textStyle = const TextStyle(),
  });

  /// Whatever is missing in [json] stays at its default.
  factory CardLook.fromJson(Map<String, dynamic> json) {
    return CardLook(
      decoration:
          parseBoxDecoration(json['decoration']) ?? const BoxDecoration(),
      textStyle: parseTextStyle(json['textStyle']) ?? const TextStyle(),
    );
  }

  final BoxDecoration decoration;
  final TextStyle textStyle;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'decoration': decoration.toJson(),
      'textStyle': textStyle.toJson(),
    };
  }
}

/// The looks to start from.
const Map<String, CardLook> looks = <String, CardLook>{
  'Sunset': CardLook(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: <Color>[Color(0xffff8a00), Color(0xffe52e71)],
      ),
      borderRadius: BorderRadius.all(Radius.circular(24)),
      boxShadow: <BoxShadow>[
        BoxShadow(
          color: Color(0x66e52e71),
          offset: Offset(0, 8),
          blurRadius: 24,
        ),
      ],
    ),
    textStyle: TextStyle(
      color: Color(0xffffffff),
      fontSize: 28,
      fontWeight: FontWeight.w700,
    ),
  ),
  'Poster': CardLook(
    decoration: BoxDecoration(
      color: Color(0xffffe600),
      border: Border.fromBorderSide(BorderSide(width: 4)),
      boxShadow: <BoxShadow>[BoxShadow(offset: Offset(8, 8))],
    ),
    textStyle: TextStyle(
      color: Color(0xff000000),
      fontSize: 28,
      fontWeight: FontWeight.w900,
      letterSpacing: 2,
    ),
  ),
  'Neon': CardLook(
    decoration: BoxDecoration(
      color: Color(0xff0b1020),
      border: Border.fromBorderSide(
        BorderSide(color: Color(0xff22d3ee), width: 2),
      ),
      borderRadius: BorderRadius.all(Radius.circular(12)),
      boxShadow: <BoxShadow>[
        BoxShadow(color: Color(0xff22d3ee), blurRadius: 16, spreadRadius: 1),
      ],
    ),
    textStyle: TextStyle(
      color: Color(0xffecfeff),
      fontSize: 28,
      fontWeight: FontWeight.w300,
      shadows: <Shadow>[Shadow(color: Color(0xff22d3ee), blurRadius: 12)],
    ),
  ),
};

/// Shows a card next to the JSON of its look, which can be edited.
class PlaygroundPage extends StatefulWidget {
  const PlaygroundPage({super.key});

  @override
  State<PlaygroundPage> createState() => _PlaygroundPageState();
}

class _PlaygroundPageState extends State<PlaygroundPage> {
  final TextEditingController _controller = TextEditingController();
  CardLook _look = const CardLook();
  String? _error;

  @override
  void initState() {
    super.initState();
    _save(looks.values.first);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Writes the JSON of [look] into the text field.
  void _save(CardLook look) {
    _look = look;
    _error = null;
    _controller.text = formatJson(look.toJson());
  }

  /// Reads the look from the JSON in the text field, or keeps the last one if
  /// there is something wrong with it.
  void _load(String source) {
    setState(() {
      try {
        final CardLook look = CardLook.fromJson(json.decode(source));
        checkPainting(look.decoration);
        _look = look;
        _error = null;
      } catch (error) {
        _error = '$error'.split('\n').first;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final Widget editor = TextField(
      controller: _controller,
      onChanged: _load,
      expands: true,
      maxLines: null,
      textAlignVertical: TextAlignVertical.top,
      // Suggestions and typographic quotes would only get in the way.
      autocorrect: false,
      enableSuggestions: false,
      smartDashesType: SmartDashesType.disabled,
      smartQuotesType: SmartQuotesType.disabled,
      style: const TextStyle(
        fontFamily: 'monospace',
        fontFamilyFallback: <String>['Menlo', 'Courier'],
        fontSize: 12,
        height: 1.5,
      ),
      decoration: InputDecoration(
        border: const OutlineInputBorder(),
        labelText: 'JSON',
        errorText: _error,
        errorMaxLines: 2,
      ),
    );
    final Widget preview = CardPreview(look: _look);

    return Scaffold(
      appBar: AppBar(title: const Text('flutter_class_parser')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            spacing: 16,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Wrap(
                spacing: 8,
                children: <Widget>[
                  for (final MapEntry<String, CardLook> look in looks.entries)
                    ActionChip(
                      label: Text(look.key),
                      onPressed: () => setState(() => _save(look.value)),
                    ),
                ],
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints constraints) {
                    final bool isWide = constraints.maxWidth > 600;
                    return Flex(
                      direction: isWide ? Axis.horizontal : Axis.vertical,
                      spacing: 16,
                      children: <Widget>[
                        Expanded(flex: 2, child: preview),
                        Expanded(flex: 3, child: editor),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A card with this [look].
class CardPreview extends StatelessWidget {
  const CardPreview({super.key, required this.look});

  final CardLook look;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        decoration: look.decoration,
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Text('Hello JSON', style: look.textStyle),
      ),
    );
  }
}

/// Throws an error if [decoration] can't be painted, for example because it has
/// rounded corners and a border with two colors.
void checkPainting(BoxDecoration decoration) {
  final BoxPainter painter = decoration.createBoxPainter(() {});
  final ui.PictureRecorder recorder = ui.PictureRecorder();
  try {
    painter.paint(
      Canvas(recorder),
      Offset.zero,
      const ImageConfiguration(
        size: Size(200, 100),
        textDirection: TextDirection.ltr,
      ),
    );
  } finally {
    recorder.endRecording().dispose();
    painter.dispose();
  }
}

/// Encodes [value] with short lists and maps on one line.
String formatJson(Object? value, [String indent = '']) {
  if (value is! Map && value is! List) return json.encode(value);
  final String inner = '$indent  ';
  final List<String> items = <String>[
    if (value is List)
      for (final Object? item in value) formatJson(item, inner),
    if (value is Map)
      for (final MapEntry<dynamic, dynamic> entry in value.entries)
        '"${entry.key}": ${formatJson(entry.value, inner)}',
  ];
  final (String start, String end) = value is List ? ('[', ']') : ('{', '}');
  final String line = '$start${items.join(', ')}$end';
  if (indent.length + line.length <= 32) return line;
  return '$start\n$inner${items.join(',\n$inner')}\n$indent$end';
}
