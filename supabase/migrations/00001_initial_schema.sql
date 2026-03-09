-- ============================================================================
-- Study Companion — Supabase Database Schema (V1 MVP)
-- ============================================================================
-- This migration creates the full database for the AI study companion.
-- Run this in your Supabase SQL Editor or via the Supabase CLI.
-- ============================================================================

-- Enable required extensions
create extension if not exists "uuid-ossp";
create extension if not exists "pg_trgm";  -- for fuzzy text search

-- ============================================================================
-- 1. SCHOOLS
-- Auto-detected from .edu email domains. One row per university.
-- ============================================================================
create table public.schools (
  id uuid primary key default uuid_generate_v4(),
  name text not null,                          -- e.g. "UC Berkeley"
  email_domain text not null unique,           -- e.g. "berkeley.edu"
  created_at timestamptz not null default now()
);

comment on table public.schools is 'Universities, auto-detected from .edu email domains';

-- ============================================================================
-- 2. PROFILES
-- Extends Supabase Auth. One row per user, created on signup.
-- ============================================================================
create table public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  full_name text not null,
  email text not null unique,
  school_id uuid not null references public.schools(id),
  subscription_tier text not null default 'free' check (subscription_tier in ('free', 'pro')),
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

comment on table public.profiles is 'User profiles, linked to Supabase Auth';

-- ============================================================================
-- 3. COURSES
-- The top-level entity. Scoped to a school + department + semester.
-- ============================================================================
create table public.courses (
  id uuid primary key default uuid_generate_v4(),
  school_id uuid not null references public.schools(id),
  department text not null,                    -- e.g. "Molecular & Cell Biology"
  course_number text not null,                 -- e.g. "MCB 100A"
  course_name text not null,                   -- e.g. "Biochemistry and Molecular Biology"
  semester text not null,                      -- e.g. "Fall 2026"
  created_by uuid references public.profiles(id),
  created_at timestamptz not null default now(),

  -- Prevent duplicate courses at the same school/semester
  unique (school_id, course_number, semester)
);

-- Index for fuzzy course search
create index idx_courses_search on public.courses using gin (
  (course_number || ' ' || course_name || ' ' || department) gin_trgm_ops
);

comment on table public.courses is 'Courses scoped to school + department + semester';

