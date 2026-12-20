# Build order
1. Run migrations, create admin, login page and role redirect
2. Admin: products, vendors (create IDs), settings
3. Vendor: catalogue and place_order
4. Admin orders and status changes, vendor Orders / Transit / Track
5. Payments: vendor submit, admin confirm, ledger
6. Selfie upload (Supabase Storage) and face approval
7. Chat with item cards, notices, stock requests
8. AI agent: dispatch suggestions, payment matching, WhatsApp updates
9. Deploy (Vercel or AWS), real payment gateway, KYC provider if required
