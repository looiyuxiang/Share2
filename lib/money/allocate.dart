import 'sen.dart';

/// Shares [total] sen out by [weights] so that the parts always add up to
/// [total] exactly and none goes below zero.
///
/// Each part gets its exact share rounded down; the sen left over go one each
/// to the largest remainders. Ties go to the earlier position, on purpose:
/// Dart's sort isn't stable, so position is compared explicitly.
///
/// When every weight is zero, [total] is shared equally.
/// This one function is used for all sharing: bills, stock, stalls.
List<int> allocate(int total, List<int> weights) {
  if (total < 0) throw ArgumentError.value(total, 'total', 'must be >= 0');
  if (weights.any((w) => w < 0)) {
    throw ArgumentError.value(weights, 'weights', 'must be >= 0');
  }
  if (weights.isEmpty) {
    if (total != 0) throw ArgumentError('Nothing to share $total sen into');
    return const [];
  }
  var w = weights;
  var sum = w.fold(0, (a, b) => a + b);
  if (sum == 0) {
    w = List.filled(weights.length, 1);
    sum = weights.length;
  }

  final parts = [for (final x in w) floorDiv(total * x, sum)];
  final remainders = [for (var i = 0; i < w.length; i++) (total * w[i]) % sum];
  var left = total - parts.fold(0, (a, b) => a + b);

  final order = List.generate(w.length, (i) => i)
    ..sort((a, b) {
      final byRem = remainders[b].compareTo(remainders[a]);
      return byRem != 0 ? byRem : a.compareTo(b);
    });
  for (final i in order) {
    if (left == 0) break;
    parts[i]++;
    left--;
  }
  return parts;
}
