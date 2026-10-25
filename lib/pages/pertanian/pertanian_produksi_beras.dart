import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class ProduksiBerasPage extends StatelessWidget {
  const ProduksiBerasPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Produksi Beras',
      htmlAssetPath: 'assets/web/pertanian_produksi_beras.html',
    );
  }
}
