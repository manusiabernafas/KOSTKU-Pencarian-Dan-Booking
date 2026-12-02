# PRODUCT REQUIREMENTS DOCUMENT (PRD)

# KostKu --- Pencarian & Booking Kost

**Tagline:** Cari Kost Jadi Lebih Mudah, Booking Lebih Cepat.

  Informasi            Keterangan
  -------------------- --------------------------
  Nama aplikasi        KostKu
  Jenis aplikasi       Mobile Android
  Versi dokumen        1.0
  Status               Rancangan / MVP
  Platform             Android
  Framework            Flutter
  Bahasa pemrograman   Dart
  Database lokal       SQLite
  Database cloud       Firebase Cloud Firestore
  Autentikasi          Firebase Authentication
  Penyimpanan foto     Firebase Storage
  Peta                 Google Maps
  Target pengguna      Mahasiswa dan pekerja

------------------------------------------------------------------------

## 1. Latar Belakang

Mencari tempat kost yang sesuai dengan kebutuhan sering kali membutuhkan
waktu karena informasi lokasi, harga, fasilitas, dan kondisi kamar
tersebar di berbagai sumber. Calon penghuni juga perlu memastikan lokasi
kost, melihat kondisi kamar, serta mengetahui proses pemesanan sebelum
memutuskan untuk menyewa.

KostKu dirancang sebagai aplikasi Android untuk membantu pengguna
mencari dan memesan kost melalui satu aplikasi. Aplikasi menyediakan
daftar kost, pencarian dan filter, detail fasilitas, lokasi pada peta,
foto kamar, pemesanan, serta riwayat booking.

## 2. Tujuan Produk

1.  Mempermudah pengguna mencari kost berdasarkan nama, lokasi, dan
    harga.
2.  Menyediakan informasi kost yang terstruktur, termasuk fasilitas dan
    foto kamar.
3.  Menampilkan lokasi kost melalui peta.
4.  Memudahkan pengguna mengajukan pemesanan kost.
5.  Menyediakan riwayat dan status pemesanan.
6.  Menyimpan data secara lokal dan cloud agar dapat digunakan sesuai
    kondisi koneksi.

## 3. Target Pengguna

  -----------------------------------------------------------------------
  Pengguna                            Kebutuhan
  ----------------------------------- -----------------------------------
  Mahasiswa                           Mencari kost dekat kampus dengan
                                      harga sesuai anggaran.

  Pekerja                             Mencari kost dekat tempat kerja
                                      atau lokasi aktivitas.

  Calon penghuni                      Membandingkan harga, fasilitas,
                                      foto, dan lokasi kost.

  Admin/pengelola                     Mengelola informasi kost dan
                                      memproses permintaan booking.
  -----------------------------------------------------------------------

**Pembagian peran MVP:** - **Pengguna:** mencari kost, melihat detail,
menyimpan favorit, melakukan booking, dan melihat riwayat. -
**Admin/pengelola:** mengelola data kost dan memperbarui status booking.

## 4. Ruang Lingkup Produk

### 4.1 Fitur yang termasuk dalam MVP

-   Registrasi, login, dan logout.
-   Beranda dan daftar kost.
-   Pencarian kost berdasarkan nama.
-   Filter berdasarkan harga dan lokasi.
-   Detail kost dan fasilitas.
-   Peta lokasi kost.
-   Pengambilan foto menggunakan kamera dan pemilihan foto dari galeri.
-   Booking kost.
-   Riwayat dan status booking.
-   Favorit kost.
-   Profil pengguna.
-   Penyimpanan lokal SQLite.
-   Sinkronisasi data dengan Firebase.

### 4.2 Fitur di luar prioritas MVP

Fitur berikut dapat dikembangkan setelah fitur inti berjalan: -
Pembayaran online melalui payment gateway. - Chat langsung dengan
pemilik kost. - Notifikasi push. - Rekomendasi kost berbasis AI. -
Verifikasi identitas pemilik kost. - Dashboard analitik.

**Batasan penting:** pembayaran online sungguhan tidak menjadi syarat
MVP. Proses pembayaran dapat ditampilkan sebagai simulasi atau informasi
pembayaran. Jangan menyatakan booking sudah dibayar jika belum ada
integrasi dan verifikasi pembayaran.

