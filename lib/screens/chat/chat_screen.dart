import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:async';
import 'package:intl/intl.dart';

import 'package:image_picker/image_picker.dart';
import 'dart:io';

import 'package:file_picker/file_picker.dart';

import 'package:url_launcher/url_launcher.dart';

class ChatScreen extends StatefulWidget {
  final String conversationId;

  final String name;

  const ChatScreen({
    super.key,
    required this.name,
    required this.conversationId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final ScrollController scrollController = ScrollController();
  final TextEditingController messageController = TextEditingController();
  StreamSubscription? messagesSubscription;

  final ImagePicker imagePicker = ImagePicker();

  final List<Map<String, dynamic>> messages = [];

  Future<void> loadMessages() async {
    final response = await Supabase.instance.client
        .from('messages')
        .select()
        .eq('conversation_id', widget.conversationId)
        .order('created_at', ascending: true);

    if (!mounted) return;

    setState(() {
      messages.clear();

      for (final item in response) {
        messages.add({
          'id': item['id'],
          'message': item['content'],
          'messageType': item['message_type'] ?? 'text',
          'filePath': item['file_path'],
          'isMe':
              item['sender_id'] ==
              Supabase.instance.client.auth.currentUser?.id,
          'time': DateFormat(
            'hh:mm a',
          ).format(DateTime.parse(item['created_at']).toLocal()),
        });
      }
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (scrollController.hasClients) {
        scrollController.jumpTo(scrollController.position.maxScrollExtent);
      }
    });
  }

  @override
  void initState() {
    super.initState();

    loadMessages();

    messagesSubscription = Supabase.instance.client
        .from('messages')
        .stream(primaryKey: ['id'])
        .eq('conversation_id', widget.conversationId)
        .order('created_at', ascending: true)
        .listen((data) {
          if (!mounted) return;

          setState(() {
            messages.clear();

            for (final item in data) {
              messages.add({
                'id': item['id'],
                'message': item['content'],
                'messageType': item['message_type'] ?? 'text',
                'filePath': item['file_path'],
                'isMe':
                    item['sender_id'] ==
                    Supabase.instance.client.auth.currentUser?.id,
                'time': DateFormat(
                  'hh:mm a',
                ).format(DateTime.parse(item['created_at']).toLocal()),
              });
            }
          });
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (scrollController.hasClients) {
              scrollController.jumpTo(
                scrollController.position.maxScrollExtent,
              );
            }
          });
        });
  }

