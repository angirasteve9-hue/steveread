-- ReadFlow Database Schema
-- Copy and paste this entire file into Supabase SQL Editor
-- This creates all tables, indexes, and Row-Level Security policies

-- ============================================
-- Enable Required Extensions
-- ============================================
CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- ============================================
-- 1. BOOKS TABLE
-- ============================================
-- Stores uploaded ebooks and their metadata

CREATE TABLE IF NOT EXISTS books (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  
  -- Book metadata
  title VARCHAR(255) NOT NULL,
  author VARCHAR(255),
  total_pages INT NOT NULL DEFAULT 0,
  
  -- File storage
  file_path VARCHAR(500) NOT NULL,  -- Path in Supabase storage
  cover_url VARCHAR(500),            -- Optional cover image URL
  
  -- Timestamps
  uploaded_at TIMESTAMP DEFAULT NOW(),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  
  -- Constraints
  CONSTRAINT valid_pages CHECK (total_pages > 0),
  UNIQUE(user_id, file_path)  -- Prevent duplicate uploads
);

-- Create indexes for fast queries
CREATE INDEX idx_books_user_id ON books(user_id);
CREATE INDEX idx_books_created_at ON books(created_at DESC);
CREATE INDEX idx_books_updated_at ON books(updated_at DESC);

-- ============================================
-- 2. BOOKMARKS TABLE
-- ============================================
-- Tracks the last page read for each book

CREATE TABLE IF NOT EXISTS bookmarks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  book_id UUID REFERENCES books(id) ON DELETE CASCADE NOT NULL,
  
  -- Reading position
  page_number INT NOT NULL DEFAULT 1,
  
  -- Timestamps
  last_read_at TIMESTAMP DEFAULT NOW(),
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  
  -- Constraints
  CONSTRAINT valid_page CHECK (page_number >= 1),
  UNIQUE(user_id, book_id)  -- One bookmark per book per user
);

CREATE INDEX idx_bookmarks_user_id ON bookmarks(user_id);
CREATE INDEX idx_bookmarks_book_id ON bookmarks(book_id);
CREATE INDEX idx_bookmarks_last_read_at ON bookmarks(last_read_at DESC);

-- ============================================
-- 3. READING SESSIONS TABLE
-- ============================================
-- Logs each reading session (when user reads)

CREATE TABLE IF NOT EXISTS reading_sessions (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  book_id UUID REFERENCES books(id) ON DELETE CASCADE NOT NULL,
  
  -- Session data
  current_page INT NOT NULL,
  pages_read_in_session INT NOT NULL DEFAULT 0,
  
  -- Session timestamps
  started_at TIMESTAMP NOT NULL,
  ended_at TIMESTAMP NOT NULL,
  
  created_at TIMESTAMP DEFAULT NOW(),
  
  -- Constraints
  CONSTRAINT valid_session_pages CHECK (pages_read_in_session >= 0),
  CONSTRAINT valid_session_duration CHECK (ended_at > started_at)
);

CREATE INDEX idx_reading_sessions_user_id ON reading_sessions(user_id);
CREATE INDEX idx_reading_sessions_book_id ON reading_sessions(book_id);
CREATE INDEX idx_reading_sessions_created_at ON reading_sessions(created_at DESC);
CREATE INDEX idx_reading_sessions_user_date ON reading_sessions(user_id, created_at DESC);

-- ============================================
-- 4. DAILY STATS TABLE
-- ============================================
-- Aggregated daily statistics (cached for performance)

CREATE TABLE IF NOT EXISTS daily_stats (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  
  -- Date (YYYY-MM-DD)
  date DATE NOT NULL,
  
  -- Daily metrics
  pages_read INT DEFAULT 0,
  sessions_count INT DEFAULT 0,
  
  -- Timestamps
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  
  -- Constraints
  CONSTRAINT valid_daily_pages CHECK (pages_read >= 0),
  CONSTRAINT valid_daily_sessions CHECK (sessions_count >= 0),
  UNIQUE(user_id, date)  -- One entry per user per day
);

CREATE INDEX idx_daily_stats_user_id ON daily_stats(user_id);
CREATE INDEX idx_daily_stats_date ON daily_stats(date DESC);
CREATE INDEX idx_daily_stats_user_date ON daily_stats(user_id, date DESC);

-- ============================================
-- 5. STREAKS TABLE
-- ============================================
-- Tracks reading streaks (consecutive days reading)

CREATE TABLE IF NOT EXISTS streaks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  user_id UUID REFERENCES auth.users(id) ON DELETE CASCADE NOT NULL,
  
  -- Streak metrics
  current_streak INT DEFAULT 0,
  longest_streak INT DEFAULT 0,
  last_read_date DATE,
  
  -- Timestamps
  created_at TIMESTAMP DEFAULT NOW(),
  updated_at TIMESTAMP DEFAULT NOW(),
  
  -- Constraints
  CONSTRAINT valid_streaks CHECK (current_streak >= 0 AND longest_streak >= 0),
  UNIQUE(user_id)  -- One streak record per user
);

