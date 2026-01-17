import 'package:core/constants/app_constants.dart';
import 'package:core/constants/app_flavour.dart';
import 'package:core/constants/app_variable.dart';
import 'package:flutter_flavor/flutter_flavor.dart';
import 'package:reels/app/app.dart';
import 'package:reels/init/bootstrap.dart';

void main() {
  FlavorConfig(
    name: AppFlavour.staging.name,
    variables: {
      AppConstants.flavor.name: AppFlavour.staging.name,
      AppVariable.baseUrl.name: String.fromEnvironment(
        AppConstants.apiEndpointOverride.name,
        defaultValue: 'https://dev-api.dashtoon.ai',
      ),
      AppVariable.trackEndpoint.name: String.fromEnvironment(
        AppConstants.trackEndpointOverride.name,
        defaultValue: 'https://dev-track.dashtoon.ai',
      ),
      AppVariable.mixpanelToken.name: String.fromEnvironment(
        AppConstants.mixpanelTokenOverride.name,
        defaultValue: 'a2f66ec089b62bb3fcae9d1c14f638b2',
      ),
      AppVariable.appFlyerSdkKey.name: String.fromEnvironment(
        AppConstants.appFlyerSdkKeyOverride.name,
        defaultValue: 'YJsdseJcET7diqCxKE3w7S',
      ),
      AppVariable.appleAppId.name: String.fromEnvironment(
        AppConstants.appleAppIdOverride.name,
        defaultValue: '6740318668',
      ),
      AppVariable.appInviteOneLink.name: String.fromEnvironment(
        AppConstants.appInviteOneLinkOverride.name,
        defaultValue: 'Lz3o',
      ),
      AppVariable.iosAdUnitId.name: String.fromEnvironment(
        AppConstants.iosAdUnitId.name,
        defaultValue: 'ca-app-pub-9279743647983300/2041555038',
      ),
      AppVariable.androidAdUnitId.name: String.fromEnvironment(
        AppConstants.androidAdUnitId.name,
        defaultValue: 'ca-app-pub-9279743647983300/5319558719',
      ),
      AppVariable.iosAdUnitId.name: String.fromEnvironment(
        AppConstants.iosAdUnitId.name,
        defaultValue: 'ca-app-pub-9279743647983300/5338636364',
      ),
      AppVariable.androidAdUnitId.name: String.fromEnvironment(
        AppConstants.androidAdUnitId.name,
        defaultValue: 'ca-app-pub-9279743647983300/2259115254',
      ),
    },
  );

  bootstrap(
    (authenticationRepository, mediaService) => App(
      authenticationRepository: authenticationRepository,
      mediaService: mediaService,
    ),
  );
}
