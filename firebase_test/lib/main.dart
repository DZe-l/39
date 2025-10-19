import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Firebase Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const FirebaseDemo(),
    );
  }
}

class FirebaseDemo extends StatefulWidget {
  const FirebaseDemo({super.key});

  @override
  State<FirebaseDemo> createState() => _FirebaseDemoState();
}

class _FirebaseDemoState extends State<FirebaseDemo> {
  final DatabaseReference _ref = FirebaseDatabase.instance.ref().child('users');

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  Map<String, dynamic>? _selectedUser;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Firebase Demo'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: _createUser,
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _updateUser,
          ),
          IconButton(
            icon: const Icon(Icons.delete),
            onPressed: _deleteUser,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            TextField(
              controller: _emailController,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: StreamBuilder(
                stream: _ref.onValue,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasData && snapshot.data!.snapshot.value != null) {
                    final Map data =
                        (snapshot.data!).snapshot.value as Map;
                    final users = data.entries.map((e) {
                      return {'uid': e.key, ...Map<String, dynamic>.from(e.value)};
                    }).toList();

                    return ListView.builder(
                      itemCount: users.length,
                      itemBuilder: (context, index) {
                        final user = users[index];
                        return ListTile(
                          title: Text(user['name'] ?? ''),
                          subtitle: Text(user['email'] ?? ''),
                          selected: _selectedUser?['uid'] == user['uid'],
                          onTap: () {
                            setState(() {
                              _selectedUser = user;
                              _nameController.text = user['name'] ?? '';
                              _emailController.text = user['email'] ?? '';
                            });
                          },
                        );
                      },
                    );
                  } else {
                    return const Center(child: Text('No users yet.'));
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _createUser() {
    final name = _nameController.text.trim();
    final email = _emailController.text.trim();

    if (name.isEmpty || email.isEmpty) return;

    final uid = _ref.push().key;
    _ref.child(uid!).set({'name': name, 'email': email});

    _nameController.clear();
    _emailController.clear();
  }

  void _updateUser() {
    if (_selectedUser == null) return;
    final uid = _selectedUser!['uid'];
    _ref.child(uid).update({
      'name': _nameController.text.trim(),
      'email': _emailController.text.trim(),
    });

    _nameController.clear();
    _emailController.clear();
    setState(() => _selectedUser = null);
  }

  void _deleteUser() {
    if (_selectedUser == null) return;
    _ref.child(_selectedUser!['uid']).remove();

    _nameController.clear();
    _emailController.clear();
    setState(() => _selectedUser = null);
  }
}