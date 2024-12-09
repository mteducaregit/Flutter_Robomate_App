
BuildConfigData _dev = BuildConfigData(
  baseUrl: "",
);

BuildConfigData _staging = BuildConfigData(
  baseUrl: "",
);

BuildConfigData _prod = BuildConfigData(
  baseUrl: "",
);

BuildConfigData get buildConfig {
  return _buildConfig;
}

BuildConfigData _buildConfig =
    BuildConfigData._initialize(AppEnvironment.production);

class BuildConfigData {
  BuildConfigData({
    String? versionName,
    this.baseUrl,
  });

  final String? baseUrl;


  static Future init([AppEnvironment? environment]) async {

  }

  static BuildConfigData _initialize(AppEnvironment environment) {
    print(
        "$environment ${AppEnvironment.sandbox} = ${environment == AppEnvironment.sandbox}");
    if (environment == AppEnvironment.sandbox) {
      _buildConfig = _dev;
    } else if (environment == AppEnvironment.staging) {
      _buildConfig = _staging;
    }
    else {
      _buildConfig = _prod;
    }
    print(_buildConfig.baseUrl);
    return _buildConfig;
  }
}

enum AppEnvironment {
  sandbox,
  staging,
  production,
}
