import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:my_fish/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    // Define a custom text theme with bold fonts
    final textTheme = Theme.of(context).textTheme.apply(
          bodyColor: Colors.black87,
          displayColor: Colors.black87,
          fontFamily: GoogleFonts.notoSansBengali().fontFamily,
        ).copyWith(
          titleLarge: const TextStyle(fontWeight: FontWeight.bold),
          titleMedium: const TextStyle(fontWeight: FontWeight.bold),
          titleSmall: const TextStyle(fontWeight: FontWeight.bold),
          bodyLarge: const TextStyle(fontWeight: FontWeight.bold),
          bodyMedium: const TextStyle(fontWeight: FontWeight.bold),
          bodySmall: const TextStyle(fontWeight: FontWeight.bold),
          labelLarge: const TextStyle(fontWeight: FontWeight.bold),
        );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'মাছ সনাক্তকরণ',
      theme: ThemeData(
        // Use a modern color scheme
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.green.shade600,
          primary: Colors.green.shade600,
          secondary: Colors.red.shade400,
          brightness: Brightness.light,
        ),
        textTheme: textTheme,
        useMaterial3: true,
      ),
      home: const LoginScreen(),
    );
  }
}
