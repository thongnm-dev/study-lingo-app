/// Minimum-cost matching (Hungarian algorithm). Returns the column chosen for
/// each row; [cost] must have no more rows than columns.
List<int> assign(List<List<double>> cost) {
  final n = cost.length;
  if (n == 0) return [];
  final m = cost.first.length;
  assert(n <= m, 'cost needs at least as many columns as rows');
  final u = List.filled(n + 1, 0.0), v = List.filled(m + 1, 0.0);
  final p = List.filled(m + 1, 0), way = List.filled(m + 1, 0);
  for (var i = 1; i <= n; i++) {
    p[0] = i;
    var j0 = 0;
    final minv = List.filled(m + 1, double.infinity);
    final used = List.filled(m + 1, false);
    do {
      used[j0] = true;
      final i0 = p[j0];
      var delta = double.infinity, j1 = 0;
      for (var j = 1; j <= m; j++) {
        if (used[j]) continue;
        final cur = cost[i0 - 1][j - 1] - u[i0] - v[j];
        if (cur < minv[j]) {
          minv[j] = cur;
          way[j] = j0;
        }
        if (minv[j] < delta) {
          delta = minv[j];
          j1 = j;
        }
      }
      for (var j = 0; j <= m; j++) {
        if (used[j]) {
          u[p[j]] += delta;
          v[j] -= delta;
        } else {
          minv[j] -= delta;
        }
      }
      j0 = j1;
    } while (p[j0] != 0);
    do {
      final j1 = way[j0];
      p[j0] = p[j1];
      j0 = j1;
    } while (j0 != 0);
  }
  final out = List.filled(n, -1);
  for (var j = 1; j <= m; j++) {
    if (p[j] > 0) out[p[j] - 1] = j - 1;
  }
  return out;
}
