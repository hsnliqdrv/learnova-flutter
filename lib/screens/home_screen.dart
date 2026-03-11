import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:learnova/constants.dart';
import 'package:learnova/models/roadmap.dart';
import 'package:learnova/routes.dart';
import 'package:learnova/services/credits_service.dart';
import 'package:learnova/services/roadmap_service.dart';
import 'package:learnova/services/services.dart';
import 'package:learnova/widgets/credit_package.dart';
import 'package:learnova/widgets/confirm_popup.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Static configuration that doesn't change frequently
  int creditsRoadmapGeneration = 0;
  int creditsTaskGeneration = 0;
  RewardedAd? rewardedAd;
  String _localDisplayName = "Learner";

  @override
  void initState() {
    super.initState();
    _loadStaticConfig();
    if (!kIsWeb) loadRewardedAd();
  }

  /// Load costs once since they are static configurations
  Future<void> _loadStaticConfig() async {
    await _loadDisplayName();
    final operationCosts = await getOperationCosts();
    if (mounted) {
      setState(() {
        creditsRoadmapGeneration = operationCosts['roadmapGeneration']!;
        creditsTaskGeneration = operationCosts['taskGeneration']!;
      });
    }
  }

  Future<void> _loadDisplayName() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _localDisplayName = prefs.getString('user_display_name') ?? "Learner";
    });
  }

  void loadRewardedAd() {
    if (kIsWeb) return;
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (RewardedAd ad) {
          rewardedAd = ad;
          rewardedAd!.setServerSideOptions(ServerSideVerificationOptions(
            userId: FirebaseAuth.instance.currentUser!.uid,
          ));
          setRewardedCallbacks();
        },
        onAdFailedToLoad: (error) => rewardedAd = null,
      ),
    );
  }

  void setRewardedCallbacks() {
    if (rewardedAd == null) return;
    rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        rewardedAd = null;
        loadRewardedAd();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        rewardedAd = null;
        loadRewardedAd();
      },
    );
    rewardedAd!.setImmersiveMode(true);
  }

  void showRewardedAd() {
    if (rewardedAd != null) {
      rewardedAd!.show(onUserEarnedReward: (ad, rewardItem) async {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text('Reward granted! ${rewardItem.amount} credits awarded.')));

        // Note: CreditsService.updateCredits will trigger the StreamBuilder automatically
        await CreditsService.addCredits(rewardItem.amount.toInt());
      });
    } else {
      loadRewardedAd();
    }
  }

  // --- UI Helpers ---

  void _openCreditsModal(int currentCredits) {
    showDialog(
      context: context,
      builder: (context) => CreditsModal(
        isOpen: true,
        creditsRoadmapGeneration: creditsRoadmapGeneration,
        creditsTaskGeneration: creditsTaskGeneration,
        credits: currentCredits,
        onClose: () => Navigator.of(context).pop(),
        onWatchAd: showRewardedAd,
        onPurchase: (amount) async {
          await CreditsService.addCredits(amount);
          Navigator.of(context).pop();
        },
      ),
    );
  }

  Widget _buildProgressCard(String title, double progress) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
                Row(
                  children: [
                    Text('${(progress * 100).toInt()}%', style: TextStyle(color: Colors.indigo.shade600)),
                    IconButton(icon: const FaIcon(FontAwesomeIcons.arrowRotateLeft, color: Colors.orange, size: 18),
                        onPressed: () => ConfirmPopup.show(context, message: 'Reset progress?', onConfirm: () => RoadmapService.resetRoadmap(title))),
                    IconButton(icon: const FaIcon(FontAwesomeIcons.trash, color: Colors.red, size: 18),
                        onPressed: () => ConfirmPopup.show(context, message: 'Delete roadmap?', onConfirm: () => RoadmapService.deleteRoadmap(title))),
                    IconButton(icon: const FaIcon(FontAwesomeIcons.forward, color: Colors.green, size: 18),
                        onPressed: () => Navigator.pushNamed(context, AppRoutes.roadmap, arguments: title)),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(value: progress, backgroundColor: Colors.grey.shade200, color: Colors.indigo.shade600, minHeight: 6),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Nested StreamBuilders to react to both Credits and Roadmaps
    return StreamBuilder<int>(
      stream: CreditsService.watchCredits(),
      builder: (context, creditSnapshot) {
        return StreamBuilder<List<Roadmap>>(
          stream: RoadmapService.watchRoadmaps(),
          builder: (context, roadmapSnapshot) {

            // Show loading if any stream is still opening Hive
            if (!creditSnapshot.hasData || !roadmapSnapshot.hasData) {
              return const Scaffold(body: Center(child: CircularProgressIndicator()));
            }

            final currentCredits = creditSnapshot.data!;
            final roadmaps = roadmapSnapshot.data!;

            // Derived State: Calculate stats on the fly
            int activeCount = 0;
            int completedTaskCount = 0;
            for (var r in roadmaps) {
              if (r.completedTasks > 0) activeCount++;
              completedTaskCount += r.completedTasks;
            }

            return Scaffold(
              body: Container(
                decoration: const BoxDecoration(gradient: LinearGradient(colors: [Color(0xFFEFF6FF), Color(0xFFE0E7FF)])),
                child: SafeArea(
                  child: Column(
                    children: [
                      _buildHeader(currentCredits),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Welcome back, $_localDisplayName! 👋', style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                              const Text('Continue your learning journey', style: TextStyle(color: Colors.grey)),
                              const SizedBox(height: 24),
                              _buildStatCards(activeCount, completedTaskCount),
                              const SizedBox(height: 24),
                              _buildQuickActions(),
                              const SizedBox(height: 24),
                              const Text('Continue Learning', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
                              const SizedBox(height: 12),
                              if (roadmaps.isEmpty)
                                const Text("No roadmap found.")
                              else
                                ...roadmaps.map((r) => _buildProgressCard(r.title, r.totalTasks > 0 ? r.completedTasks / r.totalTasks : 0)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeader(int currentCredits) {
    return Container(
      color: Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(children: [
            const FaIcon(FontAwesomeIcons.graduationCap, color: Color(0xFF4F46E5)),
            const SizedBox(width: 12),
            Text('LearNova', style: TextStyle(color: Colors.indigo.shade600, fontSize: 20, fontWeight: FontWeight.bold)),
          ]),
          Row(children: [
            TextButton.icon(
              onPressed: () => _openCreditsModal(currentCredits),
              icon: const FaIcon(FontAwesomeIcons.coins, color: Color(0xFFEAB308)),
              label: Text(currentCredits.toString(), style: const TextStyle(color: Colors.grey)),
            ),
            IconButton(onPressed: kUseFirebase ? () async {
              final prefs = await SharedPreferences.getInstance();

              await prefs.remove('user_display_name');
              await prefs.remove('user_email');
              await prefs.remove('email_for_magic_link');

              try {
                final googleSignIn = GoogleSignIn();
                await googleSignIn.signOut();
              } catch (e) {
                debugPrint('Google Sign Out Error: $e');
              }

              FirebaseAuth.instance.signOut();

              debugPrint('Signed out');
            } : null,
                icon: const FaIcon(FontAwesomeIcons.rightFromBracket)),
          ]),
        ],
      ),
    );
  }

  Widget _buildStatCards(int active, int completed) {
    return Row(
      children: [
        Expanded(child: _buildStatCard('Active Courses', active.toString(), Colors.indigo.shade600)),
        const SizedBox(width: 12),
        Expanded(child: _buildStatCard('Completed Tasks', completed.toString(), Colors.green.shade600)),
      ],
    );
  }

  Widget _buildStatCard(String label, String value, Color color) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(color: color, fontSize: 20, fontWeight: FontWeight.bold)),
        ]),
      ),
    );
  }

  Widget _buildQuickActions() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Actions', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        _buildActionButton(
          'Start New Learning',
          'Upload materials or enter topic',
          FontAwesomeIcons.upload,
          [const Color(0xFF4F46E5), const Color(0xFF7C3AED)],
              () => Navigator.pushNamed(context, AppRoutes.start),
        ),
        const SizedBox(height: 12),
        _buildActionCard('User Guide', 'Learn how to use LearNova', FontAwesomeIcons.bookOpen, Colors.green,
                () => Navigator.pushNamed(context, AppRoutes.guide)),
      ],
    );
  }

  Widget _buildActionButton(String title, String sub, IconData icon, List<Color> colors, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16), gradient: LinearGradient(colors: colors)),
        child: Row(children: [
          CircleAvatar(backgroundColor: Colors.white.withOpacity(0.2), child: FaIcon(icon, color: Colors.white)),
          const SizedBox(width: 16),
          Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
            Text(sub, style: const TextStyle(color: Colors.white70)),
          ]),
        ]),
      ),
    );
  }

  Widget _buildActionCard(String title, String sub, IconData icon, Color color, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Card(
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            CircleAvatar(backgroundColor: color.withOpacity(0.1), child: FaIcon(icon, color: color)),
            const SizedBox(width: 16),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              Text(sub, style: const TextStyle(color: Colors.grey)),
            ]),
          ]),
        ),
      ),
    );
  }
}