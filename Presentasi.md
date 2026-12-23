### **Bagian Orang 1 — Pembukaan, Arsitektur, Tema & Alur Awal**

> "Selamat pagi/siang Bapak/Ibu dosen dan teman-teman semua. Kami dari kelompok KostKu ingin mempresentasikan hasil pengembangan aplikasi kami, yaitu **KostKu — Aplikasi Pencarian dan Booking Kost**."
> 
> "Latar belakang dibuatnya KostKu cukup sederhana. Banyak mahasiswa maupun pekerja kesulitan mencari kost karena informasi harga, fasilitas, foto kamar, dan lokasi masih tersebar di berbagai tempat. Melalui KostKu, semua informasi itu kami satukan dalam satu aplikasi yang terstruktur."
> 
> "Secara teknis, aplikasi ini kami bangun menggunakan **Flutter** dengan bahasa **Dart**, dan menerapkan arsitektur modular berbasis **GetX**. \[Tampilkan struktur folder lib/app/\] Di dalam folder lib/app, kode kami pisahkan berdasarkan fungsinya: ada models untuk struktur data, views untuk tampilan, controllers untuk logika, bindings untuk injeksi dependensi, routes dan middlewares untuk navigasi serta keamanan rute, services untuk integrasi API dan GPS, serta theme dan widgets untuk komponen UI yang bisa dipakai ulang."
> 
> \[Tampilkan file main.dart\]"Saat aplikasi dijalankan, fungsi main() pertama kali menginisialisasi GetStorage untuk penyimpanan lokal ringan, mendaftarkan SettingsController dan AuthController secara permanen, lalu membaca preferensi mode gelap atau terang (isDarkMode) sebelum membuka halaman awal di rute /splash."
> 
> \[Tampilkan file app\_routes.dart & app\_pages.dart\]"Untuk navigasi, kami mendefinisikan 12 rute di AppRoutes dan AppPages, lengkap dengan animasi transisi dan Binding di auth\_binding.dart. Dengan Get.lazyPut, controller hanya dibuat saat halamannya dibutuhkan sehingga penggunaan memori lebih efisien."
> 
> \[Tampilkan Splash → Welcome → Role Selection di aplikasi\]"Untuk identitas visual, kami menggunakan tema **Material 3** di kostku\_theme.dart dengan palet warna hangat—_warm cream_, _ivory card_, _espresso brown_, dan _caramel accent_—serta dukungan **Dark Mode** yang otomatis tersimpan saat aplikasi ditutup."
> 
> "Alur pertama yang dilihat pengguna adalah **Splash Screen**. Sambil menampilkan animasi logo dan indikator titik loading, SplashController memeriksa apakah token login masih tersimpan di perangkat. Kalau sudah login, pengguna langsung masuk ke Beranda. Kalau belum, diarahkan ke halaman **Welcome** yang berisi carousel 3 slide dengan tombol **Masuk** dan **Daftar Sekarang**."
> 
> "Jika pengguna memilih **Daftar Sekarang**, mereka masuk ke halaman **Pilih Peran**—yaitu sebagai **Pencari Kost (User)** untuk mahasiswa dan pekerja, atau **Pemilik Kost (Admin)** untuk pengelola properti. Peran yang dipilih dikirim sebagai argumen ke halaman registrasi. Selanjutnya, proses autentikasi dan keamanan sesi akan dijelaskan oleh rekan saya, **\[Nama Orang 2\]**."

### **Bagian Orang 2 — Autentikasi, Keamanan Sesi, Middleware, Notifikasi & Testing**

