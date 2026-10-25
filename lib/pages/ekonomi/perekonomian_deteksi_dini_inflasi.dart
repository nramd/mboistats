import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class DeteksiDiniInflasiPage extends StatelessWidget {
  const DeteksiDiniInflasiPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Deteksi Dini Inflasi',
      url: 'https://s.bps.go.id/deteksi_dini_inflasi',
    );
  }
}
