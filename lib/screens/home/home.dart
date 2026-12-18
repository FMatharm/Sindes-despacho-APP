import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sindes_despacho/cards/despacho_card.dart';
import 'package:sindes_despacho/data_grids/equipo_data_source.dart';

class Home extends ConsumerStatefulWidget {
  const Home({super.key});

  @override
  ConsumerState<Home> createState() => HomeState();
}

class HomeState extends ConsumerState<Home> {
  late final EquipoDataSource equiposMtDs;
  late final EquipoDataSource equiposUtDs;
  late final EquipoDataSource equiposPtDs;
  late final EquipoDataSource equiposVtDs;
  late final EquipoDataSource equiposOtraDs;

  @override
  void initState() {
    super.initState();
    equiposMtDs = EquipoDataSource(equipos: const []);
    equiposUtDs = EquipoDataSource(equipos: const []);
    equiposPtDs = EquipoDataSource(equipos: const []);
    equiposVtDs = EquipoDataSource(equipos: const []);
    equiposOtraDs = EquipoDataSource(equipos: const []);
  }

  @override
  void dispose() {
    equiposMtDs.dispose();
    equiposUtDs.dispose();
    equiposPtDs.dispose();
    equiposVtDs.dispose();
    equiposOtraDs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final dbBox = Hive.box('database');
    return Column(
      children: [
        Container(
          padding: EdgeInsetsGeometry.only(top: 8),
          child: Image.asset('assets/imgs/logo.png', height: 26),
        ),
        Container(
          padding: EdgeInsets.all(10),
          child: Row(
            spacing: 10,
            mainAxisAlignment: .spaceBetween,
            crossAxisAlignment: .end,
            children: [
              ValueListenableBuilder(
                valueListenable: dbBox.listenable(keys: ['inspectores']),
                builder: (context, _, _) {
                  final inspectores =
                      (dbBox.get('inspectores') as List?)?.cast<String>() ??
                      const [];
                  return Expanded(
                    child: FAutocomplete(
                      size: .sm,
                      contentConstraints: FAutoWidthPortalConstraints(
                        maxHeight: 200,
                      ),
                      items: {
                        for (String inspector in inspectores)
                          inspector: inspector,
                      },
                      clearable: (value) => value.text.isNotEmpty,
                      label: Text(
                        'INSPECTOR:',
                        style: context.theme.typography.body.xs3,
                      ),
                    ),
                  );
                },
              ),
              FPopoverMenu(
                menu: [
                  .group(children: [.item(title: Text('BASE DE DATOS'))]),
                ],
                builder: (context, controller, _) {
                  return MouseRegion(
                    cursor: WidgetStateMouseCursor.clickable,
                    child: FButton(
                      style: .delta(
                        decoration: .delta([
                          .all(
                            .boxDelta(borderRadius: BorderRadius.circular(20)),
                          ),
                        ]),
                      ),
                      onPress: () {
                        controller.toggle();
                      },
                      child: Row(
                        spacing: 4,
                        children: [
                          Icon(FLucideIcons.ellipsisVertical),
                          Text(
                            'Menú',
                            style: context.theme.typography.body.xs2.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsetsGeometry.only(left: 10, right: 10),
          child: Column(
            spacing: 8,
            children: [
              Text(
                'LISTADO DE EQUIPOS, MÁQUINAS Y HERRAMIENTAS DESPACHADAS',
                style: context.theme.typography.display.xs.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              FTextField(
                style: .delta(color: .delta([.all(Color(0xFFF3F1F3))])),
                label: Text(
                  'FECHA DE REGISTRO',
                  style: context.theme.typography.body.xs3,
                ),
                textAlign: TextAlign.center,
                control: .managed(
                  initial: TextEditingValue(
                    text: DateFormat('yyyy-MM-dd').format(DateTime.now()),
                  ),
                ),
                enabled: false,
              ),
            ],
          ),
        ),
        // --------------- INPUT CARDS -------------------
        // Expanded gives the scroll view a bounded height (the space left
        // by the fixed header sections); inside a plain Column it would
        // receive unbounded height, grow to fit all cards and overflow.
        Expanded(
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsetsGeometry.only(left: 10, right: 10),
              child: Column(
                spacing: 12,
                children: [
                  ValueListenableBuilder(
                    valueListenable: dbBox.listenable(
                      keys: ['yugos/bobinas', 'equipos', 'lamparas luzn'],
                    ),
                    builder: (context, _, _) {
                      final List<String> yugoBobinas =
                          dbBox.get('yugos/bobinas') ?? const [];
                      for (int i = 0; i < yugoBobinas.length; i++) {
                        yugoBobinas[i] = 'YUGO/BOBINA SN: ${yugoBobinas[i]}';
                      }

                      final List<String> equipos =
                          (dbBox.get('equipos') as List?)
                              ?.cast<String>()
                              .where(
                                (e) => e.toLowerCase().contains(
                                  RegExp(
                                    r'peso muerto|med\. luz negra|tubo centrífugo|luxómetro',
                                  ),
                                ),
                              )
                              .toList() ??
                          const [];

                      final List<String> lamparas =
                          dbBox.get('lamparas luzn') ?? const [];
                      for (int i = 0; i < lamparas.length; i++) {
                        lamparas[i] = 'LAMP LUZ N. SN: ${lamparas[i]}';
                      }

                      return DespachoCard(
                        equipoDs: equiposMtDs,
                        desk: 'MT',
                        title: 'Equipos partículas magnéticas',
                        items:
                            yugoBobinas +
                            equipos +
                            lamparas +
                            [
                              'APLICADOR DE PARTÍCULAS: PERA',
                              'APLICADOR DE PARTÍCULAS: ROCIADOR',
                              'GAUSSIMETRO',
                              'PIE GAGE',
                            ],
                      );
                    },
                  ),
                  DespachoCard(
                    equipoDs: equiposUtDs,
                    desk: 'UT',
                    title: 'Equipos ultrasonido',
                    accent: Colors.red,
                  ),
                  DespachoCard(
                    equipoDs: equiposPtDs,
                    desk: 'PT',
                    title: 'Equipos tintas penetrantes',
                    accent: Colors.green,
                  ),
                  DespachoCard(
                    equipoDs: equiposVtDs,
                    desk: 'VT',
                    title: 'Equipos inspección visual',
                    accent: Colors.yellow[800]!,
                  ),
                  DespachoCard(
                    equipoDs: equiposOtraDs,
                    desk: 'OTRA',
                    title: '',
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
