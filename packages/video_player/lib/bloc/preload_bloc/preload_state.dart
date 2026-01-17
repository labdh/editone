part of 'preload_cubit.dart';

@immutable
class PreloadState extends Equatable {
  final List<String> urls;
  final Map<int, VideoPlayerController> controllers;
  final int focusedIndex;
  final int reloadCounter;
  final bool isLoading;
  final bool allowBackgroundPlayback;
  final List<String> Function(int) fetchCallback;

  const PreloadState({
    this.urls = const [],
    this.controllers = const {},
    this.focusedIndex = 0,
    this.reloadCounter = 0,
    this.isLoading = false,
    this.allowBackgroundPlayback = false,
    required this.fetchCallback,
  });

  PreloadState copyWith({
    List<String>? urls,
    Map<int, VideoPlayerController>? controllers,
    int? focusedIndex,
    int? reloadCounter,
    bool? isLoading,
    bool? allowBackgroundPlayback,
    List<String> Function(int)? fetchCallback,
  }) =>
      PreloadState(
        urls: urls ?? this.urls,
        controllers: controllers ?? this.controllers,
        focusedIndex: focusedIndex ?? this.focusedIndex,
        reloadCounter: reloadCounter ?? this.reloadCounter,
        isLoading: isLoading ?? this.isLoading,
        allowBackgroundPlayback: allowBackgroundPlayback ?? this.allowBackgroundPlayback,
        fetchCallback: fetchCallback ?? this.fetchCallback,
      );

  @override
  List<Object?> get props => [
        urls,
        controllers,
        focusedIndex,
        reloadCounter,
        isLoading,
        allowBackgroundPlayback,
        fetchCallback,
      ];

  @override
  String toString() {
    return 'PreloadState{urlsLength: ${urls.length}, focusedIndex: $focusedIndex, '
        'reloadCounter: $reloadCounter, isLoading: $isLoading}';
  }
}
