import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ScenarioDecisionScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  final VoidCallback onFinished;

  const ScenarioDecisionScreen({
    super.key,
    required this.taskData,
    required this.onFinished,
  });

  @override
  State<ScenarioDecisionScreen> createState() => _ScenarioDecisionScreenState();
}

class _ScenarioDecisionScreenState extends State<ScenarioDecisionScreen> {
  // Store the currently viewed outcome
  Map<String, dynamic>? _activeOption;
  // Track if the optimal path has been found yet
  bool _optimalFound = false;
  // Track which options have been explored to show "seen" state
  final Set<String> _exploredOptions = {};

  void _handleOptionSelect(Map<String, dynamic> option) {
    setState(() {
      _activeOption = option;
      _exploredOptions.add(option['label']);
      if (option['is_optimal'] == true) {
        _optimalFound = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<dynamic> options = widget.taskData['options'];

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Text(widget.taskData['taskName'], style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildScenarioHeader(),
            const SizedBox(height: 24),

            // Outcome Display (Changes based on selection)
            _buildLiveOutcomePanel(),

            const SizedBox(height: 32),
            const Text(
              "AVAILABLE ACTIONS",
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey, letterSpacing: 1.1),
            ),
            const SizedBox(height: 12),

            // Selection List (Always available until Optimal is found and user chooses to finish)
            ...options.map((opt) => _DecisionTile(
              label: opt['label'],
              isOptimal: opt['is_optimal'],
              isSelected: _activeOption?['label'] == opt['label'],
              isExplored: _exploredOptions.contains(opt['label']),
              onTap: () => _handleOptionSelect(opt),
            )),

            // Show Debrief and Finish only after the best path is discovered
            if (_optimalFound) ...[
              const SizedBox(height: 32),
              _buildDebriefSection(),
              const SizedBox(height: 24),
              _FinishButton(onPressed: widget.onFinished),
            ],
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildScenarioHeader() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        widget.taskData['scenario_setup'],
        style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
      ),
    );
  }

  Widget _buildLiveOutcomePanel() {
    if (_activeOption == null) {
      return Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.blueGrey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.blueGrey.shade100, style: BorderStyle.solid),
        ),
        child: const Center(
          child: Text("Select an action below to see the outcome.",
              style: TextStyle(color: Colors.blueGrey, fontStyle: FontStyle.italic)),
        ),
      );
    }

    final bool isOptimal = _activeOption!['is_optimal'];

    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isOptimal ? Colors.green[50] : Colors.amber[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isOptimal ? Colors.green.shade300 : Colors.amber.shade300, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              FaIcon(
                isOptimal ? FontAwesomeIcons.circleCheck : FontAwesomeIcons.circleExclamation,
                color: isOptimal ? Colors.green : Colors.amber[800],
                size: 16,
              ),
              const SizedBox(width: 8),
              Text(
                isOptimal ? "OPTIMAL OUTCOME" : "CONSEQUENCE",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: isOptimal ? Colors.green[800] : Colors.amber[900],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _activeOption!['outcome'],
            style: TextStyle(fontSize: 15, color: Colors.blueGrey[900], height: 1.4),
          ),
        ],
      ),
    );
  }

  Widget _buildDebriefSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.indigo[50],
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("LEARNING DEBRIEF",
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo, fontSize: 12)),
          const SizedBox(height: 8),
          Text(widget.taskData['debrief'],
              style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87)),
        ],
      ),
    );
  }
}

class _DecisionTile extends StatelessWidget {
  final String label;
  final bool isOptimal;
  final bool isSelected;
  final bool isExplored;
  final VoidCallback onTap;

  const _DecisionTile({
    required this.label,
    required this.isOptimal,
    required this.isSelected,
    required this.isExplored,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: isSelected ? Colors.white : (isExplored ? Colors.grey[100] : Colors.white),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? Colors.blueAccent : Colors.grey.shade300,
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    color: isExplored && !isSelected ? Colors.grey : Colors.black87,
                  ),
                ),
              ),
              if (isExplored)
                FaIcon(
                  isOptimal ? FontAwesomeIcons.check : FontAwesomeIcons.xmark,
                  size: 14,
                  color: isOptimal ? Colors.green : Colors.red[300],
                )
              else
                const FaIcon(FontAwesomeIcons.chevronRight, size: 12, color: Colors.grey),
            ],
          ),
        ),
      ),
    );
  }
}

class _FinishButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _FinishButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.indigo[900],
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        onPressed: onPressed,
        child: const Text("FINISH TASK",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}