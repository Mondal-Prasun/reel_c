import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:reel_c/provider/server.dart';
import 'package:reel_c/screen/reelScreen.dart';
import 'package:reel_c/widget/customTextField.dart';

class LoginClass extends StatefulWidget {
  const LoginClass({super.key});

  @override
  State<LoginClass> createState() => _LoginClassState();
}

class _LoginClassState extends State<LoginClass> {
  User user = User();
  final GlobalKey<FormState> _fromKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: BlocConsumer<ApiCubit, ServerState>(
        listener: (ctx, state) {},
        builder: (BuildContext apiCtx, ServerState apiState) {
          return switch (apiState) {
            ServerState.done => Center(
              child: Form(
                key: _fromKey,
                child: Column(
                  spacing: 10,
                  mainAxisAlignment: .center,
                  children: [
                    CustomTextFromField(
                      hintText: "UserName",
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          return null;
                        }
                        return "Cannot be empty";
                      },
                      onSave: (value) {
                        user.userName = value!;
                      },
                    ),

                    CustomTextFromField(
                      hintText: "UserEmail",
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          return null;
                        }
                        return "Cannot be empty";
                      },
                      onSave: (value) {
                        user.userEmail = value!;
                      },
                    ),

                    CustomTextFromField(
                      hintText: "Password",
                      validator: (value) {
                        if (value != null && value.isNotEmpty) {
                          return null;
                        }
                        return "Cannot be empty";
                      },
                      onSave: (value) {
                        user.passWord = value!;
                      },
                    ),

                    BlocConsumer<UserApiCubit, UserApiState>(
                      listener: (userCtx, userState) {
                        switch (userState.state) {
                          case ServerState.loading:
                            break;
                          case ServerState.done:
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => BlocProvider(
                                  create: (_) => VideoListCubit(),
                                  child: Reelscreen(
                                    serverToken: userState.serverToken!,
                                  ),
                                ),
                              ),
                            );
                            break;
                          case .error:
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  "Cannot Sing up! Something Went Worng",
                                ),
                              ),
                            );
                            break;
                          case .none:
                            break;
                        }
                      },
                      builder: (buildCtx, buildState) {
                        if (buildState.state == .none ||
                            buildState.state == .error) {
                          return ElevatedButton(
                            onPressed: () {
                              if (_fromKey.currentState!.validate()) {
                                _fromKey.currentState!.save();

                                buildCtx.read<UserApiCubit>().signUp(user);
                              }
                            },
                            child: Text("Save"),
                          );
                        } else {
                          return CircularProgressIndicator(color: Colors.green);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
            ServerState.loading => Center(
              child: CircularProgressIndicator(color: Colors.white),
            ),
            ServerState.error => Center(
              child: Text(
                "Cannot get Server",
                style: TextStyle(color: Colors.white),
              ),
            ),
            ServerState.none => Center(
              child: Text(
                "Fetching Server",
                style: TextStyle(color: Colors.white),
              ),
            ),
          };
        },
      ),
    );
  }
}
