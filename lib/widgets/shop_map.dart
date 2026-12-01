import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart' as gm;
import 'package:latlong2/latlong.dart';

import '../data/misamis_occidental_places.dart';
import '../data/pin_address.dart';
import '../data/shop_address.dart';
import '../l10n/app_text.dart';
import '../models/shop.dart';
import '../theme/app_theme.dart';
import 'google_maps_loader_io.dart'
    if (dart.library.js_interop) 'google_maps_loader_web.dart';

/// Maps inside MotoScan. With a Google Maps key (passed when building:
/// --dart-define=GOOGLE_MAPS_API_KEY=...) they are real Google Maps;
/// without one, the free OpenStreetMap street map. Either way they only
/// ever show a shop's pin: buyers' locations are never asked for or shown.
abstract final class ShopMaps {
  static const googleMapsApiKey = String.fromEnvironment('GOOGLE_MAPS_API_KEY');

  /// Real Google Maps when a key was given.
  static bool get useGoogle => googleMapsApiKey.isNotEmpty;

  /// Widget tests turn this off so no map pictures are downloaded.
  static bool loadTiles = true;

  /// Where the seller's location picker starts when the shop has no pin yet:
  /// the whole Philippines.
  static const philippines = LatLng(12.8797, 121.7740);

  /// The closest zoom where the street map is still sharp: every road, lane
  /// and street name is clear. (OpenStreetMap has no more detail beyond
  /// it; zooming further would only blur the roads.) Maps open at it and do
  /// not zoom in further.
  static const shopZoom = 19.0;
  static const maxZoom = shopZoom;
}

/// Moves a shop map, whichever kind it is.
class ShopMapController {
  ShopMapController({MapController? osm}) : osm = osm ?? MapController();

  /// The free map's controller (also used by widget tests).
  final MapController osm;
  gm.GoogleMapController? _google;

  void moveTo(LatLng point, {double zoom = ShopMaps.shopZoom}) {
    final google = _google;
    if (google != null) {
      google.animateCamera(
        gm.CameraUpdate.newLatLngZoom(
          gm.LatLng(point.latitude, point.longitude),
          zoom,
        ),
      );
      return;
    }
    try {
      osm.move(point, zoom);
    } catch (_) {
      // The map is not on screen yet.
    }
  }

  void dispose() {
    _google?.dispose();
    osm.dispose();
  }
}

/// A shop map: Google Maps when a key is set up, otherwise the free street
/// map. Shows only [pin] (if any): never the viewer's own location.
class ShopMapView extends StatelessWidget {
  const ShopMapView({
    required this.center,
    required this.zoom,
    this.pin,
    this.interactive = true,
    this.onTap,
    this.controller,
    super.key,
  });

  final LatLng center;
  final double zoom;
  final LatLng? pin;
  final bool interactive;
  final ValueChanged<LatLng>? onTap;
  final ShopMapController? controller;

  @override
  Widget build(BuildContext context) {
    if (!ShopMaps.useGoogle) return _freeMap();
    return FutureBuilder<void>(
      future: loadGoogleMaps(ShopMaps.googleMapsApiKey),
      builder: (context, snapshot) {
        // Google Maps could not load (e.g. a bad key): the free map instead.
        if (snapshot.hasError) return _freeMap();
        if (snapshot.connectionState != ConnectionState.done) {
          return const ColoredBox(color: AppColors.surfaceMuted);
        }
        return _googleMap();
      },
    );
  }

