import 'package:flutter/material.dart';
import 'package:reel_c/provider/server.dart';
import 'package:video_player/video_player.dart';

class Reelfeed extends StatefulWidget {
  const Reelfeed({
    super.key,
    required this.reelVideo,
    required this.isActive,
    required this.fullUrl,
    required this.serverTokn,
  });

  final ReelVideo reelVideo;
  final String fullUrl;
  final bool isActive;
  final String serverTokn;

  @override
  State<Reelfeed> createState() => _ReelFeedState();
}

class _ReelFeedState extends State<Reelfeed> {
  late VideoPlayerController _videoPlayerController;

  @override
  void initState() {
    _videoPlayerController =
        VideoPlayerController.networkUrl(
            Uri.parse(widget.fullUrl),
            httpHeaders: {"Authorization": "Bearer ${widget.serverTokn}"},
          )
          ..initialize().then((value) {
            _videoPlayerController.play();
            _videoPlayerController.setLooping(true);
          });

    super.initState();
  }

  @override
  void dispose() {
    if (!widget.isActive) {
      _videoPlayerController.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        AspectRatio(
          aspectRatio: _videoPlayerController.value.aspectRatio,
          child: VideoPlayer(_videoPlayerController),
        ),
      ],
    );
  }
}
