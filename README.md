# MNSCloud PhoneWeb

MNSCloud PhoneWeb is a public, standalone Flutter softphone focused on
WebRTC-based calling through SIP over secure WebSocket.

The project is intentionally backend-independent at the application level:
users can manually configure WebRTC accounts from public or private providers
without using an MNSCloud login, REST API, or proprietary provisioning service.

PhoneWeb is designed to be reusable as:

- a standalone Flutter app
- a Git submodule
- a private or public package dependency
- a monorepo module
- a future white-label app
- a future SDK-style integration layer

## Scope

Initial scope:

- WebRTC softphone for SIP over WebSocket/WSS
- manual account configuration
- multiple WebRTC accounts
- account registration and unregister
- outgoing calls
- incoming calls while the app is running
- answer, reject, hang up
- mute, hold, DTMF, speaker route where supported
- local call history
- native address book sync on Android, iOS, and macOS
- secure credential storage
- diagnostics and sanitized logs

Out of scope for the initial public version:

- traditional SIP over UDP, TCP, or TLS without WebSocket
- Linphone SDK
- PJSIP
- proprietary backend provisioning
- guaranteed closed-app incoming calls without push infrastructure
- storing provider secrets outside the user's device

Traditional SIP may be added in the future as a separate optional native engine
package, after licensing and distribution requirements are reviewed.

## Target Platforms

Planned Flutter targets:

- Android
- iOS
- Web
- Windows
- macOS
- Linux

Platform support depends on Flutter, `flutter_webrtc`, `sip_ua`, and each
operating system's media, permission, background execution, and packaging
rules. See [Platform Limitations](docs/platform-limitations.md).

## Recommended Stack

- Flutter
- Dart
- `flutter_webrtc`
- `sip_ua`
- `flutter_contacts`
- `flutter_secure_storage`
- `permission_handler`
- `go_router`
- Riverpod or BLoC for state management
- Drift or Isar for local call history
- `freezed` and `json_serializable` for immutable models
- local sanitized diagnostics logger

## Progressive Web App

PhoneWeb is installable as a Progressive Web App when hosted over HTTPS. The
source manifest uses relative `scope` and `start_url` values so the same app
remains portable across providers that host it at the domain root or under a
path. Its `id` is the fixed path `/mnscloud-phoneweb`: a relative `id` resolves
against the origin, so it would give PhoneWeb the identity of every other client
installed from the same host.

Each GitHub Release ships a portable prebuilt web bundle
(`mnscloud-phoneweb-web-v<version>.tar.gz` plus `.sha256`) built with `--base-href /`; hosts set
`<base href>` in `index.html` to their path. For a path-specific local build:

```bash
flutter build web --release --base-href /phoneweb/
```

The MNSCloud app-shell service worker (runtime-kit `flutter-pwa.py`) caches the static app
shell; Flutter's own worker is deprecated and no longer used. SIP
registration, calls, diagnostics, WSS, STUN, TURN, and media still require
network connectivity.

See [Progressive Web App](docs/pwa.md) for hosting and installation details.

## SIP UA Dependency

PhoneWeb currently vendors `sip_ua` under `third_party/sip_ua` with a minimal
Web JS interop compatibility patch for the Flutter/Dart toolchain used by this
repository. Keep the vendored package free of examples, secrets, and local
build output. Replace it with the upstream package again once the upstream
release compiles cleanly for Flutter Web.

## WebRTC Provider Requirements

A provider must expose SIP over WebSocket/WebRTC. Typical requirements:

- public or reachable WSS endpoint, for example `wss://pbx.example.com/ws`
- valid TLS certificate for WSS
- SIP domain, for example `pbx.example.com`
- extension or SIP username
- password or equivalent SIP credential
- DTLS-SRTP media support
- ICE support
- STUN and TURN where NAT traversal requires it

Compatible server families when configured for WebRTC:

- Asterisk
- FreeSWITCH
- Kamailio
- OpenSIPS
- WebRTC-capable hosted PBX providers

Not compatible in the initial scope:

- SIP providers that only expose `sip.example.com:5060` over UDP
- SIP providers that only expose `5061` TLS without WebSocket
- legacy PBX systems without WebRTC/WSS support

## Repository Layout

```text
mnscloud-phoneweb/
  README.md
  CONTRIBUTING.md
  SECURITY.md
  SKILL.md
  AGENTS.md
  CHANGELOG.md
  LICENSE
  pubspec.yaml
  analysis_options.yaml
  .github/
    CODEOWNERS
    pull_request_template.md
    workflows/
      ci.yml
  docs/
    architecture.md
    account-model.md
    call-flows.md
    platform-limitations.md
    security.md
    diagnostics.md
    provider-compatibility.md
    roadmap.md
    sdk-strategy.md
  lib/
    main.dart
    src/
      account/
      contacts/
      voip/
      call/
      call_history/
      settings/
      audio/
      diagnostics/
      shared/
  test/
```

The initial layout keeps the repository runnable as an app while preserving
clean boundaries that can later be split into Dart/Flutter packages.

