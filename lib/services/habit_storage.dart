import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/habit_model.dart';

class HabitStorage {
  static const _key = 'habits';

  static Future<List<Habit>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList(_key) ?? [];
    return data.map((s) => Habit.fromJson(json.decode(s))).toList();
  }

  static Future<void> save(List<Habit> habits) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_key, habits.map((h) => json.encode(h.toJson())).toList());
  }

  static Future<void> addHabit(Habit h) async {
    final list = await load();
    list.add(h);
    await save(list);
  }

  static Future<void> deleteHabit(String id) async {
    final list = await load();
    list.removeWhere((h) => h.id == id);
    await save(list);
  }

  static Future<void> toggleCheckin(String id) async {
    final list = await load();
    final idx = list.indexWhere((h) => h.id == id);
    if (idx == -1) return;
    final h = list[idx];
    final now = DateTime.now();
    final key = '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final updated = Habit(
      id: h.id, name: h.name, icon: h.icon, color: h.color,
      created: h.created,
      checkins: h.checkins.contains(key)
          ? (h.checkins..remove(key))
          : (h.checkins..add(key)),
    );
    list[idx] = updated;
    await save(list);
  }
}
