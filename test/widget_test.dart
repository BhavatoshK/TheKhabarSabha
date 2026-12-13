import 'package:flutter_test/flutter_test.dart';
import 'package:tks_app/models.dart';

void main() {
  test('HTML decode aur strip', () {
    expect(decodeHtml('&#8216;एएमसीए&#8217;'), '‘एएमसीए’');
    expect(stripHtml('<p>नमस्ते <b>भारत</b></p>'), 'नमस्ते भारत');
  });
}
