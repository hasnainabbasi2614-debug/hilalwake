#!/usr/bin/env python3
"""Build HilalWake's offline Quran bundle (assets/quran/*.json.gz).

Downloads, validates and compacts:

- Complete Arabic Uthmani text (AlQuran Cloud edition ``quran-uthmani``),
  with each ayah's mushaf page and juz  -> assets/quran/arabic.json.gz
- Complete Urdu translation (``ur.jalandhry``)   -> assets/quran/urdu.json.gz
- Complete English translation (``en.sahih``)    -> assets/quran/english.json.gz
- Tilawat nishanaat (ruku ends, hizb-quarter starts, sajdah ayahs,
  manzil starts) from the same edition's ayah metadata
                                                 -> assets/quran/marks.json.gz
- All 604 Madani mushaf pages with real line breaks (Quran.com API v4
  ``verses/by_page`` word-level ``line_number``)
                                                 -> assets/quran/mushaf_pages.json.gz

Bundle format (gzipped compact JSON, read in Dart with dart:io GZipCodec
+ rootBundle; see lib/src/bundled_quran.dart):

- arabic.json.gz:
  {"v":1,"source":...,"edition":"quran-uthmani",
   "surahs":[[[text,page,juz], ...ayahs], ...114 surahs]}
- urdu.json.gz / english.json.gz:
  {"v":1,"source":...,"edition":"ur.jalandhry",
   "surahs":[[text, ...ayahs], ...114 surahs]}
- marks.json.gz:
  {"v":1,"source":...,"rukuEnds":[[surah,ayah,ruku],...556],
   "hizbQuarterStarts":[[surah,ayah,quarter],...240],
   "sajdahs":[[surah,ayah,id,obligatory01],...15],
   "manzilStarts":[[surah,ayah,manzil],...7]}
- mushaf_pages.json.gz: same per-page shape as encodeMushafPage() in
  lib/src/quran_api.dart, except the end-marker flag is 1/0:
  {"v":1,"source":...,
   "pages":[{"page":1,"juzz":1,"verses":[[surah,ayah,juzz],...],
              "lines":[{"n":lineNumber,
                        "w":[[text,surah,ayah,isEndMarker],...]},...]},
             ...604 pages]}

Usage:
    python3 tool/build_quran_bundle.py [--workers 3] [--cache-dir DIR]

Raw API responses are cached under --cache-dir (default:
$TMPDIR/hilalwake_quran_bundle_cache) so an interrupted run can resume
without re-downloading. Delete that directory to force a fresh download.
Only the Python standard library is used.
"""

from __future__ import annotations

import argparse
import gzip
import json
import os
import sys
import tempfile
import time
import urllib.error
import urllib.request
from concurrent.futures import ThreadPoolExecutor, as_completed
from pathlib import Path

ALQURAN = "https://api.alquran.cloud/v1"
QURAN_COM = "https://api.quran.com/api/v4"
USER_AGENT = "HilalWake-bundle-builder/1.0 (offline Quran bundle)"
TOTAL_AYAHS = 6236
TOTAL_SURAHS = 114
TOTAL_PAGES = 604

REPO_ROOT = Path(__file__).resolve().parent.parent
ASSETS_DIR = REPO_ROOT / "assets" / "quran"

# Known typos in the upstream AlQuran Cloud editions, verified 2026-12-25
# against Tanzil (Uthmani text) and Quran.com (mushaf word text /
# Jalandhry translation) during a full 6,236-ayah audit. Applied on
# every rebuild so the bundle never reintroduces them:
# - quran-uthmani 1:1 starts with a U+FEFF byte-order mark.
# - quran-uthmani 95:1 and 97:1 write the merged Bismillah with a
#   shadda on the baa (بِّسْمِ); the other 111 surahs and the mushaf
#   have بِسْمِ.
# - quran-uthmani 12:39 and 12:41 write يَٰصَىٰحِبَىِ with an extra
#   alef maksura; Tanzil and the Quran.com mushaf have يَٰصَٰحِبَىِ.
# - ur.jalandhry 6:44 writes "جو ان کو کے گئی تھی"; correct Urdu (and
#   the same phrase at 5:14 in this translation) is "جو ان کو کی گئی تھی".
CORRECTIONS = {
    ("quran-uthmani", 95, 1): ("بِّسْمِ", "بِسْمِ"),
    ("quran-uthmani", 97, 1): ("بِّسْمِ", "بِسْمِ"),
    ("quran-uthmani", 12, 39): ("يَٰصَىٰحِبَىِ", "يَٰصَٰحِبَىِ"),
    ("quran-uthmani", 12, 41): ("يَٰصَىٰحِبَىِ", "يَٰصَٰحِبَىِ"),
    ("ur.jalandhry", 6, 44): ("جو ان کو کے گئی تھی", "جو ان کو کی گئی تھی"),
}


