class ApiConfig {
  // En local apunta a tu virtual host en Laragon.
  // Al compilar para producción podrás pasar:
  // flutter build web --release --dart-define=API_BASE_URL=https://api.tudominio.com/api
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://pimos.test/api',
  );
}