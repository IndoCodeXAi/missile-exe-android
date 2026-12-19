# Alur Kerja Pembuatan Game Ibnu

Versi 2 — 19 Desember 2026 (ditambah tools AI perancang game hasil riset)

Dokumen ini adalah alur kerja resmi proyek game Ibnu. Tujuannya: game native Android yang benar-benar layak dimainkan, dibangun otomatis lewat GitHub Actions menjadi APK, tanpa Ibnu harus belajar coding atau punya PC.

## 1. Peran

**Ibnu — sutradara & playtester**
- Memberi ide, arah, dan selera (genre, gaya visual, rasa permainan).
- Menyetujui spesifikasi, preview aset 3D, dan milestone.
- Menginstall APK di HP, memainkan, lalu memberi feedback.
- Memegang akun GitHub dan file keystore asli.

**Muse — developer**
- Menyusun spesifikasi, menulis semua kode, membuat aset, dan mengetes.
- Mengelola repo, workflow GitHub Actions, signing, dan rilis APK.
- Melaporkan hasil tiap milestone dengan jujur: apa yang jadi, apa yang belum, apa yang gagal.

## 2. Keputusan yang sudah terkunci

- Native Android, **bukan** game web / WebView.
- Aplikasi dibangun di **GitHub Actions** menjadi APK yang bisa diinstall di HP Ibnu.
- Ibnu hanya memakai HP; tidak ada Android Studio / PC di pihak Ibnu.
- Untuk sekarang Ibnu tidak belajar coding; Muse yang mengerjakan.
- Aset 3D hard-surface/low-poly dibuat dengan **Sculta** (repo `wrong-nebula/sculta`), hasil akhir file **GLB**. Sculta dipakai sebagai alat eksternal pembuat aset; kodenya tidak ditanam ke dalam game/APK (lisensinya GPL-3.0).
- Satu **keystore tetap** sejak build pertama, disimpan sebagai secret GitHub, supaya APK baru bisa menimpa versi lama tanpa menghapus save.

## 3. Keputusan yang menunggu ide game

Keputusan ini tidak diambil sebelum ide game Ibnu jelas:

| Pertanyaan | Pilihan | Kapan diputuskan |
|---|---|---|
| Game 2D atau 3D? | 2D → Kotlin + Jetpack Compose Canvas. 3D → renderer/engine 3D native (dievaluasi: Godot, libGDX, Filament) | Setelah ide diceritakan |
| Orientasi layar | Portrait / landscape | Di spesifikasi |
| Repo publik atau privat | Publik = Actions gratis tanpa batas menit; privat = kuota menit terbatas | Sebelum repo dibuat |
| Nama game & package ID | Ditentukan Ibnu, package ID tidak bisa diganti setelah rilis | Di spesifikasi |
| Tujuan akhir | APK untuk sendiri/teman, atau lanjut ke Play Store (AAB) | Boleh menyusul |

Aturan: sebelum teknologi final dipilih, Muse membuktikan dulu satu build kosong berhasil di GitHub Actions dan APK-nya terinstall di HP Ibnu. Tidak ada komitmen teknologi yang belum terbukti bisa dibangun.

## 4. Diagram alur

```text
Ide Ibnu
   │
   ▼
[0] Spesifikasi 1 halaman ──► Ibnu setuju?
   │                              │ belum → revisi spec
   ▼                              ▼ ya
[1] Pilih teknologi (2D/3D) + buktikan build kosong di GitHub Actions
   │
   ▼
[2] Fondasi repo + keystore tetap + CI hijau + APK terinstall menimpa
   │
   ▼
[3] Aset: daftar aset → script Sculta → preview PNG → Ibnu setuju → GLB final
   │
   ▼
[4] Bangun per milestone (1 mekanik per putaran):
    rencana → kode → tes otomatis → push → GitHub Actions → APK
        ▲                                                    │
        └──────── feedback playtest Ibnu ◄───────────────────┘
   │
   ▼
[5] Struktur lengkap: menu, pause, save, suara, tutorial
   │
   ▼
[6] Polish & hardening: performa, crash handler, ikon, ukuran APK
   │
   ▼
[7] Rilis: GitHub Release (APK) → opsi Play Store (AAB) menyusul
```

