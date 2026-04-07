import 'package:flutter/material.dart';
import '../../config/palette.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Хабарламалар')),
      body: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.notifications_none, size: 64, color: Palette.grey2),
            SizedBox(height: 16),
            Text('Хабарлама жоқ',
                style: TextStyle(color: Palette.textSecondary)),
          ],
        ),
      ),
    );
  }
}
