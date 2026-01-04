import 'package:flutter/material.dart';
import 'pages/onboarding.dart';

void main() {
  runApp(const RentCarApp());
}

class RentCarApp extends StatelessWidget {
  const RentCarApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: OnboardingScreen  (),
      
    );
  }
}

              