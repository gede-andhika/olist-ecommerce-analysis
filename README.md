# Olist E-commerce: Keterlambatan Pengiriman, Rating, dan Pembelian Ulang

Analisis end-to-end data e-commerce Brasil (Olist) memakai **PostgreSQL** dan **Python**. Dashboard Power BI sedang dikerjakan.

## Konteks bisnis

### Latar belakang
Olist adalah marketplace e-commerce di Brasil yang mempertemukan penjual dengan pembeli. Dataset publiknya memuat sekitar 100 ribu order (2016-2018) lengkap dengan data pengiriman, pembayaran, dan ulasan pelanggan. Dalam e-commerce, pengiriman adalah bagian pengalaman belanja yang paling sulit dikendalikan, karena melibatkan seller dan kurir sekaligus.

### Masalah bisnis
Analisis ini memakai skenario berikut: tim operasional ingin tahu apakah keterlambatan pengiriman benar-benar merugikan bisnis, atau hanya terasa mengganggu. Tanpa jawaban itu, sulit memutuskan apakah perbaikan logistik layak diprioritaskan dibanding program retensi pelanggan.

### Tujuan
1. Mengukur seberapa sering pengiriman terlambat dan dampaknya pada kepuasan pelanggan.
2. Menemukan di mana dan di tahap apa keterlambatan terjadi.
3. Menguji apakah keterlambatan membuat pelanggan tidak membeli lagi, dan mengukur nilai uangnya.
4. Mengenali kelompok pelanggan yang paling bernilai untuk dijaga.

### Pertanyaan kunci

| # | Pertanyaan | Dijawab di |
|---|---|---|
| 1 | Berapa persen order yang terlambat, dan apakah rating turun saat terlambat? | `03_late_delivery_rate.sql`, `13_late_vs_rating.sql`, `14_delay_buckets_vs_rating.sql` |
| 2 | Wilayah mana yang paling terdampak, dan apakah jarak berperan? | `15_late_by_state.sql`, `16_seller_distance_effect.sql`, notebook bagian 6-7 |
| 3 | Terlambat di tahap seller atau tahap kurir? | `17_seller_vs_carrier_time.sql`, `18_carrier_time_median.sql` |
| 4 | Apakah pelanggan yang paketnya terlambat lebih jarang membeli lagi? | `27_late_vs_repeat_after_delivery.sql`, notebook bagian 3-4 |
| 5 | Berapa nilai uang yang terpapar keterlambatan? | notebook bagian 5 |
| 6 | Kelompok pelanggan mana yang paling bernilai, dan apakah mereka lebih sering terkena keterlambatan? | notebook bagian 9-13 |

## Ringkasan temuan

| # | Temuan | Angka |
|---|---|---|
| 1 | Keterlambatan sangat berkaitan dengan rating rendah | Rating rata-rata 4,29 (tepat waktu) vs 2,27 (telat). Review bintang 1: 6,6% vs 53,8% |
| 2 | Semakin lama telat, semakin buruk ratingnya | Bintang 1: 25% (telat 1-3 hari), 59% (4-7 hari), 70% (>7 hari) |
| 3 | Keterlambatan terutama terjadi di tahap pengantaran, bukan di seller | Median antar kurir 26,2 hari (telat) vs 6,9 hari (tepat waktu) |
| 4 | Pengiriman lintas negara bagian lebih sering telat | 8,0% vs 4,5% |
| 5 | Rio de Janeiro (RJ) adalah prioritas utama | Sekitar 52% dari kelebihan order telat di wilayah yang telatnya di atas rata-rata |
| 6 | Dampak ke pembelian ulang kecil tetapi nyata | Pelanggan dengan order pertama telat membeli ulang sekitar 30% lebih jarang (odds ratio 0,70; 95% CI 0,55-0,88; p = 0,002) |
| 7 | Retensi rendah di semua kelompok | Hanya sekitar 3-4% pelanggan tepat waktu pada kohort awal 2017 yang membeli lagi. Keterlambatan bukan penyebab utamanya |
| 8 | Hampir semua pelanggan hanya membeli sekali, dan sebagian kecil menyumbang belanja terbesar | 97% pelanggan membeli sekali. Pembeli sekali bernilai tinggi: 23,2% pelanggan, 57,8% total belanja |
| 9 | Tidak ada bukti bahwa pelanggan bernilai tinggi lebih sering terkena keterlambatan | Order pertama telat: 7,6% (nilai tinggi) vs 7,3% (segmen "lama"). Selisihnya tipis |

![Review bintang 1 menurut lamanya telat](images/bintang1_per_kelompok_telat.png)

![Prioritas wilayah](images/prioritas_wilayah.png)

![Pembelian ulang per kuartal](images/pembelian_ulang_per_kuartal.png)

