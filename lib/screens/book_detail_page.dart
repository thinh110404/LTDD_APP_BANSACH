import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/cart_service.dart';
import 'reader_page.dart';

class BookDetailPage extends StatelessWidget {
  final Book book;
  const BookDetailPage({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(book.title)),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Image.network(book.image, height: 220),
            ),
            const SizedBox(height: 20),
            Text(
              book.title,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text("Tác giả: ${book.author}"),
            const SizedBox(height: 10),
            Text(
              "${book.price} đ",
              style: const TextStyle(
                color: Colors.deepPurple,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Spacer(),

            ElevatedButton.icon(
              icon: const Icon(Icons.menu_book),
              label: const Text("Đọc sách"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ReaderPage(pdfUrl: book.pdfUrl),
                  ),
                );
              },
            ),
            const SizedBox(height: 12),

            ElevatedButton(
              onPressed: () {
                CartService.add(book);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Đã thêm vào giỏ hàng")),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
              ),
              child: const Text("🛒 Thêm vào giỏ hàng"),
            ),
          ],
        ),
      ),
    );
  }
}
