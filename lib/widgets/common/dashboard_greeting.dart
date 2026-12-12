import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DashboardGreeting extends StatelessWidget {
  final String name;
  final String role;

  const DashboardGreeting({super.key, required this.name, required this.role});

  @override
  Widget build(BuildContext context) {
    final hour = DateTime.now().hour;

    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';

    final today = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$greeting, $name',
          style: const TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
            color: Color(0xFF293B78),
          ),
        ),
        const SizedBox(height: 5),
        Text(
          '$role · $today',
          style: const TextStyle(fontSize: 12, color: Color(0xFF75809C)),
        ),
      ],
    );
  }
}
