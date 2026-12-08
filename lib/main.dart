import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notice 101',
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const Notice101(title: 'Notice 101'),
    );
  }
}

class Notice101 extends StatefulWidget {
  const Notice101({super.key, required this.title});
  final String title;

  @override
  State<Notice101> createState() => _Notice101State();
}

class _Notice101State extends State<Notice101> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Text('Notice 101'),
      ),
    );
  }
}
