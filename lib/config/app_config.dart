/// Nilai build yang dapat diganti dari command line tanpa mengubah source.
const String appVersion = String.fromEnvironment(
  'APP_VERSION',
  defaultValue: '1.3.4+8',
);
const String appEnvironment = String.fromEnvironment(
  'APP_ENV',
  defaultValue: 'development',
);
