import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:webview_flutter_plus/webview_flutter_plus.dart';

/// Embedded viewers adapted from test-upstream-baseline (74f7ea7).
/// The surrounding app, downloads and PDF disk cache remain from dev-v2-native.
class WebViewContent extends StatefulWidget {
  final Uint8List? pdfBytes;
  final String? imageUrl;
  final Future<String?> Function(String failedUrl)? onResolveFallbackUrl;

  const WebViewContent.pdf({Key? key, required Uint8List bytes})
      : pdfBytes = bytes,
        imageUrl = null,
        onResolveFallbackUrl = null,
        super(key: key);

  const WebViewContent.image({
    Key? key,
    required String url,
    this.onResolveFallbackUrl,
  })  : imageUrl = url,
        pdfBytes = null,
        super(key: key);

  @override
  State<WebViewContent> createState() => _WebViewContentState();
}

class _WebViewContentState extends State<WebViewContent> {
  HttpServer? _server;
  WebViewControllerPlus? _controller;
  Timer? _timeout;
  final Stopwatch _clock = Stopwatch();
  String? _error;
  bool _loading = true;
  late String _html;
  String? _activeImageUrl;
  bool _hasTriedFallback = false;

  @override
  void initState() {
    super.initState();
    _activeImageUrl = widget.imageUrl;
    _initialize();
  }

  @override
  void didUpdateWidget(covariant WebViewContent oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.imageUrl != null && widget.imageUrl != oldWidget.imageUrl) {
      _activeImageUrl = widget.imageUrl;
      _hasTriedFallback = false;
      try {
        _html = buildInfographicHtml(_activeImageUrl!);
        _load();
      } catch (error) {
        _fail('Alamat gambar tidak valid: $error');
      }
    }
  }

  Future<void> _initialize() async {
    try {
      _html = widget.pdfBytes != null
          ? await rootBundle.loadString('assets/webview/pdf_viewer.html')
          : buildInfographicHtml(_activeImageUrl ?? '');
      if (!mounted) return;
      final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
      if (!mounted) {
        await server.close(force: true);
        return;
      }
      _server = server;
      server.listen((request) async {
        try {
          if (request.uri.path == '/viewer.html') {
            request.response.headers.contentType = ContentType.html;
            request.response.write(_html);
          } else if (request.uri.path == '/document.pdf' &&
              widget.pdfBytes != null) {
            request.response.headers.contentType =
                ContentType('application', 'pdf');
            request.response.add(widget.pdfBytes!);
          } else {
            request.response.statusCode = HttpStatus.notFound;
          }
          await request.response.close();
        } catch (error) {
          // Closing the route can interrupt an in-flight loopback request.
          debugPrint('[WEBVIEW-REFERENCE] Request ended: $error');
        }
      });
      final controller = WebViewControllerPlus();
      await controller.setJavaScriptMode(JavaScriptMode.unrestricted);
      await controller.setBackgroundColor(const Color(0xff525659));
      await controller.addJavaScriptChannel(
        'ContentStatus',
        onMessageReceived: (message) {
          if (!mounted) return;
          if (message.message == 'ready') {
            if (_loading) {
              debugPrint(
                  '[WEBVIEW-REFERENCE] content_callback_ms=${_clock.elapsedMilliseconds}');
            }
            _timeout?.cancel();
            setState(() {
              _loading = false;
              _error = null;
            });
          } else if (message.message.startsWith('error:')) {
            _handleLoadError(message.message.substring(6));
          }
        },
      );
      await controller.setNavigationDelegate(NavigationDelegate(
        onPageStarted: (_) => debugPrint(
          '[WEBVIEW-REFERENCE] page_started_ms=${_clock.elapsedMilliseconds}',
        ),
        onWebResourceError: (error) {
          if (error.isForMainFrame == true) {
            _handleLoadError(error.description);
          }
        },
        onNavigationRequest: (request) {
          final uri = Uri.tryParse(request.url);
          return uri?.host == '127.0.0.1' && uri?.port == server.port
              ? NavigationDecision.navigate
              : NavigationDecision.prevent;
        },
      ));
      if (!mounted) return;
      _controller = controller;
      await _load();
    } catch (error) {
      _fail('Tidak dapat membuka konten: $error');
    }
  }

  Future<void> _load() async {
    if (!mounted || _server == null || _controller == null) return;
    _timeout?.cancel();
    _clock
      ..reset()
      ..start();
    setState(() {
      _loading = true;
      _error = null;
    });
    _timeout = Timer(const Duration(seconds: 60), () {
      _fail('Pemuatan terlalu lama. Periksa koneksi lalu coba lagi.');
    });
    try {
      await _controller!.loadRequest(
        Uri.parse('http://127.0.0.1:${_server!.port}/viewer.html'),
      );
    } catch (error) {
      _fail('Gagal memuat konten: $error');
    }
  }

  Future<void> _handleLoadError(String message) async {
    if (!_hasTriedFallback &&
        widget.onResolveFallbackUrl != null &&
        _activeImageUrl != null) {
      _hasTriedFallback = true;
      _timeout?.cancel();
      try {
        final freshUrl = await widget.onResolveFallbackUrl!(_activeImageUrl!);
        if (!mounted) return;
        if (freshUrl != null &&
            freshUrl.isNotEmpty &&
            freshUrl != _activeImageUrl) {
          _activeImageUrl = freshUrl;
          _html = buildInfographicHtml(freshUrl);
          await _load();
          return;
        }
      } catch (_) {}
    }
    _fail(message);
  }

  void _fail(String message) {
    _timeout?.cancel();
    if (mounted) {
      setState(() {
        _error = message;
        _loading = false;
      });
    }
  }

  @override
  void dispose() {
    _timeout?.cancel();
    _clock.stop();
    _server?.close(force: true);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      if (_controller != null) WebViewWidget(controller: _controller!),
      if (_loading) const Center(child: CircularProgressIndicator()),
      if (_error != null)
        Positioned.fill(
            child: ColoredBox(
          color: Theme.of(context).scaffoldBackgroundColor,
          child: Center(
              child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _controller == null ? _initialize : _load,
                child: const Text('Coba Lagi'),
              ),
            ]),
          )),
        )),
    ]);
  }
}

/// Serialize the URL as data rather than interpolating it into an HTML attribute.
String buildInfographicHtml(String url) {
  final uri = Uri.tryParse(url);
  if (uri == null ||
      !uri.hasAuthority ||
      (uri.scheme != 'https' && uri.scheme != 'http')) {
    throw ArgumentError('Alamat gambar tidak valid.');
  }
  final source = jsonEncode(url).replaceAll('<', r'\u003c');
  return '''<!DOCTYPE html><html><head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=5, user-scalable=yes">
<style>body{margin:0;background:#121212}img{display:block;width:100%;height:auto}</style>
</head><body><img id="image" alt="Infografis"><script>
const image = document.getElementById('image');
image.onload = () => ContentStatus.postMessage('ready');
image.onerror = () => ContentStatus.postMessage('error:Gagal memuat gambar.');
image.src = $source;
</script></body></html>''';
}
