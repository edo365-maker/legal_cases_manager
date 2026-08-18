import 'package:flutter/material.dart';

import '../../core/database/app_database.dart';

class AddCaseScreen extends StatefulWidget {
  const AddCaseScreen({super.key});

  @override
  State<AddCaseScreen> createState() => _AddCaseScreenState();
}

class _AddCaseScreenState extends State<AddCaseScreen> {
  final _formKey = GlobalKey<FormState>();

  final caseNumberController = TextEditingController();
  final caseYearController = TextEditingController();
  final clientController = TextEditingController();
  final courtController = TextEditingController();
  final departmentController = TextEditingController();
  final caseTypeController = TextEditingController();
  final opponentController = TextEditingController();
  final lawyerController = TextEditingController();
  final openingDateController = TextEditingController();
  final notesController = TextEditingController();

  String selectedStatus = 'متداولة';

  bool isSaving = false;

  final List<String> statuses = [
    'متداولة',
    'محجوزة للحكم',
    'منتهية',
    'تحت الفحص',
  ];

  @override
  void initState() {
    super.initState();

    caseYearController.text = DateTime.now().year.toString();

    openingDateController.text = DateTime.now()
        .toIso8601String()
        .split('T')
        .first;
  }

  @override
  void dispose() {
    caseNumberController.dispose();
    caseYearController.dispose();
    clientController.dispose();
    courtController.dispose();
    departmentController.dispose();
    caseTypeController.dispose();
    opponentController.dispose();
    lawyerController.dispose();
    openingDateController.dispose();
    notesController.dispose();

    super.dispose();
  }

  // ============================================================
  // حفظ القضية
  // ============================================================

  Future<void> saveCase() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final db = AppDatabase.instance.database;

      // --------------------------------------------------------
      // البحث عن الموكل
      // --------------------------------------------------------

      int? clientId;

      final clientName = clientController.text.trim();

      final existingClient = await db.query(
        'clients',
        where: 'name = ?',
        whereArgs: [clientName],
        limit: 1,
      );

      if (existingClient.isNotEmpty) {
        clientId = existingClient.first['id'] as int;
      } else {
        clientId = await db.insert('clients', {
          'name': clientName,
          'created_at': DateTime.now().toIso8601String(),
        });
      }

      // --------------------------------------------------------
      // إضافة القضية
      // --------------------------------------------------------

      final caseId = await db.insert('cases', {
        'case_number': caseNumberController.text.trim(),
        'case_year':
            int.tryParse(caseYearController.text.trim()) ?? DateTime.now().year,

        'client_id': clientId,

        'court': courtController.text.trim(),

        'department': departmentController.text.trim(),

        'case_type': caseTypeController.text.trim(),

        'status': selectedStatus,

        'opponent': opponentController.text.trim(),

        'lawyer': lawyerController.text.trim(),

        'opening_date': openingDateController.text.trim(),

        'notes': notesController.text.trim(),

        'created_at': DateTime.now().toIso8601String(),
      });

      // --------------------------------------------------------
      // إضافة سجل في التاريخ
      // --------------------------------------------------------

