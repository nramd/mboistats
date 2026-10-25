import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class LajuPertumbuhan extends StatelessWidget {
  const LajuPertumbuhan({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Laju Pertumbuhan Ekonomi',
      htmlAssetPath: 'assets/web/perekonomian_lpe.html',
    );
  }
}
