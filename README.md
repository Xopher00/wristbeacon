# WristBeacon

A minimal watchOS app that reaches out over the watch's own internet connection
and shows the result. It is the skeleton for a watch that phones home to a
server you control. Built on a GitHub-hosted macOS runner, so no Mac is needed.

## What builds today

Every push to `main` runs `.github/workflows/build.yml` on a macOS runner and
produces `WristBeacon-unsigned.ipa` as a build artifact. This proves the app
compiles. **The watch will refuse to install it**, because watchOS runs only
Apple-signed apps. The unsigned artifact is a compile check, not installable.

## What makes it installable (blocked until the Apple ID is recovered)

An installable `.ipa` needs an Apple signing certificate and a provisioning
profile that lists this watch's device ID. Both come from an Apple Developer
account (the free tier is enough for personal sideloading). The account is in
Apple's recovery waiting period, so this step waits.

Once the Apple ID works:

1. Enrol the free developer account at <https://developer.apple.com/account>.
2. Register the watch's device ID (UDID). Read it with the connector, or from
   the watch: Settings > General > About.
3. Create a development certificate and a provisioning profile for bundle id
   `com.example.wristbeacon` that includes that device.
4. Export the certificate as a `.p12` with a password.
5. In the GitHub repo, add four Actions secrets:
   - `BUILD_CERTIFICATE_BASE64` — `base64 -i cert.p12`
   - `P12_PASSWORD` — the `.p12` password
   - `PROVISIONING_PROFILE_BASE64` — `base64 -i profile.mobileprovision`
   - `KEYCHAIN_PASSWORD` — any throwaway string
6. Put the team id and profile name into `ExportOptions.plist`.
7. In `build.yml`, change the `sign` job's `if:` to
   `${{ secrets.BUILD_CERTIFICATE_BASE64 != '' }}`.

The `sign` job then emits `WristBeacon-signed-ipa`.

## Getting the signed .ipa onto the watch

Download the signed `.ipa` from the Actions run, then hand it with its
`.mobileprovision` to the connector's Watch app installer over Bluetooth
(`beginWatchAppUpload` / `appendWatchAppUpload` / `finishWatchAppUpload` /
`installWatchAppFromPath`).

## Pointing the beacon at your own server

Add a `BeaconEndpoint` string key to `Info.plist` with your URL. The app reads
it at launch; with no key it falls back to `https://example.com/`.
