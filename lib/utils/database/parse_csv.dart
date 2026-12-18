import 'package:csv/csv.dart';

List<List<String>> parseDatabaseCSV(String input) {
  final csvParser = Csv(fieldDelimiter: ',', autoDetect: false);
  final List<List<String>> csv = csvParser.decoder
      .convert(input)
      .map((row) => row.map((cell) => cell.toString()).toList())
      .toList();
  return csv;
}
