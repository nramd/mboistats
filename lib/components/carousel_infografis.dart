import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:saf/saf.dart';
import 'package:mboistats/components/bps_cover_image.dart';
import 'package:mboistats/services/bps_api_service.dart';
import 'package:mboistats/utils/download_helper.dart';
import '../theme.dart';

class CarouselInfografis extends StatefulWidget {
  const CarouselInfografis({Key? key}) : super(key: key);

  @override
  _CarouselInfografisState createState() => _CarouselInfografisState();
}

class _CarouselInfografisState extends State<CarouselInfografis> {
  late Saf saf;
  List<Map<String, dynamic>> dataInfografis = [];

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    try {
      final infographic = await BpsApiService.fetchLiveContentList(
        model: 'infographic',
        page: 1,
      );
      if (mounted && infographic.isNotEmpty) {
        setState(() {
          dataInfografis = infographic;
        });
      }
    } catch (_) {}
  }

  @override
  Widget build(BuildContext context) {
    return dataInfografis.isEmpty
        ? const Center(
            child: CircularProgressIndicator(),
          )
        : Column(
            children: [
              const Padding(
                padding: EdgeInsets.only(
                  top: 24.0,
                  bottom: 16.0,
                ),
                child: Text(
                  'INFOGRAFIS',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              CarouselSlider(
                options: CarouselOptions(
                  height: 450,
                  enlargeCenterPage: true,
                  autoPlay: true,
                  aspectRatio: 3 / 4,
                ),
                items: dataInfografis.map((item) {
                  return GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        '/image_viewer',
                        arguments: {
                          'imageUrl': item['content_url'] ?? item['img'] ?? '',
                          'title': item['title'] ?? 'Infografis',
                        },
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 8.0),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(15),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.2),
                            spreadRadius: 2,
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(15),
                        child: BpsCoverImage(
                          imageUrl: (item['cover_url'] ?? item['img'] ?? '')
                              .toString(),
                          title: (item['title'] ?? '').toString(),
                          contentType: 'infografis',
                          width: MediaQuery.of(context).size.width,
                          fit: BoxFit.cover,
                          fallback: Container(
                            color: blueLighter,
                            child: const Center(
                              child: Icon(Icons.image,
                                  color: blueNormal, size: 48),
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          );
  }

  void openDownloadConfirmation(
      BuildContext context, String tautan, String judul, String tglrilis) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            judul,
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
                        imageUrl: tautan,
                        title: judul,
                        contentType: 'infografis',
                        fit: BoxFit.fill,
                        fallback: const Icon(Icons.image_not_supported),
                      ),
                      Text(
                        "Tanggal Rilis: $tglrilis",
                        textAlign: TextAlign.center,
                        style:
                            const TextStyle(fontSize: 12, color: Colors.grey),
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
                  onPressed: () {
                    Navigator.pop(context, false);
                  },
                  child: const Text("Tutup"),
                ),
                const SizedBox(width: 16), // space between buttons
                TextButton(
                  onPressed: () async {
                    Navigator.pop(context);
                    await downloadAndShowConfirmation(context, tautan, judul);
                  },
                  child: const Text("Unduh"),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Future<void> downloadAndShowConfirmation(
      BuildContext context, String imgUrl, String fileName) async {
    await DownloadHelper.downloadInfografis(
      context,
      url: imgUrl,
      fileName: fileName,
      coverUrl: imgUrl,
    );
  }
}