## 5. Fase 0 — Ide & spesifikasi

Ibnu menceritakan ide dengan kata-kata sendiri. Muse mengubahnya menjadi `docs/SPEC.md` satu halaman berisi:

- Judul sementara dan genre.
- Pemain jadi siapa, melakukan apa (mekanik inti dalam 1 kalimat).
- Cara menang, cara kalah, dan cara restart.
- Kontrol sentuh (satu jempol / dua jempol / tap / swipe / joystick).
- Orientasi layar dan gaya visual (mis. low-poly nuansa terminal).
- Daftar layar: menu, permainan, pause, game over, pengaturan.
- Aturan angka: nyawa, skor, waktu, kecepatan, kesulitan naik bagaimana.
- **Scope v1** (yang wajib ada agar layak dimainkan) vs **daftar "nanti"** (ide bagus tapi ditunda).
- Kriteria selesai v1 yang bisa dicek saat playtest.

Gerbang: Ibnu menyetujui spec sebelum kode game ditulis. Perubahan scope besar setelah ini masuk daftar "nanti", bukan menyela milestone berjalan.

## 6. Fase 1 — Pilih teknologi & buktikan build

- Berdasarkan spec, Muse merekomendasikan teknologi dan alasannya dalam bahasa sederhana.
  - 2D / turn-based / action satu layar: Kotlin + Jetpack Compose Canvas.
  - 3D dengan fisika, kamera, animasi, banyak objek: kandidat utama **Godot 4 + GDScript** (MIT, headless, ekspor APK via GitHub Actions) menurut riset tools AI; libGDX/Filament jadi pembanding. Compose Canvas tidak menggambar model GLB, jadi bukan pilihan untuk game 3D.
- Versi semua tool dipin di satu tempat (mis. `gradle/libs.versions.toml`) dan hanya dinaikkan satu-satu saat CI hijau.
- Bukti wajib: proyek kosong/minimal berhasil dibangun GitHub Actions menjadi APK, lalu terinstall di HP Ibnu.

## 7. Fase 2 — Fondasi repo & CI

Struktur repo yang diusulkan:

```text
repo-game/
├── .github/workflows/android.yml   # workflow build APK
├── docs/
│   ├── SPEC.md                     # spesifikasi game
│   ├── WORKFLOW.md                 # dokumen alur kerja ini
│   └── PLAYTEST.md                 # catatan feedback tiap versi
├── assets-src/
│   └── sculta/                     # script sumber model 3D (.sculta)
├── assets/
│   ├── models/                     # GLB final yang masuk game
│   ├── audio/                      # suara & musik
│   └── CREDITS.md                  # lisensi & sumber semua aset
├── app/                            # kode native Android
└── tools/                          # script bantu (validasi GLB, dsb.)
```

Workflow GitHub Actions setiap push ke branch utama:

1. Checkout kode.
2. Siapkan JDK dan cache Gradle.
3. Pulihkan keystore dari secret (build gagal keras bila secret kosong).
4. Jalankan tes otomatis dan lint.
5. Build APK (`assembleDebug`/`assembleRelease` sesuai fase).
6. Upload APK sebagai artifact dengan nama berisi versi, mis. `game-v0.3.0.apk`.

Aturan fondasi:

- `versionCode` naik setiap build yang dikirim ke Ibnu.
- File keystore asli diserahkan ke Ibnu untuk disimpan; Muse tidak menyimpannya di repo.
- Secret tidak pernah ditulis di kode, commit, atau chat.
- Gerbang fase ini: APK kedua terbukti bisa menginstall menimpa APK pertama di HP Ibnu tanpa uninstall.

