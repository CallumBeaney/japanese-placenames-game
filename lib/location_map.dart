import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'classes.dart';

class LocationMap extends StatefulWidget {
  final Location? location;

  const LocationMap({super.key, required this.location});

  @override
  State<LocationMap> createState() => _LocationMapState();
}

class _LocationMapState extends State<LocationMap>
    with TickerProviderStateMixin {
  static const _defaultCenter = LatLng(36.2048, 138.2529);
  static const _defaultZoom = 8.0;

  final MapController _controller = MapController();
  AnimationController? _animController;

  LatLng get _targetCenter {
    final loc = widget.location;
    if (loc == null) return _defaultCenter;
    return LatLng(loc.latitude, loc.longitude);
  }

  @override
  void didUpdateWidget(covariant LocationMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.location != oldWidget.location && widget.location != null) {
      _animateTo(_targetCenter, _defaultZoom);
    }
  }

  void _animateTo(LatLng dest, double destZoom) {
    _animController?.dispose();
    final camera = _controller.camera;
    final latTween = Tween<double>(
      begin: camera.center.latitude,
      end: dest.latitude,
    );
    final lngTween = Tween<double>(
      begin: camera.center.longitude,
      end: dest.longitude,
    );
    final zoomTween = Tween<double>(begin: camera.zoom, end: destZoom);

    final anim = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );
    _animController = anim;

    final curve = CurvedAnimation(parent: anim, curve: Curves.easeInOutQuad);
    anim.addListener(() {
      _controller.move(
        LatLng(latTween.evaluate(curve), lngTween.evaluate(curve)),
        zoomTween.evaluate(curve),
      );
    });
    anim.forward();
  }

  @override
  void dispose() {
    _animController?.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final loc = widget.location;
    return SizedBox(
      width: .infinity,
      height: MediaQuery.sizeOf(context).height * 0.5,
      child: FlutterMap(
        mapController: _controller,
        options: MapOptions(
          initialCenter: _targetCenter,
          initialZoom: _defaultZoom,
          minZoom: 4,
          maxZoom: 8,
          backgroundColor: Theme.of(context).colorScheme.surface,
          interactionOptions: const InteractionOptions(
            flags:
                InteractiveFlag.pinchZoom |
                InteractiveFlag.doubleTapZoom |
                InteractiveFlag.scrollWheelZoom,
          ),
        ),
        children: [
          TileLayer(
            urlTemplate:
                'https://cyberjapandata.gsi.go.jp/xyz/blank/{z}/{x}/{y}.png',
            maxNativeZoom: 14,
            userAgentPackageName: 'com.example.jp_placenames_game',
          ),
          if (loc != null)
            MarkerLayer(
              markers: [
                Marker(
                  point: LatLng(loc.latitude, loc.longitude),
                  width: 36,
                  height: 36,
                  alignment: .topCenter,
                  child: const Icon(
                    Icons.location_pin,
                    color: Colors.red,
                    size: 36,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
