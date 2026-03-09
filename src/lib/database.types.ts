// Supabase Database Types — generated from schema
// These give you autocomplete and type safety when querying the database.

export type Json = string | number | boolean | null | { [key: string]: Json | undefined } | Json[]

export interface Database {
  public: {
    Tables: {
      schools: {
        Row: {
          id: string
          name: string
          email_domain: string
          created_at: string
        }
        Insert: {
          id?: string
          name: string
          email_domain: string
          created_at?: string
        }
        Update: {
          id?: string
          name?: string
          email_domain?: string
          created_at?: string
        }
      }
      profiles: {
        Row: {
          id: string
          full_name: string
          email: string
          school_id: string
          subscription_tier: 'free' | 'pro'
          created_at: string
          updated_at: string
        }
        Insert: {
          id: string
          full_name: string
          email: string
          school_id: string
          subscription_tier?: 'free' | 'pro'
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          full_name?: string
          email?: string
          school_id?: string
          subscription_tier?: 'free' | 'pro'
          created_at?: string
          updated_at?: string
        }
      }
      courses: {
        Row: {
          id: string
          school_id: string
          department: string
          course_number: string
          course_name: string
          semester: string
          created_by: string | null
          created_at: string
        }
        Insert: {
          id?: string
          school_id: string
          department: string
          course_number: string
          course_name: string
          semester: string
          created_by?: string | null
          created_at?: string
        }
        Update: {
          id?: string
          school_id?: string
          department?: string
          course_number?: string
          course_name?: string
          semester?: string
          created_by?: string | null
          created_at?: string
        }
      }
      course_enrollments: {
        Row: {
          id: string
          course_id: string
          user_id: string
          enrolled_at: string
          last_accessed_at: string
        }
        Insert: {
          id?: string
          course_id: string
          user_id: string
          enrolled_at?: string
          last_accessed_at?: string
        }
        Update: {
          id?: string
          course_id?: string
          user_id?: string
          enrolled_at?: string
          last_accessed_at?: string
        }
      }
      materials: {
        Row: {
          id: string
          course_id: string
          uploaded_by: string
          file_name: string
          file_path: string
          file_type: 'pdf' | 'docx' | 'pptx' | 'txt'
          material_type: 'syllabus' | 'lecture_slides' | 'notes' | 'reading' | 'study_guide' | 'other'
          processing_status: 'pending' | 'processing' | 'ready' | 'failed'
          extracted_text: string | null
          uploaded_at: string
        }
        Insert: {
          id?: string
          course_id: string
          uploaded_by: string
          file_name: string
          file_path: string
          file_type: 'pdf' | 'docx' | 'pptx' | 'txt'
          material_type?: 'syllabus' | 'lecture_slides' | 'notes' | 'reading' | 'study_guide' | 'other'
          processing_status?: 'pending' | 'processing' | 'ready' | 'failed'
          extracted_text?: string | null
          uploaded_at?: string
        }
        Update: {
          id?: string
          course_id?: string
          uploaded_by?: string
          file_name?: string
          file_path?: string
          file_type?: 'pdf' | 'docx' | 'pptx' | 'txt'
          material_type?: 'syllabus' | 'lecture_slides' | 'notes' | 'reading' | 'study_guide' | 'other'
          processing_status?: 'pending' | 'processing' | 'ready' | 'failed'
          extracted_text?: string | null
          uploaded_at?: string
        }
      }
      topic_groups: {
        Row: {
          id: string
          course_id: string
          name: string
          sort_order: number
          created_at: string
        }
        Insert: {
          id?: string
          course_id: string
          name: string
          sort_order?: number
          created_at?: string
        }
        Update: {
          id?: string
          course_id?: string
          name?: string
          sort_order?: number
          created_at?: string
        }
      }
      topics: {
        Row: {
          id: string
          course_id: string
          group_id: string | null
          name: string
          description: string | null
          sort_order: number
          created_at: string
        }
        Insert: {
          id?: string
          course_id: string
          group_id?: string | null
          name: string
          description?: string | null
          sort_order?: number
          created_at?: string
        }
        Update: {
          id?: string
          course_id?: string
          group_id?: string | null
          name?: string
          description?: string | null
          sort_order?: number
          created_at?: string
        }
      }
      topic_materials: {
        Row: {
          id: string
          topic_id: string
          material_id: string
        }
        Insert: {
          id?: string
          topic_id: string
          material_id: string
        }
        Update: {
          id?: string
          topic_id?: string
          material_id?: string
        }
      }
      topic_connections: {
        Row: {
          id: string
          source_topic_id: string
          target_topic_id: string
          relationship: 'builds_on' | 'leads_to' | 'related'
        }
        Insert: {
          id?: string
          source_topic_id: string
          target_topic_id: string
          relationship?: 'builds_on' | 'leads_to' | 'related'
        }
        Update: {
          id?: string
          source_topic_id?: string
          target_topic_id?: string
          relationship?: 'builds_on' | 'leads_to' | 'related'
        }
      }
      study_states: {
        Row: {
          id: string
          user_id: string
          topic_id: string
          status: 'not_covered' | 'active' | 'covered'
          last_interaction_at: string | null
          updated_at: string
        }
        Insert: {
          id?: string
          user_id: string
          topic_id: string
          status?: 'not_covered' | 'active' | 'covered'
          last_interaction_at?: string | null
          updated_at?: string
        }
        Update: {
          id?: string
          user_id?: string
          topic_id?: string
          status?: 'not_covered' | 'active' | 'covered'
          last_interaction_at?: string | null
          updated_at?: string
        }
      }
      summaries: {
        Row: {
          id: string
          course_id: string
          title: string
          need_to_know: Json | null
          full_summary: string
          connections: string | null
          source_material_ids: string[] | null
          generated_at: string
        }
        Insert: {
          id?: string
          course_id: string
          title: string
          need_to_know?: Json | null
          full_summary: string
          connections?: string | null
          source_material_ids?: string[] | null
          generated_at?: string
        }
        Update: {
          id?: string
          course_id?: string
          title?: string
          need_to_know?: Json | null
          full_summary?: string
          connections?: string | null
          source_material_ids?: string[] | null
          generated_at?: string
        }
      }
      summary_topics: {
        Row: {
          id: string
          summary_id: string
          topic_id: string
        }
        Insert: {
          id?: string
          summary_id: string
          topic_id: string
        }
        Update: {
          id?: string
          summary_id?: string
          topic_id?: string
        }
      }
      flashcard_sets: {
        Row: {
          id: string
          course_id: string
          user_id: string
          name: string
          scope_description: string | null
          card_count: number
          last_studied_at: string | null
          created_at: string
        }
        Insert: {
          id?: string
          course_id: string
          user_id: string
          name: string
          scope_description?: string | null
          card_count?: number
          last_studied_at?: string | null
          created_at?: string
        }
        Update: {
          id?: string
          course_id?: string
          user_id?: string
          name?: string
          scope_description?: string | null
          card_count?: number
          last_studied_at?: string | null
          created_at?: string
        }
      }
      flashcards: {
        Row: {
          id: string
          flashcard_set_id: string
          topic_id: string | null
          front_text: string
          back_text: string
          sort_order: number
          flagged: boolean
          created_at: string
        }
        Insert: {
          id?: string
          flashcard_set_id: string
          topic_id?: string | null
          front_text: string
          back_text: string
          sort_order?: number
          flagged?: boolean
          created_at?: string
        }
        Update: {
          id?: string
          flashcard_set_id?: string
          topic_id?: string | null
          front_text?: string
          back_text?: string
          sort_order?: number
          flagged?: boolean
          created_at?: string
        }
      }
      flashcard_attempts: {
        Row: {
          id: string
          flashcard_id: string
          user_id: string
          result: 'got_it' | 'missed_it'
          attempted_at: string
        }
        Insert: {
          id?: string
          flashcard_id: string
          user_id: string
          result: 'got_it' | 'missed_it'
          attempted_at?: string
        }
        Update: {
          id?: string
          flashcard_id?: string
          user_id?: string
          result?: 'got_it' | 'missed_it'
          attempted_at?: string
        }
      }
      quizzes: {
        Row: {
          id: string
          course_id: string
          user_id: string
          name: string | null
          scope_description: string | null
          question_format: 'multiple_choice' | 'short_answer' | 'mixed'
          score_correct: number | null
          score_total: number | null
          completed_at: string | null
          created_at: string
        }
        Insert: {
          id?: string
          course_id: string
          user_id: string
          name?: string | null
          scope_description?: string | null
          question_format?: 'multiple_choice' | 'short_answer' | 'mixed'
          score_correct?: number | null
          score_total?: number | null
          completed_at?: string | null
          created_at?: string
        }
        Update: {
          id?: string
          course_id?: string
          user_id?: string
          name?: string | null
          scope_description?: string | null
          question_format?: 'multiple_choice' | 'short_answer' | 'mixed'
          score_correct?: number | null
          score_total?: number | null
          completed_at?: string | null
          created_at?: string
        }
      }
      quiz_questions: {
        Row: {
          id: string
          quiz_id: string
          topic_id: string | null
          question_text: string
          question_type: 'multiple_choice' | 'short_answer'
          options: Json | null
          correct_answer_index: number | null
          sample_answer: string | null
          explanation: string | null
          sort_order: number
        }
        Insert: {
          id?: string
          quiz_id: string
          topic_id?: string | null
          question_text: string
          question_type: 'multiple_choice' | 'short_answer'
          options?: Json | null
          correct_answer_index?: number | null
          sample_answer?: string | null
          explanation?: string | null
          sort_order?: number
        }
        Update: {
          id?: string
          quiz_id?: string
          topic_id?: string | null
          question_text?: string
          question_type?: 'multiple_choice' | 'short_answer'
          options?: Json | null
          correct_answer_index?: number | null
          sample_answer?: string | null
          explanation?: string | null
          sort_order?: number
        }
      }
      quiz_answers: {
        Row: {
          id: string
          question_id: string
          user_id: string
          selected_option_index: number | null
          text_answer: string | null
          is_correct: boolean | null
          answered_at: string
        }
        Insert: {
          id?: string
          question_id: string
          user_id: string
          selected_option_index?: number | null
          text_answer?: string | null
          is_correct?: boolean | null
          answered_at?: string
        }
        Update: {
          id?: string
          question_id?: string
          user_id?: string
          selected_option_index?: number | null
          text_answer?: string | null
          is_correct?: boolean | null
          answered_at?: string
        }
      }
      exam_prep_packets: {
        Row: {
          id: string
          course_id: string
          user_id: string
          exam_name: string
          scope_description: string | null
          overview: string | null
          high_priority_topics: Json | null
          topic_reviews: Json | null
          practice_questions: Json | null
          dont_forget: Json | null
          generated_at: string
        }
        Insert: {
          id?: string
          course_id: string
          user_id: string
          exam_name: string
          scope_description?: string | null
          overview?: string | null
          high_priority_topics?: Json | null
          topic_reviews?: Json | null
          practice_questions?: Json | null
          dont_forget?: Json | null
          generated_at?: string
        }
        Update: {
          id?: string
          course_id?: string
          user_id?: string
          exam_name?: string
          scope_description?: string | null
          overview?: string | null
          high_priority_topics?: Json | null
          topic_reviews?: Json | null
          practice_questions?: Json | null
          dont_forget?: Json | null
          generated_at?: string
        }
      }
      chat_conversations: {
        Row: {
          id: string
          course_id: string
          user_id: string
          created_at: string
        }
        Insert: {
          id?: string
          course_id: string
          user_id: string
          created_at?: string
        }
        Update: {
          id?: string
          course_id?: string
          user_id?: string
          created_at?: string
        }
      }
      chat_messages: {
        Row: {
          id: string
          conversation_id: string
          role: 'user' | 'assistant'
          content: string
          topic_id: string | null
          source_references: Json | null
          created_at: string
        }
        Insert: {
          id?: string
          conversation_id: string
          role: 'user' | 'assistant'
          content: string
          topic_id?: string | null
          source_references?: Json | null
          created_at?: string
        }
        Update: {
          id?: string
          conversation_id?: string
          role?: 'user' | 'assistant'
          content?: string
          topic_id?: string | null
          source_references?: Json | null
          created_at?: string
        }
      }
      community_signals: {
        Row: {
          id: string
          topic_id: string
          course_id: string
          signal_type: 'trending' | 'commonly_difficult' | 'frequently_reviewed'
          strength: number
          question_count: number
          study_session_count: number
          updated_at: string
        }
        Insert: {
          id?: string
          topic_id: string
          course_id: string
          signal_type: 'trending' | 'commonly_difficult' | 'frequently_reviewed'
          strength?: number
          question_count?: number
          study_session_count?: number
          updated_at?: string
        }
        Update: {
          id?: string
          topic_id?: string
          course_id?: string
          signal_type?: 'trending' | 'commonly_difficult' | 'frequently_reviewed'
          strength?: number
          question_count?: number
          study_session_count?: number
          updated_at?: string
        }
      }
      usage_tracking: {
        Row: {
          id: string
          user_id: string
          action_type: 'flashcard_generation' | 'quiz_generation' | 'summary_generation' | 'exam_prep_generation' | 'chat_message'
          course_id: string | null
          created_at: string
        }
        Insert: {
          id?: string
          user_id: string
          action_type: 'flashcard_generation' | 'quiz_generation' | 'summary_generation' | 'exam_prep_generation' | 'chat_message'
          course_id?: string | null
          created_at?: string
        }
        Update: {
          id?: string
          user_id?: string
          action_type?: 'flashcard_generation' | 'quiz_generation' | 'summary_generation' | 'exam_prep_generation' | 'chat_message'
          course_id?: string | null
          created_at?: string
        }
      }
    }
    Functions: {
      get_course_enrollment_count: {
        Args: { p_course_id: string }
        Returns: number
      }
      get_monthly_usage: {
        Args: { p_user_id: string; p_action_type: string }
        Returns: number
      }
    }
  }
}
