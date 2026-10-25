import 'dart:async';
import 'package:flutter/material.dart';
import 'package:mboistats/main.dart';
import 'package:webview_flutter_plus/webview_flutter_plus.dart';

class GenericWebViewPage extends StatefulWidget {
  final String title;
  final String? htmlAssetPath;
  final String? url;
  final String? backgroundImagePath;

  const GenericWebViewPage({
    Key? key,
    required this.title,
    this.htmlAssetPath,
    this.url,
    this.backgroundImagePath,
  }) : super(key: key);

  @override
  State<GenericWebViewPage> createState() => _GenericWebViewPageState();
}

class _GenericWebViewPageState extends State<GenericWebViewPage> {
  WebViewControllerPlus? controller;
  bool isLoading = true;
  bool isError = false;
  final Stopwatch _clock = Stopwatch();
  Timer? _timeout;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _initializeWebView();
    });
  }

  void _initializeWebView() {
    if (!mounted) return;
    _timeout?.cancel();
    _clock
      ..reset()
      ..start();
    setState(() {
      isLoading = true;
      isError = false;
    });
    _timeout = Timer(const Duration(seconds: 60), () {
      if (mounted) {
        setState(() {
          isLoading = false;
          isError = true;
        });
      }
    });

    try {
      controller = WebViewControllerPlus()
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setBackgroundColor(const Color(0x00000000))
        ..setNavigationDelegate(
          NavigationDelegate(
            onPageStarted: (String url) {
              debugPrint(
                  '[WEBVIEW-REFERENCE] ${widget.title} page_started_ms=${_clock.elapsedMilliseconds}');
              if (mounted) setState(() => isLoading = true);
            },
            onPageFinished: (String url) {
              _timeout?.cancel();
              // This is a page-load callback, not proof that chart animation ended.
              debugPrint(
                  '[WEBVIEW-REFERENCE] ${widget.title} page_finished_ms=${_clock.elapsedMilliseconds}');
              if (mounted) setState(() => isLoading = false);
            },
            onWebResourceError: (WebResourceError error) {
              if (error.isForMainFrame != true) return;
              _timeout?.cancel();
              if (mounted) {
                setState(() {
                  isLoading = false;
                  isError = true;
                });
              }
            },
          ),
        );
      if (widget.url != null && widget.url!.isNotEmpty) {
        controller!.loadRequest(Uri.parse(widget.url!));
      } else if (widget.htmlAssetPath != null) {
        final serverPort = localhostServer.port;
        if (serverPort == null) {
          throw Exception("LocalServer not running.");
        }
        controller!
            .loadFlutterAssetWithServer(widget.htmlAssetPath!, serverPort);
      }

      setState(() {});
    } catch (e) {
      _timeout?.cancel();
      debugPrint("Failed to initialize WebView: $e");
      if (mounted) {
        setState(() {
          isLoading = false;
          isError = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _timeout?.cancel();
    _clock.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        leading: IconButton(
          icon: Image.asset('assets/icons/left-arrow.png', height: 25),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: Stack(
        children: [
          if (widget.backgroundImagePath != null)
            Container(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: AssetImage(widget.backgroundImagePath!),
                  fit: BoxFit.cover,
                ),
              ),
            ),
          _buildBody(),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (isError) {
      return Center(
        child: Padding(
          padding: EdgeInsets.all(20.0),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Text(
              'Gagal memuat halaman.\nPeriksa koneksi internet Anda.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54),
            ),
            ElevatedButton(
                onPressed: _initializeWebView, child: const Text('Coba Lagi'))
          ]),
        ),
      );
    }

    if (controller == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return Stack(children: [
      WebViewWidget(controller: controller!),
      if (isLoading) const Center(child: CircularProgressIndicator()),
    ]);
  }
}
