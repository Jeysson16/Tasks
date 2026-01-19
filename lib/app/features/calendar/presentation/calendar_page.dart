import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/di.dart';
import '../../../services/supabase_service.dart';

class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});
  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime selected = DateTime.now();

  @override
  Widget build(BuildContext context) {
    final client = di<SupabaseService>().client;
    final userId = client.auth.currentUser?.id;
    final startDay = DateTime(selected.year, selected.month, selected.day);
    final endDay = startDay.add(const Duration(days: 1));

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(onPressed: () => context.pop(), icon: const Icon(Icons.arrow_back_ios)),
                  Text(DateFormat('MMMM, d', 'es').format(selected), style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const CircleAvatar(radius: 20, backgroundImage: NetworkImage('https://i.pravatar.cc/100?img=5')),
                ],
              ),
            ),
            SizedBox(
              height: 74,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: 7,
                itemBuilder: (_, i) {
                  final date = DateTime.now().add(Duration(days: i - 2));
                  final active = DateUtils.isSameDay(date, selected);
                  return GestureDetector(
                    onTap: () => setState(() => selected = date),
                    child: Container(
                      width: 56,
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: active ? const Color(0xFF8F67E8) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 8)],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('${date.day}', style: TextStyle(color: active ? Colors.white : Colors.black, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 4),
                          Text(DateFormat('EEE', 'es').format(date).toUpperCase(), style: TextStyle(color: active ? Colors.white70 : Colors.grey)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12),
              child: const Align(
                alignment: Alignment.centerLeft,
                child: Text('Tareas de Hoy', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
            ),
            Expanded(
              child: FutureBuilder<List<Map<String, dynamic>>>(
                future: userId == null
                    ? Future.value([])
                    : client
                        .from('activities')
                        .select()
                        .eq('user_id', userId)
                        .gte('start_at', startDay.toIso8601String())
                        .lt('start_at', endDay.toIso8601String()),
                builder: (context, snapshot) {
                  final items = snapshot.data ?? [];
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (items.isEmpty) {
                    return const Center(child: Text('Sin tareas para hoy'));
                  }
                  return ListView.separated(
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    itemBuilder: (_, i) {
                      final it = items[i];
                      final start = DateTime.parse(it['start_at']);
                      final end = DateTime.parse(it['end_at']);
                      final range = '${DateFormat('hh:mm a').format(start)} - ${DateFormat('hh:mm a').format(end)}';
                      final color = _cardColorByPriority(it['priority'] ?? 2);
                      return _TaskCard(
                        title: it['title'],
                        subtitle: range,
                        color: color,
                      );
                    },
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemCount: items.length,
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomAppBar(
        color: Colors.white,
        shape: const CircularNotchedRectangle(),
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(onPressed: () => context.go('/'), icon: const Icon(Icons.home_outlined, color: Colors.grey)),
              IconButton(onPressed: () {}, icon: const Icon(Icons.calendar_today, color: Color(0xFF8F67E8))),
              const SizedBox(width: 40),
              IconButton(onPressed: () {}, icon: const Icon(Icons.chat_bubble_outline, color: Colors.grey)),
              IconButton(onPressed: () => context.go('/profile'), icon: const Icon(Icons.person_outline, color: Colors.grey)),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.go('/'),
        child: const Icon(Icons.add),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Color _cardColorByPriority(int p) {
    if (p == 1) return const Color(0xFF8F67E8);
    if (p == 2) return const Color(0xFFFFB74D);
    return const Color(0xFF4AC7FF);
  }
}

class _TaskCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color color;
  const _TaskCard({required this.title, required this.subtitle, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [color.withOpacity(0.9), color.withOpacity(0.7)]),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 10, offset: const Offset(0, 6))],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(title, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 6),
          Text(subtitle, style: const TextStyle(color: Colors.white70)),
        ],
      ),
    );
  }
}
