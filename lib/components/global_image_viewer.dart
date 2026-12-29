import 'package:mboistats/components/webview_content.dart';
import 'package:flutter/material.dart';
import 'package:mboistats/services/bps_api_service.dart';
import 'package:mboistats/theme.dart';
import 'package:mboistats/utils/download_helper.dart';

class GlobalImageViewer extends StatefulWidget {
  final String imageUrl;
  final String title;

  const GlobalImageViewer({
    Key? key,
    required this.imageUrl,
    this.title = 'Infografis',
  }) : super(key: key);

  @override
  State<GlobalImageViewer> createState() => _GlobalImageViewerState();
}

class _GlobalImageViewerState extends State<GlobalImageViewer> {
  bool _isDownloading = false;
  late String _activeUrl;
  bool _resolvingInitial = false;

  @override
  void initState() {
    super.initState();
    _activeUrl = widget.imageUrl;
    if (_activeUrl.isEmpty) {
      _resolveInitialUrl();
    }
  }

  Future<void> _resolveInitialUrl() async {
    setState(() => _resolvingInitial = true);
    final freshUrl = await _resolveFreshUrl('');
    if (!mounted) return;
    setState(() {
      if (freshUrl != null && freshUrl.isNotEmpty) {
        _activeUrl = freshUrl;
      }
      _resolvingInitial = false;
    });
  }

  Future<String?> _resolveFreshUrl(String failedUrl) async {
    final fresh = await BpsApiService.resolveFreshMediaUrls(
      title: widget.title,
      preferredType: 'infografis',
      forceRefresh: true,
    );
    final candidates = <String>[
      if (fresh?.contentUrl != null && fresh!.contentUrl!.isNotEmpty)
        fresh.contentUrl!,
      if (fresh?.coverUrl != null && fresh!.coverUrl!.isNotEmpty)
        fresh.coverUrl!,
    ];
    for (final candidate in candidates) {
      if (candidate != failedUrl) {
        if (mounted) {
          setState(() => _activeUrl = candidate);
        } else {
          _activeUrl = candidate;
        }
        return candidate;
      }
    }
    return null;
  }

  Future<void> _downloadImage() async {
    setState(() {
      _isDownloading = true;
    });
    try {
      await DownloadHelper.downloadInfografis(
        context,
        url: _activeUrl,
        fileName: widget.title,
        coverUrl: _activeUrl,
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDownloading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title:
            Text(widget.title, style: pjsBold16.copyWith(color: Colors.white)),
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          if (_isDownloading)
            const Center(
              child: Padding(
                padding: EdgeInsets.only(right: 16.0),
                child: SizedBox(
                  width: 24,
                  height: 24,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.download, color: Colors.white),
              onPressed: _activeUrl.isEmpty ? null : _downloadImage,
            ),
        ],
      ),
      body: _resolvingInitial
          ? const Center(child: CircularProgressIndicator(color: Colors.white))
          : _activeUrl.isEmpty
              ? const Center(
                  child: Text(
                    'Tautan infografis tidak tersedia.',
                    style: TextStyle(color: Colors.white70),
                  ),
                )
              : WebViewContent.image(
                  url: _activeUrl,
                  onResolveFallbackUrl: _resolveFreshUrl,
                ),
    );
  }
}
