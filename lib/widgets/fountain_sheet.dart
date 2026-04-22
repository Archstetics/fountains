import 'package:flutter/material.dart';
import 'package:fountains_app/models/fountain.dart';
import 'fountain_status_modal.dart';

class FountainSheet extends StatelessWidget {
  final Fountain fountain;
  final VoidCallback onClose;
  final VoidCallback onDirections;
  final VoidCallback? onChangeLocation;
  final VoidCallback? onDelete;
  final Function(bool)? onStatusChanged;

  const FountainSheet({
    super.key,
    required this.fountain,
    required this.onClose,
    required this.onDirections,
    this.onChangeLocation,
    this.onDelete,
    this.onStatusChanged
  });

  void _showStatusModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => FountainStatusModal(
        fountain: fountain,
        onStatusChanged: onStatusChanged!,
      ),
    );
  }

  void _showDeleteConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: const Color.fromARGB(255, 34, 34, 34),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: const Text(
            "Delete Fountain",
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Text(
            "Are you sure you want to delete '${fountain.name}'? This action cannot be undone and the fountain will be permanently removed from the map.",
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
              },
              child: const Text(
                "Close",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.of(context).pop(); // Close the dialog
                if (onDelete != null) {
                  onDelete!();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text(
                "Yes, delete",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
      Container(
        height: 450,
        decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SizedBox(
          width: double.infinity,
          height: 250,
          child: Stack(
            alignment: Alignment.center,
            children: [
            ClipRRect(
              borderRadius: BorderRadius.only(
              topLeft: Radius.circular(24),
              topRight: Radius.circular(24),
              bottomLeft: Radius.circular(24),
              bottomRight: Radius.circular(24),
              ),
              child: ColorFiltered(
                colorFilter: ColorFilter.mode(
                        Colors.black.withOpacity(0.3),
                        BlendMode.multiply,
                      ),
                child: Image.asset(
                fountain.imageUrl,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
                ),
              ),
            ),
            Positioned(
                    top: 12,
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(2),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                    ),
                  ),
            Align(
              alignment: Alignment.bottomLeft,
              child: Padding(
              padding: const EdgeInsets.only(top: 70, left: 20),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                Text(
                  fountain.name,
                  style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  ),
                ),
                Row(
                  children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                    border: Border.all(
                      color: fountain.isWorking ? const Color.fromARGB(255, 181, 253, 183) : Colors.red,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                      fountain.isWorking ? Icons.check : Icons.close,
                      color: fountain.isWorking ? const Color.fromARGB(255, 181, 253, 183) : Colors.red,
                      size: 18,
                      ),
                      SizedBox(width: 6),
                      Text(
                      fountain.isWorking ? "Good" : "Faulty",
                      style: TextStyle(
                        color: fountain.isWorking ? const Color.fromARGB(255, 181, 253, 183) : Colors.red,
                        fontWeight: FontWeight.bold,
                      ),
                      ),
                    ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.settings, color: Colors.white),
                    onPressed: onStatusChanged != null ? () {
                      _showStatusModal(context); // open modal when settings is pressed
                    } : null,
                    splashColor: Colors.transparent,
                    highlightColor: Colors.transparent,
                    padding: EdgeInsets.zero,
                    constraints: BoxConstraints(),
                  ),
                  ],
                ),
                ],
              ),
              ),
            )
            ],
          ),
          ),
          Expanded(
          child: Center(
            child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton.icon(
              onPressed: onChangeLocation,
              icon: Icon(Icons.location_on, color: Colors.white),
              label: Text(
                "Change fountain location",
                style: TextStyle(color: Colors.white),
              ),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white,
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: Size(0, 0),
              ),
              ),
              TextButton.icon(
              onPressed: onDelete != null ? () {
                _showDeleteConfirmation(context); // Show the confirmation dialog
              } : null,
              icon: Icon(Icons.cancel, color: Colors.red),
              label: Text(
                "Delete fountain",
                style: TextStyle(color: Colors.red),
              ),
              style: TextButton.styleFrom(
                foregroundColor: Colors.red,
                padding: EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                minimumSize: Size(0, 0),
              ),
              ),
            ],
            ),
          ),
          ),
        ],
        ),
      ),
      Positioned(
        bottom: 160,
        child: ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color.fromARGB(255, 181, 253, 183),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: EdgeInsets.symmetric(vertical: 18, horizontal: 24),
            minimumSize: Size(300, 60),
            elevation: 6,
          ),
          icon: Icon(Icons.directions_walk, color: Color.fromARGB(255, 57, 100, 65), size: 32),
          label: Text(
            "Directions",
            style: TextStyle(
              color: const Color.fromARGB(255, 57, 100, 65),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          onPressed: onDirections,
        ),
      ),
      ],
    );
  }
}
