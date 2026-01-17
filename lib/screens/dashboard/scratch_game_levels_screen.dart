import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/position_model.dart';
import 'scratching_view_screen.dart';
import 'package:cached_network_image/cached_network_image.dart';

class ScratchGameLevelsScreen extends StatefulWidget {
  const ScratchGameLevelsScreen({super.key});

  @override
  State<ScratchGameLevelsScreen> createState() => _ScratchGameLevelsScreenState();
}

class _ScratchGameLevelsScreenState extends State<ScratchGameLevelsScreen> {
  int points = 0;
  Map<String, String> finishedImages = {};

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F0E17),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text("Levels", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: Chip(
              backgroundColor: const Color(0xFF2E2E3E),
              avatar: const Icon(Icons.stars_rounded, color: Colors.orangeAccent, size: 20),
              label: Text(
                "$points PTS",
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          )
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: FirebaseFirestore.instance.collection('positions').where('is_active', isEqualTo: true).snapshots(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: Colors.pinkAccent));
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error: ${snapshot.error}", style: const TextStyle(color: Colors.white)));
          }

          final List<PositionModel> positions = snapshot.data!.docs.map((doc) {
            return PositionModel.fromFirestore(doc.data() as Map<String, dynamic>, doc.id);
          }).toList();

          return SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              children: [
                _buildLevelSection(
                  "LEVEL 1", 
                  "Romantic Beginnings", 
                  Colors.blueAccent,
                  positions: positions,
                  isLocked: false,
                ),
                const SizedBox(height: 30),
                _buildLevelSection(
                  "LEVEL 2", 
                  "Exploring Desires", 
                  Colors.purpleAccent,
                  positions: [], // Locked for now
                  isLocked: true,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildLevelSection(String title, String subtitle, Color color, {required List<PositionModel> positions, required bool isLocked}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: Row(
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
              const SizedBox(width: 10),
              Text(subtitle, style: const TextStyle(color: Colors.white38, fontSize: 14)),
              const Spacer(),
              if (isLocked) const Icon(Icons.lock_rounded, color: Colors.white24, size: 20),
            ],
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 120,
          child: ListView.builder(
            padding: const EdgeInsets.only(left: 20),
            scrollDirection: Axis.horizontal,
            itemCount: isLocked ? 5 : positions.length,
            itemBuilder: (context, index) {
              if (isLocked) return _buildCircleItem(null, false, index + 1);
              return _buildCircleItem(positions[index], true, index + 1);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCircleItem(PositionModel? position, bool isUnlocked, int number) {
    bool isFinished = finishedImages.containsKey(number.toString());
    String? finishedUrl = finishedImages[number.toString()];
    
    return GestureDetector(
      onTap: isUnlocked && position != null
          ? () async {
              final result = await Navigator.push(
                context, 
                MaterialPageRoute(builder: (context) => ScratchingViewScreen(position: position))
              );
              if (result == true) {
                setState(() {
                  points += 1;
                  finishedImages[number.toString()] = position.url;
                });
              }
            }
          : () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text("Complete Level 1 to unlock more!")),
              );
            },
      child: Container(
        width: 80,
        height: 80,
        margin: const EdgeInsets.only(right: 15),
        decoration: BoxDecoration(
          color: isUnlocked ? Colors.white.withOpacity(0.05) : Colors.white.withOpacity(0.02),
          shape: BoxShape.circle,
          border: Border.all(
            color: isFinished 
                ? Colors.greenAccent 
                : (isUnlocked ? Colors.pinkAccent.withOpacity(0.5) : Colors.white12), 
            width: 2
          ),
          image: isFinished && finishedUrl != null
              ? DecorationImage(
                  image: CachedNetworkImageProvider(finishedUrl),
                  fit: BoxFit.cover,
                )
              : null,
        ),
        child: ClipOval(
          child: Container(
            color: isFinished ? Colors.black45 : Colors.transparent,
            child: Center(
              child: isUnlocked 
                ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "$number", 
                        style: TextStyle(
                          color: Colors.white, 
                          fontWeight: FontWeight.bold, 
                          fontSize: 20,
                          shadows: isFinished ? [const Shadow(blurRadius: 5, color: Colors.black)] : null
                        )
                      ),
                      if (isFinished) 
                        const Text(
                          "OPEN", 
                          style: TextStyle(color: Colors.greenAccent, fontSize: 8, fontWeight: FontWeight.bold)
                        ),
                    ],
                  )
                : const Icon(Icons.lock_rounded, size: 18, color: Colors.white24),
            ),
          ),
        ),
      ),
    );
  }
}
