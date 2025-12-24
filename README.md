# BaselineBook

Tennis coaching booking platform - connect players with coaches.

## Tech Stack

- **Framework**: Next.js 16 with App Router
- **Language**: TypeScript
- **Styling**: Tailwind CSS v4
- **UI Components**: shadcn/ui
- **Database & Auth**: Supabase
- **Hosting**: Vercel

## Getting Started

### Prerequisites

- Node.js 18+
- npm
- Supabase account (free tier)
- Vercel account (free tier)

### Local Development

1. Clone the repository:
   ```bash
   git clone https://github.com/YOUR_USERNAME/baseline-book.git
   cd baseline-book
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Set up environment variables:
   ```bash
   cp .env.example .env.local
   ```
   Then update `.env.local` with your Supabase dev project credentials.

4. Run the development server:
   ```bash
   npm run dev
   ```

5. Open [http://localhost:3000](http://localhost:3000)

### Database Setup

1. Create two Supabase projects (dev and prod)
2. Run the migration in `supabase/migrations/001_initial_schema.sql` in both projects' SQL Editor

## Environment Variables

| Variable | Description |
|----------|-------------|
| `NEXT_PUBLIC_SUPABASE_URL` | Your Supabase project URL |
| `NEXT_PUBLIC_SUPABASE_ANON_KEY` | Your Supabase anonymous key |
| `SUPABASE_SERVICE_ROLE_KEY` | Service role key (server-side only) |
| `NEXT_PUBLIC_APP_URL` | Your app's URL |

## Project Structure

```
src/
├── app/                    # Next.js App Router pages
│   ├── auth/              # Authentication pages
│   ├── dashboard/         # Protected dashboard routes
│   │   ├── coach/        # Coach dashboard
│   │   └── player/       # Player dashboard
│   └── coach/[slug]/     # Public coach profiles
├── components/
│   ├── ui/               # shadcn/ui components
│   ├── auth/             # Auth-related components
│   ├── dashboard/        # Dashboard components
│   └── landing/          # Landing page components
├── lib/
│   └── supabase/         # Supabase client utilities
└── types/                # TypeScript types
```

## Features

### For Coaches
- Profile management with unique URL
- Availability scheduling with recurring templates
- Booking management
- Clinic creation and management
- Pricing and package configuration
- Analytics dashboard

### For Players
- Coach discovery with location-based search
- Booking lessons and clinics
- Favorite coaches
- Booking history
- Payment management

## Deployment

### Vercel

1. Import the GitHub repository to Vercel
2. Configure environment variables for production (use prod Supabase credentials)
3. Deploy

## License

Private - All rights reserved
