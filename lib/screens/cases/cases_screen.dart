import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';
import 'add_case_screen.dart';

class CasesScreen extends StatefulWidget {
  const CasesScreen({super.key});

  @override
  State<CasesScreen> createState() => _CasesScreenState();
}

class _CasesScreenState extends State<CasesScreen> {
  List<Map<String, dynamic>> cases = [];

  bool isLoading = true;

  String searchText = '';

  String selectedStatus = 'الكل';

  final TextEditingController searchController = TextEditingController();

  final List<String> statuses = [
    'الكل',
    'متداولة',
    'محجوزة للحكم',
    'منتهية',
    'تحت الفحص',
  ];

  @override
  void initState() {
    super.initState();
    loadCases();
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // تحميل القضايا
  // ============================================================

  Future<void> loadCases() async {
    setState(() {
      isLoading = true;
    });

    try {
      final db = AppDatabase.instance.database;

      final result = await db.rawQuery('''
        SELECT
          cases.*,
          clients.name AS client_name
        FROM cases
        LEFT JOIN clients
          ON cases.client_id = clients.id
        ORDER BY cases.id DESC
      ''');

      if (!mounted) return;

      setState(() {
        cases = result;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Load cases error: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء تحميل القضايا: $e')),
      );
    }
  }

  // ============================================================
  // فلترة القضايا
  // ============================================================

  List<Map<String, dynamic>> get filteredCases {
    return cases.where((caseItem) {
      final caseNumber = (caseItem['case_number'] ?? '')
          .toString()
          .toLowerCase();

      final clientName = (caseItem['client_name'] ?? '')
          .toString()
          .toLowerCase();

      final opponent = (caseItem['opponent'] ?? '').toString().toLowerCase();

      final court = (caseItem['court'] ?? '').toString().toLowerCase();

      final query = searchText.toLowerCase();

      final matchesSearch =
          caseNumber.contains(query) ||
          clientName.contains(query) ||
          opponent.contains(query) ||
          court.contains(query);

      final status = (caseItem['status'] ?? '').toString();

      final matchesStatus =
          selectedStatus == 'الكل' || status == selectedStatus;

      return matchesSearch && matchesStatus;
    }).toList();
  }

  // ============================================================
  // إضافة قضية
  // ============================================================

  Future<void> openAddCase() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const AddCaseScreen()),
    );

