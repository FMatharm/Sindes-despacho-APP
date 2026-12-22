import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sindes_despacho/data_grids/equipo.dart';
import 'package:sindes_despacho/data_grids/equipo_data_source.dart';

/// Technique sections (desks) that own an equipment table on the home screen.
enum EquipoDesk {
  mt('MT'),
  ut('UT'),
  pt('PT'),
  vt('VT'),
  otra('OTRA');

  const EquipoDesk(this.label);

  /// Short label shown in the desk badge of the [DespachoCard].
  final String label;
}

/// Provides the [EquipoDataSource] of the equipment table of each [EquipoDesk].
///
/// The source is created empty on first read and kept for the lifetime of the
/// [ProviderScope], so the rows the user enters survive widget rebuilds. As a
/// [ChangeNotifier], it is disposed together with the provider.
final equipoDataSourceProvider =
    NotifierProvider.family<
      EquipoDataSourceNotifier,
      EquipoDataSource,
      EquipoDesk
    >(EquipoDataSourceNotifier.new);

/// Owns the [EquipoDataSource] bound to the SfDataGrid of one [desk].
///
/// The grid mutates the source directly while the user edits cells (see
/// `EquipoDataSource.onCellSubmit`); the grid refreshes itself through the
/// source's [ChangeNotifier], so the notifier state never changes identity.
/// The methods below expose the source mutations through Riverpod for callers
/// that only hold a [WidgetRef].
class EquipoDataSourceNotifier extends Notifier<EquipoDataSource> {
  /// Created by [equipoDataSourceProvider] with the desk of the table.
  EquipoDataSourceNotifier(this.desk);

  /// Desk whose equipment table this notifier owns.
  final EquipoDesk desk;

  @override
  EquipoDataSource build() {
    final EquipoDataSource source = EquipoDataSource(equipos: const []);
    // EquipoDataSource is a ChangeNotifier: dispose it with the provider to
    // release the TextEditingController of its serie editor.
    ref.onDispose(source.dispose);
    return source;
  }

  /// Adds [equipo] as a new row of the table.
  void addEquipo(Equipo equipo) => state.addEquipo(equipo);

  /// Removes the row at [index] from the table; out-of-range indices are
  /// ignored.
  void removeEquipo(int index) => state.removeEquipo(index);

  /// Replaces the rows of the table with [equipos].
  void updateEquipos(List<Equipo> equipos) => state.updateEquipos(equipos);
}
