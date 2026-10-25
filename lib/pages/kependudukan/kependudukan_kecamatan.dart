import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class KependudukanMenurutKecamatanPage extends StatelessWidget {
  const KependudukanMenurutKecamatanPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Penduduk Menurut Kecamatan',
      htmlAssetPath: 'assets/web/kependudukan_kecamatan.html',
    );
  }
}
