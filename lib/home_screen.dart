import 'dart:io';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:http/http.dart' as http;
import 'package:my_fish/history_screen.dart';
import 'package:my_fish/contact_screen.dart';
import 'package:my_fish/privacy_policy_screen.dart';
import 'package:my_fish/fish_details.dart';
import 'package:flutter/foundation.dart'; // Import for kIsWeb

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;
  final List<Map<String, String>> _history = [];
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      DetectionPage(
        onDetection: (imagePath, fishName) {
          setState(() {
            _history.add({'imagePath': imagePath, 'fishName': fishName});
          });
        },
      ),
      HistoryScreen(history: _history),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('মাছ সনাক্তকরণ'),
        centerTitle: true,
        backgroundColor: cs.primary,
        foregroundColor: cs.onPrimary,
        elevation: 0,
      ),
      drawer: _buildAppDrawer(context),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: cs.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 18,
              offset: const Offset(0, -8),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          selectedItemColor: cs.primary,
          unselectedItemColor: cs.onSurface.withOpacity(0.55),
          backgroundColor: Colors.transparent,
          elevation: 0,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.camera_alt_rounded),
              label: 'শনাক্ত করুন',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.history_rounded),
              label: 'পূর্ববর্তী',
            ),
          ],
        ),
      ),
    );
  }

  Drawer _buildAppDrawer(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            margin: EdgeInsets.zero,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [cs.primary, cs.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Align(
              alignment: Alignment.bottomLeft,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'মেনু',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      color: cs.onPrimary,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'আপনার প্রয়োজনীয় অপশন বেছে নিন',
                    style: TextStyle(
                      color: cs.onPrimary.withOpacity(0.9),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.email_rounded),
            title: const Text('যোগাযোগ করুন'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ContactScreen()),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.privacy_tip_rounded),
            title: const Text('গোপনীয়তা নীতি'),
            onTap: () {
              Navigator.pop(context);
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const PrivacyPolicyScreen()),
              );
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Modified by ফারহান ইবতেশাম জয় ২০২৬',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------
// Detection Page (HTTP Implementation)
// ------------------------
class DetectionPage extends StatefulWidget {
  final Function(String imagePath, String fishName) onDetection;
  const DetectionPage({super.key, required this.onDetection});

  @override
  State<DetectionPage> createState() => _DetectionPageState();
}

class _DetectionPageState extends State<DetectionPage> with SingleTickerProviderStateMixin {
  // Removed MethodChannel

  String? _imagePath;
  Uint8List? _imageBytes; // Used for Web/HTTP upload

  final ImagePicker picker = ImagePicker();

  String? _prediction;
  double? _confidence;

  final FlutterTts flutterTts = FlutterTts();
  bool _isProcessing = false;

  late final AnimationController _animationController;
  late final Animation<Alignment> _topAlignmentAnimation;
  late final Animation<Alignment> _bottomAlignmentAnimation;

  // Use a reliable IP for local network/emulator host machine
  final String _serverUrl = (kIsWeb || Platform.isIOS) 
      ? 'http://localhost:8000/predict_fish' 
      : 'http://10.0.2.2:8000/predict_fish'; 

  @override
  void initState() {
    super.initState();
    initTts();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 5),
    );

    _topAlignmentAnimation = Tween<Alignment>(
      begin: Alignment.topLeft,
      end: Alignment.topRight,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));

    _bottomAlignmentAnimation = Tween<Alignment>(
      begin: Alignment.bottomLeft,
      end: Alignment.bottomRight,
    ).animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));

    _animationController.repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> initTts() async {
    await flutterTts.setLanguage("bn-BD");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setVolume(1.0);
    await flutterTts.setPitch(1.0);
  }

  Future<void> runInference(String path, Uint8List bytes) async {
    if (_isProcessing) return;

    setState(() {
      _isProcessing = true;
      _prediction = 'শনাক্ত করা হচ্ছে...';
      _confidence = null;
    });

    try {
      final request = http.MultipartRequest('POST', Uri.parse(_serverUrl));
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytes,
          filename: 'fish.jpg',
        ),
      );

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode != 200) {
        throw Exception('Server returned status code: ${response.statusCode} with body: ${response.body}');
      }

      final data = jsonDecode(response.body);

      final String label = (data['label'] ?? '').toString();
      final double confidence = (data['confidence'] as num? ?? 0.0).toDouble();

      setState(() {
        _prediction = label.isEmpty ? "ফলাফল পাওয়া যায়নি" : label;
        _confidence = confidence;
        _isProcessing = false;
      });

      if (label.isNotEmpty) {
        widget.onDetection(path, label);
      }

      await speakResult(_prediction);
    } catch (e) {
      setState(() {
        _prediction = "সার্ভার সংযোগে সমস্যা হচ্ছে।";
        _confidence = null;
        _isProcessing = false;
      });
      await speakResult(_prediction);
    }
  }

  Future<void> speakResult(String? result) async {
    if (result == null) return;

    if (result == "আমরা এখনও এটি নিয়ে কাজ করছি" || result == "ফলাফল পাওয়া যায়নি" || result == "সার্ভার সংযোগে সমস্যা হচ্ছে।") {
      await flutterTts.speak(result);
      return;
    }

    final details = FishDetailsScreen(fishName: result).getFishDetails()[result];

    String toSpeak = "শনাক্ত করা মাছটি হলো $result।";
    if (details != null) {
      toSpeak += " ${details['history']} ${details['classification']} ${details['found_in']}";
    }
    await flutterTts.speak(toSpeak);
  }

  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source, imageQuality: 85);

    setState(() {
      _prediction = null;
      _confidence = null;
    });

    if (pickedFile != null) {
      // Logic for File/Web compatibility
      _imageBytes = await pickedFile.readAsBytes();
      _imagePath = pickedFile.name; // Name for web, path for mobile
      setState(() {});
      await runInference(_imagePath!, _imageBytes!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                cs.primary.withOpacity(0.25),
                cs.secondary.withOpacity(0.25),
              ],
              begin: _topAlignmentAnimation.value,
              end: _bottomAlignmentAnimation.value,
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    _headerCard(context),
                    const SizedBox(height: 14),

                    if (_imagePath != null) ...[
                      _imagePreviewCard(context, _imageBytes!),
                      const SizedBox(height: 14),
                    ],

                    if (_isProcessing) ...[
                      _processingCard(context),
                      const SizedBox(height: 14),
                    ],

                    if (_prediction != null && !_isProcessing) ...[
                      _resultCard(context),
                      const SizedBox(height: 16),
                    ],

                    if (_imagePath == null && !_isProcessing) ...[
                      _gradientActionButton(
                        context: context,
                        icon: Icons.photo_library_rounded,
                        label: 'গ্যালারি থেকে ছবি আপলোড করুন',
                        onPressed: () => _getImage(ImageSource.gallery),
                      ),
                      const SizedBox(height: 14),
                      _gradientActionButton(
                        context: context,
                        icon: Icons.camera_alt_rounded,
                        label: 'ক্যামেরা দিয়ে ছবি তুলুন',
                        onPressed: () => _getImage(ImageSource.camera),
                      ),
                      const SizedBox(height: 18),
                      Text(
                        'ছবি নির্বাচন করার সাথে সাথে শনাক্তকরণ শুরু হবে',
                        style: TextStyle(
                          color: cs.onSurface.withOpacity(0.65),
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],

                    if (_imagePath != null && !_isProcessing) ...[
                      _smallRowButtons(context),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _headerCard(BuildContext context) {
    // ... (Code remains the same)
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: cs.surface.withOpacity(0.9),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: [cs.primary, cs.secondary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Icon(Icons.set_meal_rounded, color: cs.onPrimary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'মাছ শনাক্তকরণ',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'ছবি তুলে বা গ্যালারি থেকে দিন',
                  style: TextStyle(
                    color: cs.onSurface.withOpacity(0.7),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePreviewCard(BuildContext context, Uint8List imageBytes) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: cs.surface.withOpacity(0.95),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(18),
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Image.memory(imageBytes, fit: BoxFit.cover),
        ),
      ),
    );
  }

  Widget _processingCard(BuildContext context) {
    // ... (Code remains the same)
    final cs = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        color: cs.surface.withOpacity(0.92),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(
            height: 26,
            width: 26,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'শনাক্ত করা হচ্ছে... একটু অপেক্ষা করুন',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _resultCard(BuildContext context) {
    // ... (Code remains the same)
    final cs = Theme.of(context).colorScheme;

    final conf = _confidence ?? 0.0;
    final confPct = (conf * 100).clamp(0, 100).toStringAsFixed(1);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            cs.primary.withOpacity(0.18),
            cs.secondary.withOpacity(0.14),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: cs.primary.withOpacity(0.25)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.verified_rounded, color: cs.primary, size: 24),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _prediction ?? '',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Text(
                'নিশ্চয়তা: $confPct%',
                style: TextStyle(
                  color: cs.onSurface.withOpacity(0.75),
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: conf.clamp(0, 1),
              minHeight: 10,
              backgroundColor: Colors.black.withOpacity(0.08),
            ),
          ),
        ],
      ),
    );
  }

  Widget _smallRowButtons(BuildContext context) {
    // ... (Code remains the same)
    final cs = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              setState(() {
                _imagePath = null;
                _imageBytes = null;
                _prediction = null;
                _confidence = null;
              });
            },
            icon: const Icon(Icons.restart_alt_rounded),
            label: const Text('আবার দিন'),
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              side: BorderSide(color: cs.primary.withOpacity(0.35)),
              foregroundColor: cs.primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              speakResult(_prediction);
            },
            icon: const Icon(Icons.volume_up_rounded),
            label: const Text('শুনুন'),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              backgroundColor: cs.primary,
              foregroundColor: cs.onPrimary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
          ),
        ),
      ],
    );
  }

  Widget _gradientActionButton({
    required BuildContext context,
    required VoidCallback onPressed,
    required String label,
    required IconData icon,
  }) {
    // ... (Code remains the same)
    final cs = Theme.of(context).colorScheme;

    return SizedBox(
      width: double.infinity,
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onPressed,
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            gradient: LinearGradient(
              colors: [cs.primary, cs.secondary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.14),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 44,
                width: 44,
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.white.withOpacity(0.18)),
                ),
                child: Icon(icon, color: cs.onPrimary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    color: cs.onPrimary,
                    fontWeight: FontWeight.w900,
                    fontSize: 16.5,
                  ),
                ),
              ),
              Icon(Icons.arrow_forward_rounded, color: cs.onPrimary.withOpacity(0.95)),
            ],
          ),
        ),
      ),
    );
  }
}
