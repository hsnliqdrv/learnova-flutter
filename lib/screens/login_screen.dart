// login_screen.dart
import 'package:flutter/widget_previews.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:learnova/widgets/error_popup.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:app_links/app_links.dart';
import 'dart:async';
import 'package:learnova/constants.dart';

class LoginScreen extends StatefulWidget {
  @Preview()
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = kIsWeb ? GoogleSignIn(
    scopes: ['email', 'profile'],
    clientId: "785935739730-9751255iv8lk9c8mn56571h49iu4toqj.apps.googleusercontent.com"
  ) : GoogleSignIn(
    scopes: ['email', 'profile'],
      serverClientId: "785935739730-9751255iv8lk9c8mn56571h49iu4toqj.apps.googleusercontent.com"
  );

  // 1. Create an instance of AppLinks (app_links uses an instance, not static methods)
  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;

  @override
  void initState() {
    super.initState();

    // Initialize AppLinks
    _appLinks = AppLinks();
    if (kIsWeb) {
      _auth.setPersistence(Persistence.LOCAL);
    }
    if (kUseEmulators) {
      FirebaseAuth.instance.signInAnonymously();
    }

    // 2. Setup deep link listeners
    handleInitialLink();
    handleIncomingLinks();
  }

  @override
  void dispose() {
    _linkSubscription?.cancel();
    _emailController.dispose();
    super.dispose();
  }

  final TextEditingController _emailController = TextEditingController();
  bool _linkSent = false;

  Future<void> _showMagicLinkSentDialog(String email) async {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Row(
          children: [
            FaIcon(FontAwesomeIcons.envelopeOpenText, color: Colors.indigo),
            SizedBox(width: 12),
            Text('Check your inbox'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('We\'ve sent a secure login link to:'),
            Text(
              email,
              style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo),
            ),
            const SizedBox(height: 16),
            const Text('1. Open the email on this device.'),
            const Text('2. Tap the link to sign in automatically.'),
            const SizedBox(height: 16),

            // --- SPAM NOTICE SECTION ---
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.amber.shade200),
              ),
              child: Row(
                children: [
                  Icon(Icons.report_problem_outlined, size: 20, color: Colors.amber.shade800),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Can\'t find it? Check your spam or junk folder.',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            // ----------------------------

            const SizedBox(height: 12),
            const Divider(),
            const Text(
              'Note: If you open the link on another device, you will be asked to confirm your email address.',
              style: TextStyle(fontSize: 12, color: Colors.grey, fontStyle: FontStyle.italic),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  Future<void> _signInWithGoogle() async {
    try {
      final account = await _googleSignIn.signIn();
      if (account == null) return;

      final auth = await account.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: auth.accessToken,
        idToken: auth.idToken,
      );

      final userCred = await _auth.signInWithCredential(credential);

      if (userCred.user != null) {
        final prefs = await SharedPreferences.getInstance();
        // Save Google's display name
        await prefs.setString('user_display_name', userCred.user!.displayName ?? "User");
        await prefs.setString('user_email', userCred.user!.email ?? "");
      }
    } catch (e) {
      print('Google sign in error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Google sign‑in failed')),
        );
        ErrorPopup.show(context, message: e.toString());
      }
    }
  }

  void _resetMagicLinkState() {
    setState(() {
      _linkSent = false;
      _emailController.clear();
    });
  }

