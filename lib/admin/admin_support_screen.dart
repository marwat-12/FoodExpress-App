import 'package:flutter/material.dart';
import '../services/app_service.dart';

class AdminSupportScreen extends StatefulWidget {
  const AdminSupportScreen({super.key});

  @override
  State<AdminSupportScreen> createState() =>
      _AdminSupportScreenState();
}

class _AdminSupportScreenState
    extends State<AdminSupportScreen> {
  Map<String, dynamic>? _openTicket;
  final TextEditingController _replyCtrl =
  TextEditingController();
  final ScrollController _scrollCtrl = ScrollController();

  void _openTicketChat(Map<String, dynamic> ticket) {
    setState(() {
      _openTicket = ticket;
      ticket['unreadAdmin'] = 0; // mark as read
    });
    _scrollToBottom();
  }

  void _sendReply() {
    String text = _replyCtrl.text.trim();
    if (text.isEmpty || _openTicket == null) return;
    _replyCtrl.clear();

    setState(() {
      (_openTicket!['messages'] as List).add({
        'sender': 'admin',
        'text': text,
        'time': currentTime(),
      });
      _openTicket!['status'] = 'Admin Replied';
      _openTicket!['unreadUser'] =
          (_openTicket!['unreadUser'] as int) + 1;
    });

    _scrollToBottom();
  }

  void _closeTicket() {
    setState(() {
      _openTicket!['status'] = 'Resolved';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Ticket marked as resolved'),
        backgroundColor: Colors.green,
      ),
    );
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

  Color _statusColor(String status) {
    switch (status) {
      case 'Open': return Colors.orange;
      case 'Admin Replied': return Colors.green;
      case 'Resolved': return Colors.grey;
      default: return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: GestureDetector(
          onTap: () {
            if (_openTicket != null) {
              setState(() => _openTicket = null);
            } else {
              Navigator.pop(context);
            }
          },
          child: const Icon(Icons.arrow_back,
              color: Colors.black87),
        ),
        title: Text(
          _openTicket == null
              ? 'Support Tickets'
              : '${_openTicket!['userName']} — ${_openTicket!['ticketId']}',
          style: const TextStyle(
            color: Colors.black87,
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        actions: [
          if (_openTicket != null &&
              _openTicket!['status'] != 'Resolved')
            TextButton(
              onPressed: _closeTicket,
              child: const Text('Resolve',
                  style: TextStyle(
                      color: Colors.green,
                      fontWeight: FontWeight.w600)),
            ),
        ],
      ),
      body: _openTicket == null
          ? _buildTicketList()
          : _buildChat(),
    );
  }

  Widget _buildTicketList() {
    int totalUnread = globalSupportTickets.fold(
        0,
            (sum, t) =>
        sum + (t['unreadAdmin'] as int));

    return Column(
      children: [
        // Stats
        Container(
          color: Colors.white,
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              _miniStat('Total',
                  '${globalSupportTickets.length}',
                  Colors.blue),
              _miniStat(
                  'Open',
                  '${globalSupportTickets.where((t) => t['status'] == 'Open').length}',
                  Colors.orange),
              _miniStat(
                  'Replied',
                  '${globalSupportTickets.where((t) => t['status'] == 'Admin Replied').length}',
                  Colors.green),
              _miniStat('Unread', '$totalUnread',
                  Colors.red),
            ],
          ),
        ),

        Expanded(
          child: globalSupportTickets.isEmpty
              ? Center(
            child: Column(
              mainAxisAlignment:
              MainAxisAlignment.center,
              children: [
                const Icon(Icons.support_agent,
                    size: 80, color: Colors.grey),
                const SizedBox(height: 16),
                const Text(
                  'No Support Tickets',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'When users contact support,\ntickets will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.grey[500],
                      fontSize: 13),
                ),
              ],
            ),
          )
              : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: globalSupportTickets.length,
            itemBuilder: (context, index) {
              // Show newest first
              final ticket = globalSupportTickets[
              globalSupportTickets.length -
                  1 -
                  index];
              List messages =
              ticket['messages'] as List;
              String lastMsg = messages.isNotEmpty
                  ? messages.last['text']
                  : 'No messages';
              int unread =
              ticket['unreadAdmin'] as int;

              return GestureDetector(
                onTap: () => _openTicketChat(ticket),
                child: Container(
                  margin: const EdgeInsets.only(
                      bottom: 10),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius:
                    BorderRadius.circular(16),
                    border: unread > 0
                        ? Border.all(
                        color: Colors.orange
                            .withValues(alpha: 0.4),
                        width: 1.5)
                        : null,
                  ),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 22,
                        backgroundColor:
                        Colors.orange[100],
                        child: Text(
                          (ticket['userName'] as String)
                              .isNotEmpty
                              ? (ticket['userName']
                          as String)[0]
                              .toUpperCase()
                              : '?',
                          style: const TextStyle(
                            color: Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                              MainAxisAlignment
                                  .spaceBetween,
                              children: [
                                Text(
                                  ticket['userName'],
                                  style: const TextStyle(
                                    fontWeight:
                                    FontWeight.bold,
                                    fontSize: 14,
                                    color:
                                    Colors.black87,
                                  ),
                                ),
                                Text(
                                  ticket['createdAt'],
                                  style: const TextStyle(
                                      color: Colors.grey,
                                      fontSize: 11),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              ticket['userEmail'],
                              style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 11),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              lastMsg,
                              style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13),
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.end,
                        children: [
                          Container(
                            padding:
                            const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3),
                            decoration: BoxDecoration(
                              color: _statusColor(
                                  ticket['status'])
                                  .withValues(alpha: 0.1),
                              borderRadius:
                              BorderRadius.circular(
                                  6),
                            ),
                            child: Text(
                              ticket['status'],
                              style: TextStyle(
                                color: _statusColor(
                                    ticket['status']),
                                fontSize: 10,
                                fontWeight:
                                FontWeight.w600,
                              ),
                            ),
                          ),
                          if (unread > 0) ...[
                            const SizedBox(height: 6),
                            Container(
                              width: 22,
                              height: 22,
                              decoration: const BoxDecoration(
                                color: Colors.orange,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: Text(
                                  '$unread',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 11,
                                    fontWeight:
                                    FontWeight.bold,
                                  ),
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
            },
          ),
        ),
      ],
    );
  }

  Widget _buildChat() {
    List messages = _openTicket!['messages'] as List;

    return Column(
      children: [
        // User info banner
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 10),
          child: Row(
            children: [
              CircleAvatar(
                radius: 18,
                backgroundColor: Colors.orange[100],
                child: Text(
                  (_openTicket!['userName'] as String)
                      .isNotEmpty
                      ? (_openTicket!['userName'] as String)[0]
                      .toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: Colors.orange,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _openTicket!['userName'],
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: Colors.black87,
                      ),
                    ),
                    Text(
                      _openTicket!['userEmail'],
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 11),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: _statusColor(_openTicket!['status'])
                      .withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  _openTicket!['status'],
                  style: TextStyle(
                    color:
                    _statusColor(_openTicket!['status']),
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Messages
        Expanded(
          child: ListView.builder(
            controller: _scrollCtrl,
            padding: const EdgeInsets.all(16),
            itemCount: messages.length,
            itemBuilder: (context, index) {
              final msg = messages[index];
              bool isAdmin = msg['sender'] == 'admin';

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  mainAxisAlignment: isAdmin
                      ? MainAxisAlignment.end
                      : MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (!isAdmin) ...[
                      CircleAvatar(
                        radius: 14,
                        backgroundColor: Colors.orange[100],
                        child: Text(
                          (_openTicket!['userName'] as String)
                              .isNotEmpty
                              ? (_openTicket!['userName']
                          as String)[0]
                              .toUpperCase()
                              : '?',
                          style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 11,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Column(
                        crossAxisAlignment: isAdmin
                            ? CrossAxisAlignment.end
                            : CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: isAdmin
                                  ? Colors.orange
                                  : Colors.white,
                              borderRadius: BorderRadius.only(
                                topLeft:
                                const Radius.circular(16),
                                topRight:
                                const Radius.circular(16),
                                bottomLeft: Radius.circular(
                                    isAdmin ? 16 : 4),
                                bottomRight: Radius.circular(
                                    isAdmin ? 4 : 16),
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black
                                      .withValues(alpha: 0.05),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: Text(
                              msg['text'],
                              style: TextStyle(
                                color: isAdmin
                                    ? Colors.white
                                    : Colors.black87,
                                fontSize: 14,
                              ),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${isAdmin ? 'You (Admin)' : _openTicket!['userName']} • ${msg['time']}',
                            style: const TextStyle(
                                color: Colors.grey,
                                fontSize: 10),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),

        // Reply input
        Container(
          color: Colors.white,
          padding: const EdgeInsets.symmetric(
              horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: TextField(
                    controller: _replyCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Reply to customer...',
                      hintStyle: TextStyle(color: Colors.grey),
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                          horizontal: 16, vertical: 10),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _sendReply,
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
    );
  }

  Widget _miniStat(String label, String value, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(value,
              style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: color)),
          Text(label,
              style: const TextStyle(
                  color: Colors.grey, fontSize: 11)),
        ],
      ),
    );
  }
}