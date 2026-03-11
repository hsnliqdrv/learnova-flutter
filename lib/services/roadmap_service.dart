import 'dart:convert';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/cupertino.dart';
import 'package:hive/hive.dart';
import 'package:learnova/constants.dart';
import 'package:learnova/sample_data.dart';
import 'package:learnova/models/roadmap.dart';
import 'package:learnova/models/step_model.dart';
import 'package:learnova/models/task_model.dart';
import 'package:learnova/services/credits_service.dart';
import 'package:learnova/services/services.dart';
import 'package:crypto/crypto.dart';

List<StepModel> listToSteps(List<dynamic> rawList) {
  return rawList.map((stepRaw) {
    final stepTitle = stepRaw[0] as String;
    final stepTime = (stepRaw[1] as num).toDouble();

    return StepModel(title: stepTitle, time: stepTime);
  }).toList();
}

class RoadmapService {
  static String get _currentUid {
    final uid =
        kUseFirebase ? FirebaseAuth.instance.currentUser?.uid : "fake_uid";
    if (uid == null) {
      throw StateError(
          'Cannot access RoadmapService: User is not authenticated.');
    }
    return uid;
  }

  static String _generateTaskKey(String topic, String step, String task) {
    final rawKey = "$topic|$step|$task";
    return sha256.convert(utf8.encode(rawKey)).toString();
  }

  static String get roadmapsBoxName {
    return 'roadmaps_$_currentUid';
  }

  static String get taskContentBoxName {
    return 'taskContent_$_currentUid';
  }

  /// Initialize Hive box (call this before using the service)
  static Future<void> init() async {
    await Hive.openBox<Roadmap>(roadmapsBoxName);
    await Hive.openLazyBox<String>(taskContentBoxName);
  }

  static Future<void> addRoadmap(Roadmap roadmap) async {
    final box = await Hive.openBox<Roadmap>(roadmapsBoxName);
    await box.put(roadmap.title, roadmap);
  }

  static Future<Roadmap?> getRoadmap(String title) async {
    final box = await Hive.openBox<Roadmap>(roadmapsBoxName);
    return box.get(title);
  }

  static Future<void> updateRoadmap(String title, Roadmap newRoadmap) async {
    final box = await Hive.openBox<Roadmap>(roadmapsBoxName);
    await box.put(title, newRoadmap);
  }

  static Future<void> deleteRoadmap(String title) async {
    final box = await Hive.openBox<Roadmap>(roadmapsBoxName);
    await box.delete(title);
  }

  static Future<void> resetRoadmap(String title) async {
    final box = await Hive.openBox<Roadmap>(roadmapsBoxName);
    final roadmap = box.get(title);
    if (roadmap != null) {
      roadmap.resetProgress();
      await box.put(title, roadmap);
    }
  }

  static Future<List<Roadmap>> getAllRoadmaps() async {
    final box = await Hive.openBox<Roadmap>(roadmapsBoxName);
    return box.values.toList();
  }

  static Future<void> clear() async {
    final box = await Hive.openBox<Roadmap>(roadmapsBoxName);
    await box.clear();
  }

  static Future<Roadmap> generateRoadmap(String title, double time) async {
    var operationCosts = await getOperationCosts();
    final creditsPerRoadmapGenerate = operationCosts["roadmapGeneration"]!;
    final result;
    Map? creditInfo;
    int credits = await CreditsService.getCredits();
    if (credits < creditsPerRoadmapGenerate) {
      throw ServiceException("Not enough credits.");
    }
    try {
      if (kUseFirebase) {
        final functions = FirebaseFunctions.instance;
        result = await functions
            .httpsCallable('createRoadmap')
            .call({'topicName': title, 'duration': time});
      } else {
        result = null;
      }
      creditInfo = kUseFirebase ? result.data['creditInfo'] : {
        "cost": creditsPerRoadmapGenerate,
        "currentCredits": credits - creditsPerRoadmapGenerate
      };
      final steps = listToSteps(kUseFirebase
          ? result.data['roadmap']
          : sampleRoadmap["data"]!["roadmap"]);
      final roadmap = Roadmap(title: title);
      roadmap.steps = steps;
      await addRoadmap(roadmap);
      return roadmap;
    } on FirebaseFunctionsException catch (e) {
      creditInfo = e.details['creditInfo'];
      print(e.details['type']);
      throw ServiceException(
          e.details['friendlyMessage'] ?? 'Unknown error occurred');
    } catch (e) {
      print("Functions unknown error: $e");
      throw ServiceException("Unknown error occurred");
    } finally {
      if (creditInfo != null) {
        await setOperationCosts(creditInfo["cost"] as int, null);
        await CreditsService.updateCredits(creditInfo["currentCredits"] as int);
      }
    }
  }

