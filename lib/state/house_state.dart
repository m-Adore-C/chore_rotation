import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:chore_rotation/models/models.dart';
import 'package:chore_rotation/repository/repository.dart';

enum HouseStatus { empty, onTrack, fallingBehind, allDone }

class RankRow {
  final String uid;
  final String name;
  final int points;
  final int done;
  const RankRow(this.uid, this.name, this.points, this.done);
}

class FlaggedMember {
  final String name;
  final int assigned;
  final int done;
  const FlaggedMember(this.name, this.assigned, this.done);
}

/// App-wide state for the signed-in user's houses and their duties.
/// Everything is live: Firestore snapshots feed straight into this class.
class HouseState extends ChangeNotifier {
  HouseState({required this.uid, required this.displayName})
      : _repo = HouseRepository(uid) {
    _start();
  }

  final String uid;
  final String displayName;
  final HouseRepository _repo;

  List<House> houses = [];
  final Map<String, List<Duty>> _duties = {};
  final Map<String, StreamSubscription<List<Duty>>> _dutySubs = {};
  final Set<String> _dutiesLoaded = {};
  StreamSubscription<List<House>>? _hSub;
  bool _housesLoaded = false;
  bool _ready = false;
  String? _activeId;
  String? error;

  bool get loading => error == null && !_ready;

  // ───────── Streams ─────────
  void _start() {
    _hSub?.cancel();
    for (final s in _dutySubs.values) {
      s.cancel();
    }
    _dutySubs.clear();
    _duties.clear();
    _dutiesLoaded.clear();
    _housesLoaded = false;
    _ready = false;
    error = null;
    notifyListeners();

    _hSub = _repo.watchHouses().listen((list) {
      houses = list;
      _housesLoaded = true;
      if (_activeId == null || !houses.any((h) => h.id == _activeId)) {
        _activeId = houses.isEmpty ? null : houses.first.id;
      }
      _syncDutyStreams();
      _checkReady();
      notifyListeners();
    }, onError: _fail);
  }

  void _syncDutyStreams() {
    final ids = houses.map((h) => h.id).toSet();
    for (final id in _dutySubs.keys.toList()) {
      if (!ids.contains(id)) {
        _dutySubs.remove(id)?.cancel();
        _duties.remove(id);
        _dutiesLoaded.remove(id);
      }
    }
    for (final id in ids) {
      if (_dutySubs.containsKey(id)) continue;
      _dutySubs[id] = _repo.watchDuties(id).listen((list) {
        _duties[id] = list;
        _dutiesLoaded.add(id);
        _checkReady();
        notifyListeners();
      }, onError: (Object e) {
        // Ignore errors from a house we just left.
        if (houses.any((h) => h.id == id)) _fail(e);
      });
    }
  }

  void _checkReady() {
    if (!_ready &&
        _housesLoaded &&
        houses.every((h) => _dutiesLoaded.contains(h.id))) {
      _ready = true;
    }
  }

  void _fail(Object e) {
    error = 'Could not load your data. Check your connection and try again.';
    notifyListeners();
  }

  void retry() => _start();

  // ───────── Queries ─────────
  House? get active {
    for (final h in houses) {
      if (h.id == _activeId) return h;
    }
    return null;
  }

  void setActive(String id) {
    _activeId = id;
    notifyListeners();
  }

  List<Duty> dutiesOf(String houseId) => _duties[houseId] ?? const [];

  List<Duty> mineIn(House h) =>
      dutiesOf(h.id).where((d) => d.assigneeId == uid).toList();

  int total(House h) => dutiesOf(h.id).length;
  int doneCount(House h) => dutiesOf(h.id).where((d) => d.done).length;
  double progress(House h) => total(h) == 0 ? 0 : doneCount(h) / total(h);

  /// "On track" compares progress with how far through the week we are
  /// (with a 25% allowance). Monday is always on track.
  HouseStatus status(House h) {
    final t = total(h);
    if (t == 0) return HouseStatus.empty;
    if (doneCount(h) == t) return HouseStatus.allDone;
    final expected = DateTime.now().weekday / 7;
    return progress(h) >= expected - 0.25
        ? HouseStatus.onTrack
        : HouseStatus.fallingBehind;
  }

  int pointsOf(House h, String memberId) => dutiesOf(h.id)
      .where((d) => d.done && d.assigneeId == memberId)
      .fold(0, (sum, d) => sum + d.points);

  int assignedPoints(House h, String memberId) => dutiesOf(h.id)
      .where((d) => d.assigneeId == memberId)
      .fold(0, (sum, d) => sum + d.points);

