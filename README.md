# wirehack7's Profilarr Database

A personal [Profilarr](https://github.com/Dictionarry-Hub/profilarr) database with German-focused custom formats and quality profiles for Radarr and Sonarr.

## Usage

1. Profilarr → **Settings → Database → Add Remote Repo**
2. URL: `https://github.com/wirehack7/profilarr-db`

---

## Quality Profiles

### German Profiles

German is always preferred over English, regardless of quality. English is only grabbed as a fallback and gets replaced as soon as a German release shows up.

| Profile | Allowed qualities | Upgrade Until Score |
|---|---|:---:|
| German 480p | DVD, WEB/Bluray 480p | 25 307 |
| German 720p | up to 720p | 26 307 |
| German 1080p | up to 1080p | 27 307 |
| German 4K | up to 2160p | 28 807 |

#### Why one merged quality group?

Radarr and Sonarr compare **quality first** and use the custom format score only as a tie-breaker within the same quality. They also accept every quality upgrade regardless of score. With a classic quality ladder an English WEB-1080p beats a German HDTV-720p, and an English Bluray-1080p replaces an existing German DL WEB-1080p.

Each profile therefore has a single quality group containing all allowed qualities, so the score alone decides. The former quality order is rebuilt with small resolution and source scores that can never bridge a language tier:

| Custom Format | Score |
|---|:---:|
| German DL / German DL 2 | +25 000 |
| Language: German Only | +15 000 |
| *(English, no language CF)* | 0 |
| Language: Not ENG/GER | -30 000 *(rejected, minimum score 0)* |
| Resolution: 720p / 1080p / 2160p | +1 000 / +2 000 / +3 000 |
| Source: HDTV / WEB / Bluray | +100 / +200 / +300 |
| HDR *(German 4K only)* | +500 |
| DV (w/o HDR fallback) *(German 4K only)* | -1 000 |
| Unwanted: CAM/TS / Line/Mic Dubbed / External Audio / Upscaled / BR-DISK / ISO / 3D | -100 000 *(rejected)* |
| Repack/Proper / v2 / v3 | +5 / +6 / +7 |
| Unwanted: Double Title | -14 000 |

The default delay profile lets releases scoring at least 15 000 (= German) bypass the delay; everything else waits 6 hours.

---

## Custom Formats

| Format | Purpose |
|---|---|
| German DL | Detects German dual-language releases |
| German DL 2 | Alternative German DL pattern (not for *Subbed* titles) |
| Language: German Only | Prefers German-only audio (not for *German Subbed*, which counts as English fallback) |
| Language: Not ENG/GER | Penalizes releases without English or German |
| Resolution: 720p / 1080p / 2160p | Resolution ranking inside the merged quality group |
| Source: HDTV / WEB / Bluray | Source ranking inside the merged quality group |
| HDR | Prefers HDR10, HDR10+, HLG and Dolby Vision over SDR in German 4K |
| DV (w/o HDR fallback) | Dolby Vision without HDR10 base layer (wrong colors on non-DV players) |
| Unwanted: CAM/TS | Rejects CAM, Telesync and Telecine (Sonarr has no such qualities) |
| Unwanted: Line/Mic Dubbed | Rejects German cinema/line audio: MD, LD, AC3MD, AC3LD, LiNE, MiC |
| Unwanted: External Audio | Rejects German audio synced in from another source: AC3D, DTSD, EAC3D …, and *Dubbed* in Radarr |
| Repack/Proper / v2 / v3 | Prefers fixed re-releases (REPACK, PROPER, RERiP). Propers/Repacks are set to *Do not prefer*, so only this score makes them an upgrade. Upgrade Until Score includes the +7 |
| Unwanted: Upscaled | Rejects upscaled fake 4K: Upscaled, AI Upscale, UpsUHD |
| Unwanted: BR-DISK | Rejects full Blu-ray disc images (COMPLETE BLURAY, BDMV, BD50/66). Sonarr has no BR-DISK quality |
| Unwanted: ISO | Rejects disc images: ISO, IMG (incl. Blu-ray/UHD ISO), DVDR, DVD5/DVD9, PAL/NTSC DVD. Sonarr parses DVD images as plain DVD |
| Unwanted: 3D | Rejects 3D releases (3D, BluRay3D, BD3D, MVC, SBS/OU/TAB in half and full, e.g. HSBS, H-OU, FSBS) |
| Unwanted: Double Title | Penalizes *English Title - German Title* series releases (e.g. `Adventure.Time.-.Abenteuerzeit.mit.Finn.und.Jake.S05E04…`). Sonarr cannot map the combined title and refuses the automatic import. The penalty puts them below every parseable release of the same language and keeps them out of the delay bypass; a German double-title release is still preferred over English as a last resort |

---

### Radarr: release names without a year

Radarr matches *Release Title* custom formats against a simplified title in which the parsed movie title is replaced by `A Movie`. For German releases **without a year** Radarr treats everything before `German` as the movie title, so tags in that part are invisible to custom formats:

`Der Hobbit Smaugs Einoede EXTENDED 3D HSBS German DL 1080p BluRay x264` is checked as `A Movie German DL 1080p BluRay x264`, so *Unwanted: 3D* never matches.

Profilarr cannot sync release profiles, so add one by hand in Radarr (**Settings → Profiles → Release Profiles**, no tags = all movies). Release profiles check the full release name. Under **Must Not Contain** add:

```
/\b(3D|BD3D|Blu[-_. ]?Ray[-_. ]?3D|H?SBS|HOU|(Half|Full)[-_. ]?(SBS|OU|TAB)|(?-i:MVC|[HF][-_. ]?(SBS|OU|TAB)))\b/i
```

Sonarr is not affected; it matches custom formats against the full release name.

## Export Script

The `scripts/import.py` script exports Custom Formats, Quality Profiles, and Media Management settings from Radarr and Sonarr and writes them as PCD-compliant SQL files under `ops/`.

### Setup

```bash
pip install -r scripts/requirements.txt
```

Create a `.env` file in the repo root (already in `.gitignore`):

```env
RADARR_URL=https://your-radarr/
RADARR_API_KEY=your_key

SONARR_URL=https://your-sonarr/
SONARR_API_KEY=your_key

DB_NAME=my-profilarr-db
DB_DESCRIPTION=My export
DB_AUTHOR=yourname
DB_REPO=https://github.com/yourname/profilarr-db
```

### Run

```bash
python scripts/import.py
```

Or pass everything via CLI (overrides `.env`):

```bash
python scripts/import.py \
  --radarr-url https://radarr.example.com --radarr-api-key abc123 \
  --sonarr-url https://sonarr.example.com --sonarr-api-key def456 \
  --name my-db --description "My export" --author myname
```

Skip one source with `--no-radarr` or `--no-sonarr`.

### Generated files

| File | Content |
|---|---|
| `ops/1.regular_expressions.sql` | Regex patterns for conditions |
| `ops/2.custom_formats.sql` | Custom format definitions |
| `ops/3.custom_format_conditions.sql` | All condition types |
| `ops/4.tags.sql` | Tags derived from profile names |
| `ops/5.quality_profiles.sql` | Profile metadata |
| `ops/6.quality_profile_qualities.sql` | Groups, members, quality order |
| `ops/7.quality_profile_scores.sql` | Custom format scores per profile |
| `ops/8.quality_profile_tags.sql` | Profile tag assignments |
| `ops/9.media_management.sql` | Naming, quality definitions, media settings |

`ops/11.*` and later are hand-written changes applied on top of the export.
