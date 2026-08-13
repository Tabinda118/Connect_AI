import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'group_chat_screen.dart';
import 'create_group_screen.dart';

class GroupsScreen extends StatelessWidget {
  const GroupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0B1020),
        elevation: 0,
        title: const Text(
          'Groups',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Your Groups',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          _groupTile(
            context: context,
            name: 'Flutter Developers',
            members: '24 members',
            message: 'Ahmed: New update is ready.',
            time: '10:34 AM',
          ),

          _groupTile(
            context: context,
            name: 'ConnectAI Team',
            members: '8 members',
            message: 'Sarah: Meeting at 3 PM.',
            time: 'Yesterday',
          ),

          _groupTile(
            context: context,
            name: 'Project Discussion',
            members: '12 members',
            message: 'You: I will complete the task.',
            time: 'Yesterday',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF5B5FEF),

        onPressed: () {
          Get.to(() => const CreateGroupScreen());
        },

        child: const Icon(Icons.group_add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _groupTile({
    required BuildContext context,
    required String name,
    required String members,
    required String message,
    required String time,
  }) {
    return GestureDetector(
      onTap: () {
        Get.to(() => GroupChatScreen(groupName: name));
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(0xFF11182B),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF5B5FEF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.groups_rounded,
                color: Colors.white,
                size: 27,
              ),
            ),

            const SizedBox(width: 14),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    members,
                    style: const TextStyle(
                      color: Color(0xFF7C80FF),
                      fontSize: 11,
                    ),
                  ),

                  const SizedBox(height: 5),

                  Text(
                    message,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 8),

            Text(
              time,
              style: const TextStyle(color: Colors.white38, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}
