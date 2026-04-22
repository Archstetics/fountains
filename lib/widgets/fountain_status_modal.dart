import 'package:flutter/material.dart';
import '../models/fountain.dart';

class FountainStatusModal extends StatelessWidget {
  final Fountain fountain;
  final Function(bool) onStatusChanged;

  const FountainStatusModal({
    super.key,
    required this.fountain,
    required this.onStatusChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: const BoxDecoration(
        color: Color.fromARGB(255, 34, 34, 34),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Good option
          ListTile(
            title: const Text(
              "Good",
              style: TextStyle(color: Color.fromARGB(255, 181, 253, 183), fontSize: 18, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            onTap: () {
              onStatusChanged(true);
              Navigator.pop(context);
            },
          ),

          // Faulty option
          ListTile(
            title: const Text(
              "Faulty",
              style: TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            onTap: () {
              onStatusChanged(false);
              Navigator.pop(context);
            },
          ),
          
          // Cancel option
          ListTile(
            title: const Text(
              "Cancel",
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
            onTap: () => Navigator.pop(context),
          ),

          const SizedBox(height: 10)
        ],
      ),
    );
  }
}