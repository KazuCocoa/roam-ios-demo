# Roam · iOS automation demo

Roam is the offline SwiftUI app used in the [Appium MCP vs agent-device comparison on a real iPhone](https://youtu.be/FBwBcIJHZis). It gives mobile automation tools the same three-tap task on every run. All travel details are fictional. The default SwiftUI flow runs offline. The optional web demo loads the same trip from a local server. Neither makes payments or reservations.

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

## Compare WKWebView and Safari

Use an iPhone Simulator for both routes. Start the loopback server from the repository root with Node.js 20 or later. It serves [the page](site/index.html), [the original flow](site/flow.js) and [the extended flow](site/extended.js). No npm install is needed.

```sh
node serve.mjs
```

Keep it running and use a second terminal. With the app installed as above, run either command.

```sh
# WKWebView in Roam
xcrun simctl launch --terminate-running-process booted com.example.RoamDemo -web

# The same page in Safari
xcrun simctl openurl booted http://127.0.0.1:18764/
```

You can also add `-web` to the Run scheme’s launch arguments in Xcode. Relaunch without it for SwiftUI. On a physical iPhone, `-web` loads the bundled page offline. The local server and Web Inspector are only used for the Simulator demo. Stop the server with Ctrl+C when finished.

For native accessibility, stay in `NATIVE_APP` and try a snapshot with Refs or Focused. For DOM access, use Focused, list contexts with `appium_context`, and switch to the `WEBVIEW` entry for the Roam page. Try the CSS selector `button[aria-label="Lake Kawaguchi"]`. If the simulator reports the app as `process-Roam`, set `appium:additionalWebviewBundleIds` to `["process-Roam"]` when creating the session. The simulator build enables Web Inspector for the demo view.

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

The native UI and artwork live in [Roam.swift](Roam.swift). The automation client runs separately. See [Appium MCP agent modes](https://github.com/appium/appium-mcp/blob/main/docs/experimental-agent-ui.md) and the [iOS snapshot fix](https://github.com/appium/appium-mcp/pull/711) for background.

## Run the same flow with WebdriverIO

The [standalone test](webdriverio/roam.test.mjs) drives Roam through Appium and XCUITest. It taps the three buttons and verifies that **Trip booked!** is visible and matches exactly. Each run relaunches the app. You can run it without an MCP server or an LLM.

See the [WebdriverIO setup guide](webdriverio/README.md) for installation, device configuration and test commands.

## Search and traveler form

Add `-extended` to the Roam launch arguments to run the longer task. The default three-tap task is unchanged. For WKWebView on Simulator, run `node serve.mjs` first and keep it running. On a physical iPhone, set both `-web` and `-extended` in the Xcode scheme for the offline web form. The same page is available at <http://127.0.0.1:18764/extended>.

```sh
# SwiftUI
xcrun simctl launch --terminate-running-process booted com.example.RoamDemo -extended

# WKWebView on Simulator
xcrun simctl launch --terminate-running-process booted com.example.RoamDemo -web -extended
```

Use this prompt for an agent starting on **Find a day trip**.

> Search for zzdemo and verify “No trips found.” Replace the query with kawa and check that Lake Kawaguchi is the only destination. Choose it and the 08:30 Express. Tap Review with an empty form and check the name error. Enter Demo Birch as the traveler and badmail as the email. Tap Review and check the email error. Replace the email with birch@example.invalid, tap Review, and check the four-digit PIN error. Enter the fictional demo PIN 7391. Review and confirm the trip. Verify “Trip booked!” before tapping Start over. Check that the search screen returns. Report the checks without quoting any inputs.

Use only synthetic data. The form checks basic formatting locally. It never submits a reservation or displays the traveler details on the review screen. Typed values can appear in automation requests, driver logs, keyboard suggestions and recordings.

### Replay with Appium MCP

The [MCP replay](mcp/extended.mjs) runs the prompt's steps deterministically. Start a local Streamable HTTP server in Refs or Focused mode with **one active iOS session** in `NATIVE_APP`. If the session launches the app, set `appium:processArguments` to `{"args":["-extended"]}` or `{"args":["-web","-extended"]}`. Start on the extended search screen.

```sh
cd mcp
npm install --no-save --package-lock=false @modelcontextprotocol/sdk@1.32.3
MCP_URL=http://127.0.0.1:19237/mcp node extended.mjs
```

The physical iPhone test used [Appium MCP PR #728](https://github.com/appium/appium-mcp/pull/728) for the status checks. Earlier builds can miss visible messages under iOS layout containers.

The replay uses snapshot refs for typing, clearing and tapping. It checks both action feedback and full snapshots for status messages. It also checks tool responses for exact matches to the six synthetic inputs. This check does not cover transformed values, screenshots, the model's input or driver logs.
