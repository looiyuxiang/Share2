import 'package:flutter/material.dart';

/// A calm placeholder screen: one title, one line of help.
class EmptyTab extends StatelessWidget {
  const EmptyTab({
    super.key,
    required this.title,
    required this.heading,
    required this.hint,
    this.top,
  });

  final String title;
  final String heading;
  final String hint;
  final Widget? top;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            ?top,
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(heading, style: text.headlineSmall),
                    const SizedBox(height: 8),
                    Text(hint, style: text.bodyLarge),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
