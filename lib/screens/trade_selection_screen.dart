import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/sticker.dart';

class TradeSelectionScreen extends ConsumerStatefulWidget {
  const TradeSelectionScreen({super.key});

  @override
  ConsumerState<TradeSelectionScreen> createState() => _TradeSelectionScreenState();
}

class _TradeSelectionScreenState extends ConsumerState<TradeSelectionScreen> {
  final List<Sticker> _giving = [];
  final List<Sticker> _receiving = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Trade')),
      body: Column(
        children: [
          Expanded(
            child: _Section(
              title: 'Giving',
              stickers: _giving,
              onAdd: () => _showPicker(isGiving: true),
            ),
          ),
          const Divider(),
          Expanded(
            child: _Section(
              title: 'Receiving',
              stickers: _receiving,
              onAdd: () => _showPicker(isGiving: false),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton(
              onPressed: (_giving.isNotEmpty && _receiving.isNotEmpty) ? _initiateTrade : null,
              child: const Text('Review Trade'),
            ),
          ),
        ],
      ),
    );
  }

  void _showPicker({required bool isGiving}) {
    // Show a dialog with the sticker list to pick from
    // For "Giving", filter by duplicates. For "Receiving", filter by missing.
  }

  void _initiateTrade() {
    // Navigate to Review Screen
  }
}

class _Section extends StatelessWidget {
  final String title;
  final List<Sticker> stickers;
  final VoidCallback onAdd;

  const _Section({required this.title, required this.stickers, required this.onAdd});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ListTile(
          title: Text(title, style: Theme.of(context).textTheme.titleMedium),
          trailing: IconButton(icon: const Icon(Icons.add), onPressed: onAdd),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: stickers.length,
            itemBuilder: (context, index) => ListTile(
              title: Text(stickers[index].number),
              subtitle: Text(stickers[index].playerName),
            ),
          ),
        ),
      ],
    );
  }
}