  Future<void> _sendMagicLink() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) return;

    final url;

    if (kDebugMode && kIsWeb) {
      url = 'http://localhost:50000/app/finishSignIn';
    } else {
      url = 'https://learnova-98ea7.web.app/app/finishSignIn';
    }

    final acs = ActionCodeSettings(
      url: url,
      handleCodeInApp: true,
      androidPackageName: 'com.amathing.learnova',
      androidInstallApp: true,
      androidMinimumVersion: '12',
      iOSBundleId: 'com.amathing.learnova',
    );

    try {
      await _auth.sendSignInLinkToEmail(
        email: email,
        actionCodeSettings: acs,
      );
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('email_for_magic_link', email);

      setState(() {
        _linkSent = true;
      });
      if (mounted) {
        _showMagicLinkSentDialog(email);
      }
    } catch (e) {
      print('Send magic link error: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sending link failed')),
        );
      }
    }
  }

  // 3. UPDATED: Handle links (Cold Start) using AppLinks instance
  Future<void> handleInitialLink() async {
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        completeMagicLinkSignIn(initialUri.toString());
      }
    } catch (e) {
      if (kDebugMode) {
        print('Failed to get initial uri: $e');
      }
    }
  }

  // 4. UPDATED: Handle links (Background/Resume) using AppLinks stream
  void handleIncomingLinks() {
    // app_links provides a stream of Uris directly
    _linkSubscription = _appLinks.uriLinkStream.listen((Uri? uri) {
      if (uri != null) {
        completeMagicLinkSignIn(uri.toString());
      }
    }, onError: (Object err) {
      if (kDebugMode) {
        print('Error receiving deep link: $err');
      }
    });
  }

  // Helper to show a dialog if the email is missing from SharedPreferences
  Future<String?> _showEmailConfirmDialog() async {
    String? enteredEmail;
    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Confirm your email'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('You opened this link on a different device. Please confirm your email to continue.'),
            const SizedBox(height: 16),
            TextField(
              onChanged: (value) => enteredEmail = value,
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Email'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Submit'),
          ),
        ],
      ),
    );
    return enteredEmail;
  }

  Future<void> completeMagicLinkSignIn(String link) async {
    if (_auth.currentUser != null) return;

    try {
      if (!_auth.isSignInWithEmailLink(link)) return;

      final prefs = await SharedPreferences.getInstance();

      // 2. CHECK THE BLACKLIST (A list of used links)
      List<String> consumedLinks = prefs.getStringList('consumed_magic_links') ?? [];
      if (consumedLinks.contains(link)) {
        debugPrint("Link already in blacklist. Ignoring.");
        return;
      }

      // 3 & 4. EMAIL LOGIC
      String? email = prefs.getString('email_for_magic_link');
      email ??= await _showEmailConfirmDialog();
      if (email == null || email.isEmpty) return;

      // 5. SIGN IN
      final userCred = await _auth.signInWithEmailLink(email: email, emailLink: link);

      if (userCred.user != null) {
        // 6. ADD TO BLACKLIST
        consumedLinks.add(link);
        await prefs.setStringList('consumed_magic_links', consumedLinks);

        // Save user data...
        await prefs.setString('user_display_name', userCred.user!.displayName ?? email.split('@')[0]);
        await prefs.remove('email_for_magic_link');

        debugPrint('Login Success');
      }
    } catch (e) {
      debugPrint('Error: $e');
    }
  }

  @override
  @Preview()
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Column(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade600,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Center(
                        child: FaIcon(
                          FontAwesomeIcons.graduationCap,
                          color: Colors.white,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'LearNova',
                      style: TextStyle(
                        color: Colors.indigo.shade600,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Welcome back! Sign in to continue learning',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
                Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                  elevation: 8,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 24, vertical: 32),
                    child: Column(
                      children: [
                        TextField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Your email (for magic link)',
                            border: OutlineInputBorder(),
                          ),
                          keyboardType: TextInputType.emailAddress,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _linkSent ? null : _sendMagicLink,
                            icon: const FaIcon(FontAwesomeIcons.envelope),
                            label: Text(_linkSent
                                ? 'Link sent! Check your email'
                                : 'Send Magic Link'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        const Divider(height: 20),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton.icon(
                            onPressed: _signInWithGoogle,
                            icon: const FaIcon(FontAwesomeIcons.google),
                            label: const Text('Sign in with Google'),
                            style: ElevatedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                          ),
                        ),
                        if (_linkSent) ...[
                          TextButton(
                            onPressed: _resetMagicLinkState,
                            child: const Text('Entered wrong email? Change it'),
                          ),
                        ]
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}