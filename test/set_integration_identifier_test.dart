import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:setgreet/setgreet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  const mainChannel = MethodChannel('setgreet');

  List<MethodCall> recordCalls() {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(mainChannel, (call) async {
      calls.add(call);
      return null;
    });
    addTearDown(() => messenger.setMockMethodCallHandler(mainChannel, null));
    return calls;
  }

  test('passes the tool and the id, without initialize', () async {
    final calls = recordCalls();

    expect(Setgreet.isInitialized, isFalse);
    await Setgreet.setIntegrationIdentifier(
        SetgreetIntegrationIdentifier.posthogDistinctId, 'ph-1');
    await Setgreet.setIntegrationIdentifier(
        SetgreetIntegrationIdentifier.firebaseAppInstanceId, null);

    expect(calls.map((c) => c.method).toSet(), {'setIntegrationIdentifier'});
    expect(calls.map((c) => c.arguments), [
      {'identifier': 'posthogDistinctId', 'id': 'ph-1'},
      {'identifier': 'firebaseAppInstanceId', 'id': null},
    ]);
  });

  test('wraps a platform error in a SetgreetException', () async {
    messenger.setMockMethodCallHandler(mainChannel, (call) async {
      throw PlatformException(code: 'INVALID_ARGUMENT', message: 'boom');
    });
    addTearDown(() => messenger.setMockMethodCallHandler(mainChannel, null));

    expect(
      () => Setgreet.setIntegrationIdentifier(
          SetgreetIntegrationIdentifier.posthogDistinctId, 'ph-1'),
      throwsA(isA<SetgreetException>()
          .having((e) => e.code, 'code', 'INVALID_ARGUMENT')),
    );
  });
}