Catatan akun: repo dan GitHub Actions berjalan di akun GitHub Ibnu. Muse bisa menyiapkan repo lokal lebih dulu, tetapi push dan Actions membutuhkan akun Ibnu terhubung.

## 8. Fase 3 — Aset 3D dengan Sculta

Untuk setiap aset:

1. Masuk daftar aset di spec (nama, fungsi, ukuran relatif, animasi atau diam).
2. Muse menulis script Sculta di `assets-src/sculta/nama-aset.sculta`.
3. Sculta mengekspor GLB + preview PNG 4 sudut.
4. Preview dikirim ke Ibnu. Ibnu menilai bentuk dan warna; revisi dilakukan di script, bukan mengedit GLB langsung.
5. Setelah disetujui: GLB dioptimalkan (skala meter, titik tengah/pivot benar, jumlah polygon wajar untuk HP, material flat/PBR sederhana) lalu disimpan ke `assets/models/`.
6. Sumber dan lisensi dicatat di `assets/CREDITS.md`, termasuk aset dari library gratis bila dipakai.

Batasan yang diakui: Sculta cocok untuk robot, kendaraan, bangunan, senjata, dan props low-poly. Karakter organik, rigging/animasi tulang, dan texture painting detail memakai jalur lain (aset library, AI text-to-3D yang dibersihkan, atau Blender) dan diputuskan per aset.

Anggaran aset v1 (target, disesuaikan setelah tes HP): model utama di bawah ±20 ribu segitiga, props jauh lebih kecil, satu GLB idealnya di bawah 1 MB, tekstur maksimal 1024×1024 kecuali ada alasan kuat.

## 9. Fase 4 — Bangun per milestone

Satu putaran = satu mekanik atau satu layar. Tidak pernah meminta/menulis seluruh game sekali jalan.

Setiap putaran:

1. **Rencana singkat** — Muse menyebut apa yang akan jadi dan bagaimana Ibnu mengeceknya.
2. **Kode + aset** — perubahan sekecil mungkin untuk milestone itu.
3. **Tes otomatis** — logika game murni diuji unit test; lint wajib hijau.
4. **Push → GitHub Actions** — APK baru terbit sebagai artifact.
5. **Playtest Ibnu** — install menimpa, mainkan, kirim feedback dengan format di bawah.
6. **Perbaiki / lanjut** — bug milestone ini diperbaiki sebelum milestone berikutnya; hasil akhir putaran di-commit sebagai save point dan dicatat di `docs/PLAYTEST.md`.

Urutan milestone yang diusulkan (disesuaikan dengan spec):

1. Layar permainan + karakter/objek utama bisa digerakkan.
2. Mekanik inti (aksi utama permainan) berfungsi.
3. Menang/kalah + restart bersih.
4. Skor/nyawa/waktu + kesulitan bertahap.
5. Musuh/rintangan dan level pertama yang utuh.

Format feedback playtest (salin, isi bebas):

```text
Versi APK:
Yang seru:
Yang membingungkan / tidak enak:
Bug (apa yang terjadi, kapan):
Permintaan perubahan (maks. 3, urut prioritas):
```

## 10. Fase 5 — Struktur game lengkap

Setelah mekanik inti terbukti seru:

- Menu utama, pause, game over, pengaturan (suara, getar).
- Save progres dan skor terbaik yang aman saat aplikasi ditutup.
- Suara efek dan musik dengan tombol mute.
- Tutorial singkat di dalam game (tanpa perlu penjelasan chat).
- Tombol back Android berperilaku benar di setiap layar.

## 11. Fase 6 — Polish & hardening

- Tes performa di HP Ibnu: frame rate stabil, tidak panas berlebihan, loading cepat.
- Crash handler di dalam aplikasi: bila crash, tampilkan laporan yang bisa disalin/dibagikan ke Muse (Ibnu tidak punya PC untuk logcat).
- Ikon aplikasi, nama aplikasi, splash screen sederhana.
- Ukuran APK diperiksa; aset besar dikompresi atau dikurangi.
- Checklist "layak dimainkan" di bawah harus lolos semua.

