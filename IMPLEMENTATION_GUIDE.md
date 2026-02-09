# ReadFlow - Implementation Guide & Code Examples

## 1. PROJECT SETUP

### Initialize Next.js Project

```bash
npx create-next-app@latest readflow --typescript --tailwind --app
cd readflow
npm install
```

### Install Dependencies

```bash
npm install \
  @supabase/auth-helpers-nextjs \
  @supabase/supabase-js \
  react-pdf \
  pdfjs-dist \
  recharts \
  react-hot-toast \
  date-fns
```

### Directory Structure Quick Setup

```bash
# Create all necessary folders
mkdir -p app/{auth,app/dashboard,app/book,app/stats,app/library,api/{auth,books,reading,bookmarks,stats}}
mkdir -p components/{auth,reading,dashboard,analytics,common,layout}
mkdir -p lib/{supabase,hooks,utils,types,constants}
mkdir -p public/{icons,images}
```

---

## 2. CORE CONFIGURATION FILES

### `lib/supabase/client.ts` - Supabase Client (Browser)

```typescript
import { createBrowserClient } from '@supabase/auth-helpers-nextjs';

export const supabase = createBrowserClient(
  process.env.NEXT_PUBLIC_SUPABASE_URL!,
  process.env.NEXT_PUBLIC_SUPABASE_ANON_KEY!,
);

// Helper to check auth status
export async function getUser() {
  const { data: { user } } = await supabase.auth.getUser();
  return user;
}
```

### `lib/supabase/server.ts` - Supabase Server (API Routes)

```typescript
import { createServerClient, serialize } from '@supabase/ssr';
import { cookies } from 'next/headers';

export async function createClient() {
  const cookieStore = await cookies();

  return createServerClient(
    process.env.NEXT_PUBLIC_SUPABASE_URL!,
    process.env.NEXT_PUBLIC_SUPABASE_SERVICE_ROLE_KEY!,
    {
      cookies: {
        getAll() {
          return cookieStore.getAll();
        },
        setAll(cookiesToSet) {
          cookiesToSet.forEach(({ name, value, options }) => {
            cookieStore.set(name, value, options);
          });
        },
      },
    }
  );
}
```

### `lib/types/database.ts` - Type Definitions

```typescript
export interface User {
  id: string;
  email: string;
  created_at: string;
  updated_at: string;
}

export interface Book {
  id: string;
  user_id: string;
  title: string;
  author: string;
  total_pages: number;
  file_path: string;
  cover_url?: string;
  uploaded_at: string;
  created_at: string;
}

export interface Bookmark {
  id: string;
  user_id: string;
  book_id: string;
  page_number: number;
  last_read_at: string;
  created_at: string;
  updated_at: string;
}

export interface ReadingSession {
  id: string;
  user_id: string;
  book_id: string;
  current_page: number;
  pages_read_in_session: number;
  started_at: string;
  ended_at: string;
  created_at: string;
}

export interface DailyStats {
  id: string;
  user_id: string;
  date: string; // YYYY-MM-DD
  pages_read: number;
  sessions_count: number;
  created_at: string;
}

export interface Streak {
  id: string;
  user_id: string;
  current_streak: number;
  longest_streak: number;
  last_read_date: string;
  created_at: string;
  updated_at: string;
}
```

### `lib/constants/quotes.ts` - Motivational Quotes

