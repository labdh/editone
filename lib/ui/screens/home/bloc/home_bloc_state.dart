part of 'home_bloc.dart';

abstract class HomeBlocState extends Equatable implements BaseBlocState<HomeBlocState> {
  const HomeBlocState();

  @override
  List<Object> get props => [];
}

class HomeBlocInitial extends HomeBlocState {
  @override
  toJson() {
    return {
      'state': 'HomeBlocInitial',
      'data': Map<String, dynamic>(),
    };
  }

  HomeBlocInitial();

  @override
  factory HomeBlocInitial.fromJson(dynamic json) => HomeBlocInitial();
}

class HomeBlocLoading extends HomeBlocState {
  @override
  toJson() {
    return {
      'state': 'HomeBlocLoading',
      'data': Map<String, dynamic>(),
    };
  }

  HomeBlocLoading();

  @override
  factory HomeBlocLoading.fromJson(dynamic json) => HomeBlocLoading();
}

class HomeBlocLoaded extends HomeBlocState {
  final Layout layout;

  HomeBlocLoaded({required this.layout}) {
    PerformanceTracer.instance?.log(
      PerformanceEventType.homeLoaded,
      flush: true,
      traceName: PerformanceTraceType.appLoad,
    );
  }

  @override
  List<Object> get props => [
        layout.shows.length,
        layout.layoutSubSections.length,
        layout.bannerContent.length,
      ];

  @override
  toJson() {
    return {
      'state': 'HomeBlocLoaded',
      'data': layout.toJson(),
    };
  }

  @override
  factory HomeBlocLoaded.fromJson(dynamic json) {
    Layout layout = Layout.fromJson(json);
    return HomeBlocLoaded(layout: layout);
  }
}
