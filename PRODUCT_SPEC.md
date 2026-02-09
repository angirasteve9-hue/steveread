# ReadFlow - Non-Fiction Reading Companion
## Product Specification & Implementation Guide

---

## 1. PRODUCT OVERVIEW

**ReadFlow** is a mobile-first web application designed to help non-fiction readers build consistent reading habits through motivation, progress tracking, and gentle accountability.

### Problem Statement
- **Users lose momentum** after finishing chapters, especially with dense non-fiction
- **Reading progress is invisible** — no way to see long-term consistency patterns
- **Last-page tracking fails** across devices/sessions
- **Motivation drops** without celebration of progress

### Solution
ReadFlow combines three core elements:
1. **Seamless resume** — Never lose your place again
2. **Visual progress** — See your reading consistency over weeks and months
3. **Positive reinforcement** — Daily quotes and streak tracking to sustain motivation

### Target User
- Non-fiction readers (business, self-improvement, philosophy, science)
- People who *want* to read consistently but struggle with habit formation
- Both mobile-first and desktop users
- Age 18-65, moderate-to-high digital literacy

### Success Metrics
- User returns ≥ 3x per week
- Average pages per session ≥ 8
- 30-day retention rate ≥ 60%
- Reading streaks maintained ≥ 7 days

---

## 2. FEATURE BREAKDOWN

### 🔐 **Authentication & User Accounts**
| Feature | Description | Implementation |
|---------|-------------|-----------------|
| Sign Up | Email + password registration | Supabase Auth |
| Log In | Secure session management | JWT tokens, refresh logic |
| Log Out | Clear session & local data | Client-side cleanup |
| Profile | View account info, manage ebooks | User dashboard |
| Data Privacy | All data encrypted, user-owned | Row-level security in DB |

### 📚 **Ebook Management**
| Feature | Description | MVP / Future |
|---------|-------------|-------------|
| PDF Upload | Drag-drop or file select | MVP (extensible for EPUB) |
| Metadata | Auto-extract or manual title/author | MVP (basic) |
| Storage | Cloud storage + metadata DB | Supabase Storage + PostgreSQL |
| Multiple Books | Manage 5+ books simultaneously | MVP |
| Deletion | Permanently delete books | MVP |

### 📖 **Reading Interface**
| Feature | Description | Technical Detail |
|---------|-------------|------------------|
| PDF Viewer | Clean, distraction-free | react-pdf library |
| Page Navigation | Previous/Next, jump to page | React state + event handlers |
| Current Page Display | Shows "Page X of Y" | Real-time state sync |
| Progress Bar | Visual % of book read | Computed from current/total |
| Dark/Light Mode | Toggle theme | localStorage + CSS variables |

### 🔖 **Bookmark & Resume**
| Feature | Description | Reliability |
|---------|-------------|------------|
| Auto-Save | Save last page every 30s | Prevents data loss |
| Manual Bookmark | User clicks "bookmark" button | Explicit user action |
| Resume CTA | "Continue Reading" on dashboard | First-thing user sees |
| Multi-Device Sync | Resume across devices | Real-time DB sync |
| Version Control | Prevent overwrite conflicts | Timestamp-based merging |

### 💪 **Motivation System**
| Feature | Description | Frequency |
|---------|-------------|-----------|
| Daily Quotes | Curated non-fiction quotes | Every 24 hours (timezone-aware) |
| Comeback Messages | "Welcome back! You read X pages yesterday." | On login after 24h absence |
| Streak Tracking | Days read consecutively | Visual badge on dashboard |
| Progress Celebrations | "You've read 50 pages this week!" | Weekly summary |
| Consistency Badges | 3-day, 7-day, 30-day streaks | Unlock at milestones |

### 📊 **Reading Analytics**
| Feature | Description | Update Frequency |
|---------|-------------|------------------|
| Pages Per Session | Average pages/reading session | Real-time |
| Weekly Avg | Pages read per week | Daily rollup |
| Total Pages | Cumulative across all books | Real-time |
| Active Days | How many days user read that week | Daily |
| Trending | Is reading increasing/decreasing? | Weekly |
| Visual Charts | Bar chart (weekly), streak counter | Real-time |

### ⭐ **Suggested Enhancements (Post-MVP)**
- **Reading Goals**: "Read 20 pages/day" with progress ring
- **Notes & Highlights**: Capture insights per page
- **Reading List**: "Want to Read" queue of future books
- **Social**: Share milestones (opt-in, privacy-first)
- **Email Digests**: Weekly reading recap email
- **Offline Sync**: Read offline, sync when online
- **Audiobook Support**: Time-based tracking instead of pages

