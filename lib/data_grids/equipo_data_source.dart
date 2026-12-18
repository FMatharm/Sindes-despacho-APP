import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:syncfusion_flutter_datagrid/datagrid.dart';

import 'equipo.dart';

/// Column names used by [EquipoDataSource]. They must match the
/// `columnName` of each [GridColumn] defined in the [SfDataGrid] widget.
abstract final class EquipoColumns {
  static const String name = 'name';
  static const String serie = 'serie';
  static const String cantidad = 'cantidad';
}

class EquipoDataSource extends DataGridSource {
  /// Owns a growable copy of [equipos], even when the caller supplies a const list.
  EquipoDataSource({required List<Equipo> equipos}) {
    _equipos = List<Equipo>.of(equipos);
    _buildRows();
  }

  List<Equipo> _equipos = <Equipo>[];
  List<DataGridRow> _rows = <DataGridRow>[];

  /// Names offered by the equipo column's dropdown editor. This is the mixed
  /// equipo list threaded from [DespachoCard] through [EquipoTable]; setting it
  /// copies the list, even when the caller supplies a const or fixed-length one.
  List<String> _equipoOptions = <String>[];
  List<String> get equipoOptions => _equipoOptions;
  set equipoOptions(List<String> value) =>
      _equipoOptions = List<String>.of(value);

  /// Width of the grid measured by [EquipoTable]; the equipo editor's popover
  /// expands to this width instead of being limited to the cell width.
  double? _equipoEditorWidth;
  set equipoEditorWidth(double? value) => _equipoEditorWidth = value;

  /// Controller for the serie cell text editor, re-created by the grid on each
  /// edit through [buildEditWidget].
  final TextEditingController _editingController = TextEditingController();

  /// Value being edited, committed to the row (and model) in [onCellSubmit].
  dynamic _newCellValue;

  /// A despacho row cannot have less than one dispatched unit.
  static const int _minCantidad = 1;

  static const TextStyle _editorStyle = TextStyle(fontSize: 12);

  /// Replaces the current list of equipos and rebuilds the grid rows.
  void updateEquipos(List<Equipo> equipos) {
    _equipos = List<Equipo>.of(equipos);
    _buildRows();
    // DataGridSource is a ChangeNotifier: notifying listeners refreshes
    // the SfDataGrid bound to this source.
    notifyListeners();
  }

  /// Adds [equipo] as a new row without re-mapping the existing rows.
  ///
  /// The [Equipo] is appended to both the model list and the built rows
  /// (O(1)); the grid re-renders its visible viewport on notification.
  void addEquipo(Equipo equipo) {
    _equipos.add(equipo);
    _rows.add(_buildRow(equipo));
    notifyListeners();
  }

  void _buildRows() {
    _rows = _equipos.map<DataGridRow>(_buildRow).toList();
  }

  DataGridRow _buildRow(Equipo equipo) {
    return DataGridRow(
      cells: [
        DataGridCell<String>(
          columnName: EquipoColumns.name,
          value: equipo.name,
        ),
        DataGridCell<String>(
          columnName: EquipoColumns.serie,
          value: equipo.serie,
        ),
        DataGridCell<int>(
          columnName: EquipoColumns.cantidad,
          value: equipo.cantidad,
        ),
      ],
    );
  }

  DataGridCell<dynamic> _cell(DataGridRow row, String columnName) =>
      row.getCells().firstWhere(
        (DataGridCell<dynamic> cell) => cell.columnName == columnName,
      );

  /// Editors for each column: a dropdown of [equipoOptions] for the equipo
  /// column, a quantity selector (text input plus step buttons) for cantidad,
  /// and a plain text field for the rest.
  ///
  /// `submitCell` commits the value through [onCellSubmit] and ends the edit
  /// mode, so it is only called when the user confirms the value.
  ///
  /// The editor is wrapped in a [Material] because the app is forui-based (no
  /// `MaterialApp` ancestor), while `DropdownButton`, `TextField` and
  /// `IconButton` require one.
  @override
  Widget? buildEditWidget(
    DataGridRow dataGridRow,
    RowColumnIndex rowColumnIndex,
    GridColumn column,
    CellSubmit submitCell,
  ) {
    return Material(
      color: Colors.white,
      child: switch (column.columnName) {
        EquipoColumns.name => _buildEquipoEditor(dataGridRow, submitCell),
        EquipoColumns.cantidad => _buildCantidadEditor(dataGridRow, submitCell),
        _ => _buildTextEditor(dataGridRow, column, submitCell),
      },
    );
  }

