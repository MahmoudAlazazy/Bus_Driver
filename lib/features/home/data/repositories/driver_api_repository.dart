import '../../../../core/network/api_client.dart';
import '../../../chat/domain/entities/chat_thread.dart';
import '../../../notifications/domain/entities/driver_notification.dart';
import '../../../profile/domain/entities/past_ride.dart';
import '../../domain/entities/driver_home.dart';
import '../../domain/entities/route_station.dart';
import '../../domain/repositories/driver_repository.dart';

/// Everything the driver screens need, read from the Wasalni API. Numbers are
/// read as number-or-string so a numeric column that arrives as text cannot
/// crash a cast.
final class DriverApiRepository implements DriverRepository {
  DriverApiRepository(this._api);

  final ApiClient _api;

  @override
  Future<DriverHome> home() async {
    final data = await _api.get('/driver/home');
    final today = (data['today'] as Map<String, dynamic>?) ?? const {};
    final location = (data['location'] as Map<String, dynamic>?) ?? const {};
    final trip = data['current_trip'] as Map<String, dynamic>?;
    final requests = (data['incoming_requests'] as List<dynamic>? ?? const []);
    return DriverHome(
      isOnline: data['is_online'] == true,
      tripsToday: _whole(today['trips']),
      passengersToday: _whole(today['passengers']),
      unreadNotifications: _whole(data['unread_notifications']),
      totalTrips: _whole(data['total_trips']),
      rating: _number(data['rating']),
      lat: _number(location['lat']),
      lng: _number(location['lng']),
      currentTrip: trip == null ? null : _trip(trip),
      incomingRequests: requests.map((raw) => _request(raw as Map<String, dynamic>)).toList(),
    );
  }

  @override
  Future<bool> setOnline(bool online) async {
    final data = await _api.patch('/driver/status', body: {'is_online': online});
    return data['is_online'] == true;
  }

  @override
  Future<void> pushLocation({
    required double lat,
    required double lng,
    double? heading,
    double? speedMps,
  }) async {
    await _api.post('/driver/location', body: {
      'lat': lat,
      'lng': lng,
      if (heading != null) 'heading': heading,
      if (speedMps != null) 'speed_mps': speedMps,
    });
  }

  @override
  Future<void> answerRequest(String requestId, {required bool accept}) async {
    await _api.post(
      '/driver/requests/$requestId/${accept ? 'accept' : 'decline'}',
    );
  }

  @override
  Future<List<ChatThread>> threads() async {
    final data = await _api.get('/threads');
    final items = (data['items'] as List<dynamic>? ?? const []);
    return items.map((raw) {
      final json = raw as Map<String, dynamic>;
      final other = (json['other'] as Map<String, dynamic>?) ?? const {};
      final last = json['last_message'];
      final lastText = last is Map<String, dynamic>
          ? _text(last['body'])
          : (last is String ? last : null);
      return ChatThread(
        id: _text(json['id']),
        otherName: _text(other['full_name']),
        unread: _whole(json['unread']),
        lastMessage: lastText,
        lastMessageAt: DateTime.tryParse((json['last_message_at'] as String?) ?? ''),
      );
    }).toList();
  }

