import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:game_night/bootstrap/phone_photo_picker.dart';
import 'package:image/image.dart' as img;

void main() {
  test('the middle of a wide picture, small and square', () {
    final wide = img.Image(width: 900, height: 300)
      ..clear(img.ColorRgb8(0, 0, 255));
    img.fillRect(
      wide,
      x1: 300,
      y1: 0,
      x2: 599,
      y2: 299,
      color: img.ColorRgb8(255, 0, 0),
    );
    final bytes = squarePhoto(img.encodePng(wide));
    final photo = img.decodeJpg(bytes)!;
    expect((photo.width, photo.height), (320, 320));
    expect(photo.getPixel(5, 160).r, greaterThan(200));
    expect(photo.getPixel(315, 160).r, greaterThan(200));
    expect(bytes.length, lessThan(512 * 1024));
  });

  test('see-through turns white, not black', () {
    final clear = img.Image(width: 40, height: 40, numChannels: 4);
    final photo = img.decodeJpg(squarePhoto(img.encodePng(clear)))!;
    expect(photo.getPixel(10, 10).g, greaterThan(250));
  });

  test('all of a tall screenshot, not larger than it has to be', () {
    final tall = img.Image(width: 1080, height: 2400)
      ..clear(img.ColorRgb8(0, 0, 255));
    final photo = img.decodeJpg(wholePhoto(img.encodePng(tall)))!;
    expect((photo.width, photo.height), (720, 1600));
    expect(photo.getPixel(5, 1595).b, greaterThan(200));
    final small = img.Image(width: 300, height: 200);
    final kept = img.decodeJpg(wholePhoto(img.encodePng(small)))!;
    expect((kept.width, kept.height), (300, 200));
  });

  test('something else', () {
    expect(
      () => squarePhoto(Uint8List.fromList([1, 2, 3])),
      throwsFormatException,
    );
  });
}
