import '../models/book.dart';
import '../models/cart_item.dart';

class CartService {
  static final List<CartItem> items = [];

  static void add(Book book) {
    final index =
    items.indexWhere((e) => e.book.title == book.title);

    if (index >= 0) {
      items[index].quantity++;
    } else {
      items.add(CartItem(book: book));
    }
  }

  static void increase(CartItem item) {
    item.quantity++;
  }

  static void decrease(CartItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    } else {
      items.remove(item);
    }
  }

  static void remove(CartItem item) {
    items.remove(item);
  }

  static int totalPrice() {
    return items.fold(
      0,
          (sum, item) => sum + item.book.price * item.quantity,
    );
  }

  static void clear() {
    items.clear();
  }

}
