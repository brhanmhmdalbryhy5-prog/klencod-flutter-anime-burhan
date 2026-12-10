import 'package:flutter/material.dart';
class RatingsScreen extends StatelessWidget {
  const RatingsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('تقييمات الحلقات')), body: const Center(child: Text('شاشة التقييمات', style: TextStyle(color: Colors.white))));
}