```typescript
export interface Quote {
  text: string;
  author: string;
  category: 'action' | 'consistency' | 'habits' | 'learning' | 'growth';
}

export const QUOTES: Quote[] = [
  {
    text: 'The secret of getting ahead is getting started.',
    author: 'Mark Twain',
    category: 'action',
  },
  {
    text: 'Consistency beats intensity.',
    author: 'Unknown',
    category: 'consistency',
  },
  {
    text: 'We are what we repeatedly do. Excellence, then, is not an act, but a habit.',
    author: 'Aristotle',
    category: 'habits',
  },
  {
    text: 'The more that you read, the more things you will know.',
    author: 'Dr. Seuss',
    category: 'learning',
  },
  {
    text: 'Knowledge is power.',
    author: 'Francis Bacon',
    category: 'learning',
  },
  {
    text: 'A reader lives a thousand lives before he dies.',
    author: 'George R.R. Martin',
    category: 'growth',
  },
  {
    text: 'The brain does not come in the world fully formed. It continues to grow.',
    author: 'Paul D. MacLean',
    category: 'growth',
  },
  {
    text: 'Small progress is still progress.',
    author: 'Unknown',
    category: 'consistency',
  },
];

export function getTodayQuote(): Quote {
  // Deterministic: same quote for all users on the same day
  const today = new Date().toISOString().split('T')[0];
  const hash = today
    .split('')
    .reduce((acc, char) => acc + char.charCodeAt(0), 0);

  const index = hash % QUOTES.length;
  return QUOTES[index];
}
```

---

## 3. AUTHENTICATION COMPONENTS

### `components/auth/LoginForm.tsx`

```typescript
'use client';

import { useState } from 'react';
import { useRouter } from 'next/navigation';
import { supabase } from '@/lib/supabase/client';
import toast from 'react-hot-toast';

export function LoginForm() {
  const router = useRouter();
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);

  async function handleLogin(e: React.FormEvent) {
    e.preventDefault();
    setLoading(true);

    try {
      const { error } = await supabase.auth.signInWithPassword({
        email,
        password,
      });

      if (error) throw error;

      toast.success('Welcome back!');
      router.push('/dashboard');
    } catch (error: any) {
      toast.error(error.message);
    } finally {
      setLoading(false);
    }
  }

  return (
    <form onSubmit={handleLogin} className="space-y-4 w-full max-w-md">
      <div>
        <label className="block text-sm font-medium mb-2">Email</label>
        <input
          type="email"
          value={email}
          onChange={(e) => setEmail(e.target.value)}
          required
          className="w-full px-4 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
          placeholder="you@example.com"
        />
      </div>

      <div>
        <label className="block text-sm font-medium mb-2">Password</label>
        <input
          type="password"
          value={password}
          onChange={(e) => setPassword(e.target.value)}
          required
          className="w-full px-4 py-2 border rounded-lg focus:outline-none focus:ring-2 focus:ring-blue-500"
          placeholder="••••••••"
        />
      </div>

      <button
        type="submit"
        disabled={loading}
        className="w-full bg-blue-500 text-white py-2 rounded-lg font-medium hover:bg-blue-600 disabled:opacity-50"
      >
        {loading ? 'Signing in...' : 'Sign In'}
      </button>

      <p className="text-center text-sm">
        Don't have an account?{' '}
        <a href="/signup" className="text-blue-500 hover:underline">
          Sign up
        </a>
      </p>
    </form>
  );
}
```

### `components/auth/ProtectedRoute.tsx`

```typescript
'use client';

import { useEffect, useState } from 'react';
import { useRouter } from 'next/navigation';
import { supabase } from '@/lib/supabase/client';

export function ProtectedRoute({ children }: { children: React.ReactNode }) {
  const router = useRouter();
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    async function checkAuth() {
      const { data: { user } } = await supabase.auth.getUser();
      
      if (!user) {
        router.push('/login');
        return;
      }
      
      setLoading(false);
    }

    checkAuth();
  }, [router]);

  if (loading) {
    return <div className="flex items-center justify-center min-h-screen">Loading...</div>;
  }

  return <>{children}</>;
}
```

---

## 4. READING INTERFACE COMPONENTS

### `components/reading/PDFViewer.tsx`

```typescript
'use client';

import { useState, useEffect } from 'react';
import { Document, Page, pdfjs } from 'react-pdf';
import { useReadingSession } from '@/lib/hooks/useReadingSession';
import { useBookmark } from '@/lib/hooks/useBookmark';
import toast from 'react-hot-toast';

pdfjs.GlobalWorkerOptions.workerSrc = `//cdnjs.cloudflare.com/ajax/libs/pdf.js/${pdfjs.version}/pdf.worker.min.js`;