---

## 3. TECH STACK & ARCHITECTURE

### Frontend
```
Framework:     Next.js 14 (App Router)
Styling:       Tailwind CSS
PDF Rendering: react-pdf + pdfjs-dist
Charts:        Recharts (lightweight, React-native)
State:         React Context + Custom Hooks
Auth Client:   @supabase/auth-helpers-nextjs
HTTP:          fetch API (built-in) or axios
```

**Why Next.js?**
- Full-stack (API routes = backend)
- Server-side rendering for SEO
- Built-in optimizations (Image, Font)
- Vercel deployment (seamless CI/CD)
- TypeScript support

### Backend
```
API:           Next.js API Routes
Database:      Supabase PostgreSQL
Auth:          Supabase Auth (JWT)
Storage:       Supabase Storage (PDFs)
Caching:       Supabase + React Query (optional)
```

**Why Supabase?**
- PostgreSQL (production-grade)
- Row-Level Security (user isolation)
- Real-time subscriptions (sync across devices)
- Built-in auth with JWT
- File storage integrated
- Free tier generous (perfect for MVP)

### Database Schema (PostgreSQL)
```sql
-- Users table (managed by Supabase Auth)
-- id, email, created_at, updated_at

-- Books table
CREATE TABLE books (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES auth.users,
  title VARCHAR(255),
  author VARCHAR(255),
  total_pages INT,
  file_path VARCHAR(500),
  cover_url VARCHAR(500),
  uploaded_at TIMESTAMP,
  created_at TIMESTAMP,
  UNIQUE(user_id, file_path)
);

-- Reading Sessions table
CREATE TABLE reading_sessions (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES auth.users,
  book_id UUID REFERENCES books,
  current_page INT,
  pages_read_in_session INT,
  started_at TIMESTAMP,
  ended_at TIMESTAMP,
  created_at TIMESTAMP
);

-- Bookmarks table
CREATE TABLE bookmarks (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES auth.users,
  book_id UUID REFERENCES books,
  page_number INT,
  last_read_at TIMESTAMP,
  created_at TIMESTAMP,
  updated_at TIMESTAMP,
  UNIQUE(user_id, book_id)
);

-- Daily Stats (cached for performance)
CREATE TABLE daily_stats (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES auth.users,
  date DATE,
  pages_read INT,
  sessions_count INT,
  created_at TIMESTAMP,
  UNIQUE(user_id, date)
);

-- Streaks table
CREATE TABLE streaks (
  id UUID PRIMARY KEY,
  user_id UUID REFERENCES auth.users,
  current_streak INT,
  longest_streak INT,
  last_read_date DATE,
  created_at TIMESTAMP,
  updated_at TIMESTAMP,
  UNIQUE(user_id)
);
```

### Deployment & Infrastructure
```
Hosting:       Vercel (front+backend)
Database:      Supabase (managed PostgreSQL)
Storage:       Supabase Storage
CDN:           Vercel Edge Network
Monitoring:    Vercel Analytics + Sentry (optional)
Env Config:    .env.local (Vercel secrets)
```

---

## 4. FOLDER STRUCTURE

