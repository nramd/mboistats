/**
 * Helper sinkron untuk memuat data variabel BPS Web API yang membatasi
 * parameter `/th/` maksimal 3 tahun per permintaan (HTTP 400 untuk `/th/1:/`).
 * Mengambil daftar `th_id` melalui `model/th`, lalu mengunduh per chunk <= 3 tahun
 * dan menggabungkan `tahun` serta `datacontent` agar kompatibel dengan skrip grafik/tabel WebView.
 */
function fetchBpsVarDataSync(varId, useLangInd) {
  var domain = '3573';
  var key = '9db89e91c3c142df678e65a78c4e547f';
  var base = 'https://webapi.bps.go.id/v1/api/list';
  var langSegment = useLangInd ? '/lang/ind' : '';

  function syncGetJson(targetUrl) {
    var xhr = new XMLHttpRequest();
    xhr.open('GET', targetUrl, false);
    xhr.send();
    if (xhr.status === 200) {
      return JSON.parse(xhr.responseText);
    }
    console.log('HTTP error', xhr.status, xhr.statusText, targetUrl);
    return null;
  }

  var thUrl = base + '/model/th/domain/' + domain + '/var/' + varId + '/key/' + key;
  var thDecoded = syncGetJson(thUrl);
  if (!thDecoded || !thDecoded.data || thDecoded.data.length < 2 || !thDecoded.data[1]) {
    return undefined;
  }

  var thItems = thDecoded.data[1];
  var thIdsMap = {};
  var thIds = [];
  for (var i = 0; i < thItems.length; i++) {
    var parsed = parseInt(thItems[i].th_id, 10);
    if (!isNaN(parsed) && !thIdsMap[parsed]) {
      thIdsMap[parsed] = true;
      thIds.push(parsed);
    }
  }
  thIds.sort(function (a, b) { return a - b; });
  if (thIds.length === 0) {
    return undefined;
  }

  // Ambil maksimal 10 tahun terakhir (sesuai rentang penyajian grafik/tabel)
  var selectedIds = thIds.length > 10 ? thIds.slice(thIds.length - 10) : thIds;

  // Bagi menjadi kelompok dengan selisih (last - first) < 3 (maksimal 3 tahun per call)
  var chunks = [];
  for (var j = 0; j < selectedIds.length; j++) {
    var id = selectedIds[j];
    if (chunks.length === 0 || (id - chunks[chunks.length - 1][0]) >= 3) {
      chunks.push([id]);
    } else {
      chunks[chunks.length - 1].push(id);
    }
  }

  var mergedJson = null;
  var mergedTahunByVal = {};
  var mergedDataContent = {};

  for (var c = 0; c < chunks.length; c++) {
    var chunk = chunks[c];
    var thParam = chunk.length === 1 ? String(chunk[0]) : (chunk[0] + ':' + chunk[chunk.length - 1]);
    var dataUrl = base + '/model/data' + langSegment + '/domain/' + domain + '/var/' + varId + '/th/' + thParam + '/key/' + key;
    var chunkMap = syncGetJson(dataUrl);
    if (chunkMap && chunkMap.status === 'OK') {
      if (!mergedJson) {
        mergedJson = {};
        for (var k in chunkMap) {
          if (Object.prototype.hasOwnProperty.call(chunkMap, k)) {
            mergedJson[k] = chunkMap[k];
          }
        }
      }
      if (Array.isArray(chunkMap.tahun)) {
        for (var t = 0; t < chunkMap.tahun.length; t++) {
          var tObj = chunkMap.tahun[t];
          if (tObj && (tObj.val !== undefined || tObj.label !== undefined)) {
            var tKey = String(tObj.val !== undefined ? tObj.val : tObj.label);
            mergedTahunByVal[tKey] = tObj;
          }
        }
      }
      if (chunkMap.datacontent && typeof chunkMap.datacontent === 'object') {
        for (var dcKey in chunkMap.datacontent) {
          if (Object.prototype.hasOwnProperty.call(chunkMap.datacontent, dcKey)) {
            mergedDataContent[dcKey] = chunkMap.datacontent[dcKey];
          }
        }
      }
    }
  }

  if (!mergedJson) {
    return undefined;
  }

  var mergedTahun = [];
  for (var tk in mergedTahunByVal) {
    if (Object.prototype.hasOwnProperty.call(mergedTahunByVal, tk)) {
      mergedTahun.push(mergedTahunByVal[tk]);
    }
  }
  mergedTahun.sort(function (a, b) {
    return (parseInt(a.val, 10) || 0) - (parseInt(b.val, 10) || 0);
  });

  mergedJson.tahun = mergedTahun;
  mergedJson.datacontent = mergedDataContent;
  return mergedJson;
}
