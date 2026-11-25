class House {
  final String id;
  final String name;
  final String type;
  final String code;
  final String managerId;
  final List<String> memberIds;
  final Map<String, String> members; // uid -> display name
  final int createdAt;

  const House({
    required this.id,
    required this.name,
    required this.type,
    required this.code,
    required this.managerId,
    required this.memberIds,
    required this.members,
    required this.createdAt,
  });

  factory House.fromMap(String id, Map<String, dynamic> m) => House(
        id: id,
        name: (m['name'] ?? '') as String,
        type: (m['type'] ?? 'Student house') as String,
        code: (m['code'] ?? '') as String,
        managerId: (m['managerId'] ?? '') as String,
        memberIds: List<String>.from((m['memberIds'] ?? const []) as List),
        members: Map<String, String>.from((m['members'] ?? const {}) as Map),
        createdAt: ((m['createdAt'] ?? 0) as num).toInt(),
      );

  bool isManager(String uid) => managerId == uid;

  String nameOf(String? uid) => members[uid] ?? 'Former member';
}

class Duty {
  final String id;
  String name;
  int points;
  String repeat;
  String? assigneeId;
  String? lastAssigneeId;
  bool done;
  final int createdAt;

  Duty({
    required this.id,
    required this.name,
    required this.points,
    required this.repeat,
    this.assigneeId,
    this.lastAssigneeId,
    this.done = false,
    required this.createdAt,
  });

  factory Duty.fromMap(String id, Map<String, dynamic> m) => Duty(
        id: id,
        name: (m['name'] ?? '') as String,
        points: ((m['points'] ?? 1) as num).toInt(),
        repeat: (m['repeat'] ?? 'Weekly') as String,
        assigneeId: m['assigneeId'] as String?,
        lastAssigneeId: m['lastAssigneeId'] as String?,
        done: (m['done'] ?? false) as bool,
        createdAt: ((m['createdAt'] ?? 0) as num).toInt(),
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'points': points,
        'repeat': repeat,
        'assigneeId': assigneeId,
        'lastAssigneeId': lastAssigneeId,
        'done': done,
        'createdAt': createdAt,
      };
}
