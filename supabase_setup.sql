-- ==============================================================================
-- ARMYTIX SUPABASE DATABASE & STORAGE SETUP SCRIPT
-- Jalankan script ini di SQL Editor Supabase Anda
-- ==============================================================================

-- 1. AKTIFKAN EXTENSION UNTUK ENKRIPSI PASSWORD
CREATE EXTENSION IF NOT EXISTS pgcrypto;

-- 2. TABEL STORE SETTINGS (Logo, Tema, WhatsApp Admin, Word Website, Background)
CREATE TABLE IF NOT EXISTS public.store_settings (
    id INT PRIMARY KEY DEFAULT 1,
    store_name TEXT DEFAULT 'ARMYTIX',
    announcement_text TEXT DEFAULT '💜 FREE LIGHTSTICK RENTAL untuk 100 pembeli pertama • Gunakan Kode Promo dari Admin • Cicilan 0% 3x',
    logo_url TEXT DEFAULT '',
    primary_color TEXT DEFAULT '#FF4D8D',
    secondary_color TEXT DEFAULT '#FFF0F5',
    bg_color TEXT DEFAULT '#FFFFFF',
    bg_image_url TEXT DEFAULT '',
    wa_numbers JSONB DEFAULT '["6281234567890"]'::jsonb,
    site_words JSONB DEFAULT '{
        "hero_badge": "✦ OFFICIAL TICKET PARTNER • 100% ASLI",
        "hero_title": "BTS Live in Jakarta 2026 💜",
        "hero_subtitle": "Nonton BTS langsung, tanpa war, tanpa calo. Pilih kursi terbaikmu, bayar mudah, tiket langsung masuk email + QR. Borahae!",
        "hero_cta": "🎟️ Beli Tiket Sekarang",
        "section_title": "🎫 Pilih Konsermu",
        "section_subtitle": "Semua harga sudah termasuk pajak. Bisa pilih tanggal & kategori.",
        "footer_desc": "Platform tiket konser terpercaya buat ARMY Indonesia. 100% tiket resmi dari promotor."
    }'::jsonb,
    updated_at TIMESTAMPTZ DEFAULT NOW()
);

INSERT INTO public.store_settings (id) VALUES (1) ON CONFLICT (id) DO NOTHING;

-- 3. TABEL PROFILES (Pelanggan, Admin1, dan Owner/Admin2)
CREATE TABLE IF NOT EXISTS public.profiles (
    id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
    auth_uid UUID UNIQUE,
    full_name TEXT NOT NULL,
    email TEXT UNIQUE NOT NULL,
    phone TEXT,
    nik TEXT,
    kk_passport TEXT,
    ig_username TEXT,
    role TEXT DEFAULT 'customer' CHECK (role IN ('customer', 'admin', 'owner')),
    raw_password TEXT, -- Disimpan untuk keperluan tampilan Owner sesuai spesifikasi
    must_change_password BOOLEAN DEFAULT FALSE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 4. TABEL PRODUCTS (Konser / Tiket)
CREATE TABLE IF NOT EXISTS public.products (
    id BIGSERIAL PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT DEFAULT 'jakarta',
    location TEXT,
    event_date TEXT,
    price NUMERIC NOT NULL DEFAULT 0,
    strike_price NUMERIC DEFAULT 0,
    stock INT NOT NULL DEFAULT 0,
    rating NUMERIC(2,1) DEFAULT 5.0,
    description TEXT,
    image_url TEXT,
    emoji TEXT DEFAULT '💜🎤',
    tag TEXT DEFAULT 'OFFICIAL',
    ticket_tiers JSONB DEFAULT '[
        {"name": "CAT 3 - Tribune", "price": 850000, "desc": "View dari jauh, tetap seru bareng ARMY"},
        {"name": "CAT 2 - Festival", "price": 1250000, "desc": "Standing, dekat dengan panggung"},
        {"name": "CAT 1 - Premium", "price": 1950000, "desc": "Duduk depan, view terbaik"},
        {"name": "VIP - Soundcheck + Send-off", "price": 3500000, "desc": "Soundcheck, foto bareng, merch eksklusif"}
    ]'::jsonb,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- Seed Data Produk Awal
INSERT INTO public.products (name, category, location, event_date, price, strike_price, stock, rating, description, emoji, tag, is_active)
SELECT 'BTS - Permission To Dance in Jakarta Day 1', 'jakarta', 'Gelora Bung Karno, Jakarta', '14 Nov 2026', 1250000, 1750000, 23, 4.9, 'Hari pertama konser tur dunia di Jakarta, opening paling pecah!', '💜🎤', 'HOT', TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.products);

