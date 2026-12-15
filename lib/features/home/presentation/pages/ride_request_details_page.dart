import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/network/api_client.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_assets.dart';

class RideRequestDetailsPage extends StatefulWidget {
  const RideRequestDetailsPage({
    super.key,
    required this.name,
    required this.location,
    required this.passengers,
    required this.minutes,
    required this.avatarColor,
    this.role = '\u0637\u0627\u0644\u0628',
    this.requestId,
    this.onAccept,
    this.onDecline,
  });

  final String name;
  final String location;
  final int passengers;
  final int minutes;
  final Color avatarColor;
  final String role;

  /// When set, the sheet reads the request from the server so it shows the
  /// pickup, the drop-off and the fare the passenger will actually pay.
  final String? requestId;
  final VoidCallback? onAccept;
  final VoidCallback? onDecline;

  @override
  State<RideRequestDetailsPage> createState() => _RideRequestDetailsPageState();
}

class _RideRequestDetailsPageState extends State<RideRequestDetailsPage> {
  String? _pickup;
  String? _dropoff;
  double? _fare;
  int? _expiresIn;

  @override
  void initState() {
    super.initState();
    if (widget.requestId != null) _load();
  }

  Future<void> _load() async {
    try {
      final data = await GetIt.I<ApiClient>().get('/driver/requests/${widget.requestId}');
      final request = (data['request'] as Map<String, dynamic>?) ?? data;
      final pickup = (request['pickup'] as Map<String, dynamic>?) ?? const {};
      final dropoff = (request['dropoff'] as Map<String, dynamic>?) ?? const {};
      if (!mounted) return;
      setState(() {
        _pickup = pickup['label'] as String?;
        _dropoff = dropoff['label'] as String?;
        final fare = request['fare'];
        _fare = fare is num ? fare.toDouble() : double.tryParse('$fare');
        final expires = request['expires_in_seconds'];
        _expiresIn = expires is num ? expires.toInt() : int.tryParse('$expires');
      });
    } on Exception {
      // The sheet keeps what the list already showed.
    }
  }

  @override
  Widget build(BuildContext context) => Directionality(
    textDirection: TextDirection.rtl,
    child: Material(
      color: Colors.transparent,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              margin: const EdgeInsets.only(bottom: 12),
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            _PassengerHeader(
              name: widget.name,
              avatarColor: widget.avatarColor,
              role: widget.role,
            ),
            const SizedBox(height: 10),
            _TripDetails(location: _pickup ?? widget.location),
            if (_dropoff != null || _fare != null || _expiresIn != null)
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    if (_fare != null)
                      Text('الأجرة ${_fare!.toStringAsFixed(2)} جنيه',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    if (_expiresIn != null)
                      Text('يتبقى $_expiresIn ثانية',
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                  ],
                ),
              ),
          ],
        ),
      ),
    ),
  );
}

class _PassengerHeader extends StatelessWidget {
  const _PassengerHeader({
    required this.name,
    required this.avatarColor,
    required this.role,
  });
  final String name;
  final Color avatarColor;
  final String role;

  @override
  Widget build(BuildContext context) => _Card(
    child: Row(
      children: [
        CircleAvatar(
          radius: 32,
          backgroundColor: avatarColor,
          backgroundImage: AssetImage(
            role == '\u062f\u0643\u062a\u0648\u0631'
                ? AppAssets.doctor
                : AppAssets.student,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            name,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: const Color(0xFFFFC58F),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            children: [
              Icon(Icons.school_rounded, size: 20, color: AppColors.text),
              SizedBox(width: 6),
              Text(role, style: TextStyle(fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ],
    ),
  );
}

class _TripDetails extends StatelessWidget {
  const _TripDetails({required this.location});
  final String location;

  @override
  Widget build(BuildContext context) => _Card(
    child: Column(
      children: [
        _InfoRow(
          icon: Icons.location_on_rounded,
          title: '\u0627\u0644\u0645\u0648\u0642\u0639 \u0627\u0644\u062d\u0627\u0644\u064a',
          value: location,
        ),
        const Divider(height: 22),
        const _InfoRow(
          icon: Icons.flag_rounded,
          title: '\u0627\u0644\u0648\u062c\u0647\u0629',
          value: '\u0628\u0648\u0627\u0628\u0629 \u0627\u0644\u062c\u0627\u0645\u0639\u0629 \u0627\u0644\u0631\u0626\u064a\u0633\u064a\u0629',
        ),
      ],
    ),
  );
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.title,
    required this.value,
  });
  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: AppColors.primary, size: 29),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w900)),
            const SizedBox(height: 3),
            Text(value, style: const TextStyle(fontWeight: FontWeight.w700)),
          ],
        ),
      ),
    ],
  );
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFFFFBF7),
      borderRadius: BorderRadius.circular(18),
      boxShadow: const [BoxShadow(color: Color(0x12000000), blurRadius: 8)],
    ),
    child: child,
  );
}