  @override
  Future<List<ChatMessage>> threadMessages(String threadId) async {
    final data = await _api.get('/threads/$threadId/messages');
    final items = (data['items'] as List<dynamic>? ?? const []);
    return items
        .map((raw) => _message(raw as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ChatMessage> sendMessage(String threadId, String body) async {
    final data = await _api.post('/threads/$threadId/messages', body: {'body': body});
    return _message((data['data'] as Map<String, dynamic>?) ?? data);
  }

  @override
  Future<void> markThreadRead(String threadId) async {
    await _api.post('/threads/$threadId/read');
  }

  ChatMessage _message(Map<String, dynamic> json) => ChatMessage(
    id: _text(json['id']),
    body: _text(json['body']),
    mine: json['mine'] == true,
    sentAt: DateTime.tryParse((json['sent_at'] as String?) ?? ''),
  );

  @override
  Future<List<RouteStation>> routeStations(String routeId) async {
    final data = await _api.get('/routes/$routeId');
    final stations = ((data['route'] as Map<String, dynamic>?)?['stations'] as List<dynamic>?) ??
        (data['stations'] as List<dynamic>? ?? const []);
    return stations
        .map((raw) {
          final json = raw as Map<String, dynamic>;
          return RouteStation(
            name: _text(json['name']),
            lat: _number(json['lat']) ?? 0,
            lng: _number(json['lng']) ?? 0,
            sequence: _whole(json['sequence']),
          );
        })
        .where((station) => station.lat != 0 && station.lng != 0)
        .toList();
  }

  @override
  Future<List<DriverNotification>> notifications() async {
    final data = await _api.get('/notifications');
    final items = (data['items'] as List<dynamic>? ?? const []);
    return items.map((raw) {
      final json = raw as Map<String, dynamic>;
      return DriverNotification(
        id: _text(json['id']),
        title: _text(json['title']),
        body: _text(json['body']),
        type: _text(json['type']),
        read: json['read_at'] != null,
        createdAt: DateTime.tryParse((json['created_at'] as String?) ?? ''),
        minutesAgo: json['minutes_ago'] == null ? null : _whole(json['minutes_ago']),
      );
    }).toList();
  }

  @override
  Future<void> markRead(String notificationId) async {
    await _api.post('/notifications/$notificationId/read');
  }

  @override
  Future<void> markAllRead() async {
    await _api.post('/notifications/read-all');
  }

  @override
  Future<List<PastRide>> pastRides({int page = 1}) async {
    final data = await _api.get('/driver/past-rides', query: {'page': '$page'});
    final items = (data['items'] as List<dynamic>? ?? const []);
    return items.map((raw) => _pastRide(raw as Map<String, dynamic>)).toList();
  }

  @override
  Future<void> startTrip(String tripId) async {
    await _api.post('/driver/trips/$tripId/start');
  }

  @override
  Future<void> completeTrip(String tripId) async {
    await _api.post('/driver/trips/$tripId/complete');
  }

  PastRide _pastRide(Map<String, dynamic> raw) {
    final route = (raw['route'] as Map<String, dynamic>?) ?? const {};
    final riders = (raw['riders'] as List<dynamic>? ?? const []);
    return PastRide(
      id: _text(raw['id']),
      routeName: _text(route['name']),
      routeCode: _text(route['code']),
      seatsTaken: _whole(raw['seats_taken']),
      seatsTotal: _whole(raw['seats_total']),
      startedAt: DateTime.tryParse((raw['started_at'] as String?) ?? ''),
      endedAt: DateTime.tryParse((raw['ended_at'] as String?) ?? ''),
      riders: riders.map((r) => _rider(r as Map<String, dynamic>)).toList(),
    );
  }

  PastRider _rider(Map<String, dynamic> raw) {
    final passenger = (raw['passenger'] as Map<String, dynamic>?) ?? const {};
    final pickup = (raw['pickup'] as Map<String, dynamic>?) ?? const {};
    return PastRider(
      name: _text(passenger['full_name']),
      pickupLabel: _text(pickup['label']),
      isStudent: _text(passenger['role']) != 'admin',
    );
  }

  DriverTrip _trip(Map<String, dynamic> raw) {
    final route = (raw['route'] as Map<String, dynamic>?) ?? const {};
    final vehicle = (raw['vehicle'] as Map<String, dynamic>?) ?? const {};
    final total = _whole(raw['seats_total']);
    return DriverTrip(
      id: _text(raw['id']),
      status: _text(raw['status']),
      routeId: _text(route['id']),
      routeName: _text(route['name']),
      routeCode: _text(route['code']),
      plate: _text(vehicle['plate_number']),
      seatsTotal: total,
      seatsTaken: _whole(raw['seats_taken']),
      startedAt: raw['started_at'] as String?,
    );
  }

  IncomingRequest _request(Map<String, dynamic> raw) {
    final passenger = (raw['passenger'] as Map<String, dynamic>?) ?? const {};
    final pickup = (raw['pickup'] as Map<String, dynamic>?) ?? const {};
    final dropoff = (raw['dropoff'] as Map<String, dynamic>?) ?? const {};
    return IncomingRequest(
      id: _text(raw['id']),
      passengerName: _text(passenger['full_name']),
      pickupLabel: _text(pickup['label']),
      dropoffLabel: dropoff['label'] as String?,
      passengersCount: _whole(raw['passengers_count'], fallback: 1),
      fare: _number(raw['fare']),
      minutesAgo: _whole(raw['minutes_ago']),
      expiresInSeconds: raw['expires_in_seconds'] == null
          ? null
          : _whole(raw['expires_in_seconds']),
    );
  }

  static double? _number(Object? raw) {
    if (raw is num) return raw.toDouble();
    if (raw is String) return double.tryParse(raw.trim());
    return null;
  }

  static int _whole(Object? raw, {int fallback = 0}) {
    final value = _number(raw);
    return value?.round() ?? fallback;
  }

  static String _text(Object? raw) => raw is String ? raw : '';
}
