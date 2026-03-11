import 'package:hive/hive.dart';

part 'task_model.g.dart';

@HiveType(typeId: 2)
class TaskModel {
  @HiveField(0)
  String name;

  @HiveField(1)
  double timeSpent;

  @HiveField(2)
  String type;

  @HiveField(3)
  bool done;

  TaskModel({
    this.name='',
    this.type='',
    this.timeSpent=0,
    this.done=false
  });
}
