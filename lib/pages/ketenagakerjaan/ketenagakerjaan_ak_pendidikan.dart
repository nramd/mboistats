import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class AKPendidikanPage extends StatelessWidget {
  const AKPendidikanPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Angkatan Kerja Menurut Pendidikan',
      htmlAssetPath: 'assets/web/ketenagakerjaan_ak_pendidikan.html',
    );
  }
}
