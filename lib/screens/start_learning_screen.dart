import 'package:flutter/material.dart';
import 'package:learnova/models/roadmap.dart';
import 'package:learnova/services/roadmap_service.dart';
import 'package:learnova/services/search_topics.dart';
import 'package:learnova/services/services.dart';
import 'package:learnova/widgets/manual_roadmap_builder.dart';
import 'package:learnova/widgets/error_popup.dart';

class StartLearningScreen extends StatefulWidget {
  const StartLearningScreen({super.key});

  @override
  State<StartLearningScreen> createState() => _UploadTopicState();
}

class _UploadTopicState extends State<StartLearningScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late TextEditingController topicController;
  late TextEditingController timeController;

  int creditsPerRoadmapGenerate = 0;

  bool isLoading = false;

  String topic = '';
  String learningTime = '';
  String timeUnit = 'days';

  List<String> uploadedFiles = [];
  bool showInsufficientCredits = false;

  Roadmap roadmap = Roadmap();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    topicController = TextEditingController(text: topic);
    timeController = TextEditingController(text: learningTime);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadData();
    });
  }

  Future<void> _loadData() async {
    creditsPerRoadmapGenerate = (await getOperationCosts())['roadmapGeneration'] ?? 0;
    setState(() {});
  }

  @override
  void dispose() {
    // Dispose tab controller
    _tabController.dispose();

    // Dispose AI tab controllers
    topicController.dispose();
    timeController.dispose();

    super.dispose();
  }

  double getDurationInHours(String learningTime, String timeUnit) {
    double timeInDouble = double.tryParse(learningTime) ?? 1;
    switch (timeUnit) {
      case 'minutes':
        return timeInDouble / 60;
      case 'hours':
        return timeInDouble;
      case 'days':
        return timeInDouble * 24;
      case 'months':
        return timeInDouble * 30 * 24;
      default:
        return timeInDouble;
    }
  }

  List<String> matchingTopics = [];
  int maxSuggestions = 5;

  void updateSuggestions(String input) {
    if (input.trim().isEmpty) {
      matchingTopics = [];
    } else {
      matchingTopics = SearchTrie.getDiverseTopics(input, maxSuggestions);
    }
    setState(() {}); // Refresh UI
  }

  void processUploadedFiles() {
    if (uploadedFiles.isEmpty) return;

    debugPrint("Processed uploaded materials.");
  }

  void handleFileUpload(String type) {
    setState(() {
      uploadedFiles.add("$type uploaded");
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Remove backgroundColor
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
        title: const Text("Start Learning"),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xffeff6ff), Color(0xffe0e7ff)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              if (showInsufficientCredits)
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.warning, color: Colors.orange),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          "You don't have enough credits for this feature.",
                          style: TextStyle(color: Colors.orange),
                        ),
                      ),
                      TextButton(
                        onPressed: () {
                          setState(() => showInsufficientCredits = false);
                          debugPrint("Open credits page");
                        },
                        child: const Text("Get Credits"),
                      )
                    ],
                  ),
                ),
              TabBar(
                controller: _tabController,
                indicatorColor: Colors.indigo,
                tabs: const [
                  Tab(text: "AI Generate"),
                  Tab(text: "Build Your Own"),
                  //Tab(text: "Upload Files"),
                ],
              ),
              Expanded(
                child: TabBarView(
                  controller: _tabController,
                  children: [
                    aiGenerateTab(),
                    manualBuildTab(),
                    //uploadFilesTab(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------
  // TAB 1 — AI Generate
  // --------------------------------------------
  Widget aiGenerateTab() {
    Future<void> generateRoadmap() async {
      setState(() => isLoading = true);
      try {
        roadmap = await RoadmapService.generateRoadmap(
            topic, getDurationInHours(learningTime, timeUnit));
      } on ServiceException catch (e) {
        ErrorPopup.show(context, message: e.message);
      } catch (e) {
        debugPrint("Unknown error: $e");
        ErrorPopup.show(context, message: "Unknown error occurred");
      } finally {
        setState(() {
          isLoading = false;
        });
        _tabController.animateTo(1);
      }
    }

    return SingleChildScrollView(
      child: Column(
        children: [
          card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                rowHeader(
                  icon: Icons.auto_awesome,
                  title: "AI-Powered Learning",
                  subtitle: "Enter any topic to get started",
                  cost: creditsPerRoadmapGenerate,
                ),
                const SizedBox(height: 16),
                TextField(
                  decoration: const InputDecoration(
                    labelText: "What do you want to learn?",
                  ),
                  controller: topicController,
                  onChanged: (v) {
                    setState(() => topic = v);
                    updateSuggestions(v); // Update suggestions as user types
                  },
                ),
                if (matchingTopics.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 5,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: Wrap(
                      spacing: 8,
                      children: matchingTopics.map((topicName) {
                        return ActionChip(
                          label: Text(topicName),
                          onPressed: () {
                            setState(() {
                              this.topic = topicName;
                              topicController.text = topicName;
                              matchingTopics = [];
                            });
                          },
                        );
                      }).toList(),
                    ),
                  ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        keyboardType: TextInputType.number,
                        decoration:
                            const InputDecoration(labelText: "Time amount"),
                        controller: timeController,
                        onChanged: (v) => setState(() => learningTime = v),
                      ),
                    ),
                    const SizedBox(width: 10),
                    DropdownButton<String>(
                      value: timeUnit,
                      items: const [
                        DropdownMenuItem(
                            value: "minutes", child: Text("Minutes")),
                        DropdownMenuItem(value: "hours", child: Text("Hours")),
                        DropdownMenuItem(value: "days", child: Text("Days")),
                        DropdownMenuItem(
                            value: "months", child: Text("Months")),
                      ],
                      onChanged: (v) => setState(() => timeUnit = v!),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: topic.trim().isEmpty || isLoading
                      ? null
                      : generateRoadmap,
                  child: Text(isLoading ? "Generating..." : "Generate Learning Roadmap"),
                ),
              ],
            ),
          ),
          // const SizedBox(height: 20),
          // Align(
          //   alignment: Alignment.centerLeft,
          //   child:
          //       Text("Suggested topics", style: TextStyle(color: Colors.grey)),
          // ),
          // Wrap(
          //   spacing: 8,
          //   children: [
          //     "React Hooks",
          //     "Python Basics",
          //     "Data Structures",
          //     "UI/UX Design"
          //   ]
          //       .map(
          //         (e) => ActionChip(
          //           label: Text(e),
          //           onPressed: () => setState(() => topic = e),
          //         ),
          //       )
          //       .toList(),
          // )
        ],
      ),
    );
  }

  Map<String, dynamic> deepCopy(Map<String, dynamic> original) {
    final copy = <String, dynamic>{};

    original.forEach((key, value) {
      if (value is Map<String, dynamic>) {
        copy[key] = deepCopy(value); // recursively copy maps
      } else if (value is List) {
        copy[key] = value.map((e) {
          if (e is Map<String, dynamic>) return deepCopy(e);
          return e; // primitive types
        }).toList();
      } else {
        copy[key] = value;
      }
    });

    return copy;
  }

  // --------------------------------------------
  // TAB 2 — Manual Roadmap
  // --------------------------------------------
  Widget manualBuildTab() {
    return Column(
      children: [
        Expanded(
          child: ManualRoadmapBuilder(roadmap: roadmap, onRoadmapChanged: (roadmap) => {
            setState(() {
              this.roadmap = roadmap;
            })
          }),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: isLoading
                ? null
                : () async {
                    setState(() => isLoading = true);

                    try {
                      await RoadmapService.addRoadmap(roadmap);
                      if (!mounted) return;
                      Navigator.pop(context);
                    } catch (e) {
                      ErrorPopup.show(
                        context,
                        title: "Failed to Save Roadmap",
                        message: "An error occurred!",
                      );
                    } finally {
                      setState(() => isLoading = false);
                    }
                  },
            child: const Text('Add Roadmap'),
          ),
        ),
      ],
    );
  }

  // --------------------------------------------
  // TAB 3 — Upload Files
  // --------------------------------------------
  Widget uploadFilesTab() {

    return SingleChildScrollView(
      child: Column(
        children: [
          card(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                rowHeader(
                  icon: Icons.upload_file,
                  title: "Upload Learning Materials",
                  subtitle: "Upload and process with AI",
                  cost: creditsPerRoadmapGenerate,
                ),
                const SizedBox(height: 16),
                uploadButton("Upload PDF", Icons.picture_as_pdf),
                uploadButton("Upload Video", Icons.video_library),
                uploadButton("Upload Image", Icons.image),
              ],
            ),
          ),
          if (uploadedFiles.isNotEmpty)
            card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Uploaded Files"),
                  const SizedBox(height: 12),
                  ...uploadedFiles
                      .map((f) => Row(
                            children: [
                              const Icon(Icons.check_circle,
                                  color: Colors.green),
                              const SizedBox(width: 8),
                              Text(f),
                            ],
                          ))
                      .toList(),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: processUploadedFiles,
                    child: Text(
                      "Process & Generate Roadmap (${creditsPerRoadmapGenerate} credits)",
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // --------------------------------------------
  // UI HELPERS
  // --------------------------------------------
  Widget card({required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: child,
    );
  }

  Widget rowHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required int cost,
  }) {
    return Row(
      children: [
        CircleAvatar(
          radius: 26,
          backgroundColor: Colors.indigo.shade100,
          child: Icon(icon, color: Colors.indigo, size: 28),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
              Text(subtitle, style: TextStyle(color: Colors.grey.shade600)),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
          decoration: BoxDecoration(
            color: Colors.yellow.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              const Icon(Icons.monetization_on, size: 16, color: Colors.orange),
              const SizedBox(width: 4),
              Text("$cost", style: TextStyle(color: Colors.orange.shade700)),
            ],
          ),
        ),
      ],
    );
  }

  Widget uploadButton(String text, IconData icon) {
    return InkWell(
      onTap: () => handleFileUpload(text),
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          border: Border.all(
            color: Colors.grey.shade300,
            style: BorderStyle.solid,
          ),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Icon(icon, size: 40, color: Colors.grey),
            const SizedBox(height: 8),
            Text(text, style: TextStyle(color: Colors.grey.shade700)),
          ],
        ),
      ),
    );
  }
}
