-- BaselineBook Initial Schema
-- Run this in your Supabase SQL Editor for both dev and prod projects

-- Enable necessary extensions
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- Create custom types
CREATE TYPE user_role AS ENUM ('coach', 'player');
CREATE TYPE lesson_type AS ENUM ('private', 'semi_private', 'group');
CREATE TYPE booking_status AS ENUM ('pending', 'confirmed', 'cancelled', 'completed');
CREATE TYPE clinic_status AS ENUM ('upcoming', 'cancelled', 'completed');
CREATE TYPE registration_status AS ENUM ('registered', 'cancelled', 'attended');

-- Profiles table (extends Supabase auth.users)
CREATE TABLE profiles (
    id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
    email TEXT NOT NULL,
    role user_role NOT NULL,
    first_name TEXT,
    last_name TEXT,
    avatar_url TEXT,
    phone TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Coach profiles (additional coach-specific info)
CREATE TABLE coach_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    bio TEXT,
    experience_years INTEGER,
    certifications TEXT[],
    specialties TEXT[],
    hourly_rate DECIMAL(10, 2),
    location_address TEXT,
    location_lat DECIMAL(10, 8),
    location_lng DECIMAL(11, 8),
    slug TEXT UNIQUE NOT NULL,
    is_published BOOLEAN DEFAULT FALSE,
    booking_buffer_minutes INTEGER DEFAULT 15,
    min_notice_hours INTEGER DEFAULT 24,
    max_advance_days INTEGER DEFAULT 14,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id)
);

-- Player profiles (additional player-specific info)
CREATE TABLE player_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID NOT NULL REFERENCES profiles(id) ON DELETE CASCADE,
    skill_level TEXT,
    goals TEXT,
    home_location_address TEXT,
    home_location_lat DECIMAL(10, 8),
    home_location_lng DECIMAL(11, 8),
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(user_id)
);

-- Availability templates (recurring weekly schedule)
CREATE TABLE availability_templates (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    coach_id UUID NOT NULL REFERENCES coach_profiles(id) ON DELETE CASCADE,
    day_of_week INTEGER NOT NULL CHECK (day_of_week >= 0 AND day_of_week <= 6), -- 0 = Sunday
    start_time TIME NOT NULL,
    end_time TIME NOT NULL,
    slot_duration_minutes INTEGER DEFAULT 60,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    CHECK (end_time > start_time)
);

-- Pricing configuration
CREATE TABLE pricing (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    coach_id UUID NOT NULL REFERENCES coach_profiles(id) ON DELETE CASCADE,
    lesson_type lesson_type NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    duration_minutes INTEGER NOT NULL,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(coach_id, lesson_type, duration_minutes)
);

