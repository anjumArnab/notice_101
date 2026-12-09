class MockApiConfig {
  const MockApiConfig({this.delay = const Duration(seconds: 5)});

  static const MockApiConfig standard = MockApiConfig();

  static const MockApiConfig fast = MockApiConfig(
    delay: Duration(milliseconds: 300),
  );

  static const MockApiConfig instant = MockApiConfig(delay: Duration.zero);

  final Duration delay;

  static MockApiConfig fromEnvironment() {
    const useFastMode = bool.fromEnvironment('FAST_MOCK_API');
    return useFastMode ? fast : standard;
  }
}
