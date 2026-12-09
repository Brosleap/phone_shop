import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/models.dart';
import '../../data/repository.dart';
import '../../providers.dart';

class AuthNotifier extends Notifier<AppUser?> {
  @override
  AppUser? build() => null;

  /// Returns null on success, or an error message.
  Future<String?> login(String username, String password) async {
    final user = await Repo.login(username.trim(), password);
    if (user == null) return 'ឈ្មោះអ្នកប្រើ ឬពាក្យសម្ងាត់មិនត្រឹមត្រូវ';
    state = user;
    return null;
  }

  void logout() {
    ref.read(cartProvider.notifier).clear();
    state = null;
  }
}

final authProvider = NotifierProvider<AuthNotifier, AppUser?>(AuthNotifier.new);
