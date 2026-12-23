# flutter_application_1

A new Flutter project.

## Getting Started

This project is a starting point for a Flutter application.

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.

## Run the Android app without a USB connection

For a physical Android phone to reach the API running on this PC, connect both
devices to the same Wi-Fi network. Start the API so it listens on the network
interface, from the `technova_api` directory:

```powershell
php spark serve --host 0.0.0.0 --port 8080
```

In another terminal, run the Flutter app. The current Wi-Fi address is the
default API origin:

```powershell
flutter run
```

If the PC's Wi-Fi address changes, find the new IPv4 address with `ipconfig`
and pass it as `--dart-define=API_ORIGIN=http://<PC_IP>:8080`. If Windows
Firewall prompts, allow PHP on private networks. The phone must be able to
reach the PC over Wi-Fi; guest networks or access-point isolation can prevent
this. A public tunnel or deployed API is needed when the phone is not on the
same network.

To install and debug without a cable, enable **Developer options → Wireless
debugging** on the phone and pair it with Android Studio using **Pair Devices
Using Wi-Fi**. Once `flutter devices` lists the phone, run `flutter run -d
<device-id>` from the project root. The PC must keep the API command above
running while the app uses it.
