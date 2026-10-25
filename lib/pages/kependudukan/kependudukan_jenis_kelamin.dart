import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class KependudukanMenurutJKPage extends StatelessWidget {
  const KependudukanMenurutJKPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Penduduk Menurut Jenis Kelamin',
      htmlAssetPath: 'assets/web/kependudukan_jenis_kelamin.html',
    );
  }
}