def fetch_json(url: str, cache_path: Path, retries: int = 6) -> dict:
    """GET JSON with an on-disk cache and exponential-backoff retries."""
    if cache_path.exists():
        with cache_path.open(encoding="utf-8") as fh:
            return json.load(fh)
    last_error: Exception | None = None
    for attempt in range(retries):
        try:
            request = urllib.request.Request(
                url, headers={"User-Agent": USER_AGENT, "Accept": "application/json"}
            )
            with urllib.request.urlopen(request, timeout=60) as response:
                body = response.read()
            data = json.loads(body.decode("utf-8"))
            cache_path.parent.mkdir(parents=True, exist_ok=True)
            tmp = cache_path.with_suffix(".tmp")
            tmp.write_bytes(body)
            tmp.replace(cache_path)
            return data
        except (urllib.error.URLError, TimeoutError, json.JSONDecodeError) as exc:
            last_error = exc
            # Honour Retry-After on 429 when the server sends it.
            delay = min(2**attempt, 30)
            if isinstance(exc, urllib.error.HTTPError) and exc.code == 429:
                retry_after = exc.headers.get("Retry-After") if exc.headers else None
                if retry_after and retry_after.isdigit():
                    delay = max(delay, int(retry_after))
            if attempt + 1 < retries:
                print(f"  retry {attempt + 1}/{retries - 1} for {url}: {exc} "
                      f"(waiting {delay}s)", file=sys.stderr)
                time.sleep(delay)
    raise RuntimeError(f"Failed to fetch {url}: {last_error}")


def write_gz_json(path: Path, payload: dict) -> int:
    raw = json.dumps(payload, ensure_ascii=False, separators=(",", ":")).encode("utf-8")
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("wb") as fh:
        # mtime=0 keeps the bundle byte-for-byte reproducible.
        with gzip.GzipFile(filename="", mode="wb", fileobj=fh,
                           compresslevel=9, mtime=0) as gz:
            gz.write(raw)
    size = path.stat().st_size
    print(f"{path.relative_to(REPO_ROOT)}: {size:,} bytes gzipped "
          f"({len(raw):,} bytes JSON)")
    return size


def check(condition: bool, message: str) -> None:
    if not condition:
        raise ValueError(f"Bundle validation failed: {message}")


def build_edition(edition: str, cache_dir: Path, with_page_juz: bool) -> list:
    """Download one complete AlQuran Cloud edition as compact surah lists."""
    data = fetch_json(f"{ALQURAN}/quran/{edition}",
                      cache_dir / f"alquran_{edition}.json")
    surahs_json = data["data"]["surahs"]
    check(len(surahs_json) == TOTAL_SURAHS,
          f"{edition}: expected {TOTAL_SURAHS} surahs, got {len(surahs_json)}")
    surahs = []
    total = 0
    for expected_number, surah in enumerate(surahs_json, start=1):
        check(surah["number"] == expected_number,
              f"{edition}: surah order broken at {expected_number}")
        ayahs = []
        for expected_ayah, ayah in enumerate(surah["ayahs"], start=1):
            check(ayah["numberInSurah"] == expected_ayah,
                  f"{edition}: ayah order broken at {expected_number}:{expected_ayah}")
            text = (ayah.get("text") or "").strip().lstrip("\ufeff")
            correction = CORRECTIONS.get(
                (edition, expected_number, expected_ayah))
            if correction is not None:
                wrong, right = correction
                check(wrong in text,
                      f"{edition}: expected typo {wrong!r} at "
                      f"{expected_number}:{expected_ayah} not found; "
                      "upstream may have fixed it — review CORRECTIONS")
                text = text.replace(wrong, right)
            check(bool(text), f"{edition}: empty ayah {expected_number}:{expected_ayah}")
            if with_page_juz:
                page, juz = ayah.get("page"), ayah.get("juz")
                check(isinstance(page, int) and 1 <= page <= TOTAL_PAGES,
                      f"{edition}: bad page at {expected_number}:{expected_ayah}")
                check(isinstance(juz, int) and 1 <= juz <= 30,
                      f"{edition}: bad juz at {expected_number}:{expected_ayah}")
                ayahs.append([text, page, juz])
            else:
                ayahs.append(text)
        total += len(ayahs)
        surahs.append(ayahs)
    check(total == TOTAL_AYAHS,
          f"{edition}: expected {TOTAL_AYAHS} ayahs, got {total}")
    print(f"{edition}: {len(surahs)} surahs, {total} ayahs OK")
    return surahs


