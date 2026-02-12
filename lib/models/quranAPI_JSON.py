import requests
import json

# Editions
AR_EDITION = "quran-uthmani"
EN_EDITION = "en.sahih"  # you can change to en.asad, en.pickthall, etc.
BASE_URL = "https://api.alquran.cloud/v1/quran/{}"

def fetch_edition(edition_id):
    """Fetches a full Quran edition (Arabic or translation)"""
    url = BASE_URL.format(edition_id)
    print(f"Fetching edition: {edition_id} …")
    resp = requests.get(url)
    resp.raise_for_status()
    data = resp.json()
    if data["status"] != "OK":
        raise Exception(f"Failed to fetch {edition_id}: {data}")
    return data["data"]["surahs"]

def combine_quran(ar_surahs, en_surahs):
    """Combine Arabic and English editions into one aligned structure."""
    combined = []
    en_lookup = {
        (s["number"], a["numberInSurah"]): a
        for s in en_surahs for a in s["ayahs"]
    }

    for ar_surah, en_surah in zip(ar_surahs, en_surahs):
        surah_number = ar_surah["number"]
        surah_name_ar = ar_surah["name"]                  # Arabic name
        surah_name_en = en_surah.get("englishName", "")   # English name

        verses = []
        for ar_ayah in ar_surah["ayahs"]:
            key = (surah_number, ar_ayah["numberInSurah"])
            en_ayah = en_lookup.get(key)
            english_text = en_ayah["text"] if en_ayah else "[Missing translation]"
            verses.append({
                "ayah_number": ar_ayah["numberInSurah"],
                "arabic": ar_ayah["text"],
                "english": english_text
            })

        combined.append({
            "surah_number": surah_number,
            "surah_name_ar": surah_name_ar,
            "surah_name_en": surah_name_en,
            "verses": verses
        })

    return combined

def validate_alignment(ar_surahs, en_surahs):
    """Simple alignment checker."""
    if len(ar_surahs) != len(en_surahs):
        print(f"⚠️ Different surah counts: Arabic={len(ar_surahs)}, English={len(en_surahs)}")

    for ar, en in zip(ar_surahs, en_surahs):
        if ar["number"] != en["number"]:
            print(f"⚠️ Surah mismatch: Arabic {ar['number']} vs English {en['number']}")
        if len(ar["ayahs"]) != len(en["ayahs"]):
            print(f"⚠️ Ayah count mismatch in Surah {ar['number']} ({ar['name']}): "
                  f"Arabic={len(ar['ayahs'])}, English={len(en['ayahs'])}")

def main():
    ar_data = fetch_edition(AR_EDITION)
    en_data = fetch_edition(EN_EDITION)

    print("Validating alignment…")
    validate_alignment(ar_data, en_data)

    combined = combine_quran(ar_data, en_data)

    out_path = "quran_combined_clean.json"
    with open(out_path, "w", encoding="utf-8") as f:
        json.dump(combined, f, ensure_ascii=False, indent=2)

    print(f"✅ Combined Quran saved as {out_path}")

if __name__ == "__main__":
    main()
