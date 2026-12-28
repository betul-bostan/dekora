import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui';

import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class RoomAnalysisException implements Exception {
  const RoomAnalysisException(this.message);

  final String message;
}

class RoomDetection {
  const RoomDetection(this.label, this.bounds);

  final String label;
  final Rect bounds;
}

class RoomCutout {
  const RoomCutout(
    this.id,
    this.bounds,
    this.png, {
    this.name = 'Seçili kesit',
    this.category = 'Diğer',
    this.removalMask,
  });

  RoomCutout withDetails(String name, String category) => RoomCutout(
    id,
    bounds,
    png,
    name: name,
    category: category,
    removalMask: removalMask,
  );

  final String id;
  final Rect bounds;
  final Uint8List png;
  final String name;
  final String category;
  final String? removalMask;

  factory RoomCutout.fromJson(Map<String, dynamic> row) {
    final bounds = (row['bounds'] as List).cast<num>();
    return RoomCutout(
      row['candidateId'] as String,
      Rect.fromLTRB(
        bounds[0].toDouble(),
        bounds[1].toDouble(),
        bounds[2].toDouble(),
        bounds[3].toDouble(),
      ),
      base64Decode(row['png'] as String),
      removalMask: row['removalMask'] as String?,
    );
  }
}

Future<Map<String, dynamic>> extractPhotoParts(
  Uri base,
  Uint8List image, {
  List<Rect> boxes = const [],
  bool curtain = false,
  String? analysisId,
}) async {
  final client = http.Client();
  try {
    if (image.isEmpty) {
      throw const RoomAnalysisException(
        'Fotoğraf boş. Başka bir JPEG veya PNG seç.',
      );
    }
    final isPng = image.first == 137;
    final request = http.MultipartRequest(
      'POST',
      base.resolve('/extract-parts'),
    );
    request.files.add(
      http.MultipartFile.fromBytes(
        'file',
        image,
        filename: isPng ? 'photo.png' : 'photo.jpg',
        contentType: MediaType('image', isPng ? 'png' : 'jpeg'),
      ),
    );
    if (analysisId != null) request.fields['analysis_id'] = analysisId;
    if (boxes.isNotEmpty) {
      if (curtain) request.fields['category'] = 'Fon Perde';
      request.fields['boxes'] = jsonEncode([
        for (final box in boxes) [box.left, box.top, box.right, box.bottom],
      ]);
    }
    final response = await client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(const Duration(minutes: 4));
    if (response.statusCode != 200) {
      final fallback = switch (response.statusCode) {
        400 ||
        415 ||
        422 => 'Fotoğraf işlenemedi. Geçerli bir JPEG veya PNG seç.',
        413 => 'Fotoğraf çok büyük. Daha küçük bir fotoğraf seç.',
        503 => 'SAM servisi henüz hazır değil. Biraz sonra tekrar dene.',
        _ => 'SAM kesiti hazırlanamadı. Servisi kontrol edip tekrar dene.',
      };
      var message = fallback;
      try {
        final body = jsonDecode(utf8.decode(response.bodyBytes));
        if (body case {'detail': final String detail}
            when detail.trim().isNotEmpty) {
          message = detail;
        }
      } on FormatException {
        // Bağlantı aracısının HTML hata sayfasını kullanıcıya gösterme.
      }
      throw RoomAnalysisException(message);
    }
    final payload = jsonDecode(utf8.decode(response.bodyBytes));
    if (payload is! Map<String, dynamic> || payload['candidates'] is! List) {
      throw const FormatException(
        'SAM servisinden geçerli kesit yanıtı alınamadı.',
      );
    }
    final result = payload;
    if (analysisId != null && result['analysisId'] != analysisId) {
      throw const RoomAnalysisException(
        'Kesit bu analiz fotoğrafına ait değil.',
      );
    }
    return result;
  } on TimeoutException {
    throw const RoomAnalysisException('SAM işlemi zaman aşımına uğradı.');
  } on FormatException {
    throw const RoomAnalysisException(
      'SAM servisinden geçerli kesit yanıtı alınamadı. Tekrar dene.',
    );
  } on http.ClientException {
    throw const RoomAnalysisException('Mac’teki SAM servisine ulaşılamadı.');
  } finally {
    client.close();
  }
}

class RoomCurtain {
  const RoomCurtain(
    this.bounds,
    this.detection,
    this.cutout,
    this._alpha, {
    required this.shadow,
    required this.midtone,
    required this.highlight,
    required this.sourceBurgundy,
  });

