# Secure Enclave demo

A small iOS app with one screen. The user confirms an action with Face ID, Touch ID or the passcode, and the app proves it to a server with a signature from the Secure Enclave.

The full flow already works: register the device, get a challenge, sign it and check the signature.

## Requirements

- Xcode 27 or later
- iOS 18 or later
- For the Secure Enclave key: an iPhone with a passcode. The simulator uses a software key instead.

## Run on an iPhone

1. Open `secure-enclave-ios-demo/secure-enclave-ios-demo.xcodeproj`.
2. Select the app target and open **Signing & Capabilities**.
3. Choose your own team.
4. Change the bundle identifier to something unique, for example `com.yourname.secure-enclave-ios-demo`.
5. Select your iPhone and press Run.

A free Apple account is enough. With a free account, the app stops opening after 7 days. Run it from Xcode again to continue.

## How it works

1. **Registration.** The Secure Enclave creates a P-256 key pair. The app sends the public key to the server. The app can never read the private key.
2. **Challenge.** Before each confirmation, the server creates 32 random bytes. They work only once and expire after 60 seconds.
3. **Signature.** The app signs the challenge together with the action. The key requires user presence, so iOS asks for Face ID, Touch ID or the passcode.
4. **Check.** The server checks the signature with the public key and accepts or rejects the confirmation.

The key and server logic is in a separate Swift package, `ConfirmationKit`.

## Design decisions

**Why a signature and not only the Face ID result?**
The Face ID result is just a yes or no inside the app. A modified app can skip that check, and a server can't verify it. Here, the rule is part of the key and the Secure Enclave enforces it. Without the user, there is no signature.

**Why `.userPresence` and not `.biometryCurrentSet`?**
With `.userPresence`, the user can still confirm with the passcode if Face ID fails or isn't set up. The downside is that someone who has the iPhone and knows the passcode can confirm too. For a bank or an identity wallet, I would use `.biometryCurrentSet`. It doesn't accept the passcode, and the key stops working when the saved faces or fingerprints change.

**Why a one-time challenge?**
Without it, someone could record a valid signature and send it again. With a new challenge each time, an old signature is useless.

**Why does the server build the signed message itself?**
The server remembers the challenge and the action, and checks the signature against its own copy. It doesn't trust the app to say what was signed. If the app signs a different action, the check fails.

## What it doesn't protect from

- **No device attestation.** The server can't tell whether a public key really comes from a Secure Enclave.
- **The server is fake.** It runs inside the app, so it shows the protocol but adds no real protection. It also gets the action from the app and accepts any key without a login. A real server would do neither.
- **A modified app can show the wrong text.** The server knows which action was signed, but not what the user saw on the screen.

## Tests

The unit tests cover the signatures and the server's rules: a changed action, a wrong key, a reused signature and an expired challenge. They use a software key, so they don't need an iPhone. The Secure Enclave key itself has to be tested by hand on a device.

Run them on a Mac:

```
swift test --package-path secure-enclave-ios-demo/ConfirmationKit
```

Or open the project in Xcode, select an iPhone simulator and press Cmd+U.

## Not done yet

- Saving the key reference in Keychain. After a restart, the user has to register again.
- Specific error messages, for example when the user cancels or the iPhone has no passcode.
