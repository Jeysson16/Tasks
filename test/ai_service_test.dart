import 'package:flutter_test/flutter_test.dart';
import 'package:smart_tasks/app/services/ai_service.dart';

void main() {
  test('_safeJson parses simple json', () {
    final service = AiService();
    final map = service.jsonSafeDecode('{"a":1}');
    expect(map['a'], 1);
  });
}
