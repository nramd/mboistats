import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class TingkatKemiskinanPage extends StatelessWidget {
  const TingkatKemiskinanPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Tingkat Kemiskinan',
      htmlAssetPath: 'assets/web/kemiskinan_tingkat.html',
    );
  }
}
