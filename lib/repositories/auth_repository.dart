import '../core/database/app_database.dart';
import '../models/user.dart';

class AuthRepository {
  final database = AppDatabase.instance.database;

  Future<User?> login(String username, String password) async {
    final result = await database.query(
      'users',
      where: 'username = ? AND password_hash = ?',
      whereArgs: [username, password],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    return User.fromMap(result.first);
  }
}
