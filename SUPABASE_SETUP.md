# Supabase Setup Guide

This guide will help you set up Supabase for the "Don't Go Broke" Flutter app.

## Prerequisites

1. A Supabase account ([sign up here](https://supabase.com))
2. Your Supabase project URL and anon key (from your project settings)

## Step 1: Create a Supabase Project

1. Go to [supabase.com](https://supabase.com) and sign in
2. Click "New Project"
3. Fill in your project details:
   - **Name**: Your project name (e.g., "dont-go-broke")
   - **Database Password**: Choose a strong password
   - **Region**: Select the region closest to your users
4. Click "Create new project"

## Step 2: Get Your Project Credentials

1. Go to your project dashboard
2. Click on "Settings" in the sidebar
3. Click on "API"
4. Copy the following values:
   - **Project URL**: `https://your-project-id.supabase.co`
   - **anon/public key**: The public anon key

## Step 3: Update Environment Configuration

1. Open `env.json` in your project root
2. Replace the placeholder values with your actual Supabase credentials:

```json
{
  "SUPABASE_URL": "https://your-project-id.supabase.co",
  "SUPABASE_ANON_KEY": "your-actual-anon-key-here",
  "OPENAI_API_KEY": "your-openai-api-key-here",
  "GEMINI_API_KEY": "your-gemini-api-key-here",
  "ANTHROPIC_API_KEY": "your-anthropic-api-key-here",
  "PERPLEXITY_API_KEY": "your-perplexity-api-key-here"
}
```

**⚠️ IMPORTANT**: Never commit the `env.json` file to version control. Make sure it's in your `.gitignore`.

## Step 4: Set Up Database Schema

1. In your Supabase dashboard, go to "SQL Editor"
2. Copy the entire contents of `supabase_schema.sql`
3. Paste it into the SQL Editor
4. Click "Run" to execute the schema

This will create all necessary tables, indexes, and security policies.

## Step 5: Configure Authentication

1. In your Supabase dashboard, go to "Authentication" > "Settings"
2. Configure your authentication settings:
   - **Site URL**: Your app's URL (for production)
   - **Redirect URLs**: Add your app's redirect URLs
3. Enable email authentication (it's enabled by default)

## Step 6: Test the Setup

1. Run your Flutter app
2. Try registering a new user
3. Verify that user data is being stored in Supabase
4. Check that you can create expenses, categories, and budgets

## Database Schema Overview

The schema includes the following tables:

### `users`
- Stores user profile information
- Linked to Supabase Auth users
- Contains financial data like salary and balance

### `categories`
- Expense categories (Food, Transport, etc.)
- Supports custom categories per user
- Includes default categories for new users

### `expenses`
- Individual expense records
- Linked to users and categories
- Supports recurring expenses and notes

### `budgets`
- Budget definitions with time periods
- Tracks spending against budget limits
- Supports different budget periods (weekly, monthly, etc.)

## Security Features

- **Row Level Security (RLS)**: Users can only access their own data
- **Automatic user profile creation**: Profiles are created when users sign up
- **Secure authentication**: Uses Supabase's built-in auth system

## Troubleshooting

### Common Issues

1. **"Supabase not initialized" error**
   - Make sure `SupabaseService.initialize()` is called in `main.dart`
   - Check that your environment variables are correctly set

2. **Authentication not working**
   - Verify your Supabase URL and anon key are correct
   - Check that the user table has the correct RLS policies

3. **Data not saving**
   - Ensure the database schema has been run
   - Check the Supabase logs for any errors
   - Verify RLS policies are correctly configured

### Checking Logs

1. Go to your Supabase dashboard
2. Click on "Logs" in the sidebar
3. Check the "Database" and "API" logs for any errors

### Resetting the Database

If you need to reset your database:

1. Go to "SQL Editor" in your Supabase dashboard
2. Run the following commands to drop all tables:
```sql
DROP TABLE IF EXISTS budgets CASCADE;
DROP TABLE IF EXISTS expenses CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS users CASCADE;
```
3. Re-run the schema from `supabase_schema.sql`

## Next Steps

Once Supabase is set up:

1. **Test Authentication**: Try signing up and logging in
2. **Test Data Operations**: Create expenses, categories, and budgets
3. **Monitor Performance**: Use Supabase dashboard to monitor usage
4. **Set up Backups**: Configure automated backups if needed

## Support

If you encounter any issues:

1. Check the [Supabase documentation](https://supabase.com/docs)
2. Review the Flutter app logs
3. Check the Supabase dashboard logs
4. Ensure your environment configuration is correct

## Environment Variables

Make sure these environment variables are properly set:

- `SUPABASE_URL`: Your Supabase project URL
- `SUPABASE_ANON_KEY`: Your Supabase anon/public key

The app will automatically load these from `env.json` or use the fallback values in the code.
