import 'package:firebase_auth/firebase_auth.dart';

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// 23 Oct 2026
String formatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// A readable name for the logged-in user (name, else email).
String userLabel(User? user) {
  final name = user?.displayName;
  if (name != null && name.isNotEmpty) return name;
  return user?.email ?? 'Student';
}