    if (result == true) {
      await loadCases();
    }
  }

  // ============================================================
  // حذف قضية
  // ============================================================

  Future<void> deleteCase(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: const Text(
            'حذف القضية',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'هل أنت متأكد من حذف هذه القضية؟',
            style: TextStyle(color: Colors.grey),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirmed != true) return;

    try {
      final db = AppDatabase.instance.database;

      await db.delete('documents', where: 'case_id = ?', whereArgs: [id]);

      await db.delete('sessions', where: 'case_id = ?', whereArgs: [id]);

      await db.delete('case_history', where: 'case_id = ?', whereArgs: [id]);

      await db.delete('cases', where: 'id = ?', whereArgs: [id]);

      await loadCases();

      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('تم حذف القضية بنجاح')));
    } catch (e) {
      debugPrint('Delete case error: $e');
    }
  }

  // ============================================================
  // حالة القضية
  // ============================================================

  Color getStatusColor(String status) {
    switch (status) {
      case 'متداولة':
        return Colors.orange;

      case 'محجوزة للحكم':
        return Colors.purple;

      case 'منتهية':
        return Colors.green;

      case 'تحت الفحص':
        return Colors.red;

      default:
        return Colors.grey;
    }
  }

  // ============================================================
  // Build
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F172A),
        elevation: 0,

        title: const Text(
          'إدارة القضايا',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),

        actions: [
          IconButton(
            tooltip: 'تحديث',
            onPressed: loadCases,
            icon: const Icon(Icons.refresh, color: Colors.white),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.blue,
        onPressed: openAddCase,
        icon: const Icon(Icons.add),
        label: const Text('إضافة قضية'),
      ),

      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildSearchAndFilter(),

            const SizedBox(height: 20),

            Expanded(child: _buildCasesList()),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // البحث والفلترة
  // ============================================================

  Widget _buildSearchAndFilter() {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: searchController,

            onChanged: (value) {
              setState(() {
                searchText = value;
              });
            },

            style: const TextStyle(color: Colors.white),

            decoration: InputDecoration(
              hintText: 'ابحث برقم القضية أو اسم الموكل أو المحكمة...',
              hintStyle: const TextStyle(color: Colors.grey),

              prefixIcon: const Icon(Icons.search, color: Colors.grey),

              filled: true,

              fillColor: const Color(0xFF1E293B),

              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
            ),
          ),
        ),

        const SizedBox(width: 15),

        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),

          decoration: BoxDecoration(
            color: const Color(0xFF1E293B),
            borderRadius: BorderRadius.circular(14),
          ),

          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedStatus,

              dropdownColor: const Color(0xFF1E293B),

              style: const TextStyle(color: Colors.white),

              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),

              items: statuses.map((status) {
                return DropdownMenuItem<String>(
                  value: status,
                  child: Text(status),
                );
              }).toList(),

              onChanged: (value) {
                if (value == null) return;

                setState(() {
                  selectedStatus = value;
                });
              },
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // قائمة القضايا
  // ============================================================

  Widget _buildCasesList() {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    final list = filteredCases;

    if (list.isEmpty) {
      return _buildEmptyState();
    }

    return ListView.separated(
      itemCount: list.length,

      separatorBuilder: (context, index) {
        return const SizedBox(height: 12);
      },

      itemBuilder: (context, index) {
        return _buildCaseCard(list[index]);
      },
    );
  }

  // ============================================================
  // لا توجد قضايا
  // ============================================================

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.folder_open, size: 80, color: Colors.grey.shade700),

          const SizedBox(height: 20),

          const Text(
            'لا توجد قضايا',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          const Text(
            'ابدأ بإضافة أول قضية إلى النظام',
            style: TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 25),

          ElevatedButton.icon(
            onPressed: openAddCase,
            icon: const Icon(Icons.add),
            label: const Text('إضافة قضية'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // بطاقة القضية
  // ============================================================

  Widget _buildCaseCard(Map<String, dynamic> caseItem) {
    final id = caseItem['id'];

    final caseNumber = (caseItem['case_number'] ?? '').toString();

    final year = (caseItem['case_year'] ?? '').toString();

    final client = (caseItem['client_name'] ?? 'غير محدد').toString();

    final court = (caseItem['court'] ?? 'غير محددة').toString();

    final caseType = (caseItem['case_type'] ?? 'غير محدد').toString();

    final status = (caseItem['status'] ?? 'غير محدد').toString();

    final opponent = (caseItem['opponent'] ?? '').toString();

    return Container(
      padding: const EdgeInsets.all(20),

      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),

      child: Row(
        children: [
          Container(
            width: 55,
            height: 55,

            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.12),
              borderRadius: BorderRadius.circular(14),
            ),

            child: const Icon(Icons.gavel, color: Colors.blue, size: 28),
          ),

          const SizedBox(width: 18),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'القضية رقم $caseNumber / $year',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Wrap(
                  spacing: 20,
                  runSpacing: 8,
                  children: [
                    _infoText(Icons.person, 'الموكل: $client'),

                    _infoText(Icons.account_balance, 'المحكمة: $court'),

                    _infoText(Icons.category, 'النوع: $caseType'),

                    if (opponent.isNotEmpty)
                      _infoText(Icons.person_outline, 'الخصم: $opponent'),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 15),

          Column(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),

                decoration: BoxDecoration(
                  color: getStatusColor(status).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                ),

                child: Text(
                  status,
                  style: TextStyle(
                    color: getStatusColor(status),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              const SizedBox(height: 8),

              PopupMenuButton<String>(
                color: const Color(0xFF1E293B),

                icon: const Icon(Icons.more_vert, color: Colors.white),

                onSelected: (value) {
                  if (value == 'delete') {
                    deleteCase(id as int);
                  }
                },

                itemBuilder: (context) {
                  return const [
                    PopupMenuItem<String>(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 10),
                          Text('حذف', style: TextStyle(color: Colors.white)),
                        ],
                      ),
                    ),
                  ];
                },
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // معلومة صغيرة
  // ============================================================

  Widget _infoText(IconData icon, String text) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: Colors.grey),

        const SizedBox(width: 5),

        Text(text, style: const TextStyle(color: Colors.grey, fontSize: 13)),
      ],
    );
  }
}
