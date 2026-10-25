import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class PDRB extends StatelessWidget {
  const PDRB({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'PDRB Menurut Lapangan Usaha',
      htmlAssetPath: 'assets/web/perekonomian_pdrb_lapus.html',
    );
  }
}