  final Rect bounds;
  final RoomDetection detection;
  final Uint8List cutout;
  final Uint8List _alpha;
  final int shadow;
  final int midtone;
  final int highlight;
  final bool sourceBurgundy;

  String get encodedAlpha => base64Encode(_alpha);

  bool contains(Offset pixel) {
    if (!bounds.contains(pixel)) return false;
    final x = (pixel.dx - bounds.left).floor();
    final y = (pixel.dy - bounds.top).floor();
    return _alpha[y * bounds.width.toInt() + x] != 0;
  }
}

class RoomAnalysis {
  const RoomAnalysis({
    required this.analysisId,
    required this.size,
    required this.photo,
    required this.wallMask,
    required this.floorMask,
    required this.detections,
    this.curtain,
    this.curtainStatus,
    this.cutouts = const [],
    this.approvedCutoutIds,
  });

  final String analysisId;
  final Size size;
  final Uint8List photo;
  final Uint8List? wallMask;
  final Uint8List? floorMask;
  final List<RoomDetection> detections;
  final RoomCurtain? curtain;
  final String? curtainStatus;
  final List<RoomCutout> cutouts;
  final Set<String>? approvedCutoutIds;

  List<RoomCutout> get approvedCutouts => [
    for (final part in cutouts)
      if (approvedCutoutIds?.contains(part.id) ?? true) part,
  ];

  RoomAnalysis withDetections(
    List<RoomDetection> corrected, {
    List<RoomCutout>? correctedCutouts,
    Set<String>? approvedCutouts,
    bool keepCurtain = true,
  }) => RoomAnalysis(
    analysisId: analysisId,
    size: size,
    photo: photo,
    wallMask: wallMask,
    floorMask: floorMask,
    detections: List.unmodifiable(corrected),
    curtain: keepCurtain ? curtain : null,
    curtainStatus: curtainStatus,
    cutouts: List.unmodifiable(correctedCutouts ?? cutouts),
    approvedCutoutIds: approvedCutouts == null
        ? approvedCutoutIds
        : Set.unmodifiable(approvedCutouts),
  );
}

class RoomDesignBackground {
  const RoomDesignBackground(
    this.analysis,
    this.photo, {
    this.generated = false,
    this.widthCm,
    this.heightCm,
  });

  final RoomAnalysis analysis;
  final Uint8List photo;
  final bool generated;
  final double? widthCm;
  final double? heightCm;
}

const generatedRoomPreviewLabel = 'Yerel oda önizlemesi';

const roomAnalysisUrlError =
    'Analiz servisi adresi eksik veya geçersiz. Uygulamayı geçerli bir HTTP/HTTPS ROOM_ANALYSIS_URL ile başlat.';

Uri? parseRoomAnalysisUrl(String configuredUrl) {
  final base = Uri.tryParse(configuredUrl.trim());
  if (base == null ||
      !const ['http', 'https'].contains(base.scheme) ||
      base.host.isEmpty ||
      base.port < 1 ||
      base.port > 65535) {
    return null;
  }
  return base;
}

Future<RoomAnalysis> analyzeRoom(
  Uint8List photo, {
  required bool isPng,
  required Uri base,
}) async {
  final client = http.Client();
  try {
    return await _sendAnalysis(
      client,
      base,
      photo,
      isPng,
    ).timeout(const Duration(seconds: 90));
  } on TimeoutException {
    throw const RoomAnalysisException(
      'Analiz zaman aşımına uğradı. Mac’te servisi kontrol edip tekrar dene.',
    );
  } on http.ClientException {
    throw const RoomAnalysisException(
      'Analiz servisine bağlanılamadı. Wi-Fi bağlantısını, Mac’teki servisi ve adresini kontrol et.',
    );
  } finally {
    client.close();
  }
}