## Architecture Summary

```text
Flutter UI
  |
  v
Presentation controllers / view models
  |
  v
Application use cases
  |
  v
Domain interfaces and entities
  |
  v
Infrastructure adapters
  |
  +-- sip_ua WebRTC engine
  +-- flutter_webrtc media layer
  +-- flutter_contacts native address book adapter
  +-- secure credential storage
  +-- local call history
  +-- diagnostics logger
```

See [Architecture](docs/architecture.md) for the complete design.

## Account Example

```text
Account name: Company X
Display name: Support
SIP username: 1001
SIP domain: pbx.example.com
WSS URL: wss://pbx.example.com/ws
STUN: stun:stun.example.com:3478
TURN: turns:turn.example.com:5349
```

Passwords and TURN credentials must be stored through secure device storage and
must never be written to logs, screenshots, examples, or issue reports.

## Development

Install Flutter from the official Flutter documentation and verify your local
toolchain:

```bash
flutter doctor
```

Install dependencies:

```bash
flutter pub get
```

Run static analysis:

```bash
flutter analyze
```

Run tests:

```bash
flutter test
```

Run the app:

```bash
flutter run
```

Platform-specific setup is documented in [Platform Limitations](docs/platform-limitations.md).

## Public Repository Boundary

This repository is public and must remain safe for customers, partners, and
external developers.

Never commit:

- real SIP passwords
- TURN credentials
- API tokens
- private keys
- customer data
- production-only domains or IP addresses
- private infrastructure topology
- hidden bypass logic
- MNSCloud internal business rules

Use placeholder examples such as `pbx.example.com`, `wss://pbx.example.com/ws`,
`1001`, and `<password>`.

## Documentation

- [Architecture](docs/architecture.md)
- [Account Model](docs/account-model.md)
- [Call Flows](docs/call-flows.md)
- [Platform Limitations](docs/platform-limitations.md)
- [Security](docs/security.md)
- [Diagnostics](docs/diagnostics.md)
- [Progressive Web App](docs/pwa.md)
- [Provider Compatibility](docs/provider-compatibility.md)
- [SDK Strategy](docs/sdk-strategy.md)
- [Roadmap](docs/roadmap.md)

## Access screen and Themes

On the web (and installed PWA) PhoneWeb opens on an access screen with the same layout as Pulse
and the POS (`lib/src/access/`): brand panel beside the form on wide screens, brand above it on
phones. It signs in with any MNSCloud login (App e-mail, Pulse code or customer portal login) or
continues without an account, which keeps the standalone softphone for manual SIP/WSS accounts
(the choice is remembered on the device; the "Sign in" button in the header, or the sign-in icon
on phones, opens the access screen again, and sign-in stays available in Settings). It never shows inside
the App phone dock (`?embed=app`) and an App handoff or a resumed session skips it.

Brand and copy come from `GET /public/theme/context?app=phoneweb` (Settings › Themes › PhoneWeb
and Login do PhoneWeb): title, logo, favicon, color, layout, appearance, https support/privacy/terms
links and PT/EN/ES texts; empty fields keep the PhoneWeb defaults. "Forgot your password?" explains
that App accounts recover it on the App page and that Pulse and portal logins are reset by the
company. Installed native builds keep sign-in in Settings.

## Languages

Every screen follows the language chosen on the access screen or in Settings › Interface › Language
(automatic follows the device): English, Português (BR) and Español (ES). `tr('English text')`
(`lib/src/i18n/phoneweb_strings.dart`) looks the English text up and fills `{name}` placeholders;
an unknown text shows as written. Changing the language redraws every screen at once. Technical
debug logs stay in English for support.

## New version notice

On the web/PWA build an open PhoneWeb detects a newer release without a refresh:
`lib/src/version/app_update_controller.dart` reads `build.json` (written by `mnscloud-webapps` next
to `index.html` of the active release) on start, every ~5 min while the page is visible and when it
becomes visible or online again, and compares it with `appBuildInfo.version` (stamped from
`pubspec.yaml` at release). A different version is accepted after two reads 45 s apart and shown as
a calm card (`Atualizar agora` / `Depois`, 4 h per version): at the bottom right on desktop, at the
top on mobile/PWA so it never covers the dialpad, and hidden during an active call. Native builds
update through their store and do not run the detector. The settings version badge shows the
installed release instead of the release catalog.

Critical updates: a release that fixes a serious problem sets `minimumVersion` in
`web/update-policy.json` (usually to its own version, in the same PR). `mnscloud-webapps` copies it
into `build.json`; pages running below it get an "important update" notice without the postpone
action. It never reloads by itself. Keep it `null` for regular releases.

## Optional contact-center mode

Signed-in MNSCloud phone users with an enabled contact-center agent can join their assigned queues, select a pause reason, request their next state during a call, finish after-call work and save a call outcome and notes. The same panel is available on desktop, mobile web and installed PWA. Queue waiting counters update through authenticated events and show unavailable when observations expire. Manual standalone accounts remain independent. See [Architecture](docs/architecture.md#contact-center-agent-panel).
