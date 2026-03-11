import 'package:flutter/material.dart';
import 'dart:math' as math;

class NodeModel {
  final String label;
  Offset position;
  NodeModel({required this.label, required this.position});
}

class EdgeModel {
  final String from;
  final String to;
  final String relationship;
  EdgeModel({required this.from, required this.to, required this.relationship});
}

class ConceptRelationshipScreen extends StatefulWidget {
  final Map<String, dynamic> taskData;
  final VoidCallback onFinished;

  const ConceptRelationshipScreen({
    super.key,
    required this.taskData,
    required this.onFinished,
  });

  @override
  State<ConceptRelationshipScreen> createState() => _ConceptRelationshipScreenState();
}

class _ConceptRelationshipScreenState extends State<ConceptRelationshipScreen> {
  final List<NodeModel> _nodes = [];
  final List<EdgeModel> _edges = [];
  late TransformationController _transformationController;

  double _currentScale = 0.75;
  String? _source, _rel, _target;

  @override
  void initState() {
    super.initState();
    _transformationController = TransformationController();

    // Initial centering and zoom
    _transformationController.value = Matrix4.identity()
      ..scale(_currentScale)
      ..translate(-650.0, -650.0);

    // Listen to zoom changes to update text size dynamically
    _transformationController.addListener(() {
      double newScale = _transformationController.value.getMaxScaleOnAxis();
      if ((newScale - _currentScale).abs() > 0.01) {
        setState(() {
          _currentScale = newScale;
        });
      }
    });

    _initializeNodes();
  }

  void _initializeNodes() {
    final List<String> terms = List<String>.from(widget.taskData['terms']);
    final int count = terms.length;
    const double centerX = 1000.0;
    const double centerY = 1000.0;
    const double radius = 350.0;

    for (int i = 0; i < count; i++) {
      double angle = (i * 2 * math.pi) / count;
      _nodes.add(NodeModel(
        label: terms[i],
        position: Offset(
          centerX + radius * math.cos(angle) - 75,
          centerY + radius * math.sin(angle) - 30,
        ),
      ));
    }
  }

