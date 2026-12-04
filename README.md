# ARMYTIX - Full-Stack Concert Ticketing Web App (Supabase + GitHub)

## Panduan Instalasi & Konfigurasi

1. **Setup Database Supabase**:
   - Buka Dashboard Supabase Anda -> **SQL Editor**.
   - Salin seluruh isi file `supabase_setup.sql` dan jalankan (**Run**).
   - Script ini otomatis membuat tabel (`store_settings`, `profiles`, `products`, `promo_codes`, `payment_methods`, `orders`), bucket storage (`armytix-assets`), fungsi RPC login/registrasi/reset password, serta akun default Admin & Owner.

2. **Koneksi API Key Supabase**:
   - Pastikan `SUPABASE_URL` dan `SUPABASE_ANON_KEY` di bagian `<script>` pada `index.html` dan `admin.html` sesuai dengan kredensial Project Settings -> API di Supabase Anda.

3. **Akun Default Login (`admin.html`)**:
   - **Admin 1 (Operasional)**: `admin@armytix.id` | Password: `admin123`
   - **Owner / Admin 2 (Akses Penuh + Manajemen Akun Pelanggan)**: `owner@armytix.id` | Password: `owner123`

4. **Deploy ke GitHub Pages**:
   - Upload `index.html` dan `admin.html` ke root repository GitHub Anda.
   - Aktifkan **Settings -> Pages -> Branch: main / root**.
