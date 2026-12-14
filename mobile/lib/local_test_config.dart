// Explicit throwaway configuration for the device-local sample account.
// Never use a real account password: build-time values are embedded in the app.
const configuredLocalTestPassword = String.fromEnvironment(
  'RAWQ_LOCAL_TEST_PASSWORD',
);