## 12. Fase 7 — Rilis

- Rilis milestone dan v1.0 sebagai **GitHub Release** berisi APK siap install dan catatan perubahan.
- Opsi menyusul: Play Store membutuhkan AAB (`bundleRelease`), akun developer, dan proses review; diputuskan terpisah, tidak menghalangi v1.

## 13. Checklist "layak dimainkan"

- [ ] APK terinstall menimpa versi sebelumnya tanpa uninstall, save tidak hilang.
- [ ] Dari buka aplikasi sampai bermain tidak butuh penjelasan dari Muse.
- [ ] Kontrol sentuh nyaman satu/dua jempol sesuai spec, tanpa scroll/zoom tidak sengaja.
- [ ] Ada akhir yang tegas: menang atau kalah, lalu restart bersih tanpa sisa state lama.
- [ ] Pause dan tombol back bekerja; aplikasi ditutup-dibuka tidak merusak progres.
- [ ] Tiga ronde berturut-turut di HP Ibnu tanpa crash dan tanpa lag mengganggu.
- [ ] Suara bisa dimatikan; game tetap jelas tanpa suara.
- [ ] Semua aset tercatat lisensinya di `CREDITS.md`.

## 14. Aturan main

1. Satu milestone, satu mekanik, satu APK yang bisa dites.
2. Setiap build yang dikirim ke Ibnu harus bisa diinstall; build rusak tidak dikirim sebagai "coba saja".
3. Scope baru masuk daftar "nanti" sampai milestone berjalan selesai.
4. Keputusan rasa permainan milik Ibnu; keputusan teknis milik Muse, dijelaskan bila berdampak ke rasa.
5. Tidak ada secret, password, atau keystore di dalam repo.
6. Kegagalan dilaporkan apa adanya beserta bukti (log CI, screenshot, laporan crash), bukan ditutupi.

## 15. Tools AI perancang game

Hasil riset tools AI (19 Desember 2026). Prinsipnya: mulai dari stack gratis, tool berbayar hanya ditambah saat milestone membutuhkannya dan dengan persetujuan Ibnu. Harga di bawah adalah harga tercatat saat riset dan bisa berubah; lisensi tiap aset final wajib dicatat di `assets/CREDITS.md`.

### 15.1 Stack wajib — gratis ($0)

| Tool | Fungsi dalam alur | Fase | Dioperasikan |
|---|---|---|---|
| Muse | GDD/spec, mekanik, simulasi balancing (Python), dialog, lokalisasi, kode, cleanup aset | 0–7 | Muse, Ibnu menyetujui hasil |
| Godot 4 + GDScript (MIT) | Engine genre-fleksibel, headless, ekspor APK Android via GitHub Actions — kandidat utama bila game 3D/berfisika | 1–7 | Muse |
| Kotlin + Compose Canvas / libGDX | Rute native bila game 2D sangat sederhana/UI | 1–7 | Muse |
| GitHub Actions | Build APK, tes otomatis, artifact | 2–7 | Muse, akun Ibnu |
| Sculta | Model 3D low-poly/hard-surface → GLB + preview | 3 | Muse, Ibnu menyetujui preview |
| Blender headless | Cleanup mesh, UV, konversi format, render cek | 3, 6 | Muse |
| Mixamo | Rig + animasi humanoid, royalty-free komersial (web UI, tanpa API) | 3 | Muse via browser, Ibnu menyetujui gaya gerak |
| Stable Audio (Free) | Musik/SFX; lisensi komersial termasuk paket free menurut riset | 5–6 | Muse, Ibnu memilih hasil |
| Firebase Crashlytics/Analytics atau GameAnalytics Free | Crash report & analitik menjelang rilis | 6–7 | Muse, akun Ibnu |

### 15.2 Stack opsional — tambah saat dibutuhkan

