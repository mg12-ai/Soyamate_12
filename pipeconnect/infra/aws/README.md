# AWS deployment notes
- Frontend: AWS Amplify Hosting (connect the GitHub repo) or S3 + CloudFront.
- Auth and database: keep Supabase, or move to Cognito + RDS Postgres (the SQL in supabase/migrations works on Postgres; RLS would be replaced by an API layer).
- Selfies: private S3 bucket with signed URLs (or keep Supabase Storage).
- Agent jobs: AWS Lambda on an EventBridge schedule (every 5 to 15 minutes).
- Secrets: AWS Secrets Manager. Never put SUPABASE_SERVICE_ROLE_KEY or ANTHROPIC_API_KEY in the browser.
