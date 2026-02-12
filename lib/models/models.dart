class Category {
  final String title;
  final List<Topic> topics;

  Category({required this.title, required this.topics});
}

class Topic {
  final String title;
  final List<Article> articles;

  Topic({required this.title, required this.articles});
}

class Article {
  final String title;
  final String content;

  Article({required this.title, required this.content});
}

final List<Category> mockCategories = [
  Category(
    title: 'Исламын ухагдахуун',
    topics: [
      Topic(
        title: 'What is Islam?11',
        articles: [
          Article(
            title: 'What is Flutter?11',
            content:
                'Flutter is Google’s UI toolkit for building beautiful apps for any platform from a single codebase.',
          ),
        ],
      ),
      Topic(
        title: 'What is Islam?12',
        articles: [
          Article(
            title: 'What is Flutter?12t',
            content:
                'Flutter is Google’s UI toolkit for building beautiful apps for any platform from a single codebase.',
          ),
        ],
      ),
    ],
  ),
  Category(
    title: 'Ислам ба иман',
    topics: [
      Topic(
        title: 'What is Islam?',
        articles: [
          Article(
            title: 'What is Flutter?',
            content:
                'Flutter is Google’s UI toolkit for building beautiful apps for any platform from a single codebase.',
          ),
        ],
      ),
    ],
  ),
  Category(
    title: 'Ариун номнууд',
    topics: [
      Topic(
        title: 'What is Islam?',
        articles: [
          Article(
            title: 'What is Flutter?',
            content:
                'Flutter is Google’s UI toolkit for building beautiful apps for any platform from a single codebase.',
          ),
        ],
      ),
    ],
  ),
  Category(
    title: 'Ариун элч нар',
    topics: [
      Topic(
        title: 'What is Islam?',
        articles: [
          Article(
            title: 'What is Flutter?',
            content:
                'Flutter is Google’s UI toolkit for building beautiful apps for any platform from a single codebase.',
          ),
        ],
      ),
    ],
  ),
  Category(
    title: 'Бусад',
    topics: [
      Topic(
        title: 'What is Islam?',
        articles: [
          Article(
            title: 'What is Flutter?',
            content:
                'Flutter is Google’s UI toolkit for building beautiful apps for any platform from a single codebase.',
          ),
        ],
      ),
    ],
  ),
];