```
readflow/
├── app/                          # Next.js App Router
│   ├── layout.tsx               # Root layout (auth provider, theme)
│   ├── page.tsx                 # Landing page / marketing
│   ├── (auth)/                  # Auth routes (non-persisted in URL)
│   │   ├── signup/page.tsx
│   │   ├── login/page.tsx
│   │   └── layout.tsx
│   ├── (app)/                   # Protected routes
│   │   ├── dashboard/page.tsx   # Main dashboard
│   │   ├── book/[id]/page.tsx   # Reading interface
│   │   ├── stats/page.tsx       # Analytics dashboard
│   │   ├── library/page.tsx     # Book management
│   │   ├── settings/page.tsx    # User settings
│   │   └── layout.tsx           # Protected layout (sidebar/nav)
│   ├── api/                     # API routes (backend)
│   │   ├── auth/               # Auth endpoints
│   │   │   ├── session/route.ts
│   │   │   └── logout/route.ts
│   │   ├── books/              # Book management
│   │   │   ├── route.ts        # GET (list), POST (upload)
│   │   │   ├── [id]/route.ts   # GET, DELETE
│   │   │   └── [id]/upload/route.ts
│   │   ├── reading/            # Reading sessions
│   │   │   ├── route.ts        # POST session
│   │   │   └── [id]/route.ts   # GET session
│   │   ├── bookmarks/          # Bookmark management
│   │   │   ├── route.ts        # GET, POST
│   │   │   └── [id]/route.ts   # PATCH bookmark
│   │   └── stats/              # Analytics
│   │       └── route.ts        # GET user stats
│   ├── globals.css             # Global styles + CSS vars
│   └── error.tsx               # Error boundary
│
├── components/                  # Reusable React components
│   ├── auth/
│   │   ├── LoginForm.tsx
│   │   ├── SignUpForm.tsx
│   │   └── ProtectedRoute.tsx
│   ├── reading/
│   │   ├── PDFViewer.tsx        # Core PDF component
│   │   ├── PageControls.tsx     # Prev/Next navigation
│   │   ├── ProgressBar.tsx      # Visual progress
│   │   └── ReadingHeader.tsx    # Title + page counter
│   ├── dashboard/
│   │   ├── DailyQuote.tsx       # Motivational quote
│   │   ├── ContinueReading.tsx  # "Resume" button
│   │   ├── RecentBooks.tsx      # Recently opened books
│   │   └── StreakCounter.tsx    # Streak display
│   ├── analytics/
│   │   ├── WeeklyChart.tsx      # Pages/week bar chart
│   │   ├── StatCard.tsx         # Reusable stat display
│   │   └── StreakBreakdown.tsx  # Streak visualization
│   ├── common/
│   │   ├── Navbar.tsx           # Navigation
│   │   ├── Sidebar.tsx          # Sidebar menu
│   │   ├── ThemeToggle.tsx      # Dark/light mode
│   │   ├── Modal.tsx            # Reusable modal
│   │   └── Button.tsx           # Base button component
│   └── layout/
│       ├── ProtectedLayout.tsx  # Layout for logged-in users
│       └── AuthLayout.tsx       # Layout for auth pages
│
├── lib/                         # Utility functions & helpers
│   ├── supabase/
│   │   ├── client.ts           # Supabase client setup
│   │   ├── server.ts           # Server-side Supabase (API routes)
│   │   └── middleware.ts       # Auth middleware
│   ├── hooks/
│   │   ├── useAuth.ts          # Auth context hook
│   │   ├── useBook.ts          # Book data hook
│   │   ├── useBookmark.ts      # Bookmark logic
│   │   ├── useReadingSession.ts # Session tracking
│   │   ├── useStats.ts         # Analytics hook
│   │   ├── useTheme.ts         # Theme toggle
│   │   └── usePdf.ts           # PDF state management
│   ├── utils/
│   │   ├── dateUtils.ts        # Date/timezone helpers
│   │   ├── analyticsUtils.ts   # Stats calculations
│   │   ├── motivationUtils.ts  # Quotes, streak logic
│   │   ├── storageUtils.ts     # localStorage helpers
│   │   ├── apiClient.ts        # Fetch wrapper
│   │   └── validators.ts       # Input validation
│   ├── types/
│   │   ├── database.ts         # DB type definitions
│   │   ├── api.ts              # API response types
│   │   └── domain.ts           # Business logic types
│   └── constants/
│       ├── quotes.ts           # Motivational quotes data
│       ├── messages.ts         # UI messages
│       └── config.ts           # App config (max file size, etc)
│
├── public/                      # Static assets
│   ├── icons/
│   ├── images/
│   └── fonts/
│
├── styles/                      # CSS modules (if using alongside Tailwind)
│   └── PDFViewer.module.css
│
├── .env.local                   # Local environment (NEVER commit)
├── .env.example                 # Template for env variables
├── .gitignore
├── package.json
├── tsconfig.json
├── tailwind.config.ts
├── next.config.ts
├── middleware.ts                # Next.js middleware (auth redirect)
└── README.md
```

### Key Decisions:
- **App Router**: Modern, file-based routing in `/app`
- **Protected Routes**: Use `(app)` route group + middleware for auth
- **API Routes**: All backend logic in `app/api/`
- **Hooks**: Custom hooks in `/lib/hooks` for state management
- **No Redux**: Context API + local state sufficient for MVP
- **Supabase Client**: Separate client/server instances for security

---

## 5. CORE PAGES & COMPONENTS

### A. Authentication Pages

#### Sign Up Page (`app/(auth)/signup/page.tsx`)
```
Form:
  - Email input (validation)
  - Password input (min 8 chars, strength meter)
  - Confirm password
  - "Create Account" button
  - Link to login

Logic:
  - Client-side validation
  - Call POST /api/auth/signup
  - Store JWT in httpOnly cookie (Supabase)
  - Redirect to dashboard on success
  - Show error message on failure
```

