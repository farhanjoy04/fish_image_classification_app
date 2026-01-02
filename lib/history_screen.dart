import 'dart:io';
import 'package:flutter/material.dart';

class HistoryScreen extends StatefulWidget {
  final List<Map<String, String>> history;

  const HistoryScreen({super.key, required this.history});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  List<Map<String, String>> get history => widget.history;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: Column(
            children: [
              _topHeader(context),
              const SizedBox(height: 14),

              Expanded(
                child: history.isEmpty
                    ? _emptyState(context)
                    : ListView.separated(
                  itemCount: history.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final reverseIndex = history.length - 1 - index;
                    final item = history[reverseIndex];

                    return _historyCard(
                      context,
                      imagePath: item['imagePath'] ?? '',
                      fishName: item['fishName'] ?? '',
                      indexNumber: reverseIndex + 1,
                      onDelete: () => _confirmDeleteSingle(context, reverseIndex),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ================= HEADER =================
  Widget _topHeader(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primary.withOpacity(0.20),
            cs.secondary.withOpacity(0.16),
          ],
        ),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: cs.primary,
            child: Icon(Icons.history_rounded, color: cs.onPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'পূর্ববর্তী শনাক্তকরণ',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  'মোট: ${history.length} টি',
                  style: TextStyle(
                    color: cs.onSurface.withOpacity(0.7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          if (history.isNotEmpty)
            IconButton(
              tooltip: 'সব মুছুন',
              icon: const Icon(Icons.delete_forever_rounded),
              color: Colors.redAccent,
              onPressed: () => _confirmClearAll(context),
            ),
        ],
      ),
    );
  }

  // ================= EMPTY =================
  Widget _emptyState(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inbox_rounded, size: 64, color: cs.primary.withOpacity(0.7)),
          const SizedBox(height: 12),
          Text(
            'এখনও কোনো ইতিহাস নেই',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'ছবি শনাক্ত করলে এখানে দেখা যাবে',
            style: TextStyle(
              color: cs.onSurface.withOpacity(0.65),
            ),
          ),
        ],
      ),
    );
  }

  // ================= CARD =================
  Widget _historyCard(
      BuildContext context, {
        required String imagePath,
        required String fishName,
        required int indexNumber,
        required VoidCallback onDelete,
      }) {
    final cs = Theme.of(context).colorScheme;

    return Container(
      decoration: BoxDecoration(
        color: cs.surface,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              bottomLeft: Radius.circular(18),
            ),
            child: Image.file(
              File(imagePath),
              width: 90,
              height: 90,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 90,
                height: 90,
                color: Colors.black12,
                child: const Icon(Icons.broken_image),
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    fishName.isEmpty ? 'অজানা মাছ' : fishName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'রেকর্ড নং: $indexNumber',
                    style: TextStyle(
                      color: cs.onSurface.withOpacity(0.65),
                    ),
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline_rounded),
            color: Colors.redAccent,
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }

  // ================= CONFIRMATIONS =================
  void _confirmDeleteSingle(BuildContext context, int index) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('মুছে ফেলবেন?'),
        content: const Text('এই রেকর্ডটি স্থায়ীভাবে মুছে যাবে।'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('না')),
          ElevatedButton(
            onPressed: () {
              setState(() => history.removeAt(index));
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('হ্যাঁ'),
          ),
        ],
      ),
    );
  }

  void _confirmClearAll(BuildContext context) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('সব ইতিহাস মুছবেন?'),
        content: const Text('সব শনাক্তকরণ ইতিহাস স্থায়ীভাবে মুছে যাবে।'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('না')),
          ElevatedButton(
            onPressed: () {
              setState(() => history.clear());
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            child: const Text('সব মুছুন'),
          ),
        ],
      ),
    );
  }
}
