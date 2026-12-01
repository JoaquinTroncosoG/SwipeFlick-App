import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:swipeflick/core/config/env_config.dart';
import 'package:swipeflick/data/services/brevo_email_service.dart';
import 'package:swipeflick/data/services/mongodb_service.dart';
import 'package:swipeflick/data/services/tmdb_service.dart';

void main() {
  group('EnvConfig & Credential Isolation Tests', () {
    test('cleanValue descarta espacios y marcadores de plantilla sin editar', () {
      expect(EnvConfig.cleanValue(''), '');
      expect(EnvConfig.cleanValue('   '), '');
      expect(EnvConfig.cleanValue('mongodb+srv://<USER>:<PASSWORD>@<CLUSTER>.mongodb.net'), '');
      expect(EnvConfig.cleanValue('YOUR_BREVO_V3_API_KEY_HERE'), '');
      expect(EnvConfig.cleanValue('tu_tmdb_api_key_v3'), '');
      expect(EnvConfig.cleanValue('genera_una_clave_secreta_larga_aqui'), '');
      expect(EnvConfig.cleanValue('  real_secret_value_123  '), 'real_secret_value_123');
    });

    test('Valores por defecto seguros para configuraciones no secretas', () {
      expect(EnvConfig.mongodbDbName, isNotEmpty);
      expect(EnvConfig.brevoSenderName, isNotEmpty);
    });

    test('Servicios purgan credenciales heredadas en texto plano desde SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({
        'mongodb_uri': 'mongodb+srv://old:pass@cluster.mongodb.net/swipeflick',
        'brevo_api_key': 'legacy-brevo-key',
        'brevo_sender_email': 'legacy@example.com',
        'brevo_sender_name': 'Legacy',
        'tmdb_api_key_custom': 'legacy-tmdb-key',
      });

      final mongo = MongoDbService();
      await mongo.init();

      final brevo = BrevoEmailService();
      await brevo.init();

      final tmdb = TmdbService();
      await tmdb.init();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('mongodb_uri'), isNull);
      expect(prefs.getString('brevo_api_key'), isNull);
      expect(prefs.getString('brevo_sender_email'), isNull);
      expect(prefs.getString('brevo_sender_name'), isNull);
      expect(prefs.getString('tmdb_api_key_custom'), isNull);
    });

    test('BrevoEmailService valida remitente antes de enviar si tiene API Key sin sender email', () async {
      SharedPreferences.setMockInitialValues({});
      final brevo = BrevoEmailService();
      await brevo.init();
      await brevo.setCredentials(
        apiKey: 'mock-key-only',
        senderEmail: '',
      );

      final result = await brevo.sendEmail(
        toEmail: 'dest@example.com',
        toName: 'Tester',
        subject: 'Asunto',
        htmlContent: '<p>Hola</p>',
      );

      expect(result, isFalse);
      expect(brevo.lastError, contains('BREVO_SENDER_EMAIL'));
    });

    test('missingVariables lista exactamente las variables ausentes en el entorno actual', () {
      final missing = EnvConfig.missingVariables();
      expect(missing.contains('MONGODB_URI'), !EnvConfig.hasMongoDb);
      expect(missing.contains('TMDB_API_KEY'), !EnvConfig.hasTmdb);
      expect(missing.contains('APP_SECRET_PEPPER'), !EnvConfig.hasAppSecretPepper);
    });
  });
}
