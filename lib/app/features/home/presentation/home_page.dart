import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:smart_tasks/app/core/app_theme.dart';
import 'package:smart_tasks/app/core/di.dart';
import 'package:smart_tasks/app/services/supabase_service.dart';

import '../../activities/domain/activities_repository.dart';
import '../../auth/application/auth_cubit.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context),
            const SizedBox(height: 20),
            _buildSearchBar(context),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildMyTaskSection(context),
                    const SizedBox(height: 20),
                    _buildLatestProjectSection(context),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavBar(context),
      floatingActionButton: Container(
        height: 64,
        width: 64,
        decoration: BoxDecoration(
          color: AppTheme.primaryPurple,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppTheme.primaryPurple.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: IconButton(
          icon: const Icon(Icons.add, color: Colors.white, size: 32),
          onPressed: () => _showCreateTaskModal(context),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
    );
  }

  Widget _buildHeader(BuildContext context) {
    final user = context.read<AuthCubit>().state is Authenticated
        ? (context.read<AuthCubit>().state as Authenticated).user
        : null;
    final userName =
        user?.userMetadata?['name'] ?? user?.email?.split('@')[0] ?? 'Usuario';
    final avatarUrl = user?.userMetadata?['avatar_url'];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Hola, $userName',
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              const SizedBox(height: 4),
              Text(
                '¡Que tengas un buen día!',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
          CircleAvatar(
            radius: 24,
            backgroundColor: Colors.grey[200],
            backgroundImage: avatarUrl != null
                ? NetworkImage(avatarUrl)
                : NetworkImage(
                    'https://ui-avatars.com/api/?name=$userName&background=random'),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 50,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: TextField(
                decoration: InputDecoration(
                  hintText: 'Buscar aquí...',
                  hintStyle: TextStyle(color: Colors.grey[400]),
                  prefixIcon: Icon(Icons.search, color: Colors.grey[400]),
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 16),
          Container(
            height: 50,
            width: 50,
            decoration: BoxDecoration(
              color: AppTheme.primaryPurple,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.tune, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildMyTaskSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Text('Mis Tareas',
              style: Theme.of(context).textTheme.headlineMedium),
        ),
        const SizedBox(height: 16),
        SizedBox(
          height: 180,
          child: FutureBuilder<List<Map<String, dynamic>>>(
            future: _fetchMyTasks(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final tasks = snapshot.data ?? [];
              if (tasks.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: const Text('No tienes tareas pendientes',
                      style: TextStyle(color: Colors.grey)),
                );
              }
              return ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 24),
                itemCount: tasks.length,
                separatorBuilder: (_, __) => const SizedBox(width: 16),
                itemBuilder: (context, index) {
                  final task = tasks[index];
                  // Asumimos un progreso ficticio o calculado si existiera subtareas
                  // Por ahora mostramos datos reales de la tarea
                  return _buildTaskCard(
                    context,
                    title: task['title'] ?? 'Sin título',
                    tasks: 'Pendiente', // Podría ser status
                    progress: 0.0, // TODO: Calcular progreso real
                    color1: const Color(0xFF9C2CF3),
                    color2: const Color(0xFF7B61FF),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Future<List<Map<String, dynamic>>> _fetchMyTasks() async {
    final client = di<SupabaseService>().client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) return [];

    // Traer tareas pendientes
    final response = await client
        .from('activities')
        .select()
        .eq('user_id', userId)
        .eq('status', 'scheduled')
        .order('start_at', ascending: true)
        .limit(5);

    return List<Map<String, dynamic>>.from(response);
  }

  Widget _buildTaskCard(
    BuildContext context, {
    required String title,
    required String tasks,
    required double progress,
    required Color color1,
    required Color color2,
  }) {
    return Container(
      width: 280,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color1, color2],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: color2.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                tasks,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.8),
                  fontSize: 14,
                ),
              ),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Progress', style: TextStyle(color: Colors.white)),
              Text('${(progress * 100).toInt()}%',
                  style: const TextStyle(color: Colors.white)),
            ],
          ),
          LinearProgressIndicator(
            value: progress,
            backgroundColor: Colors.white.withOpacity(0.3),
            valueColor: const AlwaysStoppedAnimation(Colors.white),
            minHeight: 6,
            borderRadius: BorderRadius.circular(10),
          ),
        ],
      ),
    );
  }

  Widget _buildLatestProjectSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Text('Proyectos Recientes',
              style: Theme.of(context).textTheme.headlineMedium),
        ),
        const SizedBox(height: 16),
        FutureBuilder<List<Map<String, dynamic>>>(
          future: _fetchProjects(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                  child: Padding(
                      padding: EdgeInsets.all(16),
                      child: CircularProgressIndicator()));
            }
            final projects = snapshot.data ?? [];
            if (projects.isEmpty) {
              return const Padding(
                padding: EdgeInsets.symmetric(horizontal: 24),
                child: Text('No hay proyectos aún',
                    style: TextStyle(color: Colors.grey)),
              );
            }
            return Column(
              children: projects
                  .map((proj) => _buildProjectItem(
                        title: proj['title'] ?? 'Sin nombre',
                        date: DateFormat('d MMMM yyyy', 'es')
                            .format(DateTime.parse(proj['created_at'])),
                        icon: IconData(
                            proj['icon_codepoint'] ?? Icons.folder.codePoint,
                            fontFamily: 'MaterialIcons'),
                        iconColor: Color(proj['color_start'] ?? 0xFF7B61FF),
                      ))
                  .toList(),
            );
          },
        ),
      ],
    );
  }

  Future<List<Map<String, dynamic>>> _fetchProjects() async {
    final client = di<SupabaseService>().client;
    final userId = client.auth.currentUser?.id;
    if (userId == null) return [];

    final response = await client
        .from('projects')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false)
        .limit(5);
    return List<Map<String, dynamic>>.from(response);
  }

  Widget _buildProjectItem({
    required String title,
    required String date,
    required IconData icon,
    required Color iconColor,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: iconColor),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: AppTheme.darkText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  date,
                  style: const TextStyle(
                    color: AppTheme.lightText,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const Icon(Icons.more_vert, color: Colors.grey),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context) {
    return BottomAppBar(
      color: Colors.white,
      shape: const CircularNotchedRectangle(),
      notchMargin: 8,
      child: SizedBox(
        height: 60,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon:
                  const Icon(Icons.home_filled, color: AppTheme.primaryPurple),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.calendar_today, color: Colors.grey),
              onPressed: () {
                context.go('/calendar');
              },
            ),
            const SizedBox(width: 40), // Space for FAB
            IconButton(
              icon: const Icon(Icons.chat_bubble_outline, color: Colors.grey),
              onPressed: () {},
            ),
            IconButton(
              icon: const Icon(Icons.person_outline, color: Colors.grey),
              onPressed: () {
                context.go('/profile');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showCreateTaskModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => const CreateTaskSheet(),
    );
  }
}

class CreateTaskSheet extends StatefulWidget {
  const CreateTaskSheet({super.key});

  @override
  State<CreateTaskSheet> createState() => _CreateTaskSheetState();
}

class _CreateTaskSheetState extends State<CreateTaskSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  DateTime? _date;
  TimeOfDay? _startTime;
  TimeOfDay? _endTime;
  int _priority = 2;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Nueva Tarea',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 20),
          TextField(
            controller: _titleController,
            decoration: InputDecoration(
              labelText: 'Título',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _descController,
            decoration: InputDecoration(
              labelText: 'Descripción',
              border:
                  OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 16),
          // TODO: Agregar selector de Proyecto aquí
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final d = await showDatePicker(
                      context: context,
                      firstDate:
                          DateTime.now().subtract(const Duration(days: 1)),
                      lastDate: DateTime.now().add(const Duration(days: 365)),
                      initialDate: _date ?? DateTime.now(),
                    );
                    if (d != null) setState(() => _date = d);
                  },
                  child: Text(_date == null
                      ? 'Fecha'
                      : DateFormat('dd MMM', 'es').format(_date!)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final t = await showTimePicker(
                        context: context,
                        initialTime: _startTime ?? TimeOfDay.now());
                    if (t != null) setState(() => _startTime = t);
                  },
                  child: Text(_startTime == null
                      ? 'Inicio'
                      : _startTime!.format(context)),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  onPressed: () async {
                    final t = await showTimePicker(
                        context: context,
                        initialTime: _endTime ?? TimeOfDay.now());
                    if (t != null) setState(() => _endTime = t);
                  },
                  child: Text(
                      _endTime == null ? 'Fin' : _endTime!.format(context)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              const Text('Prioridad:'),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Alta'),
                selected: _priority == 1,
                onSelected: (_) => setState(() => _priority = 1),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Media'),
                selected: _priority == 2,
                onSelected: (_) => setState(() => _priority = 2),
              ),
              const SizedBox(width: 8),
              ChoiceChip(
                label: const Text('Baja'),
                selected: _priority == 3,
                onSelected: (_) => setState(() => _priority = 3),
              ),
            ],
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () async {
                if (_titleController.text.trim().isEmpty ||
                    _date == null ||
                    _startTime == null ||
                    _endTime == null) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Completa título, fecha y horas')));
                  return;
                }
                final startAt = DateTime(_date!.year, _date!.month, _date!.day,
                    _startTime!.hour, _startTime!.minute);
                final endAt = DateTime(_date!.year, _date!.month, _date!.day,
                    _endTime!.hour, _endTime!.minute);
                try {
                  // TODO: Pasar el projectId seleccionado
                  await ActivitiesRepository().create(
                    title: _titleController.text.trim(),
                    description: _descController.text.trim().isEmpty
                        ? null
                        : _descController.text.trim(),
                    startAt: startAt,
                    endAt: endAt,
                    priority: _priority,
                  );
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Tarea creada')));
                    context.go('/calendar');
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Error al crear: $e')));
                }
              },
              child: const Text('Crear Tarea'),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}