#### Log In Page (`app/(auth)/login/page.tsx`)
```
Form:
  - Email input
  - Password input
  - "Remember me" checkbox (optional)
  - "Login" button
  - Link to signup

Logic:
  - Client-side validation
  - Call POST /api/auth/login (Supabase)
  - Set session cookie
  - Redirect to dashboard
```

---

### B. Main Dashboard (`app/(app)/dashboard/page.tsx`)

**Layout:**
```
┌─────────────────────────────────────┐
│  ReadFlow          🌙 Settings ⚙️   │  (Header)
├─────────────────────────────────────┤
│  📈 Welcome back!                   │
│                                     │
│  ┌────────────────────────────┐    │
│  │ 💬 Today's Quote           │    │  DailyQuote
│  │ "Consistency beats..."     │    │  Component
│  └────────────────────────────┘    │
│                                     │
│  ┌────────────────────────────┐    │
│  │ ▶️  CONTINUE READING        │    │  ContinueReading
│  │ "Atomic Habits"            │    │  (Most Recent Book)
│  │ Page 42 of 280  [======] 15%│   │
│  └────────────────────────────┘    │
│                                     │
│  📚 Recent Books (3)                │
│  ┌─────────┬─────────┬─────────┐   │  RecentBooks
│  │ Book 1  │ Book 2  │ Book 3  │   │
│  │ 42/280  │ 120/320 │ 15/250  │   │
│  └─────────┴─────────┴─────────┘   │
│                                     │
│  🔥 Your Streak: 7 Days             │  StreakCounter
│  ✅ ✅ ✅ ✅ ✅ ✅ ✅                  │
│                                     │
│  📊 This Week: 78 pages             │  StatCard
│  💪 You're in the top 25%           │
└─────────────────────────────────────┘
```

**Key Components:**
- `DailyQuote` — Fetch random quote from database
- `ContinueReading` — Show last-read book + bookmark
- `RecentBooks` — List 3 most recent books with progress
- `StreakCounter` — Show consecutive reading days
- `WelcomeMessage` — Personalized based on inactivity

**Logic:**
```typescript
// Fetch user data
- Get current user from auth session
- Fetch last bookmark (book + page)
- Fetch last 3 books by updated_at
- Calculate current streak from daily_stats
- Get today's quote (deterministic by date)
- Check if user returned after >24h (show comeback message)
```

---

### C. Reading Interface (`app/(app)/book/[id]/page.tsx`)

**Layout:**
```
┌──────────────────────────────────────┐
│ ◀  Atomic Habits        [=====] 15%  │  ReadingHeader
├──────────────────────────────────────┤
│                                      │
│         [PDF CONTENT HERE]           │  PDFViewer
│                                      │  (Main component)
│                                      │
│                                      │
│                                      │
├──────────────────────────────────────┤
│  Page 42 of 280   |  ◀  Page  ▶  |  │  PageControls
│  [############___]  45%            │  ProgressBar
│  ⭐ Bookmark      📝 Notes (future) │
└──────────────────────────────────────┘
```

**Key Components:**
- `PDFViewer` — React-pdf viewer, handles scaling
- `PageControls` — Previous/Next buttons, page jump input
- `ProgressBar` — Visual progress ring or bar
- `ReadingHeader` — Title, auto-save indicator

**Logic:**
```typescript
// On Mount:
- Fetch book by ID
- Fetch last bookmark
- Load PDF
- Jump to last-read page

// On Page Change:
- Update UI state
- Debounce auto-save (save every 30s)
- Track pages_read_in_session
- Update bookmark in DB

// On Unmount:
- Save final session data
- Calculate pages_read_in_session
- Create reading_session record
- Update daily_stats

// Dark Mode:
- Apply dark filter to PDF or use CSS overlay
```

---

### D. Statistics Page (`app/(app)/stats/page.tsx`)

**Layout:**
```
┌──────────────────────────────────────┐
│  Your Reading Stats                  │
├──────────────────────────────────────┤
│                                      │
│  📊 WEEKLY BREAKDOWN                 │
│  ┌──────────────────────────────┐   │
│  │ Pages Read This Week         │   │  WeeklyChart
│  │ 120                          │   │  (Recharts BarChart)
│  │  ██                          │   │
│  │  ██ ██    ██ ██ ██ ██ ██    │   │
│  │  Mon Tue Wed Thu Fri Sat Sun│   │
│  └──────────────────────────────┘   │
│                                      │
│  QUICK STATS (Cards)                │
│  ┌─────────────┐ ┌─────────────┐   │
│  │ Total Pages │ │ Avg Pages   │   │  StatCard
│  │ 1,240       │ │ per session  │   │  (Reusable)
│  │             │ │ 18          │   │
│  └─────────────┘ └─────────────┘   │
│                                      │
│  ┌─────────────┐ ┌─────────────┐   │
│  │ This Week   │ │ Longest     │   │
│  │ 120 pages   │ │ Streak      │   │
│  │ 6 of 7 days │ │ 14 days     │   │
│  └─────────────┘ └─────────────┘   │
│                                      │
│  🔥 CURRENT STREAK: 7 DAYS          │
│  ✅ ✅ ✅ ✅ ✅ ✅ ✅ ... (30-day view)│
│                                      │
│  📈 TREND: ↑ 12% vs last week       │
└──────────────────────────────────────┘
```

