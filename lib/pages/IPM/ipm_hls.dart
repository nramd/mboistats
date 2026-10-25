import 'package:flutter/material.dart';
import 'package:mboistats/components/generic_webview_page.dart';

class HarapanLamaSekolahPage extends StatelessWidget {
  const HarapanLamaSekolahPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const GenericWebViewPage(
      title: 'Harapan Lama Sekolah',
      htmlAssetPath: 'assets/web/ipm_hls.html',
    );
  }
}