interface PDFViewerProps {
  bookId: string;
  pdfUrl: string;
  totalPages: number;
  title: string;
}

export function PDFViewer({ bookId, pdfUrl, totalPages, title }: PDFViewerProps) {
  const [currentPage, setCurrentPage] = useState(1);
  const [scale, setScale] = useState(1);
  const [isDarkMode, setIsDarkMode] = useState(false);
  
  const { saveBookmark, getLastBookmark } = useBookmark();
  const { trackPageChange } = useReadingSession(bookId);

  // Load last bookmark on mount
  useEffect(() => {
    async function loadBookmark() {
      try {
        const lastPage = await getLastBookmark(bookId);
        setCurrentPage(Math.min(lastPage, totalPages));
      } catch (error) {
        console.error('Failed to load bookmark:', error);
      }
    }

    loadBookmark();
  }, [bookId]);

  // Auto-save bookmark every 30 seconds
  useEffect(() => {
    const interval = setInterval(() => {
      saveBookmark(bookId, currentPage);
    }, 30000);

    return () => clearInterval(interval);
  }, [bookId, currentPage, saveBookmark]);

  // Save on blur (when user switches windows)
  useEffect(() => {
    const handleBlur = () => {
      saveBookmark(bookId, currentPage);
    };

    window.addEventListener('blur', handleBlur);
    return () => window.removeEventListener('blur', handleBlur);
  }, [bookId, currentPage, saveBookmark]);

  const handlePreviousPage = () => {
    if (currentPage > 1) {
      const newPage = currentPage - 1;
      setCurrentPage(newPage);
      trackPageChange(newPage);
    }
  };

  const handleNextPage = () => {
    if (currentPage < totalPages) {
      const newPage = currentPage + 1;
      setCurrentPage(newPage);
      trackPageChange(newPage);
    }
  };

  const handlePageJump = (page: number) => {
    if (page >= 1 && page <= totalPages) {
      setCurrentPage(page);
      trackPageChange(page);
    } else {
      toast.error(`Page must be between 1 and ${totalPages}`);
    }
  };

  return (
    <div className={isDarkMode ? 'bg-gray-900 text-white' : 'bg-white'}>
      {/* Header */}
      <div className="sticky top-0 border-b px-4 py-3 flex justify-between items-center">
        <div>
          <h2 className="font-semibold">{title}</h2>
          <p className="text-sm text-gray-500">
            Page {currentPage} of {totalPages}
          </p>
        </div>
        <button
          onClick={() => setIsDarkMode(!isDarkMode)}
          className="p-2 rounded-lg hover:bg-gray-100 dark:hover:bg-gray-800"
        >
          {isDarkMode ? '☀️' : '🌙'}
        </button>
      </div>

      {/* PDF Display */}
      <div className="flex justify-center p-4 overflow-auto" style={{ maxHeight: 'calc(100vh - 200px)' }}>
        <div style={{ filter: isDarkMode ? 'invert(0.9)' : 'none' }}>
          <Document file={pdfUrl}>
            <Page
              pageNumber={currentPage}
              scale={scale}
              className="shadow-lg"
            />
          </Document>
        </div>
      </div>

      {/* Progress Bar */}
      <div className="px-4 py-2">
        <div className="w-full bg-gray-200 rounded-full h-2">
          <div
            className="bg-blue-500 h-2 rounded-full transition-all"
            style={{ width: `${(currentPage / totalPages) * 100}%` }}
          />
        </div>
        <p className="text-sm text-center mt-1 text-gray-600">
          {Math.round((currentPage / totalPages) * 100)}% Complete
        </p>
      </div>

      {/* Controls */}
      <div className="border-t px-4 py-3 flex justify-between items-center gap-2">
        <button
          onClick={handlePreviousPage}
          disabled={currentPage === 1}
          className="px-4 py-2 bg-gray-200 rounded-lg disabled:opacity-50"
        >
          ← Previous
        </button>

        <div className="flex items-center gap-2">
          <input
            type="number"
            min="1"
            max={totalPages}
            value={currentPage}
            onChange={(e) => handlePageJump(Number(e.target.value))}
            className="w-16 px-2 py-1 border rounded text-center"
          />
          <span className="text-sm">of {totalPages}</span>
        </div>

        <button
          onClick={handleNextPage}
          disabled={currentPage === totalPages}
          className="px-4 py-2 bg-blue-500 text-white rounded-lg disabled:opacity-50"
        >
          Next →
        </button>
      </div>
    </div>
  );
}
```

### `components/reading/ProgressBar.tsx`

```typescript
'use client';

