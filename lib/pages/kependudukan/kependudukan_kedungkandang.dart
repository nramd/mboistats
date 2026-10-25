import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class PendudukKedungkandangPage extends StatelessWidget {
  const PendudukKedungkandangPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Penduduk Kedungkandang',
      htmlAssetPath: 'assets/web/kependudukan_kedungkandang.html',
    );
  }
}
