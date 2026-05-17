class Habit {
  final String id;
  final String name;
  final String icon;
  final int color;
  final DateTime created;
  final Set<String> checkins; // 'yyyy-MM-dd' strings

  Habit({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    required this.created,
    required this.checkins,
  });

  bool isCheckedIn(DateTime date) {
    final key = '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
    return checkins.contains(key);
  }

  int get currentStreak => _computeStreak();

  int _computeStreak() {
    int streak = 0;
    final today = DateTime.now();
    final todayKey = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    
    // start from today or yesterday if today not checked
    DateTime d = checkins.contains(todayKey) ? today : today.subtract(const Duration(days: 1));
    
    while (true) {
      final key = '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      if (checkins.contains(key)) {
        streak++;
        d = d.subtract(const Duration(days: 1));
      } else {
        break;
      }
    }
    return streak;
  }

  int get totalCheckins => checkins.length;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'icon': icon,
        'color': color,
        'created': created.toIso8601String(),
        'checkins': checkins.toList(),
      };

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'],
        name: json['name'],
        icon: json['icon'],
        color: json['color'],
        created: DateTime.parse(json['created']),
        checkins: Set<String>.from(json['checkins'] ?? []),
      );
}

final List<Map<String, dynamic>> defaultIcons = [
  {'icon': 'fitness_center', 'label': '运动'},
  {'icon': 'book', 'label': '阅读'},
  {'icon': 'self_improvement', 'label': '冥想'},
  {'icon': 'water_drop', 'label': '喝水'},
  {'icon': 'local_cafe', 'label': '早起'},
  {'icon': 'bedtime', 'label': '早睡'},
  {'icon': 'brush', 'label': '刷牙'},
  {'icon': 'music_note', 'label': '练琴'},
  {'icon': 'translate', 'label': '学语言'},
  {'icon': 'code', 'label': '编程'},
  {'icon': 'edit_note', 'label': '日记'},
  {'icon': 'directions_run', 'label': '跑步'},
  {'icon': 'pets', 'label': '遛狗'},
  {'icon': 'spa', 'label': '护肤'},
  {'icon': 'eco', 'label': '环保'},
];

final List<int> habitColors = [
  0xFFE91E63, 0xFF2196F3, 0xFF4CAF50, 0xFFFF9800,
  0xFF9C27B0, 0xFF00BCD4, 0xFF795548, 0xFF607D8B,
];
