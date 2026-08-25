import 'package:flutter/material.dart';
import 'services/app_service.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key});

  @override
  State<HelpSupportScreen> createState() =>
      _HelpSupportScreenState();
}

class _HelpSupportScreenState
    extends State<HelpSupportScreen> {
  final TextEditingController _msgCtrl =
  TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  // ── Get current user's ticket ─────────────────────────────
  Map<String, dynamic>? get _myTicket {
    try {
      return globalSupportTickets.firstWhere(
            (t) => t['userEmail'] == globalUserEmail,
      );
    } catch (_) {
      return null;
    }
  }

  // ── Create new ticket ─────────────────────────────────────
  void _createTicket(String firstMessage) {
    String ticketId = generateTicketId();
    Map<String, dynamic> ticket = {
      'ticketId': ticketId,
      'userEmail': globalUserEmail,
      'userName': globalUserName.isNotEmpty
          ? globalUserName
          : globalUserEmail.split('@')[0],
      'subject': 'Customer Support',
      'status': 'Open',
      'unreadAdmin': 1,
      'unreadUser': 0,
      'messages': [
        {
          'sender': 'user',
          'text': firstMessage,
          'time': currentTime(),
        }
      ],
      'createdAt': currentTime(),
    };
    globalSupportTickets.add(ticket);
    setState(() {});
    _scrollToBottom();
  }

  // ── Send message ──────────────────────────────────────────
  void _sendMessage() {
    String text = _msgCtrl.text.trim();
    if (text.isEmpty) return;
    _msgCtrl.clear();

    if (_myTicket == null) {
      _createTicket(text);
    } else {
      setState(() {
        (_myTicket!['messages'] as List).add({
          'sender': 'user',
          'text': text,
          'time': currentTime(),
        });
        _myTicket!['status'] = 'Open';
        _myTicket!['unreadAdmin'] =
            (_myTicket!['unreadAdmin'] as int) + 1;
      });
      _scrollToBottom();
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 300), () {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  // ── Mark admin messages as read ───────────────────────────
  void _markAdminMessagesRead() {
    if (_myTicket != null) {
      setState(() {
        _myTicket!['unreadUser'] = 0;
      });
    }
  }

  @override
  void initState() {
    super.initState();
    _markAdminMessagesRead();
  }

  @override
  Widget build(BuildContext context) {
    Map<String, dynamic>? ticket = _myTicket;
    List messages =
    ticket != null ? (ticket['messages'] as List) : [];

    return Scaffold(
      backgroundColor: globalDarkMode
          ? Colors.grey[900]
          : Colors.grey[100],
      appBar: AppBar(
        backgroundColor: globalDarkMode
            ? Colors.grey[850]
            : Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Icon(Icons.arrow_back,
              color: globalDarkMode
                  ? Colors.white
                  : Colors.black87),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Help & Support',
              style: TextStyle(
                color: globalDarkMode
                    ? Colors.white
                    : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 4),
                const Text('Support Team Online',
                    style: TextStyle(
                        color: Colors.grey, fontSize: 11)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [

          // Ticket info banner
          if (ticket != null)
            Container(
              color: globalDarkMode
                  ? Colors.grey[850]
                  : Colors.white,
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: ticket['status'] ==
                          'Admin Replied'
                          ? Colors.green[50]
                          : Colors.orange[50],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      ticket['ticketId'],
                      style: TextStyle(
                        color: ticket['status'] ==
                            'Admin Replied'
                            ? Colors.green
                            : Colors.orange,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: ticket['status'] ==
                          'Admin Replied'
                          ? Colors.green[50]
                          : Colors.orange[50],
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      ticket['status'],
                      style: TextStyle(
                        color: ticket['status'] ==
                            'Admin Replied'
                            ? Colors.green
                            : Colors.orange,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Chat messages
          Expanded(
            child: messages.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: Colors.orange[50],
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.support_agent,
                      color: Colors.orange,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'How can we help you?',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: globalDarkMode
                          ? Colors.white
                          : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Send a message and our team\nwill reply shortly.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Quick questions
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    alignment: WrapAlignment.center,
                    children: [
                      'Order issue',
                      'Payment problem',
                      'Delivery delay',
                      'Wrong item',
                    ].map((q) {
                      return GestureDetector(
                        onTap: () {
                          _msgCtrl.text = q;
                        },
                        child: Container(
                          padding:
                          const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 8),
                          decoration: BoxDecoration(
                            color: Colors.orange
                                .withValues(alpha: 0.1),
                            borderRadius:
                            BorderRadius.circular(20),
                            border: Border.all(
                                color: Colors.orange
                                    .withValues(
                                    alpha: 0.3)),
                          ),
                          child: Text(q,
                              style: const TextStyle(
                                  color: Colors.orange,
                                  fontSize: 13)),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ),
            )
                : ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(16),
              itemCount: messages.length,
              itemBuilder: (context, index) {
                final msg = messages[index];
                bool isUser = msg['sender'] == 'user';

                return Padding(
                  padding:
                  const EdgeInsets.only(bottom: 12),
                  child: Row(
                    mainAxisAlignment: isUser
                        ? MainAxisAlignment.end
                        : MainAxisAlignment.start,
                    crossAxisAlignment:
                    CrossAxisAlignment.end,
                    children: [
                      if (!isUser) ...[
                        CircleAvatar(
                          radius: 16,
                          backgroundColor:
                          Colors.orange[100],
                          child: const Icon(
                              Icons.support_agent,
                              color: Colors.orange,
                              size: 18),
                        ),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Column(
                          crossAxisAlignment: isUser
                              ? CrossAxisAlignment.end
                              : CrossAxisAlignment.start,
                          children: [
                            if (!isUser)
                              const Padding(
                                padding: EdgeInsets.only(
                                    bottom: 4, left: 4),
                                child: Text(
                                  'Support Team',
                                  style: TextStyle(
                                    color: Colors.grey,
                                    fontSize: 11,
                                    fontWeight:
                                    FontWeight.w600,
                                  ),
                                ),
                              ),
                            Container(
                              padding:
                              const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10),
                              decoration: BoxDecoration(
                                color: isUser
                                    ? Colors.orange
                                    : globalDarkMode
                                    ? Colors.grey[800]
                                    : Colors.white,
                                borderRadius:
                                BorderRadius.only(
                                  topLeft:
                                  const Radius.circular(
                                      16),
                                  topRight:
                                  const Radius.circular(
                                      16),
                                  bottomLeft:
                                  Radius.circular(
                                      isUser ? 16 : 4),
                                  bottomRight:
                                  Radius.circular(
                                      isUser ? 4 : 16),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black
                                        .withValues(
                                        alpha: 0.05),
                                    blurRadius: 4,
                                    offset:
                                    const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Text(
                                msg['text'],
                                style: TextStyle(
                                  color: isUser
                                      ? Colors.white
                                      : globalDarkMode
                                      ? Colors.white
                                      : Colors.black87,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              msg['time'],
                              style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 10),
                            ),
                          ],
                        ),
                      ),
                      if (isUser)
                        const SizedBox(width: 4),
                    ],
                  ),
                );
              },
            ),
          ),

          // Message input
          Container(
            color: globalDarkMode
                ? Colors.grey[850]
                : Colors.white,
            padding: const EdgeInsets.symmetric(
                horizontal: 16, vertical: 12),
            child: Row(
              children: [
                Expanded(
                  child: Container(
                    decoration: BoxDecoration(
                      color: globalDarkMode
                          ? Colors.grey[800]
                          : Colors.grey[100],
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: TextField(
                      controller: _msgCtrl,
                      style: TextStyle(
                        color: globalDarkMode
                            ? Colors.white
                            : Colors.black87,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Type your message...',
                        hintStyle:
                        TextStyle(color: Colors.grey),
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: _sendMessage,
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: const BoxDecoration(
                      color: Colors.orange,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.send,
                        color: Colors.white, size: 20),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}