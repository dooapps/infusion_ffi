import 'package:flutter/material.dart';
import 'package:infusion_ffi/infusion_ffi.dart'; // Ensure this export exists or import specific file

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _status = 'Idle';

  @override
  void initState() {
    super.initState();
    _initInfusion();
  }

  Future<void> _initInfusion() async {
    // Example usage
    final mnemonic = await InfusionFFI.mnemonicGenerate(wordCount: 12);
    setState(() {
      _status = 'Generated: $mnemonic';
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(
          title: const Text('Infusion FFI Example'),
        ),
        body: Center(
          child: Text('Status: $_status'),
        ),
      ),
    );
  }
}