def build_marks(cache_dir: Path) -> dict:
    """Tilawat nishanaat from quran-uthmani ayah metadata.

    Counts are the well-known ones and are hard-checked: 556 ruku,
    240 hizb quarters (60 hizb x 4), 15 sajdah ayahs (the source
    includes the second sajdah of Surah Al-Hajj, 22:77; the Hanafi
    count of 14 excludes it), 7 manzil.
    """
    data = fetch_json(f"{ALQURAN}/quran/quran-uthmani",
                      cache_dir / "alquran_quran-uthmani.json")
    flat = []
    for surah in data["data"]["surahs"]:
        for ayah in surah["ayahs"]:
            flat.append((surah["number"], ayah))
    check(len(flat) == TOTAL_AYAHS,
          f"marks: expected {TOTAL_AYAHS} ayahs, got {len(flat)}")

    def starts(field: str) -> list:
        return [[s, a["numberInSurah"], a[field]]
                for i, (s, a) in enumerate(flat)
                if i == 0 or flat[i - 1][1][field] != a[field]]

    ruku_ends = [[s, a["numberInSurah"], a["ruku"]]
                 for i, (s, a) in enumerate(flat)
                 if i == len(flat) - 1 or flat[i + 1][1]["ruku"] != a["ruku"]]
    hizb_quarter_starts = starts("hizbQuarter")
    manzil_starts = starts("manzil")
    sajdahs = [[s, a["numberInSurah"], a["sajda"]["id"],
                1 if a["sajda"].get("obligatory") else 0]
               for s, a in flat if a.get("sajda")]

    check([r[2] for r in ruku_ends] == list(range(1, 557)),
          f"marks: expected 556 ruku in order, got {len(ruku_ends)}")
    check([h[2] for h in hizb_quarter_starts] == list(range(1, 241)),
          f"marks: expected 240 hizb quarters, got {len(hizb_quarter_starts)}")
    check([m[2] for m in manzil_starts] == list(range(1, 8)),
          f"marks: expected 7 manzil, got {len(manzil_starts)}")
    check(len(sajdahs) == 15 and sajdahs[0][:2] == [7, 206],
          f"marks: expected 15 sajdahs starting 7:206, got {sajdahs}")
    print(f"marks: {len(ruku_ends)} ruku, {len(hizb_quarter_starts)} "
          f"hizb quarters, {len(sajdahs)} sajdah, "
          f"{len(manzil_starts)} manzil OK")
    return {
        "rukuEnds": ruku_ends,
        "hizbQuarterStarts": hizb_quarter_starts,
        "sajdahs": sajdahs,
        "manzilStarts": manzil_starts,
    }


