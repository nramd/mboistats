import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class InflasiBulananPage extends StatelessWidget {
  const InflasiBulananPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Inflasi Bulanan',
      htmlAssetPath: 'assets/web/perekonomian_inflasi_bulanan.html',
    );
  }
}
