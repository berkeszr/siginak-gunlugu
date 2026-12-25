// tools/live/mk_data.py üretir; elle düzenleme. Kaynak: docs/video_manifest.md ve proje dosyası Bölüm 9.
/// Gün → (üretilen kare, seslendirme kredisi, toplam kredi).
const episodeCosts = <int, (int, double, double)>{
  0: (8, 4.37, 8.37),
  1: (13, 3.45, 9.95),
  2: (14, 3.91, 10.91),
  3: (10, 3.68, 8.68),
  4: (8, 2.76, 6.76),
  5: (9, 2.53, 7.03),
  6: (9, 2.53, 7.03),
  7: (8, 2.3, 6.3),
  8: (8, 2.3, 6.3),
  9: (8, 2.3, 6.3),
  10: (8, 2.76, 6.76),
  11: (8, 2.99, 6.99),
  12: (8, 1.84, 5.84),
  13: (9, 2.53, 7.03),
  14: (8, 2.53, 6.53),
  15: (8, 2.07, 6.07),
  16: (8, 1.84, 5.84),
  17: (10, 2.3, 7.3),
  18: (8, 1.61, 5.61),
  19: (7, 2.07, 5.57),
  20: (10, 2.07, 7.07),
};
/// Gün 0 ve 1'in sonradan düzeltilmesi.
const episodeFixCost = (2, 1.15, 2.15);
const episodesTotal = 150.39;