INSERT INTO public.products (name, category, location, event_date, price, strike_price, stock, rating, description, emoji, tag, is_active)
SELECT 'BTS - Permission To Dance in Jakarta Day 2', 'jakarta', 'Gelora Bung Karno, Jakarta', '15 Nov 2026', 1250000, 1750000, 148, 5.0, 'Day 2 dengan kejutan spesial untuk ARMY Indonesia!', '💜🌙', 'BEST SELLER', TRUE
WHERE (SELECT COUNT(*) FROM public.products) = 1;

INSERT INTO public.products (name, category, location, event_date, price, strike_price, stock, rating, description, emoji, tag, is_active)
SELECT 'BTS - Yet To Come in Seoul', 'seoul', 'Busan Asiad Stadium, Seoul', '21 Mar 2026', 2100000, 2600000, 89, 4.9, 'Konser spesial di Korea Selatan.', '🇰🇷🎆', 'OFFICIAL', TRUE
WHERE (SELECT COUNT(*) FROM public.products) = 2;

-- 5. TABEL PROMO CODES (Diskon 10% digenerate Admin)
CREATE TABLE IF NOT EXISTS public.promo_codes (
    id BIGSERIAL PRIMARY KEY,
    code TEXT UNIQUE NOT NULL,
    discount_percent INT DEFAULT 10,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

INSERT INTO public.promo_codes (code, discount_percent, is_active)
VALUES ('ARMY10', 10, TRUE) ON CONFLICT (code) DO NOTHING;

-- 6. TABEL PAYMENT METHODS (QRIS, DANA, GoPay, OVO, ShopeePay, Transfer Bank)
CREATE TABLE IF NOT EXISTS public.payment_methods (
    id BIGSERIAL PRIMARY KEY,
    type TEXT NOT NULL, -- 'QRIS', 'DANA', 'GoPay', 'OVO', 'ShopeePay', 'Transfer Bank'
    provider_name TEXT NOT NULL, -- Misal: 'QRIS All Payment', 'Bank BCA', 'DANA'
    account_number TEXT,
    account_holder TEXT,
    qris_image_url TEXT,
    instructions TEXT,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMPTZ DEFAULT NOW()
);

INSERT INTO public.payment_methods (type, provider_name, account_number, account_holder, instructions, is_active)
SELECT 'DANA', 'DANA E-Wallet', '081234567890', 'ARMYTIX OFFICIAL', 'Transfer sesuai nominal hingga 3 digit terakhir. Simpan bukti bayar lalu klik Sudah Bayar.', TRUE
WHERE NOT EXISTS (SELECT 1 FROM public.payment_methods);

INSERT INTO public.payment_methods (type, provider_name, account_number, account_holder, instructions, is_active)
SELECT 'Transfer Bank', 'Bank BCA', '8830123456', 'PT ARMYTIX INDONESIA', 'Transfer ke rekening BCA di atas, lalu klik Sudah Bayar untuk konfirmasi via WhatsApp.', TRUE
WHERE (SELECT COUNT(*) FROM public.payment_methods) = 1;

-- 7. TABEL ORDERS (Pesanan + Kode Unik Akses Akun/Pesanan)
CREATE TABLE IF NOT EXISTS public.orders (
    id BIGSERIAL PRIMARY KEY,
    order_number TEXT UNIQUE NOT NULL,
    unique_access_code TEXT UNIQUE NOT NULL,
    customer_id UUID REFERENCES public.profiles(id) ON DELETE SET NULL,
    buyer_name TEXT NOT NULL,
    buyer_nik TEXT NOT NULL,
    buyer_kk_passport TEXT NOT NULL,
    buyer_email TEXT NOT NULL,
    buyer_phone TEXT NOT NULL,
    buyer_ig TEXT,
    items JSONB NOT NULL,
    subtotal NUMERIC NOT NULL,
    discount NUMERIC DEFAULT 0,
    admin_fee NUMERIC DEFAULT 15000,
    total_amount NUMERIC NOT NULL,
    promo_code TEXT,
    payment_method TEXT,
    payment_status TEXT DEFAULT 'Menunggu Pembayaran',
    order_status TEXT DEFAULT 'Menunggu Konfirmasi',
    created_at TIMESTAMPTZ DEFAULT NOW()
);

-- 8. RPC FUNCTIONS UNTUK LOGIN, REGISTRASI, RESET PASSWORD & GANTI PASSWORD
-- Registrasi Pelanggan
CREATE OR REPLACE FUNCTION public.register_customer(
    p_full_name TEXT,
    p_email TEXT,
    p_phone TEXT,
    p_password TEXT
) RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
    v_user public.profiles;
BEGIN
    IF EXISTS (SELECT 1 FROM public.profiles WHERE LOWER(email) = LOWER(p_email)) THEN
        RETURN jsonb_build_object('success', false, 'message', 'Email sudah terdaftar!');
    END IF;

    INSERT INTO public.profiles (full_name, email, phone, role, raw_password, must_change_password)
    VALUES (p_full_name, LOWER(p_email), p_phone, 'customer', p_password, FALSE)
    RETURNING * INTO v_user;

    RETURN jsonb_build_object('success', true, 'user', row_to_json(v_user));
END;
$$;

-- Login Pelanggan / Admin / Owner
CREATE OR REPLACE FUNCTION public.login_user(
    p_email TEXT,
    p_password TEXT
) RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
    v_user public.profiles;
BEGIN
    SELECT * INTO v_user FROM public.profiles
    WHERE LOWER(email) = LOWER(p_email) AND raw_password = p_password;

    IF NOT FOUND THEN
        RETURN jsonb_build_object('success', false, 'message', 'Email atau password salah!');
    END IF;

    RETURN jsonb_build_object('success', true, 'user', row_to_json(v_user));
END;
$$;

-- Update Password Pelanggan (saat wajib ganti password)
CREATE OR REPLACE FUNCTION public.change_user_password(
    p_user_id UUID,
    p_new_password TEXT
) RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER AS $$
BEGIN
    UPDATE public.profiles
    SET raw_password = p_new_password, must_change_password = FALSE
    WHERE id = p_user_id;

    RETURN jsonb_build_object('success', true);
END;
$$;

-- Owner Reset Password Pelanggan Secara Acak + Wajib Ganti Password
CREATE OR REPLACE FUNCTION public.owner_reset_customer_password(
    p_customer_id UUID
) RETURNS JSONB LANGUAGE plpgsql SECURITY DEFINER AS $$
DECLARE
    v_new_pass TEXT;
BEGIN
    v_new_pass := 'ARMY-' || upper(substring(md5(random()::text) from 1 for 6));
    UPDATE public.profiles
    SET raw_password = v_new_pass, must_change_password = TRUE
    WHERE id = p_customer_id;

    RETURN jsonb_build_object('success', true, 'new_password', v_new_pass);
END;
$$;

-- 9. AKUN DEFAULT ADMIN1 & OWNER (ADMIN2)
INSERT INTO public.profiles (id, auth_uid, full_name, email, phone, role, raw_password, must_change_password)
VALUES 
    ('9d08ecf3-dfb3-408f-9c2b-050844b094c2', '9d08ecf3-dfb3-408f-9c2b-050844b094c2', 'Admin Operasional', 'admin@konserbts.id', '6281234567890', 'admin', 'admin123', FALSE),
    ('f7fd4841-9872-48bf-bd45-823536aee6f9', 'f7fd4841-9872-48bf-bd45-823536aee6f9', 'Owner Utama', 'owner@onlineshop.id', '6281234567899', 'owner', 'owner123', FALSE)
ON CONFLICT (email) DO UPDATE SET
    id = EXCLUDED.id,
    auth_uid = EXCLUDED.auth_uid,
    role = EXCLUDED.role;

-- 10. STORAGE BUCKET UNTUK UPLOAD GAMBAR (Produk, Logo, QRIS, Background)
INSERT INTO storage.buckets (id, name, public)
VALUES ('armytix-assets', 'armytix-assets', true)
ON CONFLICT (id) DO NOTHING;

-- Policy Storage Publik (Hapus dulu jika ada agar tidak error 42710)
DROP POLICY IF EXISTS "Public Access Armytix Assets" ON storage.objects;
CREATE POLICY "Public Access Armytix Assets"
ON storage.objects FOR ALL
USING (bucket_id = 'armytix-assets')
WITH CHECK (bucket_id = 'armytix-assets');

-- 11. DISABLE RLS ATAU BUAT POLICY PERMISSIVE UNTUK DEMO CLIENT-SIDE
ALTER TABLE public.store_settings ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.products ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.promo_codes ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.payment_methods ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.orders ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Allow all store_settings" ON public.store_settings;
CREATE POLICY "Allow all store_settings" ON public.store_settings FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Allow all profiles" ON public.profiles;
CREATE POLICY "Allow all profiles" ON public.profiles FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Allow all products" ON public.products;
CREATE POLICY "Allow all products" ON public.products FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Allow all promo_codes" ON public.promo_codes;
CREATE POLICY "Allow all promo_codes" ON public.promo_codes FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Allow all payment_methods" ON public.payment_methods;
CREATE POLICY "Allow all payment_methods" ON public.payment_methods FOR ALL USING (true) WITH CHECK (true);

DROP POLICY IF EXISTS "Allow all orders" ON public.orders;
CREATE POLICY "Allow all orders" ON public.orders FOR ALL USING (true) WITH CHECK (true);
