import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class CriticalInquiryScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  final VoidCallback onFinished; // Added callback

  const CriticalInquiryScreen({
    super.key,
    required this.taskData,
    required this.onFinished,
  });

  @override
  State<CriticalInquiryScreen> createState() => _CriticalInquiryScreenState();
}

class _CriticalInquiryScreenState extends State<CriticalInquiryScreen> {
  final List<TextEditingController> _answerControllers = [];
  bool _showKeypoints = false;
  bool _isSubmitted = false;

  @override
  void initState() {
    super.initState();
    for (int i = 0; i < (widget.taskData['probing_questions'] as List).length; i++) {
      _answerControllers.add(TextEditingController());
    }
  }

  // Logic to ensure all fields have at least some text before finishing
  bool get _allFieldsFilled => _answerControllers.every((c) => c.text.trim().isNotEmpty);

  @override
  Widget build(BuildContext context) {
    final questions = widget.taskData['probing_questions'] as List<dynamic>;
    final keypoints = widget.taskData['ideal_answer_keypoints'] as List<dynamic>;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(widget.taskData['taskName'], style: const TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const _SectionHeader(label: "CASE STUDY", icon: FontAwesomeIcons.fileLines),
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Text(
                  widget.taskData['case_study'],
                  style: const TextStyle(fontSize: 17, height: 1.6, color: Colors.black87),
                ),
              ),
            ),
            const SizedBox(height: 30),

            const _SectionHeader(label: "YOUR ANALYSIS", icon: FontAwesomeIcons.brain),
            ...List.generate(questions.length, (index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16.0),
                child: Card(
                  color: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Question ${index + 1}", style: TextStyle(color: Colors.blue[800], fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(questions[index], style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500)),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _answerControllers[index],
                          maxLines: 3,
                          onChanged: (_) => setState(() {}), // Refresh to check if all filled
                          decoration: InputDecoration(
                            hintText: "Enter your thoughts...",
                            filled: true,
                            fillColor: Colors.grey[50],
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),

            const SizedBox(height: 24),

            // Action Button: Reveal Key Points
            Center(
              child: Column(
                children: [
                  ElevatedButton.icon(
                    onPressed: _allFieldsFilled
                        ? () => setState(() => _showKeypoints = true)
                        : null, // Disable until user writes something
                    icon: const FaIcon(FontAwesomeIcons.lightbulb),
                    label: const Text("Reveal Ideal Key Points"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.amber[100],
                      foregroundColor: Colors.amber[900],
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    ),
                  ),
                  if (!_allFieldsFilled)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text("Please answer all questions first", style: TextStyle(fontSize: 12, color: Colors.grey)),
                    ),
                ],
              ),
            ),

            if (_showKeypoints) ...[
              const SizedBox(height: 30),
              const _SectionHeader(label: "EVALUATION CRITERIA", icon: FontAwesomeIcons.listCheck),
              Card(
                color: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: BorderSide(color: Colors.amber[200]!)),
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: keypoints.map((kp) => _KeyPointRow(text: kp)).toList(),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              // Final Completion Button
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: () {
                    setState(() => _isSubmitted = true);
                    widget.onFinished();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[600],
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  child: const Text("COMPLETE TASK", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }
}

class _KeyPointRow extends StatelessWidget {
  final String text;
  const _KeyPointRow({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const FaIcon(FontAwesomeIcons.check, size: 14, color: Colors.green),
          const SizedBox(width: 12),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 15, height: 1.4))),
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String label;
  final IconData icon;
  const _SectionHeader({required this.label, required this.icon});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 12),
      child: Row(
        children: [
          FaIcon(icon, size: 14, color: Colors.blueGrey),
          const SizedBox(width: 8),
          Text(label, style: const TextStyle(letterSpacing: 1.2, fontWeight: FontWeight.bold, color: Colors.blueGrey, fontSize: 12)),
        ],
      ),
    );
  }
}