# Spesifikasi v1 — MISSILE.EXE (judul sementara)

Tanggal: 19 Desember 2026
Status: draf untuk persetujuan Ibnu

## 1. Ringkasan

Game arcade 3D native Android tentang meluncurkan roket kartun kecil, mengemudikannya melewati lintasan rintangan pendek secepat dan sebergaya mungkin, lalu menghantam target di akhir.

Inspirasi genre: game physics flight time-attack seperti Dumbfire (TitanGameDev). Proyek ini adalah karya orisinal yang terinspirasi mekanik genre tersebut — nama, aset, level, UI, musik, dan identitas visual dibuat sendiri, bukan menyalin Dumbfire.

Nuansa khas Ibnu: terminal/neon. Roket, lintasan, dan UI memakai palet hijau terminal, cyan, dan oranye kontras di atas latar gelap, dengan tipografi monospace.

## 2. Platform & teknologi

- Native Android, bukan WebView. APK dibangun lewat GitHub Actions.
- Engine kandidat utama: **Godot 4 + GDScript** (3D, fisika, kamera, ekspor Android headless di CI). Keputusan final setelah build kosong terbukti hijau di GitHub Actions dan APK terinstall di HP Ibnu.
- Orientasi: landscape.
- Kontrol: layar sentuh. Joystick virtual jempol kiri untuk kemudi relatif kamera (geser kiri = roket belok kiri di layar), tombol jempol kanan untuk kemampuan.
- Aset 3D low-poly dibuat dengan Sculta (GLB) + cleanup Blender bila perlu.
- Repo GitHub usulan: `missile-exe-android` di akun IndoCodeXAi. Publik/privat menunggu keputusan Ibnu (publik = menit Actions gratis).

## 3. Mekanik inti

1. Roket diluncurkan dari launcher dan terus bergerak maju; pemain tidak mengendalikan gas dasar, hanya arah dan kemampuan.
2. Kemudi relatif kamera agar intuitif di layar sentuh.
3. Tabrakan keras = run gagal, restart instan (kurang dari 1 detik ke posisi siap).
4. Run selesai saat roket menghantam target akhir.
5. Skor run = waktu selesai + style points + checkpoint opsional.
6. Style points dari: nyaris menabrak dinding (near miss), belokan tajam, melewati celah sempit, dan menghantam target setelah manuver grapple.
7. Medali per level (perunggu/perak/emas) berdasarkan waktu dan style.

## 4. Kemampuan (dibuka bertahap per milestone)

| Kemampuan | Fungsi | Milestone |
|---|---|---|
| Boost | Dorongan kecepatan singkat, berkomitmen pada arah saat ini | M2 |
| Rem / drag chute | Mengurangi kecepatan untuk tikungan sempit | M2 |
| Slow motion | Memperlambat waktu sebentar, mengorbankan catatan waktu | M3 |
| Grapple hook | Mengait permukaan dan berayun mengubah arah dengan momentum | M4 |

Setiap kemampuan punya meter/cooldown sederhana dan tombol sentuh besar yang mudah dijangkau jempol.

## 5. Level & mode

Scope v1:
- 5 level pendek (target 20–60 detik per run) dengan tema terminal/neon berbeda warna.
- Checkpoint opsional di tiap level untuk poin bonus.
- Menu utama, pilih level, pause, hasil run (waktu, style, medali, rekor), pengaturan suara/getar.
- Save lokal: rekor waktu & style per level, medali, pengaturan.

Daftar "nanti" (bukan v1):
- Ghost run terbaik.
- Mode freestyle tanpa timer.
- Skin editor roket (mulai dari pilihan warna sederhana).
- Level editor dan berbagi level komunitas.
- Leaderboard online / multiplayer.

## 6. Aset v1 (Sculta → GLB)

- Roket utama (low-poly, sirip, hidung oranye, jendela cyan, efek api dari partikel engine).
- Launcher, target akhir (papan target neon), ring checkpoint.
- Rintangan: balok, dinding, gerbang celah, silinder, ramp.
- Props latar: gedung terminal, antena, papan neon sederhana.
- Semua aset: preview PNG disetujui Ibnu sebelum GLB final; lisensi dicatat di `CREDITS.md`.

## 7. Audio

- SFX: peluncuran, boost, near miss, grapple, tabrakan, target kena, UI.
- Musik loop elektronik/chiptune pendek dengan tombol mute.
- Sumber dari stack gratis di alur kerja (mis. Stable Audio Free) dengan lisensi komersial tercatat; aset final tidak memakai paket free non-komersial.

## 8. Milestone pembangunan

| Milestone | Hasil yang bisa dites Ibnu di HP |
|---|---|
| M0 Fondasi | Repo + GitHub Actions hijau, APK kosong terinstall menimpa, keystore tetap |
| M1 Terbang | 1 level greybox: roket meluncur, kemudi sentuh, kamera mengikuti, target, timer, restart instan |
| M2 Boost + rem | Dua kemampuan pertama + style points dasar (near miss, belokan tajam) |
| M3 Slow motion + checkpoint | Kemampuan ketiga, checkpoint opsional, medali, save rekor |
| M4 Grapple | Grapple hook + level yang dirancang untuk ayunan |
| M5 Konten v1 | 5 level, menu lengkap, audio, polish, checklist layak dimainkan |

Setiap milestone diakhiri APK dari GitHub Actions dan feedback playtest Ibnu sebelum lanjut.

## 9. Kriteria selesai v1

- 5 level bisa diselesaikan dari menu sampai hasil run tanpa bantuan penjelasan.
- Kontrol sentuh terasa adil: kegagalan terasa karena pemain, bukan karena kontrol/kamera.
- Restart instan, pause dan tombol back benar, save rekor aman setelah aplikasi ditutup.
- Tiga run berturut-turut di HP Ibnu tanpa crash dan frame rate stabil.
- APK terinstall menimpa versi sebelumnya tanpa menghapus save.

## 10. Keputusan yang menunggu Ibnu

1. Judul sementara MISSILE.EXE dipakai, atau ganti nama lain?
2. Repo publik atau privat?
3. Setuju scope v1 di atas (5 level, 4 kemampuan bertahap, ghost/editor masuk "nanti")?
