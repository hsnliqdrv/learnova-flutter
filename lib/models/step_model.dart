import 'package:hive/hive.dart';
import 'task_model.dart';

part 'step_model.g.dart';

@HiveType(typeId: 1)
class StepModel {
  @HiveField(0)
  String title;

  @HiveField(1)
  String description;

  @HiveField(2)
  double time;

  @HiveField(3)
  List<TaskModel> tasks;

  StepModel({
     this.title='',
     this.time=0,
     this.description='',
     List<TaskModel>? tasks
  }) : tasks = tasks ?? [];
}