CREATE INDEX idx_streaks_user_id ON streaks(user_id);
CREATE INDEX idx_streaks_current_streak ON streaks(current_streak DESC);

-- ============================================
-- ENABLE ROW LEVEL SECURITY
-- ============================================
-- Ensures users can only see their own data

ALTER TABLE books ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookmarks ENABLE ROW LEVEL SECURITY;
ALTER TABLE reading_sessions ENABLE ROW LEVEL SECURITY;
ALTER TABLE daily_stats ENABLE ROW LEVEL SECURITY;
ALTER TABLE streaks ENABLE ROW LEVEL SECURITY;

-- ============================================
-- ROW LEVEL SECURITY POLICIES FOR BOOKS
-- ============================================

CREATE POLICY "Users can view their own books"
  ON books FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own books"
  ON books FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own books"
  ON books FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own books"
  ON books FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- ROW LEVEL SECURITY POLICIES FOR BOOKMARKS
-- ============================================

CREATE POLICY "Users can view their own bookmarks"
  ON bookmarks FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own bookmarks"
  ON bookmarks FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own bookmarks"
  ON bookmarks FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own bookmarks"
  ON bookmarks FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- ROW LEVEL SECURITY POLICIES FOR READING SESSIONS
-- ============================================

CREATE POLICY "Users can view their own reading sessions"
  ON reading_sessions FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own reading sessions"
  ON reading_sessions FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users cannot update reading sessions (immutable)"
  ON reading_sessions FOR UPDATE
  USING (false);

CREATE POLICY "Users can delete their own reading sessions"
  ON reading_sessions FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- ROW LEVEL SECURITY POLICIES FOR DAILY STATS
-- ============================================

CREATE POLICY "Users can view their own daily stats"
  ON daily_stats FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own daily stats"
  ON daily_stats FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own daily stats"
  ON daily_stats FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own daily stats"
  ON daily_stats FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- ROW LEVEL SECURITY POLICIES FOR STREAKS
-- ============================================

CREATE POLICY "Users can view their own streaks"
  ON streaks FOR SELECT
  USING (auth.uid() = user_id);

CREATE POLICY "Users can insert their own streaks"
  ON streaks FOR INSERT
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can update their own streaks"
  ON streaks FOR UPDATE
  USING (auth.uid() = user_id)
  WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can delete their own streaks"
  ON streaks FOR DELETE
  USING (auth.uid() = user_id);

-- ============================================
-- HELPER FUNCTION: Update Timestamps
-- ============================================

CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- ============================================
-- TRIGGERS: Auto-update updated_at
-- ============================================

CREATE TRIGGER update_books_updated_at
  BEFORE UPDATE ON books
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_bookmarks_updated_at
  BEFORE UPDATE ON bookmarks
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_daily_stats_updated_at
  BEFORE UPDATE ON daily_stats
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_streaks_updated_at
  BEFORE UPDATE ON streaks
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at();

-- ============================================
-- HELPER FUNCTION: Initialize User Data
-- ============================================
-- Creates default streak record when user signs up

CREATE OR REPLACE FUNCTION initialize_user_on_signup()
RETURNS TRIGGER AS $$
BEGIN
  -- Create initial streak record
  INSERT INTO streaks (user_id, current_streak, longest_streak)
  VALUES (NEW.id, 0, 0)
  ON CONFLICT (user_id) DO NOTHING;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- This trigger assumes auth.users table exists
-- If using Supabase Auth, this is automatic
-- For custom implementation, adjust as needed

-- ============================================
-- VERIFICATION QUERIES
-- ============================================
-- Run these to verify setup is correct:

-- Check tables created:
-- SELECT tablename FROM pg_tables WHERE schemaname = 'public';

-- Check Row-Level Security enabled:
-- SELECT tablename, rowsecurity FROM pg_tables WHERE schemaname = 'public';

-- Check indexes:
-- SELECT indexname FROM pg_indexes WHERE schemaname = 'public';

-- ============================================
-- OPTIONAL: Sample Data for Testing
-- ============================================
-- UNCOMMENT BELOW TO ADD TEST DATA (local development only)

/*
-- Insert test book (requires active user session)
INSERT INTO books (user_id, title, author, total_pages, file_path)
VALUES (auth.uid(), 'Atomic Habits', 'James Clear', 280, 'atomic-habits.pdf');

-- Insert test bookmark
INSERT INTO bookmarks (user_id, book_id, page_number, last_read_at)
SELECT auth.uid(), id, 42, NOW()
FROM books
WHERE title = 'Atomic Habits';

-- Insert test reading session
INSERT INTO reading_sessions (user_id, book_id, current_page, pages_read_in_session, started_at, ended_at)
SELECT auth.uid(), id, 42, 10, NOW() - INTERVAL '1 hour', NOW()
FROM books
WHERE title = 'Atomic Habits';
*/

-- ============================================
-- END OF SCHEMA
-- ============================================
-- Schema is now ready for use!
-- Create Supabase Storage bucket: readflow-pdfs (private)
-- Then connect your Next.js app and you're ready to go!
