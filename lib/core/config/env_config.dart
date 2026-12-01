import 'package:flutter/foundation.dart';

/// Configuración centralizada de variables de entorno de SwipeFlick.
///
/// Las variables se inyectan en tiempo de compilación mediante:
/// - Desarrollo local: `flutter run --dart-define-from-file=.env`
/// - CI/CD / Docker: banderas `--dart-define=CLAVE=VALOR`
class EnvConfig {
  EnvConfig._();

  // Valores crudos inyectados desde .env / --dart-define
  static const String _rawMongodbUri = String.fromEnvironment('MONGODB_URI', defaultValue: '');
  static const String _rawMongodbDbName = String.fromEnvironment('MONGODB_DBNAME', defaultValue: 'swipeflick');
  static const String _rawTmdbApiKey = String.fromEnvironment('TMDB_API_KEY', defaultValue: '');
  static const String _rawBrevoApiKey = String.fromEnvironment('BREVO_API_KEY', defaultValue: '');
  static const String _rawBrevoSenderEmail = String.fromEnvironment('BREVO_SENDER_EMAIL', defaultValue: '');
  static const String _rawBrevoSenderName = String.fromEnvironment('BREVO_SENDER_NAME', defaultValue: 'SwipeFlick');
  static const String _rawAppSecretPepper = String.fromEnvironment('APP_SECRET_PEPPER', defaultValue: '');

  static const List<String> _placeholderMarkers = [
    '<USER>',
    '<PASSWORD>',
    '<CLUSTER>',
    'YOUR_',
    'TU_',
    'REEMPLAZA_',
    'GENERA_UNA_',
  ];

  /// Limpia un valor de entorno y descarta marcadores de plantilla sin editar.
  static String cleanValue(String raw) {
    final trimmed = raw.trim();
    if (trimmed.isEmpty) return '';
    final upper = trimmed.toUpperCase();
    for (final marker in _placeholderMarkers) {
      if (upper.contains(marker)) return '';
    }
    return trimmed;
  }

  /// Cadena de conexión a MongoDB Atlas (`MONGODB_URI`).
  static String get mongodbUri => cleanValue(_rawMongodbUri);

  /// Nombre de la base de datos en MongoDB (`MONGODB_DBNAME`).
  static String get mongodbDbName {
    final value = cleanValue(_rawMongodbDbName);
    return value.isEmpty ? 'swipeflick' : value;
  }

  /// Clave de API v3 de The Movie Database (`TMDB_API_KEY`).
  static String get tmdbApiKey => cleanValue(_rawTmdbApiKey);

  /// Clave de API v3 de Brevo para correo transaccional (`BREVO_API_KEY`).
  static String get brevoApiKey => cleanValue(_rawBrevoApiKey);

  /// Correo remitente verificado en Brevo (`BREVO_SENDER_EMAIL`).
  static String get brevoSenderEmail => cleanValue(_rawBrevoSenderEmail);

  /// Nombre visible del remitente en correos de Brevo (`BREVO_SENDER_NAME`).
  static String get brevoSenderName {
    final value = cleanValue(_rawBrevoSenderName);
    return value.isEmpty ? 'SwipeFlick' : value;
  }

  /// Sal secreta interna (pepper) para derivación PBKDF2 y hashes OTP (`APP_SECRET_PEPPER`).
  static String get appSecretPepper => cleanValue(_rawAppSecretPepper);

  /// Indica si MongoDB Atlas tiene una URI configurada.
  static bool get hasMongoDb => mongodbUri.isNotEmpty;

  /// Indica si TMDB tiene una API Key configurada.
  static bool get hasTmdb => tmdbApiKey.isNotEmpty;

  /// Indica si Brevo tiene tanto API Key como correo remitente configurados.
  static bool get hasBrevo => brevoApiKey.isNotEmpty && brevoSenderEmail.isNotEmpty;

  /// Indica si el pepper criptográfico está configurado.
  static bool get hasAppSecretPepper => appSecretPepper.isNotEmpty;

  /// Devuelve la lista de variables recomendadas/requeridas que aún están vacías.
  static List<String> missingVariables() {
    final missing = <String>[];
    if (mongodbUri.isEmpty) missing.add('MONGODB_URI');
    if (tmdbApiKey.isEmpty) missing.add('TMDB_API_KEY');
    if (brevoApiKey.isEmpty) missing.add('BREVO_API_KEY');
    if (brevoSenderEmail.isEmpty) missing.add('BREVO_SENDER_EMAIL');
    if (appSecretPepper.isEmpty) missing.add('APP_SECRET_PEPPER');
    return missing;
  }

  /// Registra en consola el estado de carga de variables sin exponer secretos.
  static void logStartupStatus() {
    debugPrint(
      '[EnvConfig] Estado de entorno -> '
      'MongoDB: ${hasMongoDb ? "OK" : "NO CONFIGURADO"} (db: $mongodbDbName) | '
      'TMDB: ${hasTmdb ? "OK" : "MODO OFFLINE"} | '
      'Brevo: ${hasBrevo ? "OK" : "MODO SIMULACIÓN"} | '
      'Pepper: ${hasAppSecretPepper ? "OK" : "VACÍO"}',
    );

    final missing = missingVariables();
    if (missing.isNotEmpty) {
      debugPrint(
        '[EnvConfig] Variables faltantes: ${missing.join(", ")}. '
        'Completa Proyecto/.env y ejecuta con: '
        'flutter run --dart-define-from-file=.env (o .\\scripts\\run.ps1).',
      );
    }
  }
}
