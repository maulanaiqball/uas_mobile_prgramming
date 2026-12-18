# Shopee UAS App (`shopee_uas_app`)

Aplikasi katalog *e-commerce* berbasis **Flutter** dan **Dart** yang dikembangkan sebagai kelanjutan dari tugas UTS Pemrograman Mobile ke tahap UAS. Aplikasi mempertahankan alur utama UTS (katalog produk *grid* bergaya Shopee, pencarian *real-time*, halaman detail dengan galeri *thumbnail*, keranjang belanja, dan simulasi *checkout*) lalu menambahkan navigasi terpadu (`AppShell`), eksplorasi kategori berbasis API, *wishlist*, riwayat pesanan (`OrdersPage`), serta profil dan pengaturan (`ProfilePage`).

---

## Ringkasan Pengembangan (UTS → UAS)

* **Pertahankan dari UTS:** Pengambilan daftar produk dinamis via HTTP GET, konversi JSON ke *class model* Dart, penanganan status `FutureBuilder` (*loading*, *success*, *error*), pencarian *real-time*, halaman detail produk, dan keranjang belanja.
* **Penambahan di UAS:**
  * Navigasi terpadu lintas halaman menggunakan `NavigationRail` (layar lebar/desktop) dan `BottomNavigationBar` (layar sempit/mobile) ditambah *named routes* (`/cart`, `/wishlist`, `/orders`, `/profile`).
  * Halaman **Kategori (`CategoryPage`)** dengan pemanggilan API bertingkat (daftar kategori lalu produk per kategori) dan *slider* batas harga.
  * Halaman **Wishlist (`WishlistPage`)** untuk menyimpan produk favorit, memindahkannya ke keranjang, atau menghapusnya.
  * Halaman **Riwayat Pesanan (`OrdersPage`)** untuk mencatat invoice dari *checkout* keranjang maupun *Beli Sekarang*.
  * Halaman **Profil & Pengaturan (`ProfilePage`)** untuk mengganti mata uang tampilan (IDR/USD) dan kepadatan *grid* desktop (4 vs 6 kolom).

---

## Fitur Utama & Cara Penggunaan

### 1. Katalog Produk & Pencarian (`CatalogPage` — `lib/main.dart`)
* **Fungsi:** Menampilkan rekomendasi produk dalam *grid* responsif, mendukung pencarian instan, pengurutan, dan *badge* jumlah item pada ikon keranjang.
* **Cara penggunaan:**
  1. Buka aplikasi; secara otomatis berada di tab **Katalog**.
  2. Ketik nama produk atau kategori pada kolom pencarian di *AppBar* untuk memfilter daftar secara langsung.
  3. Pilih opsi pada dropdown **Urutkan** (*Default*, *Harga Terendah*, *Harga Tertinggi*, *Rating Tertinggi*).
  4. Tekan ikon **hati** di pojok kartu untuk *toggle* wishlist tanpa keluar dari katalog, atau klik kartu untuk membuka `DetailPage`.
  5. Tekan ikon **keranjang** di kanan atas untuk masuk ke rute `/cart`.

### 2. Eksplorasi Kategori API & Filter Harga (`CategoryPage` — `lib/category_page.dart`)
* **Fungsi:** Memuat daftar kategori dari API secara asinkron, mengambil produk berdasarkan *slug* kategori terpilih, dan menyaringnya berdasarkan batas harga.
* **Cara penggunaan:**
  1. Pindah ke tab **Kategori** (via `NavigationRail`, `BottomNavigationBar`, atau tombol *Kategori* di *header* lebar).
  2. Geser dan pilih salah satu `ChoiceChip` kategori untuk memuat ulang daftar produk kategori tersebut.
  3. Geser **Batas Harga** untuk menyaring produk yang tampil pada *grid*.
  4. Klik produk untuk melihat rinciannya di `DetailPage`.

### 3. Rincian Produk, Galeri & Aksi Pembelian (`DetailPage` — `lib/detail_page.dart`)
* **Fungsi:** Menampilkan galeri gambar interaktif, harga sesuai pengaturan kurs, pemilih kuantitas, spesifikasi/deskripsi di bagian bawah, serta aksi keranjang, *Beli Sekarang*, dan *wishlist*.
* **Cara penggunaan:**
  1. Klik salah satu *thumbnail* di bawah gambar utama untuk mengganti gambar pratinjau.
  2. Atur jumlah barang menggunakan tombol `-` dan `+` pada bagian **Kuantitas**.
  3. Tekan **Masukkan Keranjang** untuk menambah item sesuai kuantitas ke keranjang (muncul `SnackBar` konfirmasi).
  4. Tekan **Beli Sekarang** untuk langsung membuat invoice pesanan baru (`INV-...`) dan membuka dialog konfirmasi dengan tautan ke **Riwayat Pesanan**.
  5. Gunakan tombol hati di *AppBar* atau tombol **Wishlist** untuk menyimpan/menghapus produk favorit.

