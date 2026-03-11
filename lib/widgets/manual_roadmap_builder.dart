import 'package:flutter/material.dart';
import 'package:learnova/models/roadmap.dart';
import 'package:learnova/models/step_model.dart';
import 'package:learnova/models/task_model.dart';
import 'package:learnova/utils/time.dart';

class ManualRoadmapBuilder extends StatefulWidget {
  final Function(Roadmap roadmap)? onRoadmapChanged;
  final Roadmap roadmap;

  const ManualRoadmapBuilder({
    super.key,
    this.onRoadmapChanged,
    required this.roadmap
  });

  @override
  State<ManualRoadmapBuilder> createState() => _ManualRoadmapBuilderState();
}

class _ManualRoadmapBuilderState extends State<ManualRoadmapBuilder>
    with AutomaticKeepAliveClientMixin {
  late TextEditingController titleController;
  late String roadmapTitle;
  late List<StepModel> steps;
  String? roadmapError;

  // Step dialog fields
  String stepTitle = '';
  String stepDescription = '';
  String stepTimeValue = '';
  String stepTimeUnit = 'hours';
  int? editingIndex;

  @override
  bool get wantKeepAlive => true;

  @override
  void didUpdateWidget(covariant ManualRoadmapBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Update title only if parent sends a new one different from current controller text
    if (widget.roadmap.title != oldWidget.roadmap.title &&
        widget.roadmap.title != titleController.text) {
      titleController.text = widget.roadmap.title;
      titleController.selection = TextSelection.fromPosition(
        TextPosition(offset: titleController.text.length),
      );
    }

    // Update steps only if parent sends a completely new list
    if (widget.roadmap.steps != oldWidget.roadmap.steps &&
        widget.roadmap.steps != steps) {
      steps = widget.roadmap.steps;
    }
  }

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.roadmap.title ?? '');
    steps = widget.roadmap.steps;
    roadmapTitle = widget.roadmap.title;
  }

  @override
  void dispose() {
    titleController.dispose();
    super.dispose();
  }

  void _updateRoadmap() {
    widget.roadmap.title = titleController.text;
    widget.roadmap.steps = steps;
  }

  void _openStepDialog({int? index}) {
    if (index != null) {
      editingIndex = index;
      final step = steps[index];
      stepTitle = step.title;
      stepDescription = step.description;
      stepTimeValue = step.time.toString();
      stepTimeUnit = "hours";
    } else {
      editingIndex = null;
      stepTitle = '';
      stepDescription = '';
      stepTimeValue = '';
      stepTimeUnit = 'hours';
    }

    String? stepError;

    showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, modalSetState) {
          return AlertDialog(
            title: Text(editingIndex == null ? 'Add Step' : 'Edit Step'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    decoration: InputDecoration(
                      labelText: 'Step Title *',
                      errorText: stepError,
                    ),
                    controller: TextEditingController(text: stepTitle),
                    onChanged: (v) {
                      stepTitle = v;
                      if (stepError != null) modalSetState(() => stepError = null);
                    },
                  ),
                  TextField(
                    decoration: const InputDecoration(labelText: 'Description'),
                    controller: TextEditingController(text: stepDescription),
                    onChanged: (v) => stepDescription = v,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          decoration: const InputDecoration(labelText: 'Learning Time'),
                          keyboardType: TextInputType.number,
                          controller: TextEditingController(text: stepTimeValue),
                          onChanged: (v) => stepTimeValue = v,
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: stepTimeUnit,
                        items: const [
                          DropdownMenuItem(value: 'minutes', child: Text('Minutes')),
                          DropdownMenuItem(value: 'hours', child: Text('Hours')),
                          DropdownMenuItem(value: 'days', child: Text('Days')),
                          DropdownMenuItem(value: 'months', child: Text('Months')),
                        ],
                        onChanged: (v) {
                          if (v != null) modalSetState(() => stepTimeUnit = v);
                        },
                      ),
                    ],
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
              ElevatedButton(
                onPressed: () {
                  if (stepTitle.trim().isEmpty) {
                    modalSetState(() => stepError = 'Step title is required');
                    return;
                  }
                  if (stepTimeValue.trim().isEmpty) return;

                  final StepModel newStep = StepModel(
                    title: stepTitle,
                    description: stepDescription,
                    time: double.tryParse(stepTimeValue) ?? 0,
                  );

                  newStep.tasks = editingIndex != null
                      ? steps[editingIndex!].tasks: [];

                  setState(() {
                    if (editingIndex != null) {
                      steps[editingIndex!] = newStep;
                    } else {
                      steps.add(newStep);
                    }
                  });

                  _updateRoadmap();

                  widget.onRoadmapChanged?.call(widget.roadmap);
                  Navigator.pop(context);
                },
                child: Text(editingIndex == null ? 'Add Step' : 'Update Step'),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // important for keepAlive

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: titleController,
            decoration: InputDecoration(
              labelText: 'Roadmap Topic *',
              errorText: roadmapError,
              border: const OutlineInputBorder(),
            ),
            onChanged: (v) {
              setState(() {
                roadmapError = null;
              });
              _updateRoadmap();
              widget.onRoadmapChanged?.call(widget.roadmap);
            },
          ),
        ),
        const SizedBox(height: 12),
        ElevatedButton.icon(
          onPressed: () {
            if (titleController.text.trim().isEmpty) {
              setState(() => roadmapError = 'Please enter a roadmap title');
              return;
            }
            _openStepDialog();
          },
          icon: const Icon(Icons.add),
          label: const Text('Add Step'),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: ListView.builder(
            itemCount: steps.length,
            itemBuilder: (_, index) {
              final step = steps[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  title: Text(step.title),
                  subtitle: Text(
                    '${step.description}\n'
                        'Duration: ${readableTime(step.time)}'
                  ),
                  isThreeLine: true,
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _openStepDialog(index: index),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          setState(() => steps.removeAt(index));
                          _updateRoadmap();
                          widget.onRoadmapChanged?.call(widget.roadmap);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}