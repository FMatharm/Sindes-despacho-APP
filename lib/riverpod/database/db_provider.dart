import 'dart:core';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';
import 'package:sindes_despacho/utils/database/parse_csv.dart';
import 'package:sindes_despacho/utils/database/store_database.dart';

final databaseProvider = FutureProvider<String>((ref) async {
  final dbBox = Hive.box('database');
  final dio = Dio();

  try {
    final response = await dio.get<String>(
      'https://docs.google.com/spreadsheets/d/1OfprQZQunpPTDbRI4EHc-1Q_xkFfVW2j/export?format=csv',
      options: Options(
        followRedirects: true,
        responseType: ResponseType.plain,
        headers: {
          'Accept': 'text/csv, text/plain, */*',
          'Cache-Control': 'no-cache',
        },
      ),
    );

    if (response.data != null) {
      final List<List<String>> matrix = parseDatabaseCSV(response.data!);
      final version = matrix[0][0];
      dbBox.put('version', version);
      storeDatabase(bdBox: dbBox, bd: matrix);
      return version;
    } else {
      throw Exception('Ha ocurrido un error inesperado');
    }
  } catch (err) {
    if (!dbBox.containsKey('version')) {
      final String dbString = await rootBundle.loadString(
        'assets/database/database.csv',
      );
      final List<List<String>> dbMatrix = parseDatabaseCSV(dbString);
      final version = dbMatrix[0][0];
      storeDatabase(bdBox: dbBox, bd: dbMatrix);

      await dbBox.put('version', version);
      return version;
    }
    final version = await dbBox.get('version');
    return version;
  }
});
