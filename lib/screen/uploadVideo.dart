import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reel_c/provider/methodChannel.dart';

import 'package:reel_c/provider/server.dart';
import 'package:reel_c/widget/customTextField.dart';
import 'package:video_player/video_player.dart';

class UploadVideoScreen extends StatefulWidget {
  const UploadVideoScreen({super.key});

  @override
  State<UploadVideoScreen> createState() => _UploadVideoScreenState();
}

class _UploadVideoScreenState extends State<UploadVideoScreen> {
  late VideoPlayerController _videoPlayerController;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  UploadVideo video = UploadVideo();

  @override
  void dispose() {
    super.dispose();
    _videoPlayerController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UserApiCubit, UserApiState>(
      builder: (BuildContext ctx, UserApiState state) {
        debugPrint("First servertoken is : ${state.serverToken}");
        return Form(
          key: _formKey,
          child: Center(
            child: SingleChildScrollView(
              child: Column(
                spacing: 10,
                mainAxisAlignment: .center,
                children: [
                  CustomTextFromField(
                    hintText: "Video Name",
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Video name cannot be empty";
                      }
                      return null;
                    },
                    onSave: (value) {
                      video.videoName = value!;
                    },
                  ),

                  CustomTextFromField(
                    hintText: "Video Description",
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "Video description cannot be empty";
                      }
                      return null;
                    },
                    onSave: (value) {
                      video.videoDes = value!;
                    },
                  ),
                  BlocBuilder<VideoMethodCubit, String>(
                    builder: (BuildContext ctx, String vidTempPath) {
                      debugPrint("Flutter ui uri: $vidTempPath");
                      if (vidTempPath.isEmpty) {
                        return Container(
                          height: 50,
                          width: 200,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: InkWell(
                            onTap: () async {
                              await context
                                  .read<VideoMethodCubit>()
                                  .getVideoPath();
                            },
                            child: Row(
                              crossAxisAlignment: .center,
                              spacing: 10,
                              children: [
                                SizedBox(width: 10),
                                Icon(Icons.add),
                                Text("add video"),
                              ],
                            ),
                          ),
                        );
                      } else {
                        debugPrint(vidTempPath);
                        _videoPlayerController =
                            VideoPlayerController.contentUri(
                                Uri.parse(vidTempPath),
                              )
                              ..initialize().then((value) {
                                _videoPlayerController.play();
                              });

                        video.videoFilePath = vidTempPath;

                        return Container(
                          height: 10 * 16,
                          width: 10 * 9,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: AspectRatio(
                              aspectRatio:
                                  _videoPlayerController.value.aspectRatio,
                              child: VideoPlayer(_videoPlayerController),
                            ),
                          ),
                        );
                      }
                    },
                  ),
                  BlocBuilder<UploadVideoCubit, ServerState>(
                    builder: (BuildContext ctx, ServerState serverState) {
                      debugPrint("token is : ${state.serverToken}");

                      if (serverState == ServerState.done) {
                        Navigator.of(context).pop(true);
                        return Center(
                          child: Text(
                            "Done",
                            style: TextStyle(color: Colors.green),
                          ),
                        );
                      }
                      if (serverState == .loading) {
                        return Center(
                          child: CircularProgressIndicator(color: Colors.green),
                        );
                      }
                      return ElevatedButton(
                        onPressed: () async {
                          if (_formKey.currentState!.validate()) {
                            _formKey.currentState!.save();

                            await ctx.read<UploadVideoCubit>().uploadVideo(
                              serverToken: state.serverToken!,
                              video: video,
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          foregroundColor: Colors.green,
                        ),
                        child: Text("Upload"),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
