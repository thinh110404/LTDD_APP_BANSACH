import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../models/cart_item.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'payment_qr_page.dart';


class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    final List<CartItem> cart = CartService.items;

    final int totalPrice = cart.fold(
      0,
          (total, item) => total + item.book.price * item.quantity,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text("🛒 Giỏ hàng"),
      ),
      body: cart.isEmpty
          ? const Center(child: Text("Giỏ hàng trống"))
          : Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: cart.length,
              itemBuilder: (context, index) {
                final item = cart[index];
                final book = item.book;

                return ListTile(
                  leading: Image.network(
                    book.image,
                    width: 50,
                    fit: BoxFit.cover,
                  ),
                  title: Text(book.title),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(book.author),
                      Row(
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              CartService.decrease(item);
                              (context as Element).markNeedsBuild();
                            },
                          ),
                          Text(item.quantity.toString()),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              CartService.increase(item);
                              (context as Element).markNeedsBuild();
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                  trailing: Text(
                    "${book.price * item.quantity} đ",
                  ),
                );

              },
            ),
          ),

          // 🔻 Tổng tiền + Thanh toán
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(color: Colors.black12, blurRadius: 6)
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Tổng: $totalPrice đ",
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                ElevatedButton(
                  onPressed: () async {
                    final paid = await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PaymentQrPage(total: totalPrice),
                      ),
                    );

                    if (paid == true) {
                      final user = FirebaseAuth.instance.currentUser;

                      await FirebaseFirestore.instance.collection('orders').add({
                        'userId': user?.uid,
                        'email': user?.email,
                        'total': totalPrice,
                        'paid': true,
                        'createdAt': Timestamp.now(),
                      });

                      CartService.clear();

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Thanh toán thành công 🎉")),
                      );

                      Navigator.pop(context);
                    }
                  },
                  child: const Text("Thanh toán"),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
