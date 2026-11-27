import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

class NearbyPage extends StatefulWidget {
  const NearbyPage({super.key});

  @override
  State<NearbyPage> createState() => _NearbyPageState();
}

class _NearbyPageState extends State<NearbyPage> {
  bool _loading = false;
  String? _message;
  List<_NearbyFacility> _facilities = [];
  Position? _position;

  Future<void> _findNearby() async {
    setState(() {
      _loading = true;
      _message = null;
      _facilities = [];
    });
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        throw Exception('ফোনের Location/GPS চালু করুন।');
      }
      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied) {
        throw Exception('Nearby হাসপাতাল খুঁজতে Location permission দিন।');
      }
      if (permission == LocationPermission.deniedForever) {
        throw Exception('Settings থেকে অ্যাপের Location permission চালু করুন।');
      }

      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 20),
        ),
      );
      _position = position;
      final query = '[out:json][timeout:25];'
          '(node(around:15000,${position.latitude},${position.longitude})["amenity"~"hospital|clinic"];'
          'way(around:15000,${position.latitude},${position.longitude})["amenity"~"hospital|clinic"];'
          'relation(around:15000,${position.latitude},${position.longitude})["amenity"~"hospital|clinic"];);'
          'out center tags;';
      final response = await http.post(
        Uri.parse('https://overpass-api.de/api/interpreter'),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {'data': query},
      ).timeout(const Duration(seconds: 35));
      if (response.statusCode != 200) {
        throw Exception('Nearby map service এখন সাড়া দিচ্ছে না। পরে আবার চেষ্টা করুন।');
      }
      final decoded = jsonDecode(response.body) as Map<String, dynamic>;
      final elements = (decoded['elements'] as List<dynamic>? ?? []);
      final found = <_NearbyFacility>[];
      final seen = <String>{};
      for (final raw in elements) {
        final item = raw as Map<String, dynamic>;
        final tags = (item['tags'] as Map<String, dynamic>?) ?? {};
        final name = (tags['name:bn'] ?? tags['name'] ?? tags['official_name'] ?? '').toString().trim();
        if (name.isEmpty) continue;
        final lat = (item['lat'] as num?)?.toDouble() ??
            ((item['center'] as Map<String, dynamic>?)?['lat'] as num?)?.toDouble();
        final lon = (item['lon'] as num?)?.toDouble() ??
            ((item['center'] as Map<String, dynamic>?)?['lon'] as num?)?.toDouble();
        if (lat == null || lon == null) continue;
        final key = '${name.toLowerCase()}_${lat.toStringAsFixed(4)}_${lon.toStringAsFixed(4)}';
        if (!seen.add(key)) continue;
        final distance = Geolocator.distanceBetween(position.latitude, position.longitude, lat, lon);
        found.add(_NearbyFacility(
          name: name,
          type: (tags['amenity'] ?? 'healthcare').toString(),
          latitude: lat,
          longitude: lon,
          distanceMeters: distance,
        ));
      }
      found.sort((a, b) => a.distanceMeters.compareTo(b.distanceMeters));
      if (!mounted) return;
      setState(() {
        _facilities = found;
        _message = found.isEmpty
            ? '১৫ কিমির মধ্যে OpenStreetMap-এ নামসহ কোনো হাসপাতাল/ক্লিনিক পাওয়া যায়নি। এর মানে এলাকায় হাসপাতাল নেই—এমন নয়।'
            : null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() => _message = error.toString().replaceFirst('Exception: ', ''));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openDirections(_NearbyFacility facility) async {
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=${facility.latitude},${facility.longitude}&travelmode=driving',
    );
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(18, 18, 18, 10),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('আপনার কাছের হাসপাতাল', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
            const SizedBox(height: 5),
            const Text('আপনার অবস্থান থেকে ১৫ কিমির মধ্যে হাসপাতাল ও ক্লিনিক খুঁজুন।'),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _loading ? null : _findNearby,
                icon: _loading
                    ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.my_location),
                label: Text(_loading ? 'খোঁজা হচ্ছে...' : 'আমার কাছের হাসপাতাল খুঁজুন'),
              ),
            ),
            const SizedBox(height: 8),
            const Text('লোকেশন অনুমতি প্রয়োজন। ফলাফল OpenStreetMap-এর তথ্যের ওপর নির্ভরশীল; সব হাসপাতাল তালিকাভুক্ত নাও থাকতে পারে।', style: TextStyle(fontSize: 11, color: Colors.black54)),
          ]),
        ),
        if (_message != null)
          Padding(padding: const EdgeInsets.all(20), child: Text(_message!, textAlign: TextAlign.center)),
        if (_position != null && _facilities.isNotEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('${_facilities.length}টি জায়গা পাওয়া গেছে • নিকটতম আগে', style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
          ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(14, 8, 14, 16),
            itemCount: _facilities.length,
            itemBuilder: (context, index) {
              final facility = _facilities[index];
              final distance = facility.distanceMeters < 1000
                  ? '${facility.distanceMeters.round()} মিটার'
                  : '${(facility.distanceMeters / 1000).toStringAsFixed(1)} কিমি';
              return Card(
                color: Colors.white,
                elevation: 0.5,
                child: ListTile(
                  leading: const CircleAvatar(child: Icon(Icons.local_hospital)),
                  title: Text(facility.name, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${facility.type == 'hospital' ? 'হাসপাতাল' : 'ক্লিনিক/স্বাস্থ্যকেন্দ্র'} • দূরত্ব: $distance'),
                  trailing: IconButton(
                    tooltip: 'দিকনির্দেশনা',
                    icon: const Icon(Icons.directions),
                    onPressed: () => _openDirections(facility),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _NearbyFacility {
  const _NearbyFacility({
    required this.name,
    required this.type,
    required this.latitude,
    required this.longitude,
    required this.distanceMeters,
  });
  final String name, type;
  final double latitude, longitude, distanceMeters;
}
