import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

final home = Uri.https('trainradar.co.in', '/');

bool isTrainRadar(Uri? uri) =>
    uri != null &&
    uri.scheme == 'https' &&
    uri.host == home.host &&
    uri.port == 443 &&
    uri.userInfo.isEmpty;

void main() => runApp(
  MaterialApp(
    title: 'TrainRadar',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(colorSchemeSeed: const Color(0xff006965)),
    home: const RadarPage(),
  ),
);

class RadarPage extends StatefulWidget {
  const RadarPage({super.key});
  @override
  State<RadarPage> createState() => _RadarPageState();
}

class _RadarPageState extends State<RadarPage> {
  WebViewController? _web;
  bool _failed = false;
  int _progress = 0;

  @override
  void initState() {
    super.initState();
    unawaited(_start());
  }

  Future<void> _start() async {
    try {
      final web = WebViewController();
      final platform = web.platform;
      if (platform is AndroidWebViewController) {
        await platform.setGeolocationEnabled(true);
        await platform.setGeolocationPermissionsPromptCallbacks(
          onShowPrompt: (request) async {
            var allow = false;
            if (mounted && isTrainRadar(Uri.tryParse(request.origin))) {
              try {
                allow =
                    (await Permission.locationWhenInUse.request()).isGranted;
              } on PlatformException catch (error) {
                debugPrint('Location unavailable: $error');
              }
            }
            return GeolocationPermissionsResponse(allow: allow, retain: false);
          },
        );
      } else if (platform is WebKitWebViewController) {
        await platform.setAllowsBackForwardNavigationGestures(true);
      }
      await web.setJavaScriptMode(JavaScriptMode.unrestricted);
      await web.setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: _navigate,
          onProgress: (value) {
            if (mounted && _web == web) setState(() => _progress = value);
          },
          onWebResourceError: (error) {
            // An unavailable map tile must not take down the whole map.
            if (_web == web &&
                error.isForMainFrame == true &&
                !(Platform.isIOS && error.errorCode == -999)) {
              _fail(error.description);
            }
          },
        ),
      );
      if (!mounted) return;
      setState(() => _web = web);
      await web.loadRequest(home);
    } on PlatformException catch (error) {
      _fail(error);
    }
  }

  void _fail(Object error) {
    debugPrint('TrainRadar: $error');
    if (mounted) setState(() => _failed = true);
  }

  Future<NavigationDecision> _navigate(NavigationRequest request) async {
    final uri = Uri.tryParse(request.url);
    if (!request.isMainFrame || isTrainRadar(uri)) {
      return NavigationDecision.navigate;
    }
    if (uri != null &&
        uri.scheme == 'https' &&
        uri.host.isNotEmpty &&
        uri.userInfo.isEmpty) {
      try {
        if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
          return NavigationDecision.prevent;
        }
      } on PlatformException catch (error) {
        debugPrint('Browser unavailable: $error');
      }
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open this link.')),
      );
    }
    return NavigationDecision.prevent;
  }

  Future<void> _back() async {
    final web = _web;
    if (!_failed && web != null && await web.canGoBack()) {
      await web.goBack();
    } else if (mounted) {
      await SystemNavigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !Platform.isAndroid,
    onPopInvokedWithResult: (didPop, result) {
      if (!didPop && Platform.isAndroid) unawaited(_back());
    },
    child: Scaffold(
      backgroundColor: const Color(0xfff6f9fb),
      body: SafeArea(
        child: _failed
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.cloud_off_outlined, size: 44),
                    const SizedBox(height: 16),
                    Text(
                      'Couldn’t load TrainRadar',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    const Text('Check your internet connection and try again.'),
                    const SizedBox(height: 20),
                    FilledButton(
                      onPressed: () {
                        setState(() {
                          _failed = false;
                          _progress = 0;
                          _web = null;
                        });
                        unawaited(_start());
                      },
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  if (_web case final web?) WebViewWidget(controller: web),
                  if (_progress < 100)
                    Align(
                      alignment: Alignment.topCenter,
                      child: LinearProgressIndicator(
                        value: _progress == 0 ? null : _progress / 100,
                      ),
                    ),
                ],
              ),
      ),
    ),
  );
}
