import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_markdown/flutter_markdown.dart';

class AIPalmReaderChatbotScreen extends StatefulWidget {
  const AIPalmReaderChatbotScreen({super.key});

  @override
  State<AIPalmReaderChatbotScreen> createState() => _AIPalmReaderChatbotScreenState();
}

class _AIPalmReaderChatbotScreenState extends State<AIPalmReaderChatbotScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;
  bool _showTypingIndicator = false;
  // final String _apiKey = ApiConfig.geminiApiKey;
  final String _apiKey = 'AIzaSyBb3zlhns69XVf0rIkRV1_nbwSU-C4WiEk';

  @override
  void initState() {
    super.initState();
    _addWelcomeMessage();
  }

  void _addWelcomeMessage() {
    setState(() {
      _messages.add({
        "role": "bot",
        "text": "🖐️ Welcome to your Palm Reading Assistant! I can help you interpret palm lines and markings in multiple languages.\n\n"
            "Examples in different languages:\n"
            "- English: What does a long life line mean?\n"
            "- 中文: 我的命运线分叉代表什么?\n"
            "- 日本語: 私の結婚線が二股に分かれている意味は?\n"
            "- 한국어: 제 손금에 별 모양이 있는데 이게 무슨 뜻인가요?",
        "timestamp": DateTime.now(),
      });
    });
    _scrollToBottom();
  }

  Future<String> _getPalmReadingResponse(String userInput) async {
    if (_apiKey.isEmpty) {
      return "API Key not configured. Please set your Gemini API key.";
    }

    final url = Uri.parse("https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent?key=$_apiKey");

    final messages = [
      {
        "role": "user",
        "parts": [
          {"text": """You are a multilingual palmistry expert. Your role is to:
- Interpret palm lines, shapes and markings based on descriptions in any language
- Respond in the same language the user used
- Provide accurate readings of palm features
- Offer culturally appropriate interpretations
- Maintain a mystical yet professional tone
- Keep responses concise unless more detail is needed
- For non-English queries, provide the most relevant local interpretations

User query: $userInput"""}
        ]
      }
    ];

    final body = jsonEncode({
      "contents": messages,
      "generationConfig": {
        "temperature": 0.7,
        "maxOutputTokens": 300,
      },
      "safetySettings": [
        {
          "category": "HARM_CATEGORY_HARASSMENT",
          "threshold": "BLOCK_ONLY_HIGH"
        },
        {
          "category": "HARM_CATEGORY_HATE_SPEECH",
          "threshold": "BLOCK_ONLY_HIGH"
        },
        {
          "category": "HARM_CATEGORY_SEXUALLY_EXPLICIT",
          "threshold": "BLOCK_ONLY_HIGH"
        },
        {
          "category": "HARM_CATEGORY_DANGEROUS_CONTENT",
          "threshold": "BLOCK_ONLY_HIGH"
        }
      ]
    });

    final headers = {
      'Content-Type': 'application/json; charset=utf-8',
    };

    try {
      final response = await http.post(
        url,
        headers: headers,
        body: body,
      ).timeout(const Duration(seconds: 20));

      if (response.statusCode == 200) {
        final String responseBody = utf8.decode(response.bodyBytes);
        final data = json.decode(responseBody);

        if (data['candidates'] != null &&
            data['candidates'].isNotEmpty &&
            data['candidates'][0]['content'] != null &&
            data['candidates'][0]['content']['parts'] != null &&
            data['candidates'][0]['content']['parts'].isNotEmpty) {
          return data['candidates'][0]['content']['parts'][0]['text'] ??
              "I couldn't interpret your palm right now. Please try again.";
        } else {
          return "Sorry, I couldn't process the response. Please try again.";
        }
      } else {
        final errorBody = utf8.decode(response.bodyBytes);
        debugPrint('API Error: ${response.statusCode} - $errorBody');
        return "Sorry, I'm having trouble interpreting palms right now. Please try again later.";
      }
    } catch (e) {
      debugPrint('API Error: $e');
      return "Connection error. Please check your internet connection and try again.";
    }
  }

  void _sendMessage() async {
    final userInput = _controller.text.trim();
    if (userInput.isEmpty) return;

    HapticFeedback.lightImpact();

    setState(() {
      _messages.add({
        "role": "user",
        "text": userInput,
        "timestamp": DateTime.now()
      });
      _controller.clear();
      _isLoading = true;
      _showTypingIndicator = true;
    });

    _scrollToBottom();

    try {
      final botReply = await _getPalmReadingResponse(userInput);

      // Add artificial delay based on response length
      await Future.delayed(Duration(milliseconds: 500 + (botReply.length * 5).clamp(500, 2000)));

      if (mounted) {
        setState(() {
          _messages.add({
            "role": "bot",
            "text": botReply,
            "timestamp": DateTime.now()
          });
          _isLoading = false;
          _showTypingIndicator = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      debugPrint('Error sending message: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _showTypingIndicator = false;
        });
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Failed to send message'),
            action: SnackBarAction(
              label: 'Retry',
              onPressed: () => _sendMessage(),
            ),
          ),
        );
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Widget _buildMessageBubble(Map<String, dynamic> message) {
    final isUser = message['role'] == 'user';
    final timestamp = message['timestamp'] as DateTime;
    final timeString = '${timestamp.hour}:${timestamp.minute.toString().padLeft(2, '0')}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser)
            Padding(
              padding: const EdgeInsets.only(right: 8.0, bottom: 20),
              child: CircleAvatar(
                backgroundColor: Colors.purple[100],
                child:  Icon(Icons.park_outlined, color: Colors.purple, size: 20),
              ),
            ),
          Flexible(
            child: Column(
              crossAxisAlignment: isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: isUser ? Colors.purple : Colors.grey[200],
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft: Radius.circular(isUser ? 18 : 4),
                      bottomRight: Radius.circular(isUser ? 4 : 18),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha((0.07 * 255).toInt()),
                        blurRadius: 5,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: isUser
                      ? Text(
                    message['text'] ?? '',
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  )
                      : MarkdownBody(
                    data: message['text'] ?? "...",
                    selectable: true,
                    styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
                      p: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontSize: 16,
                        color: Colors.grey[850],
                        height: 1.4,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    timeString,
                    style: TextStyle(color: Colors.grey[500], fontSize: 10),
                  ),
                ),
              ],
            ),
          ),
          if (isUser)
            Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 20),
              child: CircleAvatar(
                backgroundColor: Colors.purple[50],
                child: Icon(Icons.person_outline, color: Colors.purple[700], size: 20),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.only(right: 8.0, bottom: 0),
            child: CircleAvatar(
              backgroundColor: Colors.purple[100],
              child: const Icon(Icons.park_outlined, color: Colors.purple, size: 20),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.grey[200],
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TypingDot(delay: 0),
                SizedBox(width: 5),
                TypingDot(delay: 200),
                SizedBox(width: 5),
                TypingDot(delay: 400),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("Palm Reading Assistant", style: TextStyle(fontWeight: FontWeight.w500)),
        backgroundColor: Colors.purple,
        foregroundColor: Colors.white,
        elevation: 1,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new),
          onPressed: () => Navigator.of(context).pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline_rounded),
            onPressed: () {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text("About Palm Reading Assistant"),
                  content: const Text(
                    "This assistant helps you interpret palm lines and markings in multiple languages. "
                        "Describe your palm features in any language and I'll provide mystical insights.",
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text("OK", style: TextStyle(color: Colors.purple)),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
              itemCount: _messages.length + (_showTypingIndicator ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length && _showTypingIndicator) {
                  return _buildTypingIndicator();
                }
                if (index < _messages.length) {
                  return _buildMessageBubble(_messages[index]);
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((0.09 * 255).toInt()),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: SafeArea(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 4),
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.grey.shade300),
                      ),
                      child: TextField(
                        controller: _controller,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendMessage(),
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Ask about your palm lines...",
                          hintStyle: TextStyle(color: Colors.grey),
                          contentPadding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        style: const TextStyle(fontSize: 16),
                        maxLines: 5,
                        minLines: 1,
                        keyboardType: TextInputType.multiline,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.purple),
                    child: IconButton(
                      icon: _isLoading
                          ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          valueColor: AlwaysStoppedAnimation(Colors.white),
                        ),
                      )
                          : const Icon(Icons.send_rounded, color: Colors.white, size: 22),
                      onPressed: _isLoading ? null : _sendMessage,
                      tooltip: "Send Message",
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class TypingDot extends StatefulWidget {
  final int delay;
  const TypingDot({super.key, required this.delay});

  @override
  TypingDotState createState() => TypingDotState();
}

class TypingDotState extends State<TypingDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 0.3, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInQuad),
    );

    Future.delayed(Duration(milliseconds: widget.delay), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _animation,
      child: Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(
          color: Colors.grey[600],
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}