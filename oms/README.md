# BREAD BASKET OMS — Phase 1 prototype

## Scope
A separate order-management prototype for Bread Basket. Existing root website files are not changed.

## Confirmed operating rules
- Sales channels: GrabFood, ShopeeFood, Delivery K, Facebook, Instagram, Zalo, phone, and walk-in.
- Delivery providers: Green SM (primary, staff calls from the Green SM app) and Grab (backup).
- Delivery fee policy varies by order value and promotion.
- Record both the provider's actual delivery fee and the delivery fee charged to the customer.
- Store-paid delivery amount = actual delivery fee - customer delivery charge. A negative result means the customer charge exceeds the actual provider fee and should be reviewed as a surplus.
- Do not assume Green SM or Grab API integration. Staff update dispatch and delivery status manually in phase 1.

## Prototype
Open `index.html` in a browser. It supports:
- Korean, Vietnamese, and English UI labels
- Manual order entry
- Order channel, status, and delivery provider fields
- Separate actual and customer-charged delivery fee fields
- Automatic store-paid amount calculation
- Basic order status progression
- CSV export
- Browser-local demo storage only

## Important limitation
This is a front-end prototype, not a production multi-user system. Data is stored in the current browser's localStorage and is not shared between devices or staff. Do not enter real customer personal data until authentication, server-side storage, access controls, backups, and privacy controls are implemented.

## Next implementation phases
1. Supabase schema, authentication, role-based access, and shared order database.
2. Order lifecycle, kitchen queue, delivery dispatch log, and audit trail.
3. Promotion rules that calculate customer delivery charge from order value and promotion.
4. Daily sales and delivery-fee reconciliation reports.
5. Platform integrations only after partner API access and credentials are confirmed.
