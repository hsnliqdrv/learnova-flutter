import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:learnova/models/roadmap.dart';
import 'package:learnova/models/task_model.dart';
import 'package:learnova/routes.dart';
import 'package:learnova/screens/tasks/analogy.dart';
import 'package:learnova/screens/tasks/concept_relationship.dart';
import 'package:learnova/screens/tasks/contrastive_analysis.dart';
import 'package:learnova/screens/tasks/logic_scramble.dart';
import 'package:learnova/screens/tasks/misconception_detective.dart';
import 'package:learnova/screens/tasks/reverse_prompt.dart';
import 'package:learnova/screens/tasks/scenario_decision.dart';
import 'package:learnova/screens/tasks/summary.dart';
import 'package:learnova/services/roadmap_service.dart';
import 'package:learnova/services/services.dart';
import 'package:learnova/utils/time.dart';
import 'package:learnova/widgets/error_popup.dart';

// Import all your task screens...
import 'package:learnova/screens/tasks/cloze.dart';
import 'package:learnova/screens/tasks/critical_inquiry.dart';
// ... (rest of imports)

class TasksScreen extends StatefulWidget {
  const TasksScreen({Key? key}) : super(key: key);

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  // isLoading only manages the local UI state for network calls (AI Generation)
  bool isLoading = false;
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  /// Handles opening a task and updating database records
  Future<void> openTask({
    required String topic,
    required int stepIndex,
    required int taskId,
    required List<TaskModel> taskList,
    required String stepName,
  }) async {
    final task = taskList[taskId];
    setState(() => isLoading = true);

    try {
      final taskContent = await RoadmapService.getTaskContent(topic, stepName, task.name);
      setState(() => isLoading = false);

      if (taskContent != null) {
        final Widget? destinationScreen = _getTaskScreen(task.type, taskContent, () async {
          // 1. Mark as done in Hive
          final roadmap = await RoadmapService.getRoadmap(topic);
          if (roadmap != null) {
            roadmap.steps[stepIndex].tasks[taskId].done = true;
            await RoadmapService.updateRoadmap(topic, roadmap);
            // The StreamBuilder will now auto-refresh the UI
          }
        });

        if (destinationScreen != null) {
          final DateTime startTime = DateTime.now();
          await Navigator.push(context, MaterialPageRoute(builder: (context) => destinationScreen));

          // 2. Record time spent
          final Duration duration = DateTime.now().difference(startTime);
          final double hours = duration.inMilliseconds / (1000 * 60 * 60);

          final roadmap = await RoadmapService.getRoadmap(topic);
          if (roadmap != null) {
            roadmap.steps[stepIndex].tasks[taskId].timeSpent += hours;
            await RoadmapService.updateRoadmap(topic, roadmap);
          }
        }
      }
    } catch (e) {
      setState(() => isLoading = false);
      if (mounted) ErrorPopup.show(context, message: "Failed to load task");
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    // Extract Navigation Arguments
    final args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;
    if (args == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => Navigator.pushReplacementNamed(context, AppRoutes.home));
      return const SizedBox();
    }

    final String topic = args['topic'] ?? '';
    final int stepIndex = args['stepIndex'] ?? 0;

    return StreamBuilder<List<Roadmap>>(
      stream: RoadmapService.watchRoadmaps(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        // Find the specific roadmap in our live stream
        final roadmap = snapshot.data!.firstWhere(
              (r) => r.title == topic,
          orElse: () => Roadmap(title: ''),
        );

        if (roadmap.title.isEmpty) {
          return const Scaffold(body: Center(child: Text("Roadmap not found.")));
        }

        final currentStep = roadmap.steps[stepIndex];
        final taskList = currentStep.tasks;
        final stepName = currentStep.title;

        // Derived Data for UI
        final completedCount = taskList.where((t) => t.done).length;
        final progress = taskList.isEmpty ? 0 : ((completedCount / taskList.length) * 100).round();
        final double totalTimeSpent = taskList.fold(0.0, (sum, t) => sum + t.timeSpent);

        return Scaffold(
          backgroundColor: const Color(0xFFF3F6FF),
          body: SafeArea(
            child: Column(
              children: [
                _buildHeader(topic),
                Expanded(
                  child: taskList.isEmpty
                      ? _buildEmptyState()
                      : ListView(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildProgressCard(progress, completedCount, taskList.length, totalTimeSpent),
                      const SizedBox(height: 16),
                      ...taskList.asMap().entries.map((entry) =>
                          _buildTaskCard(entry.key, entry.value, topic, stepIndex, taskList, stepName)
                      ),
                    ],
                  ),
                ),
                _buildGenerateButton(topic, stepName, taskList),
              ],
            ),
          ),
        );
      },
    );
  }

  // --- Helper Widgets ---

  Widget _buildHeader(String topic) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          IconButton(icon: const FaIcon(FontAwesomeIcons.arrowLeft), onPressed: () => Navigator.pop(context)),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text("Interactive Tasks", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Text(topic, style: const TextStyle(color: Colors.grey)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildProgressCard(int progress, int completed, int total, double time) {
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text("Your Progress"),
              Text("$progress%"),
            ]),
            const SizedBox(height: 8),
            ClipRRect(borderRadius: BorderRadius.circular(8), child: LinearProgressIndicator(value: progress / 100, minHeight: 10)),
            const SizedBox(height: 8),
            Text("$completed of $total tasks completed", style: const TextStyle(color: Colors.grey)),
            Row(children: [
              const Icon(Icons.history, size: 14, color: Colors.grey),
              const SizedBox(width: 4),
              Text(readableTime(time), style: const TextStyle(color: Colors.grey, fontSize: 13)),
            ])
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(int id, TaskModel task, String topic, int stepIdx, List<TaskModel> list, String stepName) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(children: [
              Checkbox(value: task.done, onChanged: null),
              const SizedBox(width: 8),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(task.name, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500, decoration: task.done ? TextDecoration.lineThrough : null)),
                  const SizedBox(height: 6),
                  Row(children: [
                    FaIcon(_getTaskIconData(task.type), size: 14, color: Colors.blueAccent),
                    const SizedBox(width: 8),
                    Text(task.type.replaceAll('_', ' '), style: const TextStyle(color: Colors.grey, fontSize: 11, fontWeight: FontWeight.bold)),
                  ]),
                ]),
              ),
            ]),
            Align(
              alignment: Alignment.centerRight,
              child: ElevatedButton(
                onPressed: isLoading ? null : () => openTask(topic: topic, stepIndex: stepIdx, taskId: id, taskList: list, stepName: stepName),
                child: const Text('Open Task'),
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildGenerateButton(String topic, String stepName, List<TaskModel> taskList) {
    return Container(
      padding: const EdgeInsets.all(16),
      color: Colors.white,
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton.icon(
          onPressed: isLoading ? null : () async {
            setState(() => isLoading = true);
            try {
              await RoadmapService.generateTaskContent(
                  topic,
                  stepName,
                  taskList.isEmpty ? null : taskList.last.name,
                  taskList.isEmpty ? null : taskList.last.type
              );
              _scrollToBottom();
            } on ServiceException catch (e) {
              ErrorPopup.show(context, message: e.message);
            } finally {
              if (mounted) setState(() => isLoading = false);
            }
          },
          icon: isLoading
              ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.auto_awesome),
          label: Text(isLoading ? "Generating..." : (taskList.isEmpty ? "Generate First Task" : "Generate Next Task")),
          style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, foregroundColor: Colors.white),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.assignment_late_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          const Text("There are no tasks yet", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          const Text("Try generating tasks to start your learning journey.", textAlign: TextAlign.center, style: TextStyle(color: Colors.grey)),
        ]),
      ),
    );
  }

  // --- Utility Methods (Mapper & Icons) ---

  Widget? _getTaskScreen(String type, String taskContent, VoidCallback onFinished) {
    try {
      Map<String, dynamic> data = jsonDecode(taskContent);
      switch (type) {
        case "CLOZE_TASK": return ClozeTaskScreen(taskData: data, onFinished: onFinished);
        case "CRITICAL_INQUIRY": return CriticalInquiryScreen(taskData: data, onFinished: onFinished);
        case "MISCONCEPTION_DETECTIVE": return MisconceptionDetectiveScreen(taskData: data, onFinished: onFinished);
        case "REVERSE_PROMPT": return ReversePromptScreen(taskData: data, onFinished: onFinished);
        case "SCENARIO_DECISION": return ScenarioDecisionScreen(taskData: data, onFinished: onFinished);
        case "LOGIC_SCRAMBLE": return LogicScrambleScreen(taskData: data, onFinished: onFinished);
        case "ANALOGY_MATCH": return AnalogyMatchScreen(taskData: data, onFinished: onFinished);
        case "SUMMARY_CHALLENGE": return SummaryChallengeScreen(taskData: data, onFinished: onFinished);
        case "CONTRASTIVE_ANALYSIS": return ContrastiveAnalysisScreen(taskData: data, onFinished: onFinished);
        case "CONCEPT_RELATIONSHIP": return ConceptRelationshipScreen(taskData: data, onFinished: onFinished);
        default: return null;
      }
    } catch (e) { return null; }
  }

  IconData _getTaskIconData(String type) {
    switch (type) {
      case "CLOZE_TASK": return FontAwesomeIcons.penToSquare;
      case "CRITICAL_INQUIRY": return FontAwesomeIcons.brain;
      case "MISCONCEPTION_DETECTIVE": return FontAwesomeIcons.magnifyingGlass;
      case "REVERSE_PROMPT": return FontAwesomeIcons.rotateLeft;
      case "SCENARIO_DECISION": return FontAwesomeIcons.codeBranch;
      case "LOGIC_SCRAMBLE": return FontAwesomeIcons.arrowDown19;
      case "ANALOGY_MATCH": return FontAwesomeIcons.equals;
      case "SUMMARY_CHALLENGE": return FontAwesomeIcons.compress;
      case "CONTRASTIVE_ANALYSIS": return FontAwesomeIcons.scaleBalanced;
      case "CONCEPT_RELATIONSHIP": return FontAwesomeIcons.circleNodes;
      default: return FontAwesomeIcons.listCheck;
    }
  }
}