> "Terima kasih **\[Nama Orang 1\]**. Saya akan menjelaskan bagaimana sistem autentikasi, penyimpanan sesi, validasi form, dan proteksi halaman bekerja di KostKu."
> 
> \[Tampilkan file auth\_service.dart\]"Pertama, di lapisan komunikasi server ada AuthService. Kelas ini mengirim request HTTP POST ke endpoint /login dan /register menggunakan **ReqRes API** sebagai backend sementara hingga server produksi siap. Kami menambahkan batas waktu _timeout_ 15 detik, parsing JSON yang aman, dan pemetaan pesan error—misalnya akun tidak ditemukan, kata sandi kosong, koneksi terputus, atau HTTP 429—agar pesan yang muncul ke pengguna jelas dalam bahasa Indonesia. Untuk akun uji coba, kami menggunakan eve.holt@reqres.in dengan password cityslicka."
> 
> \[Tampilkan file auth\_controller.dart\]"Selanjutnya, hasil login dikelola oleh AuthController. Token autentikasi beserta data sesi pengguna—nama, email, nomor telepon, peran, dan nama properti—kami simpan secara aman menggunakan **FlutterSecureStorage**, bukan teks biasa di penyimpanan umum. Saat pengguna menekan **Logout**, seluruh key di FlutterSecureStorage dihapus, state reaktif direset, dan pengguna langsung dikembalikan ke halaman Login."
> 
> \[Tampilkan file auth\_middleware.dart\]"Untuk mencegah pengguna yang belum login mengakses halaman privat seperti Beranda, Peta, atau Pengaturan, kami memasang **AuthMiddleware**. Middleware ini memeriksa status isAuthenticated sebelum rute dibuka; jika belum terautentikasi, akses otomatis dialihkan ke /login."
> 
> \[Demo Login salah → Login benar → Register → Lupa Kata Sandi\]"Di sisi antarmuka, semua form memiliki validasi real-time:
> 
> *   Pada **Login**, ada validasi format email, toggle sembunyi/tampilkan password, pilihan peran, banner error, dan popup status yang otomatis tertutup dalam 2 detik setelah login berhasil.
>     
> 
> *   Pada **Register**, tampilannya adaptif sesuai peran yang dipilih sebelumnya. Kalau memilih **Pemilik Kost (Admin)**, akan muncul kolom tambahan **Nama Properti Kost**. Selain itu ada validasi nomor WhatsApp minimal 9 digit, password minimal 8 karakter, dan wajib menyetujui Syarat & Ketentuan.
>     
> 
> *   Pada **Lupa Kata Sandi**, pengguna bisa memasukkan email atau nomor WhatsApp untuk menerima simulasi pengiriman kode OTP."
>     
> 
> "Semua dialog dan notifikasi memakai komponen yang bisa dipakai ulang di kostku\_auth\_widgets.dart, seperti KostkuStatusCard, showKostkuStatusDialog, dan showKostkuSuccessSnackbar. Kami juga menyediakan halaman **Popup & Notifikasi** (NotificationStatesView) untuk mempratinjau 4 status utama aplikasi."
> 
> \[Tampilkan singkat file auth\_test.dart\]"Untuk memastikan alur ini bebas error, kami menulis pengujian otomatis di test/auth\_test.dart menggunakan MockClient dan mock FlutterSecureStorage. Pengujiannya mencakup respon API sukses dan gagal, simpan-hapus token, redirect middleware, hingga alur navigasi antar halaman. Selanjutnya, fitur utama pencarian kost, GPS, dan peta akan dijelaskan oleh rekan saya, **\[Nama Orang 3\]**."

### **Bagian Orang 3 — Fitur Utama Kost, GPS, Peta Interaktif, Booking & Penutup**

