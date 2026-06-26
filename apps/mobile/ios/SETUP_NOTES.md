# iOS Setup Notes — Fake Step Detector

This document describes all iOS configuration required that cannot be set via plain file creation and must be configured in Xcode.

---

## Info.plist Usage Descriptions

Add the following keys to `ios/Runner/Info.plist`:

```xml
<!-- HealthKit -->
<key>NSHealthShareUsageDescription</key>
<string>This app reads your health data (steps, distance, heart rate, calories, sleep, flights climbed) to detect fraudulent step activity.</string>
<key>NSHealthUpdateUsageDescription</key>
<string>This app needs write access to store verified step data.</string>

<!-- Motion & Activity -->
<key>NSMotionUsageDescription</key>
<string>This app uses motion sensors (accelerometer, gyroscope) to verify step authenticity and detect device shaking patterns.</string>

<!-- Location -->
<key>NSLocationWhenInUseUsageDescription</key>
<string>This app uses your location to cross-reference GPS movement with reported step activity.</string>
<key>NSLocationAlwaysAndWhenInUseUsageDescription</key>
<string>Background location access helps verify step data when the app is not in use.</string>
<key>NSLocationAlwaysUsageDescription</key>
<string>Always-on location enables continuous step fraud monitoring.</string>

<!-- Bluetooth -->
<key>NSBluetoothAlwaysUsageDescription</key>
<string>Bluetooth access is used to detect connected wearable devices that may be sources of step data.</string>
<key>NSBluetoothPeripheralUsageDescription</key>
<string>Bluetooth peripheral access helps identify step-tracking wearables.</string>
```

---

## Xcode Capabilities

Enable the following in **Signing & Capabilities**:

### 1. HealthKit
- Check **Clinical Health Records** if needed
- This adds the HealthKit entitlement

### 2. Background Modes
Enable all of these:
- [x] **Location updates** — for GPS tracking in background
- [x] **Background fetch** — for periodic data sync
- [x] **Remote notifications** — for push-triggered data collection
- [x] **Background processing** — for chunk building in background
- [x] **Uses Bluetooth LE accessories** — for wearable detection

### 3. Push Notifications
- Enable for fraud alert notifications

---

## Background Processing (BGTaskScheduler)

Register these task identifiers in `Info.plist`:

```xml
<key>BGTaskSchedulerPermittedIdentifiers</key>
<array>
    <string>com.habitengage.fakeStepDetector.chunkBuilder</string>
    <string>com.habitengage.fakeStepDetector.dataSync</string>
    <string>com.habitengage.fakeStepDetector.healthFetch</string>
</array>
```

---

## Minimum Deployment Target

Set **iOS Deployment Target** to **16.0** (required for HealthKit data types used).

---

## App Attest (Feature Flag - Disabled by Default)

When ready to enable App Attest:
1. Enable **App Attest** capability in Xcode
2. Add entitlement: `com.apple.developer.devicecheck.appattest-environment` = `production`
3. Set feature flag `kEnableAppAttest = true` in `lib/services/anti_tamper_service.dart`

---

## Podfile Notes

Ensure `ios/Podfile` has:
```ruby
platform :ios, '16.0'

post_install do |installer|
  installer.pods_project.targets.each do |target|
    target.build_configurations.each do |config|
      config.build_settings['IPHONEOS_DEPLOYMENT_TARGET'] = '16.0'
    end
  end
end
```

---

## CoreMotion Framework

The `sensors_plus` and `pedometer` packages automatically link CoreMotion. No manual framework linking is needed.
