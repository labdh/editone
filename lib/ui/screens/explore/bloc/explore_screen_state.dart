part of 'explore_screen_bloc.dart';

@immutable
sealed class ExploreScreenState extends Equatable implements BaseBlocState<ExploreScreenState> {
  const ExploreScreenState();
}

final class ExploreScreenInitialState extends ExploreScreenState {
  ExploreScreenInitialState();

  @override
  List<Object?> get props => [];

  @override
  toJson() {
    return {
      'state': 'ExploreScreenInitialState',
      'data': Map<String, dynamic>(),
    };
  }

  @override
  factory ExploreScreenInitialState.fromJson(dynamic json) {
    return ExploreScreenInitialState();
  }
}

final class ExploreScreenLoadingState extends ExploreScreenState {
  ExploreScreenLoadingState();

  @override
  List<Object?> get props => [];

  @override
  toJson() {
    return {
      'state': 'ExploreScreenLoadingState',
      'data': Map<String, dynamic>(),
    };
  }

  @override
  factory ExploreScreenLoadingState.fromJson(dynamic json) {
    return ExploreScreenLoadingState();
  }
}

final class ExploreScreenLoadedState extends ExploreScreenState {
  final List<ExploreShow> exploreShows;

  ExploreScreenLoadedState({
    required this.exploreShows,
  });

  @override
  List<Object?> get props => [exploreShows];

  @override
  toJson() {
    return {
      'state': 'ExploreScreenLoadedState',
      'data': {
        'exploreShows': exploreShows.map((e) => e.toJson()).toList(),
      },
    };
  }

  @override
  factory ExploreScreenLoadedState.fromJson(dynamic json) {
    return ExploreScreenLoadedState(
      exploreShows:
          (json['exploreShows'] as List? ?? []).map((e) => ExploreShow.fromJson(e as Map<String, dynamic>)).toList(),
    );
  }
}

final class ExploreScreenErrorState extends ExploreScreenState {
  final String message;

  ExploreScreenErrorState({
    required this.message,
  });

  @override
  List<Object?> get props => [message];

  @override
  toJson() {
    return {
      'state': 'ExploreScreenErrorState',
      'data': {
        'message': message,
      },
    };
  }

  @override
  factory ExploreScreenErrorState.fromJson(dynamic json) {
    return ExploreScreenErrorState(
      message: json['message'].toString(),
    );
  }
}