**Key Components:**
- `WeeklyChart` — Bar chart of pages/day for past 7 days
- `StatCard` — Reusable card (total pages, avg, streak, etc)
- `StreakBreakdown` — Visual representation of 30-day streak

**Logic:**
```typescript
// Calculate metrics
- Total pages: SUM(reading_sessions.pages_read_in_session)
- Pages this week: SUM pages WHERE date >= Monday
- Active days: COUNT DISTINCT dates with pages > 0
- Current streak: Count consecutive days with pages > 0
- Longest streak: Historical max streak
- Average per session: Total pages / session count
- Trend: Compare this week vs last week percentage

// Fetch data
- Query reading_sessions grouped by date
- Query daily_stats for caching
- Query streaks table for current/longest
```

---

### E. Library / Book Management (`app/(app)/library/page.tsx`)

**Layout:**
```
┌─────────────────────────────────────┐
│ My Library      [Upload New +]      │
├─────────────────────────────────────┤
│                                     │
│  ┌──────────────┐ ┌──────────────┐ │
│  │ Atomic       │ │ Deep Work    │ │
│  │ Habits       │ │              │ │
│  │ James Clear  │ │ Cal Newport  │ │
│  │              │ │              │ │
│  │ 42/280 ▶     │ │ 120/320 ▶    │ │  BookCard
│  │ [=====] 15%  │ │ [========] 37%│  (Grid)
│  └──────────────┘ └──────────────┘ │
│  ┌──────────────┐ ┌──────────────┐ │
│  │ Thinking,    │ │ The Startup  │ │
│  │ Fast & Slow  │ │ Way          │ │
│  └──────────────┘ └──────────────┘ │
│                                     │
│  [Load More] or infinite scroll     │
└─────────────────────────────────────┘

// Delete/Edit:
Right-click or swipe on BookCard → Delete / Rename
```

**Logic:**
```typescript
// Fetch books
- GET /api/books (paginated, limit 12)
- Display grid layout

// Upload new
- Drag-drop or file input
- POST to /api/books/upload
- Extract metadata (title/author/pages)
- Show upload progress
- Refresh book list

// Delete
- Confirm dialog
- DELETE /api/books/[id]
- Remove from UI
```

---

## 6. KEY LOGIC & ALGORITHMS

### A. Bookmark & Resume Logic

```typescript
// lib/hooks/useBookmark.ts

interface Bookmark {
  id: string;
  book_id: string;
  page_number: number;
  last_read_at: Date;
}

async function saveBookmark(bookId: string, pageNumber: number) {
  const { user } = useAuth();
  
  // Upsert: insert if not exists, update if exists
  const response = await fetch('/api/bookmarks', {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      book_id: bookId,
      page_number: pageNumber,
      last_read_at: new Date().toISOString(),
    }),
  });
  
  return response.json();
}

async function getLastBookmark(bookId: string): Promise<number> {
  const response = await fetch(`/api/bookmarks?book_id=${bookId}`);
  const data = await response.json();
  return data.page_number || 1; // Default to page 1 if no bookmark
}

// In PDFViewer component:
useEffect(() => {
  // Auto-save every 30 seconds
  const interval = setInterval(() => {
    saveBookmark(bookId, currentPage);
  }, 30000);
  
  return () => clearInterval(interval);
}, [bookId, currentPage]);

// Also save on page blur (window loses focus)
useEffect(() => {
  const handleBlur = () => saveBookmark(bookId, currentPage);
  window.addEventListener('blur', handleBlur);
  return () => window.removeEventListener('blur', handleBlur);
}, [bookId, currentPage]);
```

**Reliability Guarantees:**
- Bookmark saved every 30s (automatic)
- Saved on page blur (when user switches windows)
- Saved on component unmount
- Timestamp used to detect stale updates across devices
- Version conflict: Last write wins + timestamp comparison

---

### B. Reading Session & Streak Tracking

