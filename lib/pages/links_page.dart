import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../models/models.dart';

class LinksPage extends StatelessWidget {
  final Category category;

  const LinksPage({super.key, required this.category});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(category.title)),
      body: ListView.builder(
        itemCount: category.topics.length,
        itemBuilder: (context, index) {
          final topic = category.topics[index];
          return ListTile(
            title: Text(topic.title),
            onTap: () {
              GoRouter.of(context).push('/details', extra: topic);
            },
          );
        },
      ),
    );
  }
}

