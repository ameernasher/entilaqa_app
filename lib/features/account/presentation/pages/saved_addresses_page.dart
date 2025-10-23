import 'package:flutter/material.dart';

class SavedAddressesPage extends StatelessWidget {
  const SavedAddressesPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('عناويني المحفوظة'),
      ),
      body: const Center(
        child: Text('عناويني المحفوظة (سيتم بناؤها لاحقًا)'),
      ),
    );
  }
}