import 'package:chatbot_app/widgets/app_drawer.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;

class ChatbotScreen extends StatefulWidget {
  const ChatbotScreen({super.key});

  @override
  _ChatbotScreenState createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends State<ChatbotScreen> {
  final List<_ChatMessage> _messages = [];
  final List<String> _recentHistory = []; // Only last few messages
  String _summary = ""; // Summarized older conversation
  bool _isBotTyping = false;

  static const int maxRecentMessages = 10;

  void _addMessage(String message, {bool isBot = false}) {
    setState(() {
      _messages.add(_ChatMessage(message, isBot: isBot));

      // Keep recent history for backend
      _recentHistory.add(isBot ? 'Bot: $message' : 'User: $message');
      if (_recentHistory.length > maxRecentMessages) {
        // Move oldest to summary if needed
        _updateSummary(_recentHistory.removeAt(0));
      }
    });
  }

  void _updateSummary(String oldMessage) {
    // Append to summary (optional: could be smarter by sending to backend for summarization)
    _summary += "$oldMessage\n";
    if (_summary.length > 1000) {
      // Keep summary short (truncate if too long)
      _summary = _summary.substring(_summary.length - 1000);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Chatbot'), centerTitle: true),
      drawer: const AppDrawer(),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text('Talk to the Mental Health Bot',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: _messages.length + (_isBotTyping ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_isBotTyping && index == _messages.length) {
                    return const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          "Bot is typing...",
                          style: TextStyle(
                            fontStyle: FontStyle.italic,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                    );
                  }
                  return _messages[index];
                },
              ),
            ),
            const SizedBox(height: 16),
            _MessageInput(onSend: _sendMessage),
          ],
        ),
      ),
    );
  }

  Future<void> _sendMessage(String userMessage) async {
    if (userMessage.isEmpty) return;

    _addMessage(userMessage);

    String backendUrl =
        kIsWeb ? 'http://localhost:5000' : 'http://10.0.2.2:5000';
    setState(() => _isBotTyping = true);

    try {
      final requestBody = json.encode({
        'prompt': userMessage,
        'conversation_history': [
          if (_summary.isNotEmpty) _summary,
          ..._recentHistory,
        ],
      });

      final response = await http.post(
        Uri.parse('$backendUrl/chat'),
        headers: {'Content-Type': 'application/json'},
        body: requestBody,
      );

      if (response.statusCode == 200) {
        String botResponse = json.decode(response.body)['response'];
        _addMessage(botResponse, isBot: true);
      } else {
        _addMessage("Error: ${response.reasonPhrase}", isBot: true);
      }
    } catch (e) {
      _addMessage("Error: $e", isBot: true);
    } finally {
      setState(() => _isBotTyping = false);
    }
  }
}

class _ChatMessage extends StatelessWidget {
  final String message;
  final bool isBot;

  const _ChatMessage(this.message, {this.isBot = false});

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isBot ? Alignment.centerLeft : Alignment.centerRight,
      child: Card(
        color: isBot
            ? const Color.fromARGB(255, 30, 30, 30)
            : const Color.fromARGB(255, 70, 130, 180),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Text(
            message,
            style: const TextStyle(fontSize: 16, color: Colors.white),
          ),
        ),
      ),
    );
  }
}

class _MessageInput extends StatefulWidget {
  final Function(String) onSend;

  const _MessageInput({required this.onSend, Key? key}) : super(key: key);

  @override
  __MessageInputState createState() => __MessageInputState();
}

class __MessageInputState extends State<_MessageInput> {
  final TextEditingController _controller = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: TextFormField(
            controller: _controller,
            decoration: const InputDecoration(
              hintText: 'Type a message...',
              border: InputBorder.none,
              filled: true,
              fillColor: Color.fromARGB(255, 30, 30, 30),
            ),
            onFieldSubmitted: (value) => _sendMessage(),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          onPressed: _sendMessage,
          icon: const Icon(Icons.send),
          color: Colors.blue,
        ),
      ],
    );
  }

  void _sendMessage() {
    final userMessage = _controller.text;
    _controller.clear();
    widget.onSend(userMessage);
  }
}
