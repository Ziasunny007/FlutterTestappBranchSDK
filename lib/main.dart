import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Subscribe to platformLogs BEFORE calling init()
  // This captures all native iOS/Android logs (including early initialization) directly in the Flutter debug console.
  FlutterBranchSdk.platformLogs.listen((log) {
    debugPrint('[Branch nativePlatformLogs] $log');
  });

  // 2. Initialize with enableLogging: true & logLevel: BranchLogLevel.VERBOSE for maximum log detail
  await FlutterBranchSdk.init(
    enableLogging: true,
    logLevel: BranchLogLevel.VERBOSE,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Hello World',
      debugShowCheckedModeBanner: false,
      home: HelloWorldScreen(),
    );
  }
}

class HelloWorldScreen extends StatefulWidget {
  const HelloWorldScreen({super.key});

  @override
  State<HelloWorldScreen> createState() => _HelloWorldScreenState();
}

class _HelloWorldScreenState extends State<HelloWorldScreen> {
  StreamSubscription<Map<dynamic, dynamic>>? _streamSubscription;

  @override
  void initState() {
    super.initState();
    // Listen for Branch session / incoming deep links
    _streamSubscription = FlutterBranchSdk.listSession().listen(
      (data) {
        debugPrint('Branch Deep Link Data: $data');
      },
      onError: (error) {
        debugPrint('Branch initSession error: $error');
      },
    );
  }

  @override
  void dispose() {
    _streamSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hello World'),
        centerTitle: true,
      ),
      body: const Center(
        child: Text(
          'Hello World',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}
