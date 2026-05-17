import 'package:flutter/material.dart';
import '../models/habit_model.dart';
import '../services/habit_storage.dart';
import 'add_habit_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<Habit> _habits = [];
  DateTime _selectedDate = DateTime.now();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final list = await HabitStorage.load();
    if (mounted) setState(() => _habits = list);
  }

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  String _dayLabel(DateTime d) {
    final days = ['一', '二', '三', '四', '五', '六', '日'];
    return days[d.weekday - 1];
  }

  List<DateTime> _weekDays() {
    final start = _selectedDate.subtract(Duration(days: _selectedDate.weekday - 1));
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  @override
  Widget build(BuildContext context) {
    final weekDays = _weekDays();
    final today = DateTime.now();
    final todayKey = _dateKey(today);
    final selectedKey = _dateKey(_selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('习惯打卡'),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: Column(
        children: [
          // Week selector
          Container(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => setState(() => _selectedDate = _selectedDate.subtract(const Duration(days: 7))),
                ),
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: weekDays.map((d) {
                      final dateKey = _dateKey(d);
                      final isToday = _dateKey(today) == dateKey;
                      final isSelected = selectedKey == dateKey;
                      int count = 0;
                      for (final h in _habits) {
                        if (h.checkins.contains(dateKey)) count++;
                      }
                      final progress = _habits.isEmpty ? 0.0 : count / _habits.length;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedDate = d),
                        child: Container(
                          width: 40,
                          decoration: isSelected
                              ? BoxDecoration(
                                  color: Theme.of(context).colorScheme.primary,
                                  borderRadius: BorderRadius.circular(12),
                                )
                              : null,
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            children: [
                              Text(_dayLabel(d),
                                  style: TextStyle(fontSize: 11, color: isSelected ? Colors.white : Colors.grey)),
                              const SizedBox(height: 2),
                              Text('${d.day}',
                                  style: TextStyle(fontSize: 16, fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
                                      color: isSelected ? Colors.white : null)),
                              if (_habits.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Container(
                                  width: 24, height: 3,
                                  decoration: BoxDecoration(
                                    color: isSelected ? Colors.white70 : Theme.of(context).colorScheme.primary.withValues(alpha: 0.5),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                  child: FractionallySizedBox(
                                    alignment: Alignment.centerLeft,
                                    widthFactor: progress,
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: isSelected ? Colors.white : Theme.of(context).colorScheme.primary,
                                        borderRadius: BorderRadius.circular(2),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () {
                    final next = _selectedDate.add(const Duration(days: 7));
                    if (!next.isAfter(today.add(const Duration(days: 1)))) {
                      setState(() => _selectedDate = next);
                    }
                  },
                ),
              ],
            ),
          ),
          // Habit list
          Expanded(
            child: _habits.isEmpty
                ? const Center(child: Text('还没有习惯，点击右下角添加'))
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: _habits.length,
                    itemBuilder: (context, index) {
                      final h = _habits[index];
                      final checked = h.checkins.contains(selectedKey);
                      final streak = h.currentStreak;
                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: Color(h.color).withValues(alpha: 0.2),
                            child: Icon(_iconForName(h.icon), color: Color(h.color)),
                          ),
                          title: Text(h.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                          subtitle: Row(
                            children: [
                              Icon(Icons.local_fire_department, size: 16, color: streak > 0 ? Colors.orange : Colors.grey),
                              Text(' $streak天', style: TextStyle(color: streak > 0 ? Colors.orange : Colors.grey, fontSize: 13)),
                              const SizedBox(width: 12),
                              const Icon(Icons.check_circle_outline, size: 14, color: Colors.grey),
                              Text(' ${h.totalCheckins}次', style: const TextStyle(color: Colors.grey, fontSize: 13)),
                            ],
                          ),
                          trailing: Checkbox(
                            value: checked,
                            onChanged: selectedKey == todayKey || _selectedDate.isBefore(today)
                                ? (_) async {
                                    await HabitStorage.toggleCheckin(h.id);
                                    _load();
                                  }
                                : null,
                          ),
                          onLongPress: () {
                            showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: Text('删除"${h.name}"？'),
                                content: const Text('将删除所有打卡记录'),
                                actions: [
                                  TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('取消')),
                                  TextButton(
                                    onPressed: () async {
                                      await HabitStorage.deleteHabit(h.id);
                                      if (ctx.mounted) Navigator.pop(ctx);
                                      _load();
                                    },
                                    child: const Text('删除', style: TextStyle(color: Colors.red)),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AddHabitScreen())).then((_) => _load()),
        child: const Icon(Icons.add),
      ),
    );
  }

  IconData _iconForName(String name) {
    for (final item in defaultIcons) {
      if (item['icon'] == name) {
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
        }
      }
    }
    return Icons.check_circle;
  }
}
