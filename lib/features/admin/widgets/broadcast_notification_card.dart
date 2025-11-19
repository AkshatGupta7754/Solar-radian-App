import 'package:flutter/material.dart';

class BroadcastNotificationCard extends StatefulWidget {
  const BroadcastNotificationCard({super.key});

  @override
  State<BroadcastNotificationCard> createState() =>
      _BroadcastNotificationCardState();
}

class _BroadcastNotificationCardState extends State<BroadcastNotificationCard> {
  final TextEditingController _messageController = TextEditingController();
  bool _isSending = false;

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _sendBroadcast() async {
    final message = _messageController.text.trim();
    if (message.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Message cannot be empty')));
      return;
    }

    setState(() => _isSending = true);

    try {
      // TODO: Connect to backend API to send broadcast
      await Future.delayed(const Duration(seconds: 1));

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Broadcast sent successfully!')),
      );
      _messageController.clear();
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error sending broadcast: $e')));
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  void _openBroadcastDialog() {
    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text('Broadcast Notification'),
          content: TextField(
            controller: _messageController,
            maxLines: 4,
            decoration: const InputDecoration(
              hintText: 'Enter your message here',
            ),
          ),
          actions: [
            TextButton(
              onPressed: _isSending ? null : () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: _isSending ? null : _sendBroadcast,
              child: _isSending
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Send'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: ListTile(
        leading: const Icon(Icons.campaign, color: Colors.blue),
        title: const Text('Broadcast Notification'),
        subtitle: const Text('Send announcements to all employees'),
        trailing: ElevatedButton(
          onPressed: _openBroadcastDialog,
          child: const Text('Send'),
        ),
      ),
    );
  }
}
