import 'dart:io';
import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

class ChapterReaderScreen extends StatelessWidget {
  final String mangaName;
  final String chapter;
  const ChapterReaderScreen({super.key, required this.mangaName, required this.chapter});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: Text('$mangaName - فصل $chapter', style: const TextStyle(color: Colors.white)), backgroundColor: Colors.black),
      body: FutureBuilder<Directory>(
        future: _getDir(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator(color: Colors.cyanAccent));
          
          final files = snapshot.data!.listSync().whereType<File>().where((f) => f.path.endsWith('.jpg')).toList();
          files.sort((a, b) => a.path.compareTo(b.path));

          if (files.isEmpty) return const Center(child: Text('لا توجد صفحات في هذا الفصل', style: TextStyle(color: Colors.white)));

          return ListView.builder(
            itemCount: files.length,
            itemBuilder: (context, index) {
              return Image.file(files[index], fit: BoxFit.contain);
            },
          );
        },
      ),
    );
  }

  Future<Directory> _getDir() async {
    final dir = await getApplicationDocumentsDirectory();
    return Directory('${dir.path}/MangaApp/$mangaName/Chapter_$chapter');
  }
}