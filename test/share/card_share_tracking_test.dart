import 'package:flutter_test/flutter_test.dart';
import 'package:yakku/core/share/card_share_tracking.dart';
import 'package:yakku/core/share/share_platform_adapter.dart';
import 'package:yakku/data/models/card_share/card_share_route.dart';

void main() {
  group('cardShareRouteFor', () {
    test('maps Instagram DM and Story to Instagram (0)', () {
      expect(
        cardShareRouteFor(SharePlatformId.instagramDm),
        CardShareRoute.instagram,
      );
      expect(
        cardShareRouteFor(SharePlatformId.instagramStory),
        CardShareRoute.instagram,
      );
      expect(CardShareRoute.instagram.apiValue, 0);
    });

    test('maps WhatsApp, Snapchat, and Facebook to their API values', () {
      expect(
        cardShareRouteFor(SharePlatformId.whatsapp),
        CardShareRoute.whatsapp,
      );
      expect(CardShareRoute.whatsapp.apiValue, 1);

      expect(
        cardShareRouteFor(SharePlatformId.snapchat),
        CardShareRoute.snapchat,
      );
      expect(CardShareRoute.snapchat.apiValue, 2);

      expect(
        cardShareRouteFor(const SharePlatformId('facebook')),
        CardShareRoute.facebook,
      );
      expect(CardShareRoute.facebook.apiValue, 3);
    });

    test('tracks Copy link', () {
      expect(
        cardShareRouteFor(SharePlatformId.copyLink),
        CardShareRoute.copyLink,
      );
      expect(CardShareRoute.copyLink.apiValue, 4);
    });

    test('does not track unknown platforms', () {
      expect(cardShareRouteFor(const SharePlatformId('twitter')), isNull);
    });
  });
}
