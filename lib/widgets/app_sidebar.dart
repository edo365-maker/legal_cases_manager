import 'package:flutter/material.dart';

class AppSidebar extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onItemSelected;

  const AppSidebar({
    super.key,
    required this.selectedIndex,
    required this.onItemSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 250,
      color: const Color(0xFF111827),
      child: Column(
        children: [
          const SizedBox(height: 35),

          const Icon(Icons.gavel_rounded, color: Colors.white, size: 55),

          const SizedBox(height: 12),

          const Text(
            'إدارة القضايا',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 35),

          _item(icon: Icons.dashboard_rounded, title: 'الرئيسية', index: 0),

          _item(icon: Icons.folder_rounded, title: 'القضايا', index: 1),

          _item(icon: Icons.people_alt_rounded, title: 'الموكلين', index: 2),

          _item(icon: Icons.event_rounded, title: 'الجلسات', index: 3),

          _item(icon: Icons.attach_file_rounded, title: 'المستندات', index: 4),

          _item(icon: Icons.bar_chart_rounded, title: 'التقارير', index: 5),

          const Spacer(),

          _item(icon: Icons.settings_rounded, title: 'الإعدادات', index: 6),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _item({
    required IconData icon,
    required String title,
    required int index,
  }) {
    final selected = selectedIndex == index;

    return InkWell(
      onTap: () => onItemSelected(index),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: selected ? const Color(0xFF334155) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(icon, color: selected ? Colors.white : Colors.grey.shade500),

            const SizedBox(width: 14),

            Text(
              title,
              style: TextStyle(
                color: selected ? Colors.white : Colors.grey.shade400,
                fontSize: 15,
                fontWeight: selected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
