"""Kategori Modu sabit kelime listeleri (mutfak, el aletleri, renkler)."""

RENKLER = [
    "kırmızı", "mavi", "yeşil", "sarı", "mor", "turuncu", "pembe", "siyah",
    "beyaz", "gri", "lacivert", "bej", "turkuaz", "bordo", "eflatun", "haki",
    "gümüş", "altın", "kahverengi", "lila", "zeytuni", "füme",
    "vişne", "çivit",
]
# NOT: "mercan" bilerek çıkarıldı — TDK'de eşleşen tek kayıt deniz canlısı
# (mercan hayvanı) anlamını taşıyor, "mercan rengi" anlamı word_db.json'da ayrı
# bir tanım olarak bulunmuyor. Oyuncuya yanlış/kafa karıştırıcı bir tanım
# gösterilmemesi için renk listesinden çıkarıldı.

MUTFAK_GERECLERI = [
    "tencere", "tava", "kevgir", "kepçe", "kaşık", "çatal", "bıçak", "tabak",
    "bardak", "fincan", "çaydanlık", "süzgeç", "rende", "oklava", "tepsi",
    "kase", "sürahi", "termos", "fırın", "kavanoz", "sini", "semaver",
    "ibrik", "cezve", "tuzluk", "maşa",
]

EL_ALETLERI = [
    "çekiç", "tornavida", "pense", "testere", "keski", "matkap", "eğe",
    "gönye", "mengene", "kerpeten", "kazma", "kürek", "balta", "tırmık",
    "orak", "mala", "murç", "biz", "zımba", "çekül",
]

# `hayvanlar` ve `bitkiler` listeleri TDK "gts" özellik etiketleri üzerinden
# OTOMATİK olarak oluşturuluyor (bkz. pipeline.build_categories). Bu eşleştirme
# bazen bir kelimenin nadir/ikincil TDK anlamı üzerinden yanlış eşleşiyor;
# ancak word_db.json'da gösterilen `definition` alanı kelimenin yalnızca
# BİRİNCİL anlamını taşıyor. Sonuç olarak oyuncuya kategoriyle hiç alakası
# olmayan bir tanım gösterilmiş oluyor (örn. "yatak" -> hayvanlar kategorisine
# düşüyor ama tanımı "uyunan eşya").
#
# Bu sözlük, elle incelenip kategoriden çıkarılmasına karar verilen kelimeleri
# tutar. `pipeline.build_categories` bu listedeki kelimeleri otomatik eşleşme
# sonucundan çıkarır.
KATEGORI_KARA_LISTE: dict[str, set[str]] = {
    "hayvanlar": {
        "yatak", "jersey", "işçi", "çaylak", "konuk", "perde", "sakız",
        "sivri", "damar", "düğme", "makas", "gıcık", "veba", "kıvırcık",
        "sürüngen", "dişli", "kabuk", "sarpa", "emici", "şerit", "göçebe",
        "tarak", "kobay", "kapsül",
    },
    "bitkiler": {
        "tane", "emir", "çiçek", "ağaç", "meyve", "şapka", "iğne", "delice",
        "bitki", "sürmek", "solunum", "odun", "bayrak", "kesme", "damar",
        "ikiz", "tohum", "şapkalı", "rozet", "sürüngen", "gövde", "şemsiye",
        "flora", "emici", "yosun", "kese", "çanak", "kapsül",
    },
}


def is_plural_form(word: str) -> bool:
    """Kelime Türkçe çoğul eki (-lar/-ler) ile mi bitiyor?

    Kategori Modu'nda oyuncudan her zaman TEKİL bir kelime tahmin etmesi
    beklenir; bu yüzden "kuşlar", "böcekler" gibi çoğul biçimler otomatik
    eşleşme sonucundan çıkarılır.
    """
    lowered = word.strip().lower()
    return lowered.endswith("lar") or lowered.endswith("ler")
