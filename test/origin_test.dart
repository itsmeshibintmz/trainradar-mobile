import 'package:flutter_test/flutter_test.dart';
import 'package:trainradar/main.dart';

void main() {
  test('accepts TrainRadar pages and the Android location origin', () {
    for (final url in [
      'https://trainradar.co.in',
      'https://trainradar.co.in:443/?train=123#map',
    ]) {
      expect(isTrainRadar(Uri.parse(url)), isTrue);
    }
  });

  test('rejects unrelated origins and ambiguous links', () {
    for (final url in [
      '',
      'http://trainradar.co.in',
      'https://trainradar.co.in.example.org',
      'https://trainradar.co.in@evil.example',
      'https://user@trainradar.co.in',
      'https://trainradar.co.in:8080',
      'javascript:alert(1)',
      'file:///tmp/index.html',
      'https://[',
    ]) {
      expect(isTrainRadar(Uri.tryParse(url)), isFalse, reason: url);
    }
  });
}
