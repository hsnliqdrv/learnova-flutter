import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
// If you have collection package, you can use firstWhereOrNull,
// otherwise the manual check below works perfectly.

class ClozeTaskScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  final VoidCallback onFinished;

  const ClozeTaskScreen({
    super.key,
    required this.taskData,
    required this.onFinished,
  });

  @override
  State<ClozeTaskScreen> createState() => _ClozeTaskScreenState();
}

class _ClozeTaskScreenState extends State<ClozeTaskScreen> {
  final Map<String, TextEditingController> _controllers = {};
  bool _isTaskComplete = false;
  late List<String> _parts;
  late List<dynamic> _blanks;

  @override
  void initState() {
    super.initState();
    _blanks = widget.taskData['blanks'] ?? [];

    // Split the narrative into chunks around the {{id}} markers
    _parts = widget.taskData['narrative'].split(RegExp(r'\{\{.*?\}\}'));

    // Initialize controllers only for blanks that actually exist in the data
    for (var blank in _blanks) {
      _controllers[blank['id']] = TextEditingController();
    }
  }

  @override
  void dispose() {
    for (var controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _checkProgress() {
    if (_blanks.isEmpty) return;

    bool allCorrect = _blanks.every((b) {
      String userInput = _controllers[b['id']]?.text.trim().toLowerCase() ?? "";
      String correctAnswer = b['correct_answer'].toString().toLowerCase();
      return userInput == correctAnswer;
    });

    if (allCorrect && !_isTaskComplete) {
      setState(() => _isTaskComplete = true);
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) widget.onFinished();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    RegExp regExp = RegExp(r'\{\{(.*?)\}\}');
    Iterable<RegExpMatch> matches = regExp.allMatches(widget.taskData['narrative']);
    List<String> idsFromNarrative = matches.map((m) => m.group(1)!).toList();

    List<InlineSpan> spans = [];

    for (int i = 0; i < _parts.length; i++) {
      // 1. Add Narrative Text Segment
      spans.add(
        TextSpan(
          text: _parts[i],
          style: TextStyle(
            fontSize: 18,
            height: 2.5,
            color: Colors.grey[800],
            fontWeight: FontWeight.w400,
          ),
        ),
      );

      // 2. Add Styled Input Box (if there is an ID for this gap)
      if (i < idsFromNarrative.length) {
        String id = idsFromNarrative[i];

        // --- CRASH FIX START ---
        // Find the blank data safely. If not found, show a placeholder instead of crashing.
        Map<String, dynamic>? blankData;
        try {
          blankData = _blanks.firstWhere((b) => b['id'] == id);
        } catch (e) {
          blankData = null; // ID in narrative doesn't exist in blanks list
        }

        if (blankData == null) {
          spans.add(const TextSpan(text: " [missing data] ", style: TextStyle(color: Colors.red)));
          continue;
        }
        // --- CRASH FIX END ---

        spans.add(
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4.0),
              child: IntrinsicWidth(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minWidth: 70, maxWidth: 150),
                  child: Stack(
                    alignment: Alignment.centerRight,
                    children: [
                      TextField(
                        controller: _controllers[id],
                        onChanged: (_) => _checkProgress(),
                        textAlign: TextAlign.center,
                        enabled: !_isTaskComplete,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: _isTaskComplete ? Colors.green[700] : Colors.blue[900],
                        ),
                        decoration: InputDecoration(
                          hintText: '___',
                          isDense: true,
                          filled: true,
                          fillColor: _isTaskComplete ? Colors.green[50] : Colors.blue[50],
                          contentPadding: const EdgeInsets.only(left: 8, right: 30, top: 10, bottom: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      if (blankData['hint'] != null && !_isTaskComplete)
                        Positioned(
                          right: 0,
                          child: IconButton(
                            icon: FaIcon(FontAwesomeIcons.circleQuestion, size: 14, color: Colors.blue[300]),
                            onPressed: () => _showStyledHint(blankData!['hint']),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(widget.taskData['taskName'] ?? "Cloze Test"),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Card(
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text.rich(
                  TextSpan(children: spans),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showStyledHint(String hint) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const FaIcon(FontAwesomeIcons.lightbulb, color: Colors.amber, size: 30),
            const SizedBox(height: 16),
            Text(hint, textAlign: TextAlign.center, style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}