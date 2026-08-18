import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';
import '../../widgets/app_sidebar.dart';
import '../../widgets/stat_card.dart';
import '../cases/cases_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int selectedIndex = 0;

  int totalCases = 0;
  int activeCases = 0;
  int judgmentCases = 0;
  int finishedCases = 0;
  int reviewCases = 0;

  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadStatistics();
  }

  // ============================================================
  // تحميل إحصائيات القضايا
  // ============================================================

  Future<void> loadStatistics() async {
    try {
      final db = AppDatabase.instance.database;

      final total = await db.rawQuery('SELECT COUNT(*) as count FROM cases');

      final active = await db.rawQuery(
        '''
        SELECT COUNT(*) as count
        FROM cases
        WHERE status = ?
        ''',
        ['متداولة'],
      );

      final judgment = await db.rawQuery(
        '''
        SELECT COUNT(*) as count
        FROM cases
        WHERE status = ?
        ''',
        ['محجوزة للحكم'],
      );

      final finished = await db.rawQuery(
        '''
        SELECT COUNT(*) as count
        FROM cases
        WHERE status = ?
        ''',
        ['منتهية'],
      );

      final review = await db.rawQuery(
        '''
        SELECT COUNT(*) as count
        FROM cases
        WHERE status = ?
        ''',
        ['تحت الفحص'],
      );

      if (!mounted) {
        return;
      }

      setState(() {
        totalCases = _getCount(total);
        activeCases = _getCount(active);
        judgmentCases = _getCount(judgment);
        finishedCases = _getCount(finished);
        reviewCases = _getCount(review);

        isLoading = false;
      });
    } catch (e) {
      debugPrint('Dashboard statistics error: $e');

      if (!mounted) {
        return;
      }

      setState(() {
        isLoading = false;
      });
    }
  }

  // ============================================================
  // استخراج العدد من نتيجة SQLite
  // ============================================================

  int _getCount(List<Map<String, Object?>> result) {
    if (result.isEmpty) {
      return 0;
    }

    final value = result.first['count'];

    if (value is int) {
      return value;
    }

    if (value is num) {
      return value.toInt();
    }

    return 0;
  }

  // ============================================================
  // التعامل مع القائمة الجانبية
  // ============================================================

  void handleSidebarSelection(int index) {
    // قسم القضايا
    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => CasesScreen()),
      ).then((_) {
        loadStatistics();
      });

      return;
    }

    setState(() {
      selectedIndex = index;
    });
  }

  // ============================================================
  // Build
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),

      body: Row(
        children: [
          AppSidebar(
            selectedIndex: selectedIndex,
            onItemSelected: handleSidebarSelection,
          ),

          Expanded(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: _buildContent(),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // المحتوى الرئيسي
  // ============================================================

  Widget _buildContent() {
    if (selectedIndex != 0) {
      return Center(
        child: Text(
          'هذه الصفحة سنبنيها في الخطوة القادمة',
          style: TextStyle(color: Colors.grey.shade400, fontSize: 20),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildHeader(),

        const SizedBox(height: 30),

        if (isLoading)
          const Expanded(child: Center(child: CircularProgressIndicator()))
        else
          Expanded(
            child: RefreshIndicator(
              onRefresh: loadStatistics,

              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),

                child: Column(
                  children: [
                    _buildFirstStatsRow(),

                    const SizedBox(height: 18),

                    _buildSecondStatsRow(),

                    const SizedBox(height: 30),

                    _buildActivityCard(),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  // ============================================================
  // Header
  // ============================================================

  Widget _buildHeader() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              Text(
                'لوحة التحكم',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 8),

              Text(
                'نظرة عامة على القضايا والملفات',
                style: TextStyle(color: Colors.grey, fontSize: 15),
              ),
            ],
          ),
        ),

        IconButton(
          onPressed: loadStatistics,
          tooltip: 'تحديث البيانات',

          icon: const Icon(
            Icons.refresh_rounded,
            color: Colors.white,
            size: 28,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // الصف الأول للإحصائيات
  // ============================================================

  Widget _buildFirstStatsRow() {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'إجمالي القضايا',
            count: totalCases,
            icon: Icons.folder_rounded,
            color: Colors.blue,
          ),
        ),

        const SizedBox(width: 18),

        Expanded(
          child: StatCard(
            title: 'القضايا المتداولة',
            count: activeCases,
            icon: Icons.gavel_rounded,
            color: Colors.orange,
          ),
        ),

        const SizedBox(width: 18),

        Expanded(
          child: StatCard(
            title: 'محجوزة للحكم',
            count: judgmentCases,
            icon: Icons.balance_rounded,
            color: Colors.purple,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // الصف الثاني للإحصائيات
  // ============================================================

  Widget _buildSecondStatsRow() {
    return Row(
      children: [
        Expanded(
          child: StatCard(
            title: 'القضايا المنتهية',
            count: finishedCases,
            icon: Icons.check_circle_rounded,
            color: Colors.green,
          ),
        ),

        const SizedBox(width: 18),

        Expanded(
          child: StatCard(
            title: 'تحت الفحص',
            count: reviewCases,
            icon: Icons.search_rounded,
            color: Colors.red,
          ),
        ),

        const SizedBox(width: 18),

        const Expanded(child: SizedBox()),
      ],
    );
  }

  // ============================================================
  // بطاقة آخر النشاطات
  // ============================================================

  Widget _buildActivityCard() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),

        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: const [
              Icon(Icons.history_rounded, color: Colors.white),

              SizedBox(width: 10),

              Text(
                'آخر النشاطات',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),

          const SizedBox(height: 25),

          if (totalCases == 0) _buildEmptyActivity() else _buildActivityItem(),
        ],
      ),
    );
  }

  // ============================================================
  // لا توجد نشاطات
  // ============================================================

  Widget _buildEmptyActivity() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: const Color(0xFF111827),

        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        children: [
          Icon(Icons.inbox_rounded, size: 45, color: Colors.grey.shade700),

          const SizedBox(height: 10),

          const Text(
            'لا توجد نشاطات حتى الآن',
            style: TextStyle(color: Colors.grey, fontSize: 15),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // نشاط موجود
  // ============================================================

  Widget _buildActivityItem() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFF111827),

        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,

            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.15),

              borderRadius: BorderRadius.circular(10),
            ),

            child: const Icon(Icons.folder_rounded, color: Colors.blue),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: const [
                Text(
                  'يوجد قضايا مسجلة في النظام',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                SizedBox(height: 5),

                Text(
                  'يمكنك الانتقال إلى قسم القضايا لإدارتها',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
              ],
            ),
          ),

          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => CasesScreen()),
              ).then((_) {
                loadStatistics();
              });
            },

            child: const Text('القضايا', style: TextStyle(color: Colors.blue)),
          ),
        ],
      ),
    );
  }
}