      await db.insert('case_history', {
        'case_id': caseId,
        'action': 'إضافة قضية',
        'description':
            'تم إنشاء القضية رقم ${caseNumberController.text.trim()}',
        'created_at': DateTime.now().toIso8601String(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('تم حفظ القضية بنجاح'),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pop(context, true);
    } catch (e) {
      debugPrint('Save case error: $e');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('حدث خطأ أثناء حفظ القضية: $e'),
          backgroundColor: Colors.red,
        ),
      );

      setState(() {
        isSaving = false;
      });
    }
  }

  // ============================================================
  // اختيار التاريخ
  // ============================================================

  Future<void> selectOpeningDate() async {
    DateTime initialDate = DateTime.now();

    try {
      initialDate = DateTime.parse(openingDateController.text);
    } catch (_) {}

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
    );

    if (selectedDate == null) return;

    setState(() {
      openingDateController.text =
          '${selectedDate.year}-'
          '${selectedDate.month.toString().padLeft(2, '0')}-'
          '${selectedDate.day.toString().padLeft(2, '0')}';
    });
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

        leading: IconButton(
          onPressed: () {
            Navigator.pop(context);
          },
          icon: const Icon(Icons.arrow_back, color: Colors.white),
        ),

        title: const Text(
          'إضافة قضية جديدة',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),

      body: Form(
        key: _formKey,

        child: SingleChildScrollView(
          padding: const EdgeInsets.all(25),

          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1100),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,

                children: [
                  _buildPageHeader(),

                  const SizedBox(height: 25),

                  _buildBasicInformation(),

                  const SizedBox(height: 20),

                  _buildCaseInformation(),

                  const SizedBox(height: 20),

                  _buildAdditionalInformation(),

                  const SizedBox(height: 30),

                  _buildSaveButton(),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // عنوان الصفحة
  // ============================================================

  Widget _buildPageHeader() {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(25),

      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(18),
      ),

      child: const Row(
        children: [
          Icon(Icons.gavel_rounded, color: Colors.blue, size: 40),

          SizedBox(width: 15),

          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'إضافة قضية جديدة',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),

              SizedBox(height: 6),

              Text(
                'أدخل جميع بيانات القضية ثم اضغط حفظ',
                style: TextStyle(color: Colors.grey, fontSize: 14),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // البيانات الأساسية
  // ============================================================

  Widget _buildBasicInformation() {
    return _section(
      title: 'البيانات الأساسية',
      icon: Icons.folder_rounded,

      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _textField(
                  controller: caseNumberController,
                  label: 'رقم القضية',
                  hint: 'مثال: 1250',
                  icon: Icons.numbers,
                  required: true,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: _textField(
                  controller: caseYearController,
                  label: 'سنة القضية',
                  hint: 'مثال: 2026',
                  icon: Icons.calendar_today,
                  keyboardType: TextInputType.number,
                  required: true,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          _textField(
            controller: clientController,
            label: 'اسم الموكل',
            hint: 'اكتب اسم الموكل',
            icon: Icons.person,
            required: true,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // بيانات القضية
  // ============================================================

  Widget _buildCaseInformation() {
    return _section(
      title: 'بيانات القضية',
      icon: Icons.balance_rounded,

      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _textField(
                  controller: courtController,
                  label: 'المحكمة',
                  hint: 'مثال: محكمة كفر الشيخ',
                  icon: Icons.account_balance,
                  required: true,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: _textField(
                  controller: departmentController,
                  label: 'الدائرة',
                  hint: 'مثال: الدائرة الثانية',
                  icon: Icons.business,
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: _textField(
                  controller: caseTypeController,
                  label: 'نوع القضية',
                  hint: 'مثال: مدني / جنائي / أسرة',
                  icon: Icons.category,
                  required: true,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(child: _buildStatusDropdown()),
            ],
          ),

          const SizedBox(height: 15),

          Row(
            children: [
              Expanded(
                child: _textField(
                  controller: opponentController,
                  label: 'الخصم',
                  hint: 'اسم الخصم',
                  icon: Icons.person_outline,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: _textField(
                  controller: lawyerController,
                  label: 'المحامي',
                  hint: 'اسم المحامي',
                  icon: Icons.badge,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // البيانات الإضافية
  // ============================================================

  Widget _buildAdditionalInformation() {
    return _section(
      title: 'بيانات إضافية',
      icon: Icons.info_outline,

      child: Column(
        children: [
          TextFormField(
            controller: openingDateController,

            readOnly: true,

            onTap: selectOpeningDate,

            style: const TextStyle(color: Colors.white),

            decoration: _inputDecoration(
              label: 'تاريخ فتح القضية',
              icon: Icons.calendar_month,
            ),
          ),

          const SizedBox(height: 15),

          TextFormField(
            controller: notesController,

            maxLines: 5,

            style: const TextStyle(color: Colors.white),

            decoration: _inputDecoration(label: 'ملاحظات', icon: Icons.notes),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // Dropdown الحالة
  // ============================================================

  Widget _buildStatusDropdown() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'حالة القضية',
          style: TextStyle(color: Colors.white, fontSize: 14),
        ),

        const SizedBox(height: 8),

        Container(
          height: 58,

          padding: const EdgeInsets.symmetric(horizontal: 15),

          decoration: BoxDecoration(
            color: const Color(0xFF111827),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.white.withOpacity(0.08)),
          ),

          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedStatus,

              isExpanded: true,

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
  // حقل نص
  // ============================================================

  Widget _textField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    bool required = false,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,

      keyboardType: keyboardType,

      style: const TextStyle(color: Colors.white),

      validator: required
          ? (value) {
              if (value == null || value.trim().isEmpty) {
                return 'هذا الحقل مطلوب';
              }

              return null;
            }
          : null,

      decoration: _inputDecoration(label: label, hint: hint, icon: icon),
    );
  }

  // ============================================================
  // شكل الحقول
  // ============================================================

  InputDecoration _inputDecoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,

      hintText: hint,

      labelStyle: const TextStyle(color: Colors.grey),

      hintStyle: const TextStyle(color: Colors.grey),

      prefixIcon: Icon(icon, color: Colors.blue),

      filled: true,

      fillColor: const Color(0xFF111827),

      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),

      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Colors.white.withOpacity(0.06)),
      ),

      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.blue, width: 1.5),
      ),

      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }

  // ============================================================
  // Section
  // ============================================================

  Widget _section({
    required String title,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,

      padding: const EdgeInsets.all(22),

      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(18),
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
            ],
          ),

          const SizedBox(height: 20),

          child,
        ],
      ),
    );
  }

  // ============================================================
  // زر الحفظ
  // ============================================================

  Widget _buildSaveButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,

      child: ElevatedButton.icon(
        onPressed: isSaving ? null : saveCase,

        icon: isSaving
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : const Icon(Icons.save_rounded),

        label: Text(
          isSaving ? 'جاري الحفظ...' : 'حفظ القضية',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),

        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          foregroundColor: Colors.white,

          disabledBackgroundColor: Colors.blue.withOpacity(0.5),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );
  }
}
