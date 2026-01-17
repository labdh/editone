import 'package:bloc/bloc.dart';
import 'package:core/models/user_properties.dart';
import 'package:core/repositories/user_repository.dart';
import 'package:core/services/shared_preference_service.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get_it/get_it.dart';

part 'user_event.dart';
part 'user_state.dart';

class UserBloc extends Bloc<UserEvent, UserState> {
  final sp = GetIt.instance.get<SharedPreferenceService>();

  UserBloc() : super(UserLoadedState(properties: [])) {
    on<UserLoadEvent>(_onUserLoadEvent);
    on<UserPropertiesUpdateEvent>(_onUserPropertiesUpdateEvent);
  }

  Future<void> _onUserLoadEvent(UserEvent event, Emitter<UserState> emit) async {
    final properties = await UserRepository().fetchProperties([
      UserPropertyType.notificationEnabled,
      UserPropertyType.matureContentConsent,
      UserPropertyType.installedApps,
      UserPropertyType.reelsAppActivated,
      UserPropertyType.reelsAppL1Activated,
      UserPropertyType.reelsAppL2Activated,
      UserPropertyType.showsAppActivated,
      UserPropertyType.showsAppL1Activated,
      UserPropertyType.showsAppL2Activated,
      UserPropertyType.reelsActivatedShows,
      UserPropertyType.reelsL1ActivatedShows,
      UserPropertyType.reelsL2ActivatedShows,
      UserPropertyType.activatedShows,
      UserPropertyType.l1ActivatedShows,
      UserPropertyType.l2ActivatedShows,
      UserPropertyType.showWatchTimeMS,
      UserPropertyType.appWatchTimeMS,
    ]);

    properties.forEach((element) {
      sp.set(element.type.name, element.value);
    });

    emit(UserLoadedState(properties: properties));
  }

  Future<void> _onUserPropertiesUpdateEvent(UserPropertiesUpdateEvent event, Emitter<UserState> emit) async {
    event.properties.forEach((element) {
      sp.set(element.type.name, element.value);
    });

    await UserRepository().updateProperties(UserPropertiesUpdateRequest(
      userId: FirebaseAuth.instance.currentUser?.uid ?? '',
      properties: event.properties,
    ));
    add(UserLoadEvent());
  }

  String? getProperty({
    required UserPropertyType type,
    bool cached = false,
  }) {
    final currState = state;

    if (currState is! UserLoadedState) return null;

    final remote = currState.properties.where((element) => element.type == type).firstOrNull?.value;

    if (remote != null) return remote;
    if (cached) return sp.get(type.name, defaultValue: null);
    return null;
  }

  List<String> getListProperty({
    required UserPropertyType type,
    bool cached = false,
  }) {
    final currState = state;

    if (currState is! UserLoadedState) return [];

    final lst = currState.properties.where((element) => element.type == type).map((e) => e.value).firstOrNull;

    if (lst != null) return lst.split(',');

    if (cached) {
      final cacheVal = sp.get(type.name, defaultValue: null);
      if (cacheVal == null || cacheVal.trim().isEmpty) return [];
      return cacheVal.split(',').map((e) => e.trim()).toList();
    }

    return [];
  }
}
