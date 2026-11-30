import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../l10n/app_text.dart';
import '../models/shop.dart';
import '../theme/app_theme.dart';

/// Maps inside MotoScan, from OpenStreetMap (free, no key). They only ever
/// show a shop's pin: buyers' locations are never asked for or shown.
abstract final class ShopMaps {
  /// Widget tests turn this off so no map pictures are downloaded.
  static bool loadTiles = true;

  /// Where the seller's location picker starts when the shop has no pin yet:
  /// the whole Philippines.
  static const philippines = LatLng(12.8797, 121.7740);

  /// How much of the area around a shop the maps show: about 50 meters
  /// across, so the shop's own street and neighbours are clear.
  static const viewMeters = 50.0;

  /// Closest zoom: OpenStreetMap draws up to 19; beyond that its pictures
  /// are enlarged.
  static const maxZoom = 21.0;

  /// The camera that shows [viewMeters] around [point], whatever the screen
  /// size.
  static CameraFit around(LatLng point, {double meters = viewMeters}) {
    const metersPerDegree = 111320.0;
    final half = meters / 2;
    final dLat = half / metersPerDegree;
    final dLng =
        half / (metersPerDegree * math.cos(point.latitude * math.pi / 180));
    return CameraFit.bounds(
      bounds: LatLngBounds(
        LatLng(point.latitude - dLat, point.longitude - dLng),
        LatLng(point.latitude + dLat, point.longitude + dLng),
      ),
      maxZoom: maxZoom,
    );
  }
}

/// A map showing one shop's pin.
class ShopPinMap extends StatelessWidget {
  const ShopPinMap({
    required this.point,
    this.interactive = true,
    this.zoom = 16,
    this.controller,
    super.key,
  });

  final LatLng point;
  final bool interactive;
  final double zoom;
  final MapController? controller;

  @override
  Widget build(BuildContext context) {
    return FlutterMap(
      mapController: controller,
      options: MapOptions(
        initialCenter: point,
        initialZoom: zoom,
        initialCameraFit: ShopMaps.around(point),
        minZoom: 4,
        maxZoom: ShopMaps.maxZoom,
        interactionOptions: InteractionOptions(
          flags: interactive ? InteractiveFlag.all : InteractiveFlag.none,
        ),
      ),
      children: [
        if (ShopMaps.loadTiles) const _OsmTiles(),
        MarkerLayer(
          markers: [
            Marker(
              point: point,
              width: 48,
              height: 48,
              alignment: Alignment.topCenter,
              child: const _ShopPin(),
            ),
          ],
        ),
        const _OsmAttribution(),
      ],
    );
  }
}

class _OsmTiles extends StatelessWidget {
  const _OsmTiles();

  @override
  Widget build(BuildContext context) {
    return TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
      // Closer than 19, the most detailed pictures are enlarged.
      maxNativeZoom: 19,
      maxZoom: ShopMaps.maxZoom,
      userAgentPackageName: 'com.example.flutter_application_1',
    );
  }
}

/// OpenStreetMap asks for this credit on every map.
class _OsmAttribution extends StatelessWidget {
  const _OsmAttribution();

  @override
  Widget build(BuildContext context) {
    return const Align(
      alignment: Alignment.bottomRight,
      child: Padding(
        padding: EdgeInsets.all(4),
        child: DecoratedBox(
          decoration: BoxDecoration(color: Color(0xCCFFFFFF)),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4, vertical: 1),
            child: Text(
              '© OpenStreetMap contributors',
              style: TextStyle(fontSize: 9, color: AppColors.inkSoft),
            ),
          ),
        ),
      ),
    );
  }
}

class _ShopPin extends StatelessWidget {
  const _ShopPin();

  @override
  Widget build(BuildContext context) {
    return const Icon(
      Icons.location_on_rounded,
      key: ValueKey('shop-map-pin'),
      size: 48,
      color: AppColors.primary,
      shadows: [Shadow(color: Color(0x55000000), blurRadius: 6)],
    );
  }
}

/// Shop page card: a small map with the shop's pin, the address, and buttons
/// to open the full map or copy the address.
class ShopLocationCard extends StatelessWidget {
  const ShopLocationCard({required this.shop, super.key});

  final Shop shop;

