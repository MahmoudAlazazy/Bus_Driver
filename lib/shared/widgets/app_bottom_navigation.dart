import 'package:flutter/material.dart';

import '../../core/constants/app_colors.dart';

class AppBottomNavigation extends StatelessWidget {
  const AppBottomNavigation({super.key, required this.currentIndex});
  final int currentIndex;

  static const _routes = [
    '/home',
    '/past-rides',
    '/chat',
    '/notifications',
    '/profile',
  ];
  static const _items = [
    BottomNavigationBarItem(
      icon: Icon(Icons.home_outlined),
      activeIcon: Icon(Icons.home_rounded),
      label: 'الرئيسية',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.history_outlined),
      activeIcon: Icon(Icons.history_rounded),
      label: 'الرحلات',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.chat_bubble_outline_rounded),
      activeIcon: Icon(Icons.chat_bubble_rounded),
      label: 'الشات',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.notifications_none_rounded),
      activeIcon: Icon(Icons.notifications_rounded),
      label: 'الإشعارات',
    ),
    BottomNavigationBarItem(
      icon: Icon(Icons.person_outline_rounded),
      activeIcon: Icon(Icons.person_rounded),
      label: 'حسابي',
    ),
  ];

  void _select(BuildContext context, int index) {
    if (index == currentIndex) return;
    Navigator.pushReplacementNamed(context, _routes[index]);
  }

  @override
  Widget build(BuildContext context) => BottomNavigationBar(
    currentIndex: currentIndex,
    onTap: (index) => _select(context, index),
    type: BottomNavigationBarType.fixed,
    backgroundColor: AppColors.surface,
    selectedItemColor: AppColors.primary,
    unselectedItemColor: AppColors.mutedText,
    selectedLabelStyle: const TextStyle(
      fontSize: 11,
      fontWeight: FontWeight.w800,
    ),
    unselectedLabelStyle: const TextStyle(fontSize: 10),
    items: _items,
  );
}
