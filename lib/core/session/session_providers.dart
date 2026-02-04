import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'session_manager.dart';

final sessionManagerProvider = ChangeNotifierProvider<SessionManager>((ref) {
  return SessionManager();
});
