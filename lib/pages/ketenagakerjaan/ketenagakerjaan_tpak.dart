import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class TPAKPage extends StatelessWidget {
  const TPAKPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Tingkat Partisipasi Angkatan Kerja (TPAK)',
      htmlAssetPath: 'assets/web/ketenagakerjaan_tpak.html',
    );
  }
}
