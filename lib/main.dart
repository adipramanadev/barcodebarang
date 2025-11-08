import 'package:barcodebarang/barandPage.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'qr_code',
      theme: ThemeData(
        primarySwatch: Colors.red,
      ),
      home:  BarangPage(),
    );
  }
}