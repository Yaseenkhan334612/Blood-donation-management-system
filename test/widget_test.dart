import 'package:blood_donation_management/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CNIC is masked', () {
    expect(maskCnic('1730112345675'), '17301-*******-5');
  });

  test('initials', () {
    expect(initials('Yaseen Khan'), 'YK');
  });
}
