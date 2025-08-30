import 'package:flutter/material.dart';

class HistoryTile extends StatelessWidget {
  final String text;
  const HistoryTile({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(text, style: const TextStyle(fontSize: 18)),
    );
  }
}
