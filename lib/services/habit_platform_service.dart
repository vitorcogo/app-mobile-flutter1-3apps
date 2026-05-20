import 'package:flutter/services.dart';
import '../models/habit.dart';

class HabitPlatformService {
  static const MethodChannel _channel = MethodChannel('habits_channel');

  Future<List<Habit>> getHabitsByType(String type) async {
    final List<dynamic> result = await _channel.invokeMethod(
      'getHabitsByType',
      {'type': type},
    );

    return result
        .map((item) => Habit.fromMap(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<Map<String, int>> getCounts() async {
    final Map<dynamic, dynamic> result = await _channel.invokeMethod(
      'getCounts',
    );

    return {
      'goodTotal': result['goodTotal'] ?? 0,
      'goodActive': result['goodActive'] ?? 0,
      'badTotal': result['badTotal'] ?? 0,
      'badActive': result['badActive'] ?? 0,
    };
  }

  Future<void> insertHabit({
    required String name,
    required String type,
    required bool isActive,
  }) async {
    await _channel.invokeMethod(
      'insertHabit',
      {
        'name': name,
        'type': type,
        'isActive': isActive,
      },
    );
  }

  Future<void> updateHabitName({
    required int id,
    required String name,
  }) async {
    await _channel.invokeMethod(
      'updateHabitName',
      {
        'id': id,
        'name': name,
      },
    );
  }

  Future<void> updateHabitStatus({
    required int id,
    required bool isActive,
  }) async {
    await _channel.invokeMethod(
      'updateHabitStatus',
      {
        'id': id,
        'isActive': isActive,
      },
    );
  }
}