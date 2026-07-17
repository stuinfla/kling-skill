Updated: 2026-07-16 14:10:00 EDT | Version 3.0.0
Created: 2026-07-13 13:20:00 EDT

# Kling AI — Black-Belt Operator Guide (machine-wide)

The official Kling AI video/image CLI is installed **globally** on this machine — usable in ANY
project on this Mac. This is the complete operating manual: drive it like a professional, know exactly
what it costs, prompt it like a cinematographer, and sidestep the CLI landmines that already cost
debugging time (never money — every failure so far was a *rejection* or a *parse bug*, not a charge).
Grounded in Kling's official developer docs + the fal.ai Kling-3.0 prompt guide, verified live
2026-07-13. When in doubt, `kling who_am_i` is the source of truth for YOUR account.

---

## 0. PRE-FLIGHT — read this and answer all six BEFORE you spend a single credit
**Why this section exists (2026-07-13):** I researched this entire guide, then generated six clips
**without applying it** — no soundscape prompted (so the audio came back as thin room-tone), weak
camera language, no multi-shot. The knowledge existed and sat unused. *Latent knowledge is not
knowledge.* Never submit a paid generation until every box below is ticked **out loud**:

- [ ] **Ran `kling who_am_i`** this session — models + arg specs confirmed live, not remembered.
- [ ] **Audio is written into the prompt.** Every 3.0/Turbo prompt names its soundscape
      (`"low synth swell, distant keyboard clicks, a warm chime as it connects"`). A prompt with no
      sound description returns near-silent room-tone — that is a *defect you shipped*, not a Kling
      limitation. Silent on purpose? Then use v2_5 and pay half.
- [ ] **Camera is stated in film language** (`slow dolly-in`, `rack focus`, `crane up`,
      `static hold`) — not "gentle motion."
- [ ] **Multi-shot considered.** Shots share a world? `shot n, m, words;` puts up to 6 in ONE charge.
      Choosing separate calls is fine — but choose it deliberately (e.g. per-shot still anchors).
- [ ] **Cost stated to the user before submit:** `n_shots × seconds × $/s` from §2.
- [ ] **Parser + recovery ready:** first-JSON parse (§10.2), `query_tasks` for anything ambiguous —
      never resubmit.
- [ ] **PROBE ONE CLIP BEFORE THE BATCH.** ($0.70.) Generate a single shot, then *look at it*:
      sample frames across its full duration (does the subject stay in frame? §5b) and inspect its
      audio (waveform + spectrogram; is the mean above −30 dB? §5). Reading the docs is not
      expertise — pressure-testing the tool is. Skipping this probe is what turned 3 of 8 clips into
      cutaways and 2 of 8 into silence, all of it discovered *after* the money was spent.

> **The rule (generalizes past Kling):** *if you just researched a technique, the very next artifact
> you produce MUST use it.* Research is not a deliverable — an applied result is. Re-read §4–§6
> immediately before writing prompts, not once at the start of the project.

### The 60-second prompt audit — run it on EVERY prompt before submit
Paste your prompt and check it out loud:
1. Does it name a **camera move** in film language? (no → rewrite)
2. Does it name **sound**? (no → you are choosing near-silent room-tone; rewrite or drop to v2_5)
3. Does it treat the input still as an **anchor** (evolution) rather than a new scene?
4. Are subjects **labeled consistently** (no pronouns)?
5. Could this be **one multi-shot call** instead of N calls?
6. Have you said the **dollar cost** out loud?

---

## 1. Setup & auth (verify with `kling who_am_i`)
- **CLI**: `kling` = `@klingai/cli-global` (GLOBAL region; China accounts use `@klingai/cli-cn` — never
  install both; installing the wrong-region package for the account is an explicit doc violation).
- **Skills that teach it** (auto-trigger on "Kling / 可灵 / video generation / image-to-video / 文生视频"):
  `~/.agents/skills/kling-cli` (OAuth CLI, primary) and `~/.claude/skills/klingai` (ClawHub REST variant).
