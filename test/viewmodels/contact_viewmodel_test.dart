import 'package:fake_async/fake_async.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:personal_portfolio/ui/views/contact/contact_viewmodel.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const String email = 'mhdarshaddeveloper@gmail.com';
  const String phone = '+91 9778490225';

  late List<MethodCall> calls;
  late bool failCopy;

  setUp(() {
    calls = <MethodCall>[];
    failCopy = false;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform,
            (MethodCall call) async {
      if (call.method != 'Clipboard.setData') return null;
      calls.add(call);
      if (failCopy) {
        throw PlatformException(code: 'clipboard_unavailable');
      }
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(SystemChannels.platform, null);
  });

  group('ContactViewModel', () {
    test('starts with nothing copied', () {
      final ContactViewModel viewModel = ContactViewModel();

      expect(viewModel.copiedValue, isNull);
      expect(viewModel.isCopied(email), isFalse);

      viewModel.dispose();
    });

    test('copies the value and exposes feedback for two seconds', () {
      fakeAsync((FakeAsync async) {
        final ContactViewModel viewModel = ContactViewModel();
        bool? result;

        viewModel.copyToClipboard(email).then((bool ok) => result = ok);
        async.flushMicrotasks();

        expect(result, isTrue);
        expect(viewModel.copiedValue, email);
        expect(viewModel.isCopied(email), isTrue);
        expect(viewModel.isCopied(phone), isFalse);
        expect(calls.single.method, 'Clipboard.setData');
        expect(
          (calls.single.arguments as Map<Object?, Object?>)['text'],
          email,
        );

        async.elapse(const Duration(milliseconds: 1900));
        expect(viewModel.isCopied(email), isTrue);

        async.elapse(const Duration(milliseconds: 200));
        expect(viewModel.copiedValue, isNull);
        expect(viewModel.isCopied(email), isFalse);

        viewModel.dispose();
      });
    });

    test('reports failure and leaves state untouched when the clipboard throws',
        () {
      fakeAsync((FakeAsync async) {
        failCopy = true;
        final ContactViewModel viewModel = ContactViewModel();
        bool? result;

        viewModel.copyToClipboard(email).then((bool ok) => result = ok);
        async.flushMicrotasks();

        expect(result, isFalse);
        expect(viewModel.copiedValue, isNull);

        viewModel.dispose();
      });
    });

    test('a later copy cancels the earlier reset timer', () {
      fakeAsync((FakeAsync async) {
        final ContactViewModel viewModel = ContactViewModel();

        viewModel.copyToClipboard(email);
        async.flushMicrotasks();
        async.elapse(const Duration(seconds: 1));

        viewModel.copyToClipboard(phone);
        async.flushMicrotasks();

        // The first timer must not clear the second value.
        async.elapse(const Duration(milliseconds: 1200));
        expect(viewModel.copiedValue, phone);
        expect(viewModel.isCopied(phone), isTrue);

        async.elapse(const Duration(milliseconds: 900));
        expect(viewModel.copiedValue, isNull);

        viewModel.dispose();
      });
    });

    test('notifies listeners for the copy and the reset', () {
      fakeAsync((FakeAsync async) {
        final ContactViewModel viewModel = ContactViewModel();
        int notifications = 0;
        viewModel.addListener(() => notifications++);

        viewModel.copyToClipboard(email);
        async.flushMicrotasks();
        expect(notifications, 1);

        async.elapse(const Duration(seconds: 2));
        expect(notifications, 2);

        viewModel.dispose();
      });
    });

    test('dispose cancels the pending reset without notifying', () {
      fakeAsync((FakeAsync async) {
        final ContactViewModel viewModel = ContactViewModel();
        int notifications = 0;
        viewModel.addListener(() => notifications++);

        viewModel.copyToClipboard(email);
        async.flushMicrotasks();
        expect(notifications, 1);

        viewModel.dispose();
        async.elapse(const Duration(seconds: 5));

        expect(notifications, 1);
        expect(viewModel.copiedValue, email);
      });
    });

    test('repeated copies of the same value keep working', () {
      fakeAsync((FakeAsync async) {
        final ContactViewModel viewModel = ContactViewModel();

        viewModel.copyToClipboard(email);
        async.flushMicrotasks();
        viewModel.copyToClipboard(email);
        async.flushMicrotasks();

        expect(calls, hasLength(2));
        expect(viewModel.isCopied(email), isTrue);

        async.elapse(const Duration(seconds: 2));
        expect(viewModel.isCopied(email), isFalse);

        viewModel.dispose();
      });
    });
  });
}
