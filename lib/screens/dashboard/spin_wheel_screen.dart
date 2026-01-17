import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_fortune_wheel/flutter_fortune_wheel.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/position_model.dart';

class SpinWheelScreen extends StatefulWidget {
  const SpinWheelScreen({super.key});

  @override
  State<SpinWheelScreen> createState() => _SpinWheelScreenState();
}

class _SpinWheelScreenState extends State<SpinWheelScreen> {
  StreamController<int> selected = StreamController<int>.broadcast();
  int _lastResultIndex = 0;
  bool _isSpinning = false;
  List<PositionModel> _wheelPositions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchRandomPositions();
  }

  Future<void> _fetchRandomPositions() async {
    try {
      final querySnapshot = await FirebaseFirestore.instance
          .collection('positions')
          .where('is_active', isEqualTo: true)
          .limit(50) // Fetch a pool of 50
          .get();

      final List<PositionModel> allPositions = querySnapshot.docs
          .map((doc) => PositionModel.fromFirestore(doc.data(), doc.id))
          .toList();

      if (allPositions.isNotEmpty) {
        allPositions.shuffle();
        setState(() {
          _wheelPositions = allPositions.take(8).toList(); // Take 8 for the wheel
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error fetching positions for wheel: $e");
      setState(() => _isLoading = false);
    }
  }

  @override
  void dispose() {
    selected.close();
    super.dispose();
  }

  void _showResult(int index) {
    if (_wheelPositions.isEmpty) return;
    final position = _wheelPositions[index];

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1B1A2E),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.auto_awesome_rounded, color: Colors.pinkAccent, size: 50),
            const SizedBox(height: 20),
            const Text("FATE HAS DECIDED!", style: TextStyle(color: Colors.white54, letterSpacing: 1)),
            const SizedBox(height: 10),
            Text(
              position.category.toUpperCase(),
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.pinkAccent, width: 4),
                boxShadow: [
                  BoxShadow(color: Colors.pinkAccent.withOpacity(0.4), blurRadius: 20, spreadRadius: 5),
                ],
              ),
              child: ClipOval(
                child: CachedNetworkImage(
                  imageUrl: position.url,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => const Center(child: CircularProgressIndicator()),
                  errorWidget: (context, url, error) => const Icon(Icons.favorite, size: 80, color: Colors.pinkAccent),
                ),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.pinkAccent,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
              ),
              child: const Text("DO IT NOW!", style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0C1D),
      appBar: AppBar(
        title: const Text("Naughty Spin", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoading 
        ? const Center(child: CircularProgressIndicator(color: Colors.pinkAccent))
        : Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                top: 50,
                right: -50,
                child: Container(
                  width: 300,
                  height: 300,
                  decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.pinkAccent.withOpacity(0.1)),
                ),
              ),
              
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "TAP CENTER TO SPIN",
                    style: TextStyle(color: Colors.white54, letterSpacing: 2, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 50),
                  GestureDetector(
                    onTap: _isSpinning ? null : () {
                      setState(() {
                        _isSpinning = true;
                        _lastResultIndex = Fortune.randomInt(0, _wheelPositions.length);
                        selected.add(_lastResultIndex);
                      });
                    },
                    child: SizedBox(
                      height: 450,
                      width: 450,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          FortuneWheel(
                            selected: selected.stream,
                            animateFirst: false,
                            indicators: const [
                              FortuneIndicator(
                                alignment: Alignment.topCenter,
                                child: TriangleIndicator(color: Colors.pinkAccent),
                              ),
                            ],
                            items: [
                              for (var pos in _wheelPositions)
                                FortuneItem(
                                  child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Container(
                                      width: 45,
                                      height: 45,
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: Colors.white10,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white24, width: 1),
                                      ),
                                      child: ClipOval(
                                        child: CachedNetworkImage(
                                          imageUrl: pos.url,
                                          fit: BoxFit.cover,
                                          errorWidget: (context, url, error) => const Icon(Icons.star, color: Colors.white24, size: 20),
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 5),
                                    Text(
                                      pos.category.length > 10 ? "${pos.category.substring(0, 8)}.." : pos.category,
                                      style: const TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: Colors.white70),
                                    ),
                                  ],
                                ),
                                  style: FortuneItemStyle(
                                    color: _wheelPositions.indexOf(pos) % 2 == 0 
                                        ? const Color(0xFF2E2E3E)
                                        : const Color(0xFF1B1A2E),
                                    borderColor: Colors.pinkAccent.withOpacity(0.3),
                                    borderWidth: 1,
                                  ),
                                ),
                            ],
                            onAnimationEnd: () {
                              setState(() => _isSpinning = false);
                              _showResult(_lastResultIndex);
                            },
                          ),
                          
                          Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.pinkAccent,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 4),
                              boxShadow: [
                                BoxShadow(color: Colors.pinkAccent.withOpacity(0.5), blurRadius: 20, spreadRadius: 5),
                              ],
                            ),
                            child: const Icon(Icons.touch_app, color: Colors.white, size: 40),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 50),
                  const Text(
                    "Let fate decide your intimate moment",
                    style: TextStyle(color: Colors.white38),
                  ),
                ],
              ),
            ],
          ),
    );
  }
}
