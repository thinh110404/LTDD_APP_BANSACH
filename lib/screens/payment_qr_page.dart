import 'package:flutter/material.dart';

class PaymentQrPage extends StatelessWidget {
  final int total;

  const PaymentQrPage({super.key, required this.total});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Thanh toán QR")),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text(
              "Quét mã QR để chuyển khoản",
              style: TextStyle(fontSize: 18),
            ),
            const SizedBox(height: 20),

            // 🔻 QR giả lập
            Image.asset(
              "assets/images/qr_bank.png",
              width: 250,
            ),

            const SizedBox(height: 16),
            Text("Số tiền: $total đ"),
            const SizedBox(height: 8),
            const Text("Nội dung CK: EBOOK_THANHTOAN"),

            const Spacer(),

            ElevatedButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text("Tôi đã chuyển tiền"),
            ),
          ],
        ),
      ),
    );
  }
}
