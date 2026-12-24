import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'package:mappls_gl/mappls_gl.dart';

/// Opens a Zomato-style full-screen map address picker and returns the selected
/// address, or null if the user cancelled.
Future<String?> showAddressMapPicker(
  BuildContext context, {
  String initialAddress = '',
}) {
  return Navigator.push<String>(
    context,
    MaterialPageRoute(
      builder: (_) => AddressMapPickerPage(initialAddress: initialAddress),
    ),
  );
}

class _PlaceSuggestion {
  final String title;
  final String subtitle;
  final LatLng point;
  const _PlaceSuggestion({
    required this.title,
    required this.subtitle,
    required this.point,
  });

  String get fullAddress => subtitle.isEmpty ? title : '$title, $subtitle';
}

class AddressMapPickerPage extends StatefulWidget {
  const AddressMapPickerPage({super.key, this.initialAddress = ''});

  final String initialAddress;

  @override
  State<AddressMapPickerPage> createState() => _AddressMapPickerPageState();
}

class _AddressMapPickerPageState extends State<AddressMapPickerPage> {
  static const Color navy = Color(0xFF101828);
  static const Color blue = Color(0xFF2563EB);
  static const Color greyText = Color(0xFF667085);

  MapplsMapController? _mapController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _houseController = TextEditingController();
  final Geocoding _geocoding = Geocoding();

