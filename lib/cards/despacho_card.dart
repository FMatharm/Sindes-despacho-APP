import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sindes_despacho/data_grids/equipo_data_source.dart';
import 'package:sindes_despacho/data_grids/equipo_table.dart';
import 'package:sindes_despacho/riverpod/grid_tables/equipo_data_source_provider.dart';

class DespachoCard extends ConsumerWidget {
  const DespachoCard({
    required this.desk,
    required this.title,
    this.items = const [],
    this.accent = Colors.blue,
    super.key,
  });

  /// Desk whose equipment table this card shows; it resolves the table's
  /// [EquipoDataSource] from [equipoDataSourceProvider].
  final EquipoDesk desk;

  /// Names offered by the equipo column dropdown editor (the mixed list
  /// computed by the card and passed down through the widget tree).
  final List<String> items;
  final String title;
  final Color accent;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final EquipoDataSource equipoDs = ref.watch(equipoDataSourceProvider(desk));
    return FCard(
      style: .delta(decoration: .boxDelta(color: Color(0xFFE7E4E7))),
      child: Padding(
        padding: EdgeInsetsGeometry.all(10),
        child: Column(
          spacing: 10,
          children: [
            Row(
              spacing: 10,
              children: [
                Container(
                  alignment: Alignment.center,
                  padding: EdgeInsetsGeometry.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    desk.label,
                    style: context.theme.typography.body.xs.copyWith(
                      color: accent,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
                Text(title),
              ],
            ),
            EquipoTable(equipoDs, equipos: items, accent: accent),
          ],
        ),
      ),
    );
  }
}
