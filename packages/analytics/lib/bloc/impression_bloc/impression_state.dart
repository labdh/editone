part of 'impression_bloc.dart';

class ImpressionState extends Equatable {
  @override
  List<Object> get props => [];
}

class ImpressionReadyState extends ImpressionState {}

class ImpressionCollectionState extends ImpressionState {
  final List<Impression> impressions;

  ImpressionCollectionState({required this.impressions});

  @override
  List<Object> get props => [impressions];
}
