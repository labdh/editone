abstract class BaseBlocState<T> {
  dynamic toJson();

  factory BaseBlocState.fromJson(dynamic json) {
    throw UnimplementedError();
  }
}