```typescript
// lib/hooks/useReadingSession.ts

interface ReadingSession {
  id: string;
  book_id: string;
  current_page: number;
  pages_read_in_session: number;
  started_at: Date;
  ended_at: Date;
}

class ReadingSessionManager {
  private sessionStartPage: number;
  private sessionStartTime: Date;
  private currentPage: number;
  private bookId: string;

  constructor(bookId: string, startPage: number) {
    this.bookId = bookId;
    this.sessionStartPage = startPage;
    this.currentPage = startPage;
    this.sessionStartTime = new Date();
  }

  // Update current page (called on every PDF page change)
  updatePage(newPage: number) {
    this.currentPage = newPage;
  }

  // Call when user closes book or leaves page
  async endSession(): Promise<void> {
    const pagesRead = Math.max(0, this.currentPage - this.sessionStartPage);
    
    if (pagesRead === 0) return; // Don't log empty sessions

    const response = await fetch('/api/reading/sessions', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({
        book_id: this.bookId,
        current_page: this.currentPage,
        pages_read_in_session: pagesRead,
        started_at: this.sessionStartTime.toISOString(),
        ended_at: new Date().toISOString(),
      }),
    });

    // Update daily stats and streaks
    await this.updateStreakAndStats(pagesRead);
  }

  private async updateStreakAndStats(pagesRead: number) {
    const today = new Date().toISOString().split('T')[0]; // YYYY-MM-DD
    
    // Upsert daily stats
    await fetch('/api/stats/daily', {
      method: 'POST',
      body: JSON.stringify({
        date: today,
        pages_read: pagesRead,
      }),
    });

    // Recalculate streak
    await this.recalculateStreak();
  }

  private async recalculateStreak() {
    const response = await fetch('/api/stats/streak', { method: 'POST' });
    // Server-side logic calculates current_streak by checking
    // consecutive days with pages_read > 0
  }
}
```

**Streak Algorithm (Server-Side):**
```typescript
// app/api/stats/streak/route.ts

export async function POST(request: Request) {
  const { user } = await getUser(); // Get authenticated user

  // Fetch all daily_stats for this user, ordered by date DESC
  const stats = await supabase
    .from('daily_stats')
    .select('date, pages_read')
    .eq('user_id', user.id)
    .order('date', { ascending: false })
    .limit(100); // Last 100 days

  let currentStreak = 0;
  let longestStreak = 0;
  let tempStreak = 0;
  const today = new Date().toISOString().split('T')[0];
  
  for (let i = 0; i < stats.data.length; i++) {
    const stat = stats.data[i];
    const prevDate = i > 0 ? stats.data[i - 1].date : null;
    
    // If pages read > 0, increment streak
    if (stat.pages_read > 0) {
      tempStreak++;
      
      // Check if consecutive (within 1 day)
      if (prevDate) {
        const curr = new Date(stat.date);
        const prev = new Date(prevDate);
        const diffDays = (prev.getTime() - curr.getTime()) / (1000 * 60 * 60 * 24);
        
        if (diffDays !== 1) {
          // Not consecutive, streak broke
          longestStreak = Math.max(longestStreak, tempStreak);
          tempStreak = 0;
        }
      }
    } else {
      // No pages read that day
      if (new Date(stat.date) < new Date(today)) {
        // Older than today, streak breaks
        longestStreak = Math.max(longestStreak, tempStreak);
        tempStreak = 0;
      }
    }
  }

  currentStreak = tempStreak;
  longestStreak = Math.max(longestStreak, tempStreak);

  // Handle gap: if user didn't read yesterday, but read today, streak is 1
  const yesterday = new Date();
  yesterday.setDate(yesterday.getDate() - 1);
  const yesterdayStr = yesterday.toISOString().split('T')[0];
  
  const yesterdayStats = await supabase
    .from('daily_stats')
    .select('pages_read')
    .eq('user_id', user.id)
    .eq('date', yesterdayStr)
    .single();

  // If user read today (at least 1 page), and yesterday has no data,
  // today's streak resets to 1 (new streak)
  if (!yesterdayStats.data && currentStreak > 0) {
    currentStreak = 1;
  }

  // Update streaks table
  await supabase
    .from('streaks')
    .upsert({
      user_id: user.id,
      current_streak: currentStreak,
      longest_streak: longestStreak,
      last_read_date: today,
    });

  return new Response(JSON.stringify({ currentStreak, longestStreak }));
}
```

---

### C. Analytics & Stats Calculation

