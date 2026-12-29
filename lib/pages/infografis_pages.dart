import 'package:mboistats/components/bps_cover_image.dart';
import 'package:mboistats/components/global_image_viewer.dart';
import 'package:flutter/material.dart';
import 'package:mboistats/services/bps_api_service.dart';
import 'package:mboistats/theme.dart';
import 'package:saf/saf.dart';
import 'package:mboistats/utils/download_helper.dart';

class InfografisPages extends StatefulWidget {
  const InfografisPages({Key? key}) : super(key: key);

  @override
  _InfografisPagesState createState() => _InfografisPagesState();
}

class _InfografisPagesState extends State<InfografisPages> {
  late Saf saf;
  List<Map<String, dynamic>> dataInfografis = [];
  int currentPage = 1;
  bool isLoading = false;
  bool hasMore = true;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    fetchDataInfografis();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
              _scrollController.position.maxScrollExtent - 200 &&
          !isLoading &&
          hasMore) {
        fetchDataInfografis();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> fetchDataInfografis() async {
    if (isLoading) return;
    setState(() => isLoading = true);

    try {
      final infografis = await BpsApiService.fetchLiveContentList(
        model: 'infographic',
        page: currentPage,
      );

      if (!mounted) return;
      if (infografis.isEmpty) {
        setState(() => hasMore = false);
      } else {
        setState(() {
          currentPage++;
          dataInfografis.addAll(infografis);
          if (infografis.length < 10) {
            hasMore = false;
          }
        });
      }
    } catch (_) {
      // Handle error
    } finally {
      if (mounted) {
        setState(() => isLoading = false);
      }
    }
  }

  void openDownloadConfirmation(BuildContext context, String imageUrl,
      int index, String imageTitle) async {
    try {
      bool confirmDownload = await showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: Text(
              dataInfografis[index]["title"],
              textAlign: TextAlign.center,
              style: bold16.copyWith(color: dark1),
            ),
            content: SingleChildScrollView(
              child: Row(
                children: [
                  Flexible(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        BpsCoverImage(
                          imageUrl: (dataInfografis[index]['cover_url'] ??
                                  dataInfografis[index]['img'] ??
                                  '')
                              .toString(),
                          title:
                              (dataInfografis[index]['title'] ?? '').toString(),
                          contentType: 'infografis',
                          fit: BoxFit.fill,
                          fallback: const Icon(Icons.image_not_supported),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Tanggal Rilis: ${dataInfografis[index]["date"]}",
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text("Tutup"),
                  ),
                  const SizedBox(width: 16), // spacing between buttons
                  TextButton(
                    onPressed: () async {
                      Navigator.pop(context, false);
                      String imageTitle = dataInfografis[index]["title"];
                      await downloadAndShowConfirmation(
                          context, imageUrl, imageTitle);
                    },
                    child: const Text("Unduh"),
                  ),
                ],
              ),
            ],
          );
        },
      );

      if (confirmDownload == true) {
        downloadAndShowConfirmation(context, imageUrl, imageTitle);
      }
    } catch (error) {}
  }

  Future<void> downloadAndShowConfirmation(
      BuildContext context, String pdfUrl, String fileName) async {
    await DownloadHelper.downloadInfografis(
      context,
      url: pdfUrl,
      fileName: fileName,
      coverUrl: pdfUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Infografis'),
        leading: IconButton(
          icon: Image.asset('assets/icons/left-arrow.png', height: 25),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: GridView.builder(
        controller: _scrollController,
        itemCount: dataInfografis.length + (hasMore ? 1 : 0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 0.75,
        ),
        padding: const EdgeInsets.all(16),
        itemBuilder: (context, index) {
          if (index == dataInfografis.length) {
            return const Center(child: CircularProgressIndicator());
          }

          return InkWell(
            onTap: () {
              final String imageUrl = (dataInfografis[index]["content_url"] ??
                      dataInfografis[index]["img"] ??
                      '')
                  .toString();
              final String title =
                  (dataInfografis[index]["title"] ?? 'Infografis').toString();
              Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        GlobalImageViewer(imageUrl: imageUrl, title: title),
                  ));
            },
            child: Container(
              clipBehavior: Clip.hardEdge,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(15),
                border: Border.all(color: dark4),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.transparent,
                    spreadRadius: 2,
                    blurRadius: 4,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: BpsCoverImage(
                      imageUrl: (dataInfografis[index]['cover_url'] ??
                              dataInfografis[index]['img'] ??
                              '')
                          .toString(),
                      title: (dataInfografis[index]['title'] ?? '').toString(),
                      contentType: 'infografis',
                      fit: BoxFit.cover,
                      width: double.infinity,
                      fallback: const Icon(Icons.image_not_supported),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Text(
                          dataInfografis[index]["title"],
                          style: TextStyle(
                            fontSize: 10,
                            color: dark1,
                            fontWeight: FontWeight.bold,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