  /// Ranking: points, then completed duties, then name (consistent tie-break).
  List<RankRow> ranking(House h) {
    final rows = h.memberIds
        .map((id) => RankRow(
              id,
              h.nameOf(id),
              pointsOf(h, id),
              dutiesOf(h.id).where((d) => d.done && d.assigneeId == id).length,
            ))
        .toList();
    rows.sort((a, b) {
      var c = b.points.compareTo(a.points);
      if (c != 0) return c;
      c = b.done.compareTo(a.done);
      if (c != 0) return c;
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });
    return rows;
  }

  int myRank(House h) => ranking(h).indexWhere((r) => r.uid == uid) + 1;

  /// Members with assigned duties but none completed yet.
  List<FlaggedMember> flagged(House h) {
    final out = <FlaggedMember>[];
    for (final id in h.memberIds) {
      final mine = dutiesOf(h.id).where((d) => d.assigneeId == id).toList();
      final done = mine.where((d) => d.done).length;
      if (mine.isNotEmpty && done == 0) {
        out.add(FlaggedMember(h.nameOf(id), mine.length, done));
      }
    }
    return out;
  }

  String describeLoads(House h) => h.memberIds
      .map((id) => '${h.nameOf(id)}: ${assignedPoints(h, id)} pts')
      .join('  •  ');

  // ───────── Fair assignment ─────────
  // Biggest duties first; each goes to the member with the fewest assigned
  // points. Having the same duty last week adds a 0.5 penalty, so duties
  // rotate when loads are tied.
  void _assign(List<Duty> toAssign, List<String> pool, List<Duty> all) {
    if (pool.isEmpty) {
      for (final d in toAssign) {
        d.assigneeId = null;
      }
      return;
    }
    final loads = {for (final id in pool) id: 0.0};
    for (final d in all) {
      if (!toAssign.contains(d) && loads.containsKey(d.assigneeId)) {
        loads[d.assigneeId!] = loads[d.assigneeId!]! + d.points;
      }
    }
    final sorted = [...toAssign]..sort((a, b) => b.points.compareTo(a.points));
    for (final d in sorted) {
      var best = pool.first;
      var bestScore = double.infinity;
      for (final id in pool) {
        final score = loads[id]! + (id == d.lastAssigneeId ? 0.5 : 0);
        if (score < bestScore) {
          bestScore = score;
          best = id;
        }
      }
      d.assigneeId = best;
      loads[best] = loads[best]! + d.points;
    }
  }

  // ───────── Actions ─────────
  Future<void> createHouse(String name, String type) async {
    final id =
        await _repo.createHouse(name: name, type: type, memberName: displayName);
    _activeId = id;
    notifyListeners();
  }

  Future<void> joinHouse(String code) async {
    final id = await _repo.joinHouse(code, displayName);
    _activeId = id;
    notifyListeners();
  }

  Future<void> leaveHouse(House h) {
    final remaining = h.memberIds.where((id) => id != uid).toList();
    final all = dutiesOf(h.id);
    final mine = all.where((d) => d.assigneeId == uid && !d.done).toList();
    _assign(mine, remaining, all); // completed duties never move
    return _repo.leaveHouse(h.id, mine);
  }

  Future<void> addDuty(House h, String name, int points, String repeat) {
    final d = Duty(
      id: _repo.newDutyId(h.id),
      name: name,
      points: points,
      repeat: repeat,
      createdAt: DateTime.now().millisecondsSinceEpoch,
    );
    _assign([d], h.memberIds, dutiesOf(h.id));
    return _repo.createDuty(h.id, d);
  }

  Future<void> editDuty(House h, Duty d, String name, int points, String repeat) =>
      _repo.updateDuty(h.id, d.id, name, points, repeat);

  Future<void> deleteDuty(House h, Duty d) => _repo.deleteDuty(h.id, d.id);

  Future<void> toggleDone(House h, Duty d) =>
      _repo.setDone(h.id, d.id, !d.done);

  /// New week: everything resets and is reassigned (new members included).
  Future<void> rotateWeek(House h) {
    final list = dutiesOf(h.id);
    for (final d in list) {
      d.lastAssigneeId = d.assigneeId;
      d.done = false;
    }
    _assign(list, h.memberIds, list);
    return _repo.saveAssignments(h.id, list);
  }

  @override
  void dispose() {
    _hSub?.cancel();
    for (final s in _dutySubs.values) {
      s.cancel();
    }
    super.dispose();
  }
}
