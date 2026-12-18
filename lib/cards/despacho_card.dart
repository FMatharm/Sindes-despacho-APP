import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sindes_despacho/data_grids/equipo_data_source.dart';
import 'package:sindes_despacho/data_grids/equipo_table.dart';

class DespachoCard extends StatelessWidget {
  const DespachoCard({
    required this.equipoDs,
    required this.desk,
    required this.title,
    this.items = const [],
    this.accent = Colors.blue,
    super.key,
  });

  final EquipoDataSource equipoDs;
  final List<String> items;
  final String desk;
  final String title;
  final Color accent;

  @override
  Widget build(BuildContext context) {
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
                    desk,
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
