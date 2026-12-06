# Panduan: Web (GitHub Pages) + EXE Windows + Offline
Pak GuruAI Studio - DJuragan Kontrakan

## 0. Perbaikan halaman putih (WAJIB BACA)
Halaman putih bertuliskan nama repository + "DJuragan Kontrakan" berarti GitHub Pages menampilkan README, bukan game. Versi ini sudah diperbaiki:
- Folder `docs/` berisi game yang SUDAH jadi (web), dan `index.html` di root mengalihkan ke `docs/`.
- Cukup unggah ISI folder proyek ini (termasuk `docs/`, `index.html`, `.nojekyll`, `.github`) ke repository, lalu tunggu 1-2 menit.
- Settings > Pages: **Deploy from a branch > main > / (root)** (pengaturan yang Anda pakai sekarang) sudah cukup. Opsi `main > /docs` atau `gh-pages > / (root)` juga berjalan.
- Setiap push berikutnya, GitHub Actions membangun ulang game dan memperbarui `docs/` otomatis.
- Setelah deploy, tekan Ctrl+F5 (atau buka jendela Incognito) supaya cache lama hilang.

## A. Unggah ke GitHub (sekali saja)
1. Buat repository baru di GitHub (Public), misalnya `djuragan-kontrakan`.
2. Ekstrak ZIP proyek ini. Unggah ISI folder `DJK` (bukan folder DJK-nya) ke repository, termasuk folder tersembunyi `.github`.
   - Lewat web: Add file > Upload files, seret semua isi folder. Pastikan `.github/workflows/build.yml` ikut.
   - Atau lewat Git: `git init`, `git add .`, `git commit -m "v1.0"`, `git branch -M main`, `git remote add origin <URL>`, `git push -u origin main`.
3. Buka tab **Actions**. Build jalan otomatis setiap push ke `main` (atau klik **Run workflow**). Tunggu 5-10 menit sampai semua job hijau. Setelah itu muncul branch baru bernama `gh-pages`.
4. Buka **Settings > Pages > Build and deployment**: Source = **Deploy from a branch**, Branch = **gh-pages**, folder **/ (root)**, lalu Save. Tunggu 1-2 menit.

Jika halaman hanya putih bertuliskan nama repository: Pages masih membaca branch `main`. Ganti branch ke `gh-pages` seperti langkah 4. Jika branch `gh-pages` belum ada, cek tab Actions (pastikan file `.github/workflows/build.yml` ada di repository paling atas, bukan di dalam folder DJK).

## B. Hasilnya
- **Web**: `https://NAMA-GITHUB.github.io/NAMA-REPO/` (alamat juga tampil di job `deploy-pages`).
- **EXE Windows**: Actions > klik build terakhir > bagian **Artifacts** > `DJuraganKontrakan-Windows-EXE` (berisi `.exe` dan `.zip`).
  Jika memberi tag `v1.0` (`git tag v1.0 && git push --tags`), file juga terlampir di **Releases**.
- **APK Android**: artifact `DJuraganKontrakan-Android-APK` (tetap dipertahankan).

## C. Main offline
- **Web**: buka alamat web satu kali saat online sampai muncul tulisan "Siap dimainkan tanpa internet". Sesudah itu game dapat dibuka tanpa internet.
  Di Chrome/Edge klik ikon Install di address bar; di HP pilih "Tambahkan ke layar utama".
  Progres game tersimpan di browser (jangan hapus data situs).
- **EXE / APK**: otomatis offline.
- Catatan: jangan klik dua kali `index.html` dari folder; browser memblokirnya. Selalu lewat alamat https (GitHub Pages) atau server lokal.

## D. Windows
- Klik dua kali `DJuraganKontrakan.exe`. Jika Windows SmartScreen muncul: **More info > Run anyway** (EXE belum bertanda tangan digital).
