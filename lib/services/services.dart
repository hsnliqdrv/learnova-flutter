import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';
import 'package:learnova/constants.dart';
import 'package:learnova/services/credits_service.dart';
import 'package:learnova/services/roadmap_service.dart';
import 'package:learnova/services/search_topics.dart';

Future<void> syncOperationCosts() async {
  print("Syncing operation costs...");
  final result;
  if (kUseFirebase) {
    final functions = FirebaseFunctions.instance;
    result = await functions.httpsCallable('getOperationCosts').call();
    await setOperationCosts(result.data['roadmapCreationCost'], result.data['taskGenerationCost']);
  } else {
    await setOperationCosts(1, 2);
  }
  print("Operation costs synced.");
}

class ServiceException implements Exception {
  final String message;

  ServiceException(this.message);

  @override
  String toString() => message; // Only print the message, not 'Exception:'
}

Future<void> setOperationCosts(int? roadmapGeneration, int? taskGeneration) async {
  final costsBox = await Hive.openBox('costs');
  if (roadmapGeneration != null) {
    await costsBox.put('roadmapGeneration', roadmapGeneration);
  }
  if (taskGeneration != null) {
    await costsBox.put('taskGeneration', taskGeneration);
  }
}

Future<Map<String, int>> getOperationCosts() async {
  final costsBox = await Hive.openBox('costs');
  var roadmapGeneration = costsBox.get('roadmapGeneration');
  var taskGeneration = costsBox.get('taskGeneration');
  if (roadmapGeneration == null || taskGeneration == null) {
    await syncOperationCosts();
    roadmapGeneration = costsBox.get('roadmapGeneration');
    taskGeneration = costsBox.get('taskGeneration');
  }
  return {'roadmapGeneration': roadmapGeneration, 'taskGeneration': taskGeneration};
}

Future<void> initializeServices() async {
  await RoadmapService.init();
  await CreditsService.init();
  await SearchTrie.loadFromAsset('assets/topics_tree.json');
}