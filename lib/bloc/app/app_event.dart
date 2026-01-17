part of 'app_bloc.dart';

@immutable
sealed class AppEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

@immutable
class AppErrorEvent extends AppEvent {
  AppErrorEvent(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