  @override
  Widget build(BuildContext context) {
    final point = LatLng(shop.latitude!, shop.longitude!);
    void openMap() => Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => ShopMapPage(shop: shop)));
    return Container(
      key: const ValueKey('shop-location-card'),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppText(
            'Shop location',
            style: TextStyle(
              color: AppColors.ink,
              fontSize: 17,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: SizedBox(
              height: 170,
              child: Stack(
                children: [
                  ShopPinMap(point: point, interactive: false),
                  // The small map is a preview: tapping opens the full map.
                  Positioned.fill(
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        key: const ValueKey('open-shop-map'),
                        onTap: openMap,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),
          _AddressRow(address: shop.location),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: FilledButton.tonalIcon(
              key: const ValueKey('view-shop-map'),
              onPressed: openMap,
              icon: const Icon(Icons.map_outlined, size: 18),
              label: const AppText('View full map'),
            ),
          ),
        ],
      ),
    );
  }
}

class _AddressRow extends StatelessWidget {
  const _AddressRow({required this.address});

  final String address;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Icon(Icons.place_outlined, size: 18, color: AppColors.muted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            address,
            style: const TextStyle(color: AppColors.inkSoft, fontSize: 14),
          ),
        ),
        TextButton.icon(
          key: const ValueKey('copy-shop-address'),
          onPressed: () async {
            await Clipboard.setData(ClipboardData(text: address));
            if (!context.mounted) return;
            ScaffoldMessenger.of(context)
                .showSnackBar(SnackBar(content: AppText('Address copied')));
          },
          icon: const Icon(Icons.copy_rounded, size: 16),
          label: const AppText('Copy'),
        ),
      ],
    );
  }
}

/// Full-screen map with only the shop's pin.
class ShopMapPage extends StatefulWidget {
  const ShopMapPage({required this.shop, super.key});

  final Shop shop;

  @override
  State<ShopMapPage> createState() => _ShopMapPageState();
}

class _ShopMapPageState extends State<ShopMapPage> {
  final _controller = MapController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shop = widget.shop;
    final point = LatLng(shop.latitude!, shop.longitude!);
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        title: Text(shop.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                ShopPinMap(
                  key: const ValueKey('shop-map-page'),
                  point: point,
                  controller: _controller,
                ),
                Positioned(
                  right: 12,
                  top: 12,
                  child: FloatingActionButton.small(
                    key: const ValueKey('recenter-shop-map'),
                    heroTag: null,
                    tooltip: tr('Back to the shop'),
                    backgroundColor: AppColors.surface,
                    foregroundColor: AppColors.primary,
                    onPressed: () =>
                        _controller.fitCamera(ShopMaps.around(point)),
                    child: const Icon(Icons.storefront_rounded),
                  ),
                ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: _AddressRow(address: shop.location),
            ),
          ),
        ],
      ),
    );
  }
}

/// The seller places their shop's pin: move the map so the pin in the
/// middle is on the shop, or tap "Use my current location" while inside the
/// shop. Returns the chosen spot, or null when cancelled.
class ShopLocationPicker extends StatefulWidget {
  const ShopLocationPicker({this.initial, this.locate, super.key});

  final LatLng? initial;

  /// Finds where the phone is now; swappable for tests.
  final Future<LatLng> Function()? locate;

  @override
  State<ShopLocationPicker> createState() => _ShopLocationPickerState();
}