```typescript
// lib/utils/analyticsUtils.ts

export async function calculateWeeklyStats(userId: string) {
  const today = new Date();
  const weekStart = new Date(today.setDate(today.getDate() - today.getDay())); // Monday
  
  const response = await supabase
    .from('daily_stats')
    .select('date, pages_read')
    .eq('user_id', userId)
    .gte('date', weekStart.toISOString().split('T')[0])
    .order('date', { ascending: true });

  const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  const chartData = [];

  // Fill in all 7 days, even if no data
  for (let i = 0; i < 7; i++) {
    const date = new Date(weekStart);
    date.setDate(date.getDate() + i);
    const dateStr = date.toISOString().split('T')[0];
    
    const stat = response.data.find(s => s.date === dateStr);
    chartData.push({
      day: days[i],
      pages: stat?.pages_read || 0,
      date: dateStr,
    });
  }

  return {
    chartData,
    totalPagesThisWeek: chartData.reduce((sum, d) => sum + d.pages, 0),
    activeDaysThisWeek: chartData.filter(d => d.pages > 0).length,
  };
}

export async function calculateAllTimeStats(userId: string) {
  const response = await supabase
    .from('reading_sessions')
    .select('pages_read_in_session')
    .eq('user_id', userId);

  const totalPages = response.data.reduce((sum, s) => sum + s.pages_read_in_session, 0);
  const avgPerSession = totalPages / response.data.length || 0;
  const sessionCount = response.data.length;

  return {
    totalPages,
    avgPerSession: Math.round(avgPerSession),
    sessionCount,
  };
}
```

---

### D. Motivational Quote System

```typescript
// lib/utils/motivationUtils.ts

const QUOTES = [
  {
    text: "The secret of getting ahead is getting started.",
    author: "Mark Twain",
    category: "action",
  },
  {
    text: "Consistency beats intensity.",
    author: "Unknown",
    category: "consistency",
  },
  {
    text: "We are what we repeatedly do. Excellence, then, is not an act, but a habit.",
    author: "Aristotle",
    category: "habits",
  },
  // ... more quotes
];

export function getTodayQuote(): Quote {
  // Deterministic: same quote for all users on the same day
  const today = new Date().toISOString().split('T')[0]; // YYYY-MM-DD
  const hash = today
    .split('')
    .reduce((acc, char) => acc + char.charCodeAt(0), 0);

  const index = hash % QUOTES.length;
  return QUOTES[index];
}

export function getComebackMessage(lastReadDate: Date, pagesLastSession: number): string {
  const hoursSinceLastRead = (new Date().getTime() - lastReadDate.getTime()) / (1000 * 60 * 60);

  if (hoursSinceLastRead > 48) {
    return `Welcome back! We missed you. You read ${pagesLastSession} pages last time. Let's continue!`;
  } else if (hoursSinceLastRead > 24) {
    return `Great to see you again! Ready to pick up where you left off?`;
  }

  return `Welcome back!`;
}

export function getStreakMessage(currentStreak: number): string {
  if (currentStreak === 1) return "You're building momentum!";
  if (currentStreak === 3) return "🔥 3-day streak! You're on fire!";
  if (currentStreak === 7) return "🔥🔥 Week-long streak! Amazing consistency!";
  if (currentStreak === 30) return "🔥🔥🔥 30-day streak! You're a reading machine!";
  return `🔥 ${currentStreak}-day streak! Keep it going!`;
}
```

---

## 7. AUTHENTICATION & SECURITY

### Session Management
```typescript
// lib/supabase/middleware.ts
// Middleware to check auth on every request

import { createMiddlewareClient } from '@supabase/auth-helpers-nextjs';
import { NextRequest, NextResponse } from 'next/server';

export async function middleware(request: NextRequest) {
  const res = NextResponse.next();
  const supabase = createMiddlewareClient({ req: request, res });

  // Refresh session if expired
  await supabase.auth.getSession();

  // Redirect to login if no session and trying to access protected route
  const { data: { session } } = await supabase.auth.getSession();
  
  if (!session && request.nextUrl.pathname.startsWith('/app')) {
    return NextResponse.redirect(new URL('/login', request.url));
  }

  if (session && request.nextUrl.pathname.startsWith('/auth')) {
    return NextResponse.redirect(new URL('/dashboard', request.url));
  }

  return res;
}

export const config = {
  matcher: ['/app/:path*', '/auth/:path*'],
};
```

### Row-Level Security (RLS)

```sql
-- Ensure users can only see their own data
CREATE POLICY "Users can view their own books" 
  ON books 
  FOR SELECT 
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own books" 
  ON books 
  FOR INSERT 
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own books" 
  ON books 
  FOR DELETE 
  USING (auth.uid() = user_id);

-- Similar policies for reading_sessions, bookmarks, daily_stats, streaks
```

---

## 8. DEPLOYMENT & DEVOPS

### Environment Variables (`.env.local`)
```
# Supabase
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-key

