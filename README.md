# AVIDEZURI 3.0 — Independent Commerce Platform

A from-scratch commerce application with a premium fragrance storefront and a Shopify-style administration workspace. It is not Shopify source code and does not use any previous AVIDEZURI website, build, assets, catalogue, customer data, credentials, databases or infrastructure.

## Included in this foundation
- Premium responsive storefront, product listing and shopping bag.
- Cash-on-delivery checkout and persistent D1 orders.
- Admin authentication using independent secrets and signed secure cookies.
- Admin overview, product CRUD, inventory movement ledger and adjustments, collection CRUD, order management, customer profiles, discounts, shipping/tax configuration, analytics and store settings.
- Storefront search, product-type filters and price/name sorting.
- D1 schema for products, collections, customers, orders, order lines, discounts, configurable shipping zones/rates, tax settings and audit history.
- R2 binding reserved for independent AVIDEZURI 3.0 media.
- Cloudflare Worker application with API routes.

## Local setup
1. Install Node.js 20+ and dependencies with `npm install`.
2. Create a new Cloudflare D1 database dedicated to AVIDEZURI 3.0.
3. Replace the placeholder database ID in `wrangler.jsonc` with that new database ID.
4. Create the separate R2 bucket named `avidezuri-3-media`.
5. Apply the schema: `npm run db` (local) or `npx wrangler d1 execute avidezuri-3-db --remote --file=./database/schema.sql`.
6. Set independent Worker secrets: `ADMIN_EMAIL`, `ADMIN_PASSWORD_HASH`, and `SESSION_SECRET`. Password hash format: `pbkdf2$iterations$base64Salt$base64Hash` (PBKDF2-SHA256, 256-bit derived key). Never commit real secrets.
7. Run `npm run dev`, then `npm run check`.

## Security and deployment gates
- No default admin password is shipped.
- No production database, bucket, account, domain or credentials are configured.
- Do not deploy or change DNS until the owner explicitly approves and the separate resources are provisioned.
- Do not connect this project to any earlier AVIDEZURI environment.

## Scope still to complete before production
- Product media upload UI.
- Discount validation and application at checkout.
- Configurable shipping zones/rates, server-calculated delivery fees, tax settings, discount validation/application and checkout totals.
- Customer detail/timeline with private admin notes, order detail timelines, recorded refunds, return request/status workflows, CSV exports and audit history.
- WhatsApp/email notification adapters and delivery tracking integrations.
- Session revocation/rate limiting, CSRF/origin hardening, password hash utility and security review.
- Accessibility, automated API tests, browser QA and production configuration.
- Historical stock reconciliation for inventory movements made before the ledger was introduced; existing stock balances are retained.


## Fulfillment, customer tracking and notifications

- The customer order-tracking page is available at `/track`. Customers must enter both their order number and the phone number used at checkout.
- Admins can assign a courier, tracking number and HTTPS/HTTP tracking URL from **Fulfillment**. Shipment and delivery timestamps are recorded when the order status changes to shipped or delivered.
- Order confirmations and status changes create records in the provider-neutral notification outbox. This build does **not** send email, SMS or WhatsApp messages; connect and configure a provider in a later, explicitly approved integration before enabling delivery.
- New databases receive the complete schema from `database/schema.sql`. Existing AVIDEZURI 3.0 databases created before this feature must apply `migrations/0002_fulfillment_notifications.sql` once before deploying this Worker version.
- Advanced reports are available in Admin → Reports, with 7/30/90/365-day filters and detailed CSV export. Unit tests run as part of `npm run check`.