interface ProgressBarProps {
  currentPage: number;
  totalPages: number;
}

export function ProgressBar({ currentPage, totalPages }: ProgressBarProps) {
  const percentage = Math.round((currentPage / totalPages) * 100);

  return (
    <div className="w-full">
      <div className="flex justify-between text-sm text-gray-600 mb-2">
        <span>Progress</span>
        <span>{percentage}%</span>
      </div>
      <div className="w-full bg-gray-200 rounded-full h-2 overflow-hidden">
        <div
          className="bg-gradient-to-r from-blue-500 to-blue-600 h-2 transition-all duration-300"
          style={{ width: `${percentage}%` }}
        />
      </div>
    </div>
  );
}
```

---

## 5. DASHBOARD COMPONENTS

### `components/dashboard/ContinueReading.tsx`

```typescript
'use client';

import { useEffect, useState } from 'react';
import Link from 'next/link';
import { Book, Bookmark } from '@/lib/types/database';
import { supabase } from '@/lib/supabase/client';

export function ContinueReading() {
  const [lastBook, setLastBook] = useState<(Book & { bookmark: Bookmark }) | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    async function fetchLastBook() {
      try {
        const { data: bookmarks, error } = await supabase
          .from('bookmarks')
          .select(`
            *,
            book:books(*)
          `)
          .order('last_read_at', { ascending: false })
          .limit(1);

        if (error) throw error;

        if (bookmarks && bookmarks[0]) {
          setLastBook(bookmarks[0] as any);
        }
      } catch (error) {
        console.error('Failed to fetch last book:', error);
      } finally {
        setLoading(false);
      }
    }

    fetchLastBook();
  }, []);

  if (loading) return <div>Loading...</div>;
  if (!lastBook) {
    return (
      <div className="p-6 bg-gradient-to-br from-blue-50 to-indigo-50 rounded-xl border-2 border-blue-200 text-center">
        <p className="text-gray-600 mb-4">No books yet. Upload your first ebook to get started!</p>
        <Link
          href="/library"
          className="inline-block bg-blue-500 text-white px-6 py-2 rounded-lg hover:bg-blue-600"
        >
          Browse Library
        </Link>
      </div>
    );
  }

  const { book, page_number } = lastBook;
  const progressPercent = Math.round((page_number / book.total_pages) * 100);

  return (
    <Link href={`/book/${book.id}`}>
      <div className="p-6 bg-gradient-to-br from-blue-50 to-indigo-50 rounded-xl border-2 border-blue-200 hover:shadow-lg transition-shadow cursor-pointer">
        <div className="flex justify-between items-start mb-4">
          <div>
            <p className="text-sm text-gray-600 font-medium">Continue Reading</p>
            <h3 className="text-2xl font-bold text-gray-900">{book.title}</h3>
            <p className="text-gray-600">{book.author}</p>
          </div>
          <span className="text-3xl">▶️</span>
        </div>

        <div className="mb-3">
          <div className="flex justify-between text-sm mb-1">
            <span>Page {page_number}</span>
            <span>{progressPercent}%</span>
          </div>
          <div className="w-full bg-gray-300 rounded-full h-2">
            <div
              className="bg-blue-500 h-2 rounded-full"
              style={{ width: `${progressPercent}%` }}
            />
          </div>
        </div>

        <p className="text-sm text-gray-600">Pick up where you left off</p>
      </div>
    </Link>
  );
}
```

### `components/dashboard/DailyQuote.tsx`

```typescript
'use client';

import { useMemo } from 'react';
import { getTodayQuote } from '@/lib/constants/quotes';

