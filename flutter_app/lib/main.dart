import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smart_expense_tracker/app.dart';
import 'package:smart_expense_tracker/firebase_options.dart';

/// App entry point — initializes Firebase and wraps the app in ProviderScope.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Firebase before running the app
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    // ProviderScope is required for Riverpod to work
    const ProviderScope(
      child: SmartExpenseApp(),
    ),
  );
}
