// ───────────────────────── VALIDATORS ─────────────────────────
final _emailRe = RegExp(r'^[\w.+-]+@([\w-]+\.)+[\w-]{2,}$');

String? validateEmail(String? v) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return 'Email is required';
  if (!_emailRe.hasMatch(t)) return 'Enter a valid email like name@example.com';
  return null;
}

String? validatePassword(String? v) {
  if (v == null || v.isEmpty) return 'Password is required';
  if (v.length < 6) return 'Password must be at least 6 characters';
  return null;
}

String? validateRequired(String? v, {String label = 'Name', int max = 30}) {
  final t = v?.trim() ?? '';
  if (t.isEmpty) return '$label is required';
  if (t.length > max) return '$label must be $max characters or fewer';
  return null;
}

String? validatePoints(String? v) {
  final n = int.tryParse((v ?? '').trim());
  if (n == null) return 'Enter a whole number (e.g. 20)';
  if (n < 1 || n > 100) return 'Points must be between 1 and 100';
  return null;
}

String? validateHouseCode(String? v) {
  final t = (v ?? '').trim();
  if (t.isEmpty) return 'Enter the 6-character code';
  if (t.length != 6) return 'Codes have exactly 6 characters';
  if (!RegExp(r'^[A-Za-z0-9]+$').hasMatch(t)) return 'Letters and numbers only';
  return null;
}

// ───────────────────────── MISC ─────────────────────────
const kRepeats = ['Daily', 'Every 2 days', 'Weekly', '3× / week'];
const kHouseTypes = ['Student house', 'Hostel floor', 'Co-living'];

/// "jamie.k@mail.com" -> "Jamie"
String displayNameFrom(String? email) {
  final local = (email ?? '').split('@').first;
  final first = local
      .split(RegExp(r'[^A-Za-z0-9]+'))
      .firstWhere((p) => p.isNotEmpty, orElse: () => 'Friend');
  return first[0].toUpperCase() + first.substring(1);
}

int isoWeek(DateTime d) {
  final dayOfYear = d.difference(DateTime(d.year, 1, 1)).inDays + 1;
  final w = ((dayOfYear - d.weekday + 10) / 7).floor();
  if (w < 1) return 52;
  if (w > 53) return 1;
  return w;
}

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', 'July',
  'August', 'September', 'October', 'November', 'December'
];

/// Monday–Sunday range for the current week, e.g. "2–8 November".
String weekRangeLabel() {
  final now = DateTime.now();
  final monday =
      DateTime(now.year, now.month, now.day).subtract(Duration(days: now.weekday - 1));
  final sunday = monday.add(const Duration(days: 6));
  if (monday.month == sunday.month) {
    return '${monday.day}–${sunday.day} ${_months[sunday.month - 1]}';
  }
  String short(int m) => _months[m - 1].substring(0, 3);
  return '${monday.day} ${short(monday.month)} – ${sunday.day} ${short(sunday.month)}';
}