### 4. Keranjang Belanja & Checkout (`CartPage` — `lib/cart_page.dart`)
* **Fungsi:** Mengelola kuantitas item, menghitung subtotal dan total pembayaran secara reaktif, serta memproses *checkout* menjadi catatan pesanan.
* **Cara penggunaan:**
  1. Buka `/cart` dari ikon keranjang di *header*/*AppBar* atau pintasan di **Profil**.
  2. Gunakan tombol `-` / `+` untuk mengubah jumlah (jumlah `0` otomatis menghapus item) atau ikon hapus untuk membuang baris tertentu.
  3. Periksa **Total Pembayaran** di *bottom bar*, lalu tekan **Checkout**.
  4. Pada dialog **Checkout Berhasil**, pilih **Lihat Pesanan** untuk berpindah ke `/orders`.

### 5. Wishlist (`WishlistPage` — `lib/wishlist_page.dart`)
* **Fungsi:** Menyimpan daftar produk yang ditandai favorit dari halaman mana pun dan memudahkan pemindahan ke keranjang.
* **Cara penggunaan:**
  1. Buka tab **Wishlist** (atau rute `/wishlist`).
  2. Klik ikon keranjang pada item untuk memindahkannya ke keranjang, klik ikon hapus untuk mengeluarkannya, atau klik kartu untuk membuka `DetailPage`.

### 6. Riwayat Pesanan (`OrdersPage` — `lib/orders_page.dart`)
* **Fungsi:** Menampilkan daftar transaksi yang berhasil dibuat melalui *Checkout* keranjang maupun *Beli Sekarang* selama sesi aplikasi berjalan.
* **Cara penggunaan:**
  1. Buka tab **Pesanan** (atau rute `/orders`).
  2. Tinjau nomor invoice (`INV-...`), status (`Diproses`), rincian item beserta kuantitasnya, dan total pembayaran.

### 7. Profil & Pengaturan (`ProfilePage` — `lib/profile_page.dart`)
* **Fungsi:** Menampilkan ringkasan aktivitas akun serta mengubah preferensi tampilan yang berdampak langsung ke seluruh halaman via `StoreState`.
* **Cara penggunaan:**
  1. Buka tab **Profil** (atau rute `/profile`).
  2. Aktifkan/matikan **Tampilkan Harga dalam Rupiah (IDR)** untuk beralih antara format `Rp` (kurs acuan 15.000/USD) dan `USD`.
  3. Aktifkan/matikan **Grid Katalog Padat (6 Kolom Desktop)** untuk mengubah jumlah kolom katalog di layar lebar.
  4. Gunakan pintasan **Buka Keranjang** atau **Buka Riwayat Pesanan** untuk navigasi cepat.

---

## Integrasi API & Pengolahan Data

* **Sumber API:** [DummyJSON Products API](https://dummyjson.com/docs/products)
  * Katalog utama: `GET https://dummyjson.com/products?limit=60`
  * Daftar kategori: `GET https://dummyjson.com/products/categories`
  * Produk per kategori: `GET https://dummyjson.com/products/category/<slug>`
* **Atribut yang dipetakan (`lib/product_model.dart`):**
  * `CategoryItem`: `slug`, `name`, `url`
  * `Product`: `id`, `title`, `description`, `category`, `price`, `rating`, `thumbnail`, `images`
* **State & Asinkron:** `FutureBuilder` menangani *loading*, *error* (dengan tombol **Coba Lagi**), dan *success*; `StoreState` (`ChangeNotifier`, instance global `storeState` di `lib/app_state.dart`) menyinkronkan keranjang, *wishlist*, riwayat pesanan, mata uang, dan mode *grid* lewat `AnimatedBuilder`.

---

## Struktur Folder & Berkas Utama

```text
shopee_uas_app/
├── lib/
│   ├── main.dart           # Entry point, named routes, AppShell, CatalogPage
│   ├── app_state.dart      # StoreState (ChangeNotifier), CartEntry, OrderRecord, tema
│   ├── product_model.dart  # ProductResponse, Product, CategoryItem (fromJson)
│   ├── category_page.dart  # Eksplorasi kategori API + slider batas harga
│   ├── detail_page.dart    # Galeri thumbnail, kuantitas, wishlist, Beli Sekarang
│   ├── cart_page.dart      # Manajemen kuantitas, total, checkout ke OrdersPage
│   ├── wishlist_page.dart  # Daftar favorit + pindah ke keranjang
│   ├── orders_page.dart    # Riwayat invoice pesanan
│   └── profile_page.dart   # Ringkasan akun, toggle IDR/USD & grid padat
├── test/
│   └── widget_test.dart    # Widget test dasar untuk ShopeeUasApp
└── pubspec.yaml            # Dependensi Flutter & package http

```

---

## Teknologi & Package

* **Flutter & Dart** (SDK sesuai lingkungan pengembangan)
* **`http`** (`package:http/http.dart`) untuk permintaan HTTP GET asinkron ke REST API

---

## Langkah Menjalankan Aplikasi

```bash
git clone <URL_REPOSITORI_GITHUB_PUBLIC_ANDA>
cd shopee_uas_app
flutter pub get
flutter analyze
flutter test

```

Jalankan sesuai target perangkat:

```bash
# Desktop Linux (direkomendasikan untuk layout lebar/NavRail)
flutter run -d linux

# Web (Chrome)
flutter run -d chrome

> Catatan: data keranjang, *wishlist*, dan riwayat pesanan disimpan di memori sesi (`StoreState`) dan tidak persisten setelah aplikasi ditutup total.