## 5. Kebutuhan Fungsional

  -----------------------------------------------------------------------
  Kode              Fitur             Deskripsi         Prioritas
  ----------------- ----------------- ----------------- -----------------
  FR-01             Register          Pengguna membuat  Wajib
                                      akun menggunakan  
                                      nama, email,      
                                      nomor HP, dan     
                                      password.         

  FR-02             Login             Pengguna masuk    Wajib
                                      menggunakan email 
                                      dan password.     

  FR-03             Logout            Pengguna keluar   Wajib
                                      dari akun.        

  FR-04             Beranda           Sistem            Wajib
                                      menampilkan       
                                      daftar kost.      

  FR-05             Pencarian         Pengguna mencari  Wajib
                                      kost berdasarkan  
                                      nama.             

  FR-06             Filter            Pengguna          Wajib
                                      menyaring kost    
                                      berdasarkan       
                                      rentang harga dan 
                                      lokasi.           

  FR-07             Detail kost       Sistem            Wajib
                                      menampilkan       
                                      deskripsi, harga, 
                                      fasilitas, foto,  
                                      dan alamat kost.  

  FR-08             Peta              Sistem            Wajib
                                      menampilkan titik 
                                      lokasi kost pada  
                                      peta.             

  FR-09             Kamera/galeri     Pengguna          Wajib
                                      mengambil foto    
                                      atau memilih foto 
                                      kamar dari galeri 
                                      sesuai hak        
                                      aksesnya.         

  FR-10             Booking           Pengguna memilih  Wajib
                                      tanggal masuk dan 
                                      durasi sewa, lalu 
                                      mengirim          
                                      permintaan        
                                      booking.          

  FR-11             Riwayat           Pengguna melihat  Wajib
                                      daftar booking    
                                      dan statusnya.    

  FR-12             Favorit           Pengguna          Tambahan
                                      menyimpan dan     
                                      menghapus kost    
                                      dari daftar       
                                      favorit.          

  FR-13             Profil            Pengguna melihat  Tambahan
                                      dan memperbarui   
                                      informasi profil. 

  FR-14             SQLite            Aplikasi          Wajib
                                      menyimpan data    
                                      yang diperlukan   
                                      secara lokal.     

  FR-15             Firebase          Aplikasi membaca  Wajib
                                      dan menyimpan     
                                      data cloud.       

  FR-16             Pengelolaan kost  Admin menambah,   Disarankan
                                      mengubah, dan     
                                      menghapus         
                                      informasi kost.   

  FR-17             Pengelolaan       Admin memperbarui Wajib untuk alur
                    booking           status permintaan admin
                                      booking.          
  -----------------------------------------------------------------------

## 6. Kebutuhan Nonfungsional

1.  **Kemudahan penggunaan:** antarmuka sederhana dan mudah dipahami
    pengguna baru.
2.  **Kompatibilitas:** aplikasi ditujukan untuk perangkat Android yang
    mendukung versi Flutter yang digunakan.
3.  **Keamanan:** password dikelola oleh Firebase Authentication, bukan
    disimpan sebagai teks biasa di database aplikasi.
4.  **Privasi:** pengguna hanya dapat membaca dan mengubah data booking
    miliknya sendiri.
5.  **Keamanan cloud:** Firestore dan Storage harus menggunakan Firebase
    Security Rules yang membatasi akses berdasarkan autentikasi dan
    kepemilikan data.
6.  **Penanganan koneksi:** aplikasi menampilkan pesan yang jelas ketika
    internet tidak tersedia atau permintaan cloud gagal.
7.  **Kinerja:** ukuran foto dikompresi atau dibatasi sebelum diunggah
    agar penggunaan data dan waktu unggah tetap wajar.
8.  **Konsistensi data:** aplikasi menghindari booking ganda untuk kamar
    yang sama pada periode yang bertabrakan melalui pemeriksaan
    ketersediaan di sisi server atau proses admin.

## 7. Alur Utama Pengguna

### 7.1 Alur autentikasi

1.  Pengguna membuka aplikasi.
2.  Jika belum memiliki akun, pengguna memilih Register.
3.  Pengguna mengisi data pendaftaran.
4.  Sistem memvalidasi dan membuat akun.
5.  Pengguna login.
6.  Jika login berhasil, sistem membuka Beranda.

### 7.2 Alur pencarian kost

