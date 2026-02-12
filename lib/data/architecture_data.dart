class ArchitectureData {
  static final Map<String, String> descriptions = {
    "Achaemenid architecture":
        "Achaemenid mimarisi (MÖ 550–330), Pers İmparatorluğu'nun görkemini yansıtan anıtsal bir stildir. Persepolis gibi şehirlerde görülen bu tarz, devasa taş teraslar, apadana adı verilen sütunlu kabul salonları ve detaylı kabartmalarla karakterizedir. Sütun başlıklarında genellikle boğa, aslan veya griffon figürleri bulunur.",

    "Ancient Egyptian architecture":
        "Antik Mısır mimarisi (MÖ 3100 – MS 30), devasa piramitler, tapınaklar ve obelisklerle tanınır. Ölümden sonraki yaşama verilen önem nedeniyle mezar mimarisi çok gelişmiştir. Taş kullanımı, hiyeroglif süslemeler ve devasa sütunlar bu stilin en belirgin özellikleridir. Giza Piramitleri ve Karnak Tapınağı en iyi örnekleridir.",

    "Romanesque architecture":
        "Romanesk mimari (10. - 12. yüzyıl), Orta Çağ Avrupa'sında yaygın olan, Roma mimarisinden esinlenmiş bir stildir. Kalın duvarlar, yuvarlak kemerler, sağlam sütunlar ve küçük pencerelerle karakterizedir. Katedraller ve kaleler bu tarzda inşa edilmiştir ve sağlamlık hissi verir.",

    "Georgian architecture":
        "Georgian mimarisi (1714–1830), İngiltere'de Kral George dönemlerinde popüler olan, simetri ve orantıya dayalı zarif bir stildir. Palladian mimarisinden etkilenmiştir. Tuğla veya taş cepheler, sash pencereler ve klasik detaylar (sütunlar, alınlıklar) bu stilin ana unsurlarıdır.",
  };

  static String getDescription(String label) {
    // Label genellikle "0 Achaemenid architecture" gibi geliyor, sadece ismi alalım
    String cleanLabel = label.replaceFirst(RegExp(r'^\d+\s'), '');
    return descriptions[cleanLabel] ??
        "Bu mimari yapı hakkında detaylı bilgi bulunamadı.";
  }
}
