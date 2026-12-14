import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:resepku_uas/main.dart';
import 'package:resepku_uas/viewmodel/recipe_lists_store.dart';

import 'widget_test.dart' show TestMeals;

const captureEnabled = bool.fromEnvironment('UAS_EVIDENCE');

void main() {
  testWidgets(
    'Ambil bukti Empat Halaman ResepKu',
    (tester) async {
      tester.view.physicalSize = const Size(412, 840);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.runAsync(() async {
        final font = File('C:/Windows/Fonts/arial.ttf');
        if (font.existsSync()) {
          await (FontLoader('Roboto')
                ..addFont(Future.value(ByteData.sublistView(font.readAsBytesSync()))))
              .load();
        }
        await (FontLoader('MaterialIcons')
              ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf')))
            .load();
      });

      final store = RecipeListsStore.withStorage(
        () async => null,
        (_) async {},
      );
      final key = GlobalKey();
      await tester.pumpWidget(
        RepaintBoundary(
          key: key,
          child: ResepKuApp(fetchMeal: TestMeals(), store: store),
        ),
      );
      await tester.pumpAndSettle();

      await capture(tester, key, '01-beranda');
      await tester.tap(find.text('Ayam Bawang'));
      await tester.pumpAndSettle();
      final save = find.text('Simpan favorit');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      await capture(tester, key, '02-detail');

      final add = find.text('Tambah bahan');
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Favorit'));
      await tester.pumpAndSettle();
      expect(find.text('Ayam Bawang'), findsOneWidget);
      await capture(tester, key, '03-favorit');
      await tester.pageBack();
      await tester.pumpAndSettle();

      await tester.tap(find.byTooltip('Daftar Belanja'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Bawang putih'));
      await tester.pumpAndSettle();
      expect(find.text('1 dari 2 bahan sudah dibeli'), findsOneWidget);
      await capture(tester, key, '04-daftar-belanja');
    },
    skip: !captureEnabled,
  );
}

Future<void> capture(WidgetTester tester, GlobalKey key, String name) async {
  final boundary =
      key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 2);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      final output = File('build/uas-evidence/$name.png');
      await output.parent.create(recursive: true);
      await output.writeAsBytes(bytes!.buffer.asUint8List());
    } finally {
      image.dispose();
    }
  });
}