  void _validateAndAdd() {
    if (_source == null || _rel == null || _target == null) return;
    if (_source == _target) return;

    final List correct = widget.taskData['correct_connections'];
    bool isValid = correct.any((c) =>
    c['from'] == _source && c['to'] == _target && c['relationship'] == _rel);

    if (isValid) {
      setState(() {
        if (!_edges.any((e) => e.from == _source && e.to == _target && e.relationship == _rel)) {
          _edges.add(EdgeModel(from: _source!, to: _target!, relationship: _rel!));
        }
        _source = null; _rel = null; _target = null;
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Incorrect logic."), backgroundColor: Colors.redAccent),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final List<String> terms = List<String>.from(widget.taskData['terms']);
    final List<String> relTypes = (widget.taskData['correct_connections'] as List)
        .map((c) => c['relationship'] as String).toSet().toList();

    final int totalRequired = (widget.taskData['correct_connections'] as List).length;

    return Scaffold(
      backgroundColor: const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text(widget.taskData['taskName']),
        actions: [
          Center(child: Text("${_edges.length}/$totalRequired  ",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16))),
        ],
        elevation: 0,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
      ),
      body: Column(
        children: [
          Expanded(
            child: InteractiveViewer(
              transformationController: _transformationController,
              constrained: false,
              boundaryMargin: const EdgeInsets.all(1000),
              minScale: 0.1,
              maxScale: 2.5,
              child: Container(
                width: 2000,
                height: 2000,
                color: Colors.white,
                child: Stack(
                  children: [
                    CustomPaint(painter: GridPainter(), size: Size.infinite),
                    CustomPaint(
                      painter: ConnectionPainter(nodes: _nodes, edges: _edges, currentScale: _currentScale),
                      size: Size.infinite,
                    ),
                    ..._nodes.map((node) => Positioned(
                      left: node.position.dx,
                      top: node.position.dy,
                      child: GestureDetector(
                        onPanUpdate: (details) {
                          setState(() {
                            // Adjust drag by current scale to keep movement synced with finger
                            node.position += details.delta / _currentScale;
                          });
                        },
                        child: _NodeCard(
                          label: node.label,
                          isSelected: _source == node.label || _target == node.label,
                          currentScale: _currentScale,
                        ),
                      ),
                    )),
                  ],
                ),
              ),
            ),
          ),
          _buildDock(terms, relTypes, _edges.length == totalRequired),
        ],
      ),
    );
  }

  Widget _buildDock(List<String> terms, List<String> relTypes, bool isComplete) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: [
            Row(
              children: [
                _Picker(label: "FROM", items: terms, val: _source, onSet: (v) => setState(() => _source = v)),
                _Picker(label: "RELATION", items: relTypes, val: _rel, onSet: (v) => setState(() => _rel = v), isIndigo: true),
                _Picker(label: "TO", items: terms, val: _target, onSet: (v) => setState(() => _target = v)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: isComplete ? widget.onFinished : _validateAndAdd,
                style: ElevatedButton.styleFrom(
                  backgroundColor: isComplete ? Colors.green : Colors.indigo[900],
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(isComplete ? "FINISH TASK" : "CONNECT TERMS", style: const TextStyle(color: Colors.white)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _transformationController.dispose();
    super.dispose();
  }
}

class ConnectionPainter extends CustomPainter {
  final List<NodeModel> nodes;
  final List<EdgeModel> edges;
  final double currentScale;
  ConnectionPainter({required this.nodes, required this.edges, required this.currentScale});

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = Colors.indigo.shade300
      ..strokeWidth = (2 / currentScale).clamp(1.0, 4.0)
      ..style = PaintingStyle.stroke;

    final arrowFillPaint = Paint()
      ..color = Colors.indigo.shade300
      ..style = PaintingStyle.fill;

    for (var edge in edges) {
      final from = nodes.firstWhere((n) => n.label == edge.from);
      final to = nodes.firstWhere((n) => n.label == edge.to);

      // Get dynamic card dimensions
      double w = (150 / currentScale).clamp(150.0, 280.0);
      double h = (60 / currentScale).clamp(60.0, 110.0);

      // Center points
      final startCenter = from.position + Offset(w / 2, h / 2);
      final endCenter = to.position + Offset(w / 2, h / 2);

      // 1. Calculate the angle of the line
      final double angle = math.atan2(endCenter.dy - startCenter.dy, endCenter.dx - startCenter.dx);

      // 2. Calculate the intersection with the target rectangle boundary
      // This ensures the arrow tip sits exactly on the edge of the card
      double absCos = math.cos(angle).abs();
      double absSin = math.sin(angle).abs();

      double distanceToEdge;
      if (w / 2 * absSin <= h / 2 * absCos) {
        distanceToEdge = (w / 2) / absCos;
      } else {
        distanceToEdge = (h / 2) / absSin;
      }

      // Add a small 2px padding so the tip doesn't touch the border exactly
      final Offset arrowTip = endCenter - Offset(
        math.cos(angle) * (distanceToEdge + 2),
        math.sin(angle) * (distanceToEdge + 2),
      );

      // 3. Draw the line (from center to center is fine as it's behind cards)
      canvas.drawLine(startCenter, endCenter, linePaint);

      // 4. Draw the Arrowhead at the calculated Tip
      double headSize = (14 / currentScale).clamp(8.0, 24.0);
      final Path path = Path();
      path.moveTo(arrowTip.dx, arrowTip.dy);
      path.lineTo(
        arrowTip.dx - headSize * math.cos(angle - math.pi / 6),
        arrowTip.dy - headSize * math.sin(angle - math.pi / 6),
      );
      path.lineTo(
        arrowTip.dx - headSize * math.cos(angle + math.pi / 6),
        arrowTip.dy - headSize * math.sin(angle + math.pi / 6),
      );
      path.close();
      canvas.drawPath(path, arrowFillPaint);

      // 5. Draw Relationship Text Label
      _drawTextLabel(canvas, startCenter, endCenter, edge.relationship);
    }
  }

  void _drawTextLabel(Canvas canvas, Offset start, Offset end, String text) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: text.toUpperCase(),
        style: TextStyle(
          color: Colors.indigo.shade900,
          fontSize: (10 / currentScale).clamp(8.0, 16.0),
          fontWeight: FontWeight.bold,
          backgroundColor: Colors.white.withOpacity(0.8),
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();

    // Place label at 50% of the line
    canvas.save();
    canvas.translate((start.dx + end.dx) / 2, (start.dy + end.dy) / 2);
    textPainter.paint(canvas, Offset(-textPainter.width / 2, -textPainter.height / 2));
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant ConnectionPainter oldDelegate) => true;
}

class _NodeCard extends StatelessWidget {
  final String label;
  final bool isSelected;
  final double currentScale;

  const _NodeCard({
    required this.label,
    required this.isSelected,
    required this.currentScale,
  });

  @override
  Widget build(BuildContext context) {
    // Adaptive text sizing: grows as user zooms out to stay readable
    double fontSize = (12 / currentScale).clamp(10.0, 22.0);

    // Calculate adaptive dimensions
    double cardWidth = (150 / currentScale).clamp(150.0, 280.0);
    double cardHeight = (60 / currentScale).clamp(60.0, 110.0);

    // Scale the border radius value, not the object
    double borderRadiusValue = (12 / currentScale).clamp(4.0, 24.0);

    return Container(
      width: cardWidth,
      height: cardHeight,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: isSelected ? Colors.indigo[50] : Colors.white,
        borderRadius: BorderRadius.circular(borderRadiusValue), // Fixed here
        border: Border.all(
          color: isSelected ? Colors.indigo : Colors.grey.shade300,
          width: (2 / currentScale).clamp(1.0, 4.0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: (10 / currentScale).clamp(4.0, 20.0),
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Center(
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: fontSize,
            color: isSelected ? Colors.indigo[900] : Colors.black87,
          ),
        ),
      ),
    );
  }
}

class _Picker extends StatelessWidget {
  final String label;
  final List<String> items;
  final String? val;
  final Function(String?) onSet;
  final bool isIndigo;
  const _Picker({required this.label, required this.items, this.val, required this.onSet, this.isIndigo = false});
  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontSize: 9, fontWeight: FontWeight.w900, color: Colors.blueGrey)),
            DropdownButton<String>(
              isExpanded: true, value: val, hint: const Text("Select", style: TextStyle(fontSize: 10)),
              underline: const SizedBox(),
              items: items.map((e) => DropdownMenuItem(value: e, child: Text(e, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11, color: isIndigo ? Colors.indigo : Colors.black87, fontWeight: isIndigo ? FontWeight.bold : FontWeight.normal)))).toList(),
              onChanged: onSet,
            ),
          ],
        ),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = Colors.grey.withOpacity(0.08)..strokeWidth = 1;
    for (double i = 0; i < size.width; i += 60) { canvas.drawLine(Offset(i, 0), Offset(i, size.height), p); }
    for (double i = 0; i < size.height; i += 60) { canvas.drawLine(Offset(0, i), Offset(size.width, i), p); }
  }
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}