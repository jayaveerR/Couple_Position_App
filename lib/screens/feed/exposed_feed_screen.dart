import 'package:flutter/material.dart';
import 'create_post_screen.dart';

class ExposedFeedScreen extends StatelessWidget {
  const ExposedFeedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "COUPLE EXPOSES",
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2),
        ),
        centerTitle: true,
        actions: [
          IconButton(icon: const Icon(Icons.notifications_none), onPressed: () {}),
        ],
      ),
      body: ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 10),
        itemCount: 5,
        itemBuilder: (context, index) {
          return const PostCard();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreatePostScreen()),
          );
        },
        backgroundColor: Colors.blueAccent,
        child: const Icon(Icons.add_a_photo, color: Colors.white),
      ),
    );
  }
}

class PostCard extends StatelessWidget {
  const PostCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.blueAccent,
              child: Icon(Icons.person, color: Colors.white),
            ),
            title: const Text("Anonymous User", style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: const Text("2 hours ago"),
            trailing: IconButton(icon: const Icon(Icons.more_vert), onPressed: () {}),
          ),
          Container(
            height: 250,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 10),
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Center(
              child: Icon(Icons.image, size: 50, color: Colors.grey),
            ),
          ),
          const Padding(
            padding: EdgeInsets.all(12),
            child: Text(
              "Spotted this amazing couple moment! #LoveInTheAir #CouplesGoal",
              style: TextStyle(fontSize: 14),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                const Icon(Icons.favorite_border, color: Colors.redAccent),
                const SizedBox(width: 5),
                const Text("124"),
                const SizedBox(width: 20),
                const Icon(Icons.chat_bubble_outline, color: Colors.blueGrey),
                const SizedBox(width: 5),
                const Text("12"),
                const Spacer(),
                const Icon(Icons.share_outlined, color: Colors.blueGrey),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
