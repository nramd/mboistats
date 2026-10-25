import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class TPTPage extends StatelessWidget {
  const TPTPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Tingkat Pengangguran Terbuka (TPT)',
      htmlAssetPath: 'assets/web/ketenagakerjaan_tpt.html',
    );
  }
}
