part of 'app_bloc.dart';

@immutable
sealed class AppState extends Equatable {
  const AppState();

  @override
  List<Object?> get props => [];
}

@immutable
class AppInitialState extends AppState {
  const AppInitialState();
}

@immutable
class AppErrorState extends AppState {
  const AppErrorState({
    required this.message,
  });

  final String message;

  @override
  List<Object?> get props => [message];
}
