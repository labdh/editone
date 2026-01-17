abstract class BaseEnum {
  final String _rawValue;

  String get name => _rawValue;

  const BaseEnum(this._rawValue);

  static BaseEnum fromString(String value) {
    throw UnimplementedError();
  }

  @override
  String toString() => name;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BaseEnum && other.name == name;
  }

  @override
  int get hashCode => name.hashCode;
}
