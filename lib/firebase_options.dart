// Dummy Firebase options to avoid missing package errors when Firebase is not used.
class FirebaseOptions {
  final String apiKey;
  final String appId;
  final String messagingSenderId;
  final String projectId;
  final String? storageBucket;
  final String? iosBundleId;

  const FirebaseOptions({
    required this.apiKey,
    required this.appId,
    required this.messagingSenderId,
    required this.projectId,
    this.storageBucket,
    this.iosBundleId,
  });
}

class DefaultFirebaseOptions {
  static get currentPlatform {
    throw UnsupportedError(
      'DefaultFirebaseOptions have not been configured for this app.',
    );
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyAZI0deTu6lnWp_TiQFmqxGvEMYndLacNg',
    appId: '1:1073792103562:android:a362c9552f18f25eebe973',
    messagingSenderId: '1073792103562',
    projectId: 'nexa-38336',
    storageBucket: 'nexa-38336.firebasestorage.app',
  );
  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyDeR_1gk7enNKXb5dzMicr7HpHqK1MbKjI',
    appId: '1:1073792103562:ios:d16152b96e54af27ebe973',
    messagingSenderId: '1073792103562',
    projectId: 'nexa-38336',
    storageBucket: 'nexa-38336.firebasestorage.app',
    iosBundleId: 'com.example.nexaApp',
  );
}