1.  Pengguna membuka Beranda.
2.  Pengguna memasukkan kata kunci atau memilih filter.
3.  Sistem menampilkan daftar kost yang sesuai.
4.  Pengguna memilih salah satu kost.
5.  Sistem menampilkan detail, foto, fasilitas, harga, dan alamat.
6.  Pengguna dapat melihat titik lokasi kost pada peta.

### 7.3 Alur booking

1.  Pengguna harus login.
2.  Pengguna memilih kost dan membuka halaman detail.
3.  Pengguna memilih tanggal masuk dan durasi sewa.
4.  Sistem memeriksa ketersediaan kamar.
5.  Jika kamar tersedia, sistem menampilkan ringkasan booking.
6.  Pengguna mengonfirmasi permintaan.
7.  Sistem menyimpan booking dengan status **Menunggu Konfirmasi**.
8.  Admin memeriksa permintaan dan memperbarui status menjadi
    **Dikonfirmasi** atau **Ditolak**.
9.  Pengguna melihat perubahan status pada halaman Riwayat.

### 7.4 Status booking

  -----------------------------------------------------------------------
  Status                              Arti
  ----------------------------------- -----------------------------------
  Menunggu Konfirmasi                 Booking telah dikirim dan menunggu
                                      pemeriksaan admin.

  Dikonfirmasi                        Booking disetujui admin.

  Ditolak                             Booking tidak disetujui.

  Dibatalkan                          Booking dibatalkan sesuai aturan
                                      aplikasi.

  Selesai                             Masa sewa atau proses booking telah
                                      selesai.
  -----------------------------------------------------------------------

## 8. Rancangan Halaman

  -----------------------------------------------------------------------
  Halaman                             Komponen utama
  ----------------------------------- -----------------------------------
  Splash screen                       Logo dan nama KostKu.

  Login                               Email, password, tombol masuk,
                                      tautan register.

  Register                            Nama lengkap, email, nomor HP,
                                      password.

  Beranda                             Kolom pencarian, filter, daftar
                                      kost, navigasi bawah.

  Detail kost                         Foto, nama, harga, alamat,
                                      fasilitas, ketersediaan, tombol
                                      booking.

  Peta                                Peta dan penanda lokasi kost.

  Form booking                        Tanggal masuk, durasi sewa,
                                      ringkasan pesanan, tombol
                                      konfirmasi.

  Riwayat                             Daftar booking, tanggal, kost, dan
                                      status.

  Favorit                             Daftar kost yang disimpan pengguna.

  Kamera/foto                         Ambil foto, pilih dari galeri,
                                      preview, dan simpan/unggah.

  Profil                              Informasi pengguna dan tombol
                                      logout.

  Admin kost                          Form tambah/edit/hapus kost dan
                                      pengelolaan status booking.
  -----------------------------------------------------------------------

### Navigasi utama

Bottom Navigation menggunakan empat menu: 1. **Beranda:** daftar dan
pencarian kost. 2. **Favorit:** kost yang disimpan. 3. **Pesanan:**
riwayat booking. 4. **Profil:** informasi akun.

## 9. Rancangan Database

### 9.1 SQLite --- database lokal

Tabel yang disarankan:

  -----------------------------------------------------------------------
  Tabel                   Kolom utama             Keterangan
  ----------------------- ----------------------- -----------------------
  users                   id, name, email, phone  Profil lokal pengguna.

  kost                    id, name, address,      Data kost yang
                          price, latitude,        tersimpan/cached.
                          longitude,              
                          available_rooms         

  photos                  id, kost_id,            Referensi foto kost.
                          image_path, image_url   

  favorites               id, user_id, kost_id    Kost favorit pengguna.

  bookings                id, user_id, kost_id,   Data booking lokal.
                          check_in, duration,     
                          status, created_at      
  -----------------------------------------------------------------------

Gunakan tipe data yang sesuai dan tetapkan primary key serta foreign
key. Simpan tanggal dalam format yang konsisten, misalnya ISO 8601.

### 9.2 Cloud Firestore

Struktur koleksi yang disarankan:

``` text
users/
  {user_id}
    name
    email
    phone
    created_at

kost/
  {kost_id}
    name
    address
    price
    facilities
    latitude
    longitude
    available_rooms
    photo_urls

bookings/
  {booking_id}
    user_id
    kost_id
    check_in
    duration
    status
    created_at

favorites/
  {favorite_id}
    user_id
    kost_id
```