# API (optional, for external services)
NEXT_PUBLIC_API_URL=https://readflow.vercel.app

# Feature flags
NEXT_PUBLIC_ENABLE_ANALYTICS=true
NEXT_PUBLIC_ENABLE_OFFLINE_MODE=false
```

### Deployment Steps (Vercel)

1. **Connect GitHub Repo**
   - Push code to GitHub
   - Link repo to Vercel

2. **Configure Environment**
   - Add env vars in Vercel dashboard
   - Set `SUPABASE_SERVICE_ROLE_KEY` as secret

3. **Deploy**
   ```bash
   vercel deploy --prod
   ```

4. **Database Migrations**
   - Run SQL schema from Supabase dashboard
   - Or use Supabase migrations CLI

### CI/CD Pipeline (Optional)
```yaml
# .github/workflows/deploy.yml
name: Deploy to Vercel

on:
  push:
    branches: [main]

jobs:
  deploy:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3
      
      - name: Run Tests
        run: npm test
      
      - name: Deploy to Vercel
        run: vercel deploy --prod --token ${{ secrets.VERCEL_TOKEN }}
```

---

## 9. GETTING STARTED (SETUP GUIDE)

### Prerequisites
- Node.js 18+
- npm or yarn
- Supabase account (free tier)
- Vercel account (free tier)

### Local Development

```bash
# 1. Clone repository
git clone https://github.com/yourusername/readflow.git
cd readflow

# 2. Install dependencies
npm install

# 3. Create .env.local from template
cp .env.example .env.local

# 4. Add Supabase credentials to .env.local
# (Copy from Supabase project settings)

# 5. Run development server
npm run dev

# 6. Open http://localhost:3000
```

### Database Setup

```bash
# 1. Create Supabase project
# Visit supabase.com → New Project → Choose region

# 2. Copy credentials to .env.local

# 3. Run SQL migrations
# Copy the SQL schema from earlier section into Supabase SQL editor

# 4. Enable Row-Level Security (RLS)
# Run RLS policies in Supabase SQL editor

# 5. Create Storage bucket for PDFs
# Supabase → Storage → New bucket → readflow-pdfs (private)
```

### First Deploy

```bash
# 1. Install Vercel CLI
npm install -g vercel

# 2. Link project to Vercel
vercel link

# 3. Add environment variables
vercel env add NEXT_PUBLIC_SUPABASE_URL
vercel env add NEXT_PUBLIC_SUPABASE_ANON_KEY
vercel env add SUPABASE_SERVICE_ROLE_KEY

# 4. Deploy
vercel deploy --prod
```

---

## 10. SUCCESS METRICS & NEXT STEPS

### Launch Goals (Month 1)
- **Signups**: 100+ users
- **DAU**: 30+ daily active users
- **Retention**: 40%+ return in week 2
- **Avg Session**: 15+ minutes

### Post-MVP Roadmap (Months 2-6)

**Month 2: Social & Sharing**
- Share reading progress on Twitter/LinkedIn
- Public reading profiles (opt-in)
- Friend challenges

**Month 3: Content Library**
- Curated reading lists
- Popular ebooks in-app
- Author bio integrations

**Month 4: AI Features**
- Smart summaries (via Claude API)
- Notes auto-organization
- Personalized recommendations

**Month 5: Mobile Apps**
- React Native app (iOS/Android)
- Offline sync
- Push notifications

**Month 6: Monetization**
- Premium tier ($4.99/month)
- Advanced analytics
- Ebook store integration

---

## 11. KEY DEPENDENCIES

```json
{
  "dependencies": {
    "next": "^14.0",
    "react": "^18.2",
    "react-dom": "^18.2",
    "@supabase/auth-helpers-nextjs": "^0.8",
    "@supabase/supabase-js": "^2.38",
    "react-pdf": "^7.7",
    "pdfjs-dist": "^3.11",
    "recharts": "^2.10",
    "react-hot-toast": "^2.4",
    "tailwindcss": "^3.3",
    "typescript": "^5.2"
  },
  "devDependencies": {
    "eslint": "^8.50",
    "@types/react": "^18.2",
    "tailwindcss": "^3.3"
  }
}
```

---

## Summary

**ReadFlow** is a production-ready web app that:
✅ Helps users build consistent non-fiction reading habits
✅ Never loses reading progress
✅ Motivates through quotes, streaks, and analytics
✅ Works seamlessly on mobile & desktop
✅ Scales to thousands of users on Vercel + Supabase
✅ Ready to launch in weeks, not months

The architecture is modular, allowing easy additions (notes, highlights, sharing) without major refactoring.
