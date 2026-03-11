import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:learnova/routes.dart';

class GlobalErrorScreen extends StatelessWidget {
  final FlutterErrorDetails details;

  const GlobalErrorScreen({super.key, required this.details});

  @override
  Widget build(BuildContext context) {
    return MaterialApp( // Use a new MaterialApp to ensure it has its own theme and navigator
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        backgroundColor: const Color(0xFFEFF6FF), // Matching your LearNova theme
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.warning_amber_rounded, size: 80, color: Colors.indigo),
                const SizedBox(height: 24),
                const Text(
                  "Oops! Something went wrong",
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Text(
                  "The application encountered an unexpected error.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey.shade700),
                ),
                const SizedBox(height: 24),

                // THE HOME BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo.shade600,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: () {
                      // This force-restarts the navigation stack to the AuthGate
                      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (route) => false);
                    },
                    child: const Text("Back to Home", style: TextStyle(color: Colors.white, fontSize: 16)),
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