export function DailyQuote() {
  const quote = useMemo(() => getTodayQuote(), []);

  return (
    <div className="p-6 bg-gradient-to-br from-amber-50 to-orange-50 rounded-xl border-2 border-amber-200">
      <p className="text-gray-700 italic text-lg mb-3">"{quote.text}"</p>
      <p className="text-right text-sm text-gray-600">— {quote.author}</p>
    </div>
  );
}
```

### `components/dashboard/StreakCounter.tsx`

```typescript
'use client';

import { useEffect, useState } from 'react';
import { supabase } from '@/lib/supabase/client';
import { Streak } from '@/lib/types/database';

export function StreakCounter() {
  const [streak, setStreak] = useState<Streak | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    async function fetchStreak() {
      try {
        const { data, error } = await supabase
          .from('streaks')
          .select('*')
          .single();

        if (error && error.code !== 'PGRST116') throw error; // PGRST116 = not found
        
        setStreak(data);
      } catch (error) {
        console.error('Failed to fetch streak:', error);
      } finally {
        setLoading(false);
      }
    }

    fetchStreak();
  }, []);

  if (loading) return <div>Loading...</div>;

  const currentStreak = streak?.current_streak ?? 0;

  return (
    <div className="p-6 bg-gradient-to-br from-red-50 to-pink-50 rounded-xl border-2 border-red-200">
      <div className="flex items-center justify-between mb-4">
        <h3 className="text-xl font-bold">Your Streak</h3>
        <span className="text-4xl">🔥</span>
      </div>

      <p className="text-4xl font-bold text-red-600 mb-2">{currentStreak}</p>
      <p className="text-gray-600 mb-4">consecutive days of reading</p>

      {/* Visual streak indicator (last 7 days) */}
      <div className="flex gap-1">
        {Array.from({ length: 7 }).map((_, i) => {
          const isActive = i < currentStreak;
          return (
            <div
              key={i}
              className={`w-8 h-8 rounded-full flex items-center justify-center text-sm font-bold ${
                isActive ? 'bg-red-500 text-white' : 'bg-gray-200 text-gray-400'
              }`}
            >
              {isActive ? '✅' : '○'}
            </div>
          );
        })}
      </div>

      {streak?.longest_streak && (
        <p className="text-sm text-gray-600 mt-4">
          Longest streak: {streak.longest_streak} days
        </p>
      )}
    </div>
  );
}
```

---

## 6. ANALYTICS COMPONENTS

### `components/analytics/WeeklyChart.tsx`

```typescript
'use client';

import { useEffect, useState } from 'react';
import { BarChart, Bar, XAxis, YAxis, CartesianGrid, Tooltip, ResponsiveContainer } from 'recharts';
import { supabase } from '@/lib/supabase/client';

interface ChartData {
  day: string;
  pages: number;
}

export function WeeklyChart() {
  const [data, setData] = useState<ChartData[]>([]);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    async function fetchWeeklyData() {
      try {
        const today = new Date();
        const weekStart = new Date(today.setDate(today.getDate() - today.getDay()));
        const weekStartStr = weekStart.toISOString().split('T')[0];

        const { data: stats, error } = await supabase
          .from('daily_stats')
          .select('date, pages_read')
          .gte('date', weekStartStr)
          .order('date', { ascending: true });

        if (error) throw error;

        const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        const chartData: ChartData[] = [];

        for (let i = 0; i < 7; i++) {
          const date = new Date(weekStart);
          date.setDate(date.getDate() + i);
          const dateStr = date.toISOString().split('T')[0];

          const stat = stats?.find(s => s.date === dateStr);
          chartData.push({
            day: days[i],
            pages: stat?.pages_read ?? 0,
          });
        }

        setData(chartData);
      } catch (error) {
        console.error('Failed to fetch weekly data:', error);
      } finally {
        setLoading(false);
      }
    }

    fetchWeeklyData();
  }, []);

  if (loading) return <div>Loading chart...</div>;

  return (
    <div className="w-full h-80 bg-white rounded-xl border p-4">
      <h3 className="text-lg font-semibold mb-4">Pages Read This Week</h3>
      <ResponsiveContainer width="100%" height="100%">
        <BarChart data={data}>
          <CartesianGrid strokeDasharray="3 3" />
          <XAxis dataKey="day" />
          <YAxis />
          <Tooltip />
          <Bar dataKey="pages" fill="#3b82f6" radius={[8, 8, 0, 0]} />
        </BarChart>
      </ResponsiveContainer>
    </div>
  );
}
```

### `components/analytics/StatCard.tsx`

```typescript
'use client';

