import 'package:flutter/material.dart';

class SummaryCard extends StatelessWidget {
  final String title;
  final double value;

  const SummaryCard(this.title, this.value, {super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(title),
        trailing: Text(
          "₺${value.toStringAsFixed(2)}",
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}