  Future<void> pickImage() async {
    final XFile? image = await imagePicker.pickImage(
      source: ImageSource.gallery,
    );

    if (image == null) return;

    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      Get.snackbar(
        'Error',
        'User is not logged in',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      final file = File(image.path);

      final fileName =
          'private/${user.id}/${DateTime.now().millisecondsSinceEpoch}.jpg';
      // Upload image to Supabase Storage
      await Supabase.instance.client.storage
          .from('chat-media')
          .upload(fileName, file);

      // Create signed URL for private image
      final imageUrl = await Supabase.instance.client.storage
          .from('chat-media')
          .createSignedUrl(fileName, 60 * 60);

      // Save image message with its Storage file path
      await Supabase.instance.client.from('messages').insert({
        'conversation_id': widget.conversationId,
        'sender_id': user.id,
        'content': imageUrl,
        'message_type': 'image',
        'file_path': fileName,
      });

      Get.snackbar(
        'Success',
        'Image sent successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> pickFile() async {
    final result = await FilePicker.platform.pickFiles();

    if (result == null || result.files.single.path == null) return;

    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      Get.snackbar(
        'Error',
        'User is not logged in',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      final file = File(result.files.single.path!);

      final fileName =
          'private/${user.id}/${DateTime.now().millisecondsSinceEpoch}_${result.files.single.name}';

      await Supabase.instance.client.storage
          .from('chat-media')
          .upload(fileName, file);

      final fileUrl = await Supabase.instance.client.storage
          .from('chat-media')
          .createSignedUrl(fileName, 60 * 60);

      await Supabase.instance.client.from('messages').insert({
        'conversation_id': widget.conversationId,
        'sender_id': user.id,
        'content': fileUrl,
        'message_type': 'file',
        'file_path': fileName,
      });

      Get.snackbar(
        'Success',
        'File sent successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  Future<void> sendMessage() async {
    final message = messageController.text.trim();

    if (message.isEmpty) return;

    final user = Supabase.instance.client.auth.currentUser;

    if (user == null) {
      Get.snackbar(
        'Error',
        'User is not logged in',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    try {
      // Send message
      await Supabase.instance.client.from('messages').insert({
        'conversation_id': widget.conversationId,
        'sender_id': user.id,
        'content': message,
      });

      // Find conversation members
      final members = await Supabase.instance.client
          .from('conversation_members')
          .select('user_id')
          .eq('conversation_id', widget.conversationId);

      // Find receiver
      String? receiverId;

      for (final member in members) {
        if (member['user_id'] != user.id) {
          receiverId = member['user_id'];
          break;
        }
      }

      // Create notification for receiver
      if (receiverId != null) {
        await Supabase.instance.client.from('notifications').insert({
          'user_id': receiverId,
          'title': 'New Message',
          'body': '${widget.name}: $message',
          'type': 'message',
        });
      }

      messageController.clear();

      await loadMessages();
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  //Method to delete msgs
  Future<void> deleteMessage(Map<String, dynamic> message) async {
    final messageId = message['id'];
    final messageType = message['messageType'];
    final filePath = message['filePath'];

    try {
      if ((messageType == 'image' || messageType == 'file') &&
          filePath != null &&
          filePath.toString().isNotEmpty) {
        await Supabase.instance.client.storage.from('chat-media').remove([
          filePath,
        ]);
      }

      // Delete message from database
      await Supabase.instance.client
          .from('messages')
          .delete()
          .eq('id', messageId);

      // Remove message from current chat
      if (mounted) {
        setState(() {
          messages.removeWhere((item) => item['id'] == messageId);
        });
      }

      Get.snackbar(
        'Deleted',
        'Message deleted successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar('Error', e.toString(), snackPosition: SnackPosition.BOTTOM);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1020),

      appBar: AppBar(
        backgroundColor: const Color(0xFF11182B),
        elevation: 0,
        leading: IconButton(
          onPressed: () => Get.back(),
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        ),
        title: Row(
          children: [
            const CircleAvatar(
              radius: 20,
              backgroundColor: Color(0xFF5B5FEF),
              child: Icon(Icons.person_rounded, color: Colors.white),
            ),

            const SizedBox(width: 12),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                const Text(
                  'Online',
                  style: TextStyle(color: Color(0xFF22C55E), fontSize: 11),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.videocam_outlined, color: Colors.white70),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.more_vert_rounded, color: Colors.white70),
          ),
        ],
      ),

      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final message = messages[index];

                return _messageBubble(messageData: message);
              },
            ),
          ),

          // Message input
          Container(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
            color: const Color(0xFF11182B),
            child: Row(
              children: [
                IconButton(
                  onPressed: () {
                    Get.bottomSheet(
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: const BoxDecoration(
                          color: Color(0xFF11182B),
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(24),
                          ),
                        ),
                        child: SafeArea(
                          child: Wrap(
                            spacing: 20,
                            runSpacing: 20,
                            children: [
                              _attachmentOption(
                                icon: Icons.photo_library_rounded,
                                title: 'Gallery',
                                onTap: () {
                                  Get.back();
                                  pickImage();
                                },
                              ),
                              _attachmentOption(
                                icon: Icons.camera_alt_rounded,
                                title: 'Camera',
                                onTap: () {
                                  Get.back();
                                  Get.snackbar(
                                    'Camera',
                                    'Camera feature will be connected next.',
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                },
                              ),
                              _attachmentOption(
                                icon: Icons.insert_drive_file_rounded,
                                title: 'Document',
                                onTap: () {
                                  Get.back();
                                  pickFile();
                                },
                              ),
                              _attachmentOption(
                                icon: Icons.location_on_rounded,
                                title: 'Location',
                                onTap: () {
                                  Get.back();
                                  Get.snackbar(
                                    'Location',
                                    'Location sharing will be connected next.',
                                    snackPosition: SnackPosition.BOTTOM,
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.add_circle_outline_rounded,
                    color: Colors.white54,
                  ),
                ),

                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFF151B30),
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: TextField(
                      controller: messageController,
                      style: const TextStyle(color: Colors.white),
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => sendMessage(),
                      decoration: const InputDecoration(
                        hintText: 'Type a message...',
                        hintStyle: TextStyle(
                          color: Colors.white38,
                          fontSize: 13,
                        ),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 13,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                GestureDetector(
                  onTap: sendMessage,
                  child: Container(
                    height: 46,
                    width: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFF5B5FEF),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    scrollController.dispose();
    messagesSubscription?.cancel();
    messageController.dispose();
    super.dispose();
  }

  Widget _attachmentOption({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 75,
        child: Column(
          children: [
            Container(
              height: 52,
              width: 52,
              decoration: BoxDecoration(
                color: const Color(0xFF5B5FEF).withOpacity(0.15),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(icon, color: const Color(0xFF7C80FF), size: 25),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(color: Colors.white70, fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _messageBubble({required Map<String, dynamic> messageData}) {
    final String message = messageData['message'] ?? '';
    final String messageType = messageData['messageType'] ?? 'text';
    final bool isMe = messageData['isMe'] ?? false;
    final String time = messageData['time'] ?? '';

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: isMe
            ? () {
                Get.dialog(
                  AlertDialog(
                    backgroundColor: const Color(0xFF151B30),
                    title: const Text(
                      'Delete message?',
                      style: TextStyle(color: Colors.white),
                    ),
                    content: const Text(
                      'This message will be deleted permanently.',
                      style: TextStyle(color: Colors.white70),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Get.back(),
                        child: const Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: () {
                          Get.back();
                          deleteMessage(messageData);
                        },
                        child: const Text(
                          'Delete',
                          style: TextStyle(color: Colors.redAccent),
                        ),
                      ),
                    ],
                  ),
                );
              }
            : null,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 290),
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
          decoration: BoxDecoration(
            color: isMe ? const Color(0xFF5B5FEF) : const Color(0xFF151B30),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(17),
              topRight: const Radius.circular(17),
              bottomLeft: Radius.circular(isMe ? 17 : 4),
              bottomRight: Radius.circular(isMe ? 4 : 17),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              if (messageType == 'image')
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.network(
                    message,
                    width: 240,
                    height: 240,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) {
                      return const SizedBox(
                        width: 240,
                        height: 100,
                        child: Center(
                          child: Text(
                            'Unable to load image',
                            style: TextStyle(color: Colors.white70),
                          ),
                        ),
                      );
                    },
                  ),
                )
              else if (messageType == 'file')
                GestureDetector(
                  onTap: () async {
                    final Uri url = Uri.parse(message);

                    if (await canLaunchUrl(url)) {
                      await launchUrl(
                        url,
                        mode: LaunchMode.externalApplication,
                      );
                    } else {
                      Get.snackbar(
                        'Error',
                        'Unable to open file',
                        snackPosition: SnackPosition.BOTTOM,
                      );
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.insert_drive_file_rounded,
                          color: Colors.white,
                          size: 30,
                        ),
                        const SizedBox(width: 10),
                        Flexible(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'File attachment',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 4),
                              const Text(
                                'Tap to open',
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    message,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                ),

              const SizedBox(height: 5),

              Text(
                time,
                style: const TextStyle(color: Colors.white54, fontSize: 9),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