interface StatCardProps {
  label: string;
  value: string | number;
  icon: string;
  trend?: string;
}

export function StatCard({ label, value, icon, trend }: StatCardProps) {
  return (
    <div className="p-6 bg-white rounded-xl border hover:shadow-lg transition-shadow">
      <div className="flex items-start justify-between mb-3">
        <span className="text-3xl">{icon}</span>
        {trend && <span className={trend.includes('↑') ? 'text-green-600' : 'text-red-600'}>{trend}</span>}
      </div>
      <p className="text-gray-600 text-sm mb-1">{label}</p>
      <p className="text-3xl font-bold text-gray-900">{value}</p>
    </div>
  );
}
```

---

## 7. CUSTOM HOOKS

### `lib/hooks/useAuth.ts`

```typescript
'use client';

import { useEffect, useState } from 'react';
import { supabase } from '@/lib/supabase/client';
import { User } from '@supabase/auth-js';

export function useAuth() {
  const [user, setUser] = useState<User | null>(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    async function getUser() {
      const { data: { user } } = await supabase.auth.getUser();
      setUser(user);
      setLoading(false);
    }

    getUser();

    const { data: { subscription } } = supabase.auth.onAuthStateChange((_, session) => {
      setUser(session?.user ?? null);
    });

    return () => subscription?.unsubscribe();
  }, []);

  async function logout() {
    await supabase.auth.signOut();
    setUser(null);
  }

  return { user, loading, logout };
}
```

### `lib/hooks/useBookmark.ts`

```typescript
'use client';

import { supabase } from '@/lib/supabase/client';

export function useBookmark() {
  async function saveBookmark(bookId: string, pageNumber: number) {
    const { data: { user } } = await supabase.auth.getUser();
    if (!user) return;

    const { error } = await supabase.from('bookmarks').upsert({
      user_id: user.id,
      book_id: bookId,
      page_number: pageNumber,
      last_read_at: new Date().toISOString(),
    });

    if (error) console.error('Failed to save bookmark:', error);
  }

  async function getLastBookmark(bookId: string): Promise<number> {
    const { data, error } = await supabase
      .from('bookmarks')
      .select('page_number')
      .eq('book_id', bookId)
      .single();

    if (error && error.code !== 'PGRST116') console.error(error);
    return data?.page_number ?? 1;
  }

  return { saveBookmark, getLastBookmark };
}
```

### `lib/hooks/useReadingSession.ts`

```typescript
'use client';

import { useEffect, useRef } from 'react';
import { supabase } from '@/lib/supabase/client';

export function useReadingSession(bookId: string) {
  const sessionRef = useRef({
    startPage: 1,
    currentPage: 1,
    startTime: new Date(),
  });

  useEffect(() => {
    sessionRef.current.startTime = new Date();

    return () => {
      // Save session on unmount
      endSession();
    };
  }, [bookId]);

  function trackPageChange(newPage: number) {
    sessionRef.current.currentPage = newPage;
  }

  async function endSession() {
    const { startPage, currentPage, startTime } = sessionRef.current;
    const pagesRead = Math.max(0, currentPage - startPage);

    if (pagesRead === 0) return;

    const { data: { user } } = await supabase.auth.getUser();
    if (!user) return;

    // Save reading session
    await supabase.from('reading_sessions').insert({
      user_id: user.id,
      book_id: bookId,
      current_page: currentPage,
      pages_read_in_session: pagesRead,
      started_at: startTime.toISOString(),
      ended_at: new Date().toISOString(),
    });

    // Update daily stats
    const today = new Date().toISOString().split('T')[0];
    const { data: existingStat } = await supabase
      .from('daily_stats')
      .select('pages_read')
      .eq('user_id', user.id)
      .eq('date', today)
      .single();

    await supabase.from('daily_stats').upsert({
      user_id: user.id,
      date: today,
      pages_read: (existingStat?.pages_read ?? 0) + pagesRead,
      sessions_count: (existingStat ? 1 : 0) + 1,
    });

    // Trigger streak recalculation
    await fetch('/api/stats/streak', { method: 'POST' });
  }

  return { trackPageChange };
}
```

---

## 8. API ROUTE EXAMPLES

### `app/api/bookmarks/route.ts` - Bookmark Endpoints

```typescript
import { createClient } from '@/lib/supabase/server';
import { NextRequest, NextResponse } from 'next/server';

