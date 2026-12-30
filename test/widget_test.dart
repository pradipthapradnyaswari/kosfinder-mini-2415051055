import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:kosfinder_mini/main.dart';

void main() {
  testWidgets('menampilkan enam kartu kos dengan detailnya', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const KosFinderApp());

    expect(find.text('KosFinder Mini'), findsOneWidget);
    expect(find.byType(Card), findsNWidgets(6));
    expect(find.text('Kos Melati'), findsOneWidget);
    expect(
      find.textContaining('Kebayoran Baru, Jakarta Selatan'),
      findsOneWidget,
    );
    expect(find.textContaining('Rp1.200.000 / bulan'), findsOneWidget);
    expect(find.text('Kos Mawar'), findsOneWidget);
  });

  testWidgets('mencari kos tanpa membedakan huruf besar dan kecil', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const KosFinderApp());

    await tester.enterText(find.byType(TextField), 'mELaTi');
    await tester.pump();

    expect(find.byType(Card), findsOneWidget);
    expect(find.text('Kos Melati'), findsOneWidget);
    expect(find.text('Kos Cempaka'), findsNothing);
  });

  testWidgets('menampilkan empty state dan mengubah status favorit', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(400, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const KosFinderApp());

    await tester.enterText(find.byType(TextField), 'tidak ada');
    await tester.pump();
    expect(find.text('Kos tidak ditemukan'), findsOneWidget);
    expect(find.byType(Card), findsNothing);

    await tester.tap(find.byTooltip('Hapus pencarian'));
    await tester.pump();
    expect(find.text('Kos tidak ditemukan'), findsNothing);
    expect(find.byType(Card), findsNWidgets(6));

    await tester.tap(find.byTooltip('Tambahkan ke favorit').first);
    await tester.pump();

    expect(find.byIcon(Icons.favorite), findsOneWidget);
    expect(find.byIcon(Icons.favorite_border), findsNWidgets(5));
  });

  testWidgets('kartu tidak overflow pada layar sempit', (
    WidgetTester tester,
  ) async {
    tester.view.physicalSize = const Size(280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(const KosFinderApp());

    expect(tester.takeException(), isNull);
    expect(find.text('Kos Melati'), findsOneWidget);
  });

  testWidgets('favorit mengumumkan status toggled pada semantics', (
    WidgetTester tester,
  ) async {
    final semantics = tester.ensureSemantics();

    await tester.pumpWidget(const KosFinderApp());
    await tester.tap(find.byTooltip('Tambahkan ke favorit').first);
    await tester.pump();

    final favoriteButton = tester.getSemantics(
      find.byKey(const ValueKey('favorite-state-Kos Melati')),
    );
    final favoriteFlags = favoriteButton.getSemanticsData().flagsCollection;
    expect(favoriteFlags.isToggled, isNot(Tristate.none));
    expect(favoriteFlags.isToggled, Tristate.isTrue);
    semantics.dispose();
  });
}
