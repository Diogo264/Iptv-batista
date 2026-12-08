import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

class PlayerScreen extends StatefulWidget {
  final String title, url;
  const PlayerScreen({super.key, required this.title, required this.url});
  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}
class _PlayerScreenState extends State<PlayerScreen> {
  late final VideoPlayerController controller;
  String? error;
  @override
  void initState() { super.initState(); controller = VideoPlayerController.networkUrl(Uri.parse(widget.url))..initialize().then((_) { if (mounted) setState(() {}); controller.play(); }).catchError((e) { if (mounted) setState(() => error = 'Não foi possível reproduzir este conteúdo. Verifique o formato e a disponibilidade do stream.'); }); }
  @override
  void dispose() { controller.dispose(); super.dispose(); }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: Text(widget.title)), backgroundColor: Colors.black, body: Center(child: error != null ? Padding(padding: const EdgeInsets.all(24), child: Text(error!, textAlign: TextAlign.center)) : controller.value.isInitialized ? AspectRatio(aspectRatio: controller.value.aspectRatio, child: Stack(alignment: Alignment.bottomCenter, children: [VideoPlayer(controller), VideoProgressIndicator(controller, allowScrubbing: true), Center(child: IconButton(iconSize: 64, color: Colors.white, onPressed: () => setState(() => controller.value.isPlaying ? controller.pause() : controller.play()), icon: Icon(controller.value.isPlaying ? Icons.pause_circle : Icons.play_circle)))])) : const CircularProgressIndicator()));
}
