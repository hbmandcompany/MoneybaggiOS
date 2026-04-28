# moneyba.gg — Native iOS (Moneybagg)

This repository contains a **native iOS application** built with **Swift 6**, **SwiftUI**, and **structured concurrency**. It is the client for **moneyba.gg** (Hated By Many LLC): a **non-custodial** Bitcoin settlement and routing network with adult digital content and junkyard / salvage marketplaces.

## Requirements

- macOS with **Xcode 16** (recommended) or **Xcode 15**
- **iOS 17+** deployment target
- Apple Developer team selected in the target’s **Signing & Capabilities**

## Open the project

1. Clone this repo on a Mac.
2. Open `Moneybagg/Moneybagg.xcodeproj`.
3. Select the **Moneybagg** scheme and a simulator or device.
4. **Product → Run**.

To regenerate the Xcode project file after adding or removing Swift sources:

```bash
python3 Moneybagg/scripts/gen_pbxproj.py
```

## Architecture

| Layer | Role |
|--------|------|
| **Domain** | `Codable` models and repository protocols — no UI, no transport |
| **Data** | `APIClient` (`URLSession` + `actor`), repository implementations, mocks |
| **Core** | Keychain (tokens only), biometrics wrapper, `ServiceContainer`, configuration |
| **Presentation** | SwiftUI views, onboarding, tabbed marketplace, payment flow |
| **Bitcoin** | BTCPay invoice request DTOs; all BTCPay **server** calls go through **your** backend |
| **Evidence** | Box.com bundle status UI |
| **Compliance** | Age-gate placeholder, compliance banners |

Design choices:

- **Non-custodial**: UI repeatedly states that users pay **sellers directly**; the app stores **no private keys** and only optional **read-only routing metadata** (e.g. Lightning address, xpub **fingerprint**) via authenticated APIs.
- **Backend-first BTCPay**: The app calls routes such as `POST /v1/btcpay/invoice`; it does **not** embed BTCPay store keys.
- **Mocks**: `ServiceContainer.useMockNetworking` defaults to `true` so UI and flows work without a server. Set to `false` and point `MONEYBAGG_API_BASE` at your API when integrating.

## Non-custodial safeguards (audit-oriented)

- Keychain usage is limited to **session tokens** (`KeychainService`).
- Wallet linking screens explain that **seeds and private keys** must never be pasted into the app.
- Payment screens include a dedicated **non-custodial disclaimer** and show Lightning / on-chain details from **invoice** responses only.
- Federation (Stellar) is modeled as **identity / routing**, not custody.

## Backend endpoints (reference)

The client expects REST shapes aligned with these paths (adjust to your OpenAPI):

- `POST /v1/auth/login`, `POST /v1/auth/register`
- `GET /v1/federation/lookup?handle=…`, `POST /v1/federation/claim`
- `GET /v1/marketplace/units`, `GET /v1/marketplace/units/{id}`
- `POST /v1/btcpay/invoice`, `GET /v1/invoices/{id}`
- `POST /v1/appraisal/submit`, `GET /v1/appraisal/{id}`
- `GET /v1/box/evidence/{unitId}`
- `POST /v1/users/me/wallet-metadata`

Use **push** or **WebSocket** for live invoice settlement; the reference `PaymentRepository` includes **polling** as a stub.

## Deep linking

- Custom scheme: `moneyba.gg://pay/{handle}` (host `pay` plus path, e.g. `moneyba.gg://pay/creator123@moneyba.gg`).
- **Associated Domains** for Universal Links should be configured in Xcode and on your web host; add `applinks:moneyba.gg` when ready.

Environment overrides (optional):

- `MONEYBAGG_API_BASE` — REST base URL (default `https://api.moneyba.gg`)
- `MONEYBAGG_WS_BASE` — WebSocket base (reserved for future use)

## Localization

Strings use `String(localized:)`. Add `es.lproj/Localizable.strings` when you are ready for Spanish; `knownRegions` in the project already lists `es`.

## Not yet implemented (roadmap hooks)

- **SwiftData / Core Data** cache for offline-first listings
- **BGTaskScheduler** for background invoice polling
- **APNs** for payment and dispute notifications
- **Vision**-based QR scanning (generation is implemented with **Core Image**)
- Full **multipart** appraisal photo upload + metadata stripping pipeline (called out in UI copy)

## Legal

This codebase is a technical scaffold. Adult content, sanctions screening, KYC/age verification, and money transmission licensing are **jurisdiction-specific**; engage qualified counsel before production distribution.

## License

Proprietary — Hated By Many LLC / moneyba.gg. All rights reserved unless otherwise stated by the owner.
