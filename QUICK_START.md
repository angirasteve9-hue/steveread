# ReadFlow - 🚀 Quick Start Guide

Get ReadFlow running locally in **15 minutes**. ⏱️

---

## What You'll Need

✅ **Node.js 18+** (download from [nodejs.org](https://nodejs.org/))  
✅ **Supabase Account** (free at [supabase.com](https://supabase.com/))  
✅ **5 minutes** to set up Supabase  
✅ **10 minutes** to run the app locally  

---

## Step 1: Create Supabase Project (5 mins)

1. Go to [supabase.com](https://supabase.com) → **New Project**
2. Choose:
   - **Database Password:** Create a strong password (save it!)
   - **Region:** Pick closest to you
3. Wait for project to initialize (~2 mins)
4. Go to **Settings → API**
5. Copy these three values somewhere safe:
   - `Project URL` (looks like: `https://xxxxx.supabase.co`)
   - `anon public` key (long string starting with `eyJ...`)
   - `service_role secret` key (different long string)

---

## Step 2: Clone & Install (3 mins)

```bash
# Clone repository
git clone https://github.com/yourusername/readflow.git
cd readflow

# Install dependencies
npm install
```

---

## Step 3: Configure Environment (2 mins)

```bash
# Copy template
cp .env.example .env.local
```

Edit `.env.local` and paste your Supabase values:

```env
NEXT_PUBLIC_SUPABASE_URL=https://xxxxx.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=eyJ...
SUPABASE_SERVICE_ROLE_KEY=eyJ...
```

---

## Step 4: Setup Database (3 mins)

1. Open your Supabase project → **SQL Editor** (left sidebar)
2. Click **New Query**
3. Open `database.sql` from this repo
4. Copy ALL the SQL code
5. Paste into Supabase SQL Editor
6. Click **Run** (wait for completion)

---

## Step 5: Create Storage Bucket (1 min)

1. Supabase Dashboard → **Storage** (left sidebar)
2. Click **New Bucket**
3. Name: `readflow-pdfs`
4. Toggle **Private** (important!)
5. Click **Create Bucket**

---

## Step 6: Run Locally (2 mins)

```bash
npm run dev
```

Visit **http://localhost:3000** ✨

---

## Test It Out

### Create Test Account
1. Click **Sign Up**
2. Enter: `test@example.com` / `password123`
3. Submit

### Upload a PDF
1. Get a test PDF (search "sample pdf" on Google)
2. Click **Upload Book**
3. Select PDF file
4. Watch it upload!

### Read & Track
1. Click **Continue Reading**
2. Use arrow keys to flip pages
3. Close browser → reopen → note it returns to same page ✅
4. Check **Analytics** → see reading tracked

---

## Deploy to Vercel (5 mins)

```bash
# Install Vercel CLI
npm install -g vercel

# Link project
vercel link

# Add environment variables
vercel env add NEXT_PUBLIC_SUPABASE_URL
vercel env add NEXT_PUBLIC_SUPABASE_ANON_KEY
vercel env add SUPABASE_SERVICE_ROLE_KEY

# Deploy!
vercel deploy --prod
```

Your app is now live! 🎉

---

## Common Issues & Fixes

### "Cannot find Supabase credentials"
```bash
# Verify .env.local exists and has values
cat .env.local

# Restart dev server
npm run dev
```

### "Supabase tables don't exist"
1. Check database.sql was fully pasted
2. Look for error messages in SQL editor
3. Try running individual CREATE TABLE commands

### "PDF doesn't load"
1. Make sure `readflow-pdfs` bucket exists
2. Check bucket is set to **Private**
3. Verify PDF file size < 50MB

### "Stripe errors" (if payment added)
- This is normal, features requiring payment aren't in MVP

---

## Project Structure

```
readflow/
├── app/              # Pages & API routes
├── components/       # React components
├── lib/              # Utilities & types
├── public/           # Static files
├── package.json      # Dependencies
└── database.sql      # Database schema
```

---

## Next Steps

### Customize
- Edit app name: `package.json`
- Change colors: `tailwind.config.ts`
- Modify quotes: `lib/constants/quotes.ts`

### Deploy to Production
1. Push to GitHub
2. Connect to Vercel (auto-deploys on push)
3. Add secrets in Vercel dashboard

### Build Features
- See `PRODUCT_SPEC.md` for full feature list
- See `IMPLEMENTATION_GUIDE.md` for code examples
- See `README.md` for detailed documentation

---

## Helpful Commands

```bash
# Development
npm run dev          # Start dev server

# Building
npm run build        # Build for production
npm start            # Run production build

# Code Quality
npm run lint         # Check for errors
npm run lint:fix     # Auto-fix errors
npm run type-check   # Check TypeScript

# Git
git add .
git commit -m "describe changes"
git push origin main
```

---

## Key Features to Try

✅ **Sign up & log in**  
✅ **Upload PDF**  
✅ **Read with progress tracking**  
✅ **See bookmark persists**  
✅ **View analytics dashboard**  
✅ **Check daily quote**  
✅ **Toggle dark mode**  

---

## Support

- 📖 **Full docs:** See `README.md`
- 🏗️ **Architecture:** See `PRODUCT_SPEC.md`
- 💻 **Code examples:** See `IMPLEMENTATION_GUIDE.md`
- 🐛 **Issues:** Open GitHub issue with error details

---

## What's Next?

Once running locally:

1. **Customize:** Change colors, quotes, messaging
2. **Deploy:** Push to Vercel in minutes
3. **Invite:** Share with friends to test
4. **Gather Feedback:** Understand user needs
5. **Build Features:** Add notes, highlights, sharing

---

## Success Checklist

- [ ] Supabase project created
- [ ] Environment variables configured
- [ ] Database schema imported
- [ ] Storage bucket created
- [ ] App runs locally (`npm run dev`)
- [ ] Can sign up & log in
- [ ] Can upload PDF
- [ ] Can read PDF
- [ ] Bookmark persists (close/reopen browser)
- [ ] Analytics shows data
- [ ] Ready to deploy!

---

## Questions?

Check these docs in order:

1. **README.md** — Full documentation
2. **PRODUCT_SPEC.md** — Complete product design
3. **IMPLEMENTATION_GUIDE.md** — Code examples & API routes

---

**Happy coding! Build something awesome. 🚀📚**
