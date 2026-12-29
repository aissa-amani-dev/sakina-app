"""
Optional helper script to download the verified Quran text from Tanzil.net
and convert it into assets/quran/quran_tanzil.json without altering any characters.

Usage:
    python scripts/fetch_tanzil.py
"""

import json
import urllib.request
import xml.etree.ElementTree as ET
from pathlib import Path

TANZIL_URL = "https://tanzil.net/res/text/uthmani/quran-uthmani.xml"
OUTPUT_PATH = Path(__file__).resolve().parent.parent / "assets" / "quran" / "quran_tanzil.json"


def main() -> None:
    print(f"Downloading verified XML from {TANZIL_URL} ...")
    with urllib.request.urlopen(TANZIL_URL, timeout=60) as resp:
        xml_bytes = resp.read()

    root = ET.fromstring(xml_bytes)
    surahs = []
    for sura_el in root.findall("sura"):
        sura_num = int(sura_el.attrib["index"])
        ayahs = []
        for aya_el in sura_el.findall("aya"):
            ayahs.append(
                {
                    "number": int(aya_el.attrib["index"]),
                    "text": aya_el.attrib["text"],
                }
            )
        surahs.append({"number": sura_num, "ayahs": ayahs})

    payload = {
        "source": "Tanzil Project (tanzil.net) - CC BY 3.0",
        "riwaya": "hafs",
        "surahs": surahs,
    }

    OUTPUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    OUTPUT_PATH.write_text(
        json.dumps(payload, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(f"Saved {len(surahs)} surahs verbatim to {OUTPUT_PATH}")
    print("Please preserve Tanzil attribution and verify before publishing.")


if __name__ == "__main__":
    main()