### 9.3 Firebase Storage

``` text
kostku/
  rooms/
    {kost_id}/
      foto_1.jpg
      foto_2.jpg
  profile/
    {user_id}/
      profile.jpg
```

File foto disimpan di Firebase Storage. Firestore menyimpan URL atau
metadata foto, bukan isi file gambar. Untuk foto yang baru diambil dan
belum diunggah, aplikasi dapat menyimpan path lokal sementara.

### 9.4 Aturan sinkronisasi

-   SQLite digunakan sebagai penyimpanan lokal/cache.
-   Firestore menjadi sumber data cloud untuk data kost dan booking.
-   Data booking yang dibuat secara offline diberi penanda belum
    tersinkronisasi.
-   Saat koneksi tersedia, aplikasi mengirim perubahan yang belum
    tersinkronisasi.
-   Aplikasi mencatat hasil sinkronisasi agar data tidak terkirim
    berulang tanpa kontrol.
-   Konflik perubahan perlu ditangani, terutama pada ketersediaan kamar
    dan status booking.

## 10. Teknologi dan Tools

  -----------------------------------------------------------------------
  Kebutuhan                           Teknologi
  ----------------------------------- -----------------------------------
  Mobile app                          Flutter

  Bahasa                              Dart

  Autentikasi                         Firebase Authentication

  Database lokal                      SQLite (`sqflite`)

  Database cloud                      Cloud Firestore

  Penyimpanan foto                    Firebase Storage

  Kamera dan galeri                   `image_picker`

  Lokasi perangkat                    `geolocator`

  Peta                                Google Maps Flutter

  Pengelolaan state                   `setState` atau solusi sederhana
                                      seperti Provider

  IDE                                 Android Studio / Visual Studio Code

  Pengujian                           Flutter test dan pengujian manual
  -----------------------------------------------------------------------

**Catatan integrasi:** Google Maps memerlukan konfigurasi API key dan
dapat memerlukan pengaturan billing pada Google Cloud. Siapkan
konfigurasi ini lebih awal. Jika tidak memungkinkan, gunakan alternatif
peta yang sesuai dengan batasan proyek.

## 11. Kriteria Keberhasilan / Acceptance Criteria

  -----------------------------------------------------------------------
  No.                     Skenario pengujian      Kriteria berhasil
  ----------------------- ----------------------- -----------------------
  1                       Register                Akun baru berhasil
                                                  dibuat dan validasi
                                                  berjalan.

  2                       Login                   Pengguna berhasil masuk
                                                  dengan kredensial yang
                                                  benar.

  3                       Logout                  Sesi pengguna berakhir
                                                  dan kembali ke halaman
                                                  login.

  4                       Daftar kost             Daftar kost dapat
                                                  ditampilkan.

  5                       Pencarian/filter        Hasil berubah sesuai
                                                  kata kunci atau filter.

  6                       Detail kost             Informasi dan fasilitas
                                                  kost tampil dengan
                                                  benar.

  7                       Peta                    Titik lokasi kost
                                                  tampil pada peta.

  8                       Kamera/galeri           Pengguna dapat
                                                  mengambil atau memilih
                                                  foto dan melihat
                                                  preview.

  9                       Booking                 Booking tersimpan
                                                  dengan data dan status
                                                  yang benar.

  10                      Riwayat                 Pengguna hanya melihat
                                                  riwayat booking
                                                  miliknya.

  11                      SQLite                  Data lokal dapat dibaca
                                                  kembali setelah
                                                  aplikasi ditutup dan
                                                  dibuka.

  12                      Firebase                Data berhasil dikirim
                                                  dan dibaca dari cloud.

  13                      Keamanan                Pengguna tidak dapat
                                                  mengakses data privat
                                                  pengguna lain.

  14                      APK                     Build release berhasil
                                                  dipasang dan dijalankan
                                                  pada perangkat uji.
  -----------------------------------------------------------------------

