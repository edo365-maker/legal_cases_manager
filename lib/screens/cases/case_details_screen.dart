import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';

class CaseDetailsScreen extends StatefulWidget {
  final int caseId;

  const CaseDetailsScreen({super.key, required this.caseId});

  @override
  State<CaseDetailsScreen> createState() => _CaseDetailsScreenState();
}

class _CaseDetailsScreenState extends State<CaseDetailsScreen> {
  bool isLoading = true;

  Map<String, dynamic>? caseData;

  List<Map<String, dynamic>> sessions = [];
  List<Map<String, dynamic>> documents = [];
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    loadCaseDetails();
  }

  // ============================================================
  // تحميل تفاصيل القضية
  // ============================================================

  Future<void> loadCaseDetails() async {
    try {
      setState(() {
        isLoading = true;
      });

      final db = AppDatabase.instance.database;

      final caseResult = await db.rawQuery(
        '''
        SELECT
          cases.*,
          clients.name AS client_name,
          clients.phone AS client_phone,
          clients.address AS client_address,
          clients.national_id AS client_national_id,
          clients.notes AS client_notes
        FROM cases
        LEFT JOIN clients
          ON cases.client_id = clients.id
        WHERE cases.id = ?
        LIMIT 1
        ''',
        [widget.caseId],
      );

      if (caseResult.isEmpty) {
        if (!mounted) return;

        setState(() {
          isLoading = false;
          caseData = null;
        });

        return;
      }

      final sessionResult = await db.query(
        'sessions',
        where: 'case_id = ?',
        whereArgs: [widget.caseId],
        orderBy: 'session_date DESC',
      );

      final documentResult = await db.query(
        'documents',
        where: 'case_id = ?',
        whereArgs: [widget.caseId],
        orderBy: 'id DESC',
      );

      final historyResult = await db.query(
        'case_history',
        where: 'case_id = ?',
        whereArgs: [widget.caseId],
        orderBy: 'id DESC',
      );

      if (!mounted) return;

      setState(() {
        caseData = caseResult.first;
        sessions = sessionResult;
        documents = documentResult;
        history = historyResult;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Case details error: $e');

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('حدث خطأ أثناء تحميل بيانات القضية: $e')),
      );
    }
  }

  // ============================================================
  // لون الحالة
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
        return Colors.blue;
    }
  }

  // ============================================================
  // حذف القضية
  // ============================================================

  Future<void> deleteCase() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF1E293B),
          title: const Text(
            'حذف القضية',
            style: TextStyle(color: Colors.white),
          ),
          content: const Text(
            'هل أنت متأكد من حذف هذه القضية؟\n\n'
            'سيتم حذف القضية من القائمة.',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              child: const Text('حذف'),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    try {
      final db = AppDatabase.instance.database;

      await db.delete(
        'documents',
        where: 'case_id = ?',
        whereArgs: [widget.caseId],
      );

      await db.delete(
        'sessions',
        where: 'case_id = ?',
        whereArgs: [widget.caseId],
      );

      await db.delete(
        'case_history',
        where: 'case_id = ?',
        whereArgs: [widget.caseId],
      );

      await db.delete('cases', where: 'id = ?', whereArgs: [widget.caseId]);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Delete case error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('حدث خطأ أثناء حذف القضية: $e')));
    }
  }

  // ============================================================
  // بناء الشاشة
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),

      appBar: AppBar(
        backgroundColor: const Color(0xFF111827),
        foregroundColor: Colors.white,
        elevation: 0,

        title: const Text(
          'تفاصيل القضية',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),

        actions: [
          IconButton(
            onPressed: loadCaseDetails,
            tooltip: 'تحديث',
            icon: const Icon(Icons.refresh_rounded),
          ),

          IconButton(
            onPressed: deleteCase,
            tooltip: 'حذف القضية',
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.redAccent,
            ),
          ),
        ],
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : caseData == null
          ? _buildNotFound()
          : _buildContent(),
    );
  }

  // ============================================================
  // القضية غير موجودة
  // ============================================================

  Widget _buildNotFound() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 70,
            color: Colors.grey.shade600,
          ),

          const SizedBox(height: 20),

          const Text(
            'القضية غير موجودة',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('رجوع'),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // المحتوى
  // ============================================================

  Widget _buildContent() {
    return RefreshIndicator(
      onRefresh: loadCaseDetails,

      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),

        padding: const EdgeInsets.all(25),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            _buildCaseHeader(),

            const SizedBox(height: 20),

            _buildBasicInformation(),

            const SizedBox(height: 20),

            _buildClientInformation(),

            const SizedBox(height: 20),

            _buildAdditionalInformation(),

            const SizedBox(height: 20),

            _buildSessionsSection(),

            const SizedBox(height: 20),

            _buildDocumentsSection(),

            const SizedBox(height: 20),

            _buildHistorySection(),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // رأس القضية
  // ============================================================

  Widget _buildCaseHeader() {
    final number = '${caseData!['case_number'] ?? '-'}';

    final year = '${caseData!['case_year'] ?? '-'}';

    final status = '${caseData!['status'] ?? '-'}';

    final color = getStatusColor(status);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),

      child: Row(
        children: [
          Container(
            width: 70,
            height: 70,

            decoration: BoxDecoration(
              color: Colors.blue.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
            ),

            child: const Icon(
              Icons.gavel_rounded,
              color: Colors.blue,
              size: 36,
            ),
          ),

          const SizedBox(width: 20),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'القضية رقم $number / $year',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 10),

                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),

                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(30),
                  ),

                  child: Text(
                    status,
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // البيانات الأساسية
  // ============================================================

  Widget _buildBasicInformation() {
    return _buildSection(
      title: 'البيانات الأساسية',
      icon: Icons.info_outline_rounded,

      child: Wrap(
        spacing: 20,
        runSpacing: 20,

        children: [
          _buildInfoBox(
            'رقم القضية',
            '${caseData!['case_number'] ?? '-'}',
            Icons.numbers,
          ),

          _buildInfoBox(
            'السنة',
            '${caseData!['case_year'] ?? '-'}',
            Icons.calendar_today,
          ),

          _buildInfoBox(
            'المحكمة',
            '${caseData!['court'] ?? '-'}',
            Icons.account_balance,
          ),

          _buildInfoBox(
            'الدائرة',
            '${caseData!['department'] ?? '-'}',
            Icons.business,
          ),

          _buildInfoBox(
            'نوع القضية',
            '${caseData!['case_type'] ?? '-'}',
            Icons.category,
          ),

          _buildInfoBox(
            'تاريخ فتح القضية',
            '${caseData!['opening_date'] ?? '-'}',
            Icons.event,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // بيانات الموكل
  // ============================================================

  Widget _buildClientInformation() {
    return _buildSection(
      title: 'بيانات الموكل',
      icon: Icons.person_rounded,

      child: Wrap(
        spacing: 20,
        runSpacing: 20,

        children: [
          _buildInfoBox(
            'اسم الموكل',
            '${caseData!['client_name'] ?? '-'}',
            Icons.person,
          ),

          _buildInfoBox(
            'رقم الهاتف',
            '${caseData!['client_phone'] ?? '-'}',
            Icons.phone,
          ),

          _buildInfoBox(
            'الرقم القومي',
            '${caseData!['client_national_id'] ?? '-'}',
            Icons.badge,
          ),

          _buildInfoBox(
            'العنوان',
            '${caseData!['client_address'] ?? '-'}',
            Icons.location_on,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // معلومات إضافية
  // ============================================================

  Widget _buildAdditionalInformation() {
    return _buildSection(
      title: 'معلومات إضافية',
      icon: Icons.description_outlined,

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Expanded(
                child: _buildInfoBox(
                  'الخصم',
                  '${caseData!['opponent'] ?? '-'}',
                  Icons.person_outline,
                ),
              ),

              const SizedBox(width: 20),

              Expanded(
                child: _buildInfoBox(
                  'المحامي',
                  '${caseData!['lawyer'] ?? '-'}',
                  Icons.person_pin,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          _buildTextBox('الملاحظات', '${caseData!['notes'] ?? '-'}'),
        ],
      ),
    );
  }

  // ============================================================
  // الجلسات
  // ============================================================

  Widget _buildSessionsSection() {
    return _buildSection(
      title: 'الجلسات',
      icon: Icons.event_note_rounded,

      trailing: Text(
        '${sessions.length} جلسة',
        style: const TextStyle(color: Colors.grey),
      ),

      child: sessions.isEmpty
          ? _buildEmptySection(
              'لا توجد جلسات مسجلة لهذه القضية',
              Icons.event_busy,
            )
          : Column(
              children: sessions.map((session) {
                return _buildSessionItem(session);
              }).toList(),
            ),
    );
  }

  Widget _buildSessionItem(Map<String, dynamic> session) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFF111827),
        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,

            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),

            child: const Icon(Icons.event, color: Colors.orange),
          ),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  '${session['session_date'] ?? '-'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  'الوقت: ${session['session_time'] ?? '-'}',
                  style: const TextStyle(color: Colors.grey),
                ),

                if ('${session['reason'] ?? ''}'.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    'السبب: ${session['reason']}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],

                if ('${session['decision'] ?? ''}'.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    'القرار: ${session['decision']}',
                    style: const TextStyle(color: Colors.white70),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // المستندات
  // ============================================================

  Widget _buildDocumentsSection() {
    return _buildSection(
      title: 'المستندات والمرفقات',
      icon: Icons.attach_file_rounded,

      trailing: Text(
        '${documents.length} مستند',
        style: const TextStyle(color: Colors.grey),
      ),

      child: documents.isEmpty
          ? _buildEmptySection('لا توجد مستندات مرفقة', Icons.folder_open)
          : Column(
              children: documents.map((document) {
                return _buildDocumentItem(document);
              }).toList(),
            ),
    );
  }

  Widget _buildDocumentItem(Map<String, dynamic> document) {
    final fileType = '${document['file_type'] ?? ''}';

    IconData icon = Icons.insert_drive_file;

    if (fileType.toLowerCase().contains('pdf')) {
      icon = Icons.picture_as_pdf;
    } else if (fileType.toLowerCase().contains('image')) {
      icon = Icons.image;
    }

    return Container(
      width: double.infinity,

      margin: const EdgeInsets.only(bottom: 10),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFF111827),

        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        children: [
          Icon(icon, color: Colors.blue, size: 30),

          const SizedBox(width: 15),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  '${document['name'] ?? '-'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  '${document['file_path'] ?? '-'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),

                if ('${document['description'] ?? ''}'.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),

                    child: Text(
                      '${document['description']}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // سجل القضية
  // ============================================================

  Widget _buildHistorySection() {
    return _buildSection(
      title: 'سجل القضية',
      icon: Icons.history_rounded,

      child: history.isEmpty
          ? _buildEmptySection(
              'لا يوجد سجل نشاطات حتى الآن',
              Icons.history_toggle_off,
            )
          : Column(
              children: history.map((item) {
                return _buildHistoryItem(item);
              }).toList(),
            ),
    );
  }

  Widget _buildHistoryItem(Map<String, dynamic> item) {
    return Container(
      width: double.infinity,

      margin: const EdgeInsets.only(bottom: 10),

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFF111827),

        borderRadius: BorderRadius.circular(12),
      ),

      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          const Icon(Icons.circle, color: Colors.blue, size: 12),

          const SizedBox(width: 12),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [
                Text(
                  '${item['action'] ?? '-'}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                if ('${item['description'] ?? ''}'.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      '${item['description']}',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ),

                const SizedBox(height: 5),

                Text(
                  '${item['created_at'] ?? '-'}',
                  style: const TextStyle(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Section
  // ============================================================

  Widget _buildSection({
    required String title,
    required IconData icon,
    required Widget child,
    Widget? trailing,
  }) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),

        borderRadius: BorderRadius.circular(18),

        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Row(
            children: [
              Icon(icon, color: Colors.blue),

              const SizedBox(width: 10),

              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const Spacer(),

              if (trailing != null) trailing,
            ],
          ),

          const SizedBox(height: 20),

          child,
        ],
      ),
    );
  }

  // ============================================================
  // صندوق معلومات
  // ============================================================

  Widget _buildInfoBox(String title, String value, IconData icon) {
    return SizedBox(
      width: 280,

      child: Container(
        padding: const EdgeInsets.all(15),

        decoration: BoxDecoration(
          color: const Color(0xFF111827),

          borderRadius: BorderRadius.circular(12),
        ),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,

          children: [
            Icon(icon, color: Colors.blue, size: 20),

            const SizedBox(width: 10),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  Text(
                    title,
                    style: const TextStyle(color: Colors.grey, fontSize: 12),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    value,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,

                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // صندوق نص
  // ============================================================

  Widget _buildTextBox(String title, String value) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: const Color(0xFF111827),

        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,

        children: [
          Text(title, style: const TextStyle(color: Colors.grey, fontSize: 12)),

          const SizedBox(height: 8),

          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 14),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // حالة فارغة
  // ============================================================

  Widget _buildEmptySection(String text, IconData icon) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: const Color(0xFF111827),

        borderRadius: BorderRadius.circular(12),
      ),

      child: Column(
        children: [
          Icon(icon, size: 45, color: Colors.grey.shade700),

          const SizedBox(height: 10),

          Text(text, style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
