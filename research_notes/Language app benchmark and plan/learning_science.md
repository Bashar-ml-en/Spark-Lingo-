# Learning Science for App-Based Language Learning (Evidence -> Spark Lingo Features)

Scope: SLA and cognitive-science evidence on what makes app-based language learning produce proficiency, mapped to Spark Lingo's feature set (Tatoeba sentence cards, FSRS, MCQ/word-tile/typing, device TTS, optional ASR). Evidence strength labels used below: **[Strong]** = meta-analysis or large independent benchmark; **[Moderate]** = meta-analysis with heavy bias/heterogeneity warnings, or single peer-reviewed studies; **[Weak/Company]** = company-funded, self-selected samples, forums, or commentary.

Research date: 2026-11-29. Many figures below come from abstracts or search excerpts rather than full texts; this is flagged where it matters.

## 1. Spaced repetition and retrieval practice (effect sizes; FSRS vs SM-2 vs fixed; retention targets)

### Takeaway
Spacing and retrieval practice are the best-supported techniques in this whole brief (meta-analytic effects around g = 0.5-0.7, replicated in L2-specific meta-analysis). Among schedulers, FSRS clearly out-predicts SM-2 and Duolingo's HLR on a ~10k-user Anki benchmark; a desired retention around 0.85-0.90 is a sensible default, with lower values cutting workload.

