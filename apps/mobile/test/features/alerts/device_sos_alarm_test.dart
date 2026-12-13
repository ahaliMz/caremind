import 'package:caremind/features/alerts/data/device_sos_alarm.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('the SOS alarm is one instance for the app and starts silent', () {
    final a = DeviceSosAlarm.instance;
    final b = DeviceSosAlarm.instance;
    expect(identical(a, b), isTrue);
    expect(a.isRinging, isFalse);
    expect(a.ringingFor, isNull);
  });

  test('stop resets the SOS alarm', () {
    final alarm = DeviceSosAlarm.instance..stop();
    expect(alarm.isRinging, isFalse);
    expect(alarm.ringingFor, isNull);
  });
}
