String messageFingerprint(String message) {
  final normalized = message.trim().toLowerCase().replaceAll(
    RegExp(r'\s+'),
    ' ',
  );
  var hash = 0x811C9DC5;
  for (final unit in normalized.codeUnits) {
    hash ^= unit;
    hash = (hash * 0x01000193) & 0xFFFFFFFF;
  }
  return hash.toRadixString(16).padLeft(8, '0');
}
