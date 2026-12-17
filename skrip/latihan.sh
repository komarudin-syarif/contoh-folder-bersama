#!/bin/bash
# Latihan sungguhan di kontainer Debian sekali-pakai (tanpa jaringan). Menulis salinan terminal ke /out/terminal/*.txt
set -u
OUT=/out/terminal; mkdir -p "$OUT"
run() { printf 'root@lab-tkj:/srv/bersama# %s\n' "$*"; bash -c "cd /srv/bersama && $*" 2>&1; }
as() { local u=$1; shift; printf '%s@lab-tkj:%s$ %s\n' "$u" "/srv/bersama" "$*"; su -s /bin/bash "$u" -c "cd /srv/bersama && $*" 2>&1; }

# ── keadaan awal (simulasi kekacauan; tidak ditampilkan sebagai bukti) ──
for u in oplab siswa1 siswa2 siswa3 siswa4; do useradd -m -s /bin/bash "$u"; done
mkdir -p /srv/bersama && cd /srv/bersama
mkdir -p "baru (3)" "tugas" "foto"
echo "Laporan praktikum subnetting kelompok A" > "tugas/laporan subnet A.txt"
echo "Laporan praktikum subnetting kelompok B" > "baru (3)/laporan subnet B FINAL.txt"
echo "Topologi lab kelas X TKJ 2" > "topologi-x-tkj-2.txt"
echo "Daftar hadir class meeting (contoh tanpa nama)" > "foto/daftar-hadir.txt"
head -c 2048 /dev/urandom > "foto/IMG_0012.jpg"
cp "tugas/laporan subnet A.txt" "tugas/laporan subnet A (1).txt"
chmod -R 777 /srv/bersama
touch -d "2026-11-03 07:15" /srv/bersama/* /srv/bersama/*/* 2>/dev/null

# ── 01 petakan (C1, C3) ──
{
printf 'root@lab-tkj:~# cd /srv/bersama\n'
run "pwd"
run "ls -la"
run "find . -type f | sort"
run "find . -perm -o+w -type f | wc -l"
run "du -sh ./*"
run "ls -l tugas/"
run "cmp 'tugas/laporan subnet A.txt' 'tugas/laporan subnet A (1).txt' && echo SAMA"
} > "$OUT/01-petakan.txt"

# ── 02 rapikan (C2) ──
{
run "mkdir -p kelas-x-tkj-1/kelompok-a kelas-x-tkj-2/kelompok-b acara/class-meeting arsip"
run "mv 'tugas/laporan subnet A.txt' kelas-x-tkj-1/kelompok-a/laporan-subnet.txt"
run "mv 'baru (3)/laporan subnet B FINAL.txt' kelas-x-tkj-2/kelompok-b/laporan-subnet.txt"
run "mv topologi-x-tkj-2.txt kelas-x-tkj-2/topologi.txt"
run "mv foto/IMG_0012.jpg foto/daftar-hadir.txt acara/class-meeting/"
run "cp -p 'tugas/laporan subnet A (1).txt' arsip/laporan-subnet-A-salinan-2026-11-03.txt"
run "rm 'tugas/laporan subnet A (1).txt' && rmdir tugas 'baru (3)' foto"
run "find . | sort"
} > "$OUT/02-rapikan.txt"

# ── 03 kunci (C4) ──
groupadd kelas-x-tkj-1; groupadd kelas-x-tkj-2; groupadd pengurus
usermod -aG kelas-x-tkj-1 siswa1; usermod -aG kelas-x-tkj-1 siswa2
usermod -aG kelas-x-tkj-2 siswa3; usermod -aG kelas-x-tkj-2 siswa4; usermod -aG pengurus oplab
{
run "id siswa1; id siswa3"
run "chown -R root:kelas-x-tkj-1 kelas-x-tkj-1 && chown -R root:kelas-x-tkj-2 kelas-x-tkj-2"
run "chown -R oplab:pengurus acara arsip"
run "find . -mindepth 1 -type d -exec chmod 2775 {} + && find . -type f -exec chmod 664 {} +"
run "chown root:root . && chmod 755 ."
run "ls -ld . kelas-x-tkj-1 kelas-x-tkj-2 acara arsip"
run "ls -l kelas-x-tkj-1/kelompok-a"
run "stat -c '%A %a %U:%G %n' kelas-x-tkj-2"
} > "$OUT/03-kunci.txt"

# BACA-SAYA di folder utama
cat > /srv/bersama/BACA-SAYA.txt <<'TXT'
FOLDER BERSAMA LAB TKJ — ATURAN PENYIMPANAN
1. Simpan tugas di folder kelasmu: kelas-x-tkj-1/ atau kelas-x-tkj-2/, lalu folder kelompokmu.
2. Nama berkas: huruf kecil, pakai tanda hubung, tanpa spasi. Contoh: laporan-subnet.txt
3. Kamu hanya bisa mengubah folder kelasmu sendiri. Folder kelas lain bisa dibaca, tidak bisa diubah.
4. Foto dan berkas acara: minta operator lab (akun oplab) menaruhnya di acara/.
5. Jangan menyimpan kata sandi atau data pribadi teman di sini.
Pertanyaan: hubungi operator lab (akun oplab).
TXT
chmod 644 /srv/bersama/BACA-SAYA.txt

# ── 04 uji dari akun lain (C5) ──
{
as siswa3 "id"
as siswa3 "touch kelas-x-tkj-2/kelompok-b/catatan-uji.txt && ls -l kelas-x-tkj-2/kelompok-b/"
as siswa3 "touch kelas-x-tkj-1/kelompok-a/coba.txt"
as siswa3 "rm kelas-x-tkj-1/kelompok-a/laporan-subnet.txt"
as siswa3 "head -1 kelas-x-tkj-1/kelompok-a/laporan-subnet.txt"
as siswa1 "echo 'revisi bagian 2' >> kelas-x-tkj-1/kelompok-a/laporan-subnet.txt && tail -1 kelas-x-tkj-1/kelompok-a/laporan-subnet.txt"
as siswa1 "touch BACA-SAYA-palsu.txt"
as siswa1 "ls -l kelas-x-tkj-1/kelompok-a/"
} > "$OUT/04-uji.txt"
cp /srv/bersama/BACA-SAYA.txt /out/BACA-SAYA.txt
