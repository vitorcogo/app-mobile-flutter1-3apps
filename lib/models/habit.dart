class Habit {
  final int id;
  String name;
  bool isActive;
  String type;

  Habit({
    required this.id,
    required this.name,
    required this.isActive,
    required this.type,
  });

  factory Habit.fromMap(Map<String, dynamic> map) {
    return Habit(
      id: map['id'] is int ? map['id'] : int.parse(map['id'].toString()),
      name: map['name']?.toString() ?? '',
      isActive: map['isActive'] == true ||
          map['is_active'] == 1 ||
          map['is_active'] == true ||
          map['isActive'] == 1,
      type: map['type']?.toString() ?? 'good',
    );
  }
}