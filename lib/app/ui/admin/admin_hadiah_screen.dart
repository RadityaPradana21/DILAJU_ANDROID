import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../controller.dart';

class AdminHadiahScreen extends StatelessWidget {
  const AdminHadiahScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final app = InheritedController.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manajemen Hadiah'),
        backgroundColor: const Color(0xFF14AFE8),
        actions: [
          IconButton(
            onPressed: () => _seedDummyRewards(context),
            icon: const Icon(Icons.dataset),
            tooltip: 'Generate Dummy Data',
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: app.rewardsStream(),
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          
          if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.card_giftcard_outlined, size: 64, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'Belum ada hadiah',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Tap tombol + untuk menambah hadiah',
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
                final reward = docs[i];
                final data = reward.data();
                return RewardCard(
                  reward: reward,
                  data: data,
                  onEdit: () => _rewardDialog(
                    context,
                    rewardId: reward.id,
                    name: (data['name'] as String?) ?? '',
                    description: (data['description'] as String?) ?? '',
                    points: (data['points'] as num?)?.toInt() ?? 0,
                    stock: (data['stock'] as num?)?.toInt() ?? 0,
                    imageUrl: (data['imageUrl'] as String?) ?? '',
                  ),
                  onDelete: () => _deleteReward(context, reward.id, (data['name'] as String?) ?? 'Hadiah'),
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _rewardDialog(context),
        backgroundColor: const Color(0xFF14AFE8),
        icon: const Icon(Icons.add),
        label: const Text('Tambah Hadiah'),
      ),
    );
  }

  Future<void> _deleteReward(BuildContext context, String rewardId, String rewardName) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Hadiah'),
        content: Text('Apakah Anda yakin ingin menghapus hadiah "$rewardName"?'),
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
        await app.deleteReward(rewardId);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Hadiah berhasil dihapus')),
          );
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Gagal menghapus hadiah: $e')),
          );
        }
      }
    }
  }

  Future<void> _seedDummyRewards(BuildContext context) async {
    final app = InheritedController.of(context);
    try {
      await app.seedDummyRewards();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Dummy hadiah berhasil dibuat')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat dummy hadiah: $e')),
        );
      }
    }
  }

  Future<void> _rewardDialog(
    BuildContext context, {
    String? rewardId,
    String name = '',
    String description = '',
    int points = 0,
    int stock = 0,
    String imageUrl = '',
  }) async {
    final app = InheritedController.of(context);
    final nameCtrl = TextEditingController(text: name);
    final descriptionCtrl = TextEditingController(text: description);
    final pointsCtrl = TextEditingController(text: '$points');
    final stockCtrl = TextEditingController(text: '$stock');
    final imageUrlCtrl = TextEditingController(text: imageUrl);
    
    await showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(rewardId == null ? 'Tambah Hadiah' : 'Edit Hadiah'),
        content: SizedBox(
          width: 400,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Nama Hadiah',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionCtrl,
                decoration: const InputDecoration(
                  labelText: 'Deskripsi',
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: pointsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Poin',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stockCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stok',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: imageUrlCtrl,
                decoration: const InputDecoration(
                  labelText: 'URL Gambar (opsional)',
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
              final name = nameCtrl.text.trim();
              final points = int.tryParse(pointsCtrl.text) ?? 0;
              final stock = int.tryParse(stockCtrl.text) ?? 0;
              
              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nama hadiah harus diisi')),
                );
                return;
              }
              
              if (points <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Poin harus lebih dari 0')),
                );
                return;
              }
              
              if (stock < 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Stok tidak boleh negatif')),
                );
                return;
              }
              
              await app.upsertReward(
                rewardId: rewardId,
                name: name,
                points: points,
                stock: stock,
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

class RewardCard extends StatelessWidget {
  final QueryDocumentSnapshot<Map<String, dynamic>> reward;
  final Map<String, dynamic> data;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const RewardCard({
    super.key,
    required this.reward,
    required this.data,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final name = (data['name'] as String?) ?? 'Hadiah';
    final description = (data['description'] as String?) ?? '';
    final points = (data['points'] as num?)?.toInt() ?? 0;
    final stock = (data['stock'] as num?)?.toInt() ?? 0;
    final imageUrl = (data['imageUrl'] as String?) ?? '';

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
                // Reward Image
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFF14AFE8).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    image: imageUrl.isNotEmpty
                        ? DecorationImage(
                            image: NetworkImage(imageUrl),
                            fit: BoxFit.cover,
                            onError: (exception, stackTrace) => const Icon(
                              Icons.card_giftcard,
                              size: 30,
                              color: Color(0xFF14AFE8),
                            ),
                          )
                        : null,
                  ),
                  child: imageUrl.isEmpty
                      ? const Icon(
                          Icons.card_giftcard,
                          size: 30,
                          color: Color(0xFF14AFE8),
                        )
                      : null,
                ),
                const SizedBox(width: 16),
                // Reward Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          description,
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.amber.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: Colors.amber.withOpacity(0.3)),
                            ),
                            child: Text(
                              '$points poin',
                              style: const TextStyle(
                                color: Colors.amber,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: stock > 0 ? Colors.green.withOpacity(0.1) : Colors.red.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: stock > 0 ? Colors.green.withOpacity(0.3) : Colors.red.withOpacity(0.3),
                              ),
                            ),
                            child: Text(
                              'Stok: $stock',
                              style: TextStyle(
                                color: stock > 0 ? Colors.green : Colors.red,
                                fontWeight: FontWeight.w600,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Action Buttons
                PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'edit') {
                      onEdit();
                    } else if (value == 'delete') {
                      onDelete();
                    }
                  },
                  itemBuilder: (_) => [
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

