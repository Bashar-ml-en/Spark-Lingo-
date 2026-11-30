# Speaking and writing practice (evidence, speech tech, competitors, offline design, safety)

Research date: 2026-11-30. Labels: **[Meta]** meta-analysis; **[Study]** single study; **[Official]** platform documentation; **[Vendor]** company claim, not independent; **[User]** individual user or reviewer; **[Code]** read directly in this repo; **(abstract/snippet)** = full text not read, so verify before quoting a number publicly. Earlier notes (`../Language app benchmark and plan/learning_science.md`, section 3) already cover Lyster & Saito 2010, Li 2010, Hou & Min 2025, EUROCALL 2026 and MALL; they are referenced here only where needed.

## Q1. What does the evidence say about speaking and writing practice?

### Takeaway
Pronunciation instruction, ASR-supported practice with explicit feedback, task repetition and feedback on writing all have positive evidence. Shadowing is promising but rests on small studies. AI-partner effects are moderate at best in the better syntheses, and anxiety effects are small or mixed. The strongest offline recipe is: attempt first, then a specific cue, then retry, repeated over days.

### Cited Findings

**Pronunciation instruction and perception training**
- [Meta] Lee, Jang & Plonsky (2015), 86 studies: d = 0.89 within-group, d = 0.80 between-group (abstract/snippet). One source calls it "large", a UCL paper "medium". — [NAU record](https://experts.nau.edu/en/publications/the-effectiveness-of-second-language-pronunciation-instruction-a-/); [UCL paper](https://discovery-pp.ucl.ac.uk/10068780/1/LL2019.pdf)
- [Meta] Saito & Plonsky (2019), 77 studies: instruction works best for specific features in **monitored, controlled** speech; effects are clearer on specific measures than on global accentedness (abstract/snippet). — [OASIS summary](https://discovery.ucl.ac.uk/10156232/1/OASIS_Summary_Saito_and_Plonsky_2019.pdf); [NAU record](https://experts.nau.edu/en/publications/effects-of-second-language-pronunciation-teaching-revisited-a-pro/)
- [Meta] High-variability **listening** training improves **production** too: 31 studies, small-to-medium production gains. The perception-production link was negligible for individual participants and moderate across studies (abstract/snippet; Uchihara, Karas & Thomson 2024). — [Applied Psycholinguistics](https://www.cambridge.org/core/product/E38D8F5CE65DC708137B0E95F97C6BC7/core-reader)

**CAPT and ASR feedback**
- [Meta] Ngo & Chen (ReCALL), 15 studies, 38 effects: g = 0.69, 95% CI [0.31, 1.08]. — [ReCALL](https://www.cambridge.org/core/journals/recall/article/effectiveness-of-automatic-speech-recognition-in-eslefl-pronunciation-a-metaanalysis/A915444CF252B61D14961D2FE733822D)
  - Feedback: explicit 0.86, indirect (e.g. bare transcript) 0.50.
  - Target: segmental 0.82, suprasegmental 0.37.
  - Duration: 1–4 weeks 0.07 (3 studies), 5–8 weeks 1.01, 9+ weeks 0.72.
  - Setting: **alone 0.44**, with peers 0.89. Beginners 1.33 rests on 2 studies.
  - Caveats: I² 56.6% between and 29.6% within studies; publication bias not formally tested; randomisation count not reported; ESL/EFL only.
- [Study] Feedback need not be perfect: Silpachai et al. (2024), 30 Chinese L1 learners of English, Wizard-of-Oz. On trained items 100% vs 66% correct feedback did not differ (p = .900); 33% was worse than both (p < .001). **No difference on untrained items (p > .600)**, and all three were one session of sound contrasts. — [LL&T](https://psi.engr.tamu.edu/wp-content/uploads/2024/07/llt-2024-good-enough.pdf)

**Shadowing, read-aloud, retelling, repetition**
- No meta-analysis of shadowing was found. An unpublished Oxford MSc systematic review (2024) finds help with comprehensibility, intelligibility, fluency and prosody; evidence on **segments is inconclusive**, and studies lean on controlled tasks. — [Oxford ORA](https://ora.ox.ac.uk/objects/uuid:3104cae1-3a6b-400a-b173-de44384238d2)
- [Study] Shao, Saito & Tierney (TESOL Quarterly): n = 47 (37 vs 10 control), 12 app sessions in two weeks; considerable comprehensibility gain, some accentedness reduction. — [UCL PDF](https://discovery.ucl.ac.uk/10143786/1/TESOL%20Quarterly%20-%202022.pdf)
- [Study] Foote & McDonough (2017): n = 16, 8 weeks, at least 4×10 min/week with self-recording; gains on all speaking measures except accentedness. The snippets show no control group. — [Benjamins](https://www.benjamins.com/catalog/jslp.3.1.02foo)
- Against: a 10-vs-10 BYU thesis found no significant imitation difference. — [BYU](https://scholarsarchive.byu.edu/etd/10069)
- [Study] 4/3/2 (same talk in shrinking time): a 2021 study reports sizable positive fluency effects, with and without delayed correction (abstract/snippet). — [UCL LTR 2021](https://discovery.ucl.ac.uk/10128571/1/LTR2021.pdf). Task-repetition findings are mixed: 52 Polish learners showed more lexical diversity and only marginal fluency gain. — [IRAL listing](https://www.degruyterbrill.com/document/doi/10.1515/iral-2023-0066/html)
- [Study] Read-aloud assistance, 24 Japanese learners: more reuse of source-text words, with indirect speed and repair-fluency gains (abstract/snippet; attribution of this result to the linked page not verified). — [IRAL listing](https://www.degruyterbrill.com/document/doi/10.1515/iral-2023-0128/html)

**Task-based practice and output**
- [Meta] Bryfonski & McKay (2019), 52 TBLT studies, d = 0.93, but disputed: Boers et al. warn that primary studies often mislabel programmes "task-based", and a 2025 comment re-estimates **g = 0.61**. — [SSLA caution](https://resolve.cambridge.org/core/journals/studies-in-second-language-acquisition/article/call-for-cautious-interpretation-of-metaanalytic-reviews/76C39A1C16E34AEA928E69FF89F69E72); [Xuan listing](https://scite.ai/authors/qianying-xuan-3mAdpJ)
- [Study] Output-related: written languaging (explaining your own correction in writing) beat no-languaging and control (abstract/snippet). — [Benjamins](https://www.benjamins.com/catalog/lllt.55.10ish)

**Corrective feedback (oral)**
- [Meta] Prompts beat recasts: 15 classroom studies, N = 827. Already in earlier notes. — [Lyster & Saito 2010](https://resolve.cambridge.org/core/journals/studies-in-second-language-acquisition/article/oral-feedback-in-classroom-sla/4999EE1C8379B2BF026B148EAF373CA1)

**AI/LLM conversation partners, 2023–2026**

| Source | Sample and design | Result | Main limits |
|---|---|---|---|
| [Hou & Min 2025, ReCALL](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/31847710516602398819C5E594038E7B/S0958344025100268a.pdf/dialogue-based-computer-assisted-language-learning-systems-for-second-language-speaking-development-a-three-level-meta-analysis.pdf) [Meta] | 16 studies, 89 effects | speaking g = 0.61 | mixes pre-LLM systems |
| [Kansizoglu & Kayhan](https://dergipark.org.tr/en/download/article-file/5297158) [Meta] | 16 studies, k = 17 | g = 1.035 | outlier; bias handling not checked |
| [Ding & Yusof 2025](https://ideas.repec.org/a/pal/palcom/v12y2025i1d10.1057_s41599-025-05550-z.html) | n = 60, Mondly, 6 weeks, control doing other practice | IELTS speaking up, anxiety down vs control | abstract only; one centre; randomisation unconfirmed |
| [Turkish crossover study](https://pmc.ncbi.nlm.nih.gov/articles/PMC12832806/) | n = 48, within-subject, AI vs human **exam** | anxiety d = 0.39 lower; scores no different (d = 0.13); 10 of 11 interviewees preferred humans | not a learning study; novelty; internal number inconsistencies (r −.500 vs −.628) |
| [SmallTalk2Me study, 2025](https://pubmed.ncbi.nlm.nih.gov/40812259/) | indexed as RCT; n not retrieved | anxiety down | page blocked |
| [WorldCALL 2023 ChatGPT](https://papers.iafor.org/wp-content/uploads/papers/worldcall2023/WorldCALL2023_75518.pdf) | n = 31 Japanese undergraduates | preliminary | no strong design |
| [2026 conference review](https://www.shs-conferences.org/articles/shsconf/pdf/2026/09/shsconf_icepcc2026_02014.pdf) | review | anxiety effects mixed: some null or negative | narrative |

**Written corrective feedback**
- [Meta] Kang & Han (2015): about 21–22 studies, "small to moderate" overall. Direct and focused feedback looked better than indirect/unfocused, **not significantly** (secondary citations). — [LEARN paper](https://so04.tci-thaijo.org/index.php/LEARN/article/download/274068/184834/1124157); [JLE](https://jle.hse.ru/article/download/16039/15434)
- [Meta] Lim & Renandya: moderate overall; direct > indirect, not significant. — [NIE repository](https://repository.nie.edu.sg/handle/10497/22307)
- [Meta] Automated feedback on students' writing (not L2 only): Fleckenstein et al. 2023, **g = 0.55**. — [PMC10351274](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC10351274)
- [Meta] Computer-mediated feedback in L2 writing: Park 2025, 19 effect sizes, g = 1.602 overall, yet automated 0.937 and immediate 0.875. An overall figure well above the subgroup figures shown is odd; treat as unreliable until read in full. — [RePEc](https://ideas.repec.org/a/asi/ijells/v14y2025i1p17-30id5328.html). A 2022 meta-analysis gives d = 1.21 overall, with a **medium effect for AWE** and large for non-AWE (abstract/snippet). — [SDL record](https://sindex.sdl.edu.sa/esploro/outputs/journalArticle/Computer-Mediated-Corrective-Feedback-to-Improve-L2/9924886708331)
- LLM feedback: an AERA 2026 meta-analysis abstract calls findings "fragmented and inconsistent". — [AERA 2026](https://convention2.allacademic.com/one/aera/aera26/online_program_direct_link/view_paper/2334819/)

**Dictogloss, copying, combining, translation**
- [Study] Dictogloss with 50 Spanish children aged 11–12: pairs slightly ahead, but **the targeted grammar did not improve**. — [EHU](https://addi.ehu.es/handle/10810/66049)
- [Study] Adding metalinguistic explanation in dictogloss: moderate effect on metalinguistic awareness, large effect on use of third-person -s during interaction (abstract/snippet). — [IRAL 2024](https://www.degruyterbrill.com/document/doi/10.1515/iral-2024-0167/html)

**Handwriting vs typing**
- [Study] Chinese as a foreign language (48 adults): handwriting strengthened character-**meaning**, pinyin typing strengthened character-**sound**; authors favour combining both. — [Perfetti lab 2015](https://www.lrdc.pitt.edu/perfettilab/PubPDFs/WritingQualityChinese_Perfetti_2015.pdf); [Guan et al.](https://www.lrdc.pitt.edu/perfettilab/pubpdfs/Writing%20strengthens%20Guan%20JEP.pdf)
- [Study] 62 intermediate Chinese learners: character typing positively **predicted** handwriting, most at lower proficiency (correlational). — [FSU/ScholarSpace](https://scholarspace.manoa.hawaii.edu/server/api/core/bitstreams/ed670bac-9d74-48ee-a529-75cd09a85884/content)
- [Study] New letters: handwriting beat typing for naming/writing Georgian and Armenian letters in Spanish **children**. — [Perea lab](https://www.uv.es/mperea/HandwritingJECP.pdf). Adults learning Arabic letters: only handwriting produced both motor and amodal letter representations. — [Psychological Science study](https://journals.sagepub.com/doi/10.1177/0956797621993111)
- [Study] Counter-evidence for whole words: Indonesian words (Latin script), **post-test scores did not differ by tool**; only N400 and mood did, with no delayed test. — [PMC8222525](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8222525/)

### Inferences
- Solo ASR practice (0.44) is weaker than the headline 0.69, and the under-4-week pooled effect is near zero (only 3 studies). Design for repeated, spaced speaking, not one-off "say it" buttons.
- The 66%-accuracy finding supports imperfect feedback **on trained items**; it does not justify unreliable scores or promise transfer.
- Minimal-pair listening (several voices) is offline, needs no microphone, and has evidence of production transfer. Device TTS usually offers few voices, so "high variability" is only partly achievable without recorded audio.
- Handwriting belongs at the letter/character stage for zh, ja, ar, hi, th, ko, ru, not for Latin-script vocabulary.

### Gaps
- No pooled effect found for pushed output, shadowing, read-aloud, retelling, dictogloss, sentence combining, copying, translation or free writing in L2. Elabdali (2021, collaborative writing) exists, effect size not retrieved.
- No large, long RCT of an LLM tutor with blinded standardised speaking outcomes, and no anxiety-outcome meta-analysis found.
- Exact g for Kang & Han, Lim & Renandya, and metalinguistic WCF not retrieved.

## Q2. How far can on-device recognition be trusted, and what runs offline?

### Takeaway
Treat recognition as "did software recover these words?", never "was this pronounced well?". Small offline models are good enough for coarse word matching in roughly es, it, pt, ru, de, en, usable with caution in ja/zh/fr/ms, and poor in hi, ar, ko, tl, th unless larger models are used. Figures are mostly for native read speech, so learners will do worse.

### Cited Findings

**Learner-speech reliability**
- WER for non-native speech is quoted as high as ~30% for automatic vs ~5% for human transcription of native speech (secondary statement in a search excerpt). — [arXiv search hit, MDD paper](https://arxiv.org/pdf/2209.06265) (exact source page not verified)
- Google Voice Typing recognised ESL speech at ~90% (McCrocklin & Edalatishams 2020, cited second-hand), but that study reportedly found **no significant correlation between ASR accuracy and comprehensibility** ratings for L1-Spanish speakers. — [Łódź paper](https://czasopisma.uni.lodz.pl/research/article/download/21581/21429/50600); [PSLLT](https://www.iastatedigitalpress.com/psllt/article/18470/galley/17820/view/) (attribution between these two hits not verified)
- Children: Dutch Whisper read-speech WER 8.0% native vs **24.8% non-native** children. — [arXiv 2306.16710](https://arxiv.org/pdf/2306.16710)
- **False-accept mechanism:** in Dutch child reading, Whisper omitted 202 incorrectly read attempts vs 22 for Wav2Vec2, with best miscue-detection precision only 0.52 (Whisper) and recall 0.83 (Wav2Vec2 Large). — [arXiv 2406.07060](https://arxiv.org/pdf/2406.07060v1)
- A 2026 NLP4CALL paper (one Italian speaker, 14 affix tokens) concludes automatic L2 methods vary by task and need "appropriate caution"; the one misclassified token scored above the mean of correct ones. Very small. — [ACL Anthology](https://aclanthology.org/2026.nlp4call-1.8.pdf)

**Whisper FLEURS WER %, native read speech** (original 2022 paper, Table 13, extracted from the PDF; columns realigned by hand — re-check before publication; **zh, ja, th are effectively character error rate**, so not comparable) — [Radford et al., arXiv 2212.04356](https://arxiv.org/pdf/2212.04356)

| Course | tiny | base | small | large-v2 |
|---|---|---|---|---|
| en | 12.4 | 8.9 | 6.1 | 4.2 |
| es | 15.9 | 9.9 | 5.6 | 3.0 |
| pt | 20.1 | 13.0 | 7.3 | 4.3 |
| de | 27.8 | 17.9 | 10.2 | 4.5 |
| it | 29.8 | 17.9 | 9.8 | 4.0 |
| ru | 31.1 | 20.5 | 11.4 | 5.6 |
| fr | 41.4 | 28.5 | 15.0 | 8.3 |
| ko | 36.1 | 27.8 | 19.6 | 14.3 |
| ja (CER) | 37.0 | 22.8 | 12.0 | 5.3 |
| zh (CER) | 40.5 | 34.1 | 20.8 | 14.7 |
| ms | 51.2 | 35.1 | 18.9 | 8.7 |
| th (CER) | 58.8 | 38.2 | 21.9 | 11.5 |
| ar | 63.4 | 48.8 | 30.6 | 16.0 |
| tl | 65.6 | 45.8 | 27.7 | 13.8 |
| hi | 102.3 | 101.1 | 38.4 | 21.5 |

**Vosk small models** — all Apache-2.0 unless stated; test sets differ, do not compare across languages. — [Vosk models](https://alphacephei.com/vosk/models)

| Course | Size | Published error |
|---|---|---|
| en | 40M | 9.9–10.4 |
| es | 39M | 11.2–16.7 |
| de | 45M | 13.8–30.7 |
| it | 48M | 16.9–25.9 |
| fr | 41M | 19.3–27.3 |
| pt | 31M | 32.6–68.9 |
| ru | 45M | 11.8–32.0 |
| zh | 42M | 17.2–38.3 |
| ja | 48M | CER 9.5–17.1 |
| ko | 82M | 28.1 |
| hi | 42M | 20.9–24.7 |
| ar | 158M | **Tunisian only** (16.1); general models 318M+ |
| tl | 320M, **CC-BY-NC-SA** | 18.6 (FLEURS) |
| th, ms | none listed (th: external link) | — |

**Other offline engines**
- whisper.cpp: MIT; tiny 75 MiB disk/~273 MB RAM; base 142/~388; small 466/~852; Android and WebAssembly examples; optional Silero VAD. Sizes for quantised models not given. — [whisper.cpp](https://github.com/ggml-org/whisper.cpp)
- sherpa-onnx: Android builds; lists Thai (148M int8 encoder) and Korean (68M int8 encoder) zipformers, and SenseVoice (zh/en/ja/ko/yue). Model licences **not stated** on the page: check dataset terms before shipping. No Malay found. — [model page](https://k2-fsa.github.io/sherpa/onnx/pretrained_models/offline-transducer/zipformer-transducer-models.html); [function list](https://pub.dev/documentation/sherpa_onnx/latest/)

**Platform recognisers**
- Android `SpeechRecognizer`: docs say the implementation is "likely to stream audio to remote servers"; needs RECORD_AUDIO. `createOnDeviceSpeechRecognizer` and `isOnDeviceRecognitionAvailable` are API 31+; `checkRecognitionSupport` and `triggerModelDownload` API 33+. Confidence is optional. Languages and quality are device-dependent: the docs publish no accuracy. — [Android reference](https://developer.android.com/reference/android/speech/SpeechRecognizer)
- capacitor-community/speech-recognition: MIT; options are language, maxResults (max 5), prompt, popup, partialResults — **no on-device option documented**; `getSupportedLanguages()` unavailable on Android 13+. — [GitHub](https://github.com/capacitor-community/speech-recognition)
- Web Speech API: not Baseline; some browsers send audio to a server unless `processLocally`; `available()`, `install()` and `phrases` (biasing) exist. — [MDN](https://developer.mozilla.org/en-US/docs/Web/API/SpeechRecognition)
- Chrome on-device intent: shipping desktop M135 (Windows/Mac/Linux), ~60 MB per pack; Android and WebView not mentioned. — [blink-dev](https://groups.google.com/a/chromium.org/g/blink-dev/c/VNOok2dbmHM)

**Azure pronunciation assessment (server, for Sparky)**
- 33 locales include ar-EG/SA, zh-CN, en, fr, de, hi, it, ja, ko, **ms-MY**, pt, ru, es, **th-TH**; **no fil-PH/tl** (confirms 14 of 15). — [Language support](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/language-support?tabs=pronunciation-assessment)
- **Prosody is en-US only.** AccuracyScore measures closeness to a *native* speaker's phonemes. — [How-to](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/how-to-pronunciation-assessment)
- [Vendor] ">0.5" Pearson with human judges, no per-language breakdown; it tells customers to run their own evaluation and set thresholds, and notes noise, mic distance and no mixed-language support. — [Microsoft limitations, 2026](https://learn.microsoft.com/en-us/azure/foundry/responsible-ai/speech-service/pronunciation-assessment/characteristics-and-limitations-pronunciation-assessment)

**What the repo does today [Code]** (file paths, not web sources)
- `app/speech.js` `listen()` joins the top **3 alternatives** into one string; `app/main.js` `speakTry` prints it as `Heard "…"`, and `app/text.js` `spokenMatch` counts words in an unordered set. Effects: the learner may see three concatenated guesses; a word in any guess, in any order, counts. This raises false accepts. ([app/speech.js](../../app/speech.js), [app/main.js](../../app/main.js), [app/text.js](../../app/text.js))
- The Web `listen()` does not set `processLocally`; speech is off by default and described as not a pronunciation score. ([legal/voice-notice.html](../../legal/voice-notice.html))
- The Android manifest declares only INTERNET, with **no RECORD_AUDIO**, although `app/recorder.js` says recording works in the WebView; minSdk is 24. Any Android recording feature would need the permission plus a runtime request (not tested on a device). ([manifest](../../mobile/android/app/src/main/AndroidManifest.xml))

### Inferences
- **Trust tiers for word-match, inference from native-speech errors, must be piloted:** (A) en, es, pt, de, it, ru; (B) fr, ja, zh, ko; (C) ms, th, ar, hi, tl — self-rating by default, recognition optional and clearly "experimental". Tiny Whisper should not be used for tier C.
- Honest result wording: "The recogniser wrote: …. 5 of 6 words appeared in order. It can mishear you, and it can also miss mistakes." Offer "I said it correctly" override and never feed recognition failure into FSRS as a lapse.
- A language model pulls unclear speech toward plausible words, and biasing it with the expected sentence worsens false accepts. Use free transcription, one alternative, ordered alignment, per-word states "recognised / not recognised", no percentage.
- Offline Android order of preference: (1) record-and-compare, no ASR; (2) native on-device recogniser via a custom Capacitor plugin on API 31+, with support check on 33+; (3) optional downloadable Vosk/whisper model. Bundling models for 15 courses is impractical (hundreds of MB). The existing community plugin cannot guarantee on-device.
- whisper.wasm in WebView is technically listed but speed on budget phones is unproven here.

### Gaps
- No per-language false-accept/false-reject rates for L2 learners with Web Speech, Android, Whisper small/tiny or Vosk were found. A small pilot (native + learner clips per course) would be needed.
- WebView support for Web Speech is not documented in fetched pages; the repo treats it as unavailable on Android.
- Azure validity per language: no independent study found.

## Q3. What do leading apps do, and what do users complain about?

### Takeaway
Market pattern: scripted repetition, then AI role-play, with correction after the conversation rather than during it. Official pages promise confidence and fluency; independent support is thin. The recurring complaints found concern wrong recognition, repetitive AI and billing.

### Cited Findings
- **Duolingo Video Call** [Official]: Max tier; ~1 min early, up to ~3 min later; Lily opens, can repeat or slow down; **no correction mid-call**, learners can review after (transcript, AI feedback). — [Video Call](https://blog.duolingo.com/video-call); [AI and Video Call](https://blog.duolingo.com/ai-and-video-call); [Duolingo Max](https://blog.duolingo.com/duolingo-max). Languages at Jan 2025: en, es, fr, de, it, pt, ja, ko. — [Investor release](https://investors.duolingo.com/news-releases/news-release-details/duolingo-launches-ai-powered-video-call-android) (later list not found)
- [Vendor] Duolingo says callers improved more on a "standardized speaking test" after a month; the blog gives **no n, test name, effect or randomisation**, and one group is self-selected at "at least twice a day". — [Research report](https://blog.duolingo.com/video-call-research-report)
- [User] Complaints: misheard speech ending a call ([review](https://nuclearmonster.com/2025/06/duolingo-max-is-expensive-sad-and-ineffective)); same questions repeated, though improved ([review](https://davidwilliamrosales.com/2025/09/27/duolingo-max-review/)).
- **Speak** [Vendor]: learn phrase → drill → converse; real-time pronunciation feedback; es, fr, ko, ja, it, zh, en; claims 15M+ downloads. — [speak.com](https://www.speak.com/)
- **Babbel Speak** [Official]: beta AI role-play in es, fr, de, it (as shown); post-conversation feedback on tasks and vocabulary. — [Practice page](https://www.babbel.com/babbel-conversation-practice); [Help](https://support.babbel.com/hc/articles/25875402999826); [origin story](https://www.babbel.com/en/magazine/from-hackathon-to-home-screen-the-story-behind-babbel-speak). Users want more guided feedback ([Trustpilot](https://uk.trustpilot.com/review/babbel.com?page=6)).
- **Busuu** [Official]: writing and speaking tasks go to native speakers; corrections are voluntary; Premium is prioritised and free users may wait. — [Corrections](https://www.busuu.com/en/how-to/corrections); [Help](https://help.busuu.com/hc/en-us/articles/16721992566417-How-can-I-correct-other-learners-exercises). Independent review questions correctness of peer advice. — [Mezzoguild](https://mezzoguild.com/busuu-review)
- **Pimsleur Voice Coach** [Official, older FAQ]: Fair/Good/Excellent bands in Practice mode, 1–100 only in Challenge; Premium only; some languages excluded. — [FAQ PDF](https://d1enwirvb3djmg.cloudfront.net/Pimsleur-Guides-Booklets/Pimsleur_Voice_Coach_FAQ.pdf)
- **ELSA** [User]: correct-sounding speech or clear accents marked wrong. — [Capterra](https://www.capterra.com/p/240698/ELSA-Speak/reviews/); [Headway review](https://makeheadway.com/blog/elsa-speak-review/)
- **HelloTalk** [Official]: exchange plus AI scores for pronunciation/grammar; some AI tools paid. — [Features](https://www.hellotalk.com/en/features)
- **Praktika**: AI avatars ([listing](https://www.producthunt.com/products/hellotalk/alternatives)); the Trustpilot page surfaced billing/subscription complaints ([Trustpilot](https://uk.trustpilot.com/review/praktika.ai?page=9)). **Langotalk**: AI coach with voice (same listing; no official page read).
- **Skritter** [Official]: automatic stroke grading the learner can override; a no-hint writing mode is **self-graded**. — [Grading buttons](https://docs.skritter.com/article/83-grading-buttons); [Writing modes](https://docs.skritter.com/article/281-writing-modes). Its 2014 blog admits software cannot know intent and is lenient. — [Skritter blog](https://blog.skritter.com/2014/07/improve-your-character-writing-by-enabling-raw-squigs)

### Inferences
- Skritter's "auto grade + override + self-graded mode" and Pimsleur's verbal bands are the most honest patterns to borrow. Spark Lingo can differentiate on offline, free, privacy-preserving production, and on stating recogniser limits.
- Community correction needs accounts, moderation and child-safety work: out of scope for a local-first app. A cheap substitute is "copy/share my text with a friend".

### Gaps
- No systematic complaint dataset; no Speak-specific complaints, no Reddit threads, no official Praktika/Langotalk detail found. Current Duolingo 2026 language list not confirmed.

## Q4. What practice works offline, and what needs the server?

### Takeaway
Most of the evidence-backed loop can be offline: listen, attempt, record, compare, retry, rebuild, transform, write with a checklist. Only open-ended conversation, free-text grammar correction and phoneme scoring need the server.

### Cited Findings
- Self-rating is biased: Trofimovich et al. (2016) found low-end speakers **overestimated** and high-end underestimated their accent/comprehensibility. — [UCL PDF](https://discovery-pp.ucl.ac.uk/1525231/1/Isaacs_Trofimovich%20et%20al%202016.pdf). Another study: self vs rater comprehensibility r = .18. — [MDPI Languages](https://mdpi.com/2226-471X/9/3/109) (snippet; which hit carried this number not verified)
- Explicit feedback 0.86 vs indirect 0.50 and segmental 0.82 vs suprasegmental 0.37. — [Ngo & Chen](https://www.cambridge.org/core/journals/recall/article/effectiveness-of-automatic-speech-recognition-in-eslefl-pronunciation-a-metaanalysis/A915444CF252B61D14961D2FE733822D)
- Shadowing doses that worked: 12 sessions/2 weeks ([Shao et al.](https://discovery.ucl.ac.uk/10143786/1/TESOL%20Quarterly%20-%202022.pdf)); 4×10 min/week for 8 weeks with recording ([Foote & McDonough](https://www.benjamins.com/catalog/jslp.3.1.02foo)).
- Repeating and shortening a talk helped fluency. — [4/3/2 study](https://discovery.ucl.ac.uk/10128571/1/LTR2021.pdf)

### Inferences

| Exercise | Offline? | Design | Honest label |
|---|---|---|---|
| Echo, then shadow | Yes (TTS + mic) | hear → repeat after → speak along; 3 takes; slow/normal | "Practice", no score |
| Record and compare | Yes | model, then me, A/B playback; specific yes/no questions (did I drop an ending? which word differed?); rate "clear / unsure / not yet" | self-rating |
| Timing strip | Yes for learner audio | energy envelope: total length, pauses, start delay. **Native TTS gives no audio buffer to the WebView in the current call** (plugin only speaks), so model waveform needs pre-recorded/synthesised-to-file audio | "timing only, not pronunciation" |
| Minimal pairs | Yes | listen-and-choose, then say; needs trustworthy audio | listening accuracy |
| Say-from-meaning, then reveal | Yes | L1 prompt → say aloud → reveal and self-grade | self-rating |
| Retell | Yes | 2–4 known sentences, 3 keywords, 60→45→30 s | fluency practice |
| Rebuild / dictogloss-lite | Yes | hear twice, keyword notes, rebuild, diff with original | exact diff; accepts listed variants |
| Transform / combine | Yes, **if answer sets are authored** | negate, change tense/person, join with "because" | "one of the accepted answers" |
| Typing for non-Latin scripts | Yes | OS keyboard; transliteration-tolerant check | typed recall |
| Letter/character tracing | Yes | canvas + stroke data (licences need checking); self-grade or lenient | stroke practice |
| Guided writing | Yes | frame → 2–4 sentences → checklist (used target words? verb in each sentence? reread aloud?) → model answer | no automated grade |
| Free chat, free-text correction | **Server** (Sparky) | prompts before answers; corrections after the turn; limit 1–2 | "AI, can be wrong" |
| Phoneme scoring | **Server** (Azure, 14 courses) | word-level hints; no tl; no prosody outside en-US | Azure estimate |

- Priority for product: (1) fix `listen()` alternatives/ordering/wording; (2) record-compare + shadow, all 15 courses; (3) rebuild and transform with authored variants; (4) guided writing with checklist; (5) script tracing for non-Latin; (6) Sparky later.
- Self-rating should be concrete and comparative because global self-judgment is inaccurate; do not let it alone promote FSRS state. Keep speaking as a separate optional track with no penalty when silent (quiet mode, skip).
- Feedback ladder for typing: mark location → hint type (word order, ending, accent) → retry → reveal. This uses the prompt advantage; beginners should reach the answer within one or two tries, since direct feedback tends to look better (non-significantly) in writing.
- No phone-quality pitch score: tone display for zh/th is tempting, but there is no validity evidence here and noise would mislead.
- Keep recordings in memory only (existing recorder produces a WAV Blob), discard on leaving the card.

### Gaps
- No study found of waveform/timing self-comparison alone, or of rubric self-check for A1–A2 app learners. These are design bets; measure with delayed retention and completion.
- Stroke-data licences and TTS-to-file support in the Capacitor plugin not researched.

## Q5. Safety and honesty: claims, consent, children

### Takeaway
Never call transcript match a pronunciation score, never imply a native-like or CEFR result from it, ask before the mic, state where audio goes, and keep voice features away from under-13s unless counsel has cleared them. Not legal advice.

### Cited Findings
- **Google Play** [Official]: microphone data is sensitive. Where collection may be unexpected, an in-app disclosure must come **before** the permission request, separate from the privacy policy, followed by affirmative consent; dismissing is not consent. — [User Data policy](https://support.google.com/googleplay/android-developer/answer/9888076)
- **Families** [Official]: microphone sensor data counts as sensitive children's information; must comply with applicable law. — [Families policy](https://support.google.com/googleplay/android-developer/answer/9893335)
- **AI content** [Official]: generative-AI apps must include in-app reporting/flagging. Relevant when Sparky ships. — [AI-Generated Content policy](https://support.google.com/googleplay/android-developer/answer/14094294)
- **COPPA**: amended rule's main compliance date was 22 April 2026; voiceprints are now personal information. The audio exception is narrow: audio used only to answer the request, deleted immediately, no other personal info, and notice given. — [Finnegan](https://www.finnegan.com/en/insights/articles/coppas-amended-rule-is-now-in-full-effect-what-operators-need-to-know.html); [Loeb](https://www.loeb.com/en/insights/publications/2025/05/childrens-online-privacy-in-2025-the-amended-coppa-rule); [FTC 2017 guidance](https://www.ftc.gov/news-events/news/press-releases/2017/10/ftc-provides-additional-guidance-coppa-voice-recordings). FTC text says the non-enforcement position covers voice as a **replacement for written words**.
- **EU AI Act Art. 50** chatbot disclosure applied from 2 August 2026; the Omnibus delayed high-risk rules, not this duty. Sources conflict on the Art. 50(2) marking date for older systems. — [Goodwin](https://www.goodwinlaw.com/en/insights/publications/2026/08/alerts-technology-dpc-eu-ai-act-transparency-obligations-now-in-force); [Jones Walker](https://www.joneswalker.com/en/insights/blogs/ai-law-blog/yes-august-2-still-matters-the-eu-approved-a-high-risk-ai-delay-but-most-trans.html)
- Azure's score is closeness to native speech and Microsoft asks customers to evaluate it themselves. — [How-to](https://learn.microsoft.com/en-us/azure/ai-services/speech-service/how-to-pronunciation-assessment); [Limitations](https://learn.microsoft.com/en-us/azure/foundry/responsible-ai/speech-service/pronunciation-assessment/characteristics-and-limitations-pronunciation-assessment)
- Children's and non-native speech is recognised less reliably. — [Ngo & Chen](https://www.cambridge.org/core/journals/recall/article/effectiveness-of-automatic-speech-recognition-in-eslefl-pronunciation-a-metaanalysis/A915444CF252B61D14961D2FE733822D); [arXiv 2306.16710](https://arxiv.org/pdf/2306.16710)

### Inferences
- **Do not claim:** "accent score", "native-like %", "perfect pronunciation", "AI teacher", "reduces anxiety", "fluent in X", a CEFR speaking level, or Azure prosody outside en-US. Do not put accuracy percentages for a course without a pilot.
- **May say:** "The recogniser understood these words", "Compare your recording with the model", "Azure's estimate; it can be wrong", "Your recording stays on this device and is deleted when you leave" — the last only for record-compare with no recogniser, after a network check. If a browser recogniser is used, say that audio may go to the browser vendor.
- Before the permission prompt, show: what is recorded, on-device or server, retention, how to skip. Separate consents for (a) local recording, (b) browser/OS recognition, (c) Sparky/Azure. Never infer emotion, identity or health from voice.
- Children: keep record-compare local-only and skip server voice for under-13 (and the local digital-consent age in the EU); Sparky's age gate and consent should be reviewed by counsel. Local-only recording that never leaves the device and is not collected has the simplest posture, but confirm with counsel.
- Voice opt-out must not block course progress.

### Gaps
- COPPA details are from law-firm summaries; the Federal Register text and FTC exceptions were not read in full. GDPR treatment of voice, state biometric laws (e.g. Illinois) and country-specific child-consent ages were not researched.
- EU AI Act education/emotion-recognition provisions not confirmed in this search.
