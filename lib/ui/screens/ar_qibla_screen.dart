import 'dart:math' as math;
import 'package:ar_flutter_plugin/ar_flutter_plugin.dart';
import 'package:ar_flutter_plugin/datatypes/config_planedetection.dart';
import 'package:ar_flutter_plugin/datatypes/hittest_result_types.dart';
import 'package:ar_flutter_plugin/datatypes/node_types.dart';
import 'package:ar_flutter_plugin/managers/ar_anchor_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_location_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_object_manager.dart';
import 'package:ar_flutter_plugin/managers/ar_session_manager.dart';
import 'package:ar_flutter_plugin/models/ar_anchor.dart';
import 'package:ar_flutter_plugin/models/ar_hittest_result.dart';
import 'package:ar_flutter_plugin/models/ar_node.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:vector_math/vector_math_64.dart' as vector;
import '../../logic/services/qibla_service.dart';
import '../../core/theme/app_colors.dart';

class ArQiblaScreen extends StatefulWidget {
  const ArQiblaScreen({super.key});

  @override
  State<ArQiblaScreen> createState() => _ArQiblaScreenState();
}

class _ArQiblaScreenState extends State<ArQiblaScreen> {
  ARSessionManager? arSessionManager;
  ARObjectManager? arObjectManager;
  ARAnchorManager? arAnchorManager;

  List<ARNode> nodes = [];
  List<ARAnchor> anchors = [];
  double? qiblaBearing;

  @override
  void initState() {
    super.initState();
    _fetchQiblaBearing();
  }

  Future<void> _fetchQiblaBearing() async {
    try {
      Position position = await QiblaService.getCurrentLocation();
      setState(() {
        qiblaBearing = QiblaService.calculateQiblaDirection(
          position.latitude,
          position.longitude,
        );
      });
    } catch (e) {
      debugPrint("Kıble açısı alınamadı: $e");
    }
  }

  @override
  void dispose() {
    arSessionManager?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('AR KIBLE REHBERİ'),
        backgroundColor: AppColors.darkGreen,
      ),
      body: Stack(
        children: [
          ARView(
            onARViewCreated: onARViewCreated,
            planeDetectionConfig: PlaneDetectionConfig.horizontal,
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(20),
              color: Colors.black54,
              child: Text(
                qiblaBearing != null
                    ? 'Zemini tarayın ve seccadeyi yerleştirmek için dokunun.\nKıble Açısı: ${qiblaBearing!.toStringAsFixed(1)}°'
                    : 'Konum alınıyor...',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void onARViewCreated(
      ARSessionManager arSessionManager,
      ARObjectManager arObjectManager,
      ARAnchorManager arAnchorManager,
      ARLocationManager arLocationManager) {
    this.arSessionManager = arSessionManager;
    this.arObjectManager = arObjectManager;
    this.arAnchorManager = arAnchorManager;

    this.arSessionManager!.onInitialize(
          showFeaturePoints: false,
          showPlanes: true,
          showWorldOrigin: false,
          handleTaps: true,
        );
    this.arObjectManager!.onInitialize();

    this.arSessionManager!.onPlaneOrPointTap = onPlaneOrPointTapped;
  }

  Future<void> onPlaneOrPointTapped(
      List<ARHitTestResult> hitTestResults) async {
    if (qiblaBearing == null) return;

    var singleHitTestResult = hitTestResults.firstWhere(
        (hitTestResult) => hitTestResult.type == ARHitTestResultType.plane);
    
    // Clear previous items
    for (var anchor in anchors) {
      arAnchorManager!.removeAnchor(anchor);
    }
    anchors.clear();
    nodes.clear();

    var newAnchor =
        ARPlaneAnchor(transformation: singleHitTestResult.worldTransform);
    bool? didAddAnchor = await arAnchorManager!.addAnchor(newAnchor);
    if (didAddAnchor ?? false) {
      anchors.add(newAnchor);

      // Add Seccade (Mat) Node
      // Note: In a real app, you'd use a .gltf/.glb model.
      // Here we use a scaled cube as a placeholder for the "plane".
      var matNode = ARNode(
          type: NodeType.localGLTF2,
          uri: "assets/models/prayer_mat.glb", // User needs to provide this
          scale: vector.Vector3(1.0, 1.0, 1.0),
          position: vector.Vector3(0, 0, 0),
          rotation: vector.Vector4(0, 1, 0, qiblaBearing! * (math.pi / 180)) 
      );

      bool? didAddNode = await arObjectManager!.addNode(matNode, planeAnchor: newAnchor);
      if (didAddNode ?? false) {
        nodes.add(matNode);
      }
    }
  }
}