### Cited Findings
- **[Strong] Distributed practice (Cepeda et al., 2006, Psychological Bulletin 132:354-380):** synthesis of 839 assessments from 317 experiments in 184 articles. — [Cepeda et al. 2006 (USF record)](https://digitalcommons.usf.edu/psy_facpub/1771/); [PDF](https://www.yorku.ca/ncepeda/publications/PRC2006.pdf)
- Later papers cite Cepeda 2006 for the finding that recall was best when the inter-study gap was about 10-20% of the retention interval. Cepeda 2008 notes only about a dozen of the reviewed studies used retention intervals of at least one day. This figure is secondary-cited, not verified against the original. — [Cepeda et al. 2009 reprint](https://home.cs.colorado.edu/~mozer/Research/Selected%20Publications/reprints/Cepedaetal2009.pdf)
- Cepeda et al. (2009) found non-monotonic gap effects: accuracy first rises sharply as the gap grows, then slowly declines. The optimal gap ratio shrinks as the retention interval gets longer. — [Cepeda et al. 2009](https://home.cs.colorado.edu/~mozer/Research/Selected%20Publications/reprints/Cepedaetal2009.pdf)
- **[Strong] L2-specific spacing (Kim & Webb, 2022, Language Learning 72(1):269-319):** 98 effect sizes from 48 experiments (N = 3,411). Spacing had a medium-to-large effect on L2 learning. Short spacing matched long spacing on immediate posttests but was worse on delayed posttests. **Expanding and equal spacing were statistically equivalent.** Moderators: learning target, number of sessions, practice type, retention interval. — [Kim & Webb 2022 (BL record)](https://eld.bl.uk/catalog/100152978253_0x000001)
- **[Strong] Testing effect (Adesope, Trevisan & Sundararajan, 2017, Review of Educational Research 87(3):659-701):** practice tests beat restudying and all other comparison conditions, Hedges' g ≈ 0.70 overall (Rowland 2014 had g = 0.50), and g = 0.67 in classroom settings. Feedback gave a slightly larger effect, but the difference was not significant. In this meta-analysis MCQ practice gave stronger effects than short-answer; Rowland (2014) found the reverse. — [Adesope et al. 2017 PDF](https://education.wsu.edu/documents/2018/01/rethinking-use-tests.pdf/); [Frontiers review of classroom retrieval practice, 2019](https://www.frontiersin.org/articles/10.3389/feduc.2019.00005)
- **[Strong benchmark, community-run] FSRS vs others (open-spaced-repetition srs-benchmark):** about 10k Anki users and ~727M reviews; ~350M reviews evaluated without same-day reviews. Results excluding same-day reviews:
  - FSRS-6: log loss 0.3460, RMSE(bins) 0.0653, AUC 0.7034
  - FSRS-5: log loss 0.3561, RMSE 0.0742, AUC 0.7010
  - FSRS-4.5: log loss 0.3625, RMSE 0.0764, AUC 0.6891
  - HLR (Duolingo's half-life regression): log loss 0.4694, RMSE 0.1275, AUC 0.6369
  - Constant "AVG" baseline: log loss 0.3945 (so HLR does worse than a constant predictor on log loss)

  — [srs-benchmark README](https://github.com/open-spaced-repetition/srs-benchmark)
- **FSRS-6 beat Anki's SM-2 on log loss for 99.6% of users.** It beat FSRS-5 for 88.2% of users, and optimized parameters beat default FSRS-6 for 84.3% of users. Caveat: SM-2 outputs intervals rather than probabilities, so the comparison needed a "not-so-rigorous interval-to-probability converter." The author says no truly fair comparison is possible. On this benchmark HLR's AUC is 0.6333; Duolingo's own paper reported 0.54. — [Expertium benchmark write-up](https://expertium.github.io/Benchmark.html)
- **No fixed-interval schedule is benchmarked.** The nearest baseline is the constant AVG predictor. — [Expertium](https://expertium.github.io/Benchmark.html)
- **Retention targets [Weak/practitioner]:** the FSRS wiki defines optimal retention as the point that minimizes workload per unit of knowledge, found with Brent's method. — [FSRS wiki: The optimal retention](https://github.com/open-spaced-repetition/fsrs4anki/wiki/The-optimal-retention)
- Anki documentation treats 0.90 as a good starting point. Workload rises steeply at high retention because forgetting is exponential. — [RemNote FSRS retention calculator](https://www.remnote.com/fsrs-retention-calculator)
- Anki developers removed the CMRR ("compute minimum recommended retention") feature in favor of a workload-vs-desired-retention graph. One forum post reports that under FSRS-6 the workload-optimal retention is often below 70%. — [Anki forum: About CMRR](https://forums.ankiweb.net/t/about-minimum-recommended-retention-cmrr/54501); [Anki forum: replace CMRR with workload graph](https://forums.ankiweb.net/t/replace-cmrr-with-workload-vs-dr-graph-more/63234/77)

### Inferences
- FSRS is the right scheduler choice, but the evidence is about *predicting recall* on Anki-style flashcards. It does not show that FSRS produces more proficiency than SM-2 in a controlled trial. The practical gain is fewer wasted reviews at a given retention.
- Kim & Webb (2022) found expanding and equal spacing equivalent. So the main lever is spacing at all, with long enough gaps, plus retrieval rather than re-exposure. The exact algorithm matters less.
- Suggested defaults for Spark Lingo:
  - desired retention 0.85-0.90, with a user-facing slider and a workload preview (as Anki now does);
  - per-user parameter optimization once a user has enough reviews (optimized beat default for 84% of users);
  - keep same-day/learning steps short, because the benchmark shows all models degrade with same-day reviews.
- MCQ counts as retrieval practice too (Adesope), so recognition exercises are not useless. They are the weaker form for productive knowledge (see section 4).

### Gaps
- I found no RCT comparing FSRS-scheduled with SM-2-scheduled learners on long-term L2 proficiency outcomes.
- The exact pooled g for Kim & Webb (2022) was not retrieved; the abstract says only "medium-to-large." One secondary source describes it as small-to-medium, citing 37 studies, so the numbers conflict.
- No benchmark covers sentence-level or Duolingo-style exercise data. The srs-benchmark data is Anki flashcards.

## 2. Comprehensible input, extensive reading/listening, i+1, sentence mining vs isolated word lists

### Takeaway
Input-based incidental vocabulary learning is real but slow per encounter. Comprehension depends heavily on lexical coverage (95-98% of running words known). This supports graded sentences and texts at a known-word threshold (an operational "i+1"), but the evidence for Krashen's strong claims (input alone is sufficient) was not substantiated in this search.

### Cited Findings
- **[Strong] Incidental vocabulary meta-analysis (Webb, Uchihara & Yanagisawa, published online Jan 2023, Language Teaching):** 24 studies, 29 effect sizes, N = 2,771. Gains were similar across reading, listening, and reading-while-listening. Viewing produced smaller gains, reported as about 5-7% of target words on immediate posttests (snippet-level figure). — [Webb et al. 2023, Cambridge](https://cambridge.org/core/services/aop-cambridge-core/content/view/S0261444822000507)
- **[Strong] Glossing (Yanagisawa, Webb & Uchihara, 2020, SSLA):** meta-regression of 359 effect sizes from 42 studies (N = 3,802) on how glossing types support vocabulary learning from reading. — [Yanagisawa et al. 2020, SSLA](https://cambridge.org/core/journals/studies-in-second-language-acquisition/article/how-do-different-forms-of-glossing-contribute-to-l2-vocabulary-learning-from-reading/38124150D59DF3039EE1FF5AE88FE922)
- **[Strong-moderate] Lexical coverage (Nation, 2006):**
  - 98% coverage of written text needs about 8,000-9,000 word families; spoken discourse needs about 6,000-7,000.
  - Hu & Nation (2000) found 98-99% of words had to be known for adequate comprehension.
  - Schmitt et al. (2011) found a linear coverage-to-comprehension relationship: about 95% gives "minimally acceptable" understanding, 98% a more precise one.
  - The word-family unit has been criticized as overstating what learners know.

  — [Nation 2006 PDF](https://www.wgtn.ac.nz/__data/assets/pdf_file/0018/1626120/2006-How-large-a-vocab.pdf); [Schmitt et al. 2011](https://www.lextutor.ca/cover/papers/schmitt_etal_2011.pdf); [Replication of Nation 2006 etc., Language Teaching](https://www.cambridge.org/core/journals/language-teaching/article/how-much-vocabulary-is-needed-to-use-english-replication-of-van-zeeland-schmitt-2012-nation-2006-and-cobb-2007/1D217A56A2E0056E67802A6A8360FDDE)
- **[Moderate] "Involvement Load Hypothesis Plus" (SSLA, 2021):** extends the idea that task-induced need, search, and evaluation drive word retention. — [ILH Plus, SSLA](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/5C5984B326F37FBF3A3DDA3C0EB2996C/S0272263121000577a.pdf/involvement_load_hypothesis_plus.pdf)
- Krashen has publicly critiqued Duolingo's efficacy evidence, including the skewed gains in Vesselinov & Grego (see section 6). — [Krashen, "Does Duolingo trump..."](https://www.scribd.com/doc/311656246/krashen-does-duolingo-trump-pdf); [Krashen, research on Duolingo](https://mail.sdkrashen.com/content/articles/research_on_duolingo.pdf)

### Inferences
- Coverage gives a concrete "i+1" rule for Tatoeba sentence selection. Prefer sentences where every word but one (the target) is known or high-frequency. Comprehension work gets harder with each extra unknown word.
- Reading-while-listening was as effective as reading in the meta-analysis. Pairing every sentence card with TTS audio, ideally with highlighting, is cheap and evidence-consistent. It also builds the listening skill that Duolingo learners lag in (section 6).
- Glossing evidence supports tap-to-gloss on words inside sentences, rather than leaving sentences opaque.
- Incidental gains per encounter are small. So input (graded readers, listening) and deliberate SRS work complement each other. A "sentence mining" loop (read or listen in context, then add an unknown word or sentence to FSRS) combines the two best-supported routes.

### Gaps
- I did not retrieve a meta-analysis directly comparing words learned in sentence context with isolated word lists. Pre-existing literature suggests list learning is efficient for form-meaning links while context aids use, but this was not sourced here.
- No direct evidence was found on graded readers or extensive-reading meta-analyses (e.g., Jeon & Day 2016). Not searched within budget.
- I found no empirical validation of "i+1" as a measurable construct. It is best treated as a design heuristic operationalized via coverage.

## 3. Output and interaction: speaking practice, ASR pronunciation feedback, corrective feedback, AI conversation partners

### Takeaway
There is moderate meta-analytic support for dialogue systems and chatbots for speaking (g ≈ 0.5-0.65 in the more rigorous analyses) and for ASR-based pronunciation training (g ≈ 0.69). The benefit depends on explicit feedback and on segmental targets. Corrective feedback that pushes the learner to self-correct ("prompts") beats simply giving the answer ("recasts"). LLM-era evidence is young, and the field is noisy.

### Cited Findings
- **[Strong-moderate] ASR for pronunciation (Ngo & Chen, 2024, ReCALL):** 15 studies, 38 effect sizes (2008-2021), overall g = 0.69. Moderators:
  - explicit ASR feedback is largely effective; indirect feedback is less so;
  - large effect on segmentals (individual sounds), small effect on suprasegmentals (stress, intonation);
  - medium-to-long treatment durations work better;
  - practicing with peers gives a large effect, practicing alone a small one.

  — [Ngo & Chen 2024, ReCALL](https://www.cambridge.org/core/journals/recall/article/effectiveness-of-automatic-speech-recognition-in-eslefl-pronunciation-a-metaanalysis/A915444CF252B61D14961D2FE733822D)
- **[Moderate] CAPT broadly (Almusharraf et al., 2024, Journal of Computer Assisted Learning):** 31 studies, 42 effect sizes, medium overall effect; classroom use showed a large effect. — [CAPT meta-analysis record](https://bvbvf1.bib-bvb.de/vufind/PrimoRecord/cdi_proquest_journals_3082509477)
- **[Strong-moderate] Dialogue-based CALL for speaking (Hou & Min, 2025, ReCALL; three-level meta-analysis):** 16 studies, 89 effect sizes, g = 0.61. Moderators: system type, meaning constraints, modality. — [Hou & Min 2025, ReCALL PDF](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/31847710516602398819C5E594038E7B/S0958344025100268a.pdf/dialogue-based-computer-assisted-language-learning-systems-for-second-language-speaking-development-a-three-level-meta-analysis.pdf)
- **[Moderate] Chatbot-assisted language learning (Zhang et al., 2023, Education and Information Technologies):** 18 studies, g = 0.527. This predates LLMs. — [CityU record](https://scholars.cityu.edu.hk/en/publications/effect-ofchatbotassisted-language-learning-ametaanalysis/)
- **[Moderate, conference abstract] LLM-era chatbots (Wang et al., 2026, EUROCALL, "Hype or hope?"):** technology generation was not a significant moderator, though LLM chatbots had the largest estimate (g = 0.64). Delayed posttests showed g = 0.92 and immediate posttests g = 0.58. — [UCLouvain record](https://research.dial.uclouvain.be/entities/publication/29791a54-111b-40eb-bacb-346494980619); [New Conversations, New Evidence](https://research.dial.uclouvain.be/handle/2078.5/248944)
- **[Weak-moderate] Larger estimates:**
  - chatbot speaking interventions, g = 1.035 from 17 studies (Kansizoglu & Kayhan);
  - AI-assisted L2 learning, d = 1.167 from 15 studies (IRAL, 2025);
  - generative AI, 51 studies and 175 effect sizes (Saarela et al., 2026), concluding GenAI "can meaningfully support" proficiency and calling for longitudinal work.

  Small samples and large effects suggest inflation. — [Kansizoglu & Kayhan (DergiPark)](https://dergipark.org.tr/en/download/article-file/5297158); [IRAL 2025](https://www.degruyterbrill.com/document/doi/10.1515/iral-2024-0213/pdf); [Springer Nature community summary of 51 studies](https://communities.springernature.com/posts/can-generative-ai-really-improve-language-learning-what-51-studies-tell-us)
- **[Strong] Oral corrective feedback:**
  - Lyster & Saito (2010, SSLA): 15 classroom studies (N = 827). Recasts had a medium effect, prompts a large one. The prompt advantage was largest on free constructed-response measures, and younger learners benefited more.
  - Li (2010, Language Learning 60:309-365): lab and classroom studies, medium overall effect for feedback.

  — [Lyster & Saito 2010, SSLA](https://resolve.cambridge.org/core/journals/studies-in-second-language-acquisition/article/oral-feedback-in-classroom-sla/4999EE1C8379B2BF026B148EAF373CA1); [Lyster, Saito & Sato 2013 review](https://www.cambridge.org/core/journals/language-teaching/article/abs/oral-corrective-feedback-in-second-language-classrooms/B33FC71C12A1317DCA0CE704B7B0BC00)
- **[Moderate] MALL for speaking (Li, 2024, Language Learning & Technology):** 18 studies, 20 effect sizes, N = 932, significantly large overall effect. — [ScholarSpace](https://scholarspace.manoa.hawaii.edu/server/api/core/bitstreams/013acf84-1908-45ba-ab38-a2ebcb4309c7/content)

### Inferences
- **ASR feature design.** Give explicit, segment-level feedback (which sound or word was off), not just a pass/fail score. Don't promise intonation or stress coaching, where the effect is small. Device speech recognition is built for transcription, not scoring pronunciation, so it supports only coarse "was it intelligible" feedback.
- **Typing and speaking errors.** Use prompt-style feedback first: highlight the error location and let the learner retry before revealing the answer. This beats showing the correct answer immediately (recast-like).
- **AI conversation partner.** Evidence supports it as a moderate-effect add-on, preferably with constrained, meaning-focused tasks tied to the learner's SRS vocabulary. The field's effect sizes are inflated by short, small, often non-randomized studies, so it should not be marketed as a fluency guarantee.

### Gaps
- I found no large independent RCT of LLM tutors measured with a standardized speaking test. Most studies are short-term and EFL university samples.
- Li (2010) recast-vs-prompt subgroup values were not retrieved.
- I found no evidence on browser or OS speech-recognition accuracy for non-native speech in the 15 target languages.

## 4. Productive vs receptive exercises, desirable difficulties, interleaving, testing effect

### Takeaway
Retrieval format should match the target skill. Recognition (MCQ) is efficient and still a testing-effect activity. Productive recall (L1 -> L2 typing or speaking) gives the largest gains, especially for productive use and spelling. Interleaving helps when categories are confusable, but the evidence for word learning is ambiguous or even negative.

### Cited Findings
- Laufer & Goldstein's knowledge-mode hierarchy, hardest to easiest: active recall > passive recall > active recognition > passive recognition. — [Mochizuki paper summarizing Laufer & Goldstein](https://reitaku.repo.nii.ac.jp/record/346/files/%E3%83%AC%E3%83%B4%E3%83%A5%E3%83%BC%E2%84%961%EF%BC%98%20%20MOCHIZUKI%2C%20Masamichi.pdf)
- **[Moderate] Nakata (2016, IRAL):** recall formats beat recognition for productive knowledge of orthography. A later Nakata-group paper reports that receptive recall yields more words per minute, while productive recall (L1 cue -> L2 target) gives the best overall gains, especially on productive tests. — [Nakata 2016, IRAL](https://www.degruyterbrill.com/document/doi/10.1515/iral-2015-0022/html?lang=en); [Nakata, within-session repeated retrieval, SSLA](https://www.cambridge.org/core/journals/studies-in-second-language-acquisition/article/does-repeated-practice-make-perfect-the-effects-of-withinsession-repeated-retrieval-on-second-language-vocabulary-learning/F14BA8A576CD2563D14CEA46E35D842E)
- Webb found receptive vocabulary size exceeded productive size in all three frequency bands studied. — [Webb, SSLA](https://cambridge.org/core/journals/studies-in-second-language-acquisition/article/receptive-and-productive-vocabulary-sizes-of-l2-learners/603A8FD24DBAA2874163DD36D8BAACA3)
- **[Strong] Testing effect:** g ≈ 0.70 (Adesope 2017). The MCQ vs short-answer evidence is mixed across meta-analyses (see section 1). — [Adesope 2017](https://education.wsu.edu/documents/2018/01/rethinking-use-tests.pdf/)
- **[Strong] Interleaving (Brunmair & Richter, 2019, Psychological Bulletin 145(11):1029-1052):** 59 studies, 238 effect sizes, g = 0.42 overall; math g = 0.34. Effects were nonsignificant or ambiguous for expository texts and **words**; a preprint reported g = -0.39 for word-based studies. Effects were larger when categories were similar to each other and items within a category were dissimilar. — [PubMed](https://pubmed.ncbi.nlm.nih.gov/31556629/); [Preprint](https://www.psychologie.uni-wuerzburg.de/fileadmin/06020400/2019/Brunmair_Richter_in_press__2019_META-ANALYSIS_OF_INTERLEAVED_LEARNING.pdf)
- Kim & Webb (2022): short spacing is fine immediately but worse at delay. This is the classic desirable-difficulty pattern, where conditions that feel harder or slower in practice produce better long-term retention. — [BL record](https://eld.bl.uk/catalog/100152978253_0x000001)

### Inferences
- Exercise ladder per sentence card: listen/read with gloss (exposure) -> MCQ meaning (recognition) -> word tiles (scaffolded construction) -> typed or spoken L1 -> L2 production (productive recall).
- FSRS grading should weight productive success more heavily. Alternatively, track receptive and productive as separate "cards" or facets, since knowing a word receptively does not imply productive knowledge.
- Word tiles sit between recognition and recall. They are useful as a scaffold, but cards should graduate to typing or speaking. Otherwise users plateau at recognition, a common criticism of tile-heavy apps (inference, not sourced).
- Interleave *confusable grammar contrasts* (e.g., ser/estar, aspect pairs), where similarity-between-categories favors interleaving. Do not assume interleaving word lists helps.
- Avoid repeated within-session re-testing beyond what is needed. Spacing across days matters more (Nakata SSLA paper title; Kim & Webb).

### Gaps
- No meta-analysis specifically on word-tile or sentence-construction exercises was found.
- Full Nakata 2016 conditions under which recognition wins were not retrieved.

## 5. Frequency-based vocabulary and chunk/formulaic language

### Takeaway
Frequency drives coverage. Even 98% text coverage needs thousands of word families, so a top-1000-3000 core is necessary but nowhere near sufficient for unassisted reading. Formulaic-language evidence was not retrieved within budget.

### Cited Findings
- 98% coverage needs 8,000-9,000 word families for written text and 6,000-7,000 for spoken text (Nation 2006). — [Nation 2006](https://www.wgtn.ac.nz/__data/assets/pdf_file/0018/1626120/2006-How-large-a-vocab.pdf)
- About 95% coverage gives minimally acceptable comprehension, with a linear relationship (Schmitt et al. 2011). — [Schmitt et al. 2011](https://www.lextutor.ca/cover/papers/schmitt_etal_2011.pdf)
- Replications of Nation (2006), van Zeeland & Schmitt (2012), and Cobb (2007) revisit how much vocabulary is needed. — [Language Teaching replication](https://www.cambridge.org/core/journals/language-teaching/article/how-much-vocabulary-is-needed-to-use-english-replication-of-van-zeeland-schmitt-2012-nation-2006-and-cobb-2007/1D217A56A2E0056E67802A6A8360FDDE)
- Laufer & Cobb (2019) is relevant to frequency-based learning. — [Laufer & Cobb 2019](https://www.lextutor.ca/cv/laufer_cobb_2019.pdf)

### Inferences
- Order the Tatoeba sentence deck by the frequency rank of its hardest word: a frequency-ordered "i+1" deck. Show users a coverage estimate, for example "you know words covering ~X% of typical text."
- Present words through whole sentences from Tatoeba. This exposes learners to collocations and chunks for free, which is a plausible advantage over isolated word lists (inference; formulaic evidence not sourced here).
- Don't claim "learn 1000 words = conversational." The coverage literature does not support it.

### Gaps
- Coverage figures for top-1000/2000/3000 bands in specific languages were not retrieved. Nation's figures are for English word families.
- No meta-analysis on formulaic-sequence or chunk learning (e.g., Boers and colleagues) was retrieved. This needs follow-up.

## 6. Measured outcomes of popular apps (Duolingo, Babbel, Busuu) and MALL meta-analyses

### Takeaway
App efficacy evidence is mostly company-authored or commissioned, with self-selected completers and no control groups. Independent MALL meta-analyses show moderate-to-large effects but warn of high risk of bias, publication bias, and extreme heterogeneity. Duolingo's own data suggests receptive skills (especially listening) lag, and persistence is a major problem.

### Cited Findings
- **[Weak/Company] Vesselinov & Grego (2012), Duolingo-funded:** an estimated 26-49 hours (mean 34) of Duolingo covered the material of a first college semester of Spanish. Only 90 of 156 volunteers completed; 25% did ≤8 hours. Mean gain was 8.1 points/hour but the median was 3.9, a skewed distribution (Krashen critique). — [TechCrunch 2013](https://techcrunch.com/2013/01/17/study-learning-spanish-with-duolingo-can-be-more-effective-than-college-classes-or-rosetta-stone/amp); [Krashen critique](https://www.scribd.com/doc/311656246/krashen-does-duolingo-trump-pdf)
- **[Moderate, independent] Loewen et al. (2019, ReCALL), Duolingo case study:** notes limited independent research and reports issues with user persistence. Vesselinov & Grego themselves cautioned the finding could not be generalized to other languages. — [Loewen et al. 2019, ReCALL](https://cambridge.org/core/services/aop-cambridge-core/content/view/A4D7C8F71782A37D258C19F357DDBCBE/S0958344019000065a.pdf/mobileassisted_language_learning_a_duolingo_case_study.pdf)
- **[Weak-moderate/Company-authored, peer-reviewed] Jiang et al. (2021, Foreign Language Annals):**
  - adult learners who completed beginning Spanish or French courses averaged Intermediate Low (ACTFL) in reading and Novice High in listening;
  - Duolingo's PR framed this as comparable to four university semesters for reading and listening.

  — [Duolingo blog: efficacy results](https://blog.duolingo.com/results-duolingo-efficacy-studies); [NAU record](https://experts.nau.edu/en/publications/evaluating-the-reading-and-listening-outcomes-of-beginning-level-/)
- **[Weak-moderate/Company-authored] English courses (Jiang, Peters, Plonsky & Pajak, 2024, CALICO Journal):**
  - 245 learners who completed Basic content (to CEFR A2), tested with STAMP 4S (ACTFL-aligned);
  - they averaged Intermediate High in reading and listening;
  - a Japanese-L1 English-course study (n = 81, WorldCALL 2023) found similar results.

  — [CALICO](https://journal.equinoxpub.com/Calico/article/view/26704); [WorldCALL 2023 paper](https://papers.iafor.org/wp-content/uploads/papers/worldcall2023/WorldCALL2023_73369.pdf); [Avant-hosted PDF](https://cdnprodwpv2.avantassessment.com/wp-content/uploads/Duolingo-English-Courses-in-Developing-Proficiency.pdf)
- **Duolingo receptive/productive study (Avant-hosted, Duolingo-authored)** — [PDF](https://rebrand.avantassessment.com/wp-content/uploads/The-effectiveness-of-Duolingo-in-developing-receptive-and-productive-language-knowledge-and-proficiency.pdf). A Duolingo speaking whitepaper also exists. — [Scribd](https://www.scribd.com/document/629439838/Duolingo-Speaking-Whitepaper)
- **[Weak/Company] Babbel (2016, commissioned):** novices needed ~15 hours over two months to cover one college semester of Spanish; others ~21 hours; sample average ~19 hours. — [Babbel press release 2016](https://www.babbel.com/press/en-ca/releases/2016-09-29-Efficacy_Study.html)
- **[Weak/Company] Busuu:** claims 22 hours of Busuu Premium equals one college semester. — [Busuu research page](https://www.busuu.com/en/research/university-study)
- **[Moderate] MALL meta-analyses:**
  - Burston & Giannakou (2021, ReCALL): 1994-2019, 3,436 screened, 1,144 experimental MALL studies. Both between- and within-group designs gave similarly large effects, with publication bias and heterogeneity "frequently approaching 100%." Exact pooled g not retrieved. — [ReCALL PDF](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/4FE89DA5D55A233B4E34650E96FADB9D/S0958344021000240a.pdf/mall-language-learning-outcomes-a-comprehensive-meta-analysis-1994-2019.pdf)
  - Mihaylova et al. (2022): dedicated L2 apps only, 23 effect sizes, g = 0.88 vs traditional instruction, with **high risk of bias and low quality of evidence across all included studies**. — [PMC9479751](https://pmc.ncbi.nlm.nih.gov/articles/PMC9479751)
  - Cho et al. (2018, Education Sciences): random-effects mean effect 0.51 (SE 0.10). — [MDPI](https://www.mdpi.com/2227-7102/8/3/105)

### Inferences
- An honest reading: apps can move absolute beginners to around A2 or Intermediate-level *receptive* skills among people who finish. Speaking and listening outcomes are weaker, and most users don't finish.
- Spark Lingo's differentiators should target known gaps: listening (TTS-first cards, dictation), productive recall, and retention or persistence without manipulative mechanics.
- "X hours = 1 semester" claims all come from company-funded completer samples and should not be replicated in marketing without an independent study.

### Gaps
- No independent RCT of Duolingo or Babbel against a control was found.
- Burston & Giannakou's pooled effect size was not retrieved.
- Babbel's later studies (e.g., 2019-2023 with university partners) were not searched.

## 7. Motivation: self-determination theory, gamification effects (positive and negative)

### Takeaway
Gamification has a small-to-medium positive effect on learning outcomes in meta-analysis, but the evidence is underpowered and unchecked for publication bias. Streaks demonstrably drive return behavior via loss aversion, and broken streaks predict quitting. Rigorous SDT or overjustification evidence specific to language apps was not found.

### Cited Findings
- **[Moderate] Sailer & Homner (2020, Educational Psychology Review 32:77-112):**
  - cognitive outcomes g = 0.49 (95% CI 0.30-0.69), stable in high-rigor subsplits;
  - one summary reports an overall r = .31;
  - game fiction and social interaction moderated behavioral outcomes;
  - no publication-bias evaluation; likely underpowered.

  — [Springer](https://link.springer.com/article/10.1007/s10648-019-09498-w); [Augsburg OPUS PDF](https://opus.bibliothek.uni-augsburg.de/opus4/files/109056/109056.pdf)
- **[Moderate] Silverman et al. (2023, Journal of Consumer Research), streaks in general:** users who know they can repair a streak are less motivated to keep it, and users who break streaks are more likely to stop using the platform entirely (per a secondary summary). — [The Decision Lab: Streak Creep](https://thedecisionlab.com/insights/consumer-insights/streak-creep-the-perils-of-too-much-gamification); [INSEAD Knowledge](https://knowledge.insead.edu/marketing/consumer-streaks-are-motivating-key-keeping-them-alive)
- **[Weak/Company] Duolingo:**
  - the company says streaks exploit "loss aversion";
  - learners reaching a 7-day streak are 3.6x more likely to complete their course (correlational and self-selected);
  - Streak Freezes and weekend amulets reportedly raised week-later return by 4%.

  — [Duolingo blog: streak habit](https://blog.duolingo.com/how-duolingo-streak-builds-habit)
- **[Weak] Commentary:** argues SDT predicts external rewards can crowd out intrinsic motivation, and that this is contested in language learning. Uncited. — [DEV Community post](https://dev.to/pocket_linguist/why-duolingos-gamification-works-and-when-it-doesnt-1d4)

### Inferences
- Streaks are an engagement tool, not a learning one. Duolingo's 3.6x figure is likely selection (motivated people make streaks).
- Design for SDT's three needs (autonomy, competence, relatedness) via:
  - choice of topics and decks (autonomy);
  - visible, honest mastery signals such as known-word coverage, retention rate, or can-do progress (competence);
  - optional social features, which moderated outcomes in Sailer & Homner (relatedness).
- Streak design that avoids anxiety: generous freezes, "weekly goal" framing instead of daily, no punitive loss messaging, and a gentle restart path. Broken streaks predict churn, so the post-break experience matters more than the streak itself.
- Don't reward XP for volume of easy items. That incentivizes farming recognition exercises and works against desirable difficulty (inference).

### Gaps
- I found no peer-reviewed study of Duolingo streak anxiety or overjustification in language apps. This is a genuine evidence gap, not just a search miss.
- I found no SDT-based RCT for language apps.

## 8. Measuring proficiency honestly in-app (CEFR can-do, placement, avoiding overclaiming)

### Takeaway
Can-do self-assessment correlates well with test results at the group level in some large studies, but poorly in others. Lower-proficiency learners systematically overestimate themselves. In-app level claims should be framed as "course content aligned to" CEFR, backed by objective task performance, with any proficiency claim reserved for externally validated tests.

### Cited Findings
- A 2022 Language Teaching review found self-assessment accuracy varies substantially across studies. Lower-proficiency and less-experienced learners tend to overestimate. — [Self-assessment in second language learning, Language Teaching 2022](https://www.cambridge.org:443/core/services/aop-cambridge-core/content/view/00D73BD54F6227D484297EEAB8F51BC0/S0261444822000489a.pdf/selfassessment_in_second_language_learning.pdf)
- Alderson (DIALANG-related work, N = 645, 11 countries) reported high rank-order correlations between CEFR test levels and self-assessment (writing .84, reading .91, listening .87). Other DIALANG work found very low correlations, and CEFR-J studies were contradictory. — [USI PDF](https://ssl.lu.usi.ch/entityws/Allegati/pdf_pub4966.pdf); [JALT Journal 2014](https://jalt-publications.org/sites/default/files/pdf-article/jj2014a-art4.pdf)
- A Michigan State thesis found ACTFL can-do self-assessments tracked most Chinese learners' progress over an academic year. — [MSU thesis](https://d.lib.msu.edu/etd/16344/FULL_TEXT/view)
- Duolingo's efficacy work used an external ACTFL-aligned test (STAMP 4S, by Avant) rather than in-app metrics. — [CALICO 2024](https://journal.equinoxpub.com/Calico/article/view/26704)

### Inferences
- Three-tier honest measurement:
  1. **Objective in-app signals:** FSRS retention and stability, known-word count and estimated text coverage, accuracy on productive (typed or spoken) items, and listening dictation accuracy.
  2. **Can-do self-assessment:** calibrated against task performance and shown side-by-side. Flag likely overestimation at low levels.
  3. **External validation:** optional links to validated tests (e.g., DIALANG-style or commercial ACTFL/CEFR tests) for any "you are B1" claim.
- Wording: say "You've completed content aligned to CEFR A2 can-do goals," never "You are A2." Avoid "X hours = a semester" claims unless backed by an independent study.
- Placement: an adaptive frequency-band vocabulary test plus a short listening item is defensible for *starting point* placement. It is not a proficiency certification.

### Gaps
- No validated, open, multi-language CEFR placement instrument was identified in this search.
- I found no study validating app-internal metrics (e.g., XP or crowns) against external proficiency tests. Duolingo's own work used external tests instead, which implies internal metrics alone were not deemed sufficient.