export async function GET(request: NextRequest) {
  const supabase = await createClient();
  const bookId = request.nextUrl.searchParams.get('book_id');

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });

  const { data, error } = await supabase
    .from('bookmarks')
    .select('*')
    .eq('user_id', user.id)
    .eq('book_id', bookId)
    .single();

  if (error && error.code !== 'PGRST116') {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }

  return NextResponse.json(data || { page_number: 1 });
}

export async function POST(request: NextRequest) {
  const supabase = await createClient();
  const { book_id, page_number, last_read_at } = await request.json();

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });

  const { data, error } = await supabase.from('bookmarks').upsert({
    user_id: user.id,
    book_id,
    page_number,
    last_read_at,
  });

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }

  return NextResponse.json(data);
}
```

### `app/api/stats/streak/route.ts` - Streak Calculation

```typescript
import { createClient } from '@/lib/supabase/server';
import { NextResponse } from 'next/server';

export async function POST() {
  const supabase = await createClient();

  const { data: { user } } = await supabase.auth.getUser();
  if (!user) return NextResponse.json({ error: 'Unauthorized' }, { status: 401 });

  // Fetch all daily stats for user
  const { data: stats } = await supabase
    .from('daily_stats')
    .select('date, pages_read')
    .eq('user_id', user.id)
    .order('date', { ascending: false })
    .limit(100);

  let currentStreak = 0;
  let longestStreak = 0;
  let tempStreak = 0;
  const today = new Date().toISOString().split('T')[0];

  if (stats) {
    for (let i = 0; i < stats.length; i++) {
      const stat = stats[i];
      const prevDate = i > 0 ? stats[i - 1].date : null;

      if (stat.pages_read > 0) {
        tempStreak++;

        if (prevDate) {
          const curr = new Date(stat.date);
          const prev = new Date(prevDate);
          const diffDays = (prev.getTime() - curr.getTime()) / (1000 * 60 * 60 * 24);

          if (diffDays !== 1) {
            longestStreak = Math.max(longestStreak, tempStreak);
            tempStreak = 0;
          }
        }
      } else {
        if (new Date(stat.date) < new Date(today)) {
          longestStreak = Math.max(longestStreak, tempStreak);
          tempStreak = 0;
        }
      }
    }
  }

  currentStreak = tempStreak;
  longestStreak = Math.max(longestStreak, tempStreak);

  // Update streaks table
  const { error } = await supabase.from('streaks').upsert({
    user_id: user.id,
    current_streak: currentStreak,
    longest_streak: longestStreak,
    last_read_date: today,
  });

  if (error) {
    return NextResponse.json({ error: error.message }, { status: 500 });
  }

  return NextResponse.json({ currentStreak, longestStreak });
}
```

---

## 9. DATABASE SCHEMA (PostgreSQL)

```sql
-- Enable pgcrypto for UUID generation
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- Books table
CREATE TABLE IF NOT EXISTS books (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  title VARCHAR(255) NOT NULL,
  author VARCHAR(255),
  total_pages INT NOT NULL,
  file_path VARCHAR(500) NOT NULL,
  cover_url VARCHAR(500),
  uploaded_at TIMESTAMP DEFAULT NOW(),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(user_id, file_path)
);

