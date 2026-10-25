import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class LuasPanenPadiPage extends StatelessWidget {
  const LuasPanenPadiPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Luas Panen Padi',
      htmlAssetPath: 'assets/web/pertanian_luas_panen_padi.html',
    );
  }
}
