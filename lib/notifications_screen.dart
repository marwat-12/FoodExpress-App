import 'package:flutter/material.dart';
import 'services/app_service.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState
    extends State<NotificationsScreen> {

  void _markAllRead() {
    setState(() {
      for (var n in globalNotifications) {
        n['isRead'] = true;
      }
    });
  }

  void _deleteNotification(int index) {
    setState(() {
      globalNotifications.removeAt(index);
    });
  }

  IconData _getIcon(String type) {
    switch (type) {
      case 'order':
        return Icons.receipt_long;
      case 'offer':
        return Icons.local_offer;
      case 'welcome':
        return Icons.celebration;
      default:
        return Icons.notifications;
    }
  }

  Color _getColor(String type) {
    switch (type) {
      case 'order':
        return Colors.orange;
      case 'offer':
        return Colors.green;
      case 'welcome':
        return Colors.purple;
      default:
        return Colors.blue;
    }
  }

  @override
  Widget build(BuildContext context) {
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
          child: Icon(
            Icons.arrow_back,
            color: globalDarkMode
                ? Colors.white
                : Colors.black87,
          ),
        ),
        title: Text(
          'Notifications',
          style: TextStyle(
            color: globalDarkMode
                ? Colors.white
                : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          TextButton(
            onPressed: _markAllRead,
            child: const Text(
              'Mark all read',
              style: TextStyle(color: Colors.orange),
            ),
          ),
        ],
      ),
      body: globalNotifications.isEmpty
          ? Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.notifications_off_outlined,
              size: 80,
              color: Colors.grey[300],
            ),
            const SizedBox(height: 16),
            Text(
              'No Notifications',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: globalDarkMode
                    ? Colors.white
                    : Colors.black87,
              ),
            ),
          ],
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: globalNotifications.length,
        itemBuilder: (context, index) {
          final n = globalNotifications[index];
          return Dismissible(
            key: Key(index.toString()),
            direction: DismissDirection.endToStart,
            background: Container(
              alignment: Alignment.centerRight,
              padding: const EdgeInsets.only(right: 20),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.delete,
                color: Colors.white,
              ),
            ),
            onDismissed: (_) =>
                _deleteNotification(index),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  n['isRead'] = true;
                });
              },
              child: Container(
                margin:
                const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: n['isRead']
                      ? (globalDarkMode
                      ? Colors.grey[850]
                      : Colors.white)
                      : (globalDarkMode
                      ? Colors.grey[800]
                      : Colors.orange[50]),
                  borderRadius:
                  BorderRadius.circular(16),
                  border: n['isRead']
                      ? null
                      : Border.all(
                    color: Colors.orange
                        .withValues(alpha: 0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: _getColor(n['icon'])
                            .withValues(alpha: 0.1),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        _getIcon(n['icon']),
                        color: _getColor(n['icon']),
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            n['title'],
                            style: TextStyle(
                              fontWeight:
                              FontWeight.bold,
                              fontSize: 14,
                              color: globalDarkMode
                                  ? Colors.white
                                  : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            n['body'],
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            n['time'],
                            style: const TextStyle(
                              color: Colors.orange,
                              fontSize: 11,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!n['isRead'])
                      Container(
                        width: 8,
                        height: 8,
                        decoration:
                        const BoxDecoration(
                          color: Colors.orange,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}