import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ContrastiveAnalysisScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  final VoidCallback onFinished;

  const ContrastiveAnalysisScreen({
    super.key,
    required this.taskData,
    required this.onFinished,
  });

  @override
  State<ContrastiveAnalysisScreen> createState() => _ContrastiveAnalysisScreenState();
}

class _ContrastiveAnalysisScreenState extends State<ContrastiveAnalysisScreen> {
  String? _selectedVersion;
  bool _isEvaluated = false;

  void _handleSelection(String version) {
    if (_isEvaluated) return;
    setState(() => _selectedVersion = version);
  }

  void _submitSelection() {
    setState(() => _isEvaluated = true);
  }

  @override
  Widget build(BuildContext context) {
    final bool isCorrect = _selectedVersion == widget.taskData['best_version'];

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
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
            _buildPromptHeader(),
            const SizedBox(height: 32),

            // Side-by-Side Versions
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildVersionCard("A", widget.taskData['version_a']),
                const SizedBox(width: 16),
                _buildVersionCard("B", widget.taskData['version_b']),
              ],
            ),

            const SizedBox(height: 32),

            if (!_isEvaluated)
              _buildSubmitButton()
            else
              _buildDetailedFeedback(isCorrect),
          ],
        ),
      ),
    );
  }

  Widget _buildPromptHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blueAccent.withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("THE PROMPT", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.blueAccent, letterSpacing: 1.2)),
          const SizedBox(height: 8),
          Text(widget.taskData['prompt_given'], style: const TextStyle(fontSize: 16, height: 1.4)),
        ],
      ),
    );
  }

  Widget _buildVersionCard(String label, String content) {
    bool isSelected = _selectedVersion == label;
    bool isActuallyBest = widget.taskData['best_version'] == label;

    return Expanded(
      child: GestureDetector(
        onTap: () => _handleSelection(label),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: _isEvaluated
                  ? (isActuallyBest ? Colors.green : (isSelected ? Colors.red : Colors.grey.shade200))
                  : (isSelected ? Colors.blueAccent : Colors.grey.shade200),
              width: isSelected || (_isEvaluated && isActuallyBest) ? 2.5 : 1,
            ),
            boxShadow: isSelected ? [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)] : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("VERSION $label", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.grey[600])),
              const SizedBox(height: 12),
              Text(content, style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black87)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.black,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: _selectedVersion == null ? null : _submitSelection,
        child: const Text("COMPARE VERSIONS", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  Widget _buildDetailedFeedback(bool isCorrect) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: isCorrect ? Colors.green[50] : Colors.red[50],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: isCorrect ? Colors.green.shade200 : Colors.red.shade200),
          ),
          child: Row(
            children: [
              FaIcon(isCorrect ? FontAwesomeIcons.circleCheck : FontAwesomeIcons.circleXmark,
                  color: isCorrect ? Colors.green : Colors.red),
              const SizedBox(width: 12),
              Text(
                isCorrect ? "Correct! You identified the better version." : "Not quite. There was a better option.",
                style: TextStyle(fontWeight: FontWeight.bold, color: isCorrect ? Colors.green[900] : Colors.red[900]),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text("DIFFERENCE ANALYSIS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blueGrey)),
        const SizedBox(height: 12),
        Text(widget.taskData['detailed_comparison'], style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black54)),
        const SizedBox(height: 32),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blueAccent, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
            onPressed: widget.onFinished,
            child: const Text("FINISH", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}