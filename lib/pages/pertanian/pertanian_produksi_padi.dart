import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class ProduksiPadiPage extends StatelessWidget {
  const ProduksiPadiPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Produksi Padi',
      htmlAssetPath: 'assets/web/pertanian_produksi_padi.html',
    );
  }
}
