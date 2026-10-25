import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class RataRataLamaSekolahPage extends StatelessWidget {
  const RataRataLamaSekolahPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Rata-Rata Lama Sekolah',
      htmlAssetPath: 'assets/web/ipm_rls.html',
    );
  }
}
