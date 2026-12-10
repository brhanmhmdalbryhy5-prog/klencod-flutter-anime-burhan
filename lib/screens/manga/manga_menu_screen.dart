import 'package:flutter/material.dart';
class MangaMenuScreen extends StatelessWidget {
  const MangaMenuScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('مكتبة المانجا')), body: const Center(child: Text('شاشة المانجا', style: TextStyle(color: Colors.white))));
}