import 'package:flutter/material.dart';

class AddFountain extends StatefulWidget {
  final VoidCallback onCancel;
  final VoidCallback onDone;
  final bool show;

  const AddFountain({
    super.key,
    required this.onCancel,
    required this.onDone,
    required this.show,
  });

  @override
  State<AddFountain> createState() => _AddFountainState();
}

class _AddFountainState extends State<AddFountain> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // crosshair
        Positioned.fill(
          child: AnimatedOpacity(
            opacity: widget.show ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeIn,
            child: Transform.translate(
              offset: const Offset(0, -75),
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 4,
                      height: 30,
                      color: const Color.fromARGB(255, 181, 253, 183),
                    ),
                    Container(
                      width: 4,
                      height: 30,
                      color: const Color.fromARGB(255, 181, 253, 183),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        Positioned.fill(
          child: AnimatedOpacity(
            opacity: widget.show ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeIn,
            child: Transform.translate(
              offset: const Offset(0, -75),
              child: Center(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 30,
                      height: 4,
                      color: const Color.fromARGB(255, 181, 253, 183),
                    ),
                    Container(
                      width: 30,
                      height: 4,
                      color: const Color.fromARGB(255, 181, 253, 183),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // Bottom controls
        Positioned(
          bottom: 50,
          left: 16,
          right: 16,
          child: AnimatedSlide(
            offset: widget.show ? Offset.zero : const Offset(0, 1),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOutCubic,
            child: AnimatedOpacity(
              opacity: widget.show ? 1.0 : 0.0,
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              child: IgnorePointer(
                ignoring: !widget.show,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(255, 34, 34, 34),
                        borderRadius: BorderRadius.circular(30),
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 25),
                      child: Row(
                        children: [
                          const Icon(Icons.swipe_sharp, color: Colors.white, size: 55),
                          const SizedBox(width: 20),
                          const Flexible(
                            child: Text(
                              "Slide through the map to place the fountain",
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(15),
                        ),
                        height: 55,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              height: double.infinity,
                              child: TextButton.icon(
                                onPressed: widget.onCancel,
                                icon: const Icon(Icons.cancel),
                                label: const Text('Cancel'),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: double.infinity,
                              child: ElevatedButton.icon(
                                onPressed: widget.onDone,
                                icon: const Icon(Icons.check),
                                label: const Text('Done'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color.fromARGB(255, 181, 253, 183),
                                  foregroundColor: Colors.black,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}