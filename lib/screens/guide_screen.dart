import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class Feature {
  final IconData icon;
  final String title;
  final String description;
  final Color color;
  final Color textColor;
  final List<String> steps;

  Feature({
    required this.icon,
    required this.title,
    required this.description,
    required this.color,
    required this.textColor,
    required this.steps,
  });
}

class UserGuide extends StatelessWidget {
  const UserGuide({super.key});

  @override
  Widget build(BuildContext context) {
    final features = [
      // Feature(
      //   icon: FontAwesomeIcons.upload,
      //   title: 'Upload & Learn',
      //   description:
      //   'Upload lectures, PDFs, videos, or simply type a topic name to start learning',
      //   color: const Color(0xFFDBEAFE),
      //   textColor: const Color(0xFF2563EB),
      //   steps: [
      //     'Click "Start New Learning" from dashboard',
      //     'Choose to upload materials or enter a topic',
      //     'AI processes your input instantly'
      //   ],
      // ),
      Feature(
        icon: FontAwesomeIcons.map,
        title: 'AI-Generated Roadmaps',
        description:
        'Get personalized learning roadmaps tailored to your topic and skill level',
        color: const Color(0xFFEDE9FE),
        textColor: const Color(0xFF7C3AED),
        steps: [
          'Roadmap is auto-generated from your topic',
          'View structured learning path with phases',
          'Track your progress through each phase'
        ],
      ),
      Feature(
        icon: FontAwesomeIcons.solidCheckSquare,
        title: 'Interactive Tasks',
        description:
        'Complete hands-on tasks including videos, readings, coding exercises, and quizzes',
        color: const Color(0xFFD1FAE5),
        textColor: const Color(0xFF059669),
        steps: [
          'Each phase contains curated tasks',
          'Mix of videos, articles, and practice',
          'Check off tasks as you complete them'
        ],
      ),
      // Feature(
      //   icon: FontAwesomeIcons.commentDots,
      //   title: 'Student Forums',
      //   description:
      //   'Connect with other learners, ask questions, and share knowledge',
      //   color: const Color(0xFFFFEDD5),
      //   textColor: const Color(0xFFEA580C),
      //   steps: [
      //     'Browse discussions by topic',
      //     'Post questions and get answers',
      //     'Like and reply to other students'
      //   ],
      // ),
      Feature(
        icon: FontAwesomeIcons.chartLine,
        title: 'Progress Tracking',
        description:
        'Monitor your learning journey with detailed progress indicators',
        color: const Color(0xFFE0E7FF),
        textColor: const Color(0xFF4F46E5),
        steps: [
          'View completion percentage for each course',
          'Track tasks completed vs remaining',
          'See your learning stats on dashboard'
        ],
      ),
      Feature(
        icon: FontAwesomeIcons.wandMagicSparkles,
        title: 'Adaptive Learning',
        description:
        'AI adapts content based on your pace and learning style',
        color: const Color(0xFFFCE7F3),
        textColor: const Color(0xFFDB2777),
        steps: [
          'System learns from your progress',
          'Suggests next best topics to learn',
          'Personalized difficulty levels'
        ],
      ),
    ];

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          IconButton(
                            onPressed: () => {Navigator.pop(context)},
                            icon: const Icon(Icons.arrow_back),
                          ),
                          const SizedBox(width: 8),
                          const Text(
                            "User Guide",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),

                      // Introduction Card
                      Container(
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [
                              Color(0xFF4F46E5),
                              Color(0xFF7C3AED),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              blurRadius: 12,
                              color: Colors.black26,
                            )
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Row(
                          children: [
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: Colors.white24,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                FontAwesomeIcons.bookOpen,
                                color: Colors.white,
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "Welcome to LearNova! 👋",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  Text(
                                    "Your AI-powered learning companion. Discover how to make the most of all features below.",
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Features List
                      Column(
                        children: features.map((f) {
                          return Container(
                            margin: const EdgeInsets.only(bottom: 16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 8,
                                )
                              ],
                            ),
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 48,
                                      height: 48,
                                      decoration: BoxDecoration(
                                        color: f.color,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(f.icon,
                                          color: f.textColor, size: 22),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            f.title,
                                            style: const TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            f.description,
                                            style: const TextStyle(
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 12),

                                const Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text("How to use:",
                                      style: TextStyle(
                                          color: Colors.black87,
                                          fontWeight: FontWeight.w500)),
                                ),

                                const SizedBox(height: 8),

                                Column(
                                  children: List.generate(f.steps.length, (i) {
                                    return Padding(
                                      padding:
                                      const EdgeInsets.only(bottom: 6.0),
                                      child: Row(
                                        crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                        children: [
                                          Container(
                                            width: 24,
                                            height: 24,
                                            decoration: BoxDecoration(
                                              color: Colors.grey.shade200,
                                              borderRadius:
                                              BorderRadius.circular(50),
                                            ),
                                            child: Center(
                                              child: Text(
                                                "${i + 1}",
                                                style: const TextStyle(
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              f.steps[i],
                                              style: const TextStyle(
                                                color: Colors.black54,
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    );
                                  }),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),

                      // Pro Tips Card
                      Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFF7D6),
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                            )
                          ],
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text("💡 Pro Tips",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                )),
                            SizedBox(height: 12),
                            TipItem("Complete tasks in order for best learning"),
                            //TipItem("Use forums to clarify doubts and help others"),
                            //TipItem("Upload your own materials for custom learning"),
                            TipItem("Check dashboard regularly to track progress"),
                          ],
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Get Started Card
                      Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black12,
                              blurRadius: 8,
                            )
                          ],
                        ),
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          children: [
                            const Text(
                              "Ready to Start Learning?",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              "Begin your learning journey with AI-powered education",
                              style: TextStyle(color: Colors.black54),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () => {Navigator.pop(context)},
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF4F46E5),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child:
                                const Text("Go to Dashboard", style: TextStyle(color: Colors.white)),
                              ),
                            )
                          ],
                        ),
                      ),

                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class TipItem extends StatelessWidget {
  final String text;

  const TipItem(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Row(
        children: [
          const Text("• "),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(color: Colors.black87),
            ),
          )
        ],
      ),
    );
  }
}
