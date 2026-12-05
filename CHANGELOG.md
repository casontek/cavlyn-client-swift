## 0.1.0

* Initial release: Universal Link and custom scheme parsing, install / app-open / conversion events, Apple Search Ads AdServices token, persisted initial and current links.
* A link received before `configure` is held and handled once the SDK is configured.
* The Apple Search Ads token is held until an attribution link exists, then sent.
* `enableAutoAppOpen` is honoured.
* `trackEvent` ignores a blank event name instead of crashing.
