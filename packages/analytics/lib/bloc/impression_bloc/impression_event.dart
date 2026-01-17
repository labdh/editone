part of 'impression_bloc.dart';

@immutable
class ImpressionEvent extends Equatable {
  const ImpressionEvent();

  @override
  List<Object> get props => [];
}

class ImpressionCollectEvent extends ImpressionEvent {
  final ImpressionDTO impressionDTO;

  const ImpressionCollectEvent({required this.impressionDTO});

  @override
  List<Object> get props => [impressionDTO];
}

@immutable
class ImpressionClickEvent extends ImpressionEvent {
  final ImpressionDTO impressionDTO;

  const ImpressionClickEvent({required this.impressionDTO});

  @override
  List<Object> get props => [impressionDTO];
}

@immutable
class ImpressionFlushEvent extends ImpressionEvent {
  const ImpressionFlushEvent();

  @override
  List<Object> get props => [];
}
