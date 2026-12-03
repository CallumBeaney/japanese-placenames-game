import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import 'classes.dart';
import 'config.dart';

class LocationMap extends StatefulWidget {
  final Location? location;
  final Difficulty difficulty;

  const LocationMap({
    super.key,
    required this.location,
    required this.difficulty,
  });

  @override
  State<LocationMap> createState() => _LocationMapState();
}

// todo: zooming doesn't centrefocus.
class _LocationMapState extends State<LocationMap>
    with TickerProviderStateMixin {
  static const _defaultCenter = LatLng(36.2048, 138.2529);
  static const _defaultZoom = 7.0;
  static final _japanBounds = LatLngBounds(
    const LatLng(23.5, 122.0),
    const LatLng(46.5, 147.0),
  );

  MapController _controller = MapController();
  AnimationController? _animController;

  LatLng get _targetCenter {
    final loc = widget.location;
    if (loc == null) return _defaultCenter;
    return LatLng(loc.latitude, loc.longitude);
  }

  @override
  void didUpdateWidget(covariant LocationMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.difficulty != oldWidget.difficulty) {
      _animController?.dispose();
      _animController = null;

      final oldController = _controller;
      _controller = MapController();
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => oldController.dispose(),
      );
    } else if (widget.location != oldWidget.location &&
        widget.location != null) {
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
    final size = MediaQuery.sizeOf(context);
    return SizedBox(
      width: .infinity,
      height: size.height * (size.width < 600 ? 0.45 : 0.5),
      child: FlutterMap(
        key: ValueKey(widget.difficulty),
        mapController: _controller,
        options: MapOptions(
          initialCenter: _targetCenter,
          initialZoom: _defaultZoom,
          minZoom: 4,
          maxZoom: 8,
          cameraConstraint: .containCenter(bounds: _japanBounds),
          backgroundColor: Colors.white,
          backgroundGridOptions: null,
          interactionOptions: InteractionOptions(
            flags: mapInteractionFlagsFor(widget.difficulty),
          ),
        ),
        children: [
          TileLayer(
            urlTemplate:
                'https://cyberjapandata.gsi.go.jp/xyz/blank/{z}/{x}/{y}.png',
            minNativeZoom: 5,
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
                Marker(
                  point: LatLng(loc.latitude, loc.longitude),
                  width: 200,
                  height: 32,
                  alignment: .bottomCenter,
                  child: Align(
                    alignment: .topCenter,
                    child: Container(
                      padding: const .fromLTRB(8, 5, 8, 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .85),
                        borderRadius: .circular(6),
                      ),
                      child: Text(
                        loc.nameKanji,
                        maxLines: 1,
                        overflow: .ellipsis,
                        style: Theme.of(context).textTheme.bodyLarge
                            ?.copyWith(color: Colors.black, fontWeight: .w500),
                      ),
                    ),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
