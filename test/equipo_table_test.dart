import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:forui/forui.dart';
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
    await tester.pumpWidget(buildTestGrid(const Home()));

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
    await tester.tap(firstAddButton);
    await tester.pumpAndSettle();
    expect(sources.first.rows, hasLength(1));

    final secondAddButton = find.descendant(
      of: find.byWidget(tables[1]),
      matching: find.byKey(addButtonKey),
    );
    await tester.ensureVisible(secondAddButton);
    await tester.pumpAndSettle();
    await tester.tap(secondAddButton);
    await tester.pumpAndSettle();
    expect(sources[1].rows, hasLength(1));
    expect(sources.skip(2).every((source) => source.rows.isEmpty), isTrue);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpAndSettle();
  });
}
