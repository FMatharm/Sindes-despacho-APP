import 'dart:io';

import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:hive_ce/hive.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sindes_despacho/data_grids/equipo.dart';
import 'package:sindes_despacho/data_grids/equipo_data_source.dart';
import 'package:sindes_despacho/data_grids/equipo_table.dart';
import 'package:sindes_despacho/screens/home/home.dart';
import 'package:sindes_despacho/theme/theme.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

Widget buildTestGrid(Widget child) {
  return MaterialApp(
    home: FTheme(
      data: lightTheme,
      child: Scaffold(body: child),
    ),
  );
}

double gridHeight(WidgetTester tester, Key gridKey) {
  return tester
      .widget<SizedBox>(
        find.descendant(
          of: find.byKey(gridKey),
          matching: find.byWidgetPredicate(
            (widget) => widget is SizedBox && widget.child is SfDataGrid,
          ),
        ),
      )
      .height!;
}

void main() {
  const addButtonKey = Key('add-equipo-row');
  const footerHeight = 44.0;
  const rowHeight = 44.0;

  // Home reads the Hive box directly. It is opened here, outside the test
  // bodies, because widget tests run in a FakeAsync zone where the real file
  // I/O of Hive.openBox would never complete.
  late Directory hiveTempDir;

  setUpAll(() async {
    hiveTempDir = await Directory.systemTemp.createTemp('home_test_hive');
    Hive.init(hiveTempDir.path);
    await Hive.openBox('database');
  });

  tearDownAll(() async {
    await Hive.close();
    await hiveTempDir.delete(recursive: true);
  });

  testWidgets('an empty grid footer adds one result per press', (tester) async {
    const gridKey = Key('equipment-grid');
    final source = EquipoDataSource(equipos: const []);
    await tester.pumpWidget(buildTestGrid(EquipoTable(source, key: gridKey)));

    final addButton = find.byKey(addButtonKey);
    expect(addButton, findsOneWidget);
    expect(tester.widget<InkWell>(addButton).onTap, isNotNull);
    expect(tester.widget<InkWell>(addButton).onHover, isNull);
    expect(
      tester.widget<InkWell>(addButton).mouseCursor,
      SystemMouseCursors.basic,
    );
    expect(tester.widget<InkWell>(addButton).hoverColor, Colors.transparent);
    expect(source.rows, isEmpty);
    expect(gridHeight(tester, gridKey), footerHeight + rowHeight);

    final buttonSize = tester.getSize(addButton);
    expect(buttonSize.width, tester.getSize(find.byType(Scaffold)).width);
    expect(
      buttonSize,
      tester.getSize(find.byKey(const Key('add-equipo-row-cell'))),
    );

    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(tester.getCenter(addButton));
    await tester.pumpAndSettle();
    await mouse.moveTo(tester.getBottomRight(addButton) - const Offset(1, 1));
    await tester.pumpAndSettle();
    await mouse.moveTo(Offset.zero);
    await tester.pumpAndSettle();
    expect(source.rows, isEmpty);
    expect(buttonSize, tester.getSize(addButton));

    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(source.rows, hasLength(1));
    expect(gridHeight(tester, gridKey), footerHeight + rowHeight * 2);

    await tester.tap(addButton);
    await tester.pumpAndSettle();
    expect(source.rows, hasLength(2));

    await tester.pumpWidget(const SizedBox.shrink());
    addTearDown(source.dispose);
  });

  testWidgets('a grid footer only adds a row to its own model', (tester) async {
    const firstGridKey = Key('first-grid');
    const secondGridKey = Key('second-grid');
    final initialItem = Equipo(name: 'Existing', serie: 'EQ-1', cantidad: 2);
    final original = EquipoDataSource(equipos: [initialItem]);
    final other = EquipoDataSource(equipos: const []);

    await tester.pumpWidget(
      buildTestGrid(
        Row(
          crossAxisAlignment: .start,
          children: [
            EquipoTable(original, key: firstGridKey),
            EquipoTable(other, key: secondGridKey),
          ],
        ),
      ),
    );
    expect(gridHeight(tester, firstGridKey), footerHeight + rowHeight * 2);

    final originalAddButton = find.descendant(
      of: find.byKey(firstGridKey),
      matching: find.byKey(addButtonKey),
    );
    final otherAddButton = find.descendant(
      of: find.byKey(secondGridKey),
      matching: find.byKey(addButtonKey),
    );
    expect(originalAddButton, findsOneWidget);
    expect(otherAddButton, findsOneWidget);

    await tester.tap(originalAddButton);
    await tester.pumpAndSettle();

    expect(original.rows, hasLength(2));
    expect(other.rows, isEmpty);

    expect(otherAddButton, findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    addTearDown(original.dispose);
    addTearDown(other.dispose);
  });

  testWidgets('Home gives each equipment grid a separate data source', (
    tester,
  ) async {
    await tester.pumpWidget(
      buildTestGrid(const ProviderScope(child: Home())),
    );

    final sources = tester
        .widgetList<EquipoTable>(find.byType(EquipoTable))
        .map((table) => table.equiposDs)
        .toList();
    expect(sources, hasLength(5));
    expect(sources.toSet(), hasLength(5));

    final tables = tester
        .widgetList<EquipoTable>(find.byType(EquipoTable))
        .toList();
    final firstAddButton = find.descendant(
      of: find.byWidget(tables.first),
      matching: find.byKey(addButtonKey),
    );
    // pumpAndSettle never settles on this full screen (forui/Syncfusion keep
    // scheduling frames), so drive the frames explicitly.
    await tester.tap(firstAddButton);
    await tester.pump();
    expect(sources.first.rows, hasLength(1));

    final secondAddButton = find.descendant(
      of: find.byWidget(tables[1]),
      matching: find.byKey(addButtonKey),
    );
    await tester.ensureVisible(secondAddButton);
    await tester.pump();
    await tester.tap(secondAddButton);
    await tester.pump();
    expect(sources[1].rows, hasLength(1));
    expect(sources.skip(2).every((source) => source.rows.isEmpty), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  group('deriveSerie', () {
    test("derives the serie after an 'SN:' marker", () {
      expect(deriveSerie('YUGO/BOBINA SN: 828502'), '828502');
      expect(deriveSerie('LAMP LUZ N. SN: 2070241'), '2070241');
    });

    test("derives the serie after 'S/N:' and 'N/S:' markers", () {
      expect(deriveSerie('USMGo S/N: 13056151'), '13056151');
      expect(deriveSerie('OLYMPUS  - OMNISCAN SX - N/S: QC-001136'), 'QC-001136');
    });

    test('derives the serie separated from the equipo by 4+ spaces', () {
      expect(
        deriveSerie('PESO MUERTO                                 9028'),
        '9028',
      );
      expect(deriveSerie('FLEXÓMETRO               33158'), '33158');
    });

    test('ignores the calibration date after the serie', () {
      expect(
        deriveSerie(
          'PESO MUERTO                                 9028'
          '                             2025-10-21',
        ),
        '9028',
      );
    });

    test('returns an empty serie for equipos without one', () {
      expect(deriveSerie('GAUSSIMETRO'), '');
      expect(deriveSerie('APLICADOR DE PARTÍCULAS: PERA'), '');
      expect(deriveSerie('PIE GAGE'), '');
    });
  });

  testWidgets('selecting an equipo overwrites the serie of its row', (
    tester,
  ) async {
    final source = EquipoDataSource(
      equipos: const [Equipo(name: 'OLD', serie: 'OLD-SERIE')],
    );
    final row = source.rows.single;
    // The grid normally measures this in EquipoTable; the popover needs it to
    // give its search field a bounded width.
    source.equipoEditorWidth = 800;
    final nameColumn = GridColumn(
      columnName: EquipoColumns.name,
      label: const Text('EQUIPO'),
    );
    // Mimics the grid: the editor reports the picked value and ends the edit
    // by calling onCellSubmit for the equipo cell.
    void submitCell() =>
        source.onCellSubmit(row, RowColumnIndex(0, 0), nameColumn);

    await tester.pumpWidget(
      buildTestGrid(
        Material(
          child: source.buildEditWidget(
            row,
            RowColumnIndex(0, 0),
            nameColumn,
            submitCell,
          ),
        ),
      ),
    );

    DataGridCell<dynamic> serieCell() => row.getCells()[1];

    // FSelect.search builds a private subclass of FSelect, hence the predicate.
    final select = tester.widget<FSelect<String>>(
      find.byWidgetPredicate((widget) => widget is FSelect<String>),
    );
    final control = select.control as FSelectManagedControl<String>;

    control.onChange!('YUGO/BOBINA SN: 828502');
    expect(serieCell().value, '828502');

    control.onChange!('PESO MUERTO                                 9028');
    expect(serieCell().value, '9028');

    // An equipo without a serie clears the previous one.
    control.onChange!('GAUSSIMETRO');
    expect(serieCell().value, '');

    await tester.pumpWidget(const SizedBox.shrink());
    addTearDown(source.dispose);
  });

  testWidgets('the derived serie is visible in the grid right after selecting', (
    tester,
  ) async {
    final source = EquipoDataSource(
      equipos: const [Equipo(name: 'OLD', serie: 'OLD-SERIE')],
    );
    await tester.pumpWidget(buildTestGrid(EquipoTable(source)));
    await tester.pumpAndSettle();

    // Enter edit mode on the equipo cell; on some platforms the first tap
    // only moves the current cell, so tap again until the editor shows up.
    bool editorIsShown() =>
        find.byWidgetPredicate((widget) => widget is FSelect<String>).evaluate().isNotEmpty;
    for (int i = 0; i < 3 && !editorIsShown(); i++) {
      await tester.tap(find.text('OLD'));
      await tester.pumpAndSettle();
    }
    expect(editorIsShown(), isTrue);

    final select = tester.widget<FSelect<String>>(
      find.byWidgetPredicate((widget) => widget is FSelect<String>),
    );
    final control = select.control as FSelectManagedControl<String>;

    control.onChange!('YUGO/BOBINA SN: 828502');
    await tester.pumpAndSettle();

    // The serie cell is refreshed without entering it.
    expect(find.text('828502'), findsOneWidget);
    expect(find.text('OLD-SERIE'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    addTearDown(source.dispose);
  });
}
