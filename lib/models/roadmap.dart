import 'package:hive/hive.dart';
import 'step_model.dart';

part 'roadmap.g.dart';

@HiveType(typeId: 0)
class Roadmap {
  @HiveField(0)
  String title;

  @HiveField(1)
  List<StepModel> steps;

  Roadmap({
     this.title='',
    List<StepModel>? steps
  }) : steps = steps ?? [];

  /// Reset all tasks to not done
  void resetProgress() {
    for (final step in steps) {
      for (final task in step.tasks) {
        task.done = false;
      }
    }
  }

  int get totalTasks {
    int total = 0;
    for (final step in steps) {
      total += step.tasks.length;
    }
    return total;
  }

  int get completedTasks {
    int completed = 0;
    for (final step in steps) {
      for (final task in step.tasks) {
        if (task.done) completed++;
      }
    }
    return completed;
  }

  double get totalTime {
    double total = 0;
    for (final step in steps) {
      total += step.time;
    }
    return total;
  }

  double get spentTime {
    double spent = 0;
    for (final step in steps) {
      for (final task in step.tasks) {
        if (task.done) spent += task.timeSpent;
      }
    }
    return spent;
  }
}
