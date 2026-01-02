import 'package:flutter/material.dart';

class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('গোপনীয়তা নীতি'),
        backgroundColor: Colors.green,
      ),
      body: const SingleChildScrollView(
        padding: EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'গোপনীয়তা নীতি',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 16),
            Text(
              'এই অ্যাপ্লিকেশনটি আপনার গোপনীয়তাকে সম্মান করে। আমরা আপনার কাছ থেকে কোনো ব্যক্তিগত তথ্য সংগ্রহ করি না। যখন আপনি কোনো ছবি তোলেন বা গ্যালারি থেকে কোনো ছবি বেছে নেন, তখন সেই ছবিটি শুধুমাত্র আপনার ডিভাইসে মাছ শনাক্ত করার জন্য ব্যবহার করা হয়। আমরা আপনার ছবি বা অন্য কোনো তথ্য আমাদের সার্ভারে পাঠাই না বা সংরক্ষণ করি না।',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            Text(
              'তৃতীয় পক্ষের পরিষেবা',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'এই অ্যাপ্লিকেশনে ব্যবহৃত কিছু তৃতীয় পক্ষের লাইব্রেরি, যেমন গুগল প্লে সার্ভিসেস, তাদের নিজস্ব গোপনীয়তা নীতি থাকতে পারে। আমরা আপনাকে তাদের নীতিগুলি পর্যালোচনা করার পরামর্শ দিচ্ছি।',
              style: TextStyle(fontSize: 16),
            ),
            SizedBox(height: 16),
            Text(
              'এই নীতিতে পরিবর্তন',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              'ভবিষ্যতে আমাদের গোপনীয়তা নীতিতে কোনো পরিবর্তন আনা হলে, আমরা আপনাকে এই পৃষ্ঠায় একটি নতুন সংস্করণ পোস্ট করে জানাব।',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
