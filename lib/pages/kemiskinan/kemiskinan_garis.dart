import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class GarisKemiskinanPage extends StatelessWidget {
  const GarisKemiskinanPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Garis Kemiskinan',
      htmlAssetPath: 'assets/web/kemiskinan_garis.html',
    );
  }
}
