// import 'package:camera/camera.dart';
// import 'package:flutter/material.dart';
// import 'package:tflite_flutter/tflite_flutter.dart';
// import 'package:flutter/services.dart';
// import 'dart:typed_data';

// class YoloScreen extends StatefulWidget {
//   const YoloScreen({super.key});

//   @override
//   State<YoloScreen> createState() => _YoloScreenState();
// }

// class _YoloScreenState extends State<YoloScreen> {
//   bool isCameraInitialized = false;
//   bool isWorking = false;
//   CameraController? cameraController;
//   Interpreter? interpreter;
//   List<String> labels = [];
//   String result = "Model is loading...";

//   @override
//   void initState() {
//     super.initState();
//     loadModel().then((_) {
//       print("Model and labels loaded successfully");
//     });
//   }

//   @override
//   void dispose() {
//     interpreter?.close();
//     cameraController?.dispose();
//     super.dispose();
//   }

//   Future<void> initCamera() async {
//     try {
//       final cameras = await availableCameras();
//       if (cameras.isEmpty) {
//         print("No cameras available");
//         return;
//       }

//       cameraController = CameraController(
//         cameras[0],
//         ResolutionPreset.medium,
//       );

//       await cameraController!.initialize();
//       if (!mounted) return;

//       setState(() {
//         isCameraInitialized = true;
//         print("Camera initialized successfully");
//       });

//       cameraController!.startImageStream((image) {
//         if (!isWorking) {
//           print("Processing image...");
//           isWorking = true;
//           runModelOnFrame(image);
//         }
//       });
//     } catch (e) {
//       print("Error initializing camera: $e");
//     }
//   }

//   Future<void> loadModel() async {
//     try {
//       interpreter = await Interpreter.fromAsset(
//           'assets/models/mobilenet_v1_1.0_224.tflite');
//       labels = await loadLabels();
//       setState(() {
//         result = "Model loaded successfully!";
//       });
//     } catch (e) {
//       print("Error loading model: $e");
//       setState(() {
//         result = "Failed to load model.";
//       });
//     }
//   }

//   Future<List<String>> loadLabels() async {
//     final labelsData =
//         await rootBundle.loadString('assets/models/mobilenet_v1_1.0_224.txt');
//     return labelsData.split('\n');
//   }

//   void runModelOnFrame(CameraImage cameraImage) async {
//     if (interpreter == null || labels.isEmpty) {
//       print("Interpreter or labels not loaded yet");
//       isWorking = false;
//       return;
//     }

//     try {
//       if (!isCameraInitialized ||
//           cameraController == null ||
//           !cameraController!.value.isInitialized) {
//         print("Camera is not initialized");
//         isWorking = false;
//         return;
//       }

//       interpreter!.allocateTensors(); // Pastikan tensor dialokasikan

//       Uint8List input = preprocessImage(cameraImage);
//       List<List<double>> output =
//           List.generate(1, (index) => List.filled(1001, 0.0));

//       interpreter!.run(input, output);

//       if (mounted) {
//         setState(() {
//           result = output[0]
//               .asMap()
//               .entries
//               .where((entry) => entry.value > 0.1)
//               .map((entry) =>
//                   "${labels[entry.key]}: ${(entry.value * 100).toStringAsFixed(2)}%")
//               .join("\n");
//         });
//       }
//     } catch (e) {
//       print("Error running model: $e");
//     } finally {
//       isWorking = false;
//     }
//   }

//   Uint8List preprocessImage(CameraImage image) {
//     return image.planes[0].bytes;
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Camera App'),
//         backgroundColor: Colors.amber,
//       ),
//       body: SingleChildScrollView(
//         child: Center(
//           child: Column(
//             mainAxisAlignment: MainAxisAlignment.center,
//             children: [
//               isCameraInitialized
//                   ? Stack(
//                       children: [
//                         AspectRatio(
//                           aspectRatio: cameraController!.value.aspectRatio,
//                           child: CameraPreview(cameraController!),
//                         ),
//                         Positioned(
//                           bottom: 20,
//                           left: 20,
//                           child: Container(
//                             padding: EdgeInsets.all(10),
//                             color: Colors.black54,
//                             child: Text(
//                               result,
//                               style:
//                                   TextStyle(color: Colors.white, fontSize: 16),
//                             ),
//                           ),
//                         )
//                       ],
//                     )
//                   : Container(
//                       width: 300,
//                       height: 400,
//                       color: Colors.black12,
//                       child: Center(
//                         child: Text(
//                           'Klik tombol untuk mengaktifkan kamera',
//                           textAlign: TextAlign.center,
//                           style: TextStyle(color: Colors.black54),
//                         ),
//                       ),
//                     ),
//               SizedBox(height: 20),
//               ElevatedButton(
//                 onPressed: initCamera,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.amber,
//                   padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(10),
//                   ),
//                 ),
//                 child: Text(
//                   'Buka Kamera',
//                   style: TextStyle(fontSize: 18, color: Colors.white),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
