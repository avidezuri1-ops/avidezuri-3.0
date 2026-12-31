# AVIDEZURI 3.0 launch readiness runbook

This runbook is for the **new, independent AVIDEZURI 3.0 environment only**. Never reuse an earlier AVIDEZURI database, bucket, Worker, domain configuration, secrets, account resources or customer data.

## 1. Pre-provisioning decisions

Before creating resources, confirm the Cloudflare account, Worker/environment name, intended staging/production host and initial admin email. Domain changes require separate owner approval. Create a strong unique admin password; do not send it in chat or commit it.

## 2. Independent Cloudflare resources

After explicit owner approval:
1. Create a new D1 database dedicated to AVIDEZURI 3.0.
2. Do **not** create or configure an R2 bucket. AVIDEZURI 3.0 does not use R2.
3. Replace the placeholder `d1_databases[0].database_id` in `wrangler.jsonc` with the newly created 3.0 database ID.
4. Start with staging. Do not add production routes or DNS records during staging setup.

## 3. Repository-managed product media

- Store image files in `public/media/products/` in the AVIDEZURI 3.0 repository.
- Commit image files through a reviewed Git change; the Vite build copies `public/` into `dist/`, and the Worker serves those files through its static-assets binding.
- In the admin product editor, set the image field to a site-relative path such as `/media/products/example.webp`.
- There is no runtime image upload endpoint, object-storage bucket, or R2 binding. To add or replace an image, add or replace the repository file and deploy the reviewed code change.


No Cloudflare resources are created by this runbook.

## 4. Secrets

Configure these as Worker secrets/vars in the target environment, never in Git:
- `ADMIN_EMAIL`: initial administrator login email.
- `ADMIN_PASSWORD_HASH`: PBKDF2-SHA256 hash in `pbkdf2$iterations$base64Salt$base64Hash` format (256-bit derived key).
- `SESSION_SECRET`: long, cryptographically random secret unique to this environment.

Never put plaintext passwords, session secrets or API tokens in repository files, Actions logs, screenshots or chat. Do not reuse secrets from another AVIDEZURI environment.

## 5. Database setup

For a genuinely fresh D1 database, apply the complete schema:

```bash
npx wrangler d1 execute avidezuri-3-db --remote --file=./database/schema.sql
```

For a database already initialized from the earlier AVIDEZURI 3.0 schema, apply the fulfillment/notification migration once:

```bash
npx wrangler d1 execute avidezuri-3-db --remote --file=./migrations/0002_fulfillment_notifications.sql
```

Do not apply the migration to a fresh database after applying the full schema; it adds columns already present. Confirm the database's actual schema before choosing either path. Take and verify a backup before any schema change.

## 6. Staging smoke tests

Before customer traffic:
- Confirm the Worker starts and static assets load.
- Confirm admin login works, invalid credentials are rejected and throttling behaves as expected.
- Add a test image under `public/media/products/`, reference it from a draft product using `/media/products/<filename>`, and verify it renders.
- Create a collection and assign products.
- Configure a shipping zone/rate and verify server-calculated delivery fees.
- Verify checkout rejects unavailable products and incorrect totals; complete a controlled COD test order.
- Confirm the order persists and inventory movements are recorded when stock tracking is enabled.
- Verify status changes, fulfillment timestamps, courier/tracking fields and customer lookup using both order number and checkout phone.
- Confirm notification outbox entries are visible but no external messages are sent.
- Check analytics, report filters and CSV exports.
- Verify an order cannot be viewed using only its order number.
- Run `npm run check` and inspect Worker logs for errors.

Use test data only in staging. Do not send test notifications to real customers.

## 7. Explicit production gates

Production launch requires separate owner approval for:
- Provisioning the production D1 database and setting production secrets.
- Applying production schema/migrations.
- Creating production routes or changing DNS/domain settings.
- Deploying the Worker and exposing checkout to customers.
- Connecting email, SMS, WhatsApp, courier or payment services.

This repository currently has no production resource IDs, live credentials, domain routes or configured external providers. COD is the implemented payment method; recorded refunds do not move money. Notification records are queued and not delivered. Shipping rates, tax settings and discount policies must be configured in the new admin before live checkout.

## 8. Rollback and data safety

- Keep a verified D1 backup before schema changes and production rollout.
- Retain the last known-good Worker deployment version for rollback.
- Never roll back by deleting or recreating a production database.
- A code rollback does not reverse schema changes or customer orders; assess compatibility and data integrity first.
