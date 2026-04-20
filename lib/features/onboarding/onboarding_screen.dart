// lib/features/onboarding/onboarding_screen.dart
// Cafe AI — Onboarding Screen (Enhanced Survey for User Retention)

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../core/theme.dart';
import 'package:coffee_ai/main.dart' show AppShell;
import '../../src/constant.dart' show openPaywallFromUserAction;

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen>
    with TickerProviderStateMixin {
  final PageController _pg = PageController();
  int _page = 0;

  final TextEditingController _nameCtl = TextEditingController();
  bool _isFinalizing = false;

  // ── 7 Survey questions for richer personalization + retention ──
  final List<_Question> _questions = [
    // Q1: Cafe type
    _Question(
      keyName: 'q_type',
      title: 'What\'s your cafe layout?',
      subtitle: 'We\'ll tailor AI designs to fit your space.',
      icon: Icons.local_cafe_rounded,
      accentEmoji: '🏠',
      options: [
        _Option('U-Shaped', Icons.view_quilt_rounded),
        _Option('L-Shaped', Icons.view_comfy_alt_rounded),
        _Option('Galley / Straight', Icons.view_stream_rounded),
        _Option('Island Cafe', Icons.view_module_rounded),
        _Option('Open Plan', Icons.open_in_full_rounded),
      ],
    ),

    // Q2: Design goal
    _Question(
      keyName: 'q_goal',
      title: 'What\'s your design goal?',
      subtitle: 'How would you like to transform your cafe?',
      icon: Icons.lightbulb_outline_rounded,
      accentEmoji: '✨',
      options: [
        _Option('Full Cabinet Refresh', Icons.dashboard_customize_rounded),
        _Option('Modern Material Update', Icons.palette_outlined),
        _Option('Smart Space Planning', Icons.architecture_rounded),
        _Option('Lighting & Decor', Icons.wb_incandescent_rounded),
        _Option('Complete Renovation', Icons.construction_rounded),
      ],
    ),

    // Q3: Style aesthetic
    _Question(
      keyName: 'q_style',
      title: 'Choose your style',
      subtitle: 'Pick the aesthetic that excites you most.',
      icon: Icons.brush_rounded,
      accentEmoji: '🎨',
      options: [
        _Option('Modern / Minimalist', Icons.square_rounded),
        _Option('Industrial Loft', Icons.factory_rounded),
        _Option('Classic Traditional', Icons.room_preferences_rounded),
        _Option('Scandinavian', Icons.filter_vintage_rounded),
        _Option('Tech-Forward / Smart', Icons.auto_awesome_rounded),
      ],
    ),

    // Q4: Budget range (retention: high-intent signal)
    _Question(
      keyName: 'q_budget',
      title: 'What\'s your renovation budget?',
      subtitle: 'We\'ll suggest designs within your range.',
      icon: Icons.account_balance_wallet_rounded,
      accentEmoji: '💰',
      options: [
        _Option('Under \$5,000', Icons.savings_rounded),
        _Option('\$5,000 – \$15,000', Icons.credit_card_rounded),
        _Option('\$15,000 – \$40,000', Icons.trending_up_rounded),
        _Option('\$40,000+', Icons.workspace_premium_rounded),
        _Option('Just exploring', Icons.search_rounded),
      ],
    ),

    // Q5: Timeline (urgency signal for retention)
    _Question(
      keyName: 'q_timeline',
      title: 'When are you planning to renovate?',
      subtitle: 'We\'ll help you prepare at the right pace.',
      icon: Icons.calendar_month_rounded,
      accentEmoji: '📅',
      options: [
        _Option('Within 1 month', Icons.flash_on_rounded),
        _Option('1 – 3 months', Icons.timelapse_rounded),
        _Option('3 – 6 months', Icons.schedule_rounded),
        _Option('6+ months away', Icons.hourglass_empty_rounded),
        _Option('No plans yet', Icons.explore_rounded),
      ],
    ),

    // Q6: Pain point (retention: problem-aware messaging)
    _Question(
      keyName: 'q_pain',
      title: 'What\'s your biggest cafe challenge?',
      subtitle: 'We\'ll focus on solving this for you.',
      icon: Icons.warning_amber_rounded,
      accentEmoji: '🔧',
      options: [
        _Option('Too little storage', Icons.inventory_2_rounded),
        _Option('Outdated look & feel', Icons.design_services_rounded),
        _Option('Poor lighting', Icons.light_mode_rounded),
        _Option('Inefficient layout flow', Icons.swap_horiz_rounded),
        _Option('Low-quality materials', Icons.texture_rounded),
      ],
    ),

    // Q7: Usage frequency (engagement prediction)
    _Question(
      keyName: 'q_usage',
      title: 'How often do you visit cafes?',
      subtitle: 'Helps us design for your lifestyle.',
      icon: Icons.coffee_rounded,
      accentEmoji: '☕',
      options: [
        _Option('Every day', Icons.calendar_today_rounded),
        _Option('A few times a week', Icons.repeat_rounded),
        _Option('Weekends only', Icons.weekend_rounded),
        _Option('Special occasions', Icons.celebration_rounded),
        _Option('I want to start a cafe', Icons.store_rounded),
      ],
    ),
  ];

  final Map<String, int> _answers = {};

  // Pages: Intro (0) + Name (1) + 7 Qs (2–8) = 9 total
  int get _totalPages => 2 + _questions.length;
  bool get _onLastQuestion => _page == (_totalPages - 1);

  @override
  void initState() {
    super.initState();
    _preloadName();
  }

  Future<void> _preloadName() async {
    final p = await SharedPreferences.getInstance();
    final existing = p.getString('user_name');
    if (existing != null && existing.isNotEmpty) {
      _nameCtl.text = existing;
    }
  }

  Future<void> _saveAll() async {
    final p = await SharedPreferences.getInstance();
    await p.setBool('onboarding_done', true);
    await p.setString('user_name', _nameCtl.text.trim());
    for (final entry in _answers.entries) {
      await p.setInt('onboard_${entry.key}', entry.value);
    }
  }

  Future<void> _finish() async {
    setState(() => _isFinalizing = true);
    await Future.delayed(const Duration(milliseconds: 1200));
    await _saveAll();
    if (!mounted) return;

    await openPaywallFromUserAction(context);

    final p = await SharedPreferences.getInstance();
    await p.setBool('has_seen_onboarding_paywall', true);

    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      CupertinoPageRoute(builder: (_) => const AppShell()),
      (_) => false,
    );
  }

  void _next() async {
    FocusScope.of(context).unfocus();
    if (!_canContinueForPage(_page)) return;

    if (_onLastQuestion) {
      await _finish();
    } else {
      _pg.nextPage(
        duration: const Duration(milliseconds: 380),
        curve: Curves.easeInOut,
      );
    }
  }

  void _prev() {
    if (_page == 0) return;
    FocusScope.of(context).unfocus();
    _pg.previousPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeInOut,
    );
  }

  bool _canContinueForPage(int pageIndex) {
    if (pageIndex == 0) return true;
    if (pageIndex == 1) return _nameCtl.text.trim().isNotEmpty;
    final q = _questions[pageIndex - 2];
    return _answers[q.keyName] != null;
  }

  @override
  void dispose() {
    _pg.dispose();
    _nameCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canContinue = _canContinueForPage(_page);

    return Scaffold(
      backgroundColor: AppTheme.espressoBackground,
      body: Stack(
        children: [
          // Background gradient
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    AppTheme.caramelBrown.withOpacity(0.06),
                    AppTheme.espressoBackground,
                    AppTheme.espressoBackground,
                  ],
                  stops: const [0, 0.3, 1],
                ),
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // ── Header ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Row(
                    children: [
                      // Logo
                      Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(9),
                          border: Border.all(
                            color: AppTheme.caramelBrown.withOpacity(0.3),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.caramelBrown.withOpacity(0.15),
                              blurRadius: 12,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(9),
                          child: Image.asset(
                            'assets/icon.png',
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'CAFE AI',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 2.0,
                        ),
                      ),
                      const Spacer(),
                      // Step indicator pill
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.06),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                        child: Text(
                          '${_page + 1} of $_totalPages',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.45),
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // ── Segmented progress bar ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
                  child: Row(
                    children: List.generate(_totalPages, (i) {
                      final isCompleted = i < _page;
                      final isCurrent = i == _page;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: i < _totalPages - 1 ? 3 : 0,
                          ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 350),
                            height: 3.5,
                            decoration: BoxDecoration(
                              color: isCompleted || isCurrent
                                  ? (isCurrent
                                        ? AppTheme.caramelBrown.withOpacity(0.7)
                                        : AppTheme.caramelBrown)
                                  : Colors.white.withOpacity(0.07),
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                // ── Page content ──
                Expanded(
                  child: PageView.builder(
                    controller: _pg,
                    physics: const NeverScrollableScrollPhysics(),
                    onPageChanged: (i) => setState(() => _page = i),
                    itemCount: _totalPages,
                    itemBuilder: (_, idx) {
                      if (idx == 0) return const _IntroPage();
                      if (idx == 1) return _NamePage(controller: _nameCtl);
                      final q = _questions[idx - 2];
                      return _QuestionPage(
                        question: q,
                        questionNumber: idx - 1,
                        totalQuestions: _questions.length,
                        selectedIndex: _answers[q.keyName],
                        onSelect: (i) =>
                            setState(() => _answers[q.keyName] = i),
                      );
                    },
                  ),
                ),

                // ── Footer navigation ──
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                  child: Row(
                    children: [
                      // Back button
                      if (_page > 0)
                        GestureDetector(
                          onTap: _prev,
                          child: Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.06),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.08),
                              ),
                            ),
                            child: Icon(
                              CupertinoIcons.chevron_left,
                              size: 18,
                              color: Colors.white.withOpacity(0.5),
                            ),
                          ),
                        )
                      else
                        const SizedBox.shrink(),

                      const SizedBox(width: 12),

                      // Continue / Get Started button
                      Expanded(
                        child: GestureDetector(
                          onTap: canContinue ? _next : null,
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 250),
                            height: 52,
                            decoration: BoxDecoration(
                              color: canContinue
                                  ? AppTheme.caramelBrown
                                  : Colors.white.withOpacity(0.07),
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: canContinue
                                  ? [
                                      BoxShadow(
                                        color: AppTheme.caramelBrown.withOpacity(
                                          0.35,
                                        ),
                                        blurRadius: 20,
                                        offset: const Offset(0, 6),
                                      ),
                                    ]
                                  : [],
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _onLastQuestion
                                      ? '🚀  Get Started'
                                      : 'Continue',
                                  style: TextStyle(
                                    color: canContinue
                                        ? Colors.black
                                        : Colors.white.withOpacity(0.25),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15.5,
                                    letterSpacing: 0.3,
                                  ),
                                ),
                                if (!_onLastQuestion) ...[
                                  const SizedBox(width: 6),
                                  Icon(
                                    CupertinoIcons.arrow_right,
                                    size: 15,
                                    color: canContinue
                                        ? Colors.black
                                        : Colors.white.withOpacity(0.2),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // ── Finalizing overlay ──
          if (_isFinalizing)
            Positioned.fill(
              child: Container(
                color: AppTheme.espressoBackground.withOpacity(0.96),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          color: AppTheme.caramelBrown.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: AppTheme.caramelBrown.withOpacity(0.3),
                          ),
                        ),
                        child: const Icon(
                          Icons.auto_awesome_rounded,
                          color: AppTheme.caramelBrown,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Building your\npersonalized studio...',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const CupertinoActivityIndicator(
                        radius: 12,
                        color: AppTheme.caramelBrown,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ══════════════════════════════════════════════════════
// Data Models
// ══════════════════════════════════════════════════════

class _Option {
  final String label;
  final IconData icon;
  const _Option(this.label, this.icon);
}

class _Question {
  final String keyName;
  final String title;
  final String? subtitle;
  final IconData icon;
  final String accentEmoji;
  final List<_Option> options;
  const _Question({
    required this.keyName,
    required this.title,
    this.subtitle,
    required this.icon,
    this.accentEmoji = '',
    required this.options,
  });
}

// ══════════════════════════════════════════════════════
// Page Widgets
// ══════════════════════════════════════════════════════

class _IntroPage extends StatelessWidget {
  const _IntroPage();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Hero icon with glow
          Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(30),
              boxShadow: [
                BoxShadow(
                  color: AppTheme.caramelBrown.withOpacity(0.3),
                  blurRadius: 50,
                  spreadRadius: 4,
                ),
              ],
              border: Border.all(
                color: AppTheme.caramelBrown.withOpacity(0.25),
                width: 1.5,
              ),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(29),
              child: Image.asset('assets/icon.png', fit: BoxFit.cover),
            ),
          ),
          const SizedBox(height: 36),

          const Text(
            'Redesign Your\nCafe with AI',
            style: TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
              height: 1.15,
              letterSpacing: -0.8,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 14),
          Text(
            'Upload a photo and let AI instantly redesign your cafe — from modern minimalism to professional chef styles.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 15.5,
              height: 1.55,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 40),

          // Feature rows with accent indicator
          ...[
            (CupertinoIcons.camera, 'Snap a photo of your cafe'),
            (CupertinoIcons.wand_stars, 'AI generates stunning designs'),
            (CupertinoIcons.arrow_down_doc, 'Save & share your favorites'),
          ].map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: _IntroFeature(icon: item.$1, text: item.$2),
            ),
          ),

          const SizedBox(height: 12),

          // Social proof chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppTheme.caramelBrown.withOpacity(0.08),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppTheme.caramelBrown.withOpacity(0.2)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.star_rounded, size: 14, color: AppTheme.caramelBrown),
                const SizedBox(width: 6),
                Text(
                  '50,000+ cafes redesigned',
                  style: TextStyle(
                    color: AppTheme.caramelBrown.withOpacity(0.9),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w600,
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

class _IntroFeature extends StatelessWidget {
  final IconData icon;
  final String text;
  const _IntroFeature({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.caramelBrown.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: AppTheme.caramelBrown.withOpacity(0.2)),
          ),
          child: Icon(icon, size: 17, color: AppTheme.caramelBrown),
        ),
        const SizedBox(width: 14),
        Text(
          text,
          style: TextStyle(
            color: Colors.white.withOpacity(0.85),
            fontSize: 14.5,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _NamePage extends StatelessWidget {
  final TextEditingController controller;
  const _NamePage({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 76,
            height: 76,
            decoration: BoxDecoration(
              color: AppTheme.caramelBrown.withOpacity(0.1),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: AppTheme.caramelBrown.withOpacity(0.25)),
            ),
            child: const Icon(
              CupertinoIcons.person,
              size: 34,
              color: AppTheme.caramelBrown,
            ),
          ),
          const SizedBox(height: 28),
          const Text(
            'What\'s your name?',
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'We\'ll personalize every design recommendation for you.',
            style: TextStyle(
              color: Colors.white.withOpacity(0.5),
              fontSize: 15,
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 36),
          CupertinoTextField(
            controller: controller,
            placeholder: 'Enter your name',
            placeholderStyle: TextStyle(color: Colors.white.withOpacity(0.22)),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.w500,
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.caramelBrown.withOpacity(0.25),
                width: 1.5,
              ),
            ),
            textAlign: TextAlign.center,
            cursorColor: AppTheme.caramelBrown,
          ),
        ],
      ),
    );
  }
}

class _QuestionPage extends StatelessWidget {
  final _Question question;
  final int questionNumber;
  final int totalQuestions;
  final int? selectedIndex;
  final ValueChanged<int> onSelect;

  const _QuestionPage({
    required this.question,
    required this.questionNumber,
    required this.totalQuestions,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Question badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppTheme.caramelBrown.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppTheme.caramelBrown.withOpacity(0.2)),
            ),
            child: Text(
              'Question $questionNumber of $totalQuestions',
              style: TextStyle(
                color: AppTheme.caramelBrown,
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Title row with emoji
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  question.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                    height: 1.2,
                  ),
                ),
              ),
              if (question.accentEmoji.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  question.accentEmoji,
                  style: const TextStyle(fontSize: 28),
                ),
              ],
            ],
          ),

          if (question.subtitle != null) ...[
            const SizedBox(height: 8),
            Text(
              question.subtitle!,
              style: TextStyle(
                color: Colors.white.withOpacity(0.45),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
          const SizedBox(height: 24),

          // Options
          ...List.generate(question.options.length, (i) {
            final isSel = i == selectedIndex;
            final option = question.options[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: GestureDetector(
                onTap: () => onSelect(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 15,
                  ),
                  decoration: BoxDecoration(
                    color: isSel
                        ? AppTheme.caramelBrown.withOpacity(0.11)
                        : Colors.white.withOpacity(0.04),
                    border: Border.all(
                      color: isSel
                          ? AppTheme.caramelBrown
                          : Colors.white.withOpacity(0.08),
                      width: isSel ? 1.5 : 1,
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: isSel
                        ? [
                            BoxShadow(
                              color: AppTheme.caramelBrown.withOpacity(0.12),
                              blurRadius: 12,
                              offset: const Offset(0, 3),
                            ),
                          ]
                        : [],
                  ),
                  child: Row(
                    children: [
                      // Icon badge
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isSel
                              ? AppTheme.caramelBrown.withOpacity(0.18)
                              : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(11),
                        ),
                        child: Icon(
                          option.icon,
                          size: 19,
                          color: isSel
                              ? AppTheme.caramelBrown
                              : Colors.white.withOpacity(0.4),
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Label
                      Expanded(
                        child: Text(
                          option.label,
                          style: TextStyle(
                            color: isSel
                                ? Colors.white
                                : Colors.white.withOpacity(0.75),
                            fontWeight: isSel
                                ? FontWeight.w700
                                : FontWeight.w500,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      // Check indicator
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: isSel
                              ? AppTheme.caramelBrown
                              : Colors.transparent,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: isSel
                                ? AppTheme.caramelBrown
                                : Colors.white.withOpacity(0.15),
                            width: 1.5,
                          ),
                        ),
                        child: isSel
                            ? const Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: Colors.black,
                              )
                            : null,
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    );
  }
}