Contoh paket produksi hemat satu bulan sekitar **$41**, bukan langganan terus-menerus:

| Tool | Fungsi | Harga tercatat | Catatan lisensi |
|---|---|---|---|
| Tripo API | Text/image-to-3D bertekstur + auto-rig, bayar per aset | Text $0,20; image $0,30; auto-rig $0,25 per aset | Terbaik untuk agen (API); lisensi paket Studio free tidak konsisten antar halaman vendor, anggap tidak aman |
| Scenario Starter | Concept art, sprite, skybox, gaya visual konsisten (training) | $15/bulan (Pro $45) | Free hanya personal; berbayar komersial penuh |
| ElevenLabs Starter | Voice acting / TTS dan SFX | $6/bulan | Free non-komersial |
| Suno Pro | Musik, termasuk vokal | $10/bulan | Free non-komersial |
| Recraft API | Ikon dan aset vektor SVG | ±$0,035 raster / $0,08 SVG per aset | Komersial |
| Meshy Pro | Text/image-to-3D via API/MCP/CLI | $20+/bulan | Aset dari API dihapus setelah 3 hari, wajib langsung diunduh |
| Leonardo Essential | Concept art umum | $12/bulan | Free publik/milik Leonardo |
| Arcweave Pro | Penulisan cerita bercabang, dialog, lokalisasi | $15/bulan (Team $25 untuk API/MCP) | Basic $0 non-komersial |

Aturan belanja tool: Muse mengajukan tool, harga, dan alasan milestone-nya; Ibnu menyetujui sebelum akun dibuat atau dibayar. Langganan dimatikan setelah bulan produksi selesai.

### 15.3 Yang dihindari

- **Udio** — download dan penggunaan komersial dilarang di semua paket menurut riset.
- **Charisma.ai** — SDK game tidak lagi ditawarkan per Desember 2026.
- **Unity Muse** — pensiun 1 Oktober 2025; penggantinya (Unity AI) masih beta/berganti nama. Unity hanya bila ada kebutuhan spesifik.
- **Aset final dari paket free non-komersial** (Scenario, Suno, ElevenLabs, AIVA, Cascadeur, Arcweave Basic) — boleh untuk mockup, tidak boleh masuk rilis.
- **NPC LLM runtime (Inworld/Convai) di v1** — biaya per pemain, API key berisiko di dalam APK, dan ada kewajiban fitur report in-app di Google Play.
- **AccuRIG** (Windows saja), **Layer** (mulai $60/bulan, terlalu mahal untuk solo), **modl.ai / nunu.ai** (harga enterprise) di tahap awal.
- **Machinations berbayar** — balancing lebih baik disimulasikan Muse sendiri dengan Python; versi free-nya publik.

### 15.4 Checklist lisensi aset AI

- [ ] Setiap aset final tercatat di `CREDITS.md`: tool, paket/akun, tanggal, lisensi komersialnya.
- [ ] Tidak ada aset final dari paket free non-komersial.
- [ ] Aset API langsung diunduh dan disimpan di repo (sebagian vendor menghapusnya).
- [ ] Gaya visual konsisten dan tidak meniru karakter/IP orang lain.
- [ ] Musik/voice final berasal dari paket yang mengizinkan komersial.
- [ ] Bila rilis Play Store: patuhi kebijakan konten AI generatif Google Play, termasuk fitur report bila ada konten AI yang dihasilkan saat runtime.

## 16. Langkah berikutnya sekarang

1. Ibnu menceritakan ide game-nya (bebas, tidak perlu rapi).
2. Muse menyusun `SPEC.md` v1 dan rekomendasi teknologi 2D/3D.
3. Ibnu menyetujui atau merevisi spec.
4. Muse menyiapkan fondasi repo; Ibnu menghubungkan akun GitHub saat push pertama.
5. Build kosong dibuktikan di GitHub Actions dan terinstall di HP Ibnu, lalu Fase 3–4 berjalan.
