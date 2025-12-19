class Book {
  final int id;
  final String title;
  final String author;
  final String description;
  final String category;
  final int pages;
  final double rating;
  final String coverColor; // Màu sắc cho bìa sách tượng trưng

  Book({
    required this.id,
    required this.title,
    required this.author,
    required this.description,
    required this.category,
    required this.pages,
    required this.rating,
    required this.coverColor,
  });
}

