import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:women_safety_app/utils/colors.dart';
import 'package:women_safety_app/utils/helpers.dart';

class ChatScreen extends StatefulWidget {
  final String peerId; // UID of the other user (parent or child)
  final String peerName;
  final String currentUserId; // UID of the currently logged-in user

  const ChatScreen({
    super.key,
    required this.peerId,
    required this.peerName,
    required this.currentUserId,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _messageController = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late String _chatId;

  @override
  void initState() {
    super.initState();
    // Create a unique chat ID regardless of who starts the chat
    List<String> ids = [widget.currentUserId, widget.peerId];
    ids.sort(); // Sort UIDs alphabetically
    _chatId = ids.join('_'); // Combine sorted UIDs
  }

  void _sendMessage() async {
    if (_messageController.text.trim().isEmpty) return;

    String messageText = _messageController.text.trim();
    _messageController.clear(); // Clear input field immediately

    try {
      await _firestore
          .collection('chats')
          .doc(_chatId)
          .collection('messages')
          .add({
        'senderId': widget.currentUserId,
        'receiverId': widget.peerId,
        'text': messageText,
        'timestamp': FieldValue.serverTimestamp(), // Use server time
      });
      // Optionally create the chat document if it doesn't exist (e.g., store participants)
      await _firestore.collection('chats').doc(_chatId).set({
        'participants': [widget.currentUserId, widget.peerId],
        'lastMessage': messageText, // Optional: Update last message info
        'lastTimestamp': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true)); // Merge to avoid overwriting existing fields
    } catch (e) {
      debugPrint("Error sending message: $e");
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Couldn't send message. Try again.")));
        // Optionally restore text? _messageController.text = messageText;
      }
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Chat with ${widget.peerName}"),
        backgroundColor: AppColors.primaryColor,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // --- Message List ---
            // --- Message List ---
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('chats')
                    .doc(_chatId)
                    .collection('messages')
                    .orderBy('timestamp', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (snapshot.hasError) {
                    return Center(child: Text('Error: ${snapshot.error}'));
                  }

                  final docs = snapshot.data?.docs;
                  if (docs == null || docs.isEmpty) {
                    return const Center(
                        child: Text('No messages yet. Say hi!'));
                  }

                  return ListView.builder(
                    reverse: true,
                    padding: const EdgeInsets.all(10.0),
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final messageData =
                          docs[index].data() as Map<String, dynamic>?;

                      if (messageData == null) {
                        return const SizedBox.shrink(); // Skip invalid message
                      }

                      final text = messageData['text'] as String? ?? '';
                      final senderId = messageData['senderId'] as String? ?? '';
                      final timestamp = messageData['timestamp'];
                      final isMe = senderId == widget.currentUserId;

                      return _buildMessageBubble(text, isMe, timestamp);
                    },
                  );
                },
              ),
            ),
            // --- Message Input ---
            _buildMessageInput(),
          ],
        ),
      ),
    );
  }

  // Widget to build individual message bubble
  Widget _buildMessageBubble(String text, bool isMe, Timestamp? timestamp) {
    // Basic time formatting (improve as needed)
    String timeString = '';
    if (timestamp != null) {
      DateTime dt = timestamp.toDate();
      timeString = '${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
    }

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.7, // max 70%
        ),
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 8.0),
          padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 14.0),
          decoration: BoxDecoration(
            color: isMe
                ? AppColors.myMsgColor.withOpacity(0.8)
                : AppColors.yourMsgColor.withOpacity(0.9),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(15),
              topRight: const Radius.circular(15),
              bottomLeft:
                  isMe ? const Radius.circular(15) : const Radius.circular(0),
              bottomRight:
                  isMe ? const Radius.circular(0) : const Radius.circular(15),
            ),
          ),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              MarkdownBody(
                data: text,
                styleSheet: MarkdownStyleSheet(
                  p: const TextStyle(color: AppColors.textColor, fontSize: 16),
                  a: const TextStyle(
                    color: Colors.red,
                    decoration: TextDecoration.underline,
                  ),
                ),
                onTapLink: (text, href, title) async {
                  if (href != null) {
                    final uri = Uri.parse(href);
                    if (await canLaunchUrl(uri)) {
                      await launchUrl(uri,
                          mode: LaunchMode.externalApplication);
                    } else {
                      showSnackBar(context, 'Could not launch $href');
                    }
                  }
                },
              ),
              if (timeString.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  timeString,
                  style:
                      const TextStyle(color: AppColors.textColor, fontSize: 10),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  // Widget for the text input field and send button
  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 10.0),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor, // Or slightly different background
        boxShadow: [
          BoxShadow(
            offset: const Offset(0, -1),
            blurRadius: 4,
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _messageController,
              textCapitalization: TextCapitalization.sentences,
              decoration: InputDecoration(
                hintText: "Type a message...",
                filled: true,
                fillColor:
                    AppColors.backgroundColor, // Use light background color
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(25.0),
                  borderSide: BorderSide.none,
                ),
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
              ),
              onSubmitted: (_) => _sendMessage(), // Send on keyboard submit
            ),
          ),
          const SizedBox(width: 8.0),
          IconButton(
            icon: const Icon(Icons.send),
            onPressed: _sendMessage,
            color: AppColors.primaryColor,
            style: IconButton.styleFrom(
                backgroundColor: AppColors.primaryColor.withOpacity(0.1),
                padding: const EdgeInsets.all(12)),
          ),
        ],
      ),
    );
  }
}
