# CryptoAgility Demo

**An iOS app that survives a cipher suite being killed: three signed policy manifests, a legacy client, eight attacks, and 120 stored notes re-keyed in background windows. All of it runs real CryptoKit X-Wing (ML-KEM-768 + X25519) on the Simulator.**

This is the companion app for [**CryptoAgility**](https://github.com/rajatslakhina/crypto-agile-pq-key-exchange-kit), a Swift package that moves "which cryptography does this app use?" out of the binary and into a signed, downgrade-resistant server manifest. The app has no crypto logic of its own. It depends on the package as a remote, version-pinned Swift package and renders what the package's scripted scenario computes.

| Negotiation | Attacks | Data at rest |
|---|---|---|
| <img src="Demo/Screenshots/negotiation.png" width="260" alt="Negotiation: a matrix of the current app, the legacy app and a legacy app that missed manifest 3, across manifests 1 to 3"> | <img src="Demo/Screenshots/attacks.png" width="260" alt="Attacks: 8 of 8 attacks defeated"> | <img src="Demo/Screenshots/rewrap.png" width="260" alt="Data at rest after two background windows: 80 of 120 notes on X-Wing"> |
| <img src="Demo/Screenshots/negotiation-end.png" width="260" alt="Negotiation, scrolled: under manifest 3 the legacy app refuses to send, and the legacy app still on manifest 2 is rejected by the server"> | <img src="Demo/Screenshots/attacks-end.png" width="260" alt="Attacks, scrolled: all eight attacks with the reason each was blocked"> | <img src="Demo/Screenshots/rewrap-done.png" width="260" alt="Data at rest after three windows, scrolled to the invariants: 120 of 120 readable, no ciphertext changed, classical key safe to destroy"> |

## Why this matters

On 30 November 2026 Anthropic published theoretical attacks on the lattice problems behind ML-KEM and ML-DSA. They aren't practical, but two days later the NSA told national-security systems to accelerate their move to post-quantum cryptography. The advice from cryptographers was to use hybrid schemes and to make cryptography easy to change ([Fortune](https://fortune.com/2026/12/02/days-after-anthropics-cryptography-breakthrough-the-nsa-urges-national-security-systems-to-speed-up-quantum-safe-upgrades/)). On iOS, "easy to change" is the hard part: the algorithm ships inside a binary that some users won't update for months. This app shows what changing it looks like when the decision lives on the server and the binary keeps only the guardrails.

## What each screen shows

On launch the app builds one in-process scenario: a signing server, a recipient server, the current app and a legacy (classical-only) app. Every row is computed by calling the library at launch; nothing is hard-coded.

**Negotiate.** Three manifests, each signed with Ed25519 *and* ML-DSA-65:
1. classical only;
2. X-Wing preferred, classical deprecated;
3. classical killed, floor raised to hybrid.

The matrix shows the current app moving to X-Wing at #2. Under #3 the legacy app refuses to send (it has nothing acceptable left), and a legacy app that never fetched #3 is rejected by the server.

**Attacks.** Eight attacks, each blocked for a stated reason:
- a man-in-the-middle strips X-Wing from the server's key bundle (detected by the bundle digest);
- the same attacker also forges the digest field (decryption fails, because the transcript is bound into HPKE);
- a sender picks classical although both sides support X-Wing (downgrade detected);
- manifest #2 is replayed after #3 (rollback rejected);
- a *validly signed* manifest #4 tries to revive classical and lower the floor (applied, but both loosenings ignored);
- manifests with one forged signature, in each direction, and one with its payload edited after signing (rejected).

**Re-wrap.** 120 notes were encrypted under classical X25519 before the kill. Each tap of *Run one background window* (or each `-autorun` window) re-seals up to 40 notes' data keys under X-Wing. The invariants are checked live: every note stays readable, no note's ciphertext changes, and the classical key is reported safe to destroy only once it has been killed and no note references it. The screenshots show the state after two windows (80 of 120 notes on X-Wing) and after three (all 120, with the classical key now safe to destroy).

## How to run it

1. `git clone https://github.com/rajatslakhina/crypto-agile-pq-key-exchange-demo-app.git`
2. Open `Demo.xcodeproj` in Xcode 26 or later. The CryptoKit post-quantum APIs need the iOS 26 SDK.
3. Wait for Xcode to resolve the `crypto-agile-pq-key-exchange-kit` package from GitHub.
4. Select the **Demo** scheme, pick an iOS 26+ Simulator, and Build & Run.

Optional launch arguments (Edit Scheme → Run → Arguments): `-tab negotiation|attacks|rewrap` opens a screen, `-autorun <n>` runs `n` background windows on launch (at most 10), and `-scrollTo <row id>` scrolls to a row once data is ready (for example `legacy-stale` or `tamper`).

## How it's built

- `Demo/DemoApp.swift` is the whole app. It owns the compiled-in `LabConfiguration`: the floor this binary will never go below, plus the size of the migration demo. It passes the configuration to the library's `AgilityLabView`.
- The library is an `XCRemoteSwiftPackageReference` to `https://github.com/rajatslakhina/crypto-agile-pq-key-exchange-kit.git`, pinned *up to next major* from **1.10.0**. `Package.resolved` is committed, so a fresh clone resolves exactly the version this app was run against.
- There is no hand-written Info.plist (`GENERATE_INFOPLIST_FILE = YES`). A shared `Demo` scheme is committed.

## Verification: exactly what happened

- **Ran on the iOS Simulator.** Built with Xcode 27.2 (27B52) on macOS 27.2.1 against the package resolved from GitHub at **1.10.0** (revision 033de2b, as in the committed `Package.resolved`), installed on an iPhone 17 Pro simulator (iOS 27.2 runtime) and launched six times, once per screenshot above; each launch was still running 8 seconds later when the screenshot was taken (2026-12-03).
- **CI:** [GitHub Actions](https://github.com/rajatslakhina/crypto-agile-pq-key-exchange-demo-app/actions) resolves the library from GitHub and builds the app for the iOS Simulator on `macos-26` (Xcode 26.6) on every push to `main` and every pull request. The first run, on the initial commit, was green ([run 47110684516](https://github.com/rajatslakhina/crypto-agile-pq-key-exchange-demo-app/actions/runs/47110684516)): it resolved `CryptoAgility @ 1.10.0` and the build succeeded. CI builds; it doesn't launch the app.
- **Not done:** no physical-device run, and no UI-test target in this repo. The scenario each screen renders is covered by `LabScenarioTests` in the library, which asserts every row's verdict.

## Limits of the demo

Everything runs in one process with in-memory stores, and keys are generated at launch. The "server" is a few lines of code next to the client. It demonstrates the library's behaviour; it isn't a deployment template. See the library's [Limits](https://github.com/rajatslakhina/crypto-agile-pq-key-exchange-kit#limits-read-these-before-using-it) for what the package itself does and doesn't guarantee.

## License

MIT
