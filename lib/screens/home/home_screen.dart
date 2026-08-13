import 'package:flutter/material.dart';

import '../groups/groups_screen.dart';

import '../groups/group_chat_screen.dart';
import '../profile/profile_screen.dart';
import '../chat/chat_screen.dart';
import 'package:get/get.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import '../notifications/notifications_screen.dart';

import 'ai_assistant_screen.dart';
import 'package:intl/intl.dart';

import '../groups/create_group_screen.dart';

import '../chat/new_chat_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int currentIndex = 0;

  final List<Widget> screens = const [
    _ChatsContent(),
    GroupsScreen(),
    NotificationsScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),
      body: screens[currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color(0xFF11182B),
        selectedItemColor: const Color(0xFF7C80FF),
        unselectedItemColor: Colors.white38,
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,
        onTap: (index) {
          setState(() {
            currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.chat_bubble_outline_rounded),
            activeIcon: Icon(Icons.chat_bubble_rounded),
            label: 'Chats',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.groups_outlined),
            activeIcon: Icon(Icons.groups_rounded),
            label: 'Groups',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.notifications_none_rounded),
            activeIcon: Icon(Icons.notifications_rounded),
            label: 'Alerts',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline_rounded),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}

class _ChatsContent extends StatefulWidget {
  const _ChatsContent();

  @override
  State<_ChatsContent> createState() => _ChatsContentState();
}

class _ChatsContentState extends State<_ChatsContent> {
  Map<String, dynamic>? chatData;
  bool isLoading = true;

  Future<void> loadChat() async {
    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
      return;
    }

    try {
      // Get all conversations of current user
      final memberships = await Supabase.instance.client
          .from('conversation_members')
          .select('conversation_id')
          .eq('user_id', user.id);

      if (memberships.isEmpty) {
        if (mounted) {
          setState(() {
            chatData = null;
            isLoading = false;
          });
        }
        return;
      }

      Map<String, dynamic>? latestChat;
      DateTime? latestDate;

      for (final member in memberships) {
        final conversationId = member['conversation_id'];

        // Find latest message of this conversation
        final latestMessage = await Supabase.instance.client
            .from('messages')
            .select('content, created_at, message_type')
            .eq('conversation_id', conversationId)
            .order('created_at', ascending: false)
            .limit(1)
            .maybeSingle();

        if (latestMessage == null) continue;

        final messageDate = DateTime.parse(
          latestMessage['created_at'].toString(),
        ).toLocal();

        // Keep only the newest conversation
        if (latestDate == null || messageDate.isAfter(latestDate!)) {
          latestDate = messageDate;

          // Find other user
          final otherMember = await Supabase.instance.client
              .from('conversation_members')
              .select('user_id')
              .eq('conversation_id', conversationId)
              .neq('user_id', user.id)
              .maybeSingle();

          if (otherMember == null) continue;

          final profile = await Supabase.instance.client
              .from('profiles')
              .select('full_name, email')
              .eq('id', otherMember['user_id'])
              .maybeSingle();

          String displayMessage;

          if (latestMessage['message_type'] == 'image') {
            displayMessage = '📷 Image';
          } else if (latestMessage['message_type'] == 'file') {
            displayMessage = '📎 File';
          } else {
            displayMessage =
                latestMessage['content']?.toString() ?? 'No messages yet';
          }

          latestChat = {
            'conversationId': conversationId,
            'name': profile?['full_name'] ?? 'Unknown User',
            'email': profile?['email'] ?? '',
            'message': displayMessage,
            'dateTime': messageDate,
          };
        }
      }

      if (!mounted) return;

      setState(() {
        chatData = latestChat;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('Load chat error: $e');

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  String formatChatDate(dynamic value) {
    if (value == null) return '';

    final date = value is DateTime
        ? value
        : DateTime.parse(value.toString()).toLocal();

    final now = DateTime.now();

    if (DateUtils.isSameDay(date, now)) {
      return DateFormat('hh:mm a').format(date);
    }

    final yesterday = now.subtract(const Duration(days: 1));

    if (DateUtils.isSameDay(date, yesterday)) {
      return 'Yesterday';
    }

    return DateFormat('dd MMM').format(date);
  }

  @override
  void initState() {
    super.initState();
    loadChat();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  height: 52,
                  width: 52,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5B5FEF), Color(0xFF8B5CF6)],
                    ),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: const Icon(
                    Icons.person_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                ),

                const SizedBox(width: 14),

                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Good morning 👋',
                        style: TextStyle(color: Colors.white54, fontSize: 13),
                      ),
                      SizedBox(height: 3),
                      Text(
                        'Welcome back!',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 28),