  Widget _googleMap() {
    final pin = this.pin;
    return gm.GoogleMap(
      key: const ValueKey('google-shop-map'),
      initialCameraPosition: gm.CameraPosition(
        target: gm.LatLng(center.latitude, center.longitude),
        zoom: zoom,
      ),
      markers: {
        if (pin != null)
          gm.Marker(
            markerId: const gm.MarkerId('shop'),
            position: gm.LatLng(pin.latitude, pin.longitude),
            icon: gm.BitmapDescriptor.defaultMarkerWithHue(
              gm.BitmapDescriptor.hueOrange,
            ),
          ),
      },
      // Only the shop: no "my location" dot or button, and no buttons
      // that send people out to the Google Maps app.
      myLocationEnabled: false,
      myLocationButtonEnabled: false,
      mapToolbarEnabled: false,
      compassEnabled: interactive,
      zoomControlsEnabled: interactive,
      zoomGesturesEnabled: interactive,
      scrollGesturesEnabled: interactive,
      // One finger moves the map, two fingers pinch to zoom. No rotating
      // or tilting, so a pinch never turns the map by accident.
      rotateGesturesEnabled: false,
      tiltGesturesEnabled: false,
      // On the web Google asks for two fingers to move the map; "greedy"
      // lets one finger move it.
      webGestureHandling: interactive
          ? gm.WebGestureHandling.greedy
          : gm.WebGestureHandling.none,
      // The map gets every touch, even inside a scrolling page.
      gestureRecognizers: interactive
          ? {Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new)}
          : const {},
      liteModeEnabled: !interactive,
      buildingsEnabled: true,
      onTap: onTap == null
          ? null
          : (point) => onTap!(LatLng(point.latitude, point.longitude)),
      onMapCreated: (google) => controller?._google = google,
    );
  }

  Widget _freeMap() {
    final pin = this.pin;
    return FlutterMap(
      mapController: controller?.osm,
      options: MapOptions(
        initialCenter: center,
        initialZoom: zoom,
        minZoom: 4,
        maxZoom: ShopMaps.maxZoom,
        interactionOptions: InteractionOptions(
          // One finger moves the map, two fingers pinch to zoom (no
          // rotating, so a pinch never turns the map).
          flags: interactive
              ? InteractiveFlag.drag |
                    InteractiveFlag.flingAnimation |
                    InteractiveFlag.pinchZoom |
                    InteractiveFlag.doubleTapZoom |
                    InteractiveFlag.scrollWheelZoom
              : InteractiveFlag.none,
        ),
        onTap: onTap == null ? null : (_, point) => onTap!(point),
      ),
      children: [
        if (ShopMaps.loadTiles) const _OsmTiles(),
        if (pin != null)
          MarkerLayer(
            markers: [
              Marker(
                point: pin,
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

/// A map showing one shop's pin.
class ShopPinMap extends StatelessWidget {
  const ShopPinMap({
    required this.point,
    this.interactive = true,
    this.zoom = ShopMaps.shopZoom,
    this.controller,
    super.key,
  });

  final LatLng point;
  final bool interactive;
  final double zoom;
  final ShopMapController? controller;

  @override
  Widget build(BuildContext context) {
    return ShopMapView(
      center: point,
      zoom: zoom,
      pin: point,
      interactive: interactive,
      controller: controller,
    );
  }
}

class _OsmTiles extends StatelessWidget {
  const _OsmTiles();

  @override
  Widget build(BuildContext context) {
    return TileLayer(
      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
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
  final _controller = ShopMapController();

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
                    onPressed: () => _controller.moveTo(point),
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

/// The shop's pin and the address there.
class PickedShopLocation {
  const PickedShopLocation(this.point, this.address);
  final LatLng point;
  final ShopAddress address;
}

/// The seller places their shop's pin: the phone's location is found
/// automatically (or the seller taps the map where the shop is). The address
/// at the pin is found automatically; only when it cannot be found does the
/// seller choose it. Returns the pin and address, or null when cancelled.
class ShopLocationPicker extends StatefulWidget {
  const ShopLocationPicker({
    this.initial,
    this.locate,
    this.lookUpAddress,
    super.key,
  });

  final LatLng? initial;

  /// Finds the address at the pin, shown under the map; swappable for tests.
  final PinAddressLookup? lookUpAddress;

  /// Finds where the phone is now; swappable for tests.
  final Future<LatLng> Function()? locate;

  @override
  State<ShopLocationPicker> createState() => _ShopLocationPickerState();
}

class _ShopLocationPickerState extends State<ShopLocationPicker>
    with WidgetsBindingObserver {
  final _controller = ShopMapController();

  /// The shop's spot. Once found (or already saved) it stays put: dragging
  /// only moves the map around it.
  late LatLng? _pin = widget.initial;

  /// True until the phone's position is found (only for a shop with no pin
  /// yet, which is located automatically).
  late bool _locating = widget.initial == null;
  LocationException? _problem;

  /// The address at [_pin]; null while it is being looked up.
  PinAddress? _address;
  LatLng? _addressFor;

  /// Chosen by the seller when the address at the pin is not fully known.
  String? _manualCity;
  String? _manualBarangay;
  final _manualPurok = TextEditingController();
  int _manualRevision = 0;

  /// The address could not be fully found here: the seller must choose it.
  bool get _needsManual {
    final found = _address;
    if (found == null || found.outsideProvince) return false;
    final address = found.address;
    return address == null || address.city == null || address.barangay == null;
  }

  /// The address saved with the pin, or null while it is not known yet.
  ShopAddress? get _finalAddress {
    final found = _address;
    if (found == null || found.outsideProvince) return null;
    if (!_needsManual) return found.address;
    if (_manualCity == null || _manualBarangay == null) return null;
    return ShopAddress(
      purok: _manualPurok.text,
      barangay: _manualBarangay,
      city: _manualCity,
    );
  }

  /// Looks up the address at [pin], shown under the map.
  Future<void> _lookUpAddress(LatLng pin) async {
    if (_addressFor == pin) return;
    setState(() {
      _addressFor = pin;
      _address = null;
    });
    final found = await (widget.lookUpAddress ?? lookUpPinAddress)(pin);
    // Ignore an answer for a pin that has moved since.
    if (!mounted || _addressFor != pin) return;
    setState(() {
      _address = found;
      // Start the seller's choice from whatever was found.
      final partial = found.address;
      _manualRevision++;
      _manualCity = partial?.city;
      _manualBarangay = partial?.barangay;
      _manualPurok.text = partial?.purok ?? '';
    });
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (widget.initial case final initial?) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _lookUpAddress(initial),
      );
    }
    // A shop with no pin yet: find where the phone is straight away.
    if (widget.initial == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _locate());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    _manualPurok.dispose();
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
      setState(() => _pin = here);
      _controller.moveTo(here);
      _lookUpAddress(here);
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

  /// Without a GPS pinpoint, the seller taps the map to place the pin.
  void _placeByHand(LatLng point) {
    if (_locating || _pin != null) return;
    setState(() => _pin = point);
    _lookUpAddress(point);
  }

  /// The address at the pin, or why it is not known.
  Widget _addressLine() {
    final found = _address;
    final address = found?.address;
    final String text;
    var problem = false;
    if (found == null) {
      text = tr('Finding the address…');
    } else if (found.outsideProvince) {
      text = tr('This pin is outside Misamis Occidental.');
      problem = true;
    } else if (_needsManual) {
      text = tr(
        'We could not find the full address here. Please choose it below.',
      );
    } else if (address == null) {
      text = '';
    } else {
      text = address.format();
    }
    return Container(
      key: const ValueKey('pin-address'),
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: problem ? const Color(0xFFFDECEA) : AppColors.primarySoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          found == null
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Icon(
                  problem ? Icons.error_outline : Icons.place_rounded,
                  size: 18,
                  color: problem ? AppColors.danger : AppColors.primary,
                ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                color: problem ? AppColors.danger : AppColors.ink,
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// City, barangay and purok, chosen by the seller only when they could not
  /// be found at the pin.
  Widget _manualAddress() {
    final barangays = _manualCity == null
        ? const <String>[]
        : misamisOccidentalBarangays[_manualCity]!;
    InputDecoration field(Widget label, {String? hint}) => InputDecoration(
      label: label,
      hintText: hint,
      isDense: true,
      border: const OutlineInputBorder(),
    );
    Widget required(String text) => Text.rich(
      TextSpan(
        text: tr(text),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: AppColors.danger),
          ),
        ],
      ),
    );
    return Column(
      key: const ValueKey('manual-address'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey('manual-city-$_manualRevision'),
          initialValue: _manualCity,
          isExpanded: true,
          menuMaxHeight: 360,
          decoration: field(required('City / Municipality')),
          items: [
            for (final city in misamisOccidentalBarangays.keys)
              DropdownMenuItem(value: city, child: Text(city)),
          ],
          onChanged: (city) => setState(() {
            if (city != _manualCity) _manualBarangay = null;
            _manualCity = city;
          }),
        ),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          key: ValueKey('manual-barangay-$_manualCity-$_manualRevision'),
          initialValue: _manualBarangay,
          isExpanded: true,
          menuMaxHeight: 360,
          decoration: field(
            required('Barangay'),
            hint: _manualCity == null ? tr('Choose the city first') : null,
          ),
          items: [
            for (final barangay in barangays)
              DropdownMenuItem(value: barangay, child: Text(barangay)),
          ],
          onChanged: _manualCity == null
              ? null
              : (barangay) => setState(() => _manualBarangay = barangay),
        ),
        const SizedBox(height: 10),
        TextField(
          key: const ValueKey('manual-purok'),
          controller: _manualPurok,
          textCapitalization: TextCapitalization.words,
          maxLength: 40,
          decoration: field(
            Text(tr('Purok (optional)')),
            hint: tr('e.g. Purok 3'),
          ).copyWith(counterText: ''),
          onChanged: (_) => setState(() {}),
        ),
        const SizedBox(height: 10),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final problem = _problem;
    final pin = _pin;
    final address = _finalAddress;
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
              children: [
                ShopMapView(
                  key: const ValueKey('shop-location-picker'),
                  controller: _controller,
                  center: pin ?? ShopMaps.philippines,
                  zoom: pin == null ? 5.5 : ShopMaps.shopZoom,
                  // The pin is fixed to the shop's spot; the map moves
                  // around it when dragged.
                  pin: pin,
                  onTap: _placeByHand,
                ),
                if (pin != null)
                  Positioned(
                    right: 12,
                    top: 12,
                    child: FloatingActionButton.small(
                      key: const ValueKey('back-to-pin'),
                      heroTag: null,
                      tooltip: tr('Back to the pin'),
                      backgroundColor: AppColors.surface,
                      foregroundColor: AppColors.primary,
                      onPressed: () => _controller.moveTo(pin),
                      child: const Icon(Icons.location_on_rounded),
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
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.6,
              ),
              child: SingleChildScrollView(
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
                    ],
                    if (pin != null && !_locating) _addressLine(),
                    if (pin != null && !_locating && _needsManual)
                      _manualAddress(),
                    if (problem == null || pin != null)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: AppText(
                          pin == null
                              ? 'Tap the map where your shop is to place the pin.'
                              : 'The pin stays on your shop. Drag the map to look '
                                    'around it.',
                          key: const ValueKey('pin-hint'),
                          style: const TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
                        ),
                      )
                    else
                      const Padding(
                        padding: EdgeInsets.only(bottom: 10),
                        child: AppText(
                          'Or tap the map where your shop is to place the pin.',
                          style: TextStyle(
                            color: AppColors.muted,
                            fontSize: 13,
                          ),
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
                      onPressed: _locating || pin == null || address == null
                          ? null
                          : () =>
                                Navigator.of(context)
                                    .pop(PickedShopLocation(pin, address)),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: const AppText('Save this location'),
                    ),
                  ],
                ),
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
