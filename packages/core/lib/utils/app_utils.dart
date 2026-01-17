class AppVersion {
  final String version;
  late final int major;
  late final int minor;
  late final int patch;

  AppVersion(this.version) {
    final parts = version.split('.');
    major = int.parse(parts[0]);
    minor = int.parse(parts[1]);
    patch = int.parse(parts[2]);
  }

  int toInt() {
    return major * 10000 + minor * 100 + patch;
  }
}
