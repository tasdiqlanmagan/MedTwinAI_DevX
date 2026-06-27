// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/date_utils.dart';
import '../../data/models/chat_message.dart';
import '../../data/models/doctor.dart';

class DoctorChatScreen extends StatefulWidget {
  final Doctor doctor;
  final bool isRecommended;

  const DoctorChatScreen({
    super.key,
    required this.doctor,
    this.isRecommended = false,
  });

  @override
  State<DoctorChatScreen> createState() => _DoctorChatScreenState();
}

class _DoctorChatScreenState extends State<DoctorChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isDoctorTyping = false;
  int _messageCount = 0;

  @override
  void initState() {
    super.initState();
    if (widget.isRecommended) {
      _addDoctorGreeting();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addDoctorGreeting() {
    Future.delayed(const Duration(milliseconds: 500), () {
      if (!mounted) return;
      setState(() {
        _messages.add(
          ChatMessage(
            id: '0',
            text: AppConstants.aiDoctorAutoReply,
            sender: MessageSender.ai,
            createdAt: DateTime.now(),
          ),
        );
      });
      _scrollToBottom();
    });
  }

  Future<void> _sendMessage() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _isDoctorTyping) return;

    _controller.clear();
    _messageCount++;

    setState(() {
      _messages.add(ChatMessage.userMessage(text: text));
      _isDoctorTyping = true;
    });
    _scrollToBottom();

    // Simulate doctor typing delay
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;

    setState(() {
      _isDoctorTyping = false;
      _messages.add(
        ChatMessage(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          text: _getDoctorResponse(_messageCount),
          sender: MessageSender.ai,
          createdAt: DateTime.now(),
        ),
      );
    });
    _scrollToBottom();
  }

  String _getDoctorResponse(int count) {
    // Rotating safe doctor replies
    final responses = [
      'Rahmat ma\'lumot uchun. Iltimos, qachondan beri bu holat kuzatilmoqda? '
          '\n\n⚠️ ${AppConstants.doctorChatDisclaimer}',
      'Tushundim. Oldingi analiz natijalari yoki shifokor xulosalari bo\'lsa, '
          'ularni yuborishingiz mumkin.\n\n⚠️ ${AppConstants.doctorChatDisclaimer}',
      'Juda yaxshi. Bu ma\'lumotlar juda muhim. Qabul uchun mos vaqtni birga '
          'belgilab olsak bo\'ladi. Yakuniy xulosa uchun shaxsan ko\'rishimiz '
          'tavsiya qilinadi.\n\n⚠️ ${AppConstants.doctorChatDisclaimer}',
      'Yaxshi. Men ma\'lumotlaringizni qayd etdim. Iltimos, tashvishlanmang — '
          'belgilaringiz yaxshilab tekshiriladi. Qabul oldidan qo\'shimcha '
          'tayyorgarlik bo\'yicha savol bo\'lsa, bering.\n\n⚠️ ${AppConstants.doctorChatDisclaimer}',
    ];
    return responses[(count - 1) % responses.length];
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Doctor avatar
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [AppTheme.primaryBlue, AppTheme.primaryBlueLight],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Center(
                child: Text(
                  widget.doctor.initials,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  widget.doctor.fullName,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  children: [
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(
                        color: widget.doctor.isOnline
                            ? AppTheme.softGreen
                            : AppTheme.textHint,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      widget.doctor.specialty,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppTheme.textSecondary,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Safety disclaimer compact
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            color: const Color(0xFFFFF8E1),
            child: Row(
              children: [
                const Icon(Icons.info_outline,
                    size: 13, color: Color(0xFFF57F17)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    AppConstants.doctorChatDisclaimer,
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF7B5800),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 12),
              itemCount: _messages.length + (_isDoctorTyping ? 1 : 0),
              itemBuilder: (_, i) {
                if (i == _messages.length) {
                  return _buildTypingIndicator();
                }
                return _buildMessageBubble(_messages[i]);
              },
            ),
          ),

          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(ChatMessage message) {
    final isUser = message.isUser;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            _buildDoctorAvatar(),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Column(
              crossAxisAlignment:
                  isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
              children: [
                Container(
                  constraints: BoxConstraints(
                    maxWidth: MediaQuery.of(context).size.width * 0.76,
                  ),
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color:
                        isUser ? AppTheme.userBubble : AppTheme.aiBubble,
                    borderRadius: BorderRadius.only(
                      topLeft: const Radius.circular(18),
                      topRight: const Radius.circular(18),
                      bottomLeft:
                          Radius.circular(isUser ? 18 : 4),
                      bottomRight:
                          Radius.circular(isUser ? 4 : 18),
                    ),
                    border: isUser
                        ? null
                        : Border.all(color: AppTheme.borderLight),
                  ),
                  child: Text(
                    message.text,
                    style: TextStyle(
                      color: isUser ? Colors.white : AppTheme.textPrimary,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  AppDateUtils.formatTime(message.createdAt),
                  style: const TextStyle(
                      fontSize: 10, color: AppTheme.textHint),
                ),
              ],
            ),
          ),
          if (isUser) const SizedBox(width: 8),
        ],
      ),
    );
  }

  Widget _buildDoctorAvatar() {
    return Container(
      width: 32,
      height: 32,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryBlue, AppTheme.primaryBlueLight],
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Center(
        child: Text(
          widget.doctor.initials,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 11,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
      child: Row(
        children: [
          _buildDoctorAvatar(),
          const SizedBox(width: 8),
          Container(
            padding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppTheme.aiBubble,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(18),
                topRight: Radius.circular(18),
                bottomLeft: Radius.circular(4),
                bottomRight: Radius.circular(18),
              ),
              border: Border.all(color: AppTheme.borderLight),
            ),
            child: const Text(
              'Yozmoqda...',
              style: TextStyle(
                  fontSize: 13, color: AppTheme.textHint),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: AppTheme.surfaceVariant,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: AppTheme.borderLight),
                ),
                child: TextField(
                  controller: _controller,
                  maxLines: 4,
                  minLines: 1,
                  enabled: !_isDoctorTyping,
                  decoration: const InputDecoration(
                    hintText: 'Xabar yozing...',
                    border: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    hintStyle:
                        TextStyle(color: AppTheme.textHint, fontSize: 14),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Material(
              color: _isDoctorTyping
                  ? AppTheme.textHint
                  : AppTheme.primaryBlue,
              borderRadius: BorderRadius.circular(24),
              child: InkWell(
                onTap: _isDoctorTyping ? null : _sendMessage,
                borderRadius: BorderRadius.circular(24),
                child: Container(
                  width: 48,
                  height: 48,
                  alignment: Alignment.center,
                  child: const Icon(Icons.send_rounded,
                      color: Colors.white, size: 20),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
