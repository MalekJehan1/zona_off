import 'package:flutter/material.dart';

class MiniaturaEmBreveWidget extends StatelessWidget {
  final String dsEmoji;

  const MiniaturaEmBreveWidget({super.key, required this.dsEmoji});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: 0.55,
      child: Text(
        dsEmoji,
        style: const TextStyle(
          fontSize: 40.0,
        ),
      ),
    );
  }
}