  /// Select listing [equipoOptions] for the equipo column. Selecting an option
  /// commits it immediately. Its popover expands to the grid's width (measured
  /// by [EquipoTable]) instead of being limited to the cell width.
  Widget _buildEquipoEditor(DataGridRow dataGridRow, CellSubmit submitCell) {
    final String current =
        _cell(dataGridRow, EquipoColumns.name).value?.toString() ?? '';

    return Center(
      child: FSelect<String>.search(
        autofocus: true,
        size: .sm,
        // Show the popover as soon as the cell enters edit mode so the user
        // doesn't need an extra click on the field to open the menu.
        popoverControl: .managed(initial: true),
        // Blend the field into the cell: no border, no fill and the same
        // horizontal padding as the static cell text.
        style: .delta(
          fieldStyles: .delta([
            .exact(
              {FTextFieldSizeVariantConstraint.sm},
              FTextFieldStyleDelta.delta(
                border: .delta([.all(InputBorder.none)]),
                color: .delta([.all(Colors.transparent)]),
                contentPadding: .value(
                  EdgeInsetsGeometry.symmetric(horizontal: 12),
                ),
              ),
            ),
          ]),
        ),
        filter: (query) {
        if (query.isNotEmpty) {
          return _equipoOptions.where((e) => e.toLowerCase().contains(query));
        }
        return _equipoOptions;
      },
      control: .managed(
        initial: _equipoOptions.contains(current) ? current : null,
        onChange: (String? value) {
          if (value == null || value == current) {
            return;
          }
          _newCellValue = value;
          submitCell();
        },
      ),
      items: {for (final String option in _equipoOptions) option: option},
        hint: current,
        contentConstraints: switch (_equipoEditorWidth) {
          final double width => FPortalConstraints(
            minWidth: width,
            maxWidth: width,
            maxHeight: 200,
          ),
          _ => const FPortalConstraints(maxHeight: 200),
        },
      ),
    );
  }

  /// Text editor used by the serie column. TODO: react to the equipo selected
  /// in the same row by deriving the serie with string methods.
  Widget _buildTextEditor(
    DataGridRow dataGridRow,
    GridColumn column,
    CellSubmit submitCell,
  ) {
    final String displayText =
        _cell(dataGridRow, column.columnName).value?.toString() ?? '';

    return Container(
      alignment: Alignment.centerLeft,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: TextField(
        autofocus: true,
        controller: _editingController..text = displayText,
        style: _editorStyle,
        decoration: const InputDecoration(
          contentPadding: EdgeInsets.zero,
          isDense: true,
          border: InputBorder.none,
        ),
        onChanged: (String value) => _newCellValue = value,
        onSubmitted: (String _) => submitCell(),
      ),
    );
  }

  /// Quantity selector for the cantidad column: a numeric text input with
  /// down/up buttons to step the value. Steps only update the pending value so
  /// the editor stays open; it is committed when the user submits or navigates
  /// away (the grid then calls [onCellSubmit]).
  Widget _buildCantidadEditor(DataGridRow dataGridRow, CellSubmit submitCell) {
    final Object? raw = _cell(dataGridRow, EquipoColumns.cantidad).value;
    final int current = raw is int
        ? raw
        : int.tryParse(raw?.toString() ?? '') ?? _minCantidad;

    return _CantidadEditor(
      value: current,
      minValue: _minCantidad,
      onChanged: (int value) => _newCellValue = value,
      onSubmitted: submitCell,
    );
  }

