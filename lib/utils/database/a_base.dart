List<String> aBase(
  List<int> columnas,
  List<List<String>> bd, {
  bool blank = false,
}) {
  List<String> result = List<String>.empty(growable: true);
  if (blank) result.add('');
  for (int columna in columnas) {
    for (int i = 3; i < bd.length; i++) {
      if (columna < bd[i].length) {
        final value = bd[i][columna].trim();
        if (value.isNotEmpty && !result.contains(value)) result.add(value);
      }
    }
  }
  return result;
}
