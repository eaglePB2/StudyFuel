import 'package:flutter_test/flutter_test.dart';

import '../../integration_test/support/advance_order.dart';

void main() {
  test('backendOrigin strips the /api path', () {
    expect(backendOrigin('http://10.0.2.2:8000/api'), 'http://10.0.2.2:8000');
    expect(backendOrigin('http://10.0.2.2:8000/api/'), 'http://10.0.2.2:8000');
    expect(backendOrigin('http://10.0.2.2:8000'), 'http://10.0.2.2:8000');
    expect(backendOrigin('https://x.test/api'), 'https://x.test');
  });
}
