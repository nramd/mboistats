import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class IPMPage extends StatelessWidget {
  const IPMPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Indeks Pembangunan Manusia',
      htmlAssetPath: 'assets/web/ipm.html',
    );
  }
}