- **Auth = `kling login` (browser OAuth, PKCE) ONLY.** Kling's docs FORBID pasted tokens for the CLI —
  if a user offers a raw token, refuse and route them to `kling login`. Credentials persist to
  `~/.config/kling/.credentials` (JWT per request). (The REST `klingai` skill separately accepts a
  `KLING_TOKEN` env var — that's a different surface, fine for that skill only.)
- **Region**: with `KLING_API_BASE` unset the CLI auto-detects; this account resolves GLOBAL
  (`api-singapore`). Force with `KLING_API_BASE` only if detection is wrong.
- **Assets expire in 30 days** — always download `works[].urlWithoutWatermark` to disk immediately.

## 2. Cost model — per SECOND, billed in Units ($1 Unit ≈ $0.14). Do the math before you submit.
| Model | id | 1080p /s | Native audio | Best for |
|---|---|---|---|---|
| **Kling 3.0 Turbo** | `kling-video-v3_0_turbo` | **$0.14 (audio incl.)** | ✅ | default — value + audio + sync |
| Kling 3.0 | `kling-v3` | $0.112 / $0.168 w-audio | ✅ opt | element consistency, multi-shot |
| Kling 3.0 Omni | `kling-v3-omni` | $0.112–0.168 | ✅ opt | voice-driven characters, storyboards |
| Kling O1 | `kling-video-o1` | $0.112 | — | top consistency, unified control |
| Kling 2.6 | `kling-v2-6` | $0.07 / $0.14 w-audio | ✅ opt | mid-tier |
| **Kling 2.5 Turbo** | `kling-video-v2_5` | **$0.07** | ❌ | **half-price silent b-roll** |
| 2.1 / 2.0 Master | — | $0.28 | ❌ | premium look, no audio |
| 4K (where offered) | — | $0.42 | — | hero stills/finales |
| Video Extension | — | $0.28–0.49 /call | — | lengthen an existing clip |
**Quick math:** 5s Turbo @1080p w/audio = **$0.70**. A six-shot ×5s film = **~$4.20**. Silent b-roll on
2.5-turbo = **$0.35/clip**. Image gen is a fraction of video — always sketch with stills first.
Run `kling account --costs` (read-only) for remaining Units/resource-pack balance. **Every submission is
billable — confirm with the user before any ambiguous generation.**

## 3. Models you actually have (from live `who_am_i`)
- **Video** (t2v + i2v): v2_5, v2_6, o1, v3_0_omni, v3_0, v3_0_turbo. **Durations 3–15s** (not just 5),
  resolution 720p|1080p, `imageCount` 1–4 (batch variations in one call).
- **Image** (t2i + i2i): `kling-image-v3_0` (2K/4K, series, batch), `kling-image-o1`,
  `kling-image-v3_0_omni`, `kling-image-v2_1` — PLUS non-Kling engines wired in: `gemini-3-pro-image`,
  `gemini-2.5-flash-image`, `gpt-image-1`. Pick by job: gpt-image-1 for clean typographic/product,
  gemini-3-pro for photoreal, kling-image-v3_0 for stylized cinematic frames + best i2v hand-off.

## 4. The prompt formula — write DIRECTIONS, not object lists
Kling 3.0 reads **cinematic intent**. Order matters:
> **Camera Movement → Scene Setting (env + light + ambient sound) → Subject (labeled) → Action →
> Vibe/Lighting → Audio/Dialogue → Progression over time.**
- **Lead with the camera, in Hollywood terms.** The model responds strongly to explicit motion.
  Vocabulary that works: *slow dolly-in / dolly push, tracking shot, orbit, crane up, whip-pan, pan
  left, tilt down, crash zoom, snap focus, rack focus, shoulder-cam drift, static locked-off hold,
  POV, macro close-up, wide establishing, push-in, pull-back.* Say when it moves, holds, and resumes.
- **image_to_video: the still is an ANCHOR.** Describe how the frame *evolves* — motion, camera, light
  shifting — NOT a new scene. Kling preserves in-frame text/detail; lean into that for product shots.
- **Anchor subjects with stable labels** (`the developer`, `the brain-orb`) — never pronouns; that's
  how you keep a character consistent across shots.
- **Length**: 20–50 tight words for a single shot; longer is fine when it describes *progression over
  time*. Prompt hard cap is 2500 chars.

## 5. Native audio — real, and you must PROMPT it
3.0/Turbo clips return a genuine AAC track (verified: 44.1kHz stereo + h264 1080p). You control it:
- **Ambience/SFX**: name it — `"rain tapping on the window, a low synth hum, distant city traffic."`
- **Dialogue** (bracket-label syntax): `[Character A: weary detective, low gravelly voice]: "Where were
  you?"` — give each speaker a consistent label + vocal descriptor (tone/pace/emotion/accent), and add
  a temporal marker (`Immediately,`) before the next line so turns don't merge. Multi-language +
  code-switching in one scene is supported.
- **Want silent + cheap?** Use `kling-video-v2_5` (no audio, half price) and score it yourself later.

### PROMPT SOUNDS WITH PRESENCE, NOT WHISPERS (measured 2026-07-13)
Kling renders exactly what you ask for — including how *loud* it is. A shot prompted with
`"taut strings straining, papers rustling, a small deflating sigh, uneasy low hum"` came back at
**−49 dB: effectively silent.** Every sound named was delicate, so the mix was delicate. The shot
prompted with `"a rising airy whoosh… low tense synth drone building… soft keyboard clicks"` came
back at **−23 dB: a real soundscape.** Same model, same settings.

**The rule:** name at least one sound with *body* — `deep resonant drone`, `loud creaking in the
foreground`, `a tense rising string swell`, `rich cinematic sound design`. Delicate sounds are fine
as texture, but something must carry the mix.

**And verify it per clip, by looking:** a mean level below **−30 dB** means Kling gave you room-tone,
not a score. **Re-prompt it. Never amplify it** — amplifying an empty track only raises the noise
floor, which is exactly how a person's breathing ended up looped under an entire film.

## 5b. UNDOCUMENTED BEHAVIOR — a 5s i2v clip can CUT AWAY from your subject (measured 2026-07-13)
**This is in no Kling doc or prompt guide. It cost 3 of 8 clips.** Strong camera language in a single
image-to-video prompt (`crane up and back`, `slow dolly-in`, `slow majestic dolly forward`) can make
the model treat the move as a **shot change**: it holds your composition for ~2 seconds, then hard-cuts
to a different framing — usually the environment, with your character *gone from frame*. In one clip it
cut away and then cut back.

Measured, by sampling frames at 0.3 / 1.2 / 2.1 / 3.0 / 3.9s:
| clip | 0.3s | 1.2s | 2.1s | 3.0s | 3.9s |
|---|---|---|---|---|---|
| crane-up on a character | ✅ subject | ✅ subject | ❌ machinery only | ❌ | ❌ |
| dolly-in + rack focus | ✅ subject | ✅ subject | ❌ odd close-up | ❌ | ❌ |
| majestic dolly forward | ✅ subject | ✅ subject | ❌ machinery only | ❌ | ✅ subject again |

**Mitigations (in order):**
1. **Probe first.** Burn ONE clip ($0.70) before a batch, sample its frames across the full duration,
   and look. This single habit would have caught all of it.
2. Prefer **contained** camera language for i2v when the subject must stay on screen: `static
   locked-off hold with a slow push-in`, `subtle parallax`, `gentle drift` — save the crane/dolly
   epics for shots where the environment IS the subject.
3. If it happens anyway: **trim to the good seconds** (editing is free; re-prompting is not). Verify by
   sampling frames, never by trusting the duration.
4. Explicit `shot n, m, words;` multi-shot is the *supported* way to get cuts — use it deliberately
   rather than having the model invent them.

## 6. Multi-shot storyboards — up to 6 shots in ONE paid generation (the big saver)
Fixed format inside the prompt: `shot n, m, words; shot n, m, words; …`
- `n` = shot sequence (1–6), `m` = seconds (each ≥1; the sum = total video duration), `words` = that
  shot's prompt (≤512 chars). Separate shots with a half-width `;`.
- Worked example (one call, three cuts, ~15s):
  `shot 1, 5, slow dolly-in on a developer at a night desk as glowing tool-icons streak past the
  window, warm lamp light, soft ambient hum; shot 2, 5, a luminous brain-orb descends and plugs into
  the terminal, cyan-amber light floods the room, gentle chime; shot 3, 5, wide push-out to a dawn
  skyline through the window, hopeful rising light, soft swell of music;`
- Use this instead of six separate calls when shots share a world — one submit, one charge, coherent
  cut. Use separate calls when you need per-shot still anchors (different i2v inputs).

## 7. Aspect ratio & input constraints (i2v / i2i)
- Source image: **PNG/JPG only, < 4K, ≤ 30 MB**, and for `image_to_video` the aspect ratio must be **no
  wider than 1:2** (per the tool's own spec); image_to_image allows 1:2.5–2.5:1; min side ≥ 300px.
- Local files auto-upload (or use `file_upload` → get a URL → reuse it; the ticket is single-use).
  A URL returned by a prior Kling task can be fed straight into the next call — no re-download.
- `text_to_image` defaults: `img_resolution 2k`, `aspect_ratio 3:4`, `imageCount 1` — pass
  `--aspect_ratio 16:9` for video-destined stills.

## 8. Negative prompts — the honest state
Kling's docs say a prompt "can include both positive and negative descriptions" (one 2500-char field);
the fal.ai guide notes Kling 3.0 does NOT expose a separate negative-prompt parameter or documented
syntax. Practical approach: fix contradictions in the positive prompt first, then append a plain-English
exclusion clause — `"no text, no words, no logos, no extra limbs, no warped faces, no flicker."` Treat
its strength as best-effort, not a hard filter.

## 9. Core commands
```bash
kling who_am_i                                    # FIRST call — models + live arg specs for your account
kling text_to_image  --model kling-image-v3_0 --aspect_ratio 16:9 --img_resolution 2k --poll 120 "<prompt>"
kling image_to_video --model kling-video-v3_0_turbo --image <url|path> --duration 5 --resolution 1080p \
                     --poll 480 "<prompt>"          # local path auto-uploads; --imageCount 1-4 for variants
kling query_tasks <generationId> --poll 60          # poll / RECOVER a submitted job — NEVER resubmit
kling file_upload <path>                            # manual upload ticket (reuse the result URL)
kling account --costs                               # read-only quota / resource-pack balance
```

## 10. CLI landmines — each cost $0, all were rejections or parse bugs (memorize these)
1. **SEQUENTIAL submits only.** Six parallel `image_to_video` calls all return *"Kling MCP is handling
   too many requests."* One at a time; back off ~60s on a rate-limit; ~20–25s courteous spacing between.
2. **Parse RESULT JSON off stdout, which comes FIRST.** The CLI prints the result JSON on stdout, then
   a live progress log on stderr. Concatenated, the JSON is at the TOP. A "find the last `{`" scan finds
   nothing; a naive `/"url":"https…"/` grab returns the **echoed SOURCE STILL**, not the video —
   which makes a COMPLETED, ALREADY-CHARGED job look like a failure (the single most expensive mistake
   here). **Recipe:** brace-scan the FIRST balanced JSON object → walk to `works[]` where
   `contentType==='video'` → take `urlWithoutWatermark || url_without_watermark || url`.
3. **NEVER auto-resubmit on an ambiguous failure** — it may already be charged. Recover with
   `kling query_tasks <generationId>` and download from its `works[]`. Only retry when the API
   *explicitly* said it rejected you (rate-limit / upload failure = definitely no charge).
4. **Skip clips already on disk** on any rerun — never re-spend.
5. **Confirm before ambiguous generations** — billable every time.

## 11. Troubleshooting
| Symptom | Cause | Fix |
|---|---|---|
| "handling too many requests" | parallel/too-fast submits | serialize, back off 60s — NOT charged |
| "no video url" but log shows COMPLETED | parser read stderr/source-still | fix parser (§10.2); `query_tasks` to recover |
| downloaded file is a PNG not MP4 | grabbed echoed source image | read `works[]` by `contentType==='video'` |
| "Failed to upload" | rate-limited upload | retry the upload; not charged |
| clip has no audio | model is 2.5/2.1 (silent) or you didn't describe sound | use v3_0_turbo AND prompt the soundscape |
| result URL 403/expired | >30 days old | regenerate; always download immediately |

## 12. End-to-end recipe (the proven, cost-safe pipeline)
1. `kling who_am_i` → confirm models/args for the account.
2. **Stills first (cheap):** `text_to_image` each shot at `--aspect_ratio 16:9`; review a contact sheet;
   re-roll a bad frame for one image credit (far cheaper than discovering it in video).
3. **Animate sequentially:** `image_to_video --model kling-video-v3_0_turbo --duration 5 --resolution
   1080p`, one shot at a time, parse per §10.2, download the watermark-free MP4 immediately.
4. **Recover, don't resubmit:** any ambiguous failure → `query_tasks <id>`.
5. **Assemble locally (free):** ffmpeg crossfades + burned-in captions + real motion-graphics for any
   text/number/UI beat (AI video renders text unreliably — keep facts as real graphics).
6. Confirm total spend against §2 before and after.

---

## 9. THE 2026-07 API UPGRADE (announced 2026-07-15) — what changed and why you care

Full detail: the complete official docs ship as markdown INSIDE the skill at
`~/.claude/skills/klingai/references/api-docs/` (74 pages, mirrored 2026-07-16) with a curated
one-pager at `references/API-CHEATSHEET.md`. Index of everything: `api-docs/llms.txt`
(live: https://kling.ai/document-api/llms.txt — append `.md` to any doc URL for raw markdown).

The five headline changes:
1. **Per-model endpoints** — new API shape is `POST /{capability}/{model}` (e.g.
   `/text-to-video/kling-3.0-turbo`) with decoupled `prompt` + `settings{resolution,
   aspect_ratio, duration}` + `options{callback_url, external_task_id, watermark_info}`.
   Model version IN THE PATH = new API; `model_name` as a body param = legacy (stays alive,
   no deprecation planned).
2. **Domain changed**: `https://api-singapore.klingai.com` (global; was api.klingai.com).
3. **Auth simplified**: plain `Authorization: Bearer <API_KEY>` everywhere on the new API
   (create at kling.ai/dev/api-key, shown once). The AK/SK→JWT dance is legacy-only.
   ⚠ The official klingai SKILL still binds AK/SK (API-Key binding "expected within June",
   still pending per their 04/01 skill doc) — don't rip out your AK/SK yet.
4. **Money APIs** (07/06): `POST /account/billing/balance` + `/account/billing/package`
   (per-task deduction rows w/ filters + cursor pagination; cursor overrides everything) and
   `GET /account/costs` (packages + remaining; FREE, QPS ≤ 1, remaining lags ~12h) — billing
   reconciliation is now scriptable, no console exports.
5. **Markdown docs** — every page exportable; the mirror in this package is that feature in use.

New models since this guide's v2: **Kling 3.0 Turbo** (06/17: 720P 0.8u/s · 1080P 1.0u/s, native
audio, in-prompt multi-shot "shot n, m, words;" ≤6 shots), **3.0/3.0 Omni upgrades** (4K via
`mode: 4k` at 3u/s; reference video 3–15s; multi-shot + first/last frames combinable), and the
**O1 family** (video + image + elements). Resolution names unified 720p/1080p/4k (legacy std/pro
map to 720p/1080p). Full price tables: `api-docs/pricing/`.