-- Lesson packages (e.g., buy 10 get 1 free)
CREATE TABLE packages (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    coach_id UUID NOT NULL REFERENCES coach_profiles(id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    lesson_count INTEGER NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    lesson_type lesson_type NOT NULL,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

-- Bookings (individual lessons)
CREATE TABLE bookings (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    coach_id UUID NOT NULL REFERENCES coach_profiles(id) ON DELETE CASCADE,
    player_id UUID NOT NULL REFERENCES player_profiles(id) ON DELETE CASCADE,
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ NOT NULL,
    lesson_type lesson_type NOT NULL,
    status booking_status DEFAULT 'pending',
    price DECIMAL(10, 2) NOT NULL,
    notes TEXT,
    cancellation_reason TEXT,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CHECK (end_time > start_time)
);

-- Clinics (group sessions)
CREATE TABLE clinics (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    coach_id UUID NOT NULL REFERENCES coach_profiles(id) ON DELETE CASCADE,
    title TEXT NOT NULL,
    description TEXT,
    start_time TIMESTAMPTZ NOT NULL,
    end_time TIMESTAMPTZ NOT NULL,
    max_participants INTEGER NOT NULL,
    current_participants INTEGER DEFAULT 0,
    price_per_person DECIMAL(10, 2) NOT NULL,
    location TEXT,
    status clinic_status DEFAULT 'upcoming',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    CHECK (end_time > start_time),
    CHECK (current_participants <= max_participants)
);

-- Clinic registrations
CREATE TABLE clinic_registrations (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    clinic_id UUID NOT NULL REFERENCES clinics(id) ON DELETE CASCADE,
    player_id UUID NOT NULL REFERENCES player_profiles(id) ON DELETE CASCADE,
    status registration_status DEFAULT 'registered',
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(clinic_id, player_id)
);

-- Favorite coaches (for players)
CREATE TABLE favorite_coaches (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    player_id UUID NOT NULL REFERENCES player_profiles(id) ON DELETE CASCADE,
    coach_id UUID NOT NULL REFERENCES coach_profiles(id) ON DELETE CASCADE,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    UNIQUE(player_id, coach_id)
);

-- Create indexes for common queries
CREATE INDEX idx_coach_profiles_slug ON coach_profiles(slug);
CREATE INDEX idx_coach_profiles_location ON coach_profiles(location_lat, location_lng);
CREATE INDEX idx_availability_coach ON availability_templates(coach_id);
CREATE INDEX idx_bookings_coach ON bookings(coach_id);
CREATE INDEX idx_bookings_player ON bookings(player_id);
CREATE INDEX idx_bookings_start_time ON bookings(start_time);
CREATE INDEX idx_clinics_coach ON clinics(coach_id);
CREATE INDEX idx_clinics_start_time ON clinics(start_time);
CREATE INDEX idx_favorite_coaches_player ON favorite_coaches(player_id);

-- Row Level Security (RLS) Policies

-- Enable RLS on all tables
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE coach_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE player_profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE availability_templates ENABLE ROW LEVEL SECURITY;
ALTER TABLE pricing ENABLE ROW LEVEL SECURITY;
ALTER TABLE packages ENABLE ROW LEVEL SECURITY;
ALTER TABLE bookings ENABLE ROW LEVEL SECURITY;
ALTER TABLE clinics ENABLE ROW LEVEL SECURITY;
ALTER TABLE clinic_registrations ENABLE ROW LEVEL SECURITY;
ALTER TABLE favorite_coaches ENABLE ROW LEVEL SECURITY;

-- Profiles policies
CREATE POLICY "Users can view their own profile" ON profiles
    FOR SELECT USING (auth.uid() = id);

CREATE POLICY "Users can update their own profile" ON profiles
    FOR UPDATE USING (auth.uid() = id);

CREATE POLICY "Users can insert their own profile" ON profiles
    FOR INSERT WITH CHECK (auth.uid() = id);

-- Coach profiles policies
CREATE POLICY "Anyone can view published coach profiles" ON coach_profiles
    FOR SELECT USING (is_published = TRUE);

CREATE POLICY "Coaches can view their own profile" ON coach_profiles
    FOR SELECT USING (user_id = auth.uid());

CREATE POLICY "Coaches can update their own profile" ON coach_profiles
    FOR UPDATE USING (user_id = auth.uid());

CREATE POLICY "Coaches can insert their own profile" ON coach_profiles
    FOR INSERT WITH CHECK (user_id = auth.uid());

-- Player profiles policies
CREATE POLICY "Players can view their own profile" ON player_profiles
    FOR SELECT USING (user_id = auth.uid());

CREATE POLICY "Players can update their own profile" ON player_profiles
    FOR UPDATE USING (user_id = auth.uid());

CREATE POLICY "Players can insert their own profile" ON player_profiles
    FOR INSERT WITH CHECK (user_id = auth.uid());

CREATE POLICY "Coaches can view profiles of their booked players" ON player_profiles
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM bookings b
            JOIN coach_profiles cp ON b.coach_id = cp.id
            WHERE b.player_id = player_profiles.id
            AND cp.user_id = auth.uid()
        )
    );

-- Availability policies
CREATE POLICY "Anyone can view active availability" ON availability_templates
    FOR SELECT USING (is_active = TRUE);

CREATE POLICY "Coaches can manage their availability" ON availability_templates
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM coach_profiles
            WHERE id = availability_templates.coach_id
            AND user_id = auth.uid()
        )
    );

-- Pricing policies
CREATE POLICY "Anyone can view pricing" ON pricing
    FOR SELECT USING (TRUE);

CREATE POLICY "Coaches can manage their pricing" ON pricing
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM coach_profiles
            WHERE id = pricing.coach_id
            AND user_id = auth.uid()
        )
    );

-- Packages policies
CREATE POLICY "Anyone can view active packages" ON packages
    FOR SELECT USING (is_active = TRUE);

CREATE POLICY "Coaches can manage their packages" ON packages
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM coach_profiles
            WHERE id = packages.coach_id
            AND user_id = auth.uid()
        )
    );

