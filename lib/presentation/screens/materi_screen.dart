import 'package:flutter/material.dart';

class MateriScreen extends StatelessWidget {
  const MateriScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final materi = [
      "Rambu Lalu Lintas",
      "Marka Jalan",
      "Aturan Berkendara"
    ];

    return Scaffold(
      appBar: AppBar(title: const Text("Materi")),
      body: ListView.builder(
        itemCount: materi.length,
        itemBuilder: (context, index) {
          return ListTile(
            title: Text(materi[index]),
            trailing: const Icon(Icons.arrow_forward),
          );
        },
      ),
    );
  }
}