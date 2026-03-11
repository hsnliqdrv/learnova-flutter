import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AnalogyMatchScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  final VoidCallback onFinished;

  const AnalogyMatchScreen({
    super.key,
    required this.taskData,
    required this.onFinished,
  });

  @override
  State<AnalogyMatchScreen> createState() => _AnalogyMatchScreenState();
}

class _AnalogyMatchScreenState extends State<AnalogyMatchScreen> {
  // Shuffled versions of the data
  late List<Map<String, dynamic>> _shuffledConcepts;
  late List<Map<String, dynamic>> _shuffledAnalogyParts;

  int? _selectedConceptIndex;

  // Key: Index in _shuffledConcepts, Value: Index in _shuffledAnalogyParts
  final Map<int, int> _userMappings = {};

  bool _isValidated = false;
  bool _isCorrect = false;

  @override
  void initState() {
    super.initState();
    _prepareData();
  }

  void _prepareData() {
    final List originalMappings = widget.taskData['mappings'];

    // Create lists with original IDs to track correctness after shuffling
    _shuffledConcepts = [];
    _shuffledAnalogyParts = [];

    for (int i = 0; i < originalMappings.length; i++) {
      _shuffledConcepts.add({
        'id': i,
        'text': originalMappings[i]['concept_part']
      });
      _shuffledAnalogyParts.add({
        'id': i,
        'text': originalMappings[i]['analogy_part']
      });
    }

    // Shuffle both lists independently
    _shuffledConcepts.shuffle();
    _shuffledAnalogyParts.shuffle();
  }

  Color _getPairColor(int conceptIdxInShuffled) {
    // We use the 'id' so the color stays consistent for that concept
    // regardless of where it is on the screen
    final int originalId = _shuffledConcepts[conceptIdxInShuffled]['id'];
    return HSVColor.fromAHSV(1.0, (originalId * 137.5) % 360, 0.65, 0.8).toColor();
  }

  void _handleConceptTap(int index) {
    if (_isValidated) return;
    setState(() {
      if (_userMappings.containsKey(index)) {
        _userMappings.remove(index);
      } else {
        _selectedConceptIndex = index;
      }
    });
  }

  void _handleAnalogyTap(int analogyIndex) {
    if (_isValidated || _selectedConceptIndex == null) return;
    setState(() {
      _userMappings.removeWhere((key, value) => value == analogyIndex);
      _userMappings[_selectedConceptIndex!] = analogyIndex;
      _selectedConceptIndex = null;
    });
  }

  void _verifyMatches() {
    if (_userMappings.length < _shuffledConcepts.length) return;

    bool allRight = true;
    _userMappings.forEach((conceptIdx, analogyIdx) {
      // Correctness check: the 'id' must match for the pair to be correct
      if (_shuffledConcepts[conceptIdx]['id'] != _shuffledAnalogyParts[analogyIdx]['id']) {
        allRight = false;
      }
    });

    widget.onFinished();

    setState(() {
      _isValidated = true;
      _isCorrect = allRight;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F9),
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
            _buildStoryPanel(),
            const SizedBox(height: 32),
            const _SectionLabel(text: "MAP TECHNICAL CONCEPTS TO ANALOGY ELEMENTS"),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Left Column: Randomized Concepts
                Expanded(
                  child: Column(
                    children: List.generate(_shuffledConcepts.length, (index) {
                      return _MappingTile(
                        text: _shuffledConcepts[index]['text'],
                        color: _getPairColor(index),
                        // Use original ID + 1 for the badge label
                        pairNumber: _shuffledConcepts[index]['id'] + 1,
                        isSelected: _selectedConceptIndex == index,
                        isMatched: _userMappings.containsKey(index),
                        onTap: () => _handleConceptTap(index),
                        isLeft: true,
                      );
                    }),
                  ),
                ),
                const SizedBox(width: 12),
                // Right Column: Randomized Analogy Parts
                Expanded(
                  child: Column(
                    children: List.generate(_shuffledAnalogyParts.length, (index) {
                      int? linkedConceptIdx;
                      _userMappings.forEach((k, v) { if (v == index) linkedConceptIdx = k; });

                      return _MappingTile(
                        text: _shuffledAnalogyParts[index]['text'],
                        color: linkedConceptIdx != null ? _getPairColor(linkedConceptIdx!) : Colors.grey,
                        pairNumber: linkedConceptIdx != null ? _shuffledConcepts[linkedConceptIdx!]['id'] + 1 : null,
                        isSelected: false,
                        isMatched: linkedConceptIdx != null,
                        onTap: () => _handleAnalogyTap(index),
                        isLeft: false,
                      );
                    }),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 32),
            _buildActionArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.blueGrey.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              FaIcon(FontAwesomeIcons.bookOpen, size: 16, color: Colors.blueAccent),
              SizedBox(width: 10),
              Text("THE ANALOGY", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2, color: Colors.blueGrey)),
            ],
          ),
          const SizedBox(height: 12),
          Text(widget.taskData['analogy_story'], style: const TextStyle(fontSize: 16, height: 1.5, fontStyle: FontStyle.italic)),
        ],
      ),
    );
  }

  Widget _buildActionArea() {
    return Column(
      children: [
        if (_isValidated && !_isCorrect)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Text("Incorrect mapping detected. Review the story logic and try again.",
                style: TextStyle(color: Colors.red[700], fontSize: 13, fontWeight: FontWeight.bold)),
          ),
        SizedBox(
          width: double.infinity,
          height: 56,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: _isValidated ? (_isCorrect ? Colors.green : Colors.orange) : Colors.black,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              elevation: 0,
            ),
            onPressed: _isValidated && _isCorrect ? widget.onFinished : (_isValidated ? () => setState(() => _isValidated = false) : _verifyMatches),
            child: Text(
              _isValidated ? (_isCorrect ? "SUCCESS" : "RETRY") : "VERIFY MAPPINGS",
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ],
    );
  }
}

// ... _MappingTile and _SectionLabel remain the same as previous production-ready version ...
class _MappingTile extends StatelessWidget {
  final String text;
  final Color color;
  final int? pairNumber;
  final bool isSelected;
  final bool isMatched;
  final VoidCallback onTap;
  final bool isLeft;

  const _MappingTile({
    required this.text,
    required this.color,
    this.pairNumber,
    required this.isSelected,
    required this.isMatched,
    required this.onTap,
    required this.isLeft,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? color : (isMatched ? color.withOpacity(0.07) : Colors.white),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: isSelected || isMatched ? color : Colors.grey.shade300,
            width: isSelected ? 2.5 : 1,
          ),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Center(
              child: Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 13)),
            ),
            if (isMatched)
              Positioned(
                top: -24,
                left: isLeft ? -10 : null,
                right: isLeft ? null : -10,
                child: CircleAvatar(
                  radius: 11,
                  backgroundColor: color,
                  child: Text(pairNumber.toString(), style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;
  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(text, textAlign: TextAlign.center, style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: Colors.blueGrey, letterSpacing: 1.3));
  }
}