import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sindes_despacho/data_grids/equipo.dart';
import 'package:sindes_despacho/data_grids/equipo_data_source.dart';
import 'package:syncfusion_flutter_core/theme.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

class EquipoTable extends StatefulWidget {
  const EquipoTable(
    this.equiposDs, {
    this.equipos = const [],
    this.accent = Colors.blue,
    super.key,
  });

  final EquipoDataSource equiposDs;

  /// Names offered by the equipo column dropdown editor (the mixed list
  /// computed by the card and passed down through the widget tree).
  final List<String> equipos;

  /// Accent color of the owning card; its lighter version is used as the
  /// grid's row selection color.
  final Color accent;

  @override
  State<StatefulWidget> createState() => EquipoTableState();
}

class EquipoTableState extends State<EquipoTable> {
  static const double _gridHeaderRowHeight = 44;
  static const double _gridRowHeight = 44;
  static const double _gridFooterHeight = 44;

  /// Adds exactly one empty row to this table's data source.
  void _addRow() {
    widget.equiposDs.addEquipo(const Equipo(name: '', serie: ''));
  }

  /// Value of the "Eliminar fila" item of the row context menu.
  static const int _deleteRowValue = 0;

  /// Number of non-record rows (the header) that precede the first data row in
  /// the grid's row indexes.
  static const int _headerRows = 1;

  /// Opens the row context menu where the user right-clicked (desktop/web) or
  /// long-pressed (touch) a cell, following Syncfusion's guidance: the menu is
  /// Flutter's [showMenu] positioned at the pointer, and the chosen item is
  /// returned. Choosing "Eliminar fila" deletes the tapped row.
  Future<void> _showContextMenu(
    BuildContext context,
    RowColumnIndex rowColumnIndex,
    Offset globalPosition,
  ) async {
    // The header row has index 0; data rows follow. Footer and header taps
    // resolve to an index outside the data source and are ignored.
    final int rowIndex = rowColumnIndex.rowIndex - _headerRows;
    if (rowIndex < 0 || rowIndex >= widget.equiposDs.rows.length) {
      return;
    }

    // showMenu positions the menu relative to the overlay, so convert the
    // pointer's global position to the overlay's coordinates.
    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;
    final Offset pos = overlay.globalToLocal(globalPosition);

    final int? selected = await showMenu<int>(
      context: context,
      position: RelativeRect.fromLTRB(pos.dx, pos.dy, pos.dx, pos.dy),
      items: [
        PopupMenuItem(
          value: _deleteRowValue,
          child: Text(
            'Eliminar fila',
            style: context.theme.typography.body.xs2.copyWith(
              color: widget.accent,
            ),
          ),
        ),
      ],
    );

    if (selected == _deleteRowValue && mounted) {
      widget.equiposDs.removeEquipo(rowIndex);
    }
  }

  /// Rebuilds this widget whenever the data source notifies a change
  /// (e.g. `addEquipo`, `updateEquipos`) so that the computed [_gridHeight]
  /// tracks the new row count. The grid itself already listens to the
  /// source for its rows; this keeps the surrounding layout in sync.
  void _onSourceChanged() => setState(() {});

  @override
  void initState() {
    super.initState();
    widget.equiposDs.equipoOptions = widget.equipos;
    widget.equiposDs.addListener(_onSourceChanged);
  }

  @override
  void didUpdateWidget(EquipoTable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.equipos != widget.equipos) {
      widget.equiposDs.equipoOptions = widget.equipos;
    }
    if (oldWidget.equiposDs != widget.equiposDs) {
      oldWidget.equiposDs.removeListener(_onSourceChanged);
      widget.equiposDs.addListener(_onSourceChanged);
    }
  }

  @override
  void dispose() {
    widget.equiposDs.removeListener(_onSourceChanged);
    super.dispose();
  }

  /// SfDataGrid has no `shrinkWrap`: its height is computed from the
  /// fixed [SfDataGrid.rowHeight]s plus the header and footer rows.
  double get _gridHeight =>
      _gridHeaderRowHeight +
      widget.equiposDs.rows.length * _gridRowHeight +
      _gridFooterHeight;

  /// Columns shown in the equipos SfDataGrid. The `columnName` of each
  /// GridColumn must match the constants in [EquipoColumns]. Widths are
  /// omitted so the columns share the FCard width (ColumnWidthMode.fill).
  List<GridColumn> get columns {
    final headerStyle = context.theme.typography.body.xs3.copyWith(
      fontWeight: FontWeight.bold,
    );

    Widget header(String text) => Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      color: Colors.white,
      child: Text(text, style: headerStyle),
    );

    return [
      GridColumn(columnName: EquipoColumns.name, label: header('EQUIPO')),
      GridColumn(columnName: EquipoColumns.serie, label: header('SERIE')),
      GridColumn(columnName: EquipoColumns.cantidad, label: header('CANTIDAD')),
    ];
  }

  /// Lighter version of the card's [EquipoTable.accent] used as the row
  /// selection color (75% blended toward white keeps it clearly tinted).
  Color get _selectionColor => Color.lerp(widget.accent, Colors.white, 0.9)!;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: Colors.white,
      child: SizedBox(
        height: _gridHeight,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // The equipo editor's popover expands to this width instead of
            // being limited to the cell width.
            widget.equiposDs.equipoEditorWidth = constraints.maxWidth;
            return SfDataGridTheme(
              data: SfDataGridThemeData(
                selectionColor: _selectionColor,
                currentCellStyle: DataGridCurrentCellStyle(
                  borderColor: widget.accent,
                  borderWidth: 1,
                ),
              ),
              child: SfDataGrid(
                source: widget.equiposDs,
                columns: columns,
                columnWidthMode: ColumnWidthMode.fill,
                headerRowHeight: _gridHeaderRowHeight,
                rowHeight: _gridRowHeight,
                footerHeight: _gridFooterHeight,
                allowEditing: true,
                navigationMode: .cell,
                selectionMode: .single,
                // Row context menu: right-click on desktop/web, long press on
                // touch devices.
                onCellSecondaryTap: (details) => _showContextMenu(
                  context,
                  details.rowColumnIndex,
                  details.globalPosition,
                ),
                onCellLongPress: (details) => _showContextMenu(
                  context,
                  details.rowColumnIndex,
                  details.globalPosition,
                ),
                footer: Material(
                  key: const Key('add-equipo-row-cell'),
                  color: Colors.white,
                  child: SizedBox.expand(
                    child: InkWell(
                      key: const Key('add-equipo-row'),
                      onTap: _addRow,
                      mouseCursor: SystemMouseCursors.click,
                      child: Semantics(
                        button: true,
                        label: 'Agregar item',
                        child: Row(
                          mainAxisAlignment: .center,
                          mainAxisSize: .min,
                          spacing: 4,
                          children: [
                            Icon(FLucideIcons.plus, size: 16),
                            Text(
                              'Agregar item',
                              style: context.theme.typography.body.xs2,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                gridLinesVisibility: GridLinesVisibility.horizontal,
                headerGridLinesVisibility: GridLinesVisibility.horizontal,
              ),
            );
          },
        ),
      ),
    );
  }
}
