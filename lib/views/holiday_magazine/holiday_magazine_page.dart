import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:offday/providers/countdown_provider.dart';
import 'package:offday/providers/holiday_page_provider.dart';
import 'package:offday/providers/holiday_provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:offday/l10n/app_localizations.dart';
import '../mock_data.dart';

class HolidayMagazinePage extends ConsumerWidget {
  const HolidayMagazinePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holidays = ref.watch(holidayProvider);
    if (holidays.isEmpty) {
      return const Scaffold(
        backgroundColor: Colors.black,
        body: Center(child: Text('暂无节日数据')),
      );
    }

    final pageState = ref.watch(holidayPageProvider);
    final pageNotifier = ref.read(holidayPageProvider.notifier);

    return Scaffold(
      backgroundColor: Colors.black,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline, color: Colors.white70),
            onPressed: () => _showAboutSheet(context),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: PageView.builder(
        controller: pageState.pageController,
        itemCount: holidays.length,
        onPageChanged: pageNotifier.onPageChanged,
        allowImplicitScrolling: true,
        itemBuilder: (_, i) {
          final holiday = holidays[i];
          return RepaintBoundary(
            child: Stack(
              children: [
                Image.asset(
                  holiday.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  filterQuality: FilterQuality.medium,
                  gaplessPlayback: true,
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: RepaintBoundary(child: _GlassCard(holiday: holiday)),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showAboutSheet(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: BoxDecoration(
          color: Colors.grey[900],
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              l10n.about,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'OffDay Version 1.0.0',
              style: TextStyle(color: Colors.white54, fontSize: 14),
            ),
            const SizedBox(height: 32),
            _buildLinkItem(
              icon: Icons.description_outlined,
              title: l10n.userAgreement,
              onTap: () => _launchURL('https://liubay3.github.io/app-policies/OffDay-user-agreement.zh-Hans.html'),
            ),
            const Divider(color: Colors.white10, height: 1),
            _buildLinkItem(
              icon: Icons.privacy_tip_outlined,
              title: l10n.privacyPolicy,
              onTap: () => _launchURL('https://liubay3.github.io/app-policies/OffDay-privacy.zh-Hans.html'),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildLinkItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.white70),
      title: Text(title, style: const TextStyle(color: Colors.white)),
      trailing: const Icon(Icons.chevron_right, color: Colors.white24),
      onTap: onTap,
    );
  }

  Future<void> _launchURL(String urlString) async {
    final Uri url = Uri.parse(urlString);
    if (!await launchUrl(url)) {
      throw Exception('Could not launch $url');
    }
  }
}

// ====== Glass Card（独立组件，不 rebuild 整页） ======

class _GlassCard extends ConsumerWidget {
  final HolidayMagazine holiday;
  const _GlassCard({required this.holiday});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 仅监听 ongoing 状态，避免每秒重建整个卡片
    final ongoing = ref.watch(countdownProvider.select((s) => s.ongoing));

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 24),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [Colors.transparent, Colors.black87],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AutoSizeText(
                holiday.title,
                maxLines: 2,
                style: const TextStyle(
                  fontSize: 48,
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 12),
              _CountdownView(holiday: holiday, ongoing: ongoing),
              const SizedBox(height: 16),
              Text(
                holiday.description,
                style: const TextStyle(
                  fontSize: 20,
                  color: Colors.white70,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ====== Countdown View（拆分，为了动画） ======

class _CountdownView extends ConsumerWidget {
  final HolidayMagazine holiday;
  final bool ongoing;
  const _CountdownView({required this.holiday, required this.ongoing});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 使用 countdownProvider 作为心跳，每秒触发一次重建
    ref.watch(countdownProvider);

    final l10n = AppLocalizations.of(context)!;
    final now = DateTime.now();
    final end = DateTime(
      holiday.endDate.year,
      holiday.endDate.month,
      holiday.endDate.day,
      23,
      59,
      59,
    );

    Duration diff;
    String prefix;

    if (now.isAfter(end)) {
      // 已经结束的节日，显示已过去多久
      diff = now.difference(end);
      prefix = l10n.countdownPrefixPast;
    } else if (now.isBefore(holiday.startDate)) {
      // 尚未开始
      diff = holiday.startDate.difference(now);
      prefix = l10n.countdownPrefixUpcoming;
    } else {
      // 进行中
      diff = end.difference(now);
      prefix = l10n.countdownPrefixOngoing;
    }

    final d = diff.inDays;
    final hStr = (diff.inHours % 24).toString().padLeft(2, '0');
    final mStr = (diff.inMinutes % 60).toString().padLeft(2, '0');
    final sStr = (diff.inSeconds % 60).toString().padLeft(2, '0');

    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        children: [
          Text(
            prefix,
            style: const TextStyle(color: Colors.white70, fontSize: 16),
          ),
          if (d > 0) ...[
            _AnimatedTimePart(value: d.toString(), label: l10n.days),
            const SizedBox(width: 8),
          ],
          _AnimatedTimePart(value: hStr, label: l10n.hours),
          const SizedBox(width: 8),
          _AnimatedTimePart(value: mStr, label: l10n.minutes),
          const SizedBox(width: 8),
          _AnimatedTimePart(value: sStr, label: l10n.seconds),
        ],
      ),
    );
  }
}

// ====== Animated Time Part（单个动画单元） ======

class _AnimatedTimePart extends StatelessWidget {
  final String value;
  final String label;

  const _AnimatedTimePart({required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          transitionBuilder: (child, animation) {
            return FadeTransition(
              opacity: animation,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.5),
                  end: Offset.zero,
                ).animate(animation),
                child: child,
              ),
            );
          },
          child: Text(
            value,
            key: ValueKey<String>(value),
            style: const TextStyle(
              fontSize: 24,
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        const SizedBox(width: 2),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 14),
        ),
      ],
    );
  }
}
