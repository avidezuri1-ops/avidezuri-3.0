# AVIDEZURI 3.0

An independent storefront foundation for AVIDEZURI. This repository is separate from AVIDEZURI 2.0 and must keep its own application, catalogue, orders, database, admin and deployment configuration.

## Current foundation

- Reworked premium, responsive AVIDEZURI brand landing page.
- Editorial fragrance mood sections and scroll-reveal motion.
- Accessible mobile navigation and reduced-motion support.
- No fictional product catalogue, prices, customer reviews, checkout claims or payment integrations.
- Editorial images are temporary atmosphere imagery, not AVIDEZURI product photography.

## Current limitations

This is a frontend foundation only. It does not yet include product management, persistent cart, checkout, order storage, customer notifications, authentication, admin dashboard or production deployment.

## Next build stages

1. Confirm the 3.0 product catalogue, product photography and pricing.
2. Build the independent storefront catalogue and product detail experience.
3. Add a separate backend and database, with migrations and isolated credentials.
4. Build the protected admin dashboard and COD order workflow.
5. Add WhatsApp notification handoff and operational testing.
6. Configure a separate preview deployment; production and DNS remain gated by explicit approval.

## Isolation rule

Never connect this project to AVIDEZURI 2.0 databases, order tables, secrets, Worker bindings or production domains. Do not change the AVIDEZURI 2.0 repository or deployment as part of 3.0 work.