def build_mushaf_page(page: int, cache_dir: Path) -> dict:
    """One mushaf page in encodeMushafPage()'s compact shape (flag as 1/0)."""
    verses_json: list = []
    api_page = 1
    while True:
        url = (f"{QURAN_COM}/verses/by_page/{page}"
               f"?words=true&word_fields=text_uthmani,line_number&per_page=50")
        if api_page > 1:
            url += f"&page={api_page}"
        data = fetch_json(url, cache_dir / f"mushaf_page_{page}_{api_page}.json")
        verses_json.extend(data.get("verses") or [])
        pagination = data.get("pagination") or {}
        if api_page >= (pagination.get("total_pages") or 1):
            break
        api_page += 1

    verses = []
    by_line: dict[int, list] = {}
    juzz = None
    for verse in verses_json:
        surah_str, ayah_str = (verse.get("verse_key") or "1:1").split(":")
        surah, ayah = int(surah_str), int(ayah_str)
        verse_juzz = verse.get("juz_number")
        check(isinstance(verse_juzz, int) and 1 <= verse_juzz <= 30,
              f"mushaf page {page}: bad juz for {surah}:{ayah}")
        juzz = verse_juzz
        verses.append([surah, ayah, verse_juzz])
        for word in verse.get("words") or []:
            text = (word.get("text_uthmani") or word.get("text") or "").strip()
            check(bool(text), f"mushaf page {page}: empty word in {surah}:{ayah}")
            line = word.get("line_number")
            check(isinstance(line, int) and line >= 1,
                  f"mushaf page {page}: bad line_number in {surah}:{ayah}")
            by_line.setdefault(line, []).append(
                [text, surah, ayah, 1 if word.get("char_type_name") == "end" else 0])
    check(bool(verses), f"mushaf page {page}: no verses")
    check(bool(by_line), f"mushaf page {page}: no lines")
    return {
        "page": page,
        "juzz": juzz,
        "verses": verses,
        "lines": [{"n": n, "w": by_line[n]} for n in sorted(by_line)],
    }


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--workers", type=int, default=3,
                        help="parallel mushaf-page downloads (default: 3)")
    parser.add_argument("--cache-dir", type=Path,
                        default=Path(tempfile.gettempdir())
                        / "hilalwake_quran_bundle_cache",
                        help="raw-response cache for resumable runs")
    args = parser.parse_args()
    cache_dir: Path = args.cache_dir
    print(f"Raw response cache: {cache_dir}")

    sizes = {}
    arabic = build_edition("quran-uthmani", cache_dir, with_page_juz=True)
    sizes["arabic.json.gz"] = write_gz_json(ASSETS_DIR / "arabic.json.gz", {
        "v": 1,
        "source": "AlQuran Cloud (api.alquran.cloud) edition quran-uthmani",
        "edition": "quran-uthmani",
        "surahs": arabic,
    })
    for edition, filename in (("ur.jalandhry", "urdu.json.gz"),
                              ("en.sahih", "english.json.gz")):
        translation = build_edition(edition, cache_dir, with_page_juz=False)
        # Translation ayah counts must line up with the Arabic surah by surah.
        for i, (ar, tr) in enumerate(zip(arabic, translation), start=1):
            check(len(ar) == len(tr),
                  f"{edition}: surah {i} has {len(tr)} ayahs, Arabic has {len(ar)}")
        sizes[filename] = write_gz_json(ASSETS_DIR / filename, {
            "v": 1,
            "source": f"AlQuran Cloud (api.alquran.cloud) edition {edition}",
            "edition": edition,
            "surahs": translation,
        })

    sizes["marks.json.gz"] = write_gz_json(ASSETS_DIR / "marks.json.gz", {
        "v": 1,
        "source": "AlQuran Cloud (api.alquran.cloud) edition quran-uthmani "
                  "ayah metadata (ruku/hizbQuarter/sajda/manzil)",
        **build_marks(cache_dir),
    })

    print(f"Downloading {TOTAL_PAGES} mushaf pages "
          f"({args.workers} at a time, retries with backoff)...")
    pages: list[dict | None] = [None] * TOTAL_PAGES
    with ThreadPoolExecutor(max_workers=max(1, args.workers)) as pool:
        futures = {pool.submit(build_mushaf_page, p, cache_dir): p
                   for p in range(1, TOTAL_PAGES + 1)}
        done = 0
        for future in as_completed(futures):
            page = futures[future]
            pages[page - 1] = future.result()  # raises on failure
            done += 1
            if done % 100 == 0 or done == TOTAL_PAGES:
                print(f"  {done}/{TOTAL_PAGES} pages")
    check(all(p is not None for p in pages), "some mushaf pages missing")
    check([p["page"] for p in pages] == list(range(1, TOTAL_PAGES + 1)),
          "mushaf pages out of order")
    page1_keys = [f"{s}:{a}" for s, a, _ in pages[0]["verses"]]
    check(page1_keys == [f"1:{a}" for a in range(1, 8)],
          f"page 1 should hold 1:1..1:7, got {page1_keys}")
    page604_surahs = sorted({s for s, _, _ in pages[-1]["verses"]})
    check(page604_surahs == [112, 113, 114],
          f"page 604 should hold surahs 112-114, got {page604_surahs}")
    mushaf_verses = sum(len(p["verses"]) for p in pages)
    check(mushaf_verses == TOTAL_AYAHS,
          f"mushaf pages hold {mushaf_verses} verses, expected {TOTAL_AYAHS}")
    print(f"mushaf: {TOTAL_PAGES} pages, {mushaf_verses} verses OK")
    sizes["mushaf_pages.json.gz"] = write_gz_json(
        ASSETS_DIR / "mushaf_pages.json.gz", {
            "v": 1,
            "source": "Quran.com API v4 (api.quran.com) verses/by_page, "
                      "Madani mushaf line breaks",
            "pages": pages,
        })

    total = sum(sizes.values())
    print("\nBundle summary:")
    for name, size in sizes.items():
        print(f"  assets/quran/{name}: {size:,} bytes ({size / 1024:.1f} KiB)")
    print(f"  TOTAL: {total:,} bytes ({total / 1024 / 1024:.2f} MiB)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
