import 'package:shared_preferences/shared_preferences.dart';

class SessionService {
  static bool isProfileCompleteSync(SharedPreferences prefs) {
    final age = prefs.getString('age') ?? '';
    final state = prefs.getString('state') ?? '';
    final city = prefs.getString('city') ?? '';
    final role = prefs.getString('role') ?? '';
    return age.isNotEmpty && state.isNotEmpty && city.isNotEmpty && role.isNotEmpty;
  }

  static Future<bool> isProfileComplete() async {
    final prefs = await SharedPreferences.getInstance();
    return isProfileCompleteSync(prefs);
  }
}


