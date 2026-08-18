import '../core/database/app_database.dart';
import '../models/case_model.dart';

class CaseRepository {
  final db = AppDatabase.instance.database;

  Future<int> insertCase(CaseModel caseModel) async {
    return await db.insert('cases', caseModel.toMap());
  }

  Future<List<CaseModel>> getAllCases() async {
    final result = await db.query('cases', orderBy: 'id DESC');

    return result.map((map) => CaseModel.fromMap(map)).toList();
  }

  Future<int> getCasesCount() async {
    final result = await db.rawQuery('SELECT COUNT(*) as count FROM cases');

    return result.first['count'] as int;
  }

  Future<int> getCasesByStatus(String status) async {
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count '
      'FROM cases WHERE status = ?',
      [status],
    );

    return result.first['count'] as int;
  }
}
