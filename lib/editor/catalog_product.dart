import 'dart:convert';
import 'dart:typed_data';

const eventNames = [
  'Kına',
  'Söz / Nişan',
  'Düğün',
  'Bride',
  'Doğum Günü',
  'Cinsiyet Partisi',
];
const productCategories = [
  'Fon Perde',
  'Çiçek',
  'Balon',
  'LED',
  'Taht',
  'Diğer',
];
const creamFabricTone = 0xfff2e6ce;
const burgundyFabricTone = 0xff711723;

const catalogColors = <String, int>{
  'Altın': 0xffd6b463,
  'Gümüş': 0xffc5c8ca,
  'Siyah': 0xff29252a,
  'Bordo': 0xffae4062,
  'Krem': 0xffeee0be,
  'Pembe': 0xffffacc9,
};

class CatalogProduct {
  const CatalogProduct({
    required this.id,
    required this.name,
    required this.event,
    required this.category,
    required this.png,
    required this.aspectRatio,
    required this.price,
    required this.width,
    required this.height,
    required this.stock,
    this.colors = const [],
    this.available = true,
  });

  final String id;
  final String name;
  final String event;
  final String category;
  final Uint8List png;
  final double aspectRatio;
  final int price;
  final double? width;
  final double? height;
  final int stock;
  final List<String> colors;
  final bool available;

  Map<String, Object?> toJson() => {
    'id': id,
    'name': name,
    'event': event,
    'category': category,
    'png': base64Encode(png),
    'aspectRatio': aspectRatio,
    'price': price,
    'width': width,
    'height': height,
    'stock': stock,
    'colors': colors,
    'available': available,
  };

  factory CatalogProduct.fromJson(Map<String, dynamic> data) {
    final id = data['id'] as String;
    final name = data['name'] as String;
    final event = data['event'] as String;
    final category = data['category'] as String;
    final png = base64Decode(data['png'] as String);
    final aspect = (data['aspectRatio'] as num).toDouble();
    final price = data['price'] as int;
    final stock = data['stock'] as int;
    final colors = (data['colors'] as List? ?? const []).cast<String>();
    double? measure(String key) {
      final value = (data[key] as num?)?.toDouble();
      if (value != null && (!value.isFinite || value <= 0)) {
        throw const FormatException('Ürün ölçüsü geçersiz.');
      }
      return value;
    }

    if (!RegExp(r'^p\d{10,24}$').hasMatch(id) ||
        name.trim().isEmpty ||
        name.length > 80 ||
        !eventNames.contains(event) ||
        !productCategories.contains(category) ||
        price < 0 ||
        price > 9999999999 ||
        stock < 0 ||
        stock > 999 ||
        colors.any((color) => !catalogColors.containsKey(color)) ||
        !aspect.isFinite ||
        aspect < .01 ||
        aspect > 100 ||
        png.length < 8 ||
        png.length > 3 * 1024 * 1024 ||
        png[0] != 137 ||
        png[1] != 80 ||
        png[2] != 78 ||
        png[3] != 71) {
      throw const FormatException('Ürün verisi geçersiz.');
    }
    return CatalogProduct(
      id: id,
      name: name,
      event: event,
      category: category,
      png: png,
      aspectRatio: aspect,
      price: price,
      width: measure('width'),
      height: measure('height'),
      stock: stock,
      colors: List.unmodifiable(colors.toSet()),
      available: data['available'] as bool? ?? true,
    );
  }
}

int? priceFromText(String value) {
  final text = value.trim().replaceAll(',', '.');
  if (!RegExp(r'^\d{1,8}(\.\d{1,2})?$').hasMatch(text)) return null;
  final parts = text.split('.');
  return int.parse(parts.first) * 100 +
      (parts.length == 1 ? 0 : int.parse(parts.last.padRight(2, '0')));
}

String priceLabel(int cents) {
  final lira = cents ~/ 100;
  final fraction = cents % 100;
  return fraction == 0
      ? '$lira TL'
      : '$lira,${fraction.toString().padLeft(2, '0')} TL';
}