-- Bookings policies
CREATE POLICY "Coaches can view their bookings" ON bookings
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM coach_profiles
            WHERE id = bookings.coach_id
            AND user_id = auth.uid()
        )
    );

CREATE POLICY "Players can view their bookings" ON bookings
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM player_profiles
            WHERE id = bookings.player_id
            AND user_id = auth.uid()
        )
    );

CREATE POLICY "Players can create bookings" ON bookings
    FOR INSERT WITH CHECK (
        EXISTS (
            SELECT 1 FROM player_profiles
            WHERE id = bookings.player_id
            AND user_id = auth.uid()
        )
    );

CREATE POLICY "Coaches and players can update their bookings" ON bookings
    FOR UPDATE USING (
        EXISTS (
            SELECT 1 FROM coach_profiles
            WHERE id = bookings.coach_id
            AND user_id = auth.uid()
        )
        OR
        EXISTS (
            SELECT 1 FROM player_profiles
            WHERE id = bookings.player_id
            AND user_id = auth.uid()
        )
    );

-- Clinics policies
CREATE POLICY "Anyone can view upcoming clinics" ON clinics
    FOR SELECT USING (status = 'upcoming');

CREATE POLICY "Coaches can manage their clinics" ON clinics
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM coach_profiles
            WHERE id = clinics.coach_id
            AND user_id = auth.uid()
        )
    );

-- Clinic registrations policies
CREATE POLICY "Coaches can view registrations for their clinics" ON clinic_registrations
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM clinics c
            JOIN coach_profiles cp ON c.coach_id = cp.id
            WHERE c.id = clinic_registrations.clinic_id
            AND cp.user_id = auth.uid()
        )
    );

CREATE POLICY "Players can view their registrations" ON clinic_registrations
    FOR SELECT USING (
        EXISTS (
            SELECT 1 FROM player_profiles
            WHERE id = clinic_registrations.player_id
            AND user_id = auth.uid()
        )
    );

CREATE POLICY "Players can manage their registrations" ON clinic_registrations
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM player_profiles
            WHERE id = clinic_registrations.player_id
            AND user_id = auth.uid()
        )
    );

-- Favorite coaches policies
CREATE POLICY "Players can manage their favorites" ON favorite_coaches
    FOR ALL USING (
        EXISTS (
            SELECT 1 FROM player_profiles
            WHERE id = favorite_coaches.player_id
            AND user_id = auth.uid()
        )
    );

-- Function to handle new user signup
CREATE OR REPLACE FUNCTION handle_new_user()
RETURNS TRIGGER AS $$
BEGIN
    INSERT INTO profiles (id, email, role, first_name, last_name)
    VALUES (
        NEW.id,
        NEW.email,
        COALESCE(NEW.raw_user_meta_data->>'role', 'player')::user_role,
        NEW.raw_user_meta_data->>'first_name',
        NEW.raw_user_meta_data->>'last_name'
    );

    -- Create role-specific profile
    IF NEW.raw_user_meta_data->>'role' = 'coach' THEN
        INSERT INTO coach_profiles (user_id, slug)
        VALUES (
            NEW.id,
            LOWER(REPLACE(CONCAT(
                COALESCE(NEW.raw_user_meta_data->>'first_name', ''),
                '-',
                COALESCE(NEW.raw_user_meta_data->>'last_name', ''),
                '-',
                SUBSTRING(NEW.id::TEXT FROM 1 FOR 8)
            ), ' ', '-'))
        );
    ELSE
        INSERT INTO player_profiles (user_id)
        VALUES (NEW.id);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Trigger to auto-create profile on signup
CREATE TRIGGER on_auth_user_created
    AFTER INSERT ON auth.users
    FOR EACH ROW EXECUTE FUNCTION handle_new_user();

-- Function to update updated_at timestamp
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = NOW();
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Add updated_at triggers to relevant tables
CREATE TRIGGER update_profiles_updated_at
    BEFORE UPDATE ON profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_coach_profiles_updated_at
    BEFORE UPDATE ON coach_profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_player_profiles_updated_at
    BEFORE UPDATE ON player_profiles
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_bookings_updated_at
    BEFORE UPDATE ON bookings
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_clinics_updated_at
    BEFORE UPDATE ON clinics
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_pricing_updated_at
    BEFORE UPDATE ON pricing
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();

CREATE TRIGGER update_packages_updated_at
    BEFORE UPDATE ON packages
    FOR EACH ROW EXECUTE FUNCTION update_updated_at();
