import 'package:flutter/material.dart';
import 'package:scratcher/scratcher.dart';
import '../../models/position_model.dart';
import 'package:cached_network_image/cached_network_image.dart';

import 'package:confetti/confetti.dart';

class ScratchingViewScreen extends StatefulWidget {
  final PositionModel position;
  const ScratchingViewScreen({super.key, required this.position});

  @override
  State<ScratchingViewScreen> createState() => _ScratchingViewScreenState();
}

class _ScratchingViewScreenState extends State<ScratchingViewScreen> {
  bool _isFinished = false;
  late ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController = ConfettiController(duration: const Duration(seconds: 3));
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  void _onFinished() {
    setState(() {
      _isFinished = true;
    });
    _confettiController.play();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0E17),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20), onPressed: () => Navigator.pop(context)),
      ),
      body: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: const Alignment(0, -0.3),
                radius: 1.5,
                colors: [Colors.pinkAccent.withOpacity(0.1), const Color(0xFF0F0E17)],
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _isFinished ? "REVEALED!" : "SCRATCH TO REVEAL", 
                  style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold, letterSpacing: 4)
                ),
                const SizedBox(height: 10),
                Text("Category: ${widget.position.category}", style: const TextStyle(color: Colors.white54, fontSize: 14)),
                const SizedBox(height: 60),
                Center(
                  child: Container(
                    width: 300,
                    height: 300,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: _isFinished ? Colors.pinkAccent.withOpacity(0.5) : Colors.pinkAccent.withOpacity(0.3), 
                          blurRadius: 40, 
                          spreadRadius: 8
                        )
                      ],
                    ),
                    child: Container(
                      width: 300,
                      height: 300,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.pinkAccent.withOpacity(0.5), width: 4),
                      ),
                      child: ClipOval(
                        child: _isFinished 
                          ? CachedNetworkImage(
                                imageUrl: widget.position.url,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                errorWidget: (context, url, error) => const Icon(Icons.error),
                              )
                          : Scratcher(
                              brushSize: 50,
                              threshold: 40,
                              color: const Color(0xFF2E2E3E),
                              onThreshold: _onFinished,
                              child: Container(
                                width: 300,
                                height: 300,
                                color: const Color(0xFF1B1A2E),
                                child: CachedNetworkImage(
                                  imageUrl: widget.position.url,
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                                  errorWidget: (context, url, error) => const Icon(Icons.error),
                                ),
                              ),
                            ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 60),
                if (_isFinished)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton.icon(
                        icon: const Icon(Icons.refresh_rounded),
                        onPressed: () => setState(() => _isFinished = false),
                        label: const Text("RE-TAKE"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white10,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                      ),
                      const SizedBox(width: 15),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.pinkAccent,
                          padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                        ),
                        child: const Text("CLAIM REWARD", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ],
                  )
                else
                  const Text("Use your finger to scratch and reveal", style: TextStyle(color: Colors.white38)),
              ],
            ),
          ),
          
          // Confetti overlay
          ConfettiWidget(
            confettiController: _confettiController,
            blastDirectionality: BlastDirectionality.explosive,
            shouldLoop: false,
            colors: const [Colors.pinkAccent, Colors.purpleAccent, Colors.blueAccent, Colors.yellow],
            numberOfParticles: 20,
          ),
        ],
      ),
    );
  }
}
