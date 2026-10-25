import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class PenganggurPendidikanPage extends StatelessWidget {
  const PenganggurPendidikanPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Penganggur Menurut Pendidikan',
      htmlAssetPath: 'assets/web/ketenagakerjaan_penganggur_pendidikan.html',
    );
  }
}
