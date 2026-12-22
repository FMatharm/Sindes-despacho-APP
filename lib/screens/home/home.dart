import 'package:forui/forui.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sindes_despacho/cards/despacho_card.dart';
import 'package:sindes_despacho/riverpod/grid_tables/equipo_data_source_provider.dart';
import 'package:sindes_despacho/utils/database/prefix_serie.dart';

class Home extends StatelessWidget {
  const Home({super.key});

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
              FPopoverMenu.tiles(
                menu: [
                  .group(
                    children: [
                      .tile(
                        prefix: Icon(FLucideIcons.database),
                        title: Text(
                          'BASE DE DATOS',
                          style: context.theme.typography.body.xs2,
                        ),
                        suffix: ValueListenableBuilder(
                          valueListenable: dbBox.listenable(keys: ['version']),
                          builder: (context, _, _) {
                            final version = dbBox.get('version') ?? '';
                            return Text(
                              version,
                              style: context.theme.typography.body.xs2,
                            );
                          },
                        ),
                      ),
                      .tile(
                        title: Text(
                          'Compartir',
                          style: context.theme.typography.body.xs2,
                        ),
                        onPress: () {
                          print('Compartir pressed');
                        },
                      ),
                    ],
                  ),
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
                      final List<String> yugoBobinas = prefixSeries(
                        (dbBox.get('yugos/bobinas') as List?)?.cast<String>() ??
                            const [],
                        'YUGO/BOBINA SN: ',
                      );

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

                      final List<String> lamparas = prefixSeries(
                        (dbBox.get('lamparas luzn') as List?)?.cast<String>() ??
                            const [],
                        'LAMP LUZ N. SN: ',
                      );

                      return DespachoCard(
                        desk: EquipoDesk.mt,
                        title: 'Equipos partículas magnéticas',
                        items:
                            [
                              'APLICADOR DE PARTÍCULAS: PERA',
                              'APLICADOR DE PARTÍCULAS: ROCIADOR',
                              'GAUSSIMETRO',
                              'PIE GAGE',
                            ] +
                            yugoBobinas +
                            equipos +
                            lamparas,
                      );
                    },
                  ),
                  ValueListenableBuilder(
                    valueListenable: dbBox.listenable(
                      keys: [
                        'acoplante',
                        'equipos',
                        'palpadores',
                        'equipos ultrasonido',
                      ],
                    ),
                    builder: (context, _, _) {
                      final List<String> acoplante =
                          dbBox.get('acoplante') ?? const [];

                      final List<String> bloques =
                          (dbBox.get('equipos') as List?)
                              ?.cast<String>()
                              .where(
                                (e) => e.toLowerCase().contains(
                                  RegExp(r'dsc|iiw|gradilla'),
                                ),
                              )
                              .toList() ??
                          const [];

                      final List<String> equiposut =
                          dbBox.get('equipos ultrasonido') ?? const [];

                      final List<String> palpadores =
                          dbBox.get('palpadores') ?? [];

                      return DespachoCard(
                        desk: EquipoDesk.ut,
                        title: 'Equipos ultrasonido',
                        accent: Colors.red,
                        items:
                            acoplante +
                            equiposut +
                            bloques +
                            ['-----PALPADORES-----'] +
                            palpadores,
                      );
                    },
                  ),
                  DespachoCard(
                    desk: EquipoDesk.pt,
                    title: 'Equipos tintas penetrantes',
                    accent: Colors.green,
                    items: ['LIMPIADOR', 'PENETRANTE', 'REVELADOR'],
                  ),
                  ValueListenableBuilder(
                    valueListenable: dbBox.listenable(keys: ['equipos']),
                    builder: (context, _, _) {
                      final equipos =
                          (dbBox.get('equipos') as List?)
                              ?.cast<String>()
                              .where(
                                (e) => !e.toLowerCase().contains(
                                  RegExp(
                                    r'bloque|gradilla|peso muerto|med\. luz negra|tubo centrífugo|luxómetro|termómetro|profundímetro',
                                  ),
                                ),
                              )
                              .toList() ??
                          const [];

                      return DespachoCard(
                        desk: EquipoDesk.vt,
                        title: 'Equipos inspección visual',
                        accent: Colors.yellow[800]!,
                        items:
                            [
                              'DURÓMETRO',
                              'MEDIDOR DE REVESTIMIENTO',
                              'MICRÓMETRO INTERIOR',
                              'PIRÓMETRO',
                              'PIT GAGE',
                              'REGLA IDENTIFICADORA DE CONEXIONES',
                              'REGLA INGLESA',
                            ] +
                            equipos,
                      );
                    },
                  ),
                  ValueListenableBuilder(
                    valueListenable: dbBox.listenable(keys: ['equipos']),
                    builder: (context, _, _) {
                      final equipos =
                          (dbBox.get('equipos') as List?)
                              ?.cast<String>()
                              .where(
                                (e) => e.toLowerCase().contains(
                                  RegExp(r'termómetro'),
                                ),
                              )
                              .toList() ??
                          const [];

                      return DespachoCard(
                        desk: EquipoDesk.otra,
                        title: '',
                        items:
                            [
                              'AMOLADORA GRANDE',
                              'AMOLADORA PEQUEÑA',
                              'AMOLADORA RECTA (MOTOR TOOL)',
                              'CAJA DE HERRAMIENTAS',
                              'EXTENSIÓN ELÉCTRICA 14M',
                              'EXTENSIÓN ELÉCTRICA 31M',
                              'EXTENSIÓN ELÉCTRICA INDUSTRIAL',
                              'KIT LETRAS + NÚMEROS DE GOLPE',
                              'SUNCHADORA',
                              'GUAYPES',
                              'PARTÍCULAS FLUORESCENTES',
                              'PARTÍCULAS SECAS',
                              'MANTA PARA INSPECCIONAR',
                              'MARCADOR',
                            ] +
                            equipos,
                      );
                    },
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