-- Bookmarks table
CREATE TABLE IF NOT EXISTS bookmarks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  book_id UUID REFERENCES books(id) ON DELETE CASCADE NOT NULL,
  page_number INT NOT NULL DEFAULT 1,
  last_read_at TIMESTAMP DEFAULT NOW(),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(user_id, book_id)
);

-- Reading sessions table
CREATE TABLE IF NOT EXISTS reading_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  book_id UUID REFERENCES books(id) ON DELETE CASCADE NOT NULL,
  current_page INT NOT NULL,
  pages_read_in_session INT NOT NULL,
  started_at TIMESTAMP NOT NULL,
  ended_at TIMESTAMP NOT NULL,
  created_at TIMESTAMP DEFAULT NOW()
);

-- Daily stats table
CREATE TABLE IF NOT EXISTS daily_stats (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  date DATE NOT NULL,
  pages_read INT DEFAULT 0,
  sessions_count INT DEFAULT 0,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(user_id, date)
);

-- Streaks table
CREATE TABLE IF NOT EXISTS streaks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  current_streak INT DEFAULT 0,
  longest_streak INT DEFAULT 0,
  last_read_date DATE,
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  UNIQUE(user_id)
);

-- Enable Row-Level Security
ALTER TABLE books ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookmarks ENABLE ROW LEVEL SECURITY;
ALTER TABLE reading_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_stats ENABLE ROW LEVEL SECURITY;
ALTER TABLE streaks ENABLE ROW LEVEL SECURITY;

-- RLS Policies
CREATE POLICY "Users can view their own books"
  ON books FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own books"
  ON books FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own books"
  ON books FOR UPDATE
  USING (auth.uid() = user_id);

CREATE POLICY "Users can delete their own books"
  ON books FOR DELETE
  USING (auth.uid() = user_id);

-- Similar policies for other tables...
CREATE POLICY "Users can view their own bookmarks"
  ON bookmarks FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can manage their own bookmarks"
  ON bookmarks FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own bookmarks"
  ON bookmarks FOR UPDATE
  USING (auth.uid() = user_id);

-- Indexes for performance
CREATE INDEX idx_books_user_id ON books(user_id);
CREATE INDEX idx_bookmarks_user_id ON bookmarks(user_id);
CREATE INDEX idx_bookmarks_book_id ON bookmarks(book_id);
CREATE INDEX idx_reading_sessions_user_id ON reading_sessions(user_id);
CREATE INDEX idx_reading_sessions_created ON reading_sessions(created_at);
CREATE INDEX idx_daily_stats_user_date ON daily_stats(user_id, date);
CREATE INDEX idx_streaks_user_id ON streaks(user_id);
```

---

## 10. ENVIRONMENT SETUP

### `.env.example`

```bash
# Supabase
NEXT_PUBLIC_SUPABASE_URL=https://your-project.supabase.co
NEXT_PUBLIC_SUPABASE_ANON_KEY=your-anon-key
SUPABASE_SERVICE_ROLE_KEY=your-service-key

# API
NEXT_PUBLIC_API_URL=http://localhost:3000

# Features
NEXT_PUBLIC_ENABLE_ANALYTICS=true
NEXT_PUBLIC_ENABLE_OFFLINE=false
```

### Vercel Deployment

```bash
# Add to Vercel secrets
vercel env add NEXT_PUBLIC_SUPABASE_URL
vercel env add NEXT_PUBLIC_SUPABASE_ANON_KEY
vercel env add SUPABASE_SERVICE_ROLE_KEY

# Deploy
vercel deploy --prod
```

---

## Summary

This implementation guide provides all the foundational code to launch ReadFlow. Start with:

1. ✅ Set up Next.js project
2. ✅ Create Supabase project & configure auth
3. ✅ Run database migrations
4. ✅ Implement auth components
5. ✅ Build PDF viewer with bookmarking
6. ✅ Create dashboard & stats pages
7. ✅ Deploy to Vercel

All code is TypeScript-ready, production-safe, and follows React best practices.
