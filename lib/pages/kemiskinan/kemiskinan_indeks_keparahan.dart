import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class IndeksKeparahanKemiskinanPage extends StatelessWidget {
  const IndeksKeparahanKemiskinanPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Indeks Keparahan Kemiskinan',
      htmlAssetPath: 'assets/web/kemiskinan_indeks_keparahan.html',
    );
  }
}
