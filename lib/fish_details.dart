import 'package:flutter/material.dart';

class FishDetailsScreen extends StatelessWidget {
  final String fishName;

  const FishDetailsScreen({super.key, required this.fishName});

  // In a real app, you would fetch this data from a database or a file
  Map<String, Map<String, String>> getFishDetails() {
    return {
      'মাগুর': {
        'history': 'মাগুর মাছের ইতিহাস...',
        'classification': 'মাগুর মাছের শ্রেণীবিন্যাস...',
        'found_in': 'মাগুর মাছ মিষ্টি পানিতে পাওয়া যায়।...',
      },
      'ইলিশ': {
        'history': 'ইলিশ মাছের ইতিহাস...',
        'classification': 'ইলিশ মাছের শ্রেণীবিন্যাস...',
        'found_in': 'ইলিশ মাছ دریا ও নদীতে পাওয়া যায়।...',
      },
      // Add more fish details here
    };
  }

  @override
  Widget build(BuildContext context) {
    final details = getFishDetails()[fishName] ??
        {
          'history': 'দুঃখিত, এই মাছের কোনো তথ্য পাওয়া যায়নি।',
          'classification': '',
          'found_in': '',
        };

    return Scaffold(
      appBar: AppBar(
        title: Text(fishName),
        backgroundColor: Colors.green,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'ইতিহাস',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(details['history']!),
            const SizedBox(height: 16),
            Text(
              'শ্রেণীবিন্যাস',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(details['classification']!),
            const SizedBox(height: 16),
            Text(
              'প্রাপ্তিস্থান',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(details['found_in']!),
          ],
        ),
      ),
    );
  }
}
