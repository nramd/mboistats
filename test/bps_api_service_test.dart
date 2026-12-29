import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mboistats/services/bps_api_service.dart';

void main() {
  group('BpsApiService live WebAPI without cache', () {
    test('Normalizes live infographic items and strips BPS date suffix',
        () async {
      final mockClient = MockClient((request) async {
        expect(
          request.headers['User-Agent'],
          BpsApiService.bpsHeaders['User-Agent'],
        );
        return http.Response(
          jsonEncode({
            'status': 'OK',
            'data': [
              {'page': 1, 'pages': 1},
              [
                {
                  'title':
                      'Tingkat Penghunian Kamar Hotel di Kota Malang(1)2026-10-01',
                  'img': 'https://webapi.bps.go.id/cover.php?f=AQAD_COVER',
                  'dl': 'https://webapi.bps.go.id/download.php?f=AQAD_DL',
                  'date': '2026-10-01',
                },
              ],
            ],
          }),
          200,
        );
      });

      final list = await BpsApiService.fetchLiveContentList(
        model: 'infographic',
        page: 1,
        client: mockClient,
      );

      expect(list.length, 1);
      expect(
        list.first['title'],
        'Tingkat Penghunian Kamar Hotel di Kota Malang',
      );
      expect(
        list.first['cover_url'],
        'https://webapi.bps.go.id/cover.php?f=AQAD_COVER',
      );
      expect(
        list.first['content_url'],
        'https://webapi.bps.go.id/download.php?f=AQAD_DL',
      );
    });

    test('Always hits WebAPI directly without returning cached lists',
        () async {
      int callCount = 0;
      final mockClient = MockClient((request) async {
        callCount++;
        return http.Response(
          jsonEncode({
            'status': 'OK',
            'data': [
              {'page': 1, 'pages': 1},
              [
                {
                  'title': 'BRS Uji $callCount',
                  'thumbnail': 'https://webapi.bps.go.id/c?f=TOK_$callCount',
                  'pdf': 'https://webapi.bps.go.id/d?f=TOK_$callCount',
                },
              ],
            ],
          }),
          200,
        );
      });

      final first = await BpsApiService.fetchLiveContentList(
        model: 'pressrelease',
        page: 1,
        client: mockClient,
      );
      final second = await BpsApiService.fetchLiveContentList(
        model: 'pressrelease',
        page: 1,
        client: mockClient,
      );

      expect(callCount, 2);
      expect(first.first['content_url'], 'https://webapi.bps.go.id/d?f=TOK_1');
      expect(second.first['content_url'], 'https://webapi.bps.go.id/d?f=TOK_2');
    });

    test('Resolves fresh URLs directly without cache across calls', () async {
      int callCount = 0;
      final mockClient = MockClient((request) async {
        callCount++;
        return http.Response(
          jsonEncode({
            'status': 'OK',
            'data': [
              {'page': 1, 'pages': 1},
              [
                {
                  'title':
                      'Indeks Pembangunan Manusia (IPM) Kota Malang tahun 2026',
                  'thumbnail':
                      'https://webapi.bps.go.id/cover.php?f=AQAD_C_$callCount',
                  'pdf':
                      'https://webapi.bps.go.id/download.php?f=AQAD_PDF_$callCount',
                },
              ],
            ],
          }),
          200,
        );
      });

      final first = await BpsApiService.resolveFreshMediaUrls(
        title: 'Indeks Pembangunan Manusia (IPM) Kota Malang tahun 2026',
        preferredType: 'brs',
        client: mockClient,
      );
      final second = await BpsApiService.resolveFreshMediaUrls(
        title: 'Indeks Pembangunan Manusia (IPM) Kota Malang tahun 2026',
        preferredType: 'brs',
        client: mockClient,
      );

      expect(callCount, 2);
      expect(first, isNotNull);
      expect(second, isNotNull);
      expect(second!.contentUrl, isNot(equals(first!.contentUrl)));
      expect(second.contentUrl, contains('AQAD_PDF_2'));
    });
  });
}