Future<Uint8List> requestLocalRoomPreview(
  Uri base,
  String id, {
  List<RoomCutout> cutouts = const [],
}) async {
  final client = http.Client();
  try {
    // Özgün fotoğraf Mac'te analiz kimliğiyle bulunur. Tek yerel istek.
    final request = http.Request(
      'POST',
      base.resolve('/analyses/$id/empty-room-local'),
    )..followRedirects = false;
    request.headers['cache-control'] = 'no-cache, no-store';
    if (cutouts.isNotEmpty) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode({
        'cutouts': [
          for (final cutout in cutouts)
            {
              'bounds': [
                cutout.bounds.left,
                cutout.bounds.top,
                cutout.bounds.right,
                cutout.bounds.bottom,
              ],
              'png': cutout.removalMask ?? base64Encode(cutout.png),
            },
        ],
      });
    }
    final response = await client
        .send(request)
        .then(http.Response.fromStream)
        .timeout(const Duration(seconds: 90));
    if (response.statusCode == 200 &&
        response.bodyBytes.isNotEmpty &&
        response.headers['content-type']?.startsWith('image/png') == true) {
      return response.bodyBytes;
    }
    try {
      final body = jsonDecode(utf8.decode(response.bodyBytes));
      if (body is Map && body['detail'] is String) {
        throw RoomAnalysisException(body['detail'] as String);
      }
    } on FormatException {
      // HTML veya geçersiz yanıtı kullanıcı arayüzüne taşımıyoruz.
    }
    throw const RoomAnalysisException(
      'Güvenilir yerel önizleme oluşturulamadı.',
    );
  } on TimeoutException {
    throw const RoomAnalysisException('Yerel önizleme zaman aşımına uğradı.');
  } on http.ClientException {
    throw const RoomAnalysisException(
      'Mac’teki analiz servisine bağlanılamadı.',
    );
  } finally {
    client.close();
  }
}

Future<RoomAnalysis> _sendAnalysis(
  http.Client client,
  Uri base,
  Uint8List photo,
  bool isPng,
) async {
  // Gerçek SegFormer ve YOLO çıkarımı için özgün fotoğrafı servisin
  // beklediği multipart “file” alanına ekle. EXIF yönünü servis uygular.
  final request = http.MultipartRequest('POST', base.resolve('/analyze-room'))
    ..files.add(
      http.MultipartFile.fromBytes(
        'file',
        photo,
        filename: isPng ? 'room.png' : 'room.jpg',
        contentType: MediaType('image', isPng ? 'png' : 'jpeg'),
      ),
    );
  final response = await http.Response.fromStream(await client.send(request));
  if (response.statusCode != 200) {
    throw RoomAnalysisException(switch (response.statusCode) {
      400 || 415 => 'Fotoğraf okunamadı. Geçerli bir JPEG veya PNG seç.',
      413 =>
        'Fotoğraf çok büyük. En fazla 20 MiB ve 40 milyon piksel olabilir.',
      503 => 'Analiz modelleri henüz hazır değil. Biraz sonra tekrar dene.',
      _ => 'Analiz tamamlanamadı. Mac’te servisi kontrol edip tekrar dene.',
    });
  }

  final body =
      jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
  final id = body['analysisId'] as String;
  final dimensions = body['analysisSize'] as List<dynamic>;
  final size = Size(
    (dimensions[0] as int).toDouble(),
    (dimensions[1] as int).toDouble(),
  );
  if (body['status'] != 'success' ||
      size.isEmpty ||
      !RegExp(r'^[a-f0-9]{32}$').hasMatch(id)) {
    throw const FormatException('Geçersiz analiz yanıtı.');
  }
  final rows = body['detection']['detections'] as List<dynamic>;
  final detections = rows.map((row) {
    final xyxy = (row['xyxy'] as List<dynamic>).cast<num>();
    final label = switch (row['class_name']) {
      'couch' => 'Koltuk',
      'chair' => 'Sandalye',
      'dining table' => 'Masa',
      'coffee table' => 'Sehpa',
      'chandelier' => 'Avize',
      'potted plant' => 'Saksı Bitkisi',
      'tv' => 'Televizyon',
      'tv stand' => 'TV Ünitesi',
      'flower arrangement' ||
      'flower stand' ||
      'flower arrangement on a stand' => 'Çiçek Aranjmanı',
      'floor lantern' || 'lantern' => 'Dekoratif Fener',
      'floor uplight fixture' => 'Aydınlatma',
      final String name => name,
      _ => throw const FormatException('Geçersiz eşya sınıfı.'),
    };
    return RoomDetection(
      label,
      Rect.fromLTRB(
        xyxy[0].toDouble(),
        xyxy[1].toDouble(),
        xyxy[2].toDouble(),
        xyxy[3].toDouble(),
      ),
    );
  }).toList();

  final outputs = body['outputs'] as Map<String, dynamic>;
  Future<Uint8List?> download(
    String key,
    String filename, {
    bool optional = false,
  }) async {
    final path = outputs[key];
    if (optional && path == null) return null;
    if (path != '/outputs/$id/$filename') {
      throw const FormatException('Analiz çıktısı bu fotoğrafa ait değil.');
    }
    final asset = await client.get(base.resolve(path as String));
    if (optional &&
        (asset.statusCode == 404 ||
            asset.statusCode == 410 ||
            (asset.statusCode == 200 && asset.bodyBytes.isEmpty))) {
      return null;
    }
    if (asset.statusCode != 200 || asset.bodyBytes.isEmpty) {
      throw const RoomAnalysisException(
        'Analiz görselleri alınamadı. Tekrar dene.',
      );
    }
    return asset.bodyBytes;
  }

  final images = await Future.wait([
    download('analysis_input', 'analysis_input.jpg'),
    download('wall_mask', 'wall_mask.png', optional: true),
    download('floor_mask', 'floor_mask.png', optional: true),
  ]);
  final curtainInfo = body['curtain'] as Map<String, dynamic>?;
  var curtainStatus = curtainInfo?['status'] as String?;
  RoomCurtain? curtain;
  if (curtainInfo != null && curtainStatus == 'found') {
    try {
      final cutout = await download(
        'curtain_cutout',
        'curtain_cutout.png',
        optional: true,
      );
      if (cutout == null) throw const FormatException('Perde maskesi eksik.');
      curtain = await _decodeCurtain(curtainInfo, cutout, size);
    } on Exception {
      curtainStatus = 'unavailable';
    }
  }
  return RoomAnalysis(
    analysisId: id,
    size: size,
    photo: images[0]!,
    wallMask: images[1],
    floorMask: images[2],
    detections: detections,
    curtain: curtain,
    curtainStatus: curtainStatus,
  );
}

