import 'package:flutter/material.dart';
import '../models/fountain.dart';

class ArrivalNotification extends StatelessWidget {
  final Fountain fountain;
  final VoidCallback onBackToFountainSheet;

  const ArrivalNotification({
    super.key,
    required this.fountain,
    required this.onBackToFountainSheet,
  });

  @override 
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: const Color.fromARGB(255, 34, 34, 34),
            borderRadius: BorderRadius.circular(30)
          ),
          padding: EdgeInsetsDirectional.symmetric(horizontal: 20, vertical: 35),
          child: Column(
            children: [
              Text("You've reached the fountain!",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 20
                ),
              ),
              SizedBox(height: 5),
              Text(fountain.name,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 15
                ),
              )
            ],
          ),
        ),
        SizedBox(
          height: 10,
        ),
        Align(
          alignment: Alignment.centerRight,
          child: SizedBox(
            height: 55,
            child: TextButton.icon(
              onPressed: onBackToFountainSheet,
              icon: const Icon(Icons.check),
              label: const Text("End navigation"),
              style: TextButton.styleFrom(
                backgroundColor: const Color.fromARGB(255, 181, 253, 183),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
          ),
        )
      ],
    );
  }
}