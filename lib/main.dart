import 'package:flutter/material.dart';
import 'form_screen.dart'; // Kita panggil file form-nya

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Form Validasi Mahasiswa',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal), // Warna hijau teal biar seger
        useMaterial3: true,
      ),
      home: const FormScreen(),
    );
  }
}