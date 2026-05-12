import 'package:flutter/material.dart';

import '../models/task_model.dart';
import '../widgets/task_card.dart';
import 'add_task_screen.dart';
import 'detail_task_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  final List<Task> tasks = [];
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void addTask(Task task) {
    setState(() {
      tasks.add(task);
    });
  }

  void deleteTask(Task task) {
    setState(() {
      tasks.remove(task);
    });
  }

  List<Task> get semuaTugas => tasks;
  List<Task> get belumSelesai => tasks.where((t) => !t.isDone).toList();
  List<Task> get sudahSelesai => tasks.where((t) => t.isDone).toList();

  Widget buildList(List<Task> list) {
    if (list.isEmpty) {
      return const Center(
        child: Text(
          'Tidak ada tugas.',
          textAlign: TextAlign.center,
        ),
      );
    }
    return ListView.builder(
      itemCount: list.length,
      itemBuilder: (context, index) {
        final task = list[index];
        return GestureDetector(
          onTap: () async {
            await Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => DetailTaskScreen(
                  task: task,
                  onDelete: () {
                    deleteTask(task);
                    Navigator.pop(context);
                  },
                  onEdit: (updatedTask) {
                    setState(() {
                      final i = tasks.indexOf(task);
                      if (i != -1) tasks[i] = updatedTask;
                    });
                  },
                ),
              ),
            );
            setState(() {});
          },
          child: TaskCard(task: task),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reminder Tugas'),
        centerTitle: true,
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Semua'),
            Tab(text: 'Belum Selesai'),
            Tab(text: 'Selesai'),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Halo, Mahasiswa!',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 4),
            const Text('Jangan lupa selesaikan tugasmu'),
            const SizedBox(height: 12),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  buildList(semuaTugas),
                  buildList(belumSelesai),
                  buildList(sudahSelesai),
                ],
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          final result = await Navigator.push<Task>(
            context,
            MaterialPageRoute(builder: (_) => const AddTaskScreen()),
          );
          if (result != null) {
            addTask(result);
          }
        },
      ),
    );
  }
}