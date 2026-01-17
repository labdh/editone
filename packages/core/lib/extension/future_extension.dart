extension FutureExtension<T> on Future<T> {
  Future<void> toVoid() async {
    await this;
  }
}
