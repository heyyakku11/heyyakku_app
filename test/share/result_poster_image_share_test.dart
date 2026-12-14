import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:yakku/core/share/adapters/facebook_share_adapter.dart';
import 'package:yakku/core/share/adapters/instagram_share_adapter.dart';
import 'package:yakku/core/share/adapters/snapchat_share_adapter.dart';
import 'package:yakku/core/share/adapters/whatsapp_share_adapter.dart';
import 'package:yakku/core/share/image_share_channel.dart';
import 'package:yakku/core/share/share_payload.dart';
import 'package:yakku/core/share/share_result.dart';

const _code = 'aB3dE5gH7k';

SharePayload _payload() => SharePayload.create(
  shareCode: _code,
  question: 'Pizza or tacos?',
  options: ['Pizza', 'Tacos'],
);

void main() {
  test('WhatsApp sends a live card with its link and copies the link', () async {
    String? caption;
    String? clipboard;
    final adapter = WhatsAppShareAdapter(
      renderCard: () async => File('card.png'),
      copyLink: (text) async => clipboard = text,
      captionedImageSharer:
          ({required imagePath, required target, required text}) async {
            caption = text;
            return ImageShareOutcome.opened;
          },
    );
    final payload = _payload();

    final result = await adapter.share(payload);

    expect(result, isA<ShareSuccess>());
    expect(clipboard, payload.url.toString());
    expect(caption, WhatsAppShareAdapter.formatMessage(payload));
  });

  TestWidgetsFlutterBinding.ensureInitialized();

  late File image;
  late List<String> calls;

  setUp(() {
    calls = [];
    image = File('${Directory.systemTemp.path}/result_poster_test.png')
      ..writeAsBytesSync([1, 2, 3]);
  });

  tearDown(() {
    if (image.existsSync()) image.deleteSync();
  });

  Future<File> renderPoster() async {
    calls.add('render');
    return image;
  }

  Future<ImageShareOutcome> imageSharer({
    required String imagePath,
    required ImageShareTarget target,
  }) async {
    calls.add('image:${target.wireValue}:$imagePath');
    return ImageShareOutcome.opened;
  }

  group('result poster image mode', () {
    test('WhatsApp shares the poster and never opens wa.me', () async {
      final adapter = WhatsAppShareAdapter(
        renderPoster: renderPoster,
        imageSharer: imageSharer,
        launcher: (uri) async {
          calls.add('launch:$uri');
          return true;
        },
      );
      final result = await adapter.share(_payload());
      expect(result, isA<ShareSuccess>());
      expect(calls, [
        'render',
        'image:whatsapp:${image.path}',
      ]);
    });

    test('Snapchat shares the poster and never opens attachmentUrl', () async {
      final adapter = SnapchatShareAdapter(
        copyLink: false,
        renderPoster: renderPoster,
        imageSharer: imageSharer,
        launcher: (uri) async {
          calls.add('launch:$uri');
          return true;
        },
        clipboard: (text) async => calls.add('clip:$text'),
      );
      final result = await adapter.share(_payload());
      expect(result, isA<ShareSuccess>());
      expect(calls, [
        'render',
        'image:snapchat:${image.path}',
      ]);
    });

    test('Facebook shares the poster and never opens the sharer URL', () async {
      final adapter = FacebookShareAdapter(
        renderPoster: renderPoster,
        imageSharer: imageSharer,
        launcher: (uri) async {
          calls.add('launch:$uri');
          return true;
        },
      );
      final result = await adapter.share(_payload());
      expect(result, isA<ShareSuccess>());
      expect(calls, [
        'render',
        'image:facebook:${image.path}',
      ]);
    });

    test('Instagram DM shares the poster instead of opening Direct with a URL', () async {
      final adapter = InstagramShareAdapter(
        InstagramDestination.inbox,
        copyLink: false,
        renderPoster: renderPoster,
        imageSharer: imageSharer,
        clipboard: (text) async => calls.add('clip:$text'),
        launcher: (uri) async {
          calls.add('launch:$uri');
          return true;
        },
        openDirect: (text) async {
          calls.add('direct:$text');
          return true;
        },
      );
      final result = await adapter.share(_payload());
      expect(result, isA<ShareSuccess>());
      expect(calls, [
        'render',
        'image:instagram:${image.path}',
      ]);
    });

    test('WhatsApp not installed opens its website with the link', () async {
      final adapter = WhatsAppShareAdapter(
        renderPoster: renderPoster,
        imageSharer: ({required imagePath, required target}) async =>
            ImageShareOutcome.notInstalled,
        launcher: (uri) async {
          calls.add('launch:$uri');
          return true;
        },
      );
      final result = await adapter.share(_payload());
      expect(result, isA<ShareSuccess>());
      expect(calls.last, startsWith('launch:https://wa.me/'));
      expect(calls.last, contains(_code));
    });

    test('a website that cannot open is reported as a failure', () async {
      final adapter = FacebookShareAdapter(
        renderPoster: renderPoster,
        imageSharer: ({required imagePath, required target}) async =>
            ImageShareOutcome.notInstalled,
        launcher: (uri) async => false,
      );
      final result = await adapter.share(_payload());
      expect(result, isA<ShareFailure>());
    });
  });

  group('live card URL mode unchanged', () {
    test('WhatsApp still opens wa.me when no poster renderer is set', () async {
      final adapter = WhatsAppShareAdapter(
        launcher: (uri) async {
          calls.add('launch:$uri');
          return true;
        },
      );
      final result = await adapter.share(_payload());
      expect(result, isA<ShareSuccess>());
      expect(calls.single, startsWith('launch:https://wa.me/'));
      expect(calls.single, contains(_code));
    });

    test('Snapchat still opens attachmentUrl when no poster renderer is set', () async {
      final adapter = SnapchatShareAdapter(
        copyLink: false,
        launcher: (uri) async {
          calls.add('launch:$uri');
          return true;
        },
        clipboard: (text) async => calls.add('clip:$text'),
      );
      final result = await adapter.share(_payload());
      expect(result, isA<ShareSuccess>());
      expect(calls.single, startsWith('launch:https://www.snapchat.com/scan'));
      expect(calls.single, isNot(contains('clip:')));
    });
  });
}
