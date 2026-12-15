# Daftar Asset

Semua asset **opsional**. Jika file belum ada, game menggambar placeholder sederhana. Kamu bisa mengganti satu file demi satu file.

## Aturan umum

- Format: **PNG dengan background transparan**.
- Gaya: pixel art, tanpa anti-aliasing. Project memakai filter *nearest*, jadi gambar kecil diperbesar tanpa blur.
- Ukuran di bawah adalah ukuran tampil di layar 360 × 640. Kamu boleh menggambar lebih kecil dengan rasio yang sama (misalnya setengahnya), game akan memperbesarnya.
- Nama file dan folder harus persis sama.

## Gambaran tampilan

Gedung dilihat dari samping seperti potongan melintang (cross-section), mirip [Tiny Tower](https://play.google.com/store/apps/details?id=com.nimblebit.tinytower) dan [SkyRise](https://play.google.com/store/apps/details?id=com.adgames.skyrise): setiap kamar adalah satu kotak, ditumpuk per lantai.

```
        ┌────────────── roof.png ──────────────┐
        │          PET HOUSE (papan nama)      │
   5    │ [ kamar ][ kamar ][ kamar ]          │
   4    │ [ kamar ][ kamar ][ kamar ]          │
   3    │ [ kamar ][ kamar ][ kamar ]          │  <- tiap [ kamar ] = satu room_*.png
   2    │ [ kamar ][ kamar ][ kamar ]          │
   1    │ [ kamar ][ kamar ][ kamar ]          │
        └────────────── ground.png ────────────┘
```

## Daftar file

### Latar dan gedung

| File | Ukuran | Isi |
|---|---|---|
| `assets/backgrounds/sky.png` | 360 × 640 | Langit dengan gradasi, awan, dan siluet kota di kejauhan. Bagian tengah jangan terlalu ramai karena tertutup gedung. |
| `assets/building/roof.png` | 328 × 26 | Atap gedung, boleh ada papan nama "PET HOUSE", antena, atau tanaman. Lebarnya harus sama dengan lebar gedung. |
| `assets/building/ground.png` | 328 × 16 | Trotoar atau rumput, boleh ada pintu lobi. Boleh sedikit melebar ke kiri dan kanan. |

### Kamar (satu kotak = 98 × 70)

| File | Isi |
|---|---|
| `assets/rooms/room_empty.png` | Kamar belum dibangun: dinding beton polos, kerangka bangunan, atau tanda "+". **Kosongkan sekitar 14 px di bagian bawah**, karena harga (misalnya `$200`) ditulis di situ oleh game. |
| `assets/rooms/room_locked.png` | Lantai terkunci: gelap, ditutup papan, atau ada gembok. Game tidak menambahkan tulisan apa pun saat file ini ada. |
| `assets/rooms/room_lv1.png` | Kamar level 1: sederhana, dinding polos, sedikit perabot. |
| `assets/rooms/room_lv2.png` | Kamar level 2: ada karpet, rak, tanaman, lukisan. |
| `assets/rooms/room_lv3.png` | Kamar level 3: mewah, ada sofa, lampu gantung, jendela besar. |

Aturan tata letak kamar level 1 sampai 3, supaya pet dan tulisan tidak menabrak perabot:

```
 98 px
┌──────────────────────────────────┐
│ Lv1                       ┌────┐ │  <- pojok kiri atas: ditimpa teks "Lv1" (±30 × 16 px), jaga tetap polos
│        (area kosong)      │jend│ │  <- jendela, rak, dan lukisan taruh di kanan atau belakang
│                           └────┘ │
│     ◉  pet berdiri di sini       │  <- pet digambar game di sekitar x = 40% lebar, kaki di atas garis lantai
│▒▒▒▒▒▒▒▒▒▒ garis lantai ▒▒▒▒▒▒▒▒▒▒│  <- 10 px terbawah = lantai
└──────────────────────────────────┘
 70 px
```

Dinding sebaiknya sama di sisi kiri dan kanan karena kamar bersebelahan.

### Pet (32 × 32)

Gambar menghadap depan atau tiga perempat, kaki menyentuh tepi bawah gambar, background transparan.

Ada dua cara penamaan:

- Lengkap: `{jenis}_{variasi}.png`, variasi 0 sampai 2 (tiga warna bulu per jenis). Total 9 file.
- Singkat: `{jenis}.png`. Dipakai jika file variasi tidak ditemukan.

| Jenis | File lengkap | Warna variasi (acuan placeholder) |
|---|---|---|
| Kucing | `assets/pets/cat_0.png`, `cat_1.png`, `cat_2.png` | oranye, abu-abu, putih |
| Anjing | `assets/pets/dog_0.png`, `dog_1.png`, `dog_2.png` | cokelat, hitam, krem |
| Kelinci | `assets/pets/rabbit_0.png`, `rabbit_1.png`, `rabbit_2.png` | putih, cokelat muda, abu-abu |

Pet bergerak naik-turun sedikit lewat kode (efek bernapas), jadi satu gambar diam sudah cukup.

## Contoh gaya yang dicari

Kata kunci pencarian: *pixel art apartment interior side view*, *tiny tower style*, *pixel pet sprite*, *pixel art building cross section*.

Sumber asset gratis yang umum dipakai:

- [Kenney](https://kenney.nl/assets) (umumnya CC0)
- [itch.io game assets](https://itch.io/game-assets/free)
- [OpenGameArt](https://opengameart.org/)

Cek lisensi setiap asset sebelum memakainya, terutama untuk rilis komersial. Banyak asset mewajibkan atribusi (mencantumkan nama pembuat). Saran: simpan daftar sumber dan lisensi di file `CREDITS.md`.

## Belum dipakai game (untuk tahap berikutnya)

| Asset | Keterangan |
|---|---|
| Ikon UI | Koin, panah upgrade, gembok (16 × 16 atau 24 × 24) |
| Tombol dan panel | Gaya pixel art untuk popup dan HUD |
| Font pixel | Misalnya font bergaya retro, dalam format `.ttf` |
| Animasi pet | Spritesheet 2 sampai 4 frame (idle, tidur, makan) |
| Efek suara | Klik tombol, bangun kamar, upgrade, uang masuk |
| Musik latar | Loop ringan dan santai |
| Pet tambahan | Hamster, burung, reptil, dan variasi langka |
