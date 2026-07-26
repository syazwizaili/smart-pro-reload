class AppException implements Exception {
  const AppException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() {
    final suffix = code == null ? '' : ' ($code)';
    return 'AppException: $message$suffix';
  }
}
