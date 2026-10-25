import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class PengeluaranPerkapitaPage extends StatelessWidget {
  const PengeluaranPerkapitaPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Pengeluaran Perkapita',
      htmlAssetPath: 'assets/web/kesejahteraan_pengeluaran_perkapita.html',
    );
  }
}
