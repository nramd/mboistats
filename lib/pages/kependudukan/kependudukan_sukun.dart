import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class PendudukSukunPage extends StatelessWidget {
  const PendudukSukunPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Penduduk Sukun',
      htmlAssetPath: 'assets/web/kependudukan_sukun.html',
    );
  }
}
