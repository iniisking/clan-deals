import 'package:shared_preferences/shared_preferences.dart';

const String _guestUidKey = 'guest_uid';

/// Returns a stable local UID for guest/local storage (cart, favorites).
Future<String> getLocalUid() async {
  final prefs = await SharedPreferences.getInstance();
  var uid = prefs.getString(_guestUidKey);
  if (uid == null || uid.isEmpty) {
    uid = 'guest_${DateTime.now().millisecondsSinceEpoch}';
    await prefs.setString(_guestUidKey, uid);
  }
  return uid;
}
