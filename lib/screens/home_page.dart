import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/habit_platform_service.dart';
import 'habits_list_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final HabitPlatformService _service = HabitPlatformService();

  List<Habit> goodHabits = [];
  List<Habit> badHabits = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final good = await _service.getHabitsByType('good');
      final bad = await _service.getHabitsByType('bad');

      setState(() {
        goodHabits = good;
        badHabits = bad;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Erro ao carregar hábitos.';
        isLoading = false;
      });
    }
  }

  int getActiveCount(List<Habit> habits) {
    return habits.where((habit) => habit.isActive).length;
  }

  Future<void> openHabitsList(String title, String type) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HabitsListPage(
          title: title,
          type: type,
        ),
      ),
    );

    await loadData();
  }

  Widget buildHabitCard({
    required String title,
    required List<Habit> habits,
    required VoidCallback onTap,
    required Color color,
  }) {
    return Card(
      elevation: 4,
      child: InkWell(
        onTap: onTap,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: color,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Total: ${habits.length}',
                style: const TextStyle(fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                'Ativos: ${getActiveCount(habits)}',
                style: const TextStyle(fontSize: 18),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String getStatusMessage() {
    final int goodActive = getActiveCount(goodHabits);
    final int badActive = getActiveCount(badHabits);

    if (goodActive > badActive) {
      return 'Parabéns fera! Seus hábitos bons estão prevalecendo sobre os hábitos ruins.';
    } else if (badActive > goodActive) {
      return 'Atenção! Seus hábitos ruins estão prevalecendo. Bora focar mais nos hábitos bons meu bruxo?';
    } else {
      return 'Seus hábitos bons e ruins estão equilibrados. Continue buscando melhorar.';
    }
  }

  Color getStatusCardColor() {
    final int goodActive = getActiveCount(goodHabits);
    final int badActive = getActiveCount(badHabits);

    if (goodActive > badActive) {
      return Colors.green.shade300;
    } else if (badActive > goodActive) {
      return Colors.red.shade400;
    } else {
      return Colors.orange.shade800;
    }
  }

  Color getStatusTextColor() {
    final int goodActive = getActiveCount(goodHabits);
    final int badActive = getActiveCount(badHabits);

    if (goodActive > badActive) {
      return Colors.black;
    } else if (badActive > goodActive) {
      return Colors.white;
    } else {
      return Colors.white;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Controle de Hábitos'),
        centerTitle: true,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : errorMessage != null
              ? Center(
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(fontSize: 18),
                  ),
                )
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: getStatusCardColor(),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          getStatusMessage(),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: getStatusTextColor(),
                          ),
                        ),
                      ),
                      buildHabitCard(
                        title: 'Hábitos Bons',
                        habits: goodHabits,
                        color: Colors.green,
                        onTap: () => openHabitsList('Hábitos Bons', 'good'),
                      ),
                      const SizedBox(height: 16),
                      buildHabitCard(
                        title: 'Hábitos Ruins',
                        habits: badHabits,
                        color: Colors.red,
                        onTap: () => openHabitsList('Hábitos Ruins', 'bad'),
                      ),
                    ],
                  ),
                ),
    );
  }
}