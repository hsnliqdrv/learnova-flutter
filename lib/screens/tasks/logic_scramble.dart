import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class LogicScrambleScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  final VoidCallback onFinished;

  const LogicScrambleScreen({
    super.key,
    required this.taskData,
    required this.onFinished,
  });

  @override
  State<LogicScrambleScreen> createState() => _LogicScrambleScreenState();
}

class _LogicScrambleScreenState extends State<LogicScrambleScreen> {
  late List<Map<String, dynamic>> _currentSteps;
  bool _isSuccess = false;

  @override
  void initState() {
    super.initState();
    _currentSteps = List<Map<String, dynamic>>.from(widget.taskData['steps']);
    _currentSteps.shuffle();
  }

  void _checkSequence() {
    bool correct = true;
    for (int i = 0; i < _currentSteps.length; i++) {
      if (_currentSteps[i]['order_id'] != i + 1) {
        correct = false;
        break;
      }
    }

    if (correct) {
      setState(() => _isSuccess = true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("The sequence is not quite right yet."),
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          duration: Duration(milliseconds: 1500),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF3F4F6),
      appBar: AppBar(
        title: Text(widget.taskData['taskName'],
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: Column(
        children: [
          _buildHeader(),
          Expanded(
            child: ReorderableListView(
              // THIS REMOVES THE AUTOMATIC BLACK DRAG HANDLE
              buildDefaultDragHandles: false,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
              onReorder: (int oldIndex, int newIndex) {
                setState(() {
                  if (newIndex > oldIndex) newIndex -= 1;
                  final item = _currentSteps.removeAt(oldIndex);
                  _currentSteps.insert(newIndex, item);
                });
              },
              children: [
                for (int i = 0; i < _currentSteps.length; i++)
                  _buildStepTile(i, _currentSteps[i]),
              ],
            ),
          ),
          _buildActionArea(),
        ],
      ),
    );
  }

  Widget _buildStepTile(int index, Map<String, dynamic> step) {
    return Container(
      key: ValueKey(step['content']),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.all(16),
        leading: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: Colors.blueAccent.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text("${index + 1}",
                style: const TextStyle(color: Colors.blueAccent, fontWeight: FontWeight.bold)),
          ),
        ),
        title: Text(step['content'],
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, height: 1.4)),

        // CUSTOM DRAG HANDLE WRAPPED IN LISTENER
        trailing: ReorderableDragStartListener(
          index: index,
          child: const Padding(
            padding: EdgeInsets.all(8.0),
            child: FaIcon(FontAwesomeIcons.gripLines, size: 18, color: Colors.grey),
          ),
        ),
      ),
    );
  }

  // Header and Action Area code remain similar...
  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(widget.taskData['process_name'].toUpperCase(),
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: Colors.blueAccent, letterSpacing: 1.5)),
          const SizedBox(height: 8),
          const Text("Drag the tiles by the handle on the right to reorder the sequence correctly.",
              style: TextStyle(fontSize: 14, color: Colors.black54)),
        ],
      ),
    );
  }

  Widget _buildActionArea() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, -5))],
      ),
      child: SafeArea(
        child: SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            onPressed: _isSuccess ? widget.onFinished : _checkSequence,
            style: ElevatedButton.styleFrom(
              backgroundColor: _isSuccess ? Colors.green : Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            child: Text(_isSuccess ? "PROCEED" : "VERIFY ORDER",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1.1)),
          ),
        ),
      ),
    );
  }
}