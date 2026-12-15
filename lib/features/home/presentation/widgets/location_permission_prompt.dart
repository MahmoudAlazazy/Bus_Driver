import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/constants/app_colors.dart';
import '../../data/driver_location_service.dart';
import '../../domain/entities/location_tracking_state.dart';

/// Watches the position stream and, when the phone stops it, tells the driver
/// and offers the one action that puts it back.
///
/// Everything it shows is a dialog over the screen, so the driver's design is
/// untouched: nothing is added to a page, and nothing moves.
class LocationPermissionPrompt extends StatefulWidget {
  const LocationPermissionPrompt({super.key, required this.child, this.service});

  final Widget child;

  /// Injected in tests; the app's own service is used otherwise.
  final DriverLocationService? service;

  @override
  State<LocationPermissionPrompt> createState() =>
      _LocationPermissionPromptState();
}

class _LocationPermissionPromptState extends State<LocationPermissionPrompt> {
  LocationTrackingStatus? _shown;
  bool _open = false;

  DriverLocationService? get _service =>
      widget.service ??
      (GetIt.I.isRegistered<DriverLocationService>()
          ? GetIt.I<DriverLocationService>()
          : null);

  @override
  void initState() {
    super.initState();
    _service?.state.addListener(_onState);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onState());
  }

  @override
  void dispose() {
    _service?.state.removeListener(_onState);
    super.dispose();
  }

  void _onState() {
    final value = _service?.state.value;
    if (!mounted || _open || value == null) return;
    if (value.isLive ||
        value.status == LocationTrackingStatus.starting ||
        value.status == LocationTrackingStatus.idle) {
      _shown = null;
      return;
    }
    final needsAttention =
        value.status == LocationTrackingStatus.denied ||
        value.status == LocationTrackingStatus.serviceOff ||
        value.status == LocationTrackingStatus.failed;
    if (!needsAttention || _shown == value.status) return;
    _shown = value.status;
    _open = true;
    WidgetsBinding.instance.addPostFrameCallback((_) => _explain(value));
  }

  Future<void> _explain(LocationTrackingState value) async {
    final service = _service;
    if (service == null || !mounted) {
      _open = false;
      return;
    }
    final answer = await showDialog<String>(
      context: context,
      builder: (_) => _dialog(value),
    );
    _open = false;
    if (!mounted || answer == null) return;
    switch (answer) {
      case 'allow':
        await _allow(service);
      case 'settings':
        await service.openAppSettings();
      case 'location':
        await service.openLocationSettings();
    }
  }

  Widget _dialog(LocationTrackingState value) {
    final (title, body, action, label) = switch (value.status) {
      LocationTrackingStatus.serviceOff => (
        'لوكيشن الموبايل مقفول',
        'فعّل اللوكيشن من إعدادات الموبايل، عشان الركاب يشوفوا الأتوبيس على الخريطة.',
        'location',
        'افتح إعدادات اللوكيشن',
      ),
      LocationTrackingStatus.failed => (
        'اللوكيشن وقف',
        'بنحاول نشغّله تاني كل شوية. لو فضل واقف افتح الإعدادات وتأكد إن الإذن شغال.'
            '${value.detail.isEmpty ? '' : '\n\n${value.detail}'}',
        'settings',
        'افتح الإعدادات',
      ),
      _ => (
        'اللوكيشن مقفول',
        'موقعك لازم يفضل بيتبعت طول ما التطبيق مفتوح، عشان الركاب يشوفوا الأتوبيس على الخريطة. '
            'من غير الإذن ده الخريطة هتفضل واقفة.',
        value.canAsk ? 'allow' : 'settings',
        value.canAsk ? 'اسمح باللوكيشن' : 'افتح الإعدادات',
      ),
    };
    return Directionality(
      textDirection: TextDirection.rtl,
      child: AlertDialog(
        backgroundColor: AppColors.background,
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
        content: Text(body, style: const TextStyle(height: 1.5)),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('مش دلوقتي'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () => Navigator.of(context).pop(action),
            child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
          ),
        ],
      ),
    );
  }

  Future<void> _allow(DriverLocationService service) async {
    final outcome = await service.requestPermissions();
    if (!mounted) return;
    if (outcome == LocationPermissionOutcome.backgroundMissing) {
      final open = await showDialog<bool>(
        context: context,
        builder: (_) => Directionality(
          textDirection: TextDirection.rtl,
          child: AlertDialog(
            backgroundColor: AppColors.background,
            title: const Text(
              'ناقص إذن واحد',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            content: const Text(
              'عشان اللوكيشن يفضل شغال والتطبيق في الخلفية، اختار "السماح دايماً" '
              'من إعدادات التطبيق في اللوكيشن.',
              style: TextStyle(height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: const Text('مش دلوقتي'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
                onPressed: () => Navigator.of(context).pop(true),
                child: const Text(
                  'افتح الإعدادات',
                  style: TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
        ),
      );
      if (open == true) await service.openAppSettings();
      return;
    }
    if (outcome != LocationPermissionOutcome.granted) return;
    if (await service.batteryExempt()) return;
    if (!mounted || service.batteryPromptShown) return;
    final allow = await showDialog<bool>(
      context: context,
      builder: (_) => Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          backgroundColor: AppColors.background,
          title: const Text(
            'توفير البطارية ممكن يوقف اللوكيشن',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          content: const Text(
            'الموبايل بيقفل التطبيقات اللي شغالة في الخلفية لتوفير البطارية. '
            'اسمح للتطبيق إنه يشتغل في الخلفية عشان اللوكيشن ميتقفلش.',
            style: TextStyle(height: 1.5),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('بعدين'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text(
                'اسمح',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
      ),
    );
    if (!mounted) return;
    if (allow == true) {
      await service.requestBatteryExemption();
    } else {
      await service.requestBatteryExemption(); // remembers he was told
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
