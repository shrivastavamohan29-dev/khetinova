import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'crop_scanner_screen.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key});

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> with SingleTickerProviderStateMixin {
  final TextEditingController controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  late final AnimationController _animController;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;

  final List<Map<String, String>> messages = [];

  final List<String> quickPrompts = const [
    'Why are my wheat leaf tips turning yellow?',
    'Best fertilizer schedule for Paddy/Basmati?',
    'How to control aphids and whitefly organically?',
    'Wheat mandi price trend forecast for this week',
    'Ideal weather conditions for foliar spray',
  ];

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.035),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic));

    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send([String? customText]) {
    final text = (customText ?? controller.text).trim();
    if (text.isEmpty) return;

    setState(() {
      messages.add({
        'role': 'user',
        'text': text,
        'time': 'Just now',
      });

      // Contextual response simulation based on keywords
      String aiResponse = 'I am analyzing your field question. For precise leaf diagnosis, you can also use our AI Crop Doctor scan tool.';
      final lower = text.toLowerCase();
      if (lower.contains('yellow') || lower.contains('leaf')) {
        aiResponse = '🌾 Yellowing of leaf tips usually indicates Nitrogen deficiency or early fungal rust. We recommend applying 25kg Urea/acre after light irrigation, or spraying Zinc Sulphate (0.5%) with 2.5kg Urea in 100L water.';
      } else if (lower.contains('fertilizer') || lower.contains('paddy') || lower.contains('basmati')) {
        aiResponse = '🧪 For Paddy/Basmati, apply NPK in a 120:60:40 kg/ha ratio. Divide Nitrogen into 3 splits: 1/3rd at basal sowing, 1/3rd at active tillering (21 days), and 1/3rd at panicle initiation.';
      } else if (lower.contains('aphid') || lower.contains('whitefly') || lower.contains('organic')) {
        aiResponse = '🐛 For organic pest control, spray 5% Neem Seed Kernel Extract (NSKE) or 10,000 ppm Neem Oil (3ml/L water). Install yellow sticky traps (15 traps/acre) across the field boundary.';
      } else if (lower.contains('price') || lower.contains('mandi') || lower.contains('forecast')) {
        aiResponse = '📈 Mandi Intelligence: Wheat prices in Khanna and Ludhiana APMCs are trending bullish at ₹2,450/qtl (+2.4%). Prices are anticipated to maintain strength over the next 10-14 days due to flour mill procurement.';
      } else if (lower.contains('spray') || lower.contains('weather')) {
        aiResponse = '🌦️ Current weather is favorable (28°C, low wind speed, 15% rain risk). Morning hours between 7:00 AM - 10:30 AM or late afternoons are optimal for foliar nutrient sprays.';
      }

      messages.add({
        'role': 'ai',
        'text': aiResponse,
        'time': 'Just now',
      });

      controller.clear();
    });

    Future.delayed(const Duration(milliseconds: 100), () {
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
      backgroundColor: const Color(0xFFEAF5ED),
      body: SafeArea(
        top: false,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: SlideTransition(
            position: _slideAnimation,
            child: _AiAmbientBackground(
              child: Column(
                children: [
                  // 1. HERO HEADER WITH AI BRANDING
                  _AiHeroHeader(
                    onClearChat: messages.isNotEmpty
                        ? () {
                            setState(() => messages.clear());
                          }
                        : null,
                  ),

                  // 2. CHAT BODY OR WELCOME PROMPT HUB
                  Expanded(
                    child: messages.isEmpty
                        ? _AiWelcomeHub(
                            quickPrompts: quickPrompts,
                            onPromptTap: (prompt) => _send(prompt),
                          )
                        : ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              final message = messages[index];
                              final isUser = message['role'] == 'user';

                              return _ChatMessageBubble(
                                isUser: isUser,
                                text: message['text'] ?? '',
                                time: message['time'] ?? '',
                              );
                            },
                          ),
                  ),

                  // 3. MODERN INPUT BAR
                  _AiInputBar(
                    controller: controller,
                    onSend: () => _send(),
                    onScanTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const CropScannerScreen()),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// AI HERO HEADER
// ============================================================================
class _AiHeroHeader extends StatelessWidget {
  final VoidCallback? onClearChat;

  const _AiHeroHeader({this.onClearChat});

  @override
  Widget build(BuildContext context) {
    final topPadding = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.darkGreen.withValues(alpha: 0.18),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/ai_farmer.jpg',
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(color: AppTheme.darkGreen),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.40),
                    const Color(0xFF042F1C).withValues(alpha: 0.85),
                    const Color(0xFF032617).withValues(alpha: 0.96),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20, topPadding + 14, 20, 18),
            child: Row(
              children: [
                Container(
                  height: 44,
                  width: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withValues(alpha: 0.28)),
                  ),
                  child: const Icon(Icons.auto_awesome_rounded, color: Colors.amberAccent, size: 22),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Text(
                            'AgriNova AI Copilot',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 19,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.3,
                            ),
                          ),
                          SizedBox(width: 6),
                          _StatusIndicator(),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Multilingual Crop & Farm Intelligence',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.75), fontSize: 11),
                      ),
                    ],
                  ),
                ),
                if (onClearChat != null)
                  IconButton(
                    onPressed: onClearChat,
                    icon: const Icon(Icons.delete_outline_rounded, color: Colors.white70, size: 20),
                    tooltip: 'Clear Chat',
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusIndicator extends StatelessWidget {
  const _StatusIndicator();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFF00E676).withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF00E676).withValues(alpha: 0.5)),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          CircleAvatar(radius: 3, backgroundColor: Color(0xFF00E676)),
          SizedBox(width: 4),
          Text(
            'ACTIVE',
            style: TextStyle(color: Color(0xFF00E676), fontSize: 8, fontWeight: FontWeight.w900),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// AI WELCOME DISCOVERY HUB (REPLACES EMPTY WHITE SCREEN)
// ============================================================================
class _AiWelcomeHub extends StatelessWidget {
  final List<String> quickPrompts;
  final ValueChanged<String> onPromptTap;

  const _AiWelcomeHub({
    required this.quickPrompts,
    required this.onPromptTap,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Greeting Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white, width: 1.6),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF074526).withValues(alpha: 0.05),
                  blurRadius: 20,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.lightGreen,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(Icons.psychology_rounded, color: AppTheme.primaryGreen, size: 26),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Namaste, Kisan Mitra 🌾',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                          color: AppTheme.textDark,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'I am your 24/7 personal agronomy assistant. Ask anything about crop diseases, fertilizers, weather advisory or mandi trends.',
                        style: TextStyle(fontSize: 12, color: AppTheme.textGrey, height: 1.45),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 22),

          const Row(
            children: [
              Icon(Icons.lightbulb_outline_rounded, color: AppTheme.primaryGreen, size: 20),
              SizedBox(width: 8),
              Text(
                'Frequently Asked by Farmers',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppTheme.textDark,
                  letterSpacing: -0.2,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          ...quickPrompts.map(
            (prompt) => Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: const Color(0xFFE4EFE6)),
                boxShadow: [
                  BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 10),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: () => onPromptTap(prompt),
                  borderRadius: BorderRadius.circular(18),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          height: 32,
                          width: 32,
                          decoration: BoxDecoration(
                            color: AppTheme.lightGreen,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.chat_bubble_outline_rounded, color: AppTheme.primaryGreen, size: 16),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            prompt,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                        const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: AppTheme.primaryGreen),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// CHAT MESSAGE BUBBLE
// ============================================================================
class _ChatMessageBubble extends StatelessWidget {
  final bool isUser;
  final String text;
  final String time;

  const _ChatMessageBubble({
    required this.isUser,
    required this.text,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        constraints: const BoxConstraints(maxWidth: 340),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
          children: [
            if (!isUser) ...[
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: AppTheme.lightGreen,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFCBEAD2)),
                ),
                child: const Icon(Icons.auto_awesome_rounded, color: AppTheme.primaryGreen, size: 18),
              ),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: isUser ? AppTheme.primaryGreen : Colors.white,
                  borderRadius: BorderRadius.only(
                    topLeft: const Radius.circular(18),
                    topRight: const Radius.circular(18),
                    bottomLeft: Radius.circular(isUser ? 18 : 4),
                    bottomRight: Radius.circular(isUser ? 4 : 18),
                  ),
                  border: isUser ? null : Border.all(color: const Color(0xFFE4EFE6)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Text(
                  text,
                  style: TextStyle(
                    fontSize: 13,
                    color: isUser ? Colors.white : AppTheme.textDark,
                    height: 1.45,
                    fontWeight: isUser ? FontWeight.w600 : FontWeight.w500,
                  ),
                ),
              ),
            ),
            if (isUser) ...[
              const SizedBox(width: 8),
              Container(
                height: 34,
                width: 34,
                decoration: BoxDecoration(
                  color: AppTheme.darkGreen,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.person_rounded, color: Colors.white, size: 20),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ============================================================================
// MODERN INPUT BAR
// ============================================================================
class _AiInputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onScanTap;

  const _AiInputBar({
    required this.controller,
    required this.onSend,
    required this.onScanTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF074526).withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: onScanTap,
            icon: const Icon(Icons.camera_alt_rounded, color: AppTheme.primaryGreen),
            tooltip: 'Scan Crop Leaf',
          ),
          Expanded(
            child: Container(
              height: 48,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F8F4),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFD6EBDC)),
              ),
              child: TextField(
                controller: controller,
                textInputAction: TextInputAction.send,
                onSubmitted: (_) => onSend(),
                style: const TextStyle(fontSize: 13, color: AppTheme.textDark, fontWeight: FontWeight.w600),
                decoration: const InputDecoration(
                  hintText: 'Ask AgriNova AI something...',
                  hintStyle: TextStyle(color: AppTheme.textGrey, fontSize: 13),
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 48,
            width: 48,
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.primaryGreen.withValues(alpha: 0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: IconButton(
              onPressed: onSend,
              icon: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiAmbientBackground extends StatelessWidget {
  final Widget child;

  const _AiAmbientBackground({required this.child});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            Color(0xFFEAF5EC),
            Color(0xFFF4F9F5),
            Color(0xFFE6F3EA),
          ],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 250,
            right: -80,
            child: IgnorePointer(
              child: Container(
                width: 350,
                height: 350,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFFFFDF9E).withValues(alpha: 0.28),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 150,
            left: -100,
            child: IgnorePointer(
              child: Container(
                width: 400,
                height: 400,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF65DC97).withValues(alpha: 0.18),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}