  // Default center (Ahmedabad) until live GPS resolves.
  LatLng _center = const LatLng(23.0225, 72.5714);
  String _resolvedAddress = '';
  bool _resolvingAddress = false;
  bool _locating = false;
  bool _searching = false;
  bool _locationPermissionGranted = false;
  bool _ignoreNextIdle = false;
  bool _isSatellite = false;
  bool _stylesLoaded = false;
  String? _currentMapplsStyle;
  String? _standardStyleName;
  String? _satelliteStyleName;
  bool _satelliteHasRoads = false;
  List<String> _availableStyleNames = const [];
  List<_PlaceSuggestion> _suggestions = const [];
  Timer? _mapDebounce;
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    if (widget.initialAddress.trim().isNotEmpty) {
      _resolvedAddress = widget.initialAddress.trim();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _goToCurrentLocation());
  }

  @override
  void dispose() {
    _mapDebounce?.cancel();
    _searchDebounce?.cancel();
    _searchController.dispose();
    _houseController.dispose();
    super.dispose();
  }

  void _showMsg(String text) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _goToCurrentLocation() async {
    if (_locating) return;
    setState(() => _locating = true);
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _showMsg('Please turn on Location (GPS) to use live location.');
        await _reverseGeocode(_center);
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        _showMsg(
          'Location permission denied. Drag the map to pick your address.',
        );
        await _reverseGeocode(_center);
        return;
      }

      if (mounted && !_locationPermissionGranted) {
        setState(() => _locationPermissionGranted = true);
      }

      // Jump immediately to last known GPS position while acquiring best fix.
      final last = await Geolocator.getLastKnownPosition();
      if (last != null && mounted) {
        final quick = LatLng(last.latitude, last.longitude);
        setState(() {
          _center = quick;
        });
        _moveMapTo(quick, 17, skipReverseGeocode: true);
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.bestForNavigation,
          timeLimit: Duration(seconds: 15),
        ),
      );
      final target = LatLng(pos.latitude, pos.longitude);
      if (!mounted) return;
      setState(() {
        _center = target;
      });
      _moveMapTo(target, 18, skipReverseGeocode: true);
      await _reverseGeocode(target);
    } catch (_) {
      await _reverseGeocode(_center);
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _moveMapTo(
    LatLng target,
    double zoom, {
    bool skipReverseGeocode = false,
  }) {
    _ignoreNextIdle = skipReverseGeocode;
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(target, zoom));
  }

  void _onMapCameraIdle() {
    final cam = _mapController?.cameraPosition;
    if (cam != null) {
      _center = cam.target;
    }
    if (_ignoreNextIdle) {
      _ignoreNextIdle = false;
      return;
    }
    _mapDebounce?.cancel();
    _mapDebounce = Timer(
      const Duration(milliseconds: 450),
      () => _reverseGeocode(_center),
    );
  }

  Future<void> _reverseGeocode(LatLng point) async {
    if (!mounted) return;
    setState(() => _resolvingAddress = true);

    String formatted = '';
    // 1) Try native Android/iOS Geocoder (Google Play Services on Android).
    try {
      final placemarks = await _geocoding.placemarkFromCoordinates(
        point.latitude,
        point.longitude,
      );
      if (placemarks.isNotEmpty) {
        final p = placemarks.first;
        final parts = <String>[
          if ((p.street ?? '').trim().isNotEmpty) p.street!.trim(),
          if ((p.subLocality ?? '').trim().isNotEmpty) p.subLocality!.trim(),
          if ((p.locality ?? '').trim().isNotEmpty) p.locality!.trim(),
          if ((p.administrativeArea ?? '').trim().isNotEmpty)
            p.administrativeArea!.trim(),
          if ((p.postalCode ?? '').trim().isNotEmpty) p.postalCode!.trim(),
        ];
        formatted = parts.toSet().join(', ');
      }
    } catch (_) {}

    // 2) Fallback to OpenStreetMap Nominatim.
    if (formatted.isEmpty) {
      try {
        final uri = Uri.https('nominatim.openstreetmap.org', '/reverse', {
          'format': 'jsonv2',
          'lat': point.latitude.toString(),
          'lon': point.longitude.toString(),
        });
        final res = await http
            .get(uri, headers: {'User-Agent': 'TechNovaApp/1.0'})
            .timeout(const Duration(seconds: 6));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body);
          if (data is Map && data['display_name'] is String) {
            formatted = (data['display_name'] as String).trim();
          }
        }
      } catch (_) {}
    }

    if (formatted.isEmpty) {
      formatted =
          'Lat ${point.latitude.toStringAsFixed(5)}, Lng ${point.longitude.toStringAsFixed(5)}';
    }

    if (!mounted) return;
    setState(() {
      _resolvedAddress = formatted;
      _resolvingAddress = false;
    });
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();
    final q = value.trim();
    if (q.length < 2) {
      setState(() {
        _suggestions = const [];
        _searching = false;
      });
      return;
    }
    _searchDebounce = Timer(
      const Duration(milliseconds: 350),
      () => _fetchSuggestions(q),
    );
  }

  Future<void> _fetchSuggestions(String query) async {
    if (!mounted) return;
    setState(() => _searching = true);

    final results = <_PlaceSuggestion>[];
    // 1) Try native device geocoder (Google Play Services on Android).
    try {
      final locations = await _geocoding.locationFromAddress(query);
      for (final loc in locations.take(3)) {
        final pms = await _geocoding.placemarkFromCoordinates(
          loc.latitude,
          loc.longitude,
        );
        if (pms.isNotEmpty) {
          final p = pms.first;
          final title = (p.street ?? p.name ?? query).trim();
          final sub = <String>[
            if ((p.subLocality ?? '').trim().isNotEmpty) p.subLocality!.trim(),
            if ((p.locality ?? '').trim().isNotEmpty) p.locality!.trim(),
            if ((p.administrativeArea ?? '').trim().isNotEmpty)
              p.administrativeArea!.trim(),
            if ((p.postalCode ?? '').trim().isNotEmpty) p.postalCode!.trim(),
          ].where((e) => e != title).toSet().join(', ');
          results.add(
            _PlaceSuggestion(
              title: title.isEmpty ? query : title,
              subtitle: sub,
              point: LatLng(loc.latitude, loc.longitude),
            ),
          );
        }
      }
    } catch (_) {}

    // 2) Add Photon autocomplete suggestions biased toward current map center.
    try {
      final uri = Uri.https('photon.komoot.io', '/api/', {
        'q': query,
        'limit': '6',
        'lat': _center.latitude.toString(),
        'lon': _center.longitude.toString(),
      });
      final res = await http
          .get(uri, headers: {'User-Agent': 'TechNovaApp/1.0'})
          .timeout(const Duration(seconds: 6));
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        final features = (data is Map ? data['features'] : null) as List?;
        if (features != null) {
          for (final f in features) {
            if (f is! Map) continue;
            final props = (f['properties'] as Map?) ?? const {};
            final coords = ((f['geometry'] as Map?)?['coordinates']) as List?;
            if (coords == null || coords.length < 2) continue;
            final lon = (coords[0] as num?)?.toDouble();
            final lat = (coords[1] as num?)?.toDouble();
            if (lat == null || lon == null) continue;

            final name = (props['name'] as String?)?.trim() ?? '';
            final parts = <String>[
              if ((props['street'] as String?)?.trim().isNotEmpty == true)
                (props['street'] as String).trim(),
              if ((props['suburb'] as String?)?.trim().isNotEmpty == true)
                (props['suburb'] as String).trim(),
              if ((props['city'] as String?)?.trim().isNotEmpty == true)
                (props['city'] as String).trim(),
              if ((props['state'] as String?)?.trim().isNotEmpty == true)
                (props['state'] as String).trim(),
              if ((props['postcode'] as String?)?.trim().isNotEmpty == true)
                (props['postcode'] as String).trim(),
            ];
            final title = name.isNotEmpty
                ? name
                : (parts.isNotEmpty ? parts.first : query);
            final subtitle = parts.where((p) => p != title).toSet().join(', ');
            results.add(
              _PlaceSuggestion(
                title: title,
                subtitle: subtitle,
                point: LatLng(lat, lon),
              ),
            );
          }
        }
      }
    } catch (_) {}

    if (results.isEmpty) {
      try {
        final uri = Uri.https('nominatim.openstreetmap.org', '/search', {
          'q': query,
          'format': 'jsonv2',
          'limit': '5',
        });
        final res = await http
            .get(uri, headers: {'User-Agent': 'TechNovaApp/1.0'})
            .timeout(const Duration(seconds: 6));
        if (res.statusCode == 200) {
          final list = jsonDecode(res.body);
          if (list is List) {
            for (final item in list) {
              if (item is! Map) continue;
              final lat = double.tryParse('${item['lat']}');
              final lon = double.tryParse('${item['lon']}');
              final display = ('${item['display_name'] ?? ''}').trim();
              if (lat != null && lon != null && display.isNotEmpty) {
                final split = display.split(',');
                results.add(
                  _PlaceSuggestion(
                    title: split.first.trim(),
                    subtitle: split.skip(1).map((e) => e.trim()).join(', '),
                    point: LatLng(lat, lon),
                  ),
                );
              }
            }
          }
        }
      } catch (_) {}
    }

    if (!mounted || _searchController.text.trim() != query) return;
    setState(() {
      _suggestions = results;
      _searching = false;
    });
  }

  Future<void> _selectSuggestion(_PlaceSuggestion s) async {
    FocusScope.of(context).unfocus();
    setState(() {
      _suggestions = const [];
      _searchController.text = s.title;
      _center = s.point;
      _resolvedAddress = s.fullAddress;
    });
    _moveMapTo(s.point, 17, skipReverseGeocode: true);
  }

  Future<void> _searchPlace() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) return;
    if (_suggestions.isNotEmpty) {
      await _selectSuggestion(_suggestions.first);
      return;
    }
    await _fetchSuggestions(query);
    if (!mounted) return;
    if (_suggestions.isNotEmpty) {
      await _selectSuggestion(_suggestions.first);
    } else {
      _showMsg('Location not found. Try a nearby area, road, or city.');
    }
  }

  Future<void> _loadAvailableStyles() async {
    final controller = _mapController;
    if (controller == null || _stylesLoaded) return;
    try {
      final styles = await controller.getMapplsAvailableStyles();
      if (!mounted) return;
      String? hybridName;
      String? plainSatName;
      String? standardName;
      final names = <String>[];

      for (final s in styles) {
        final name = (s.name ?? '').trim();
        final display = (s.displayName ?? '').trim();
        if (name.isEmpty) continue;
        names.add(display.isNotEmpty ? '$display ($name)' : name);

        final combined = '$name $display'.toLowerCase();
        if (hybridName == null && combined.contains('hybrid')) {
          hybridName = name;
        } else if (plainSatName == null && combined.contains('satellite')) {
          plainSatName = name;
        }
        if (standardName == null &&
            (combined.contains('standard') ||
                combined.contains('day') ||
                combined.contains('default'))) {
          standardName = name;
        }
      }

      setState(() {
        _stylesLoaded = true;
        _availableStyleNames = names;
        _standardStyleName =
            standardName ?? (styles.isNotEmpty ? styles.first.name : null);
        _satelliteStyleName = hybridName ?? plainSatName;
        _satelliteHasRoads = hybridName != null;
      });
    } catch (_) {
      if (mounted) {
        setState(() => _stylesLoaded = true);
      }
    }
  }

  Future<void> _toggleSatelliteView() async {
    final controller = _mapController;
    if (controller == null) return;
    if (!_stylesLoaded) {
      await _loadAvailableStyles();
    }
    if (!mounted) return;

    if (!_isSatellite) {
      final satStyle = _satelliteStyleName;
      if (satStyle == null) {
        final available = _availableStyleNames.isEmpty
            ? 'none returned'
            : _availableStyleNames.join(', ');
        _showMsg(
          'Satellite view is not enabled on this Mappls key. Available styles: $available',
        );
        return;
      }
      setState(() {
        _isSatellite = true;
        _currentMapplsStyle = satStyle;
      });
      if (!_satelliteHasRoads) {
        _showMsg(
          'Satellite view enabled (Hybrid roads overlay not available on this key).',
        );
      }
    } else {
      setState(() {
        _isSatellite = false;
        _currentMapplsStyle = _standardStyleName;
      });
    }
  }

  void _confirm() {
    final base = _resolvedAddress.trim();
    final house = _houseController.text.trim();
    final full = house.isNotEmpty && base.isNotEmpty
        ? '$house, $base'
        : (house.isNotEmpty ? house : base);
    if (full.isEmpty) {
      _showMsg('Please select a location on the map.');
      return;
    }
    Navigator.pop(context, full);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        title: const Text('Select Delivery Location'),
      ),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              children: [
                MapplsMap(
                  initialCameraPosition: CameraPosition(
                    target: _center,
                    zoom: 17,
                  ),
                  mapplsStyle: _currentMapplsStyle,
                  trackCameraPosition: true,
                  myLocationEnabled: _locationPermissionGranted,
                  myLocationTrackingMode: _locationPermissionGranted
                      ? MyLocationTrackingMode.tracking
                      : MyLocationTrackingMode.none,
                  compassEnabled: true,
                  onMapCreated: (controller) {
                    _mapController = controller;
                  },
                  onStyleLoadedCallback: _loadAvailableStyles,
                  onCameraIdle: _onMapCameraIdle,
                  onMapError: (code, message) {
                    _showMsg('Mappls error ($code): $message');
                  },
                  onMapClick: (_, latLng) {
                    if (_suggestions.isNotEmpty) {
                      setState(() => _suggestions = const []);
                    }
                    FocusScope.of(context).unfocus();
                    setState(() => _center = latLng);
                    final zoom = _mapController?.cameraPosition?.zoom ?? 17;
                    _moveMapTo(latLng, zoom, skipReverseGeocode: true);
                    _reverseGeocode(latLng);
                  },
                ),
                // Search bar + live autocomplete suggestions
                Positioned(
                  top: 12,
                  left: 12,
                  right: 12,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Material(
                        elevation: 4,
                        borderRadius: BorderRadius.circular(14),
                        color: Colors.white,
                        child: TextField(
                          controller: _searchController,
                          textInputAction: TextInputAction.search,
                          onChanged: _onSearchChanged,
                          onSubmitted: (_) => _searchPlace(),
                          decoration: InputDecoration(
                            hintText: 'Search area, street, or landmark...',
                            prefixIcon: const Icon(
                              Icons.search,
                              color: greyText,
                            ),
                            suffixIcon: _searching
                                ? const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  )
                                : (_searchController.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.close,
                                            color: greyText,
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            setState(
                                              () => _suggestions = const [],
                                            );
                                          },
                                        )
                                      : IconButton(
                                          icon: const Icon(
                                            Icons.arrow_forward,
                                            color: blue,
                                          ),
                                          onPressed: _searchPlace,
                                        )),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                      if (_suggestions.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          constraints: const BoxConstraints(maxHeight: 240),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(14),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x22101828),
                                blurRadius: 12,
                                offset: Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(14),
                            clipBehavior: Clip.antiAlias,
                            child: ListView.separated(
                              shrinkWrap: true,
                              padding: EdgeInsets.zero,
                              itemCount: _suggestions.length,
                              separatorBuilder: (_, _) =>
                                  const Divider(height: 1),
                              itemBuilder: (_, i) {
                                final s = _suggestions[i];
                                return ListTile(
                                  dense: true,
                                  leading: const Icon(
                                    Icons.location_on_outlined,
                                    color: blue,
                                    size: 20,
                                  ),
                                  title: Text(
                                    s.title,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      color: navy,
                                    ),
                                  ),
                                  subtitle: s.subtitle.isEmpty
                                      ? null
                                      : Text(
                                          s.subtitle,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            color: greyText,
                                            fontSize: 12,
                                          ),
                                        ),
                                  onTap: () => _selectSuggestion(s),
                                );
                              },
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
                // Fixed Zomato-style center pin
                const IgnorePointer(
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 36),
                      child: Icon(
                        Icons.location_on,
                        size: 46,
                        color: Color(0xFFE5484D),
                      ),
                    ),
                  ),
                ),
                // Satellite / Hybrid view toggle button
                Positioned(
                  left: 14,
                  bottom: 14,
                  child: FloatingActionButton.extended(
                    heroTag: 'map_style_toggle',
                    backgroundColor: _isSatellite ? navy : Colors.white,
                    foregroundColor: _isSatellite ? Colors.white : navy,
                    onPressed: _toggleSatelliteView,
                    icon: Icon(
                      _isSatellite ? Icons.map_outlined : Icons.satellite_alt,
                    ),
                    label: Text(_isSatellite ? 'Map' : 'Satellite'),
                  ),
                ),
                // Live GPS button
                Positioned(
                  right: 14,
                  bottom: 14,
                  child: FloatingActionButton.extended(
                    heroTag: 'use_current_location',
                    backgroundColor: Colors.white,
                    foregroundColor: blue,
                    onPressed: _locating ? null : _goToCurrentLocation,
                    icon: _locating
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.my_location),
                    label: Text(_locating ? 'Locating...' : 'Use Current'),
                  ),
                ),
              ],
            ),
          ),
          // Bottom address confirmation sheet
          SafeArea(
            top: false,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x1A101828),
                    blurRadius: 12,
                    offset: Offset(0, -3),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: blue, size: 22),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _resolvingAddress
                            ? const Text(
                                'Fetching address...',
                                style: TextStyle(color: greyText),
                              )
                            : Text(
                                _resolvedAddress.isEmpty
                                    ? 'Move map to pick location'
                                    : _resolvedAddress,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  color: navy,
                                  fontSize: 14,
                                ),
                              ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _houseController,
                    decoration: InputDecoration(
                      labelText: 'House / Flat / Floor / Landmark (optional)',
                      filled: true,
                      fillColor: const Color(0xFFF2F4F9),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: blue,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _resolvingAddress ? null : _confirm,
                      child: const Text(
                        'Confirm Delivery Address',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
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