  /// Commits [_newCellValue] into the edited row and the underlying [_equipos]
  /// model once the grid ends the edit (see `submitCell` in [buildEditWidget]).
  @override
  Future<void> onCellSubmit(
    DataGridRow dataGridRow,
    RowColumnIndex rowColumnIndex,
    GridColumn column,
  ) async {
    final dynamic oldValue = dataGridRow
        .getCells()[rowColumnIndex.columnIndex]
        .value;
    final int dataRowIndex = rows.indexOf(dataGridRow);

    if (_newCellValue == null ||
        oldValue == _newCellValue ||
        dataRowIndex < 0) {
      return;
    }

    dataGridRow.getCells()[rowColumnIndex.columnIndex] = DataGridCell<dynamic>(
      columnName: column.columnName,
      value: _newCellValue,
    );

    final Equipo equipo = _equipos[dataRowIndex];
    _equipos[dataRowIndex] = Equipo(
      name: column.columnName == EquipoColumns.name
          ? _newCellValue as String
          : equipo.name,
      serie: column.columnName == EquipoColumns.serie
          ? _newCellValue as String
          : equipo.serie,
      cantidad: column.columnName == EquipoColumns.cantidad
          ? _newCellValue as int
          : equipo.cantidad,
    );

    _newCellValue = null;
  }

  @override
  void dispose() {
    _editingController.dispose();
    super.dispose();
  }

  @override
  List<DataGridRow> get rows => _rows;

  @override
  DataGridRowAdapter buildRow(DataGridRow row) {
    return DataGridRowAdapter(
      color: Colors.white,
      cells: row.getCells().map<Widget>((cell) {
        return Container(
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            cell.value.toString(),
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12),
          ),
        );
      }).toList(),
    );
  }
}

/// Quantity selector used as the cantidad cell editor: a numeric text input
/// with down/up buttons to decrease or increase the value by one.
///
/// The buttons and the text field stay in sync; every valid change is reported
/// through [onChanged] as the pending cell value. [onSubmitted] commits it.
class _CantidadEditor extends StatefulWidget {
  const _CantidadEditor({
    required this.value,
    required this.minValue,
    required this.onChanged,
    required this.onSubmitted,
  });

  final int value;
  final int minValue;
  final ValueChanged<int> onChanged;
  final VoidCallback onSubmitted;

  @override
  State<_CantidadEditor> createState() => _CantidadEditorState();
}

class _CantidadEditorState extends State<_CantidadEditor> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.value.toString(),
  );
  late int _value = widget.value;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Steps the value by [delta], never going below [widget.minValue].
  void _step(int delta) {
    final int next = math.max(widget.minValue, _value + delta);
    if (next == _value) {
      return;
    }
    setState(() => _value = next);
    _controller.text = next.toString();
    widget.onChanged(next);
  }

  /// Handles manual typing in the text field; invalid values are ignored.
  void _onTextChanged(String text) {
    final int? parsed = int.tryParse(text);
    if (parsed == null || parsed < widget.minValue) {
      return;
    }
    _value = parsed;
    widget.onChanged(parsed);
  }

  Widget _stepButton({
    required IconData icon,
    required VoidCallback onTap,
    Key? key,
  }) {
    return IconButton(
      key: key,
      icon: Icon(icon, size: 14),
      iconSize: 14,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints.tightFor(width: 28, height: 28),
      onPressed: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _stepButton(
          key: const Key('decrease-cantidad'),
          icon: FLucideIcons.minus,
          onTap: () => _step(-1),
        ),
        Expanded(
          child: TextField(
            key: const Key('cantidad-input'),
            controller: _controller,
            autofocus: true,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 12),
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: const InputDecoration(
              contentPadding: EdgeInsets.zero,
              isDense: true,
              border: InputBorder.none,
            ),
            onChanged: _onTextChanged,
            onSubmitted: (String _) => widget.onSubmitted(),
          ),
        ),
        _stepButton(
          key: const Key('increase-cantidad'),
          icon: FLucideIcons.plus,
          onTap: () => _step(1),
        ),
      ],
    );
  }
}
