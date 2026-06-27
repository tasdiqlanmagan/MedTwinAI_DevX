// Loyiha DevX jamoasi tomonidan tuzildi!!!
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/constants/app_constants.dart';
import '../../data/models/chat_message.dart';
import '../../data/models/ai_analysis_result.dart';
import '../../data/models/history_item.dart';
import '../../data/local/local_storage_service.dart';
import '../../services/ai/ai_assistant_service.dart';
import '../../services/ai/mock_ai_assistant_service.dart';
import '../widgets/chat_bubble.dart';
import '../widgets/safety_banner.dart';
import '../widgets/app_buttons.dart';
import '../widgets/animated_list_item.dart';
import '../risk/risk_result_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final AiAssistantService _aiService = MockAiAssistantService();

  List<ChatMessage> _messages = [];
  bool _isAnalyzing = false;
  bool _hasResult = false;
  bool _isFinalizing = false;
  AiAnalysisResult? _lastResult;

  final List<String> _suggestions = const [
    'Bosh og‘rig‘i',
    'Qon bosimim yuqori',
    'Holsizlik',
    'Nafas qisishi',
    'Qorin og‘rig‘i',
    'Teri toshmasi',
  ];

  @override
  void initState() {
    super.initState();
    _addAiGreeting();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _addAiGreeting() {
    setState(() {
      _messages.add(ChatMessage.aiMessage(text: AppConstants.aiGreeting));
    });
  }

  Future<void> _sendMessage([String? customText]) async {
    final text = (customText ?? _controller.text).trim();
    if (text.isEmpty || _isAnalyzing) return;

    if (customText == null) {
      _controller.clear();
    }

    // Add user message
    setState(() {
      _messages.add(ChatMessage.userMessage(text: text));
      _isAnalyzing = true;
    });
    _scrollToBottom();

    // Add typing indicator
    setState(() {
      _messages.add(ChatMessage.aiTyping());
    });
    _scrollToBottom();

    try {
      final profile = await LocalStorageService.instance.getPatientProfile();
      final result = await _aiService.analyzeSymptoms(
        symptomText: text,
        profile: profile,
      );

      // Remove typing indicator
      setState(() {
        _messages.removeWhere((m) => m.isTyping);
      });

      // Build response text
      final responseText = _buildResponseText(result);

      setState(() {
        _messages.add(ChatMessage.aiMessage(text: responseText));
        _isAnalyzing = false;
        _hasResult = true;
        _lastResult = result;
      });

      // Save to history
      await LocalStorageService.instance
          .saveHistoryItem(HistoryItem.fromAnalysis(result));

      _scrollToBottom();
    } catch (e) {
      setState(() {
        _messages.removeWhere((m) => m.isTyping);
        _messages.add(ChatMessage.aiMessage(
          text:
              'Kechirasiz, xatolik yuz berdi. Iltimos, qayta urinib ko\'ring.',
        ));
        _isAnalyzing = false;
      });
      _scrollToBottom();
    }
  }

  String _buildResponseText(AiAnalysisResult result) {
    final sb = StringBuffer();
    sb.writeln('📋 Semptomlar tahlili boshlandi.');
    sb.writeln();
    sb.writeln('❓ Ushbu holatni yaxshiroq bilish uchun qo\'shimcha savollar:');
    for (int i = 0; i < result.followUpQuestions.length && i < 3; i++) {
      sb.writeln('${i + 1}. ${result.followUpQuestions[i]}');
    }
    sb.writeln();
    sb.writeln(
        'Tahlil natijalarini ko\'rish va mutaxassis tanlash uchun pastdagi "Tahlil qilish" tugmasini bosing.');

    return sb.toString().trim();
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

  void _viewResult() {
    if (_lastResult == null) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RiskResultScreen(result: _lastResult!),
      ),
    );
  }

  Future<void> _triggerAnalysis() async {
    setState(() => _isFinalizing = true);
    await Future.delayed(const Duration(milliseconds: 1500));
    if (mounted) {
      setState(() => _isFinalizing = false);
      _viewResult();
    }
  }

  void _clearChat() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Text('Chatni tozalash'),
        content: const Text('Barcha xabarlar o\'chiriladi. Davom etasizmi?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Bekor qilish'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(ctx);
              setState(() {
                _messages.clear();
                _hasResult = false;
                _lastResult = null;
                _isAnalyzing = false;
              });
              _addAiGreeting();
            },
            style: ElevatedButton.styleFrom(backgroundColor: AppTheme.riskRed),
            child: const Text('Tozalash'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final showAnalysis = _messages.length >= 3 && _lastResult != null;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'AI yordamchi',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900),
            ),
            Text(
              'Tashxis qo‘ymaydi, belgilarni tartiblaydi',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.textSecondary.withOpacity(0.8),
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined),
            onPressed: _clearChat,
            tooltip: 'Chatni tozalash',
          ),
        ],
      ),
      body: Column(
        children: [
          // Safety Banner at top
          const SafetyBanner(
            text: 'AI tashxis qo‘ymaydi. Yakuniy tashxis va davolash qarorini faqat shifokor qabul qiladi.',
            compact: true,
          ),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 14),
              itemCount: _messages.length,
              itemBuilder: (_, i) => ChatBubble(message: _messages[i]),
            ),
          ),
          // Prominent Analysis Button
          if (showAnalysis)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: AnimatedListItem(
                index: 0,
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    boxShadow: AppTheme.activeShadow,
                  ),
                  child: AppPrimaryButton(
                    label: 'Tahlil qilish',
                    icon: Icons.analytics_outlined,
                    isLoading: _isFinalizing,
                    backgroundColor: AppTheme.primaryBlue,
                    onPressed: _isAnalyzing || _isFinalizing ? null : _triggerAnalysis,
                  ),
                ),
              ),
            ),
          _buildBottomPanel(),
        ],
      ),
    );
  }

  Widget _buildBottomPanel() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Suggestion chips
            if (!_isAnalyzing && !_isFinalizing) _buildSuggestionsList(),
            // Input Area
            _buildInputBar(),
          ],
        ),
      ),
    );
  }

  Widget _buildSuggestionsList() {
    return Container(
      height: 46,
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: _suggestions.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (_, i) {
          final sug = _suggestions[i];
          return ActionChip(
            onPressed: () => _sendMessage(sug),
            label: Text(
              sug,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: AppTheme.primaryBlue,
              ),
            ),
            backgroundColor: AppTheme.accentBlue,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            side: BorderSide.none,
          );
        },
      ),
    );
  }

  Widget _buildInputBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 6, 16, 16),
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
              child: Row(
                children: [
                  const SizedBox(width: 6),
                  IconButton(
                    icon: const Icon(
                      Icons.add_circle_outline_rounded,
                      color: AppTheme.primaryBlue,
                      size: 22,
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Laboratoriya analiz natijalarini yuklash keyingi versiyalarda qo\'shiladi',
                          ),
                        ),
                      );
                    },
                    tooltip: 'Analiz biriktirish',
                  ),
                  Expanded(
                    child: TextField(
                      key: const Key('chat_input'),
                      controller: _controller,
                      maxLines: 4,
                      minLines: 1,
                      enabled: !_isAnalyzing && !_isFinalizing,
                      decoration: const InputDecoration(
                        hintText: 'O‘zingizni qanday his qilyapsiz?',
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 12,
                        ),
                        hintStyle: TextStyle(
                          color: AppTheme.textHint,
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      textInputAction: TextInputAction.newline,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.mic_none_rounded,
                      color: AppTheme.primaryBlue,
                      size: 22,
                    ),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Ovozli semptom kiritish keyingi versiyalarda qo\'shiladi',
                          ),
                        ),
                      );
                    },
                    tooltip: 'Ovozli yozib olish',
                  ),
                  const SizedBox(width: 6),
                ],
              ),
            ),
          ),
          const SizedBox(width: 10),
          // Send Button
          GestureDetector(
            onTap: (_isAnalyzing || _isFinalizing) ? null : () => _sendMessage(),
            child: Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: (_isAnalyzing || _isFinalizing) ? AppTheme.textHint : AppTheme.primaryBlue,
                shape: BoxShape.circle,
                boxShadow: (_isAnalyzing || _isFinalizing) ? null : AppTheme.activeShadow,
              ),
              alignment: Alignment.center,
              child: (_isAnalyzing || _isFinalizing)
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : const Icon(
                      Icons.send_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
