import 'package:flutter/material.dart';

void main() {
  runApp(const SmartParkingMobile());
}

class SmartParkingMobile extends StatelessWidget {
  const SmartParkingMobile({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text("SmartParking Mobile - Proyecto Base"),
        ),
      ),
    );
  }
}
