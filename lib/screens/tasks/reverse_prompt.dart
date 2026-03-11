import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class ReversePromptScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  final VoidCallback onFinished;

  const ReversePromptScreen({
    super.key,
    required this.taskData,
    required this.onFinished,
  });

  @override
  State<ReversePromptScreen> createState() => _ReversePromptScreenState();
}

class _ReversePromptScreenState extends State<ReversePromptScreen> {
  final TextEditingController _promptController = TextEditingController();
  bool _isEvaluated = false;
  List<String> _matchedKeywords = [];

  @override
  void initState() {
    super.initState();
    _promptController.addListener(() {
      setState(() {});
    });
  }

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  void _evaluatePrompt() {
    final userInput = _promptController.text.toLowerCase();
    final List<String> keywords = List<String>.from(widget.taskData['ideal_prompt_keywords']);

    setState(() {
      _matchedKeywords = keywords
          .where((k) => userInput.contains(k.toLowerCase()))
          .toList();
      _isEvaluated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<String> keywords = List<String>.from(widget.taskData['ideal_prompt_keywords']);
    final double score = keywords.isEmpty ? 0 : (_matchedKeywords.length / keywords.length);

    return Scaffold(
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        title: Text(widget.taskData['taskName'], style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _Label(text: "TARGET OUTPUT", icon: FontAwesomeIcons.bullseye),
            const SizedBox(height: 12),

            // The Target Output Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10)],
              ),
              child: Text(
                widget.taskData['target_output'],
                style: TextStyle(
                  fontSize: 15,
                  height: 1.6,
                  color: Colors.blueGrey[900],
                  fontFamily: 'monospace', // Helpful if the output is code or technical
                ),
              ),
            ),

            const SizedBox(height: 32),
            const _Label(text: "YOUR PROMPT", icon: FontAwesomeIcons.terminal),
            const SizedBox(height: 12),

            TextField(
              controller: _promptController,
              maxLines: 5,
              enabled: !_isEvaluated,
              decoration: InputDecoration(
                hintText: "What prompt would generate the output above?",
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: const BorderSide(color: Colors.blue, width: 2),
                ),
              ),
            ),

            const SizedBox(height: 24),

            if (!_isEvaluated)
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: _promptController.text.trim().isEmpty ? null : _evaluatePrompt,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text("TEST PROMPT", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                ),
              ),

            if (_isEvaluated) ...[
              _buildFeedbackSection(score),
              const SizedBox(height: 32),
              _buildLogicExplanation(),
              const SizedBox(height: 24),
              _FinishButton(onPressed: widget.onFinished),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildFeedbackSection(double score) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const _Label(text: "KEYWORD MATCH", icon: FontAwesomeIcons.key),
            Text("${(score * 100).toInt()}%", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: (widget.taskData['ideal_prompt_keywords'] as List).map((k_) {
            final k = k_.toString().toLowerCase();
            bool isMatched = _matchedKeywords.contains(k);
            return Chip(
              label: Text(k, style: TextStyle(color: isMatched ? Colors.green[900] : Colors.grey[600])),
              backgroundColor: isMatched ? Colors.green[100] : Colors.grey[200],
              avatar: Icon(
                isMatched ? Icons.check_circle : Icons.cancel,
                size: 16,
                color: isMatched ? Colors.green : Colors.grey,
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildLogicExplanation() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.blue[50],
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blue.shade100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("PROMPT LOGIC", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.blue, letterSpacing: 1.1)),
          const SizedBox(height: 8),
          Text(widget.taskData['explanation_of_logic'], style: const TextStyle(fontSize: 15, height: 1.5)),
        ],
      ),
    );
  }
}

// Helper Widgets
class _Label extends StatelessWidget {
  final String text;
  final IconData icon;
  const _Label({required this.text, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        FaIcon(icon, size: 14, color: Colors.blueGrey),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.blueGrey, letterSpacing: 1.1)),
      ],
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
      height: 55,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.blue,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: const Text("FINISH TASK", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}