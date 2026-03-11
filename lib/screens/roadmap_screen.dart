import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:learnova/models/step_model.dart';
import 'package:learnova/routes.dart';
import 'package:learnova/models/roadmap.dart';
import 'package:learnova/services/roadmap_service.dart';
import 'package:learnova/utils/time.dart';

class RoadmapScreen extends StatefulWidget {
  const RoadmapScreen({super.key});

  @override
  State<RoadmapScreen> createState() => _RoadmapScreenState();
}

class _RoadmapScreenState extends State<RoadmapScreen> {
  int selectedStep = 0;
  bool _stepInitialized = false;

  /// Helper to calculate which step the user is currently on based on progress
  void _initializeSelectedStep(Roadmap roadmap) {
    if (_stepInitialized) return;

    int counter = 0;
    int completedTotal = roadmap.completedTasks;
    int stepIdx = 0;

    for (var step in roadmap.steps) {
      int stepTasks = step.tasks.length;
      if (counter + stepTasks > completedTotal) break;
      counter += stepTasks;
      stepIdx++;
    }

    selectedStep = stepIdx.clamp(0, roadmap.steps.length - 1);
    _stepInitialized = true;
  }

  @override
  Widget build(BuildContext context) {
    final roadmapTitle = ModalRoute.of(context)!.settings.arguments as String?;

    if (roadmapTitle == null) {
      return const Scaffold(body: Center(child: Text("Error: No roadmap selected")));
    }

    return StreamBuilder<List<Roadmap>>(
      stream: RoadmapService.watchRoadmaps(),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        // Find the specific roadmap in the stream data
        final roadmap = snapshot.data!.firstWhere(
              (r) => r.title == roadmapTitle,
          orElse: () => Roadmap(title: ''), // Fallback if deleted
        );

        if (roadmap.title.isEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) => Navigator.pop(context));
          return const SizedBox();
        }

        // Auto-select the current step once when the screen opens
        _initializeSelectedStep(roadmap);

        final steps = roadmap.steps;
        final totalTasks = steps.fold<int>(0, (sum, step) => sum + step.tasks.length);
        final completedTasks = roadmap.completedTasks;
        final progressPercentage = totalTasks == 0 ? 0 : ((completedTasks / totalTasks) * 100).round();

        return Scaffold(
          backgroundColor: const Color(0xFFF1F5FF),
          body: SafeArea(
            child: Column(
              children: [
                // Header
                _buildHeader(context, roadmap.title),

                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      children: [
                        _buildProgressCard(completedTasks, totalTasks, progressPercentage),
                        const SizedBox(height: 20),
                        // Step List
                        ...steps.asMap().entries.map((entry) {
                          int index = entry.key;
                          var step = entry.value;
                          return _buildStepCard(roadmap, step, index);
                        }).toList(),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, String title) {
    return Container(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          IconButton(
            icon: const FaIcon(FontAwesomeIcons.arrowLeft),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard(int completed, int total, int percentage) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      color: Colors.indigo,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Overall Progress", style: TextStyle(color: Colors.white, fontSize: 16)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text("$completed of $total tasks", style: const TextStyle(color: Colors.white70)),
                Text("$percentage%", style: const TextStyle(color: Colors.white)),
              ],
            ),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: LinearProgressIndicator(
                value: total == 0 ? 0 : completed / total,
                color: Colors.white,
                backgroundColor: Colors.white30,
                minHeight: 8,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard(Roadmap roadmap, StepModel step, int index) {
    final completedStepTasks = step.tasks.where((task) => task.done).length;
    final isSelected = selectedStep == index;

    return GestureDetector(
      onTap: () => setState(() => selectedStep = index),
      child: Card(
        elevation: 3,
        margin: const EdgeInsets.only(bottom: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: isSelected ? Border.all(color: Colors.indigo, width: 2) : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(step.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              if (step.description.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(step.description, style: const TextStyle(color: Colors.grey)),
              ],
              const SizedBox(height: 10),
              _buildStepDetails(step, completedStepTasks),
              Padding(
                padding: const EdgeInsets.only(top: 14),
                child: ElevatedButton(
                  onPressed: () => Navigator.pushNamed(context, AppRoutes.tasks, arguments: {
                    'topic': roadmap.title,
                    'stepIndex': index
                  }),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(45),
                    backgroundColor: Colors.indigo,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("Continue Learning", style: TextStyle(color: Colors.white)),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStepDetails(dynamic step, int completedCount) {
    return Column(
      children: [
        Row(children: [
          const FaIcon(FontAwesomeIcons.circle, size: 8, color: Colors.grey),
          const SizedBox(width: 4),
          Text("Planned: ${readableTime(step.time)}", style: const TextStyle(color: Colors.grey))
        ]),
        Row(children: [
          const FaIcon(FontAwesomeIcons.hourglassHalf, size: 10, color: Colors.grey),
          const SizedBox(width: 4),
          Text("Spent: ${readableTime(step.tasks.fold(0.0, (sum, t) => sum + t.timeSpent))}",
              style: const TextStyle(color: Colors.grey))
        ]),
        Row(children: [
          Text(completedCount == 0 ? "No tasks completed" : "$completedCount tasks completed",
              style: const TextStyle(color: Colors.grey))
        ])
      ],
    );
  }
}