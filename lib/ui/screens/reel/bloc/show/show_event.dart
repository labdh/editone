part of 'show_bloc.dart';

sealed class ShowEvent extends Equatable {
  const ShowEvent();
}

final class ShowLoadEvent extends ShowEvent {
  final String id;
  final bool emitLoading;

  ShowLoadEvent({
    required this.id,
    this.emitLoading = false,
  });

  @override
  List<Object> get props => [id, emitLoading];
}
