import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart' as latlng;
import 'package:shahen/main.dart';

class TrackingMap extends StatelessWidget {
  final String orderId;
  final double latitude;
  final double longitude;

  const TrackingMap({
    super.key,
    required this.orderId,
    required this.latitude,
    required this.longitude,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: isArabicNotifier,
      builder: (context, isArabic, child) {
        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            appBar: AppBar(
              title: Text(
                isArabic ? 'تتبع الشحنة #$orderId' : 'Track Shipment #$orderId',
                style: const TextStyle(color: Colors.white, fontSize: 27, fontWeight: FontWeight.w300),
              ),
              centerTitle: true,
              backgroundColor: const Color.fromARGB(255, 2, 36, 68),
              iconTheme: const IconThemeData(color: Color.fromARGB(255, 212, 175, 55)),
            ),
            body: FlutterMap(
              options: MapOptions(
                initialCenter: latlng.LatLng(latitude, longitude),
                initialZoom: 13.0,
                minZoom: 3.0,
                maxZoom: 18.0,
                interactionOptions: const InteractionOptions(flags: InteractiveFlag.all),
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png',
                  subdomains: const ['a', 'b', 'c'],
                  userAgentPackageName: 'com.example.shahen',
                  maxZoom: 19,
                  errorTileCallback: (tile, error, stackTrace) {
                    print('Tile loading error: $error');
                  },
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: latlng.LatLng(latitude, longitude),
                      width: 40,
                      height: 40,
                      child: const Icon(
                        Icons.location_pin,
                        color: Color.fromARGB(255, 212, 175, 55),
                        size: 40,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}