# Roam • WebdriverIO standalone test

This Node.js test books the simulated Lake Kawaguchi trip on the 08:30 Express and checks the visible text “Trip booked!” exactly. No model, MCP server, stored refs or screen coordinates are used at runtime.

## Run

Use macOS with Xcode, Node.js 24, npm and a connected, unlocked test iPhone. Install [Roam](https://github.com/KazuCocoa/roam-ios-demo) on the device first. Configure signing for WebDriverAgent or supply a running WDA endpoint. Roam keeps the screen awake in the foreground.

From the repository root, start the project-local Appium server with its XCUITest driver.

```sh
cd webdriverio
npm ci
npm run appium
```

In a second terminal in the same `webdriverio` directory, set the device UDID and the installed app's bundle ID. Use the identifier you configured in Xcode.

```sh
export IOS_UDID='replace-with-device-udid'
export ROAM_BUNDLE_ID='replace-with-your-signed-bundle-id'
npm test
```

Optional environment variables

- `WDA_URL` points to an already running WebDriverAgent for the selected device, reachable from Appium (for example, via USB forwarding). Omit it for Appium-managed WDA.
- `APPIUM_PORT` defaults to 4723 on localhost.
- `ROAM_SCREENSHOT` sets a PNG output path after the assertion passes.

Each run starts a fresh Appium session and relaunches Roam without clearing its data. It deletes the session in a finally block and leaves the success screen open. Close the app when finished.

## Locator validation

On the iPhone SE (2nd generation), the destination and train names each matched both a button and a static text element in page source. During authoring, I used Appium MCP Focused to check each type-and-name predicate with `appium_find_element` on the corresponding screen. The test uses the three button predicates and a static text predicate for the confirmation. All selectors assume the demo's English labels.
