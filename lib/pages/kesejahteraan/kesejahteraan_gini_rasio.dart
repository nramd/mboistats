import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class GiniRasioPage extends StatelessWidget {
  const GiniRasioPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Gini Rasio',
      htmlAssetPath: 'assets/web/kesejahteraan_gini_rasio.html',
    );
  }
}
