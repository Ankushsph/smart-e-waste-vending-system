import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'leaderboard_screen.dart';   // Import your leaderboard screen
import 'login_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  _HomeScreenState createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _codeController = TextEditingController();

  double _totalWeight = 0.0;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    _fetchTotalWeight();
  }

  Future<void> _fetchTotalWeight() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _firestore.collection('users').doc(user.uid);
    final doc = await docRef.get();

    if (doc.exists && doc.data()!.containsKey('total_weight')) {
      setState(() {
        _totalWeight = (doc.get('total_weight') as num).toDouble();
      });
    }
  }

  Future<void> _submitWeight() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final weightInput = _weightController.text.trim();
    final enteredCode = _codeController.text.trim();

    final weight = double.tryParse(weightInput);

    if (weight == null || weight <= 0) {
      _showSnack('Please enter a valid positive weight.');
      return;
    }

    if (enteredCode.isEmpty) {
      _showSnack('Please enter the vending machine code.');
      return;
    }

    setState(() {
      _loading = true;
    });

    // Replace with your actual vending machine code validation
    const List<String> validCodes = ['ABC123', 'XZY789', 'WASTE456'];

    if (!validCodes.contains(enteredCode)) {
      _showSnack('Invalid vending machine code.');
      setState(() {
        _loading = false;
      });
      return;
    }

    try {
      final userDoc = _firestore.collection('users').doc(user.uid);

      await _firestore.runTransaction((transaction) async {
        final snapshot = await transaction.get(userDoc);
        final currentWeight =
            snapshot.exists && snapshot.data()!.containsKey('total_weight')
                ? (snapshot.get('total_weight') as num).toDouble()
                : 0.0;

        final newTotal = currentWeight + weight;

        transaction.set(
          userDoc,
          {
            'total_weight': newTotal,
            'last_scanned_code': enteredCode,
            'updated_at': FieldValue.serverTimestamp(),
          },
          SetOptions(merge: true),
        );

        setState(() {
          _totalWeight = newTotal;
        });
      });

      _showSnack('Weight added successfully!');
      _weightController.clear();
      _codeController.clear();
    } catch (e) {
      _showSnack('Error updating weight: $e');
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  void _logout() async {
    await _auth.signOut();
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final userEmail = _auth.currentUser?.email ?? 'User';

    return Scaffold(
      appBar: AppBar(
        title: Text('Welcome, $userEmail'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
            onPressed: _logout,
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: _loading
            ? const Center(child: CircularProgressIndicator())
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Total Weight:',
                      style:
                          TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${_totalWeight.toStringAsFixed(2)} kg',
                      style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700]),
                    ),
                    const SizedBox(height: 32),
                    TextField(
                      controller: _weightController,
                      keyboardType:
                          const TextInputType.numberWithOptions(decimal: true),
                      decoration: const InputDecoration(
                        labelText: 'Enter New Weight (kg)',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.scale),
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: _codeController,
                      decoration: const InputDecoration(
                        labelText: 'Enter Vending Machine Code',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.qr_code),
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _submitWeight,
                        child: const Text('Submit Weight'),
                      ),
                    ),

                    const SizedBox(height: 20),

                    // ---- Leaderboard Button Added Here ----
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LeaderboardScreen()),
                        );
                      },
                      icon: const Icon(Icons.leaderboard),
                      label: const Text('View Leaderboard'),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(double.infinity, 50),
                      ),
                    ),
                  ],
                ),
              ),
      ),
    );
  }
}
