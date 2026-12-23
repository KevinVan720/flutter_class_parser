import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:flutter_class_parser/flutter_class_parser.dart';
import 'package:flutter_test/flutter_test.dart';

import 'test_helpers.dart';

void main() {
  group('TextStyle', () {
    const TextStyle fullStyle = TextStyle(
      color: Color(0xff2196f3),
      backgroundColor: Color(0x1f000000),
      fontSize: 14.5,
      fontWeight: FontWeight.w600,
      fontStyle: FontStyle.italic,
      letterSpacing: 1.25,
      wordSpacing: 2,
      textBaseline: TextBaseline.ideographic,
      height: 1.5,
      decoration: TextDecoration.underline,
      decorationColor: Color(0xfff44336),
      decorationStyle: TextDecorationStyle.wavy,
      decorationThickness: 3,
      fontFamily: 'Roboto',
    );
    const TextStyle moreStyle = TextStyle(
      inherit: false,
      fontStyle: FontStyle.normal,
      fontFamilyFallback: ['Noto Sans', 'Arial'],
      leadingDistribution: TextLeadingDistribution.even,
      overflow: TextOverflow.fade,
      shadows: [
        Shadow(color: Color(0xff000000), offset: Offset(1, 2), blurRadius: 3),
      ],
      fontFeatures: [FontFeature.tabularFigures(), FontFeature('ss01', 2)],
      fontVariations: [FontVariation('wght', 450)],
    );

    test('serializes to JSON', () {
      expect(json.encode(const TextStyle().toJson()), '{}');
      expect(
          json.encode(fullStyle.toJson()),
          '{"color":"ff2196f3","backgroundColor":"1f000000","fontSize":14.5,'
          '"fontWeight":"w600","fontStyle":"italic","letterSpacing":1.25,'
          '"wordSpacing":2.0,"textBaseline":"ideographic","height":1.5,'
          '"decoration":"underline","decorationColor":"fff44336",'
          '"decorationStyle":"wavy","decorationThickness":3.0,'
          '"fontFamily":"Roboto"}');
    });

    test('serializes the less common properties', () {
      expect(
          json.encode(moreStyle.toJson()),
          '{"fontStyle":"normal","fontFamilyFallback":["Noto Sans","Arial"],'
          '"leadingDistribution":"even","overflow":"fade",'
          '"shadows":[{"color":"ff000000","offset":{"dx":1.0,"dy":2.0},'
          '"blurRadius":3.0}],'
          '"fontFeatures":[{"feature":"tnum","value":1},'
          '{"feature":"ss01","value":2}],'
          '"fontVariations":[{"axis":"wght","value":450.0}],"inherit":false}');
    });

    test('round trips all serialized properties', () {
      expect(parseTextStyle(jsonRoundTrip(fullStyle.toJson())), fullStyle);
      expect(parseTextStyle(jsonRoundTrip(moreStyle.toJson())), moreStyle);
    });

    test('round trips combined decorations', () {
      final TextStyle style = TextStyle(
        decoration: TextDecoration.combine(
            [TextDecoration.overline, TextDecoration.lineThrough]),
        fontStyle: FontStyle.normal,
      );
      expect(parseTextStyle(jsonRoundTrip(style.toJson())), style);
    });

    test('parses a missing font style as FontStyle.normal', () {
      // Established behavior: the parser always sets a font style.
      const TextStyle style = TextStyle(color: Color(0x1f000000));
      expect(parseTextStyle(jsonRoundTrip(style.toJson())),
          style.copyWith(fontStyle: FontStyle.normal));
    });

    test('parses JSON with only some properties', () {
      expect(parseTextStyle(const {}),
          const TextStyle(fontStyle: FontStyle.normal));
      expect(
          parseTextStyle(const {'fontWeight': 'w700', 'letterSpacing': 12}),
          const TextStyle(
              fontWeight: FontWeight.w700,
              fontStyle: FontStyle.normal,
              letterSpacing: 12));
    });

    test('parses integer values', () {
      expect(
          parseTextStyle(const {
            'fontSize': 14,
            'letterSpacing': 1,
            'wordSpacing': 2,
            'height': 3,
            'decorationThickness': 4,
            'fontFeatures': [
              {'feature': 'tnum'},
              {'value': 1},
            ],
            'fontVariations': [
              {'axis': 'wght', 'value': 450},
              {'value': 1},
            ],
          }),
          const TextStyle(
            fontSize: 14,
            letterSpacing: 1,
            wordSpacing: 2,
            height: 3,
            decorationThickness: 4,
            fontStyle: FontStyle.normal,
            // Entries without a name are left out.
            fontFeatures: [FontFeature.tabularFigures()],
            fontVariations: [FontVariation('wght', 450)],
          ));
    });

    test('leaves out what could not be drawn', () {
      // Flutter would only notice these while it lays out the text.
      expect(
          parseTextStyle(const {
            'fontFamilyFallback': ['Roboto', null, 1],
            'fontFeatures': [
              {'feature': 'tabular'}
            ],
            'fontVariations': [
              {'axis': 'weight', 'value': 450}
            ],
          }),
          const TextStyle(
            fontStyle: FontStyle.normal,
            fontFamilyFallback: ['Roboto'],
            fontFeatures: [],
            fontVariations: [],
          ));
    });

    test('parses null to null', () {
      expect(parseTextStyle(null), isNull);
    });
  });
}
