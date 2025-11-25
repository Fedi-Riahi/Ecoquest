import 'package:flutter/material.dart';

class AvoidPollutionGame {
  final String instruction;
  final String background;
  final int maxDuration;
  final List<PollutionItem> pollutionItems;
  final List<CollectibleItem> collectibles;

  AvoidPollutionGame({
    required this.instruction,
    required this.background,
    required this.maxDuration,
    required this.pollutionItems,
    required this.collectibles,
  });
}

class PollutionItem {
  final String id;
  final String type;
  final IconData icon; // <-- Add this
  final String correctBin;

  PollutionItem({
    required this.id,
    required this.type,
    required this.icon,
    required this.correctBin,
  });
}

class CollectibleItem {
  final String id;
  final String type;
  final IconData icon;

  CollectibleItem({
    required this.id,
    required this.type,
    required this.icon,
  });
}
