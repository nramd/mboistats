import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class PendudukBlimbingPage extends StatelessWidget {
  const PendudukBlimbingPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Penduduk Blimbing',
      htmlAssetPath: 'assets/web/kependudukan_blimbing.html',
    );
  }
}
