// lib/screens/rfid_cards/rfid_cards_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'rfid_cards_controller.dart';
import 'rfid_cards_view.dart';

class RfidCardsScreen extends StatelessWidget {
  const RfidCardsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => RfidCardsController(),
      child: Consumer<RfidCardsController>(
        builder: (context, controller, _) => RfidCardsView(controller: controller),
      ),
    );
  }
}
