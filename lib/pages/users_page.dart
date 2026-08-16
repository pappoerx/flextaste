import 'package:flutter/material.dart';

import '../models/user.dart';

class UsersPage extends StatelessWidget {
  const UsersPage({super.key, required this.users});

  final List<User> users;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manage Users'),
        backgroundColor: const Color(0xFFFF6B35),
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, itemIndex) {
          final user = users[itemIndex];
          return ListTile(
            leading: CircleAvatar(
              backgroundColor: const Color(0xFFFFD9CB),
              child: Text(
                user.name.substring(0, 1).toUpperCase(),
                style: const TextStyle(color: Color(0xFFFF6B35)),
              ),
            ),
            title: Text(
              user.name,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            subtitle: Text('${user.email} • ${user.role}'),
          );
        },
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemCount: users.length,
      ),
    );
  }
}