> "Terima kasih **\[Nama Orang 2\]**. Sekarang saya akan menjelaskan fitur inti aplikasi KostKu, mulai dari data kost, deteksi lokasi GPS, peta interaktif, hingga proses favorit dan booking."
> 
> \[Tampilkan file kost\_model.dart\]"Di kost\_model.dart, kami membuat model KostModel yang memuat nama kost, tipe (Putra, Putri, Campur), area, alamat, catatan landmark, koordinat GPS, harga per bulan, rating, sisa kamar, fasilitas, dan foto. Saat ini tersedia **8 data contoh kost di Surabaya**, seperti di Gubeng, Sukolilo, Ketintang, Mulyorejo, Tegalsari, Rungkut, Wonokromo, dan Wiyung."
> 
> \[Tampilkan file location\_service.dart\]"Untuk fitur lokasi, LocationService memanfaatkan package **geolocator** dan menangani semua status izin dengan aman tanpa membuat aplikasi _crash_—baik saat GPS diizinkan, GPS nonaktif, izin ditolak sementara, maupun ditolak permanen lengkap dengan tombol untuk membuka Pengaturan perangkat."
> 
> "Setelah koordinat didapat, kami melakukan **reverse geocoding** secara berlapis: pertama melalui layanan geocoding native; jika gagal—misalnya di Flutter Web—otomatis beralih ke API **Nominatim OpenStreetMap**; dan jika masih offline, memakai fallback area Surabaya terdekat. Jarak ke setiap kost dihitung dengan Geolocator.distanceBetween serta fallback rumus **Haversine**."
> 
> \[Tampilkan file kost\_controller.dart\]"Seluruh logika pencarian, filter, favorit, dan booking diatur di KostController. Ketika pengguna mengetik kata kunci atau memilih filter tipe, area Surabaya, rentang harga (Rp 500 rb sampai Rp 3 jt), serta fasilitas, daftar kost otomatis disaring dan **diurutkan dari jarak terdekat** dengan posisi pengguna. Daftar favorit dan riwayat booking disimpan lokal menggunakan **GetStorage** agar datanya tetap ada walaupun aplikasi ditutup dan dibuka kembali."
> 
> \[Demo Beranda → Filter → Peta Interaktif → Detail & Booking → Favorit/Pesanan → Profil\]"Di halaman utama (HomeView), ada 4 tab navigasi bawah:
> 
> 2.  **Beranda**, berisi sapaan pengguna beserta badge perannya, kolom pencarian dengan badge jumlah filter aktif, chip kategori kost, banner GPS berwarna espresso yang bisa ditarik ulang untuk _refresh_, dan daftar rekomendasi kost.
>     
> 
> 4.  **Filter Pencarian** berupa _bottom sheet_ dengan RangeSlider harga dan tombol dinamis yang langsung menampilkan jumlah kost yang cocok.
>     
> 
> 6.  **Peta Lokasi Kost** (KostMapView), kami bangun dengan **flutter\_map dan OpenStreetMap**—bukan Google Maps agar bebas kendala API key berbayar. Di peta tampil marker harga yang bisa diklik, titik biru posisi GPS, kontrol zoom, serta tombol re-center. Tata letaknya juga responsif menggunakan LayoutBuilder: pada layar desktop/web tampil _split-screen_ dengan daftar di samping, sedangkan di layar mobile tampil kartu pratinjau di bagian bawah.
>     
> 
> 8.  Ketika kartu atau tombol **Lihat Detail** ditekan, muncul _draggable sheet_ detail kost lengkap dengan jarak dari posisi pengguna, fasilitas, tombol **Favorit**, dan **Ajukan Booking**. Riwayat booking langsung tercatat di tab **Pesanan** dengan status _Menunggu Konfirmasi Admin_. Terakhir, di tab **Profil**, pengguna dapat melihat info akun, menyegarkan GPS, membuka peta, mengatur **Mode Gelap**, dan **Logout**."
>     
> 
> \[Tampilkan singkat file location\_feature\_test.dart\]"Kami juga membuat pengujian otomatis di test/location\_feature\_test.dart dengan \_FakeLocationService untuk memverifikasi pengurutan kost terdekat saat GPS aktif, penanganan izin ditolak tanpa _crash_, filter area, serta tampilan peta bebas overflow di tiga ukuran layar: mobile (390×844), layar pendek (390×360), dan desktop (1200×720)."
> 
> "Sebagai catatan pengembangan selanjutnya sesuai dokumen PRD kami, aplikasi ini siap ditingkatkan dengan menghubungkan backend produksi atau Firebase dan SQLite, menambahkan fitur kamera/galeri untuk foto kamar, serta panel pengelolaan kost khusus untuk akun Pemilik/Admin."
> 
> "Sekian presentasi dan demo dari kelompok KostKu. Terima kasih atas perhatiannya, kami persilakan jika ada pertanyaan atau masukan."

### **Tips Singkat Saat Tampil**

*   **Sebelum demo langsung:** Cek splashDelay di splash\_controller.dart yang saat ini 10 detik, supaya saat demo kalian tidak diam menunggu terlalu lama (atau pakai waktu itu untuk menjelaskan animasi & checkAuthStatus()).
    

*   **Saat sesi tanya jawab:** Kalau ditanya soal perbedaan dengan PRD (Firebase/SQLite/Google Maps), jawab ringkas bahwa tahap ini memakai **ReqRes API + FlutterSecureStorage/GetStorage + OpenStreetMap (flutter\_map)** sebagai implementasi fungsional sementara agar semua fitur utama bisa berjalan dan diuji tanpa kendala API key.