# Portfolio Website Implementation Blueprint
**Subject:** Reddyvari Nithish Kumar Reddy — Generative AI & LLM Systems Engineer  
**Live URL:** https://nithishkumar.pages.dev/ · **GitHub Pages:** https://nithishkumar2022020.github.io/

---

## 1. Visual Design System & Typography

- **Canvas (`obsidian`):** `#09090B` · **Surface:** `#111114` · **Ink:** `#F4F4F6` · **Muted:** `#9CA3AF`
- **Fonts:** `Space Grotesk` (hero display), `Instrument Serif` (italic editorial accents & resume headings), `Inter` (UI body), `JetBrains Mono` (tags, metrics, canvas labels).
- **Smoothness Rules:** Zero `getBoundingClientRect()` or `querySelectorAll()` inside scroll or animation frames (`assets/character-field.js` caches document-space boxes; `assets/hero-robot.js` caches hero text bounds on `ResizeObserver`; `bindTechCardTilt()` caches hover bounds on `mouseenter` and throttles updates to one `requestAnimationFrame`; `CanvasVisualizer` uses `ResizeObserver` and cancels `rafId` when off-screen or `document.hidden`; `.viz-stage` pills use solid `bg-obsidian/90` without `backdrop-filter`).
- **Privacy Rule:** Do not display a phone number anywhere in `index.html` or `resume.html` (`resume.pdf` retains standard contact header for recruiter downloads).

---

## 2. Views & Navigation

1. **`#view-work`:**
   - **Hero (`#home-hero`):** Display typography with 3D WebGL companion (`assets/hero-robot.js`) and smooth-scroll anchor to `#selected-work`.
   - **Section 1 — `Work Experience` (`#selected-work`):** Featured full-time **Cloud Security Web LLC** card (`Associate Software Engineer · Clinical Speech & DocMan AI.`, clickable case study + live `speech` `<canvas>` visualizer) directly above the **Swecha Telangana** Machine Learning Intern card (`Feb 2025 – Jul 2025`, Hyderabad, India).
   - **Section 2 — `Personal Projects` (`#personal-projects`):** 3 flagship personal product cards (**SYNQRA Scholar**, **MarginCall**, **ToolForge**) with plain-English product headlines, live/repo links, and 60fps `<canvas>` visualizers, followed by a 3-column **Earlier Personal Builds · 2025** strip (`MCP Utilities & Reflective Agent`, `Offline Local Agentic RAG`, `Verilog Waveform Extension`) and an interactive 3D-tilt Technical Stack filter grid.
2. **`#view-case-study`:** Smooth View-Transition case-study reader (`speech -> synqra -> margincall -> toolforge -> speech`) with breadcrumb, live/repo action pills, 4-metric summary strip, interactive hero visualizer with mode toggles, plain-English overview, engineering outcomes, tech stack badges, and next-case-study card.
3. **`#view-info`:** Profile bio, contact card, experience timeline (*Cloud Security Web LLC*, *Swecha Telangana*), 2×2 categorized technical skills matrix, leadership, certifications, and education (`B.Tech ECE, VBIT Hyderabad — Graduated Jul 2025`).
4. **Standalone Routes:**
   - `synqra-demo.html` (`synqra-preview/`): Offline Pixel 8 Pro (`448×997dp`) interactive showcase of **SYNQRA Scholar** with session-storage scroll/view restoration (`assets/demo-navigation.js`).
   - `resume.html` + `resume.pdf`: Web and downloadable single-page vector PDF resume synchronized with completed 2026 work and projects.

---

## 3. Case Studies (`PROJECTS` Order)

1. **`speech` — Cloud Security Web LLC (`Full-Time · Mar–Aug 2026`)**
   - Clinical speech-to-text acceleration (`2,409 ms → 435 ms`, `~5.5×` on CPU) and SymSpell medical spell-correction speedup (`2,330 ms → 282 ms`, `~8.2×`) with ONNX Runtime, unified `perf + stt_eval` ASR accuracy/entity/LASA/quantization harness (`14.03%` medical WER & `1.59%` LibriSpeech WER on Parakeet TDT v2 Q8_0), DocMan LLM-as-a-judge & A/B benchmarking, and Dockerized speaker-diarization workers on Azure Container Apps / Service Bus.
   - Visualizer: `speech` (`latency` race & `wer` benchmark bars).
2. **`synqra` — SYNQRA Scholar (`Scientific Research & Citation App`)**
   - Cross-platform Flutter (Android, iOS, Web, macOS) + React/FastAPI scientific literature & citation studio uniting 5 scholarly databases, Neon PostgreSQL 16 (`pgvector` HNSW + `tsvector` GIN with single-query RRF `k = 60`), bounded multi-agent synthesis (`QueryStrategist → GapReflector → PaperSynthesizer → ClaimAuditor`) with exact PDF page/span highlights and human-approved export, 85%-headroom `$0` multi-key LLM orchestrator, and Dual-Custody BYOK (`X-SYNQRA-BYOK` TLS header + `AES-256-GCM` vault).
   - Visualizers: `rag_flow` (card & toggle) and `synqra` 3D vector/RRF space (case-study default).
3. **`margincall` — MarginCall (`Financial Fact-Checking Platform`)**
   - Financial filing & earnings-call audit terminal on Google Cloud Run & Google ADK 2.x cross-checking executive call audio against SEC 10-Q/10-K & Indian SEBI filings via OIDC A2A Python `Decimal` (`ROUND_HALF_UP`) math sandbox sealed with 64-hex `SHA-256` digests (`22/22` verified), BigQuery `768`-dim `VECTOR_SEARCH`, Model Armor + PDF steganography stripping (`4/4` blocked), `wavesurfer.js` hedging sync, and `gemini-3.8-live` voice copilot (`100%` recall `17/17`, `0` FP).
   - Visualizer: `margincall` (`pipeline` A2A graph & `evidence` waveform-to-filing sync).
4. **`toolforge` — ToolForge (`LLM Fine-Tuning & Testing Lab`)**
   - Fine-tuning & testing workbench for AI tool calling: `Qwen2.5-3B-Instruct` 4-bit NF4 QLoRA pipeline (`29.93M` trainable params across `36×7` projections, `57.09 MiB` FP16 adapter, `4.27 GiB` Tesla T4 training peak), zero-leakage streaming HF splits (`2,500 / 150 / 50`), Dual-Mode Draft 2020-12 + Kuhn-Munkres Hungarian AST scorer (`24/24` adversarial cases, `67/67` Pytest, `61/61` Vitest), and a 7-chapter React 19 workbench on Cloudflare Pages (`$0.00/mo`).
   - Visualizer: `toolforge` (`qlora` convergence/T4 envelope & `ast` Hungarian bipartite call matcher).
