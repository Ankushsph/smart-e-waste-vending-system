import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  _LeaderboardScreenState createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  List<QueryDocumentSnapshot> _users = [];
  bool _loading = true;
  int? _currentUserRank;
  double? _currentUserWeight;

  @override
  void initState() {
    super.initState();
    _fetchLeaderboard();
  }

  Future<void> _fetchLeaderboard() async {
    setState(() {
      _loading = true;
    });

    try {
      final querySnapshot = await _firestore
          .collection('users')
          .orderBy('total_weight', descending: true)
          .get();

      final userList = querySnapshot.docs;
      final currentUser = _auth.currentUser;

      int? userRank;
      double? userWeight;

      for (int i = 0; i < userList.length; i++) {
        final userDoc = userList[i];
        if (userDoc.id == currentUser?.uid) {
          userRank = i + 1; // ranks start at 1
          userWeight = (userDoc.data() as Map)['total_weight']?.toDouble() ?? 0.0;
          break;
        }
      }

      setState(() {
        _users = userList;
        _currentUserRank = userRank;
        _currentUserWeight = userWeight;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Failed to load leaderboard: $e')));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Leaderboard'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                if (_currentUserRank != null)
                  Card(
                    margin: const EdgeInsets.all(12),
                    color: Colors.lightGreen[100],
                    child: ListTile(
                      title: Text(
                        'Your Rank: $_currentUserRank',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
                      ),
                      subtitle: Text(
                          'Total Weight Disposed: ${_currentUserWeight?.toStringAsFixed(2)} kg'),
                      leading: const Icon(Icons.emoji_events, color: Colors.amber, size: 40),
                    ),
                  ),
                Expanded(
                  child: ListView.builder(
                    itemCount: _users.length,
                    itemBuilder: (context, index) {
                      final doc = _users[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final weight = (data['total_weight'] ?? 0).toDouble();
                      final isCurrentUser = doc.id == _auth.currentUser?.uid;

                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor:
                              isCurrentUser ? Colors.green : Colors.grey[300],
                          child: Text(
                            '${index + 1}',
                            style: TextStyle(
                              color: isCurrentUser ? Colors.white : Colors.black,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        title: Text(data['email'] ?? 'User'),
                        trailing:
                            Text('${weight.toStringAsFixed(2)} kg', style: const TextStyle(fontWeight: FontWeight.bold)),
                        tileColor: isCurrentUser ? Colors.green[100] : null,
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
