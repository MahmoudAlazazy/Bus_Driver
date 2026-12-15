import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../shared/widgets/app_bottom_navigation.dart';
import '../../domain/entities/driver_notification.dart';
import '../cubit/notifications_cubit.dart';

class _NotificationItem {
  const _NotificationItem({
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    this.unread = false,
  });

  final String title;
  final String message;
  final String time;
  final IconData icon;
  final bool unread;
}

class NotificationsPage extends StatefulWidget {
  const NotificationsPage({super.key});

  @override
  State<NotificationsPage> createState() => _NotificationsPageState();
}

class _NotificationsPageState extends State<NotificationsPage> {
  bool showUnread = false;

  late final NotificationsCubit _cubit = GetIt.I<NotificationsCubit>();
  StreamSubscription<NotificationsState>? _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = _cubit.stream.listen((_) {
      if (mounted) setState(() {});
    });
    _cubit.load();
  }

  @override
  void dispose() {
    _subscription?.cancel();
    _cubit.close();
    super.dispose();
  }

  /// One notification as the list draws it.
  static _NotificationItem _toItem(DriverNotification notification) => _NotificationItem(
    title: notification.title,
    message: notification.body,
    time: _relativeTime(notification),
    icon: _iconFor(notification.type),
    unread: !notification.read,
  );

  static String _relativeTime(DriverNotification notification) {
    final minutes = notification.minutesAgo;
    if (minutes != null) {
      if (minutes < 1) return 'الآن';
      if (minutes < 60) return 'منذ $minutes دقيقة';
      if (minutes < 1440) return 'منذ ${(minutes / 60).floor()} ساعة';
      return 'منذ ${(minutes / 1440).floor()} يوم';
    }
    final created = notification.createdAt?.toLocal();
    if (created == null) return '';
    return '${created.day}/${created.month}';
  }

  /// Tapping a notification marks it read on the server.
  void _markRead(_NotificationItem item) {
    final match = _cubit.state.items.where(
      (notification) => notification.title == item.title && !notification.read,
    );
    if (match.isEmpty) return;
    _cubit.markRead(match.first.id);
  }

  static IconData _iconFor(String type) => switch (type) {
    'ride_request' => Icons.directions_car_rounded,
    'request_accepted' => Icons.check_circle_rounded,
    'trip_started' => Icons.play_circle_outline_rounded,
    'trip_completed' => Icons.flag_rounded,
    'account' => Icons.info_outline_rounded,
    _ => Icons.notifications_none_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top;
    final panelTop = topInset + 84;

    final items = _cubit.state.items.map(_toItem).toList();
    final visible = items.where((item) => !showUnread || item.unread).toList();
    final unreadCount = items.where((item) => item.unread).length;

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: AppColors.primary,
        body: Stack(
          children: [
            // ───────── Header ─────────
            Container(
              height: panelTop + 40,
              width: double.infinity,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [AppColors.primaryDark, AppColors.primary],
                ),
              ),
            ),
            _HeaderDecor(panelTop: panelTop, topInset: topInset),
            SafeArea(
              bottom: false,
              child: Stack(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 18),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        'الإشعارات',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                  PositionedDirectional(
                    start: 8,
                    top: 10,
                    child: IconButton(
                      onPressed: () => Navigator.maybePop(context),
                      tooltip: 'رجوع',
                      icon: const Icon(
                        Icons.arrow_forward_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // ───────── White panel ─────────
            Positioned(
              top: panelTop,
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(40)),
                ),
                child: ClipRRect(
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(40),
                  ),
                  child: ListView(
                    // Room under the last notification for the floating bar.
                    padding: const EdgeInsets.fromLTRB(22, 20, 22, 24 + 82),
                    children: [
                      _Tabs(
                        showUnread: showUnread,
                        onChanged: (value) =>
                            setState(() => showUnread = value),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              unreadCount == 0
                                  ? 'لا توجد إشعارات جديدة'
                                  : 'لديك $unreadCount إشعارات غير مقروءة',
                              style: const TextStyle(
                                color: AppColors.mutedText,
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                          if (unreadCount > 0)
                            TextButton(
                              onPressed: () => _cubit.markAllRead(),
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'تحديد الكل كمقروء',
                                style: TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (visible.isEmpty)
                        const _EmptyState()
                      else
                        for (var i = 0; i < visible.length; i++) ...[
                          _NotificationRow(
                            item: visible[i],
                            unread: visible[i].unread,
                            onTap: () => _markRead(visible[i]),
                          ),
                          if (i != visible.length - 1)
                            const Divider(height: 1, color: AppColors.border),
                        ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: const AppBottomNavigation(currentIndex: 0),
      ),
    );
  }
}

// ═════════════════════════ Widgets ═════════════════════════

class _HeaderDecor extends StatelessWidget {
  const _HeaderDecor({required this.panelTop, required this.topInset});
  final double panelTop;
  final double topInset;

  Widget _dot(double left, double top, double size, double alpha) => Positioned(
    left: left,
    top: top,
    child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: alpha),
      ),
    ),
  );

  Widget _blob(double? left, double? right, double top, double size) =>
      Positioned(
        left: left,
        right: right,
        top: top,
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white.withValues(alpha: .06),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: Stack(
      children: [
        _blob(-70, null, panelTop - 110, 210),
        _blob(null, -80, panelTop - 90, 190),
        _dot(24, topInset + 14, 4, .75),
        _dot(55, topInset + 30, 4, .65),
        _dot(82, topInset + 40, 5, .75),
        _dot(41, topInset + 58, 5, .7),
      ],
    ),
  );
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.showUnread, required this.onChanged});
  final bool showUnread;
  final ValueChanged<bool> onChanged;

  Widget _tab(String label, bool selected, VoidCallback onTap) => Expanded(
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        alignment: Alignment.center,
        decoration: selected
            ? BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 8,
                    offset: Offset(0, 2),
                  ),
                ],
              )
            : null,
        child: Text(
          label,
          style: TextStyle(
            color: selected ? AppColors.primary : AppColors.mutedText,
            fontSize: 16,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
          ),
        ),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) => Container(
    height: 52,
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: AppColors.background,
      borderRadius: BorderRadius.circular(28),
    ),
    child: Row(
      children: [
        _tab('الكل', !showUnread, () => onChanged(false)),
        _tab('غير مقروءة', showUnread, () => onChanged(true)),
      ],
    ),
  );
}

class _NotificationRow extends StatelessWidget {
  const _NotificationRow({
    required this.item,
    required this.unread,
    required this.onTap,
  });

  final _NotificationItem item;
  final bool unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: unread
                  ? AppColors.primary.withValues(alpha: .12)
                  : AppColors.background,
              shape: BoxShape.circle,
            ),
            child: Icon(
              item.icon,
              size: 22,
              color: unread ? AppColors.primary : AppColors.mutedText,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          color: AppColors.text,
                          fontSize: 16,
                          fontWeight: unread
                              ? FontWeight.w800
                              : FontWeight.w600,
                        ),
                      ),
                    ),
                    if (unread)
                      Container(
                        width: 9,
                        height: 9,
                        decoration: const BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  item.message,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  item.time,
                  style: const TextStyle(
                    color: AppColors.mutedText,
                    fontSize: 12,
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

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 60),
    child: Column(
      children: [
        Icon(
          Icons.notifications_off_outlined,
          size: 56,
          color: AppColors.mutedText,
        ),
        SizedBox(height: 12),
        Text(
          'لا توجد إشعارات غير مقروءة',
          style: TextStyle(
            color: AppColors.mutedText,
            fontSize: 15,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}
