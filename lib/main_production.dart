import 'package:core/constants/app_constants.dart';
import 'package:core/constants/app_flavour.dart';
import 'package:core/constants/app_variable.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:reels/app/app.dart';
import 'package:reels/init/bootstrap.dart';

void main() {
  FlavorConfig(
    variables: {
      AppConstants.flavor.name: AppFlavour.production.name,
      AppVariable.baseUrl.name: String.fromEnvironment(
        AppConstants.apiEndpointOverride.name,
        defaultValue: 'https://api.dashtoon.ai',
      ),
      AppVariable.trackEndpoint.name: String.fromEnvironment(
        AppConstants.trackEndpointOverride.name,
        defaultValue: 'https://track-us.dashtoon.ai',
      ),
      AppVariable.mixpanelToken.name: String.fromEnvironment(
        AppConstants.mixpanelTokenOverride.name,
        defaultValue: '2ac5f17048b839913557ec1f9aa8f1a7',
      ),
      AppVariable.appFlyerSdkKey.name: String.fromEnvironment(
        AppConstants.appFlyerSdkKeyOverride.name,
        defaultValue: 'YJsdseJcET7diqCxKE3w7S',
      ),
      AppVariable.appleAppId.name: String.fromEnvironment(
        AppConstants.appleAppIdOverride.name,
        defaultValue: '6740318637',
      ),
      AppVariable.appInviteOneLink.name: String.fromEnvironment(
        AppConstants.appInviteOneLinkOverride.name,
        defaultValue: 'Lz3o',
      ),
      AppVariable.iosAdUnitId.name: String.fromEnvironment(
        AppConstants.iosAdUnitId.name,
        defaultValue: 'ca-app-pub-9279743647983300/5338636364',
      ),
      AppVariable.androidAdUnitId.name: String.fromEnvironment(
        AppConstants.androidAdUnitId.name,
        defaultValue: 'ca-app-pub-9279743647983300/2259115254',
      ),
      AppVariable.androidRevenueCatAPIKey.name: 'goog_DbsgCxjHJWZblwrslqFJzSvLMCC',
      AppVariable.iosRevenueCatAPIKey.name: 'appl_oKxISOtztbbOYRbOaPdNWWJYObC',
      AppVariable.packageName.name: 'com.dashtoon.video.reels'
    },
  );

  bootstrap(
    (authenticationRepository, mediaService) => App(
      authenticationRepository: authenticationRepository,
      mediaService: mediaService,
    ),
  );
}
