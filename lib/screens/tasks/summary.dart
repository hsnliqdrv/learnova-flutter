import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class SummaryChallengeScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  final VoidCallback onFinished;

  const SummaryChallengeScreen({
    super.key,
    required this.taskData,
    required this.onFinished,
  });

  @override
  State<SummaryChallengeScreen> createState() => _SummaryChallengeScreenState();
}

class _SummaryChallengeScreenState extends State<SummaryChallengeScreen> {
  final TextEditingController _summaryController = TextEditingController();
  bool _isEvaluated = false;
  List<String> _capturedConcepts = [];

  @override
  void initState() {
    super.initState();
    _summaryController.addListener(_updateConceptTracker);
  }

  void _updateConceptTracker() {
    final input = _summaryController.text.toLowerCase();
    final List<String> required = List<String>.from(widget.taskData['required_concepts']);

    setState(() {
      _capturedConcepts = required
          .where((concept) => input.contains(concept.toLowerCase()))
          .toList();
    });
  }

  void _submitSummary() {
    setState(() => _isEvaluated = true);
  }

  @override
  Widget build(BuildContext context) {
    final List<String> required = List<String>.from(widget.taskData['required_concepts']);
    final bool hasMetRequirement = _capturedConcepts.length == required.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFB),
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
            _buildSourceTextCard(),
            const SizedBox(height: 32),
            _buildConstraintHeader(),
            const SizedBox(height: 12),
            _buildSummaryInput(),
            const SizedBox(height: 24),
            _buildConceptTracker(required),
            const SizedBox(height: 40),
            _buildActionArea(hasMetRequirement),
          ],
        ),
      ),
    );
  }

  Widget _buildSourceTextCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.blueGrey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text("SOURCE ARTICLE", style: TextStyle(fontWeight: FontWeight.w900, fontSize: 11, color: Colors.blueAccent, letterSpacing: 1.2)),
          const SizedBox(height: 12),
          Text(
            widget.taskData['source_text'],
            style: const TextStyle(fontSize: 15, height: 1.6, color: Colors.black87),
          ),
        ],
      ),
    );
  }

  Widget _buildConstraintHeader() {
    return Row(
      children: [
        const FaIcon(FontAwesomeIcons.clock, size: 14, color: Colors.orange),
        const SizedBox(width: 8),
        Text(
          "CONSTRAINT: ${widget.taskData['constraint']}",
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.orange),
        ),
      ],
    );
  }

  Widget _buildSummaryInput() {
    return TextField(
      controller: _summaryController,
      maxLines: 4,
      enabled: !_isEvaluated,
      style: const TextStyle(fontSize: 16),
      decoration: InputDecoration(
        hintText: "Draft your summary here...",
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Colors.blueAccent, width: 2)),
      ),
    );
  }

  Widget _buildConceptTracker(List<String> required) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("REQUIRED CONCEPTS", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.blueGrey)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: required.map((concept) {
            final bool isCaptured = _capturedConcepts.contains(concept);
            return AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: isCaptured ? Colors.green[50] : Colors.grey[100],
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: isCaptured ? Colors.green : Colors.grey.shade300),
              ),
              child: Text(
                concept,
                style: TextStyle(
                  fontSize: 12,
                  color: isCaptured ? Colors.green[800] : Colors.grey[600],
                  fontWeight: isCaptured ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildActionArea(bool hasMetRequirement) {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: _isEvaluated ? Colors.black : Colors.blueAccent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        onPressed: _isEvaluated ? widget.onFinished : _submitSummary,
        child: Text(
          _isEvaluated ? "CONTINUE" : "SUBMIT SUMMARY",
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _summaryController.dispose();
    super.dispose();
  }
}