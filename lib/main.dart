import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

void main() => runApp(const MaterialApp(
    debugShowCheckedModeBanner: false, title: 'WERLA', home: Demo()));

class Demo extends StatefulWidget {
  const Demo({super.key});
  @override
  State<Demo> createState() => _DemoState();
}

class _DemoState extends State<Demo> {
  late final WebViewController web = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(const Color(0xFF0B0F10))
    ..addJavaScriptChannel('Open', onMessageReceived: (m) {
      launchUrl(Uri.parse(m.message), mode: LaunchMode.externalApplication);
    })
    ..loadFlutterAsset('assets/index.html');

  @override
  Widget build(BuildContext context) => Scaffold(
      backgroundColor: const Color(0xFF0B0F10),
      body: SafeArea(child: WebViewWidget(controller: web)));
}
