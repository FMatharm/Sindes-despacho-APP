/// Prefixes every serial number in [series] with [prefix], returning a new
/// list.
///
/// Hive keeps the values of a (non-lazy) box cached in memory and `box.get`
/// returns that same list instance, so the stored lists must never be mutated
/// in place: every rebuild of the card would prepend the prefix again
/// ('YUGO/BOBINA SN: YUGO/BOBINA SN: ...').
List<String> prefixSeries(List<String> series, String prefix) => [
  for (final String serie in series) '$prefix$serie',
];