-- ============================================================================
-- 4. COURSE ENROLLMENTS
-- Junction table: which students are in which courses.
-- ============================================================================
create table public.course_enrollments (
  id uuid primary key default uuid_generate_v4(),
  course_id uuid not null references public.courses(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  enrolled_at timestamptz not null default now(),
  last_accessed_at timestamptz not null default now(),

  unique (course_id, user_id)
);

comment on table public.course_enrollments is 'Which students are enrolled in which courses';

-- ============================================================================
-- 5. MATERIALS
-- Raw files uploaded by students (syllabi, slides, notes, readings).
-- ============================================================================
create table public.materials (
  id uuid primary key default uuid_generate_v4(),
  course_id uuid not null references public.courses(id) on delete cascade,
  uploaded_by uuid not null references public.profiles(id),
  file_name text not null,
  file_path text not null,                     -- path in Supabase Storage
  file_type text not null check (file_type in ('pdf', 'docx', 'pptx', 'txt')),
  material_type text not null default 'other' check (
    material_type in ('syllabus', 'lecture_slides', 'notes', 'reading', 'study_guide', 'other')
  ),
  processing_status text not null default 'pending' check (
    processing_status in ('pending', 'processing', 'ready', 'failed')
  ),
  extracted_text text,                         -- full text extracted from file
  uploaded_at timestamptz not null default now()
);

comment on table public.materials is 'Uploaded course materials (PDFs, slides, etc.)';

-- ============================================================================
-- 6. TOPIC GROUPS
-- Optional grouping of topics into units/modules/chapters.
-- ============================================================================
create table public.topic_groups (
  id uuid primary key default uuid_generate_v4(),
  course_id uuid not null references public.courses(id) on delete cascade,
  name text not null,                          -- e.g. "Unit 1: The Chemistry of Life"
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

comment on table public.topic_groups is 'Optional grouping of topics into units/modules';

-- ============================================================================
-- 7. TOPICS
-- The atomic unit of the product. Discrete concepts extracted from materials.
-- ============================================================================
create table public.topics (
  id uuid primary key default uuid_generate_v4(),
  course_id uuid not null references public.courses(id) on delete cascade,
  group_id uuid references public.topic_groups(id) on delete set null,
  name text not null,                          -- e.g. "Mitosis"
  description text,                            -- brief AI-generated description
  sort_order integer not null default 0,
  created_at timestamptz not null default now()
);

comment on table public.topics is 'Discrete concepts extracted from course materials';

-- ============================================================================
-- 8. TOPIC ↔ MATERIAL LINKS
-- Which materials mention which topics.
-- ============================================================================
create table public.topic_materials (
  id uuid primary key default uuid_generate_v4(),
  topic_id uuid not null references public.topics(id) on delete cascade,
  material_id uuid not null references public.materials(id) on delete cascade,

  unique (topic_id, material_id)
);

comment on table public.topic_materials is 'Links between topics and their source materials';

-- ============================================================================
-- 9. TOPIC CONNECTIONS
-- Prerequisite / downstream relationships between topics.
-- ============================================================================
create table public.topic_connections (
  id uuid primary key default uuid_generate_v4(),
  source_topic_id uuid not null references public.topics(id) on delete cascade,
  target_topic_id uuid not null references public.topics(id) on delete cascade,
  relationship text not null default 'leads_to' check (
    relationship in ('builds_on', 'leads_to', 'related')
  ),

  unique (source_topic_id, target_topic_id)
);

comment on table public.topic_connections is 'Prerequisite and downstream relationships between topics';

-- ============================================================================
-- 10. STUDY STATE
-- Per-student, per-topic tracking. Has the student covered this topic?
-- ============================================================================
create table public.study_states (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  topic_id uuid not null references public.topics(id) on delete cascade,
  status text not null default 'not_covered' check (
    status in ('not_covered', 'active', 'covered')
  ),
  last_interaction_at timestamptz,
  updated_at timestamptz not null default now(),

  unique (user_id, topic_id)
);

comment on table public.study_states is 'Per-student, per-topic study progress tracking';

-- ============================================================================
-- 11. SUMMARIES
-- AI-generated lecture/unit summaries.
-- ============================================================================
create table public.summaries (
  id uuid primary key default uuid_generate_v4(),
  course_id uuid not null references public.courses(id) on delete cascade,
  title text not null,                         -- e.g. "Lecture 3: Cell Structure"
  need_to_know jsonb,                          -- array of key takeaway strings
  full_summary text not null,
  connections text,                            -- "builds on X, sets up Y"
  source_material_ids uuid[],                  -- references to materials
  generated_at timestamptz not null default now()
);

comment on table public.summaries is 'AI-generated lecture and unit summaries';

-- ============================================================================
-- 12. SUMMARY ↔ TOPIC LINKS
-- ============================================================================
create table public.summary_topics (
  id uuid primary key default uuid_generate_v4(),
  summary_id uuid not null references public.summaries(id) on delete cascade,
  topic_id uuid not null references public.topics(id) on delete cascade,

  unique (summary_id, topic_id)
);

-- ============================================================================
-- 13. FLASHCARD SETS
-- A generated set of flashcards scoped to topics/units.
-- ============================================================================
create table public.flashcard_sets (
  id uuid primary key default uuid_generate_v4(),
  course_id uuid not null references public.courses(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  name text not null,                          -- e.g. "Unit 2: Cell Structure"
  scope_description text,                      -- what topics/units this covers
  card_count integer not null default 0,
  last_studied_at timestamptz,
  created_at timestamptz not null default now()
);

comment on table public.flashcard_sets is 'Generated flashcard sets scoped to topics or units';

-- ============================================================================
-- 14. FLASHCARDS
-- Individual cards within a set.
-- ============================================================================
create table public.flashcards (
  id uuid primary key default uuid_generate_v4(),
  flashcard_set_id uuid not null references public.flashcard_sets(id) on delete cascade,
  topic_id uuid references public.topics(id) on delete set null,
  front_text text not null,
  back_text text not null,
  sort_order integer not null default 0,
  flagged boolean not null default false,      -- student flagged for review
  created_at timestamptz not null default now()
);

comment on table public.flashcards is 'Individual flashcards within a set';

-- ============================================================================
-- 15. FLASHCARD ATTEMPTS
-- Student self-grading on individual cards.
-- ============================================================================
create table public.flashcard_attempts (
  id uuid primary key default uuid_generate_v4(),
  flashcard_id uuid not null references public.flashcards(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  result text not null check (result in ('got_it', 'missed_it')),
  attempted_at timestamptz not null default now()
);

-- ============================================================================
-- 16. QUIZZES
-- Generated practice quizzes.
-- ============================================================================
create table public.quizzes (
  id uuid primary key default uuid_generate_v4(),
  course_id uuid not null references public.courses(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  name text,
  scope_description text,
  question_format text not null default 'mixed' check (
    question_format in ('multiple_choice', 'short_answer', 'mixed')
  ),
  score_correct integer,
  score_total integer,
  completed_at timestamptz,
  created_at timestamptz not null default now()
);

comment on table public.quizzes is 'Generated practice quizzes';

-- ============================================================================
-- 17. QUIZ QUESTIONS
-- Individual questions within a quiz.
-- ============================================================================
create table public.quiz_questions (
  id uuid primary key default uuid_generate_v4(),
  quiz_id uuid not null references public.quizzes(id) on delete cascade,
  topic_id uuid references public.topics(id) on delete set null,
  question_text text not null,
  question_type text not null check (question_type in ('multiple_choice', 'short_answer')),
  options jsonb,                               -- array of option strings (for MC)
  correct_answer_index integer,                -- index into options (for MC)
  sample_answer text,                          -- model answer (for short answer)
  explanation text,                            -- shown after answering
  sort_order integer not null default 0
);

-- ============================================================================
-- 18. QUIZ ANSWERS
-- Student responses to quiz questions.
-- ============================================================================
create table public.quiz_answers (
  id uuid primary key default uuid_generate_v4(),
  question_id uuid not null references public.quiz_questions(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  selected_option_index integer,               -- for MC
  text_answer text,                            -- for short answer
  is_correct boolean,
  answered_at timestamptz not null default now()
);

-- ============================================================================
-- 19. EXAM PREP PACKETS
-- Generated comprehensive study guides for exams.
-- ============================================================================
create table public.exam_prep_packets (
  id uuid primary key default uuid_generate_v4(),
  course_id uuid not null references public.courses(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  exam_name text not null,                     -- e.g. "Midterm 1"
  scope_description text,
  overview text,
  high_priority_topics jsonb,                  -- array of { topic, reason }
  topic_reviews jsonb,                         -- array of { topic, keyConcepts, commonMistakes, makeSureYouCan }
  practice_questions jsonb,                    -- array of question objects
  dont_forget jsonb,                           -- array of reminder strings
  generated_at timestamptz not null default now()
);

comment on table public.exam_prep_packets is 'Generated exam study guides';

-- ============================================================================
-- 20. CHAT CONVERSATIONS
-- Per-course chat history.
-- ============================================================================
create table public.chat_conversations (
  id uuid primary key default uuid_generate_v4(),
  course_id uuid not null references public.courses(id) on delete cascade,
  user_id uuid not null references public.profiles(id) on delete cascade,
  created_at timestamptz not null default now(),

  unique (course_id, user_id)
);

-- ============================================================================
-- 21. CHAT MESSAGES
-- Individual messages in a conversation.
-- ============================================================================
create table public.chat_messages (
  id uuid primary key default uuid_generate_v4(),
  conversation_id uuid not null references public.chat_conversations(id) on delete cascade,
  role text not null check (role in ('user', 'assistant')),
  content text not null,
  topic_id uuid references public.topics(id) on delete set null,  -- optional topic scope
  source_references jsonb,                     -- array of material/topic references in AI responses
  created_at timestamptz not null default now()
);

-- ============================================================================
-- 22. COMMUNITY SIGNALS (Aggregated)
-- Pre-computed anonymized activity metrics per topic.
-- ============================================================================
create table public.community_signals (
  id uuid primary key default uuid_generate_v4(),
  topic_id uuid not null references public.topics(id) on delete cascade,
  course_id uuid not null references public.courses(id) on delete cascade,
  signal_type text not null check (
    signal_type in ('trending', 'commonly_difficult', 'frequently_reviewed')
  ),
  strength numeric not null default 0,         -- 0-1 score for ranking
  question_count integer not null default 0,   -- number of chat questions
  study_session_count integer not null default 0,
  updated_at timestamptz not null default now(),

  unique (topic_id, signal_type)
);

comment on table public.community_signals is 'Aggregated anonymized study activity signals per topic';

-- ============================================================================
-- 23. USAGE TRACKING
-- Tracks study aid generation for free-tier limits.
-- ============================================================================
create table public.usage_tracking (
  id uuid primary key default uuid_generate_v4(),
  user_id uuid not null references public.profiles(id) on delete cascade,
  action_type text not null check (
    action_type in ('flashcard_generation', 'quiz_generation', 'summary_generation', 'exam_prep_generation', 'chat_message')
  ),
  course_id uuid references public.courses(id) on delete set null,
  created_at timestamptz not null default now()
);

-- Index for querying monthly usage
create index idx_usage_user_month on public.usage_tracking (user_id, created_at);

-- ============================================================================
-- INDEXES for common queries
-- ============================================================================
create index idx_enrollments_user on public.course_enrollments (user_id);
create index idx_enrollments_course on public.course_enrollments (course_id);
create index idx_materials_course on public.materials (course_id);
create index idx_topics_course on public.topics (course_id);
create index idx_topics_group on public.topics (group_id);
create index idx_study_states_user on public.study_states (user_id);
create index idx_study_states_topic on public.study_states (topic_id);
create index idx_flashcards_set on public.flashcards (flashcard_set_id);
create index idx_quiz_questions_quiz on public.quiz_questions (quiz_id);
create index idx_chat_messages_convo on public.chat_messages (conversation_id, created_at);
create index idx_community_signals_course on public.community_signals (course_id);

-- ============================================================================
-- ROW LEVEL SECURITY (RLS)
-- ============================================================================

-- Enable RLS on all tables
alter table public.profiles enable row level security;
alter table public.schools enable row level security;
alter table public.courses enable row level security;
alter table public.course_enrollments enable row level security;
alter table public.materials enable row level security;
alter table public.topic_groups enable row level security;
alter table public.topics enable row level security;
alter table public.topic_materials enable row level security;
alter table public.topic_connections enable row level security;
alter table public.study_states enable row level security;
alter table public.summaries enable row level security;
alter table public.summary_topics enable row level security;
alter table public.flashcard_sets enable row level security;
alter table public.flashcards enable row level security;
alter table public.flashcard_attempts enable row level security;
alter table public.quizzes enable row level security;
alter table public.quiz_questions enable row level security;
alter table public.quiz_answers enable row level security;
alter table public.exam_prep_packets enable row level security;
alter table public.chat_conversations enable row level security;
alter table public.chat_messages enable row level security;
alter table public.community_signals enable row level security;
alter table public.usage_tracking enable row level security;

-- ============================================================================
-- RLS POLICIES
-- ============================================================================

-- Schools: anyone can read (needed for signup)
create policy "Schools are viewable by everyone"
  on public.schools for select using (true);

-- Profiles: users can read/update their own profile
create policy "Users can view their own profile"
  on public.profiles for select using (auth.uid() = id);

create policy "Users can update their own profile"
  on public.profiles for update using (auth.uid() = id);

create policy "Users can insert their own profile"
  on public.profiles for insert with check (auth.uid() = id);

-- Courses: viewable by anyone at the same school, creatable by authenticated users
create policy "Courses viewable by school members"
  on public.courses for select using (
    school_id in (select school_id from public.profiles where id = auth.uid())
  );

create policy "Authenticated users can create courses"
  on public.courses for insert with check (auth.uid() is not null);

-- Enrollments: users can see enrollments for courses they're in, and manage their own
create policy "Users can view enrollments for their courses"
  on public.course_enrollments for select using (
    user_id = auth.uid()
    or course_id in (select course_id from public.course_enrollments where user_id = auth.uid())
  );

create policy "Users can enroll themselves"
  on public.course_enrollments for insert with check (user_id = auth.uid());

create policy "Users can update their own enrollment"
  on public.course_enrollments for update using (user_id = auth.uid());

-- Materials: viewable by course members
create policy "Materials viewable by course members"
  on public.materials for select using (
    course_id in (select course_id from public.course_enrollments where user_id = auth.uid())
  );

create policy "Course members can upload materials"
  on public.materials for insert with check (
    course_id in (select course_id from public.course_enrollments where user_id = auth.uid())
  );

-- Topics, topic_groups, topic_materials, topic_connections: viewable by course members
create policy "Topic groups viewable by course members"
  on public.topic_groups for select using (
    course_id in (select course_id from public.course_enrollments where user_id = auth.uid())
  );

create policy "Topics viewable by course members"
  on public.topics for select using (
    course_id in (select course_id from public.course_enrollments where user_id = auth.uid())
  );

create policy "Topic materials viewable by course members"
  on public.topic_materials for select using (
    topic_id in (
      select t.id from public.topics t
      join public.course_enrollments ce on ce.course_id = t.course_id
      where ce.user_id = auth.uid()
    )
  );

create policy "Topic connections viewable by course members"
  on public.topic_connections for select using (
    source_topic_id in (
      select t.id from public.topics t
      join public.course_enrollments ce on ce.course_id = t.course_id
      where ce.user_id = auth.uid()
    )
  );

-- Study states: users can only see and manage their own
create policy "Users manage their own study states"
  on public.study_states for all using (user_id = auth.uid());

-- Summaries: viewable by course members
create policy "Summaries viewable by course members"
  on public.summaries for select using (
    course_id in (select course_id from public.course_enrollments where user_id = auth.uid())
  );

create policy "Summary topics viewable by course members"
  on public.summary_topics for select using (
    summary_id in (
      select s.id from public.summaries s
      join public.course_enrollments ce on ce.course_id = s.course_id
      where ce.user_id = auth.uid()
    )
  );

-- Flashcard sets & cards: users see their own
create policy "Users manage their own flashcard sets"
  on public.flashcard_sets for all using (user_id = auth.uid());

create policy "Users see flashcards in their sets"
  on public.flashcards for select using (
    flashcard_set_id in (select id from public.flashcard_sets where user_id = auth.uid())
  );

create policy "Users can insert flashcards in their sets"
  on public.flashcards for insert with check (
    flashcard_set_id in (select id from public.flashcard_sets where user_id = auth.uid())
  );

create policy "Users can update flashcards in their sets"
  on public.flashcards for update using (
    flashcard_set_id in (select id from public.flashcard_sets where user_id = auth.uid())
  );

create policy "Users can delete flashcards in their sets"
  on public.flashcards for delete using (
    flashcard_set_id in (select id from public.flashcard_sets where user_id = auth.uid())
  );

create policy "Users manage their own flashcard attempts"
  on public.flashcard_attempts for all using (user_id = auth.uid());

-- Quizzes: users see their own
create policy "Users manage their own quizzes"
  on public.quizzes for all using (user_id = auth.uid());

create policy "Users see their own quiz questions"
  on public.quiz_questions for select using (
    quiz_id in (select id from public.quizzes where user_id = auth.uid())
  );

create policy "Users can insert quiz questions"
  on public.quiz_questions for insert with check (
    quiz_id in (select id from public.quizzes where user_id = auth.uid())
  );

create policy "Users manage their own quiz answers"
  on public.quiz_answers for all using (user_id = auth.uid());

-- Exam prep: users see their own
create policy "Users manage their own exam prep packets"
  on public.exam_prep_packets for all using (user_id = auth.uid());

-- Chat: users see their own conversations and messages
create policy "Users manage their own conversations"
  on public.chat_conversations for all using (user_id = auth.uid());

create policy "Users see their own messages"
  on public.chat_messages for select using (
    conversation_id in (select id from public.chat_conversations where user_id = auth.uid())
  );

create policy "Users can insert their own messages"
  on public.chat_messages for insert with check (
    conversation_id in (select id from public.chat_conversations where user_id = auth.uid())
  );

-- Community signals: viewable by course members (anonymized, read-only)
create policy "Community signals viewable by course members"
  on public.community_signals for select using (
    course_id in (select course_id from public.course_enrollments where user_id = auth.uid())
  );

-- Usage tracking: users see their own
create policy "Users see their own usage"
  on public.usage_tracking for select using (user_id = auth.uid());

create policy "Users can insert their own usage"
  on public.usage_tracking for insert with check (user_id = auth.uid());

-- ============================================================================
-- FUNCTIONS
-- ============================================================================

-- Function: Auto-create profile on signup
create or replace function public.handle_new_user()
returns trigger as $$
declare
  _school_id uuid;
  _domain text;
begin
  -- Extract domain from email
  _domain := split_part(new.email, '@', 2);

  -- Find or create school
  select id into _school_id from public.schools where email_domain = _domain;

  if _school_id is null then
    insert into public.schools (name, email_domain)
    values (_domain, _domain)  -- name defaults to domain; can be updated later
    returning id into _school_id;
  end if;

  -- Create profile
  insert into public.profiles (id, full_name, email, school_id)
  values (
    new.id,
    coalesce(new.raw_user_meta_data->>'full_name', ''),
    new.email,
    _school_id
  );

  return new;
end;
$$ language plpgsql security definer;

-- Trigger: run on new user signup
create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function public.handle_new_user();

-- Function: Get enrollment count for a course
create or replace function public.get_course_enrollment_count(p_course_id uuid)
returns integer as $$
  select count(*)::integer from public.course_enrollments where course_id = p_course_id;
$$ language sql security definer;

-- Function: Get monthly usage count for a user
create or replace function public.get_monthly_usage(p_user_id uuid, p_action_type text)
returns integer as $$
  select count(*)::integer
  from public.usage_tracking
  where user_id = p_user_id
    and action_type = p_action_type
    and created_at >= date_trunc('month', now());
$$ language sql security definer;

-- ============================================================================
-- STORAGE BUCKET
-- ============================================================================
-- Note: Run this separately in the Supabase Dashboard or via the API.
-- The SQL below documents the intended bucket configuration.
--
-- Bucket name: course-materials
-- Public: false (private, accessed via signed URLs)
-- File size limit: 50MB
-- Allowed MIME types: application/pdf, application/vnd.openxmlformats-officedocument.wordprocessingml.document,
--                     application/vnd.openxmlformats-officedocument.presentationml.presentation, text/plain
-- ============================================================================

-- Create storage bucket (this works in Supabase migrations)
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values (
  'course-materials',
  'course-materials',
  false,
  52428800,  -- 50MB
  array['application/pdf', 'application/vnd.openxmlformats-officedocument.wordprocessingml.document', 'application/vnd.openxmlformats-officedocument.presentationml.presentation', 'text/plain']
) on conflict (id) do nothing;

-- Storage policies: course members can upload/read materials
create policy "Course members can upload materials"
  on storage.objects for insert
  with check (
    bucket_id = 'course-materials'
    and auth.uid() is not null
  );

create policy "Course members can read materials"
  on storage.objects for select
  using (
    bucket_id = 'course-materials'
    and auth.uid() is not null
  );
