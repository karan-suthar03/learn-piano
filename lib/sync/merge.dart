// Merging two copies of the learner's saved progress (the JSON made by
// Progress.toJson), for example the one on this phone and the one in the
// account that another phone or the web saved.
//
// The merge keeps everything either copy learned: a lesson finished on one
// device stays finished with its best stars, practice days and time from both
// are kept, a review card keeps the copy that has seen more reviews, and
// settings come from the copy saved last. It gives the same answer in
// either order (merge(a, b) equals merge(b, a)), so devices that sync in any
// order end up with the same progress.
//
// "Start over" and "Restore a backup" replace progress instead of adding to
// it: they raise the copy's epoch, and a copy with a higher epoch wins whole.

import 'dart:convert';

typedef Json = Map<String, dynamic>;

/// Keys merged below. Anything else (from a newer app version) is taken from
/// the more recently saved copy.
const _known = {'v', 'ep', 'ua', 'onboarded', 'settings', 'lessons', 'cards', 'out', 'days', 'secs'};

/// Merges two saved copies of progress.
Json mergeProgress(Json a, Json b) {
  final ea = _int(a['ep']), eb = _int(b['ep']);
  if (ea != eb) return _copy(ea > eb ? a : b);

  // The more recently saved copy breaks ties.
  final aNewer = _compare(_time(a['ua']), _time(b['ua'])) > 0 ||
      (_time(a['ua']) == _time(b['ua']) && canonical(a).compareTo(canonical(b)) >= 0);
  final newer = aNewer ? a : b, older = aNewer ? b : a;

  final out = <String, dynamic>{};
  for (final k in older.keys) {
    if (!_known.contains(k)) out[k] = _copyValue(older[k]);
  }
  for (final k in newer.keys) {
    if (!_known.contains(k)) out[k] = _copyValue(newer[k]);
  }

  out['v'] = _max(a['v'], b['v']) ?? 1;
  out['ep'] = ea;
  out['ua'] = _later(a['ua'], b['ua']);
  out['onboarded'] = a['onboarded'] == true || b['onboarded'] == true;

  // Settings: from the copy saved last.
  out['settings'] = _copy(_map(newer['settings']).isNotEmpty
      ? _map(newer['settings'])
      : _map(older['settings']));

  // Lessons: best stars and accuracy, latest finish time.
  out['lessons'] = _mergeMaps(_map(a['lessons']), _map(b['lessons']), (x, y) {
    final mx = _map(x), my = _map(y);
    return {
      's': _max(mx['s'], my['s']),
      'a': _max(mx['a'], my['a']),
      't': _later(mx['t'], my['t']),
    };
  });

  // Review cards (FSRS): the copy with more reviews knows more; then the
  // one reviewed later.
  out['cards'] = _mergeMaps(_map(a['cards']), _map(b['cards']), (x, y) {
    final mx = _map(x), my = _map(y);
    final rx = _int(mx['r']), ry = _int(my['r']);
    if (rx != ry) return _copy(rx > ry ? mx : my);
    final lx = _time(_map(mx['c'])['lastReview']);
    final ly = _time(_map(my['c'])['lastReview']);
    final c = _compare(lx, ly);
    if (c != 0) return _copy(c > 0 ? mx : my);
    return _copy(_pick(mx, my));
  });

  // Stages tested out of and practice days: both.
  out['out'] = ({..._strings(a['out']), ..._strings(b['out'])}.toList()..sort());
  out['days'] = ({..._strings(a['days']), ..._strings(b['days'])}.toList()..sort());

  // Practice time per day: the larger count (a day's time only grows on the
  // device that practised it).
  out['secs'] = _mergeMaps(_map(a['secs']), _map(b['secs']), (x, y) => _max(x, y));
  return out;
}

/// The same JSON with object keys sorted and whole numbers written without a
/// decimal point, so two copies can be compared as text (a server may turn
/// 3.0 into 3).
String canonical(Object? value) => jsonEncode(_canon(value));

/// True when two copies hold the same progress.
bool sameProgress(Json a, Json b) => canonical(a) == canonical(b);

Object? _canon(Object? v) {
  if (v is Map) {
    final keys = v.keys.map((k) => '$k').toList()..sort();
    return {for (final k in keys) k: _canon(v[k])};
  }
  if (v is List) return v.map(_canon).toList();
  if (v is double && v.isFinite && v == v.truncateToDouble()) return v.toInt();
  return v;
}

// Helpers -------------------------------------------------------------------

Json _map(Object? v) =>
    v is Map ? v.map((k, v) => MapEntry('$k', v)) : <String, dynamic>{};

List<String> _strings(Object? v) =>
    v is List ? [for (final e in v) if (e is String) e] : const [];

int _int(Object? v) => v is num ? v.toInt() : 0;

num? _max(Object? x, Object? y) {
  if (x is! num) return y is num ? y : null;
  if (y is! num) return x;
  return x >= y ? x : y;
}

Json _copy(Json m) => jsonDecode(jsonEncode(m)) as Json;

Object? _copyValue(Object? v) => jsonDecode(jsonEncode(v));

/// A deterministic pick between two equal-ranked values.
Json _pick(Json x, Json y) => canonical(x).compareTo(canonical(y)) >= 0 ? x : y;

DateTime? _time(Object? v) => v is String ? DateTime.tryParse(v) : null;

int _compare(DateTime? x, DateTime? y) {
  if (x == null) return y == null ? 0 : -1;
  if (y == null) return 1;
  return x.compareTo(y);
}

Object? _later(Object? x, Object? y) {
  final c = _compare(_time(x), _time(y));
  if (c != 0) return c > 0 ? x : y;
  if (x is String && y is String) return x.compareTo(y) >= 0 ? x : y;
  return x ?? y;
}

Json _mergeMaps(Json a, Json b, Object? Function(Object? x, Object? y) both) {
  final out = <String, dynamic>{};
  final keys = {...a.keys, ...b.keys}.toList()..sort();
  for (final k in keys) {
    if (!a.containsKey(k)) {
      out[k] = b[k];
    } else if (!b.containsKey(k)) {
      out[k] = a[k];
    } else {
      out[k] = both(a[k], b[k]);
    }
  }
  return out;
}
