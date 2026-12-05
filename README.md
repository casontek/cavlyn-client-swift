# Cavlyn iOS SDK

Documentation and integration guide: https://cavlyn.com/docs/ios-sdk

The Cavlyn iOS SDK is a lightweight, zero-third-party-dependency Swift library for Apple Universal Links, deferred deep linking, and in-app conversion measurement.

## Features
- **Apple Universal Links**: Seamless routing via `.well-known/apple-app-site-association`.
- **Apple Search Ads (ASA)**: Automatic retrieval of `AAAttribution.attributionToken()` on iOS 14.3+ without requiring ATT user prompts.
- **Privacy-first**: No IDFA required.
- **Install, app-open and conversion events**: sent automatically for links and on demand through `trackEvent`.

Requires iOS 13+ and Swift 5.9+.

---

## Installation

### Swift Package Manager (recommended)
In Xcode choose **File > Add Package Dependencies...**, enter

```
https://github.com/casontek/cavlyn-client-swift.git
```

and select version `0.1.0` or newer. Or in your `Package.swift`:

```swift
dependencies: [
    .package(url: "https://github.com/casontek/cavlyn-client-swift.git", from: "0.1.0")
]
```

### CocoaPods
CocoaPods Trunk no longer accepts new pods (it became read-only on December 2, 2026), so `Cavlyn` is not on Trunk. You can still install it from git in your `Podfile`:
```ruby
pod 'Cavlyn', :git => 'https://github.com/casontek/cavlyn-client-swift.git', :tag => '0.1.0'
```

---

## Setup

### 1. Add Associated Domains
In Xcode, open your app target, then **Signing & Capabilities**, add **Associated Domains**, and add:

```
applinks:go.yourbrand.com
```

In the Cavlyn dashboard, verify the same link domain and add your Team ID and bundle ID. Cavlyn then serves `/.well-known/apple-app-site-association` on that domain.

### 2. Initialize on Launch

SwiftUI:

```swift
import SwiftUI
import Cavlyn

@main
struct YourApp: App {
    init() {
        Cavlyn.configure(apiKey: "YOUR_API_KEY")
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    // Universal Links and custom URL schemes
                    Cavlyn.shared.handleUniversalLink(url)
                }
        }
    }
}
```

UIKit (`AppDelegate`):

```swift
func application(_ application: UIApplication, didFinishLaunchingWithOptions options: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
    Cavlyn.configure(apiKey: "YOUR_API_KEY")
    return true
}

func application(_ application: UIApplication, continue userActivity: NSUserActivity,
                 restorationHandler: @escaping ([UIUserActivityRestoring]?) -> Void) -> Bool {
    guard userActivity.activityType == NSUserActivityTypeBrowsingWeb else { return false }
    return Cavlyn.shared.handleUniversalLink(userActivity.webpageURL) != nil
}

func application(_ app: UIApplication, open url: URL, options: [UIApplication.OpenURLOptionsKey: Any] = [:]) -> Bool {
    return Cavlyn.shared.handleUniversalLink(url) != nil
}
```

If your app uses the UIScene lifecycle, forward links from `scene(_:continue:)` and `scene(_:openURLContexts:)` instead.

### 3. Handle In-App Routing

```swift
let token = Cavlyn.shared.subscribe { link in
    print("Link ID:", link.linkId)
    print("Promo code:", link.parameters["promo"] ?? "none")
    // Route to the target screen
}

// Later: Cavlyn.shared.unsubscribe(token: token)

let first = Cavlyn.shared.initialLink()   // first link this installation received
let latest = Cavlyn.shared.currentLink()  // most recent link
```

### 4. Track Conversions

```swift
Cavlyn.shared.trackEvent(
    name: "purchase",
    properties: ["orderId": "ord_992140", "revenue": 149.00, "currency": "USD"]
)
```

---

## Configuration

```swift
Cavlyn.configure(with: CavlynConfiguration(
    apiKey: "YOUR_API_KEY",
    apiBaseUrl: "https://api.cavlyn.com",  // default
    enableAutoAppOpen: true,               // send app_open for each handled link (default)
    timeoutInterval: 10                    // seconds (default)
))
```

---

## Behaviour and limits

- Only URLs carrying a `linkId` query parameter (a UUID; `link_id` also works) are handled. Other URLs are ignored.
- `trackEvent` does nothing until the app has received at least one Cavlyn link.
- The first link received sends one `INSTALL` event (deduplicated by idempotency key); each handled link sends `APP_OPEN` unless `enableAutoAppOpen` is `false`.
- A link received before `configure` is held and handled as soon as the SDK is configured.
- The Apple Search Ads token is captured automatically at `configure`. If no attribution link exists yet, it is held and sent when the first link arrives.
- Events are sent once. A failed delivery is not retried and never affects your app.
- Listener closures can run on any thread. Dispatch to the main thread before touching UI.
- **Not yet verified on a physical device**, including apps that use the UIScene lifecycle.
