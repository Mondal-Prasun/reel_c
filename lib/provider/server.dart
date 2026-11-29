import "dart:convert";

import "package:flutter/foundation.dart";
import "package:flutter/material.dart";
import "package:flutter_bloc/flutter_bloc.dart";
import "package:http/http.dart" as http;

enum ServerState { done, loading, error, none }

class User {
  String userName = "";
  String userEmail = "";
  String passWord = "";
}

class UserApiState {
  User? user;
  String? serverToken;
  ServerState state = ServerState.none;
}

class UploadVideo {
  String videoName = "";
  String videoDes = "";
  String videoFilePath = "";
}

final String _localHost = "http://192.168.0.104:8080";

class UrlCubit extends Cubit<String> {
  UrlCubit(String restOfUrl)
    : super(
        "$_localHost/hls/${restOfUrl.replaceFirst("processJobs/", "").trim()}/output.m3u8",
      );
}

class ApiCubit extends Cubit<ServerState> {
  ApiCubit() : super(ServerState.none) {
    checkHeath();
  }

  Future<void> checkHeath() async {
    try {
      emit(ServerState.loading);

      final res = await http.get(Uri.parse("$_localHost/checkHealth"));

      debugPrint(res.body);

      emit(ServerState.done);
    } catch (e) {
      emit(ServerState.error);
      debugPrint("cannot get health ${e.toString()}");
    }
  }
}

class UserApiCubit extends Cubit<UserApiState> {
  UserApiCubit() : super(UserApiState());

  Future<void> signUp(User user) async {
    try {
      emit(UserApiState()..state = ServerState.loading);

      final body = json.encode({
        "Username": user.userName,
        "UserEmail": user.userEmail,
        "UserPassword": user.passWord,
      });

      final res = await http.post(Uri.parse("$_localHost/signUp"), body: body);

      final parsedRes = json.decode(res.body) as Map<String, dynamic>;

      emit(
        UserApiState()
          ..user = user
          ..serverToken = parsedRes["Token"]
          ..state = ServerState.done,
      );

      debugPrint(parsedRes["Token"]);
    } catch (e) {
      emit(UserApiState()..state = ServerState.error);
      debugPrint("cannot signup ${e.toString()}");
    }
  }
}

class UploadVideoCubit extends Cubit<ServerState> {
  UploadVideoCubit() : super(ServerState.none);

  Future<void> uploadVideo({
    required String serverToken,
    required UploadVideo video,
  }) async {
    emit(ServerState.loading);
    final String fullToken = "Bearer $serverToken";

    final request = http.MultipartRequest(
      "POST",
      Uri.parse("$_localHost/secure/uploadVideo"),
    );

    request.headers.addAll({"Authorization": fullToken});

    request.fields["VideoName"] = video.videoName;
    request.fields["VideoDes"] = video.videoDes;

    request.files.add(
      await http.MultipartFile.fromPath("VideoFile", video.videoFilePath),
    );

    try {
      final streamedResponse = await request.send();

      final response = await http.Response.fromStream(streamedResponse);

      emit(ServerState.done);
      debugPrint(response.body);
    } catch (e) {
      debugPrint(e.toString());
      emit(ServerState.error);
    }
  }
}

class ReelVideo {
  const ReelVideo({
    required this.userId,
    required this.vidId,
    required this.vidName,
    required this.vidDes,
    required this.vidDestination,
  });
  final String userId;
  final String vidId;
  final String vidName;
  final String vidDes;
  final String vidDestination;
}

class VideoList {
  List<ReelVideo> videoList = [];
  ServerState state = ServerState.none;

  VideoList();

  VideoList.fromBody(List<dynamic> body)
    : videoList = body
          .map(
            (e) => ReelVideo(
              userId: e["UserId"] as String,
              vidId: e["VidId"] as String,
              vidName: e["VidName"] as String,
              vidDes: e["VideDes"] as String,
              vidDestination: e["VidDestination"] as String,
            ),
          )
          .toList();
}

class VideoListCubit extends Cubit<VideoList> {
  VideoListCubit() : super(VideoList());

  Future<void> getVideoList({required String serverToken}) async {
    emit(VideoList()..state = ServerState.loading);

    final String fullToken = "Bearer $serverToken";

    try {
      final res = await http.get(
        Uri.parse("$_localHost/secure/getVideos"),
        headers: {"Authorization": fullToken},
      );

      final body = json.decode(res.body) as List;

      debugPrint(body.toString());

      emit(VideoList.fromBody(body)..state = ServerState.done);
      debugPrint(body.toString());
    } catch (e) {
      emit(VideoList()..state = ServerState.error);

      debugPrint("Cant get Videos: ${e.toString()}");
    }
  }

  void resetVideoList() {
    emit(VideoList()..state = ServerState.none);
  }
}
