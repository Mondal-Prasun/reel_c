import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reel_c/provider/methodChannel.dart';
import 'package:reel_c/provider/server.dart';
import 'package:reel_c/screen/uploadVideo.dart';
import 'package:reel_c/widget/reelFeed.dart';

class Reelscreen extends StatefulWidget {
  const Reelscreen({super.key, required this.serverToken});

  final String serverToken;

  @override
  State<Reelscreen> createState() => _ReelScreenState();
}

class _ReelScreenState extends State<Reelscreen> {
  int _currentVideoIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Reel Screen"),
        actions: [
          IconButton(
            icon: Icon(Icons.restore_rounded, color: Colors.white),
            onPressed: () {
              context.read<VideoListCubit>().resetVideoList();
            },
          ),
        ],
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
      ),
      backgroundColor: Colors.black,

      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.add_rounded),
        onPressed: () async {
          final userApiStateValue = context.read<UserApiCubit>();

          bool done = await showDialog(
            context: context,
            builder: (dialogCtx) {
              return MultiBlocProvider(
                providers: [
                  BlocProvider.value(value: userApiStateValue),
                  BlocProvider(create: (_) => UploadVideoCubit()),
                  BlocProvider(create: (_) => VideoMethodCubit()),
                ],
                child: Dialog(
                  insetPadding: EdgeInsets.all(8),
                  child: Container(
                    decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    padding: EdgeInsets.all(8),
                    height: 500,
                    width: 300,
                    child: UploadVideoScreen(),
                  ),
                ),
              );
            },
          );

          Future(() {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(done ? "Uploaded" : "Cant Upload")),
            );
          });
        },
      ),

      body: BlocBuilder<VideoListCubit, VideoList>(
        builder: (reelCtx, reelState) {
          if (reelState.state == .none) {
            final serverTokn = reelCtx.read<UserApiCubit>().state.serverToken;

            if (serverTokn != null && serverTokn.isNotEmpty) {
              reelCtx.read<VideoListCubit>().getVideoList(
                serverToken: serverTokn,
              );
            } else {
              debugPrint("Server token is empty on ReelScreen: $serverTokn");
            }
          }

          return switch (reelState.state) {
            ServerState.done => PageView.builder(
              itemCount: reelState.videoList.length,
              scrollDirection: Axis.vertical,
              onPageChanged: (i) {
                setState(() {
                  _currentVideoIndex = i;
                });
              },
              itemBuilder: (_, index) {
                return BlocProvider(
                  create: (_) =>
                      UrlCubit(reelState.videoList[index].vidDestination),
                  child: BlocBuilder<UrlCubit, String>(
                    builder: (rCtx, fullUrl) {
                      debugPrint("fullurl video url: $fullUrl");
                      return Reelfeed(
                        serverTokn: reelCtx
                            .read<UserApiCubit>()
                            .state
                            .serverToken!,
                        isActive: _currentVideoIndex == index,
                        fullUrl: fullUrl,
                        reelVideo: reelState.videoList[index],
                      );
                    },
                  ),
                );
              },
            ),

            ServerState.loading => Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            ServerState.error => Center(
              child: Text(
                "Cannot get Video List",
                style: TextStyle(color: Colors.white),
              ),
            ),
            ServerState.none => Center(
              child: Text(
                "Fetching Video List",
                style: TextStyle(color: Colors.white),
              ),
            ),
          };
        },
      ),
    );
  }
}
