import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../controller.dart';
import 'admin_material_screen.dart';

class AdminEdukasiScreen extends StatelessWidget {
  const AdminEdukasiScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Edukasi'),
        backgroundColor: const Color(0xFF14AFE8),
        actions: [
          IconButton(
            onPressed: () => _seedAllData(context),
            icon: const Icon(Icons.dataset),
            tooltip: 'Generate All Dummy Data',
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.modulesStream(),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.school_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada modul pembelajaran',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Tap tombol + untuk menambah modul',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }
          
          final docs = snapshot.data!.docs;
          return RefreshIndicator(
            onRefresh: () async {
              // Refresh data
            },
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: docs.length,
              itemBuilder: (_, i) {
                final module = docs[i];
                final data = module.data();
                return ModuleCard(
                  module: module,
                  data: data,
                  onManageMaterials: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => AdminMaterialScreen(
                        moduleId: module.id,
                        moduleTitle: (data['title'] as String?) ?? 'Modul',
                      ),
                    ),
                  ),
                  onEdit: () => _showModuleDialog(
                    context,
                    moduleId: module.id,
                    title: (data['title'] as String?) ?? '',
                    subtitle: (data['subtitle'] as String?) ?? '',
                    order: (data['order'] as int?) ?? i,
                  ),
                  onDelete: () => _deleteModule(context, module.id, (data['title'] as String?) ?? 'Modul'),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showModuleDialog(context),
        backgroundColor: const Color(0xFF14AFE8),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Modul'),
      ),
    );
  }

  Future<void> _deleteModule(BuildContext context, String moduleId, String moduleTitle) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Modul'),
        content: Text('Apakah Anda yakin ingin menghapus modul "$moduleTitle"?\n\nSemua materi dan quiz di dalamnya juga akan dihapus.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    
    if (confirmed == true && context.mounted) {
      final app = InheritedController.of(context);
      try {
        await app.deleteModule(moduleId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Modul berhasil dihapus')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus modul: $e')),
          );
        }
      }
    }
  }

  Future<void> _seedAllData(BuildContext context) async {
    final app = InheritedController.of(context);
    try {
      await app.seedAllDummyData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Semua dummy data berhasil dibuat')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat dummy data: $e')),
        );
      }
    }
  }

  Future<void> _showModuleDialog(
    BuildContext context, {
    String? moduleId,
    String title = '',
    String subtitle = '',
    int order = 0,
  }) async {
    final app = InheritedController.of(context);
    final titleCtrl = TextEditingController(text: title);
    final subCtrl = TextEditingController(text: subtitle);
    final orderCtrl = TextEditingController(text: '$order');
    
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(moduleId == null ? 'Tambah Modul' : 'Edit Modul'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Judul Modul',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: subCtrl,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi Singkat',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: orderCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Urutan',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () async {
              final title = titleCtrl.text.trim();
              final order = int.tryParse(orderCtrl.text) ?? 0;
              
              if (title.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Judul modul harus diisi')),
                );
                return;
              }
              
              if (order < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Urutan tidak boleh negatif')),
                );
                return;
              }
              
              await app.upsertModule(
                moduleId: moduleId,
                title: title,
                subtitle: subCtrl.text.trim(),
                order: order,
              );
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }
}

class ModuleCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> module;
  final Map<String, dynamic> data;
  final VoidCallback onManageMaterials;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const ModuleCard({
    super.key,
    required this.module,
    required this.data,
    required this.onManageMaterials,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final title = (data['title'] as String?) ?? 'Modul';
    final subtitle = (data['subtitle'] as String?) ?? '';
    final order = (data['order'] as int?) ?? 0;

    return Card(
      elevation: 4,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                // Module Icon
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF14AFE8).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.school,
                    size: 30,
                    color: Color(0xFF14AFE8),
                  ),
                ),
                const SizedBox(width: 16),
                // Module Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.blue.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: Colors.blue.withOpacity(0.3)),
                            ),
                            child: Text(
                              '#$order',
                              style: const TextStyle(
                                color: Colors.blue,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (subtitle.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
                // Action Buttons
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'materials') {
                      onManageMaterials();
                    } else if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (_) => [
                    const PopupMenuItem(
                      value: 'materials',
                      child: Row(
                        children: [
                          Icon(Icons.list_alt, size: 16),
                          SizedBox(width: 8),
                          Text('Kelola Materi'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'edit',
                      child: Row(
                        children: [
                          Icon(Icons.edit_outlined, size: 16),
                          SizedBox(width: 8),
                          Text('Edit'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 16, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Hapus', style: TextStyle(color: Colors.red)),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

