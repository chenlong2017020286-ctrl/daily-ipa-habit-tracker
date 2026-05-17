import 'package:flutter/material.dart';
import '../models/habit_model.dart';
import '../services/habit_storage.dart';

class AddHabitScreen extends StatefulWidget {
  const AddHabitScreen({super.key});

  @override
  State<AddHabitScreen> createState() => _AddHabitScreenState();
}

class _AddHabitScreenState extends State<AddHabitScreen> {
  final _nameController = TextEditingController();
  String _selectedIcon = defaultIcons.first['icon'] as String;
  int _selectedColor = habitColors.first;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('请输入习惯名称')));
      return;
    }
    final habit = Habit(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      icon: _selectedIcon,
      color: _selectedColor,
      created: DateTime.now(),
      checkins: {},
    );
    await HabitStorage.addHabit(habit);
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('新建习惯')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: '习惯名称', border: OutlineInputBorder()),
              autofocus: true,
            ),
            const SizedBox(height: 24),
            const Text('选择图标', style: TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: defaultIcons.map((item) {
                final iconName = item['icon'] as String;
                return ChoiceChip(
                  label: Column(
                    children: [
                      Icon(_iconForName(iconName), size: 24, color: _selectedIcon == iconName ? Colors.white : Color(_selectedColor)),
                      const SizedBox(height: 2),
                      Text(item['label'] as String, style: TextStyle(fontSize: 11, color: _selectedIcon == iconName ? Colors.white : null)),
                    ],
                  ),
                  selected: _selectedIcon == iconName,
                  onSelected: (_) => setState(() => _selectedIcon = iconName),
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            const Text('选择颜色', style: TextStyle(fontSize: 14, color: Colors.grey)),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: habitColors.map((c) => GestureDetector(
                    onTap: () => setState(() => _selectedColor = c),
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(
                        color: Color(c),
                        shape: BoxShape.circle,
                        border: _selectedColor == c ? Border.all(color: Colors.black, width: 3) : null,
                      ),
                    ),
                  )).toList(),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity, height: 48,
              child: FilledButton(onPressed: _save, child: const Text('创建习惯')),
            ),
          ],
        ),
      ),
    );
  }
}

IconData _iconForName(String name) {
  switch (name) {
    case 'fitness_center': return Icons.fitness_center;
    case 'book': return Icons.book;
    case 'self_improvement': return Icons.self_improvement;
    case 'water_drop': return Icons.water_drop;
    case 'local_cafe': return Icons.local_cafe;
    case 'bedtime': return Icons.bedtime;
    case 'brush': return Icons.brush;
    case 'music_note': return Icons.music_note;
    case 'translate': return Icons.translate;
    case 'code': return Icons.code;
    case 'edit_note': return Icons.edit_note;
    case 'directions_run': return Icons.directions_run;
    case 'pets': return Icons.pets;
    case 'spa': return Icons.spa;
    case 'eco': return Icons.eco;
    default: return Icons.check_circle;
  }
}