Future<RoomCurtain> _decodeCurtain(
  Map<String, dynamic> info,
  Uint8List cutout,
  Size size,
) async {
  Rect rect(dynamic raw) {
    final xyxy = (raw as List).cast<num>().map((n) => n.toDouble()).toList();
    if (xyxy.length != 4 || xyxy.any((value) => !value.isFinite)) {
      throw const FormatException('Perde koordinatları geçersiz.');
    }
    final rect = Rect.fromLTRB(xyxy[0], xyxy[1], xyxy[2], xyxy[3]);
    if (rect.isEmpty ||
        rect.left < 0 ||
        rect.top < 0 ||
        rect.right > size.width ||
        rect.bottom > size.height) {
      throw const FormatException('Perde koordinatları fotoğraf dışında.');
    }
    return rect;
  }

  final bounds = rect(info['bounds']);
  final detection = RoomDetection('Perde', rect(info['detection']['xyxy']));
  final codec = await instantiateImageCodec(cutout);
  try {
    final image = (await codec.getNextFrame()).image;
    try {
      if (image.width != bounds.width ||
          image.height != bounds.height ||
          bounds.left != bounds.left.round() ||
          bounds.top != bounds.top.round()) {
        throw const FormatException('Perde maskesi boyutu geçersiz.');
      }
      final rgba = (await image.toByteData(
        format: ImageByteFormat.rawStraightRgba,
      ))!;
      final alpha = Uint8List(image.width * image.height);
      final luminance = List.filled(256, 0);
      var visible = 0;
      var burgundy = 0;
      for (var i = 0; i < alpha.length; i++) {
        final offset = i * 4;
        alpha[i] = rgba.getUint8(offset + 3);
        if (alpha[i] == 0) continue;
        final r = rgba.getUint8(offset);
        final g = rgba.getUint8(offset + 1);
        final b = rgba.getUint8(offset + 2);
        final luma = (0.2126 * r + 0.7152 * g + 0.0722 * b).round();
        luminance[luma]++;
        visible++;
        if (r >= g + 14 && r >= b + 10 && b >= g - 7 && luma < 110) {
          burgundy++;
        }
      }
      if (visible == 0) throw const FormatException('Perde maskesi boş.');
      // Aydınlık dağılımı her zaman özgün kumaş kesitinin alfa içinden ölçülür.
      // Bir önceki renk önizlemesi bu dağılıma veya maske verisine girmez.
      int percentile(double fraction) {
        final rank = (fraction * visible).ceil();
        var cumulative = 0;
        for (var value = 0; value < luminance.length; value++) {
          cumulative += luminance[value];
          if (cumulative >= rank) return value;
        }
        return 255;
      }

      return RoomCurtain(
        bounds,
        detection,
        cutout,
        alpha,
        shadow: percentile(.02),
        midtone: percentile(.5),
        highlight: percentile(.98),
        sourceBurgundy: burgundy >= .65 * visible,
      );
    } finally {
      image.dispose();
    }
  } finally {
    codec.dispose();
  }
}
