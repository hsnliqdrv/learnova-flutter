import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class MisconceptionDetectiveScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  final VoidCallback onFinished;

  const MisconceptionDetectiveScreen({
    super.key,
    required this.taskData,
    required this.onFinished,
  });

  @override
  State<MisconceptionDetectiveScreen> createState() => _MisconceptionDetectiveScreenState();
}

class _MisconceptionDetectiveScreenState extends State<MisconceptionDetectiveScreen> {
  bool _errorFound = false;
  bool _showCorrection = false;
  String? _tappedFragment;
  late List<_TextPart> _parsedParts;

  @override
  void initState() {
    super.initState();
    _parseText();
  }

  void _parseText() {
    final String fullText = widget.taskData['text_with_error'];
    final String error = widget.taskData['error_substring'];
    final List<String> distractors = List<String>.from(widget.taskData['distractor_substrings']);
    final List<String> allTargets = [error, ...distractors];

    // 1. Sort targets by length descending to match longest phrases first
    allTargets.sort((a, b) => b.length.compareTo(a.length));
    final String pattern = allTargets.map((t) => RegExp.escape(t)).join('|');
    final RegExp regExp = RegExp(pattern);

    _parsedParts = [];
    int lastIndex = 0;

    // 2. Walk through the string and find every match
    for (final Match match in regExp.allMatches(fullText)) {
      // Add the plain text before the match (if any)
      if (match.start > lastIndex) {
        _parsedParts.add(_TextPart(
          text: fullText.substring(lastIndex, match.start),
          isInteractive: false,
        ));
      }
      // Add the interactive match
      final String matchText = fullText.substring(match.start, match.end);
      _parsedParts.add(_TextPart(
        text: matchText,
        isError: matchText == error,
        isInteractive: true,
      ));
      lastIndex = match.end;
    }

    // 3. Add any remaining plain text after the last match
    if (lastIndex < fullText.length) {
      _parsedParts.add(_TextPart(
        text: fullText.substring(lastIndex),
        isInteractive: false,
      ));
    }
  }

  void _handleTap(_TextPart part) {
    if (_errorFound || !part.isInteractive) return;

    setState(() => _tappedFragment = part.text);

    if (part.isError) {
      setState(() => _errorFound = true);
    } else {
      Future.delayed(const Duration(milliseconds: 600), () {
        if (mounted) setState(() => _tappedFragment = null);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: Text(widget.taskData['taskName'], style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            _buildGuidanceHeader(),
            const SizedBox(height: 24),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: Colors.blueGrey.withOpacity(0.1)),
              ),
              child: Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                runSpacing: 10,
                children: _parsedParts.map((part) {
                  if (!part.isInteractive) {
                    return Text(
                      part.text,
                      style: const TextStyle(fontSize: 18, height: 1.6, color: Colors.black87),
                    );
                  }

                  bool isCorrect = _errorFound && part.isError;
                  bool isWrong = _tappedFragment == part.text && !part.isError;

                  return GestureDetector(
                    onTap: () => _handleTap(part),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                      decoration: BoxDecoration(
                        color: isCorrect
                            ? Colors.green[100]
                            : (isWrong ? Colors.red[50] : Colors.blueGrey[100]?.withOpacity(0.5)),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(
                          color: isCorrect ? Colors.green : (isWrong ? Colors.red : Colors.transparent),
                        ),
                      ),
                      child: Text(
                        part.text,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: isCorrect ? FontWeight.bold : FontWeight.w500,
                          color: isCorrect ? Colors.green[900] : Colors.blueGrey[900],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            if (_errorFound) _buildCorrectionArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildGuidanceHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.indigo[900],
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Row(
        children: [
          FaIcon(FontAwesomeIcons.magnifyingGlass, color: Colors.white, size: 16),
          SizedBox(width: 12),
          Expanded(
            child: Text(
              "Detective Mode: Tap the segment containing the scientific error.",
              style: TextStyle(color: Colors.white, fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCorrectionArea() {
    return Column(
      children: [
        const SizedBox(height: 24),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.green[50],
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.green.shade200),
          ),
          child: Text(
            widget.taskData['scientific_correction'],
            style: const TextStyle(fontSize: 16, height: 1.5, color: Colors.black87),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          width: double.infinity,
          height: 55,
          child: ElevatedButton(
            onPressed: widget.onFinished,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.indigo[900],
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
            child: const Text("FINISH", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ),
      ],
    );
  }
}

class _TextPart {
  final String text;
  final bool isError;
  final bool isInteractive;
  _TextPart({required this.text, this.isError = false, required this.isInteractive});
}