import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../widgets/brand_mark.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({required this.onFinished, super.key});

  final Future<void> Function() onFinished;

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  var _page = 0;

  static const _pages = [
    _OnboardingData(
      eyebrow: 'EFFORTLESS TRACKING',
      title: 'Let your bank texts\ndo the bookkeeping.',
      body:
          'Wuduh turns transaction messages into a clean, useful ledger in seconds.',
      type: _IllustrationType.message,
    ),
    _OnboardingData(
      eyebrow: 'A CLEARER VIEW',
      title: 'Know where every\nrial is going.',
      body:
          'Friendly categories and simple insights reveal your spending without the spreadsheet.',
      type: _IllustrationType.chart,
    ),
    _OnboardingData(
      eyebrow: 'PRIVATE BY DESIGN',
      title: 'Your financial life\nstays on your phone.',
      body:
          'No account, no login, no cloud. SMS analysis and your ledger stay on this device.',
      type: _IllustrationType.privacy,
    ),
  ];

  Future<void> _next() async {
    if (_page == _pages.length - 1) {
      await widget.onFinished();
      return;
    }
    await _controller.nextPage(
      duration: const Duration(milliseconds: 360),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(22, 10, 14, 0),
              child: Row(
                children: [
                  const BrandMark(size: 42),
                  const SizedBox(width: 11),
                  const Text(
                    'Wuduh',
                    style: TextStyle(fontSize: 19, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: widget.onFinished,
                    child: const Text('Skip'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _pages.length,
                onPageChanged: (value) => setState(() => _page = value),
                itemBuilder: (context, index) =>
                    _OnboardingPage(data: _pages[index]),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
              child: Row(
                children: [
                  for (var index = 0; index < _pages.length; index++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: index == _page ? 24 : 7,
                      height: 7,
                      margin: const EdgeInsets.only(right: 7),
                      decoration: BoxDecoration(
                        color: index == _page
                            ? AppColors.ink
                            : Theme.of(context).colorScheme.outlineVariant,
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  const Spacer(),
                  SizedBox(
                    width: 170,
                    child: FilledButton(
                      onPressed: _next,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              _page == _pages.length - 1
                                  ? 'Start locally'
                                  : 'Continue',
                            ),
                            const SizedBox(width: 7),
                            const Icon(Icons.arrow_forward_rounded, size: 19),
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
    );
  }
}

class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({required this.data});

  final _OnboardingData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 8),
      child: Column(
        children: [
          Expanded(child: _Illustration(type: data.type)),
          const SizedBox(height: 26),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              data.eyebrow,
              style: const TextStyle(
                color: AppColors.mintDark,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.4,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              data.title,
              style: Theme.of(
                context,
              ).textTheme.displaySmall?.copyWith(fontSize: 34, height: 1.08),
            ),
          ),
          const SizedBox(height: 14),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              data.body,
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 16,
                height: 1.48,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration({required this.type});

  final _IllustrationType type;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: dark ? const Color(0xFF142F39) : AppColors.mintPale,
        borderRadius: BorderRadius.circular(34),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            top: -40,
            right: -28,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppColors.mint.withValues(alpha: .18),
              ),
            ),
          ),
          if (type == _IllustrationType.message) const _MessageArt(),
          if (type == _IllustrationType.chart) const _ChartArt(),
          if (type == _IllustrationType.privacy) const _PrivacyArt(),
        ],
      ),
    );
  }
}

class _MessageArt extends StatelessWidget {
  const _MessageArt();

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Transform.rotate(
          angle: -.07,
          child: Container(
            width: 250,
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(26),
              boxShadow: [
                BoxShadow(
                  color: AppColors.ink.withValues(alpha: .1),
                  blurRadius: 30,
                  offset: const Offset(0, 13),
                ),
              ],
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 17,
                      backgroundColor: AppColors.ink,
                      child: Icon(
                        Icons.account_balance_rounded,
                        color: AppColors.mint,
                        size: 17,
                      ),
                    ),
                    SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Your bank',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                    SizedBox(width: 6),
                    Text(
                      'now',
                      style: TextStyle(color: AppColors.muted, fontSize: 12),
                    ),
                  ],
                ),
                SizedBox(height: 17),
                Text(
                  'Your account was debited OMR 8.750 at TALABAT.',
                  style: TextStyle(height: 1.45),
                ),
              ],
            ),
          ),
        ),
        Positioned(
          right: -25,
          bottom: -30,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
            decoration: BoxDecoration(
              color: AppColors.ink,
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Row(
              children: [
                Icon(Icons.check_circle, color: AppColors.mint, size: 20),
                SizedBox(width: 8),
                Text(
                  'Filed as Food',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ChartArt extends StatelessWidget {
  const _ChartArt();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 270,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: .2),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly spending',
            style: TextStyle(color: Color(0xFFAFC0C5)),
          ),
          const SizedBox(height: 8),
          const Text(
            'OMR 135.84',
            style: TextStyle(
              color: Colors.white,
              fontSize: 25,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 82,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final value in const [.35, .62, .48, .83, .58, 1.0, .74])
                  Expanded(
                    child: FractionallySizedBox(
                      heightFactor: value,
                      alignment: Alignment.bottomCenter,
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        decoration: BoxDecoration(
                          color: value == 1
                              ? AppColors.mint
                              : Colors.white.withValues(alpha: .16),
                          borderRadius: BorderRadius.circular(7),
                        ),
                      ),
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

class _PrivacyArt extends StatelessWidget {
  const _PrivacyArt();

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.center,
      children: [
        Container(
          width: 205,
          height: 205,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.mint.withValues(alpha: .18),
          ),
        ),
        Container(
          width: 140,
          height: 172,
          decoration: BoxDecoration(
            color: AppColors.ink,
            borderRadius: BorderRadius.circular(34),
            boxShadow: [
              BoxShadow(
                color: AppColors.ink.withValues(alpha: .2),
                blurRadius: 30,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_rounded, color: AppColors.mint, size: 52),
              SizedBox(height: 15),
              Text(
                'ON DEVICE',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        const Positioned(
          right: 38,
          top: 52,
          child: CircleAvatar(
            radius: 22,
            backgroundColor: AppColors.coral,
            child: Icon(Icons.visibility_off_rounded, color: Colors.white),
          ),
        ),
      ],
    );
  }
}

enum _IllustrationType { message, chart, privacy }

class _OnboardingData {
  const _OnboardingData({
    required this.eyebrow,
    required this.title,
    required this.body,
    required this.type,
  });

  final String eyebrow;
  final String title;
  final String body;
  final _IllustrationType type;
}
