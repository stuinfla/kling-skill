Updated: 2026-07-15 15:10:00 EDT | Version 1.0.0
Created: 2026-07-15 15:10:00 EDT

# Kling API Cheatsheet — the 2026-07 documentation upgrade, distilled

Everything below is verified against the official markdown docs (announcement email 2026-07-15),
**mirrored in full at `./api-docs/` (74 pages)** — cite `api-docs/<path>.md` for any detail.
Index of every page: `api-docs/llms.txt` (live: https://kling.ai/document-api/llms.txt — every doc
URL serves raw markdown by appending `.md`).

## The five headline changes (07/15/2026 release)

1. **Model-specific endpoints** — each model version has its own path with decoupled params.
2. **Streamlined parameters** — consolidated into `prompt` + `settings{}` + `options{}`.
3. **Standardized auth** — one plain API-Key Bearer flow across all new endpoints.
4. **Deduction details via API** — billing records queryable with filters + cursor pagination.
5. **Markdown docs** — exportable, AI-tool-friendly (this mirror is that feature in use).

## Domain + auth

- **Domain (global): `https://api-singapore.klingai.com`** — CHANGED from `api.klingai.com`.
- **New API auth**: `Authorization: Bearer <API_KEY>` (create at https://kling.ai/dev/api-key;
  shown once). That's it — no JWT.
- **Legacy auth**: AK/SK → self-signed JWT (HS256, `iss`=AK, ~30-min `exp`) — only for
  legacy-style endpoints.
- **How to tell new from legacy**: model version **in the URL path** = new API;
  `model_name` **as a body parameter** = legacy API. Legacy stays available, no deprecation planned.

## The new API request shape (canonical example)

```bash
POST https://api-singapore.klingai.com/text-to-video/kling-3.0-turbo
Authorization: Bearer <API_KEY>
{
  "prompt": "…(≤3072 chars; multi-shot: \"shot 1, 3, words; shot 2, 2, words;\" — up to 6 shots,
             each ≥1s, durations sum to total)…",
  "settings": { "resolution": "720p|1080p", "aspect_ratio": "16:9|9:16|1:1", "duration": 3-15 },
  "options":  { "callback_url": "…", "external_task_id": "unique-per-account", 
                "watermark_info": { "enabled": false } }
}
```
Batch task queries by ID + cursor pagination are supported across the new endpoints.
Callbacks: `api-docs/api/get-started/callbacks.md` · Errors: `error-codes.md` · Concurrency: `concurrency-rules.md`.

## Model map (video) — per-model endpoint docs under `api-docs/api/video/`

| Model | Notes | Doc dir |
|---|---|---|
| **Kling 3.0 Turbo** | native audio; 720P/1080P; 3–15s; in-prompt multi-shot | `3-0-turbo/` |
| **Kling 3.0 / 3.0 Omni** | 4K (`mode: 4k`, 3u/s); reference video 3–15s; omni video editing; multi-shot + first/last frames combinable; elements + voice binding (`element_voice_id`) | `3-0-omni/` |
| **Kling O1** | video generation + element management; new-gen family | `o1/` |
| **Kling 2.6** | motion control, voice management; budget tier from 0.3u/s | `2-6/` |
| **Kling 2.5 Turbo** | budget tier 0.3–0.5u/s | `2-5-turbo/` |
| Motion Control 3.0 / 2.6 | dedicated endpoints | `motion-control*` |
| Avatar (+TTS), Lip Sync (+face recognition), Audio Gen (T2A/V2A), Effects | solution APIs | respective dirs |
| Legacy 2.1 / 2.1 Master / 2.0 Master / 1.6 / 1.5 / 1.0 | still served (legacy standards) | respective dirs |

Image: **Image 3.0/3.0 Omni** (omni generation, elements), **Image O1**, 2.1/2.0/1.5/1.0,
Virtual Try-On, AI Multi-Shot, Outpainting — under `api-docs/api/image/`.

## Pricing anchors (video, per second unless noted — full tables in `api-docs/pricing/`)

- 3.0 Turbo: 0.8u ($0.112) 720P · 1.0u ($0.14) 1080P (audio native)
- 3.0: 0.6–1.2u by audio/voice-control · **4K = 3.0u ($0.42)/s**
- 3.0 Omni: 0.6–1.2u by video-input/audio · 4K = 3.0u
- O1: 0.6u–1.2u by video input · 2.6: from 0.3u · 2.5 Turbo: 0.3–0.5u
- Masters (2.1/2.0): 2.0u/s 1080P · Lip Sync 0.5u/5s · TTS + face-rec 0.05u/call · T2A/V2A 0.25u/call

## The money APIs (new, 07/06/2026) — reconciliation without exports

| What | Call | Key facts |
|---|---|---|
| Balance deductions | `POST /account/billing/balance` | per-task rows: task_id, api_key_name, model, resolution, duration, deduction, before/after balance, list_price, currency |
| Unit (package) deductions | `POST /account/billing/package` | same pattern for resource packs |
| Packages + remaining | `GET /account/costs?start_time&end_time` | **FREE to call**; QPS ≤ 1; remaining_quantity lags ~12h |

Filter semantics (both deduction APIs): same-type filters = OR, different-type = AND;
`start_time`/`end_time` (Unix ms) required unless `cursor` set — **cursor overrides every other
parameter**; keep filters identical across a cursor walk; `limit` ≤ 500.

## Operator gotchas (learned + doc-verified)

- Resolution names unified: `720p/1080p/4k` (legacy `mode` std/pro maps to 720p/1080p).
- `video_sound`: `native` (generated audio) / `original` (keep ref video's) / `off`.
- `external_task_id` must be unique per account; usable for queries; never overwrites system ID.
- The official klingai skill still binds **AK/SK** (API-Key binding "expected within June" per the
  04/01 skill doc — verify before switching the CLI's auth).
- Assets persist **30 days** — download promptly.
- ⛔ Before ANY paid generation: `~/.claude/docs/KLING-OPERATOR-GUIDE.md` §0 pre-flight (audio
  prompted, film-language camera, multi-shot considered, cost quoted, sequential submits,
  recover via query — never resubmit).
