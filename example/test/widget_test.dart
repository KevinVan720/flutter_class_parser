import 'dart:convert';

import 'package:example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  CardLook shownLook(WidgetTester tester) =>
      tester.widget<CardPreview>(find.byType(CardPreview)).look;

  String? shownError(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).decoration!.errorText;

  test('every look survives saving and loading', () {
    for (final CardLook look in looks.values) {
      final CardLook loaded =
          CardLook.fromJson(json.decode(json.encode(look.toJson())));
      expect(loaded.decoration, look.decoration);
      // A missing font style is read as normal.
      expect(loaded.textStyle,
          look.textStyle.copyWith(fontStyle: FontStyle.normal));
      expect(json.decode(formatJson(look.toJson())),
          json.decode(json.encode(look.toJson())));
    }
  });

  testWidgets('the chips show each look and its JSON', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    for (final MapEntry<String, CardLook> look in looks.entries) {
      await tester.tap(find.text(look.key));
      await tester.pump();
      expect(shownLook(tester).decoration, look.value.decoration);
      final TextField field = tester.widget(find.byType(TextField));
      expect(field.controller!.text, formatJson(look.value.toJson()));
    }
  });

  testWidgets('typing changes the card', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byType(TextField),
        '{"decoration": {"color": "#f00"}, "textStyle": {"fontSize": 20}}');
    await tester.pump();
    expect(shownError(tester), isNull);
    expect(shownLook(tester).decoration,
        const BoxDecoration(color: Color(0xffff0000)));
    expect(shownLook(tester).textStyle.fontSize, 20);
  });

  testWidgets('a value that cannot be read is left out', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    await tester.enterText(find.byType(TextField),
        '{"decoration": {"color": "#f00", "border": 2, "shape": "round"}}');
    await tester.pump();
    expect(shownError(tester), isNull);
    expect(shownLook(tester).decoration,
        const BoxDecoration(color: Color(0xffff0000)));
  });

  testWidgets('mistakes are explained and keep the last look', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    for (final String mistake in <String>[
      // Not finished.
      '{"decoration": ',
      // Not a map.
      '[]',
      // The wrong type.
      '{"decoration": "#f00"}',
      // Rounded corners with a border of two colors.
      '{"decoration": {"border": {"top": {"color": "#f00"}, '
          '"left": {"color": "#00f"}}, '
          '"borderRadius": {"topLeft": {"x": 8, "y": 8}}}}',
    ]) {
      await tester.enterText(find.byType(TextField), mistake);
      await tester.pump();
      expect(shownError(tester), isNotEmpty, reason: mistake);
      expect(shownLook(tester).decoration, looks.values.first.decoration,
          reason: mistake);
      expect(tester.takeException(), isNull);
    }

    await tester.tap(find.text(looks.keys.last));
    await tester.pump();
    expect(shownError(tester), isNull);
  });

  testWidgets('the page fits on phones and wide screens', (
    WidgetTester tester,
  ) async {
    addTearDown(tester.view.reset);
    tester.view.devicePixelRatio = 1;
    for (final Size size in const <Size>[
      Size(320, 568),
      Size(390, 844),
      Size(844, 390),
      Size(1280, 800),
    ]) {
      tester.view.physicalSize = size;
      await tester.pumpWidget(const MyApp());
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: '$size');
      final Rect card = tester.getRect(find.byType(CardPreview));
      final Rect field = tester.getRect(find.byType(TextField));
      expect(card.overlaps(field), isFalse, reason: '$size');
    }
  });
}