            // Search
            Container(
              height: 54,
              decoration: BoxDecoration(
                color: const Color(0xFF151B30),
                borderRadius: BorderRadius.circular(17),
                border: Border.all(color: Colors.white10),
              ),
              child: const TextField(
                style: TextStyle(color: Colors.white),
                decoration: InputDecoration(
                  hintText: 'Search people or conversations...',
                  hintStyle: TextStyle(color: Colors.white38, fontSize: 13),
                  prefixIcon: Icon(Icons.search_rounded, color: Colors.white54),
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(vertical: 16),
                ),
              ),
            ),

            const SizedBox(height: 28),

            // Quick Actions
            const Text(
              'Quick Actions',
              style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: _quickAction(
                    icon: Icons.chat_rounded,
                    title: 'New Chat',
                    onTap: () {
                      Get.to(() => const NewChatScreen());
                    },
                  ),
                ),
                const SizedBox(width: 12),

                Expanded(
                  child: _quickAction(
                    icon: Icons.group_add_rounded,
                    title: 'Create Group',
                    onTap: () {
                      Get.to(() => const CreateGroupScreen());
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // Recent conversations
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Recent Chats',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  child: const Text(
                    'See all',
                    style: TextStyle(color: Color(0xFF7C80FF)),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 4),

            if (isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(color: Color(0xFF7C80FF)),
                ),
              )
            else if (chatData == null)
              const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                  child: Text(
                    'No conversations yet',
                    style: TextStyle(color: Colors.white54, fontSize: 13),
                  ),
                ),
              )
            else
              _chatTile(
                name: chatData!['name'],
                message: chatData!['message'],

                time: formatChatDate(chatData!['dateTime']),
                online: true,
                onTap: () async {
                  await Get.to(
                    () => ChatScreen(
                      name: chatData!['name'],
                      conversationId: chatData!['conversationId'],
                    ),
                  );

                  if (mounted) {
                    setState(() {
                      isLoading = true;
                    });

                    await loadChat();
                  }
                },
              ),

            _chatTile(
              name: 'Flutter Developers',
              message: 'Ahmed: New update is ready.',
              time: 'Yesterday',
              group: true,
              onTap: () {
                Get.to(
                  () => const GroupChatScreen(groupName: 'Flutter Developers'),
                );
              },
            ),

            const SizedBox(height: 16),

            // AI Assistant
            GestureDetector(
              onTap: () {
                Get.to(() => const AIAssistantScreen());
              },
              child: Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF171B3A), Color(0xFF211B40)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF7C80FF).withOpacity(0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      height: 48,
                      width: 48,
                      decoration: BoxDecoration(
                        color: const Color(0xFF5B5FEF),
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const Icon(
                        Icons.auto_awesome_rounded,
                        color: Colors.white,
                      ),
                    ),

                    const SizedBox(width: 14),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ConnectAI Assistant',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 5),
                          Text(
                            'Get smart replies and chat summaries',
                            style: TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.arrow_forward_ios_rounded,
                      color: Colors.white54,
                      size: 16,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _quickAction({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
        decoration: BoxDecoration(
          color: const Color(0xFF11182B),
          borderRadius: BorderRadius.circular(17),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          children: [
            Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                color: const Color(0xFF5B5FEF).withOpacity(0.15),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: const Color(0xFF7C80FF), size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chatTile({
    required String name,
    required String message,
    required String time,
    int unread = 0,
    bool online = false,
    bool group = false,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: const Color(0xFF11182B),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            Stack(
              children: [
                CircleAvatar(
                  radius: 25,
                  backgroundColor: const Color(0xFF5B5FEF),
                  child: Icon(
                    group ? Icons.groups_rounded : Icons.person_rounded,
                    color: Colors.white,
                  ),
                ),

                if (online)
                  Positioned(
                    right: 0,
                    bottom: 1,
                    child: Container(
                      height: 12,
                      width: 12,
                      decoration: BoxDecoration(
                        color: const Color(0xFF22C55E),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFF11182B),
                          width: 2,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(width: 13),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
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

            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  time,
                  style: const TextStyle(color: Colors.white38, fontSize: 10),
                ),

                if (unread > 0) ...[
                  const SizedBox(height: 6),
                  Container(
                    height: 20,
                    width: 20,
                    decoration: const BoxDecoration(
                      color: Color(0xFF5B5FEF),
                      shape: BoxShape.circle,
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      '$unread',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
