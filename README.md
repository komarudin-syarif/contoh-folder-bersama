# Contoh: Folder Bersama Lab TKJ

Contoh kecil dari Edusoft untuk latihan membuat bukti karya Linux (misi "Folder Bersama yang Nggak Bikin Pusing").
Komputer lab punya satu folder bersama `/srv/bersama` yang kacau: tugas bercampur foto acara, ada folder `baru (3)`,
ada berkas ganda, dan semua orang bisa mengubah semuanya. Tugasnya: rapikan, lalu atur supaya tiap kelas hanya bisa
mengubah foldernya sendiri.

Ini **contoh TIRUAN**, bukan karya siswa. Semua perintah benar-benar dijalankan di mesin Debian sekali-pakai tanpa
jaringan (`skrip/latihan.sh`); keluarannya disalin apa adanya ke folder `terminal/`. Akun `siswa1`–`siswa4` dan
`oplab` adalah akun latihan. Tidak ada kata sandi, kunci, alamat IP, atau data pribadi di repositori ini.

## Isi

| Berkas | Isi |
|---|---|
| `terminal/01-petakan.txt` | Memetakan kekacauan: `pwd`, `ls -la`, `find`, `du`, `cmp` |
| `terminal/02-rapikan.txt` | Struktur baru: `mkdir -p`, `mv`, `cp -p`, `rm`, `rmdir` |
| `terminal/03-kunci.txt` | Grup dan permission: `chown`, `chmod 2775`, `ls -ld`, `stat` |
| `terminal/04-uji.txt` | Uji dari akun lain: tulis di folder sendiri berhasil, di folder kelas lain ditolak |
| `folder-bersama/BACA-SAYA.txt` | Aturan penyimpanan untuk pengguna folder (salinan dari `/srv/bersama/BACA-SAYA.txt`) |
| `skrip/latihan.sh` | Skrip yang menjalankan seluruh latihan (termasuk membuat keadaan awal yang kacau) |

## Struktur sesudah dirapikan

```
/srv/bersama                 root:root            755   hanya dibaca semua orang
├── BACA-SAYA.txt            root:root            644
├── kelas-x-tkj-1/           root:kelas-x-tkj-1   2775  ditulis anggota kelas X TKJ 1
│   └── kelompok-a/
├── kelas-x-tkj-2/           root:kelas-x-tkj-2   2775  ditulis anggota kelas X TKJ 2
│   └── kelompok-b/
├── acara/class-meeting/     oplab:pengurus       2775  foto dan berkas acara
└── arsip/                   oplab:pengurus       2775  salinan lama yang tidak dipakai
```

## Keputusan

**Satu grup per kelas, bukan satu grup untuk semua siswa.** Masalah awalnya justru "semua bisa mengubah semua"
(`terminal/01-petakan.txt` baris 6–11 dan 19–20: semua `rwxrwxrwx`, 6 berkas bisa ditulis siapa saja). Dengan grup
per kelas, siswa kelas lain tetap bisa membaca (`r-x` untuk lainnya) tetapi tidak bisa mengubah atau menghapus.

**Bit setgid (`2` di `2775`) di folder kelas.** Berkas baru otomatis ikut grup kelas, bukan grup pribadi pembuatnya,
jadi teman sekelompok tetap bisa merevisi (`terminal/04-uji.txt` baris 5: berkas buatan `siswa3` bergrup
`kelas-x-tkj-2`).

**Folder utama tidak bisa ditulis siswa.** Supaya tidak muncul lagi `baru (3)` di tingkat atas
(`terminal/04-uji.txt` baris 15–16).

**Berkas ganda diarsipkan dulu, tidak langsung dihapus.** `cmp` memastikan isinya sama persis
(`terminal/01-petakan.txt` baris 30–31) sebelum salinan disimpan di `arsip/` dan aslinya dihapus.

## Cara mengecek

Masuk sebagai akun lain (`su - siswa3`), lalu coba menulis di folder kelas sendiri dan di folder kelas lain.
Hasil yang diharapkan ada di `terminal/04-uji.txt`.

## Lisensi

MIT. Boleh dipakai dan diubah untuk belajar.
