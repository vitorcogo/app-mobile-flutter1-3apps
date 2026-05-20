import 'package:flutter/material.dart';
import '../models/habit.dart';
import '../services/habit_platform_service.dart';

class HabitsListPage extends StatefulWidget {
  final String title;
  final String type;

  const HabitsListPage({
    super.key,
    required this.title,
    required this.type,
  });

  @override
  State<HabitsListPage> createState() => _HabitsListPageState();
}

class _HabitsListPageState extends State<HabitsListPage> {
  final HabitPlatformService _service = HabitPlatformService();
  final TextEditingController _controller = TextEditingController();

  List<Habit> habits = [];
  bool isLoading = true;

  int? editingHabitId;
  int? newHabitId;
  String originalName = '';

  @override
  void initState() {
    super.initState();
    loadHabits();
  }

  Future<void> loadHabits() async {
    setState(() {
      isLoading = true;
    });

    final loadedHabits = await _service.getHabitsByType(widget.type);

    setState(() {
      habits = loadedHabits;
      isLoading = false;
    });
  }

  void startEditing(Habit habit, {bool isNew = false}) {
    setState(() {
      editingHabitId = habit.id;
      newHabitId = isNew ? habit.id : null;
      originalName = habit.name;
      _controller.text = habit.name;
    });
  }

  Future<void> saveHabit(Habit habit) async {
    final text = _controller.text.trim();

    if (text.isEmpty) {
      if (newHabitId == habit.id) {
        setState(() {
          habits.removeWhere((item) => item.id == habit.id);
          editingHabitId = null;
          newHabitId = null;
          originalName = '';
          _controller.clear();
        });
      } else {
        setState(() {
          habit.name = originalName;
          editingHabitId = null;
          newHabitId = null;
          originalName = '';
          _controller.clear();
        });
      }
      return;
    }

    if (newHabitId == habit.id) {
      await _service.insertHabit(
        name: text,
        type: widget.type,
        isActive: true,
      );
    } else {
      await _service.updateHabitName(
        id: habit.id,
        name: text,
      );
    }

    editingHabitId = null;
    newHabitId = null;
    originalName = '';
    _controller.clear();

    await loadHabits();
  }

  void addHabit() {
    final newHabit = Habit(
      id: DateTime.now().millisecondsSinceEpoch * -1,
      name: '',
      isActive: true,
      type: widget.type,
    );

    setState(() {
      habits.add(newHabit);
    });

    startEditing(newHabit, isNew: true);
  }

  Future<void> toggleHabit(Habit habit, bool value) async {
    setState(() {
      habit.isActive = value;
    });

    await _service.updateHabitStatus(
      id: habit.id,
      isActive: value,
    );
  }

  Widget buildHabitItem(Habit habit) {
    final isEditing = editingHabitId == habit.id;

    if (isEditing) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: TextField(
            controller: _controller,
            autofocus: true,
            textInputAction: TextInputAction.done,
            decoration: const InputDecoration(
              hintText: 'Digite o nome do hábito',
              border: InputBorder.none,
            ),
            onSubmitted: (_) => saveHabit(habit),
            onTapOutside: (_) {
              saveHabit(habit);
              FocusScope.of(context).unfocus();
            },
          ),
        ),
      );
    }

    return Card(
      child: ListTile(
        leading: IconButton(
          icon: const Icon(Icons.edit),
          onPressed: () => startEditing(habit),
        ),
        title: Text(habit.name),
        trailing: Switch(
          value: habit.isActive,
          onChanged: (value) => toggleHabit(habit, value),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : habits.isEmpty
                      ? const Center(
                          child: Text(
                            'Nenhum hábito cadastrado.',
                            style: TextStyle(fontSize: 18),
                          ),
                        )
                      : ListView.builder(
                          itemCount: habits.length,
                          itemBuilder: (context, index) {
                            final habit = habits[index];
                            return buildHabitItem(habit);
                          },
                        ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: addHabit,
                icon: const Icon(Icons.add),
                label: const Text('Adicionar'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}