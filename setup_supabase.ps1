# Setup Supabase for Smart Tasks
# Run this script in PowerShell

# 1. Initialize Supabase (if not already done)
supabase init

# 2. Link to your remote project
# Replace <your-project-ref> with your actual project reference ID
Write-Host "Please enter your Supabase Project Reference ID (e.g., abcdefghijklm):"
$projectRef = Read-Host
supabase link --project-ref $projectRef

# 3. Push Database Schema
# This applies the SQL schema from supabase/sql/schema.sql
# First, let's copy it to migrations to track it
$timestamp = Get-Date -Format "yyyyMMddHHmmss"
$migrationFile = "supabase/migrations/${timestamp}_init_schema.sql"
New-Item -ItemType File -Path $migrationFile -Force
Get-Content supabase/sql/schema.sql | Set-Content $migrationFile
Write-Host "Created migration file: $migrationFile"

supabase db push

# 4. Deploy Edge Functions
# Set your production secrets first
Write-Host "Please enter your Supabase URL (https://<project-ref>.supabase.co):"
$supabaseUrl = Read-Host
Write-Host "Please enter your Supabase Service Role Key (from Project Settings > API):"
$serviceRoleKey = Read-Host

supabase secrets set --env prod SUPABASE_URL=$supabaseUrl
supabase secrets set --env prod SUPABASE_SERVICE_ROLE_KEY=$serviceRoleKey

# Deploy functions
supabase functions deploy schedule_push_notifications --env prod
supabase functions deploy ai_replan_activity --env prod
supabase functions deploy daily_summary --env prod

Write-Host "Supabase setup complete!"
