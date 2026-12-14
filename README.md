# reel_c

A short-video demo app made with a Go server and a Flutter mobile client. The server uses FFmpeg to split uploaded videos into HLS segments using background worker goroutines, and streams them to the Flutter app over a local Wi-Fi network (LAN).

## Demo

https://github.com/user-attachments/assets/e60610c4-5272-4fd2-889d-3fa9603aa999

---

## How It Works

### Go Server (`server/`)
* **HLS Video Segmentation:** Uses `FFmpeg` to convert uploaded videos into `.m3u8` playlists and `.ts` video segments.
* **Background Workers:** Runs FFmpeg processing jobs across multiple goroutines so uploads do not block incoming HTTP requests.
* **Docker Support:** Runs with `docker compose up --build` with Go and FFmpeg already set up inside the container.
* **LAN Access:** Listens on your local network so a phone on the same Wi-Fi can stream videos from your computer.

### Flutter App (`lib/`)
* **Reel Feed:** Vertical swipe feed for watching short videos.
* **HLS Playback:** Plays `.m3u8` video streams served over local HTTP.
* **Video Upload:** Lets you pick a video from your phone and send it to the Go server.

---

## Project Structure

```text
.
├── android/            # Android project files
├── lib/                # Flutter app source code (feed screen, video player, upload)
├── server/             # Go server, FFmpeg worker logic, Dockerfile, and docker-compose.yml
├── test/               # Flutter tests
└── pubspec.yaml        # Flutter dependencies
```
Running the Project
Prerequisites

    Docker and Docker Compose

    Flutter SDK

    A phone or emulator connected to the same Wi-Fi network as your computer

## 1. Start the Go Server

Clone the repo, go into the server folder, and start the container:
Bash

```text
git clone https://github.com/Mondal-Prasun/reel_c.git
cd reel_c/server
docker compose up --build
```

## 2. Set Your Local IP in the Flutter App

Because the app runs over your local Wi-Fi, localhost on your phone will not reach your computer. Check your computer's local IP address:

    Linux / macOS:
    Bash

    ip a | grep inet

    Windows:
    DOS

    ipconfig

(Look for an IPv4 address like 192.168.1.x.)

Update the server URL in your Dart code inside lib/ with your computer's IP and port:
Dart

const String baseUrl = "[http://192.168.1.](http://192.168.1.)X:8080";

## 3. Run the Flutter App

From the root reel_c folder, fetch the packages and run the app:
```text
flutter pub get
flutter run
```

