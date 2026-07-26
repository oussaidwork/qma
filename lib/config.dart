class AppConfig {
  static String get pocketBaseUrl {
    const url = String.fromEnvironment('POCKETBASE_URL');
    if (url.isNotEmpty) return url;
    return 'https://qma-pocketbase-production.up.railway.app';
  }
}
