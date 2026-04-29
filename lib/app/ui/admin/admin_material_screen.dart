import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../controller.dart';

class AdminMaterialScreen extends StatelessWidget {
  const AdminMaterialScreen({super.key, required this.moduleId, required this.moduleTitle});

  final String moduleId;
  final String moduleTitle;

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(moduleTitle)),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showMaterialDialog(context),
        child: const Icon(Icons.add),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.materialsStream(moduleId),
        builder: (_, snapshot) {
          if (!snapshot.hasData) return const Center(child: CircularProgressIndicator());
          final docs = snapshot.data!.docs;
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: docs.length,
            itemBuilder: (_, i) {
              final material = docs[i];
              final data = material.data();
              return Card(
                child: ListTile(
                  title: Text((data['title'] as String?) ?? 'Materi'),
                  subtitle: Text((data['quizQuestion'] as String?) ?? '-'),
                  trailing: Wrap(
                    spacing: 8,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit),
                        onPressed: () => _showMaterialDialog(
                          context,
                          materialId: material.id,
                          title: (data['title'] as String?) ?? '',
                          content: (data['content'] as String?) ?? '',
                          quizQuestion: (data['quizQuestion'] as String?) ?? '',
                          options: List<String>.from((data['quizOptions'] as List?) ?? const <String>['', '', '', '']),
                          correctIndex: (data['quizCorrectIndex'] as int?) ?? 0,
                          order: (data['order'] as int?) ?? i,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => app.deleteMaterial(moduleId: moduleId, materialId: material.id),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  Future<void> _showMaterialDialog(
    BuildContext context, {
    String? materialId,
    String title = '',
    String content = '',
    String quizQuestion = '',
    List<String>? options,
    int correctIndex = 0,
    int order = 0,
  }) async {
    final app = InheritedController.of(context);
    final titleCtrl = TextEditingController(text: title);
    final contentCtrl = TextEditingController(text: content);
    final questionCtrl = TextEditingController(text: quizQuestion);
    final optionCtrls = List.generate(
      4,
      (i) => TextEditingController(text: options != null && i < options.length ? options[i] : ''),
    );
    int selectedCorrect = correctIndex;
    final orderCtrl = TextEditingController(text: '$order');

    await showDialog<void>(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text(materialId == null ? 'Tambah Materi + Quiz' : 'Edit Materi + Quiz'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(controller: titleCtrl, decoration: const InputDecoration(hintText: 'Judul Materi')),
                const SizedBox(height: 8),
                TextField(
                  controller: contentCtrl,
                  minLines: 2,
                  maxLines: 4,
                  decoration: const InputDecoration(hintText: 'Isi Materi'),
                ),
                const SizedBox(height: 8),
                TextField(controller: questionCtrl, decoration: const InputDecoration(hintText: 'Pertanyaan Quiz')),
                const SizedBox(height: 8),
                for (var i = 0; i < 4; i++) ...[
                  TextField(controller: optionCtrls[i], decoration: InputDecoration(hintText: 'Opsi ${i + 1}')),
                  const SizedBox(height: 8),
                ],
                DropdownButtonFormField<int>(
                  initialValue: selectedCorrect,
                  decoration: const InputDecoration(hintText: 'Jawaban benar'),
                  items: const [
                    DropdownMenuItem(value: 0, child: Text('Opsi 1')),
                    DropdownMenuItem(value: 1, child: Text('Opsi 2')),
                    DropdownMenuItem(value: 2, child: Text('Opsi 3')),
                    DropdownMenuItem(value: 3, child: Text('Opsi 4')),
                  ],
                  onChanged: (v) => setState(() => selectedCorrect = v ?? 0),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: orderCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(hintText: 'Urutan'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Batal')),
            FilledButton(
              onPressed: () async {
                await app.upsertMaterial(
                  moduleId: moduleId,
                  materialId: materialId,
                  title: titleCtrl.text.trim(),
                  content: contentCtrl.text.trim(),
                  quizQuestion: questionCtrl.text.trim(),
                  options: optionCtrls.map((c) => c.text.trim()).toList(),
                  correctIndex: selectedCorrect,
                  order: int.tryParse(orderCtrl.text) ?? 0,
                );
                if (context.mounted) Navigator.pop(context);
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}

