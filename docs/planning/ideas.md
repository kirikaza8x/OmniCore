# Ideas (not tasks)

Things the owner wants remembered. Nothing here is started or scheduled. Per [CLAUDE.md](../../CLAUDE.md), do not build anything from this
file unasked; a real start needs a plan in `docs/plans/` (and an ADR if it is a new service) first.

## Pork shop (and other goods) website, noted 2026-12-10
**Idea (owner):** a small selling site, first for pork. Visitors browse, then message the owner to say what they want to buy. The owner
accepts the offer, does the clean preparation himself, and delivers around Ho Chi Minh City. Later it may sell other goods, not only pork.

**Plan draft (assistant, for the owner to correct; NOT executed):**
1. Catalogue: read-only product pages with price per unit, photos, delivery areas and times. No login needed to browse.
2. Order request: a form (name, phone, address in HCMC, items and weights, preferred time) instead of a full shop. Open choice: in-site message form vs a link to Zalo or Messenger.
3. Order inbox for the owner: list of requests, status (new, accepted, prepared, delivered, cancelled), a note per order; protected by the Auth service.
4. Notifications: tell the owner on a new request, and tell the customer on accept/delivery, through the Notification service.
5. Later: more product categories, delivery slots and zones, and payments only if wanted.

**Fit with OmniCore:** could reuse Auth (owner login), Notification, the gateway and a web client; it would be a new service, so ADR and plan first. It competes with the Notes wait-list item; the owner decides the order.

**Open questions (owner):** which channel customers prefer (Zalo, Facebook, phone); what food-safety, business-registration and delivery rules apply for selling meat in HCMC (not researched here, check with the local authorities); whether to test the demand by hand first (a social-media page and a phone) before building anything.
