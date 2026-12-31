# AVIDEZURI 3.0 — Independent Commerce Platform

A from-scratch fragrance commerce storefront and Shopify-style administration workspace. This is an independent implementation; it does not use any previous AVIDEZURI website, build, assets, catalogue, customer data, credentials, database or infrastructure.

## Current platform

- Responsive storefront with product catalogue, search, product-type filtering, sorting and shopping bag.
- Cash-on-delivery checkout with server-calculated shipping, configured tax and discount validation.
- Cloudflare Worker API with D1 persistence.
- Independent admin authentication, signed secure sessions, login throttling and same-origin protections.
- Product and collection management, repository-managed static product images, inventory ledger and stock adjustments.
- Order operations, customer profiles and notes, order timelines, refund records and returns workflows.
- Shipping zones/rates, tax settings, discounts and audit history.
- Sales analytics and advanced financial, payment, fulfillment and repeat-customer reports with CSV exports.
- Customer order tracking at `/track`, courier details and shipment/delivery timestamps.
- Provider-neutral notification outbox. Notifications are recorded but are **not sent**; no email, SMS or WhatsApp provider is connected.

## Technology

- Cloudflare Workers + Hono
- Cloudflare D1 for commerce data
- Repository-managed static media in `public/media/`, served by the Worker static-assets binding
- Vite frontend build
- TypeScript and Node test runner

## Local development

1. Install Node.js 20+ and run `npm install`.
2. Configure a dedicated AVIDEZURI 3.0 D1 database; never point this project at an older AVIDEZURI environment.
3. Set the new D1 database ID in `wrangler.jsonc`.
4. Add product images as files under `public/media/products/`; commit them to the AVIDEZURI 3.0 repository and set product image paths such as `/media/products/example.webp` in the admin. The Vite build copies these files into the Worker static-assets directory.
5. For a fresh local database, run `npm run db:local`.
6. Configure local Worker secrets/vars using Wrangler's local secret workflow; required server-side values are `ADMIN_EMAIL`, `ADMIN_PASSWORD_HASH`, and `SESSION_SECRET`.
7. Run `npm run dev`; run `npm run check` before proposing changes.

Password hash format: `pbkdf2$iterations$base64Salt$base64Hash` (PBKDF2-SHA256, 256-bit derived key). Generate a strong unique password hash outside source control. Never commit credentials or real secrets.

## Validation

`npm run check` runs TypeScript validation, automated Node tests, and a Vite production build. GitHub Actions runs the same check for pull requests and pushes to main.

## Launch and deployment

See [LAUNCH_READINESS.md](./LAUNCH_READINESS.md) for the resource setup sequence, secret requirements, database handling, staging smoke tests and explicit production approval gates.

**No production resources, domain, credentials or deployment are configured in this repository yet.** Do not deploy or change DNS until the owner explicitly approves and the independent 3.0 resources are provisioned.

## Database notes

- Fresh installation: apply `database/schema.sql`.
- A database created from the earlier AVIDEZURI 3.0 schema before fulfillment/notifications: apply `migrations/0002_fulfillment_notifications.sql` exactly once.
- The inventory movement ledger begins with the inventory feature; historical stock movements were not backfilled. Existing stock balances are retained.
- Notification outbox entries remain queued until a provider adapter is implemented and deliberately configured.
- Refunds and returns are operational records; no payment processor or reverse-logistics carrier is connected.
