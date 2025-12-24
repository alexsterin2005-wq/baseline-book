export type Json =
  | string
  | number
  | boolean
  | null
  | { [key: string]: Json | undefined }
  | Json[]

export type UserRole = 'coach' | 'player'

export interface Database {
  public: {
    Tables: {
      profiles: {
        Row: {
          id: string
          email: string
          role: UserRole
          first_name: string | null
          last_name: string | null
          avatar_url: string | null
          phone: string | null
          created_at: string
          updated_at: string
        }
        Insert: {
          id: string
          email: string
          role: UserRole
          first_name?: string | null
          last_name?: string | null
          avatar_url?: string | null
          phone?: string | null
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          email?: string
          role?: UserRole
          first_name?: string | null
          last_name?: string | null
          avatar_url?: string | null
          phone?: string | null
          created_at?: string
          updated_at?: string
        }
      }
      coach_profiles: {
        Row: {
          id: string
          user_id: string
          bio: string | null
          experience_years: number | null
          certifications: string[] | null
          specialties: string[] | null
          hourly_rate: number | null
          location_address: string | null
          location_lat: number | null
          location_lng: number | null
          slug: string
          is_published: boolean
          booking_buffer_minutes: number
          min_notice_hours: number
          max_advance_days: number
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          user_id: string
          bio?: string | null
          experience_years?: number | null
          certifications?: string[] | null
          specialties?: string[] | null
          hourly_rate?: number | null
          location_address?: string | null
          location_lat?: number | null
          location_lng?: number | null
          slug: string
          is_published?: boolean
          booking_buffer_minutes?: number
          min_notice_hours?: number
          max_advance_days?: number
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          user_id?: string
          bio?: string | null
          experience_years?: number | null
          certifications?: string[] | null
          specialties?: string[] | null
          hourly_rate?: number | null
          location_address?: string | null
          location_lat?: number | null
          location_lng?: number | null
          slug?: string
          is_published?: boolean
          booking_buffer_minutes?: number
          min_notice_hours?: number
          max_advance_days?: number
          created_at?: string
          updated_at?: string
        }
      }
      player_profiles: {
        Row: {
          id: string
          user_id: string
          skill_level: string | null
          goals: string | null
          home_location_address: string | null
          home_location_lat: number | null
          home_location_lng: number | null
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          user_id: string
          skill_level?: string | null
          goals?: string | null
          home_location_address?: string | null
          home_location_lat?: number | null
          home_location_lng?: number | null
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          user_id?: string
          skill_level?: string | null
          goals?: string | null
          home_location_address?: string | null
          home_location_lat?: number | null
          home_location_lng?: number | null
          created_at?: string
          updated_at?: string
        }
      }
      availability_templates: {
        Row: {
          id: string
          coach_id: string
          day_of_week: number
          start_time: string
          end_time: string
          slot_duration_minutes: number
          is_active: boolean
          created_at: string
        }
        Insert: {
          id?: string
          coach_id: string
          day_of_week: number
          start_time: string
          end_time: string
          slot_duration_minutes?: number
          is_active?: boolean
          created_at?: string
        }
        Update: {
          id?: string
          coach_id?: string
          day_of_week?: number
          start_time?: string
          end_time?: string
          slot_duration_minutes?: number
          is_active?: boolean
          created_at?: string
        }
      }
      bookings: {
        Row: {
          id: string
          coach_id: string
          player_id: string
          start_time: string
          end_time: string
          lesson_type: 'private' | 'semi_private' | 'group'
          status: 'pending' | 'confirmed' | 'cancelled' | 'completed'
          price: number
          notes: string | null
          cancellation_reason: string | null
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          coach_id: string
          player_id: string
          start_time: string
          end_time: string
          lesson_type: 'private' | 'semi_private' | 'group'
          status?: 'pending' | 'confirmed' | 'cancelled' | 'completed'
          price: number
          notes?: string | null
          cancellation_reason?: string | null
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          coach_id?: string
          player_id?: string
          start_time?: string
          end_time?: string
          lesson_type?: 'private' | 'semi_private' | 'group'
          status?: 'pending' | 'confirmed' | 'cancelled' | 'completed'
          price?: number
          notes?: string | null
          cancellation_reason?: string | null
          created_at?: string
          updated_at?: string
        }
      }
      clinics: {
        Row: {
          id: string
          coach_id: string
          title: string
          description: string | null
          start_time: string
          end_time: string
          max_participants: number
          current_participants: number
          price_per_person: number
          location: string | null
          status: 'upcoming' | 'cancelled' | 'completed'
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          coach_id: string
          title: string
          description?: string | null
          start_time: string
          end_time: string
          max_participants: number
          current_participants?: number
          price_per_person: number
          location?: string | null
          status?: 'upcoming' | 'cancelled' | 'completed'
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          coach_id?: string
          title?: string
          description?: string | null
          start_time?: string
          end_time?: string
          max_participants?: number
          current_participants?: number
          price_per_person?: number
          location?: string | null
          status?: 'upcoming' | 'cancelled' | 'completed'
          created_at?: string
          updated_at?: string
        }
      }
      clinic_registrations: {
        Row: {
          id: string
          clinic_id: string
          player_id: string
          status: 'registered' | 'cancelled' | 'attended'
          created_at: string
        }
        Insert: {
          id?: string
          clinic_id: string
          player_id: string
          status?: 'registered' | 'cancelled' | 'attended'
          created_at?: string
        }
        Update: {
          id?: string
          clinic_id?: string
          player_id?: string
          status?: 'registered' | 'cancelled' | 'attended'
          created_at?: string
        }
      }
      favorite_coaches: {
        Row: {
          id: string
          player_id: string
          coach_id: string
          created_at: string
        }
        Insert: {
          id?: string
          player_id: string
          coach_id: string
          created_at?: string
        }
        Update: {
          id?: string
          player_id?: string
          coach_id?: string
          created_at?: string
        }
      }
      pricing: {
        Row: {
          id: string
          coach_id: string
          lesson_type: 'private' | 'semi_private' | 'group'
          price: number
          duration_minutes: number
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          coach_id: string
          lesson_type: 'private' | 'semi_private' | 'group'
          price: number
          duration_minutes: number
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          coach_id?: string
          lesson_type?: 'private' | 'semi_private' | 'group'
          price?: number
          duration_minutes?: number
          created_at?: string
          updated_at?: string
        }
      }
      packages: {
        Row: {
          id: string
          coach_id: string
          name: string
          lesson_count: number
          price: number
          lesson_type: 'private' | 'semi_private' | 'group'
          is_active: boolean
          created_at: string
          updated_at: string
        }
        Insert: {
          id?: string
          coach_id: string
          name: string
          lesson_count: number
          price: number
          lesson_type: 'private' | 'semi_private' | 'group'
          is_active?: boolean
          created_at?: string
          updated_at?: string
        }
        Update: {
          id?: string
          coach_id?: string
          name?: string
          lesson_count?: number
          price?: number
          lesson_type?: 'private' | 'semi_private' | 'group'
          is_active?: boolean
          created_at?: string
          updated_at?: string
        }
      }
    }
    Views: {
      [_ in never]: never
    }
    Functions: {
      [_ in never]: never
    }
    Enums: {
      [_ in never]: never
    }
  }
}
