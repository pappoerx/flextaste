import 'package:flutter/material.dart';

import '../models/user.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key, required this.user});

  final User user;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Your Profile'),
        backgroundColor: const Color(0xFFFF6B35),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const CircleAvatar(
              radius: 38,
              backgroundColor: Color(0xFFFFD9CB),
              child: Icon(
                Icons.person_rounded,
                color: Color(0xFFFF6B35),
                size: 40,
              ),
            ),
            const SizedBox(height: 18),
            Text('Name', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              user.name,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Text('Email', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              user.email,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            Text('Role', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            Text(
              user.role.toUpperCase(),
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 24),
            const Text(
              'Manage your account and explore the kitchens that match your taste.',
              style: TextStyle(
                fontSize: 14,
                color: Color(0xFF5A5E57),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
