# Roam · iOS automation demo

Roam is the offline SwiftUI app used in the [Appium MCP vs agent-device comparison on a real iPhone](https://youtu.be/G2sYw5TmAU8). It gives mobile automation tools the same three-tap task on every run. All travel details are fictional. The app makes no network requests, payments or reservations.

## Run it

1. Open `Roam.xcodeproj` in Xcode with the iOS 18 SDK or newer.
2. Select the Roam scheme and an iPhone simulator running iOS 18 or later.
3. Press **Run**. The initial screen reads **Find a day trip**.

For a physical iPhone, choose your development team in **Signing & Capabilities** and replace `com.example.RoamDemo` with your own unique bundle ID. Use that same ID when configuring your automation session. The app keeps the display awake while in the foreground for recording.

To build from the command line, run this from the repository root.

```sh
xcodebuild -project Roam.xcodeproj -scheme Roam -configuration Release \
  -destination 'generic/platform=iOS Simulator' -derivedDataPath build build
```

With one iPhone simulator booted, install and launch the app.

```sh
xcrun simctl install booted build/Build/Products/Release-iphonesimulator/Roam.app
xcrun simctl launch booted com.example.RoamDemo
```

## Try the task

Start with the destination list open. Give an agent connected to your device the following prompt.

> In the Roam demo app, book a day trip to Lake Kawaguchi on the 08:30 Express. Confirm the simulated booking, verify that the success screen is visible, and respond only with BOOKED. This is an offline demo with no real payment or reservation. Do not reset, leave the app, or manage sessions.

| Tap | Expected heading |
| --- | --- |
| Lake Kawaguchi | Choose a train |
| 08:30 Express | Review your trip |
| Confirm trip | Trip booked! |
| Start over | Find a day trip |

Only the listed destination and train advance the flow. The other options intentionally leave the screen unchanged. Check the exact **Trip booked!** text before resetting with **Start over**.

The UI and artwork live in [Roam.swift](Roam.swift). The automation client runs separately. See [Appium MCP agent modes](https://github.com/appium/appium-mcp/blob/main/docs/experimental-agent-ui.md) and the [iOS snapshot fix](https://github.com/appium/appium-mcp/pull/711) for background.

## Run the same flow with WebdriverIO

The [standalone test](webdriverio/roam.test.mjs) drives Roam through Appium and XCUITest. It taps the three buttons and verifies that **Trip booked!** is visible and matches exactly. Each run relaunches the app. You can run it without an MCP server or an LLM.

See the [WebdriverIO setup guide](webdriverio/README.md) for installation, device configuration and test commands.