  static Future<String?> getTaskContent(
      String topic, String stepName, String taskName) async {
    final String key = _generateTaskKey(topic, stepName, taskName);
    final box = Hive.lazyBox<String>(taskContentBoxName);
    return await box.get(key);
  }

  static Future<void> updateTaskContent(
      String topic, String stepName, String taskName, String newContent) async {
    final String key = _generateTaskKey(topic, stepName, taskName);
    final box = Hive.lazyBox<String>(taskContentBoxName);
    await box.put(key, newContent);
  }

  static Future<void> generateTaskContent(String topic, String stepName,
      String? previousTaskName, String? previousTaskType) async {
    debugPrint("Generating task for $topic, $stepName, $previousTaskName, $previousTaskType");
    final roadmap = await getRoadmap(topic);
    if (roadmap == null) {
      throw ServiceException("Roadmap not found.");
    }
    final stepIndex = roadmap.steps.indexWhere((step) => step.title == stepName);
    if (stepIndex == -1) {
      throw ServiceException("Step not found.");
    }
    var operationCosts = await getOperationCosts();
    final creditsPerTaskGenerate = operationCosts["taskGeneration"]!;
    final result;
    Map? creditInfo;
    int credits = await CreditsService.getCredits();
    if (credits < creditsPerTaskGenerate) {
      throw ServiceException("Not enough credits.");
    }
    try {
      if (kUseFirebase) {
        final functions = FirebaseFunctions.instance;
        result = await functions
            .httpsCallable('createTask')
            .call((previousTaskName != null && previousTaskType != null)
                ? {
                    'topicName': '$topic | $stepName',
                    'previousTaskName': previousTaskName,
                    'previousTaskType': previousTaskType
                  }
                : {
                    'topicName': '$topic | $stepName',
                  });
      } else {
        result = null;
      }
      creditInfo = kUseFirebase ? result.data['creditInfo'] : {
        "cost": creditsPerTaskGenerate,
        "currentCredits": credits - creditsPerTaskGenerate
      };
      final taskData = kUseFirebase ? result.data['taskData'] : relationshipTask;
      final taskType = kUseFirebase ? result.data["taskType"] : "CONCEPT_RELATIONSHIP";
      final taskName = taskData["taskName"];
      await updateTaskContent(
          topic, stepName, taskName, jsonEncode(taskData));
      final task = TaskModel(name: taskName, type: taskType);
      roadmap.steps[stepIndex].tasks.add(task);
      await updateRoadmap(topic, roadmap);
    } on FirebaseFunctionsException catch (e) {
      debugPrint(e.toString());
      creditInfo = e.details['creditInfo'];
      throw ServiceException(
          e.details['friendlyMessage'] ?? 'Unknown error occurred');
    } catch (e, stackTrace) {
      debugPrint("$e\n$stackTrace");
      throw ServiceException("Unknown error occurred");
    } finally {
      if (creditInfo != null) {
        await setOperationCosts(null, creditInfo["cost"] as int);
        await CreditsService.updateCredits(creditInfo["currentCredits"] as int);
      }
    }
  }
  static Stream<List<Roadmap>> watchRoadmaps() async* {
    // Ensure the box is open before we try to watch it
    final box = await Hive.openBox<Roadmap>(roadmapsBoxName);

    // 1. Yield the current state immediately
    yield box.values.toList();

    // 2. Listen to the entire box for any changes
    yield* box.watch().map((_) {
      return box.values.toList();
    });
  }
}
