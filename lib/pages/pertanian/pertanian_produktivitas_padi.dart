import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class ProduktivitasPadiPage extends StatelessWidget {
  const ProduktivitasPadiPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Produktivitas Padi',
      htmlAssetPath: 'assets/web/pertanian_produktivitas_padi.html',
    );
  }
}
