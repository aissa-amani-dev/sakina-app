# نص القرآن الكريم (مشروع Tanzil الموثّق)

وفق التقرير (صفحة 20 و21): **لا يُولَّد أو يُعدَّل نص القرآن الكريم يدوياً أو عبر الذكاء الاصطناعي أبداً.**

لإضافة النص الموثّق كاملاً للعمل دون إنترنت:
1. نزّل النص العثماني أو البسيط من الموقع الرسمي: https://tanzil.net/download/
2. أو شغّل السكربت المرفق في جذر المشروع:
   ```bash
   python scripts/fetch_tanzil.py
   ```
3. ضع الملف الناتج هنا بالاسم:
   - `assets/quran/quran_tanzil.json` (برواية حفص)
   - اختيارياً للنسخة المغاربية (صفحة 11 من التقرير): `assets/quran/quran_warsh.json`
   - اختيارياً للترجمة/النطق اللاتيني (بعد مراجعة شروط الترخيص):
     - `assets/quran/translation_en.json`
     - `assets/quran/translation_fr.json`
     - `assets/quran/transliteration.json`

### البنية المدعومة في `quran_tanzil.json`:
```json
{
  "source": "Tanzil.net",
  "riwaya": "hafs",
  "surahs": [
    {
      "number": 1,
      "ayahs": [
        { "number": 1, "text": "..." }
      ]
    }
  ]
}
```
> راجع النص دائماً من جهة مختصة قبل النشر النهائي.
