import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class PendudukKlojenPage extends StatelessWidget {
  const PendudukKlojenPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Penduduk Klojen',
      htmlAssetPath: 'assets/web/kependudukan_klojen.html',
    );
  }
}
