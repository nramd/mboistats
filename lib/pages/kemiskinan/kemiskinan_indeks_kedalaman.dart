import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class IndeksKedalamanKemiskinanPage extends StatelessWidget {
  const IndeksKedalamanKemiskinanPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Indeks Kedalaman Kemiskinan',
      htmlAssetPath: 'assets/web/kemiskinan_indeks_kedalaman.html',
    );
  }
}
