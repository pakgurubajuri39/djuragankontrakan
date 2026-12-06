# DJuragan Kontrakan (Godot 4.3)

Game tycoon kontrakan 3D isometrik oleh Pak GuruAI Studio. Layar adaptif: Portrait dan Landscape (Mobile, Web, Windows). Seluruh model 3D dibuat prosedural
(tanpa aset eksternal) memakai pustaka `meshkit.gd`, `mats.gd`, `polish.gd`, `human.gd`.

## Menjalankan
1. Buka folder ini di Godot 4.3 (renderer: GL Compatibility) lalu tekan F5.
2. Desktop: geser peta dengan drag, zoom dengan scroll, WASD/panah untuk menggeser, V untuk reset kamera, Esc untuk menu.
3. Layar sentuh: geser 1 jari, cubit 2 jari untuk zoom, ketuk bangunan atau papan DIJUAL.

## Struktur script (`scripts/`)
| Kelompok | File |
|---|---|
| Inti | `main.gd`, `g.gd` (state, ekonomi, drama, simpan/muat, audio), `data.gd` (database), `title.gd` |
| Dunia 3D | `scene3d.gd` (kamera ortografik, kontrol, peta, siang-malam), `kontrakan_models.gd` (Tier 1/2/3, lahan, warung, rumah tetangga), `meshkit.gd`, `mats.gd`, `polish.gd`, `human.gd`, `interior3d.gd`, `village_life.gd`, `traffic.gd`, `rain_fx.gd` |
| UI | `ui_kit.gd`, `hud.gd`, `modal.gd`, `world.gd` (pengendali), `dialog_ui.gd`, `chat_ui.gd`, `panel_*.gd` |

## Mekanik
- Waktu: 1 detik nyata = 2 menit waktu game (1 hari permainan = 12 menit nyata). Waktu bangun kontrakan dan harga percepat dihitung ulang agar tunggu nyata tetap 30/60/90 detik. Tiap hari ke-30 tagihan (listrik, air, perawatan, cicilan) dipotong otomatis.
- Pendapatan sewa menumpuk dan diambil dengan tombol kuning AMBIL (ada batas simpan).
- Beli lahan (papan DIJUAL) -> bangun Petakan -> upgrade Minimalis -> Cluster. Pembangunan memakai slot Pekerja dan timer.
- Calon Penghuni punya sifat tersembunyi (cek latar belakang atau tunggu 7 hari).
- Drama tetangga masuk lewat Pesan / pop-up: menunggak, jemuran, parkir, berisik, atap bocor (saat hujan), maling, dll.
- Hias Kontrakan: dekorasi interior 3D per unit menaikkan kepuasan dan sewa.
- Keuangan: pinjaman, investasi, cabang Jogja/Bali (Lv 15), warung, fasilitas, peringkat lawan.
- Simpan otomatis tiap hari (slot Otomatis) dan 6 slot manual di `user://djk_saves/`.

## Pengujian (headless)
```
godot --headless --path . -s tests/check_all.gd     # semua script bisa dimuat
godot --headless --path . -s tests/sim.gd           # simulasi ekonomi + drama 6 jam
xvfb-run -a godot --path . --rendering-driver opengl3 -s tests/flow.gd -- /tmp/f   # tangkapan layar tiap layar
```

## Build
`.github/workflows/build.yml` mengekspor Web (GitHub Pages), APK Android, dan EXE Windows.
Untuk APK rilis yang konsisten, isi secret `ANDROID_KEYSTORE_BASE64` dan `ANDROID_KEYSTORE_PASSWORD`
(alias `djk`). Tanpa secret, CI membuat keystore sementara.
Keystore lama Sunda Life tidak dipakai lagi.

## Web, Offline, Windows (lihat PANDUAN_GITHUB.md)
- Web: GitHub Actions mengekspor ke GitHub Pages. Folder `pwa/` berisi service worker + manifest agar game bisa dimainkan offline
  (buka sekali dengan internet, setelah itu bisa tanpa internet; di HP/Chrome bisa Install/Add to Home Screen).
- Windows: job `windows` menghasilkan `DJuraganKontrakan.exe` (satu file) dan ZIP. Jendela default 1280x720 dan bisa diubah ke portrait.
- Footer halaman depan: "@copyright by. Pak GuruAI" (juga di layar muat versi web).

## Versi 1.2 - Fitur baru
- Nama juragan & nama kontrakan bisa diisi/diubah (keyboard layar untuk HP/web sentuh).
- Pesan > Ngobrol: ajak penghuni ngobrol (ulang tahun, hadiah, selametan, dapat kerja, dll).
- Pinjol (bunga tinggi, risiko besar) selain bank. Investasi: deposito, reksa, emas, saham, Bitcoin, altcoin, tanah; semua buka sejak Level 1, harga naik-turun harian.
- Keuangan: tab Catatan (buku keuangan) dan Hutang (buku hutang).
- Buka/tutup pendaftaran calon penghuni.
- Menu Kontrakan: Ringkasan, Penghuni, Level, Akun.
- Misi harian, mingguan, bulanan. Tips naik level dengan strategi dari kondisi nyata.
- Status pekerja real-time. Toko: Diamond 1/10/25/50/100/500 via Token (lihat CATATAN_TOKEN_DIAMOND.txt - di LUAR proyek), konversi Diamond <-> uang.
- Generator token: buat_token_diamond.py (di luar proyek; SALT harus sama dengan scripts/tokens.gd).

## Versi 1.3
- Perbaikan layar sentuh: geser (pan), cubit (zoom), dan ketuk bangunan/lahan sekarang berfungsi.
- Lahan "DIJUAL" bisa dibeli langsung (ketuk lahan atau Aset > Properti > Lahan dijual) dan masuk portofolio.
- Kontrakan > Akun: portofolio (kekayaan bersih, investasi, properti, usaha, keuangan 30 hari).
- Menu Warung (USAHA): tab Kios (6 kios Pasar Kampung: usaha sendiri atau disewakan, efek tetangga) dan tab Peluang (catering, syuting, prewedding, hajatan, parkir, dll).

## Versi 1.4
- Peluang usaha kini terjadwal: tiap tawaran punya tanggal, durasi, dan tempat (halaman/dapur/unit). Acara yang bentrok di tempat yang sama tidak bisa dipilih. Ada daftar Jadwal acara (batal = modal kembali 50%) dan Riwayat.
- Kontrakan > Iuran: iuran kebersihan, ronda/keamanan RT, kas RT, iuran musiman (Lebaran, 17-an, tahun baru), dan jatah preman (bayar/tolak/nego/lapor polisi).
- Kontrakan > Satpam: satpam otomatis sesuai jumlah wilayah (blok + Pasar), gaji dipotong tiap bulan, mengurangi maling, tunggakan, dan jatah preman.
- Fasilitas Gedung per kavling (17 fasilitas, makin elit makin lengkap dan mahal; ada biaya operasional bulanan dan harapan penghuni menurut tier).
- Misi harian/mingguan/bulanan: tanda SELESAI/DIKLAIM, hitung klaim pada tab, hitung mundur ganti, dan misi lanjutan otomatis setelah semua diklaim.
