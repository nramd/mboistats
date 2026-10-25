import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class PendudukLowokwaruPage extends StatelessWidget {
  const PendudukLowokwaruPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Penduduk Lowokwaru',
      htmlAssetPath: 'assets/web/kependudukan_lowokwaru.html',
    );
  }
}
