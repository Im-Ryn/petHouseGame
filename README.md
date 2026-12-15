# Pet House

Game 2D tycoon: kamu mengelola apartemen khusus pemilik hewan peliharaan. Bangun kamar, penyewa dan pet-nya langsung menempati kamar, lalu kumpulkan sewa untuk upgrade kamar dan membuka lantai baru.

- Engine: **Godot 4.4** (GDScript)
- Target: Android (portrait), bisa juga dijalankan di desktop
- Resolusi desain: 360 × 640

## Cara menjalankan

1. Install [Godot 4.4](https://godotengine.org/download) (versi standar, bukan .NET).
2. Buka Godot, pilih **Import**, lalu pilih file `project.godot` di repo ini.
3. Tekan **F5** (Run Project).

Game langsung bisa dimainkan tanpa asset apa pun. Bagian yang belum punya gambar digambar sebagai placeholder.

## Cara bermain

- Tap slot kosong untuk membangun kamar. Penyewa dan pet langsung masuk.
- Tap kamar untuk melihat detail dan upgrade (maks. level 3).
- Tap lantai terkunci untuk membukanya (harus berurutan dari bawah).
- Setiap kamar menghasilkan sewa dikurangi biaya perawatan, per menit.
- Progres tersimpan otomatis (tiap 10 detik, setiap aksi, dan saat game ditutup).

Saat dijalankan dari editor, ada tombol debug `+$1,000` dan `Reset save`. Tombol ini tidak muncul di build rilis.

## Struktur proyek

```
project.godot
scenes/main.tscn          Scene utama (UI dibangun lewat kode)
scripts/
  game_config.gd          Semua angka ekonomi dan daftar pet/nama (edit di sini untuk balancing)
  game_state.gd           Autoload: uang, kamar, aturan ekonomi, save/load
  main.gd                 Layar utama: HUD, gedung, toast
  room_slot.gd            Satu sel grid (terkunci / kosong / terisi)
  room_popup.gd           Dialog build / upgrade / unlock
  assets.gd               Path asset + fallback ke placeholder
  util.gd                 Helper kecil
assets/                   Taruh gambar di sini (lihat docs/ASSETS.md)
docs/ASSETS.md            Daftar asset yang dibutuhkan, ukuran, dan contoh
```

## Mengatur ekonomi

Semua angka ada di `scripts/game_config.gd`:

| Rumus | Konstanta |
|---|---|
| sewa = `BASE_RENT_PER_MIN × RENT_GROWTH^(level-1) × pet.rent_mult` | per menit |
| perawatan = `BASE_UPKEEP_PER_MIN × UPKEEP_GROWTH^(level-1) × pet.upkeep_mult` | per menit |
| biaya upgrade = `BASE_UPGRADE_COST × UPGRADE_GROWTH^(level-1) × pet.upgrade_mult` | sekali bayar |

Angka bawaan hanyalah titik awal dan belum dimainkan lama (playtest). Sesuaikan setelah mencoba.

## Menaruh asset

Ikuti nama file dan ukuran di [docs/ASSETS.md](docs/ASSETS.md). Cukup simpan file PNG dengan nama yang tepat di folder `assets/`. Game otomatis memakainya menggantikan placeholder, tanpa perlu mengubah kode.

## Build ke Android

Ikuti panduan resmi: [Exporting for Android](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html). Singkatnya: install export templates, JDK, dan Android SDK, atur path-nya di Editor Settings, lalu tambahkan preset Android di **Project → Export**. Orientasi portrait sudah diatur di project.

## Belum ada (ide berikutnya)

- Progres offline (hitung pendapatan saat game ditutup)
- Koleksi pet dan rating gedung
- Fasilitas gedung (Pet Park, Grooming Room, dll.)
- Animasi sprite, efek suara, musik
