import 'package:flutter/material.dart';

import '../models/task_model.dart';
import 'add_task_screen.dart';

class DetailTaskScreen extends StatefulWidget {
  final Task task;
  final VoidCallback onDelete;
  final Function(Task) onEdit;

  const DetailTaskScreen({
    super.key,
    required this.task,
    required this.onDelete,
    required this.onEdit,
  });

  @override
  State<DetailTaskScreen> createState() => _DetailTaskScreenState();
}

class _DetailTaskScreenState extends State<DetailTaskScreen> {
  late Task task;

  @override
  void initState() {
    super.initState();
    task = widget.task;
  }

  String get formattedDeadline {
    final d = task.deadline;
    return '${d.day}/${d.month}/${d.year}';
  }

  Color get priorityColor {
    switch (task.priority) {
      case 'Tinggi':
        return Colors.red;
      case 'Sedang':
        return Colors.orange;
      case 'Rendah':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  void confirmDelete() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Tugas'),
        content: const Text('Yakin ingin menghapus tugas ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              widget.onDelete();
            },
            child: const Text('Hapus', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Tugas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              final result = await Navigator.push<Task>(
                context,
                MaterialPageRoute(
                  builder: (_) => AddTaskScreen(existingTask: task),
                ),
              );
              if (result != null) {
                setState(() {
                  task = result;
                });
                widget.onEdit(result);
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: confirmDelete,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      task.title,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.calendar_month, size: 18),
                        const SizedBox(width: 8),
                        Text('Deadline: $formattedDeadline'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.flag, size: 18, color: priorityColor),
                        const SizedBox(width: 8),
                        Text(
                          'Prioritas: ${task.priority}',
                          style: TextStyle(color: priorityColor),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Deskripsi',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      task.description.isEmpty ? '-' : task.description,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            SwitchListTile(
              title: Text(
                task.isDone ? 'Sudah Selesai' : 'Belum Selesai',
              ),
              value: task.isDone,
              onChanged: (value) {
                setState(() {
                  task.isDone = value;
                });
                widget.onEdit(task);
              },
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                ),
                icon: const Icon(Icons.delete),
                label: const Text('Hapus Tugas'),
                onPressed: confirmDelete,
              ),
            ),
          ],
        ),
      ),
    );
  }
}