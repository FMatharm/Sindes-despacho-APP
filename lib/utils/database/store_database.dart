import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:sindes_despacho/utils/database/a_base.dart';

Future<void> storeDatabase({
  required Box bdBox,
  required List<List<String>> bd,
}) async {
  await bdBox.putAll({
    'clientes': aBase([0], bd),
    'inspectores': aBase([7], bd),
    'procedimientos': aBase([8], bd),
    'normas': aBase([9], bd),
    "materiales": aBase([12], bd),
    "ut condicion": aBase([15], bd),
    "acoplante": aBase([16], bd),
    "yugos/bobinas": aBase([29], bd),
    "particulas denominacion": aBase([32], bd),
    "particulas concentracion": aBase([33], bd),
    "lamparas luzn": aBase([34], bd),
    'equipos': aBase([46], bd),
    "equipos ultrasonido": aBase([19, 21, 47], bd),
    'palpadores': aBase([20, 22, 48], bd),
    "ut tipo inspeccion": aBase([53], bd),
    'elevador herramientas': aBase([77], bd),
  });
}
