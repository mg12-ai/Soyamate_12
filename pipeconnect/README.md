# PipeConnect

Wholesale pipe ordering platform: one wholesaler (admin) and up to 6 vendors.
Next.js + Supabase (Postgres, Auth, Row-Level Security, Storage) with an AI agent for dispatch and payment history.
Hosting: Vercel, or AWS (see `infra/aws/README.md`).

## Folder map
- `supabase/migrations/` database schema, security rules, order and payment functions, demo data
- `src/app/login/` one login page for admin and vendors
- `src/app/admin/*` wholesaler screens: products, orders, vendors, requests, notices, chat, settings
- `src/app/vendor/*` vendor screens: catalogue, orders, transit, payment, track, profile, chat, contacts, notices
- `src/components/` shared UI pieces (item card, order card, chat box, tabs)
- `src/lib/` Supabase client, price and GST helpers
- `agent/` AI agent jobs: dispatch suggestions, payment matching, vendor notifications
- `infra/aws/` AWS deployment notes
- `docs/` requirements and roadmap

## Setup
1. Create a Supabase project and run the SQL files in `supabase/migrations/` in order.
2. `cp .env.example .env.local` and fill in the values.
3. `npm install && npm run dev`
4. Create the admin: sign up a user in Supabase Auth, then run
   `insert into profiles (id, role, name, approved) values ('<user-uid>', 'admin', 'Wholesaler', true);`

## Status
Database layer is written. Screens, components and agent files are stubs marked TODO: build them in the order listed in `docs/ROADMAP.md`.
