# Study Companion — Backend Setup Guide

This walks you through setting up the Supabase backend from scratch. No engineering experience required.

---

## Step 1: Create a Supabase Project

1. Go to [supabase.com](https://supabase.com) and sign up (free tier works)
2. Click **"New Project"**
3. Fill in:
   - **Name:** `study-companion` (or whatever you want)
   - **Database Password:** pick something strong and save it somewhere safe
   - **Region:** choose the one closest to your users (e.g., US East for US students)
4. Click **"Create new project"** — it takes ~2 minutes to provision

## Step 2: Run the Database Migration

This creates all the tables, security rules, and functions your app needs.

1. In your Supabase dashboard, click **"SQL Editor"** in the left sidebar
2. Click **"New query"**
3. Open the file `supabase/migrations/00001_initial_schema.sql` from this repo
4. Copy the **entire contents** and paste it into the SQL editor
5. Click **"Run"** (the play button)
6. You should see "Success. No rows returned" — that means it worked

**To verify:** Click "Table Editor" in the sidebar. You should see all these tables:
- schools, profiles, courses, course_enrollments
- materials, topic_groups, topics, topic_materials, topic_connections
- study_states, summaries, summary_topics
- flashcard_sets, flashcards, flashcard_attempts
- quizzes, quiz_questions, quiz_answers
- exam_prep_packets, chat_conversations, chat_messages
- community_signals, usage_tracking

## Step 3: Set Up Authentication

1. In the sidebar, click **"Authentication"** → **"Providers"**
2. **Email** should already be enabled (it is by default)
3. To add **Google OAuth:**
   - Go to [console.cloud.google.com](https://console.cloud.google.com)
   - Create a new project (or use an existing one)
   - Go to **APIs & Services** → **Credentials**
   - Click **"Create Credentials"** → **"OAuth Client ID"**
   - Application type: **Web application**
   - Authorized redirect URI: `https://YOUR-PROJECT-REF.supabase.co/auth/v1/callback`
     (find your project ref in Supabase Settings → General)
   - Copy the **Client ID** and **Client Secret**
   - Back in Supabase: Authentication → Providers → Google → paste them in → Save

## Step 4: Get Your API Keys

You'll need these to connect your frontend to Supabase.

1. In Supabase, go to **Settings** → **API**
2. Copy these two values:
   - **Project URL** — looks like `https://abcdefgh.supabase.co`
   - **anon/public key** — a long string starting with `eyJ...`
3. You'll put these in your frontend's `.env` file (see Step 6)

## Step 5: Seed a School (Optional but Helpful)

To test, you can manually add UC Berkeley as a school:

1. Go to **SQL Editor** → **New query**
2. Run:
```sql
INSERT INTO public.schools (name, email_domain)
VALUES ('UC Berkeley', 'berkeley.edu');
```

The `handle_new_user` trigger will also auto-create schools when users sign up, but having one pre-seeded is helpful for testing.

## Step 6: Connect Your Frontend

In your frontend project, create a `.env` file (or `.env.local` depending on your framework):

```
VITE_SUPABASE_URL=https://YOUR-PROJECT-REF.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-key-here
```

Then install the Supabase client library:

```bash
npm install @supabase/supabase-js
```

The client is already configured in `src/lib/supabase.ts` (see the file in this repo).

---

## How the Database Is Organized

Here's a plain-English explanation of every table and what it does:

### Core Identity
| Table | What it stores |
|-------|---------------|
| **schools** | Universities. Auto-detected from email domains (e.g., `berkeley.edu` → UC Berkeley) |
| **profiles** | User accounts. Name, email, school, subscription tier (free/pro) |

### Course Structure
| Table | What it stores |
|-------|---------------|
| **courses** | Each course: school + department + number + semester |
| **course_enrollments** | Which students are in which courses |
| **materials** | Uploaded files (PDFs, slides, etc.) and their processing status |

### Topic System (The Core of the Product)
| Table | What it stores |
|-------|---------------|
| **topic_groups** | Optional grouping into units/modules (e.g., "Unit 1: Chemistry of Life") |
| **topics** | Individual concepts extracted from materials (e.g., "Mitosis", "Enzyme Function") |
| **topic_materials** | Links between topics and the source materials they came from |
| **topic_connections** | Prerequisite/downstream relationships between topics |

### Study Tracking
| Table | What it stores |
|-------|---------------|
| **study_states** | Per-student, per-topic: covered / not covered / active |

### Generated Study Aids
| Table | What it stores |
|-------|---------------|
| **summaries** | AI-generated lecture/unit summaries with key takeaways |
| **summary_topics** | Which topics each summary covers |
| **flashcard_sets** | Named sets of flashcards scoped to topics |
| **flashcards** | Individual cards (front/back) within sets |
| **flashcard_attempts** | Student self-grading: got it / missed it |
| **quizzes** | Practice quizzes with score tracking |
| **quiz_questions** | Individual questions (MC or short answer) |
| **quiz_answers** | Student responses to quiz questions |
| **exam_prep_packets** | Full exam study guides with priority topics, reviews, practice Qs |

### Chat
| Table | What it stores |
|-------|---------------|
| **chat_conversations** | One conversation per student per course |
| **chat_messages** | Messages in each conversation (user + AI responses) |

### Community & Monetization
| Table | What it stores |
|-------|---------------|
| **community_signals** | Aggregated anonymous signals: trending, commonly difficult, frequently reviewed |
| **usage_tracking** | Tracks actions for free-tier limits (how many flashcards generated this month, etc.) |

---

## Security Model

Every table has **Row Level Security (RLS)** enabled. This means:

- Users can only see their own profile
- Users can only see courses at their school
- Users can only see materials/topics for courses they're enrolled in
- Study states, flashcards, quizzes, etc. are private to each user
- Community signals are read-only and anonymized
- The storage bucket for materials is private (no public URLs)

Nobody can see another student's study data, chat history, or quiz results.

---

## What Happens Automatically

- **When a user signs up:** A trigger creates their profile and auto-detects their school from their email domain
- **School creation:** If the email domain doesn't match an existing school, a new school record is created automatically

---

## Next Steps After Setup

Once the database is running, the main backend work is:

1. **Material processing pipeline** — When a file is uploaded, extract text (PDF parsing), then call an LLM to extract topics
2. **Study aid generation endpoints** — Edge Functions or API routes that call an LLM to generate flashcards, quizzes, summaries, exam prep
3. **Chat endpoint** — RAG pipeline: retrieve relevant material chunks, send to LLM with course context
4. **Community signal aggregation** — A scheduled function that computes trending/difficulty signals from activity data
