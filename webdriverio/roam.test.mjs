import assert from 'node:assert/strict';
import test from 'node:test';
import { remote } from 'webdriverio';

const { IOS_UDID, ROAM_BUNDLE_ID = 'com.example.RoamDemo', WDA_URL, APPIUM_PORT = '4723' } = process.env;

test('Book Lake Kawaguchi on the 08:30 Express', async (t) => {
  assert.ok(IOS_UDID, 'Set IOS_UDID to the target iPhone or simulator UDID');
  const driver = await remote({
    hostname: '127.0.0.1',
    port: Number(APPIUM_PORT),
    path: '/',
    logLevel: 'error',
    connectionRetryCount: 0,
    capabilities: {
      platformName: 'iOS',
      'appium:automationName': 'XCUITest',
      'appium:udid': IOS_UDID,
      'appium:bundleId': ROAM_BUNDLE_ID,
      'appium:noReset': true,
      'appium:forceAppLaunch': true,
      'appium:shouldTerminateApp': false,
      ...(WDA_URL && { 'appium:webDriverAgentUrl': WDA_URL }),
    },
  });
  try {
    const start = performance.now();
    // The destination and departure names also appear on static text nodes.
    for (const name of ['Lake Kawaguchi', '08:30 Express', 'Confirm trip']) {
      const button = await driver.$(`-ios predicate string:type == 'XCUIElementTypeButton' AND name == '${name}'`);
      await button.waitForDisplayed({ timeout: 10000 });
      await button.waitForEnabled({ timeout: 10000 });
      await button.click();
      t.diagnostic(`Tapped ${name}`);
    }
    const confirmation = await driver.$(
      "-ios predicate string:type == 'XCUIElementTypeStaticText' AND name == 'Trip booked!'"
    );
    await confirmation.waitForDisplayed({ timeout: 10000 });
    assert.equal(await confirmation.getText(), 'Trip booked!');
    t.diagnostic(`Verified Trip booked! in ${Math.round(performance.now() - start)} ms after session creation`);
    if (process.env.ROAM_SCREENSHOT) {
      await driver.saveScreenshot(process.env.ROAM_SCREENSHOT);
    }
  } finally {
    await driver.deleteSession();
  }
});
