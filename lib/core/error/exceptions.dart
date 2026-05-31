class ServerException implements Exception {
  final String message;
  ServerException([this.message = 'Terjadi kesalahan server.']);
}

class CacheException implements Exception {
  final String message;
  CacheException([this.message = 'Gagal menyimpan data lokal.']);
}