class _ShopLocationPickerState extends State<ShopLocationPicker>
    with WidgetsBindingObserver {
  final _controller = MapController();
  late LatLng _center = widget.initial ?? ShopMaps.philippines;

  /// True until the phone's position is found (only for a shop with no pin
  /// yet, which is located automatically).
  late bool _locating = widget.initial == null;
  LocationException? _problem;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // A shop with no pin yet: find where the phone is straight away, so
    // the pin lands on the shop instead of the whole Philippines.
    if (widget.initial == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _locate());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  /// Back from Android's Location or app settings: try again.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _problem != null && !_locating) {
      _locate();
    }
  }

  Future<void> _locate() async {
    setState(() {
      _locating = true;
      _problem = null;
    });
    try {
      final here = await (widget.locate ?? currentPhoneLocation)();
      if (!mounted) return;
      _controller.fitCamera(ShopMaps.around(here));
      setState(() => _center = here);
    } on LocationException catch (error) {
      if (mounted) setState(() => _problem = error);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  Future<void> _fixProblem() async {
    switch (_problem?.kind) {
      case LocationProblem.serviceOff:
        await Geolocator.openLocationSettings();
      case LocationProblem.deniedForever:
        await Geolocator.openAppSettings();
      default:
        await _locate();
    }
  }

  @override
  Widget build(BuildContext context) {
    final problem = _problem;
    return Scaffold(
      backgroundColor: AppColors.paper,
      appBar: AppBar(
        backgroundColor: AppColors.paper,
        foregroundColor: AppColors.ink,
        title: const AppText('Set shop location'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              alignment: Alignment.center,
              children: [
                FlutterMap(
                  key: const ValueKey('shop-location-picker'),
                  mapController: _controller,
                  options: MapOptions(
                    initialCenter: _center,
                    initialZoom: 5.5,
                    initialCameraFit: widget.initial == null
                        ? null
                        : ShopMaps.around(widget.initial!),
                    minZoom: 4,
                    maxZoom: ShopMaps.maxZoom,
                    onPositionChanged: (camera, _) => _center = camera.center,
                  ),
                  children: [
                    if (ShopMaps.loadTiles) const _OsmTiles(),
                    const _OsmAttribution(),
                  ],
                ),
                // The pin stays in the middle; the map moves under it.
                const IgnorePointer(
                  child: Padding(
                    padding: EdgeInsets.only(bottom: 48),
                    child: _ShopPin(),
                  ),
                ),
                if (_locating)
                  const Positioned.fill(
                    child: ColoredBox(
                      key: ValueKey('finding-location'),
                      color: Color(0xEEF7F5F0),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 14),
                            AppText(
                              'Finding your location…',
                              style: TextStyle(
                                color: AppColors.ink,
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4),
                            AppText(
                              'Stay inside your shop for the best pin.',
                              style: TextStyle(
                                color: AppColors.muted,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (problem != null) ...[
                    Text(
                      tr(problem.message),
                      key: const ValueKey('location-error'),
                      style: const TextStyle(
                        color: AppColors.danger,
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    FilledButton.tonalIcon(
                      key: const ValueKey('fix-location'),
                      onPressed: _fixProblem,
                      icon: Icon(
                        problem.kind == LocationProblem.serviceOff
                            ? Icons.location_on_outlined
                            : problem.kind == LocationProblem.deniedForever
                            ? Icons.settings_outlined
                            : Icons.my_location_rounded,
                        size: 18,
                      ),
                      label: AppText(switch (problem.kind) {
                        LocationProblem.serviceOff => 'Turn on Location',
                        LocationProblem.deniedForever => 'Open app settings',
                        _ => 'Try again',
                      }),
                    ),
                    const SizedBox(height: 10),
                  ] else
                    const Padding(
                      padding: EdgeInsets.only(bottom: 10),
                      child: AppText(
                        'The pin is where your phone is now. If it is a bit '
                        'off, move the map until the pin is on your shop.',
                        style: TextStyle(color: AppColors.muted, fontSize: 13),
                      ),
                    ),
                  if (problem == null)
                    OutlinedButton.icon(
                      key: const ValueKey('use-current-location'),
                      onPressed: _locating ? null : _locate,
                      icon: const Icon(Icons.my_location_rounded, size: 18),
                      label: const AppText('Find my location again'),
                    ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    key: const ValueKey('save-shop-location'),
                    onPressed: _locating
                        ? null
                        : () => Navigator.of(context).pop(_center),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const AppText('Save this location'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Why the phone's position could not be found.
enum LocationProblem { serviceOff, denied, deniedForever, failed }

class LocationException implements Exception {
  const LocationException(this.message, [this.kind = LocationProblem.failed]);
  final String message;
  final LocationProblem kind;
}

/// The phone's position, used only when a seller sets their shop's pin.
/// Android asks the seller for permission the first time.
Future<LatLng> currentPhoneLocation() async {
  if (!await Geolocator.isLocationServiceEnabled()) {
    throw const LocationException(
      'Location is off. Turn it on so the app can pin your shop.',
      LocationProblem.serviceOff,
    );
  }
  var permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever) {
    throw const LocationException(
      'Location is blocked for MotoScan. Allow it in the app settings, or '
      'move the map to your shop.',
      LocationProblem.deniedForever,
    );
  }
  if (permission == LocationPermission.denied) {
    throw const LocationException(
      'Location permission was not allowed. Move the map to your shop '
      'instead.',
      LocationProblem.denied,
    );
  }
  try {
    final position = await Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        timeLimit: Duration(seconds: 20),
      ),
    );
    return LatLng(position.latitude, position.longitude);
  } catch (_) {
    throw const LocationException(
      'Could not find your location. Move the map to your shop instead.',
    );
  }
}
