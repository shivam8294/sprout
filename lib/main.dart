import 'dart:io';
import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:camera/camera.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';


List<CameraDescription> cameras = [];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {

    cameras = await availableCameras();
  } catch (e) {
    print("Camera error: $e");
  }
  runApp(const SproutApp());
}

class SproutApp extends StatelessWidget {
  const SproutApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sprout Animal Learning',
      theme: ThemeData(
        primarySwatch: Colors.orange,
        useMaterial3: true,
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final AudioPlayer _audioPlayer = AudioPlayer();
  int score = 0;

  Future<void> playSound(String fileName) async {
    try {
      print("Playing: $fileName");

      await _audioPlayer.stop();
      await _audioPlayer.play(AssetSource('sound/$fileName'),);
      print("Played successfully");
    } catch (e) {
      print("ERROR: $e");
    }
  }

  void animalTap(String animal, String sound, String audioFile) async {
    await playSound(audioFile);

    setState(() {
      score++;
    });

    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 400),
      pageBuilder: (context, anim1, anim2) => const SizedBox(),
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: Opacity(
            opacity: anim1.value,
            child: AlertDialog(
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
              title: Text("🎉 $animal", textAlign: TextAlign.center, style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold)),
              content: Text("Ye bolta hai: '$sound'", textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
              actions: [
                Center(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("OK", style: TextStyle(color: Colors.white)),
                  ),
                )
              ],
            ),
          ),
        );
      },
    );

    if (score == 9) {
      Future.delayed(const Duration(milliseconds: 500), () {
        playSound('success.mp3'); // Agar reward sound ho to
        showDialog(
          context: context,
          builder: (_) => AlertDialog(
            title: const Text("🏆 Reward Unlocked", textAlign: TextAlign.center),
            content: const Text("Amazing! You earned a Gold Star! ⭐", textAlign: TextAlign.center, style: TextStyle(fontSize: 18)),
          ),
        );
      });
    }
  }


  Widget animalCard(String emoji, String name, String sound, String audioFile, Color color) {
    return GestureDetector(
      onTap: () => animalTap(name, sound, audioFile),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
              color: color.withValues(alpha: 0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Hero(
              tag: name,
              child: Text(emoji, style: const TextStyle(fontSize: 65)),
            ),
            const SizedBox(height: 8),
            Text(
              name,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 22, color: Colors.black87),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> animals = [
      {"emoji": "🐶", "name": "Dog", "sound": "Woof Woof", "audio": "dog.mp3", "color": Colors.orange.shade200},
      {"emoji": "🐱", "name": "Cat", "sound": "Meow Meow", "audio": "cat.mp3", "color": Colors.pink.shade200},
      {"emoji": "🐮", "name": "Cow", "sound": "Moo Moo", "audio": "cow.mp3", "color": Colors.green.shade200},
      {"emoji": "🦁", "name": "Lion", "sound": "Roarrr", "audio": "lion.mp3", "color": Colors.blue.shade200},
      {"emoji": "🐵", "name": "Monkey", "sound": "Ooh Ooh", "audio": "monkey.mp3", "color": Colors.purple.shade200},
      {"emoji": "🐘", "name": "Elephant", "sound": "Trumpet", "audio": "elephant.mp3", "color": Colors.teal.shade200},
      {"emoji": "🦚", "name": "Peacock", "sound": "Bu-girk", "audio": "peacock.mp3", "color": Colors.cyan.shade200},
      {"emoji": "🦜", "name": "Parrot", "sound": "Squawking", "audio": "parrot.mp3", "color": Colors.yellow.shade200},
      {"emoji": "🐐", "name": "Goat", "sound": "Baaaaaa", "audio": "goat.mp3", "color": Colors.brown.shade200},
      {"emoji": "🦆", "name": "Duck", "sound": "Quack Quack", "audio": "duck.mp3", "color": Colors.amber.shade200},
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8E7),
      appBar: AppBar(
        title: const Text("🐾 Tap The Animal", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.orange,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          const SizedBox(height: 15),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
              boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 5)],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                const Text("Learning Score", style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500)),
                Text("⭐ $score", style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.orange)),
              ],
            ),
          ),
          const SizedBox(height: 15),
          const Text("Tap an Animal", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.black87)),
          const SizedBox(height: 10),

          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: AnimationLimiter(
                child: GridView.builder(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    crossAxisSpacing: 14,
                    mainAxisSpacing: 14,
                  ),
                  itemCount: animals.length,
                  itemBuilder: (BuildContext context, int index) {
                    final animal = animals[index];
                    return AnimationConfiguration.staggeredGrid(
                      position: index,
                      duration: const Duration(milliseconds: 450),
                      columnCount: 2,
                      child: ScaleAnimation(
                        scale: 0.5,
                        child: FadeInAnimation(
                          child: animalCard(
                            animal["emoji"],
                            animal["name"],
                            animal["sound"],
                            animal["audio"],
                            animal["color"],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),

          Container(
            margin: const EdgeInsets.all(15),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.green,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              "🎯 Learn Animal Sounds While Playing",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          if (cameras.isEmpty) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(content: Text("Camera nahi mila! Device check karein.")),
            );
            return;
          }
          showModalBottomSheet(
            context: context,
            builder: (context) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_front),
                  title: const Text("Front Camera"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CameraScreen(
                          camera: cameras.firstWhere(
                                (c) => c.lensDirection == CameraLensDirection.front,
                          ),
                        ),
                      ),
                    );
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_rear),
                  title: const Text("Rear Camera"),
                  onTap: () {
                    Navigator.pop(context);
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => CameraScreen(
                          camera: cameras.firstWhere(
                                (c) => c.lensDirection == CameraLensDirection.back,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          );
        },
        backgroundColor: Colors.orange,
        icon: const Icon(Icons.camera_alt, color: Colors.white),
        label: const Text("Selfie Time!", style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class CameraScreen extends StatefulWidget {
  final CameraDescription camera;
  const CameraScreen({super.key, required this.camera});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(widget.camera,
        ResolutionPreset.medium);
    _initializeControllerFuture = _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Take a Picture 📸"), backgroundColor: Colors.orange),
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return Stack(
              children: [
                Positioned.fill(child: CameraPreview(_controller)),

                Positioned(
                  top: 20,
                  left: 20,
                  child: const Text("🦁", style: TextStyle(fontSize: 50)),
                ),
                Positioned(
                  bottom: 120,
                  right: 20,
                  child: const Text("🐵", style: TextStyle(fontSize: 50)),
                ),
              ],
            );
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.orange,
        child: const Icon(Icons.camera, size: 30, color: Colors.white),
        onPressed: () async {
          try {
            await _initializeControllerFuture;
            final image = await _controller.takePicture();

            if (!mounted) return;

            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => DisplayPictureScreen(imagePath: image.path),
              ),
            );
          } catch (e) {
            print(e);
          }
        },
      ),
    );
  }
}

class DisplayPictureScreen extends StatelessWidget {
  final String imagePath;
  const DisplayPictureScreen({super.key, required this.imagePath});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Your Animal Badge! ✨"), backgroundColor: Colors.orange),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            TweenAnimationBuilder(
              duration: const Duration(seconds: 1),
              tween: Tween<double>(begin: 0.3, end: 1.0),
              curve: Curves.elasticOut,
              builder: (context, double value, child) {
                return Transform.scale(
                  scale: value,
                  child: Container(
                    width: 300,
                    height: 400,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(color: Colors.orange, width: 5),
                      boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 10)],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: Image.file(File(imagePath), fit: BoxFit.cover ,),
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 30),
            const Text(
              "🎉 You look like a Wildlife Explorer! 🎉",
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
            ),
          ],
        ),
      ),
    );
  }
}