![Porsi pelanggan dan belanja per segmen](images/segmen_pelanggan.png)

## Rekomendasi
1. **Logistik:** tinjau kemitraan kurir dan rute ke RJ, BA, CE, ES, dan MA. Pantau paket yang sudah lebih dari sekitar 15 hari di perjalanan.
2. **Estimasi pengiriman:** tampilkan estimasi yang realistis per rute. Pelanggan tidak keberatan menunggu lama (rating hampir sama antara pengiriman satu negara bagian dan lintas negara bagian), tetapi kecewa saat janji dilanggar.
3. **Seller:** tetapkan target waktu proses sekitar 3 hari.
4. **Retensi:** keterlambatan bukan penyebab utama rendahnya pembelian ulang, jadi perlu strategi sendiri. Uji pengingat pada bulan ke-2 sampai ke-3 dengan rekomendasi dari kategori yang sama (pada kohort awal 2017, sekitar 35% pelanggan yang kembali memilih kategori yang sama, vs sekitar 6% jika dipilih acak).
5. **Prioritas pelanggan:** uji program pengingat dan penanganan keluhan lebih dulu pada pembeli sekali bernilai tinggi (58% dari belanja). Nilai belanja besar belum tentu berarti akan kembali, jadi hasilnya perlu diuji sebelum diperluas.

## Nilai uang
Order terlambat mewakili sekitar **BRL 986 ribu (7,5% dari total BRL 13,2 juta)**. Ini nilai yang *terpapar* keterlambatan, bukan yang hilang. Kerugian langsung dari pelanggan yang tidak kembali diperkirakan kecil, sekitar BRL 4.500 (perkiraan kasar: sekitar 33 pelanggan dikali rata-rata nilai order BRL 136). Biaya utama keterlambatan ada pada rating dan reputasi, yang tidak dapat diukur dari data ini.

## Segmentasi pelanggan
Dari 93.350 pelanggan unik, 97% hanya membeli sekali, sehingga skor RFM klasik tidak membedakan pelanggan. Segmentasi memakai aturan berikut:

| Segmen | Aturan | Pelanggan | % belanja |
|---|---|---|---|
| Pelanggan berulang | 2 order atau lebih | 2.801 (3,0%) | 5,5% |
| Pembeli sekali, nilai tinggi | 1 order, belanja di kuartil teratas (sekitar BRL 155 ke atas) | 21.659 (23,2%) | 57,8% |
| Pembeli sekali, baru | 1 order, belanja di bawah kuartil teratas, order terakhir dalam 114 hari terakhir | 17.229 (18,5%) | 9,2% |
| Pembeli sekali, lama | 1 order, belanja di bawah kuartil teratas, order terakhir lebih dari 114 hari lalu | 51.661 (55,3%) | 27,4% |

Batas 114 hari adalah kuartil pertama recency dan batas BRL 155 adalah kuartil ketiga nilai belanja. Tanggal referensi adalah tanggal order terakhir ditambah satu hari.

## Metode
- **Data:** [Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) (Kaggle), 9 tabel, periode 2016-2018.
- **Cakupan analisis:** 96.470 order berstatus `delivered` (97% dari semua order).
- **Cleaning (SQL):** 8 order tanpa tanggal sampai dikeluarkan. Order dengan lebih dari satu review memakai review terbaru, sehingga 1 order = 1 review. Tabel analisis `orders_clean` berisi 1 baris per order.
- **Definisi telat:** tanggal sampai lebih besar dari tanggal estimasi (dihitung per hari, bukan per jam).
- **Pembelian ulang:** ada order berikutnya yang dibuat setelah order pertama sampai, dibandingkan di dalam kuartal yang sama.
- **Uji statistik:** Cochran-Mantel-Haenszel per kuartal.
- **Validasi:** angka utama dihitung di SQL dan dicocokkan di Python.

## Keterbatasan
- Data observasional: hasilnya menunjukkan hubungan, bukan sebab-akibat.
- Persen pembelian ulang turun pada kuartal terbaru karena waktu observasinya lebih singkat, bukan karena loyalitas menurun.
- Analisis rating memakai 95.824 order yang punya review (99,3%).
- Angka kerugian BRL 4.500 adalah perkiraan kasar berdasarkan asumsi.
- Batas segmen diambil dari kuartil data ini dan bersifat pilihan analis, bukan standar.
- Hanya order yang sudah sampai yang dianalisis. Order yang masih dalam perjalanan saat data berakhir tidak ikut, sehingga persen telat pada pelanggan terbaru kemungkinan terlalu rendah.
- Data berakhir pada 2018, dan konteksnya Brasil.

## Struktur repositori
```
sql/         query audit data, cleaning, dan analisis
notebooks/   Python: pemuatan data, EDA, uji statistik, segmentasi
images/      grafik
```

## Rencana
- Dashboard interaktif Power BI
