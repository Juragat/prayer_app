import 'package:flutter/material.dart';
import '../models/models.dart';

class DetailPage extends StatelessWidget {
  final Topic topic;

  const DetailPage({super.key, required this.topic});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(topic.title)),
      body: ListView.builder(
        itemCount: topic.articles.length,
        itemBuilder: (context, index) {
          final article = topic.articles[index];
          return ListTile(
            title: Text(article.title),
            subtitle: Text(article.content),
          );
        },
      ),
    );
  }
}
