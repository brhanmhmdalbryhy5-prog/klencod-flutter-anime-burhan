import 'package:flutter/material.dart';
class ServicesMenuScreen extends StatelessWidget {
  const ServicesMenuScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('الخدمات')), body: const Center(child: Text('شاشة الخدمات', style: TextStyle(color: Colors.white))));
}