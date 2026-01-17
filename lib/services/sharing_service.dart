import 'package:analytics/services/appsflyer_service.dart';
import 'package:component_library/component_library.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';

class SharingService {
  Future<void> deviceShare(String link, String title, String text) async {
    final currentUser = FirebaseAuth.instance.currentUser;
    if (currentUser != null) {
      final providers = currentUser.providerData;
      if (providers.any((e) => e.providerId.contains('facebook.com'))) {
        await Share.share(link);
      } else {
        await Share.share('$text $link');
      }
    } else {
      await Share.share('$text $link');
    }
  }

  void share(
    String link,
    String title,
    String description,
    String imageUrl,
    String content, {
    String? referralCode,
    required String source,
  }) async {
    final shortUrl = await getShareLink(
      link,
      title,
      description,
      imageUrl,
      content,
      referralCode: referralCode,
      source: source,
    );
    deviceShare(shortUrl, title, content);
  }

  Future<String> getShareLink(
    String link,
    String title,
    String description,
    String imageUrl,
    String content, {
    String? referralCode,
    required String source,
  }) {
    return AppsFlyerService.instance?.createShareLink(
          link: link,
          title: title,
          description: description,
          imageUrl: getShareThumbnailUrl(imageUrl),
          referralCode: referralCode,
          source: source,
        ) ??
        Future.value('');
  }

  String getShareThumbnailUrl(String imageUrl) {
    return 'https://dashtoon.ai/cdn-cgi/image/width=300/$imageUrl';
  }

  String getShowShareLink(String showId) {
    return 'https://dashreels.com/reel/${showId}';
  }

  String getShowShareContent(String showName) {
    return 'Hey there, Check out ${showName} on Dash Reels! 😄.'
        "If you haven't tried Dash Reels yet, give it a go.";
  }

  void shareShow({
    required BuildContext context,
    required String name,
    required String description,
    required String id,
    required String thumbnailUrl,
    required String source,
  }) {
    showDashSnackBar(
      message: 'Generating share link...',
      context: context,
    );
    String link = getShowShareLink(id);
    String text = getShowShareContent(name);
    share(
      link,
      name,
      description,
      thumbnailUrl,
      text,
      source: source,
    );
  }
}
