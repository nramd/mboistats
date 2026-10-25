import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class UsiaHarapanHidupPage extends StatelessWidget {
  const UsiaHarapanHidupPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Usia Harapan Hidup',
      htmlAssetPath: 'assets/web/ipm_uhh.html',
    );
  }
}
