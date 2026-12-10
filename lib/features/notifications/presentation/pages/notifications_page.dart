import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../auth/presentation/widgets/auth_background.dart';
import '../widgets/notification_tile.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});
  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool showUnread = false;
  bool allRead = false;

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Scaffold(
      body: AuthBackground(
        overlayOpacity: .1,
        child: SafeArea(
          child: CustomScrollView(
            slivers: [
              SliverToBoxAdapter(child: _header(context)),
              SliverToBoxAdapter(child: _tabs()),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 24),
                sliver: SliverList(
                  delegate: SliverChildListDelegate(_notifications()),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: const AppBottomNavigation(currentIndex: 3),
    ),
  );

  Widget _header(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 12, 18, 4),
    child: Row(
      children: [
        IconButton(
          onPressed: () => Navigator.pop(context),
          tooltip: 'Back',
          icon: const Icon(Icons.arrow_forward_ios_rounded),
        ),
        const Expanded(
          child: Text(
            '\u0627\u0644\u0625\u0634\u0639\u0627\u0631\u0627\u062a',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
          ),
        ),
        TextButton(
          onPressed: () => setState(() => allRead = true),
          child: const Text(
            '\u062a\u062d\u062f\u064a\u062f \u0627\u0644\u0643\u0644 \u0643\u0645\u0642\u0631\u0648\u0621',
            style: TextStyle(
              fontSize: 11,
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ],
    ),
  );

  Widget _tabs() => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
    child: Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: const Color(0xFFFFEBDD),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Row(
        children: [
          Expanded(
            child: _tab(
              '\u0627\u0644\u0643\u0644',
              !showUnread,
              () => setState(() => showUnread = false),
            ),
          ),
          Expanded(
            child: _tab(
              '\u063a\u064a\u0631 \u0645\u0642\u0631\u0648\u0621\u0629',
              showUnread,
              () => setState(() => showUnread = true),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _tab(String label, bool active, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      alignment: Alignment.center,
      decoration: active
          ? BoxDecoration(
              color: AppColors.primary,
              borderRadius: BorderRadius.circular(20),
            )
          : null,
      child: Text(
        label,
        style: TextStyle(
          color: active ? Colors.white : AppColors.text,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );

  List<Widget> _notifications() {
    final items = [
      const NotificationTile(
        title: '\u0637\u0644\u0628 \u0631\u062d\u0644\u0629 \u062c\u062f\u064a\u062f',
        message: '\u0644\u062f\u064a\u0643 \u0637\u0644\u0628 \u0631\u0643\u0648\u0628 \u062c\u062f\u064a\u062f \u0645\u0646 \u0623\u062d\u0645\u062f \u0645\u062d\u0645\u062f \u0639\u0644\u064a',
        time: '\u0645\u0646\u0630 2 \u062f\u0642\u0627\u0626\u0642',
        icon: Icons.directions_car_rounded,
        unread: true,
      ),
      const NotificationTile(
        title: '\u062a\u0645 \u0642\u0628\u0648\u0644 \u0627\u0644\u0631\u062d\u0644\u0629',
        message: '\u062a\u0645 \u062a\u0623\u0643\u064a\u062f \u0631\u062d\u0644\u062a\u0643 \u0625\u0644\u0649 \u0627\u0644\u062c\u0627\u0645\u0639\u0629',
        time: '\u0645\u0646\u0630 15 \u062f\u0642\u064a\u0642\u0629',
        icon: Icons.check_circle_rounded,
        unread: true,
      ),
      const NotificationTile(
        title: '\u062a\u0630\u0643\u064a\u0631 \u0628\u0627\u0644\u0631\u062d\u0644\u0629',
        message: '\u0645\u0648\u0639\u062f \u0631\u062d\u0644\u062a\u0643 \u0627\u0644\u0642\u0627\u062f\u0645\u0629 \u063a\u062f\u0627 \u0627\u0644\u0633\u0627\u0639\u0629 09:45',
        time: '\u0623\u0645\u0633',
        icon: Icons.access_time_rounded,
      ),
      const NotificationTile(
        title: '\u062a\u062d\u062f\u064a\u062b \u0645\u0647\u0645',
        message: '\u062a\u0645 \u062a\u062d\u062f\u064a\u062b \u0628\u064a\u0627\u0646\u0627\u062a \u0627\u0644\u0631\u062d\u0644\u0629 \u0628\u0646\u062c\u0627\u062d',
        time: '\u0627\u0644\u0623\u0633\u0628\u0648\u0639 \u0627\u0644\u0645\u0627\u0636\u064a',
        icon: Icons.info_outline_rounded,
      ),
    ];
    return items
        .where((item) => !showUnread || item.unread)
        .map(
          (item) => NotificationTile(
            title: item.title,
            message: item.message,
            time: item.time,
            icon: item.icon,
            unread: allRead ? false : item.unread,
            onTap: () {},
          ),
        )
        .toList();
  }
}
