part of 'deeplink_cubit.dart';

final class DeeplinkState extends Equatable {
  final List<Uri> links;
  final Uri? currentLink;

  DeeplinkState({
    required this.links,
    required this.currentLink,
  });

  @override
  List<Object> get props => [links, currentLink ?? ''];

  @override
  toString() {
    return 'DeeplinkState: { links: $links, currentLink: $currentLink }';
  }
}
