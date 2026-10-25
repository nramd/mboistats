import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class InflasiTahunanPage extends StatelessWidget {
  const InflasiTahunanPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Inflasi Tahun Kalender',
      htmlAssetPath: 'assets/web/perekonomian_inflasi_tahunan.html',
    );
  }
}
