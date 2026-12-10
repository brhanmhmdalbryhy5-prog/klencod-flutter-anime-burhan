import 'package:flutter/material.dart';

class NeonButton extends StatelessWidget {
  final String text;
  final Color color;
  final VoidCallback onTap;
  final double height;

  const NeonButton({super.key, required this.text, required this.color, required this.onTap, this.height = 90});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        height: height,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: color, width: 2),
          boxShadow: [BoxShadow(color: color.withOpacity(0.7), blurRadius: 20, spreadRadius: 2)],
        ),
        alignment: Alignment.center,
        child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, height: 1.2), textAlign: TextAlign.center),
      ),
    );
  }
}