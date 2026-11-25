import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:chore_rotation/models/models.dart';

class InvalidCodeException implements Exception {}

/// The only file that imports cloud_firestore.
///
/// Data layout:
///   houses/{houseId}              name, type, code, managerId, memberIds[], members{uid:name}
///   houses/{houseId}/duties/{id}  name, points, repeat, assigneeId, done, ...
///   houseCodes/{CODE}             houseId, managerId   (lets people join by code)
class HouseRepository {
  HouseRepository(this.uid);
  final String uid;
  final _db = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _houses => _db.collection('houses');
  CollectionReference<Map<String, dynamic>> get _codes => _db.collection('houseCodes');
  CollectionReference<Map<String, dynamic>> _duties(String houseId) =>
      _houses.doc(houseId).collection('duties');

  // ── Live streams ──
  Stream<List<House>> watchHouses() =>
      _houses.where('memberIds', arrayContains: uid).snapshots().map((s) {
        final list = s.docs.map((d) => House.fromMap(d.id, d.data())).toList();
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
        return list;
      });

  Stream<List<Duty>> watchDuties(String houseId) =>
      _duties(houseId).orderBy('createdAt').snapshots().map(
          (s) => s.docs.map((d) => Duty.fromMap(d.id, d.data())).toList());

  // ── Houses ──
  static const _alphabet = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  String _randomCode() {
    final r = Random.secure();
    return List.generate(6, (_) => _alphabet[r.nextInt(_alphabet.length)]).join();
  }

  /// Creates a house with a unique 6-character code. Returns the house id.
  Future<String> createHouse({
    required String name,
    required String type,
    required String memberName,
  }) async {
    for (var i = 0; i < 5; i++) {
      final code = _randomCode();
      final existing = await _codes.doc(code).get();
      if (existing.exists) continue;
      final ref = _houses.doc();
      final b = _db.batch();
      b.set(ref, {
        'name': name,
        'type': type,
        'code': code,
        'managerId': uid,
        'memberIds': [uid],
        'members': {uid: memberName},
        'createdAt': DateTime.now().millisecondsSinceEpoch,
      });
      b.set(_codes.doc(code), {'houseId': ref.id, 'managerId': uid});
      await b.commit();
      return ref.id;
    }
    throw Exception('Could not generate a unique code');
  }

  /// Joins by code. Throws [InvalidCodeException] if the code does not work.
  Future<String> joinHouse(String code, String memberName) async {
    final snap = await _codes.doc(code.trim().toUpperCase()).get();
    if (!snap.exists) throw InvalidCodeException();
    final houseId = snap.data()!['houseId'] as String;
    try {
      await _houses.doc(houseId).update({
        'memberIds': FieldValue.arrayUnion([uid]),
        'members.$uid': memberName,
      });
    } on FirebaseException catch (e) {
      if (e.code == 'not-found' || e.code == 'permission-denied') {
        throw InvalidCodeException();
      }
      rethrow;
    }
    return houseId;
  }

  /// Leaves the house and writes the leaver's reassigned duties in one batch.
  Future<void> leaveHouse(String houseId, List<Duty> reassigned) {
    final b = _db.batch();
    for (final d in reassigned) {
      b.update(_duties(houseId).doc(d.id), {'assigneeId': d.assigneeId});
    }
    b.update(_houses.doc(houseId), {
      'memberIds': FieldValue.arrayRemove([uid]),
      'members.$uid': FieldValue.delete(),
    });
    return b.commit();
  }

  // ── Duties ──
  String newDutyId(String houseId) => _duties(houseId).doc().id;

  Future<void> createDuty(String houseId, Duty d) =>
      _duties(houseId).doc(d.id).set(d.toMap());

  Future<void> updateDuty(String houseId, String id, String name, int points, String repeat) =>
      _duties(houseId).doc(id).update({'name': name, 'points': points, 'repeat': repeat});

  Future<void> setDone(String houseId, String id, bool done) =>
      _duties(houseId).doc(id).update({'done': done});

  Future<void> deleteDuty(String houseId, String id) =>
      _duties(houseId).doc(id).delete();

  Future<void> saveAssignments(String houseId, List<Duty> duties) {
    final b = _db.batch();
    for (final d in duties) {
      b.update(_duties(houseId).doc(d.id), {
        'assigneeId': d.assigneeId,
        'lastAssigneeId': d.lastAssigneeId,
        'done': d.done,
      });
    }
    return b.commit();
  }
}