## 12. Rencana Pengerjaan Berdasarkan Pertemuan

  -----------------------------------------------------------------------
  Pertemuan               Fokus                   Output
  ----------------------- ----------------------- -----------------------
  10                      Kelompok, tema,         PRD dan rancangan
                          wireframe, dan navigasi aplikasi

  11                      Login, register, logout Modul autentikasi
                                                  berfungsi

  12                      Kamera, galeri, dan     Fitur device berfungsi
                          lokasi                  

  13                      SQLite dan CRUD         Data lokal berfungsi

  14                      Firebase dan            Data cloud berfungsi
                          sinkronisasi            

  15                      Testing, perbaikan bug, APK siap demo
                          build release           

  UAS                     Presentasi dan          Proyek akhir
                          demonstrasi             dipresentasikan
  -----------------------------------------------------------------------

### Target pekerjaan per pertemuan

**Pertemuan 10** - Menetapkan ruang lingkup MVP. - Membuat wireframe
halaman. - Menyusun diagram alur dan ERD.

**Pertemuan 11** - Membuat project Flutter. - Membuat halaman login dan
register. - Menghubungkan Firebase Authentication. - Menguji login dan
logout.

**Pertemuan 12** - Mengintegrasikan kamera dan galeri. - Membuat preview
foto. - Mengintegrasikan peta dan lokasi kost.

**Pertemuan 13** - Membuat tabel SQLite. - Mengimplementasikan CRUD data
kost. - Menyimpan booking dan riwayat secara lokal.

**Pertemuan 14** - Menghubungkan Cloud Firestore. - Menghubungkan
Firebase Storage. - Menguji pembacaan dan penyimpanan data cloud. -
Menambahkan sinkronisasi dasar.

**Pertemuan 15** - Menguji seluruh fitur. - Memperbaiki bug. - Menguji
aturan keamanan Firebase. - Membuat APK release.

**UAS** - Menjelaskan tujuan dan fitur aplikasi. - Mendemonstrasikan
alur login sampai booking. - Menunjukkan data lokal dan cloud. -
Menunjukkan hasil build APK.

## 13. Risiko dan Mitigasi

  -----------------------------------------------------------------------
  Risiko                              Mitigasi
  ----------------------------------- -----------------------------------
  Konfigurasi Firebase bermasalah     Uji koneksi Firebase sejak
                                      Pertemuan 11.

  API peta tidak berjalan             Siapkan alternatif peta dan uji API
                                      key lebih awal.

  Izin kamera ditolak                 Tampilkan pesan dan sediakan
                                      pilihan galeri.

  Upload foto lambat                  Kompres foto dan batasi ukuran
                                      file.

  Data lokal dan cloud berbeda        Gunakan aturan sinkronisasi dan
                                      penanda status sinkronisasi.

  Booking ganda                       Periksa ketersediaan sebelum
                                      konfirmasi dan validasi perubahan
                                      status.

  Waktu pengerjaan terbatas           Prioritaskan fitur wajib MVP dan
                                      tunda fitur opsional.
  -----------------------------------------------------------------------

## 14. Batasan dan Asumsi

1.  Aplikasi versi pertama berfokus pada Android.
2.  Data kost awal dapat dimasukkan oleh admin sebagai data contoh.
3.  Pengguna dapat melihat informasi kost tanpa harus melakukan booking;
    login diwajibkan saat membuat booking.
4.  Booking merupakan permintaan pemesanan yang menunggu konfirmasi
    admin.
5.  Pembayaran online sungguhan tidak termasuk dalam MVP.
6.  Penggunaan kamera dan lokasi memerlukan izin perangkat.
7.  Ketersediaan kost harus diperbarui oleh admin agar informasi tidak
    menyesatkan.
8.  Aplikasi membutuhkan koneksi internet untuk autentikasi dan
    sinkronisasi cloud.

## 15. Penutup

KostKu merupakan aplikasi pencarian dan pemesanan kost berbasis Android
yang dirancang untuk membantu mahasiswa dan pekerja menemukan tempat
tinggal sesuai kebutuhan. Dengan fitur pencarian, detail fasilitas,
lokasi peta, foto kamar, booking, dan riwayat pemesanan, aplikasi
diharapkan memberikan pengalaman pencarian kost yang lebih mudah dan
terstruktur.

Pengembangan dilakukan secara bertahap menggunakan Flutter, SQLite, dan
Firebase sesuai milestone perkuliahan, dengan fokus pada penyelesaian
fitur inti agar aplikasi siap diuji dan didemonstrasikan pada UAS.
