# Engine learning methods: evidence, app behaviour, honest measurement, what not to build

Scope: six engine elements plus interleaving, pretesting and session dose, for the Flutter rebuild. FSRS is covered elsewhere and skipped here.

Research date: 2026-12-07.

How to read the sources:
- **Retrieved 2026-12-07 (search abstract)** means the figure came from a search-result abstract or snippet during this run. No full text was fetched, so verify before quoting publicly.
- **Re-used, not re-fetched** means the citation was verified in `research_notes/Spark Lingo world class plan/learning_methods.md` (2026-12-05) or in the 2026-11 notes, and was not opened again in this run.

Labels are assigned by how far the evidence has to travel to reach this app (population, modality, language), not inherited from the earlier report:
- **Evidence-backed**: meta-analytic support in a close population.
- **Bet to measure**: plausible mechanism, but the evidence does not transfer directly.

Measurement rules applied to every number below. Each number shown to the learner has:
- a numerator, a denominator and a time window;
- a minimum sample size before it is shown at all;
- one line saying what it does not mean.

Two kinds of attempt never count toward accuracy:
- first-exposure multiple choice;
- guess-first pre-questions.

---

## 1. Recall-first cards (productive retrieval before reveal)

### Takeaway
**Evidence-backed** for the principle: retrieval beats restudy, and productive retrieval produces productive knowledge.

**Bet to measure** for the format: typing, saying and tile-building have no head-to-head L2 evidence found.

### Cited Findings
- **Testing effect.** Testing beats restudy at g = 0.50, rising to about 0.69 at retention intervals of more than a day (Rowland 2014). Practice testing beats restudy at g ≈ 0.70 (Adesope et al. 2017). These are general learning, not L2-specific. Re-used, not re-fetched. — [Rowland 2014, PubMed](https://pubmed.ncbi.nlm.nih.gov/25150680/); [Adesope et al. 2017 PDF](https://education.wsu.edu/documents/2018/01/rethinking-use-tests.pdf/)
- **Classroom quizzing** improves learning by about half a standard deviation, per a 2024 policy review citing a classroom meta-analysis. Retrieved 2026-12-07, search abstract. — [PMC10950551](https://pmc.ncbi.nlm.nih.gov/articles/PMC10950551)
- **Productive vs receptive retrieval (L2).** Yanagisawa (2016), with 18 Japanese undergraduates, compared receptive retrieval, productive retrieval and a control:
  - productive retrieval was significantly more effective on the productive test;
  - receptive retrieval matched it on receptive tests.

  This is a small study. Retrieved 2026-12-07, search abstract. — [KATE Journal 30](https://www.jstage.jst.go.jp/article/katejournal/30/0/30_11/_article)
- **Productive flashcards defined.** Nakata & Webb (2016) describe productive-direction flashcards as seeing the meaning, then trying to recall the L2 form. Retrieved 2026-12-07, search abstract. — [CIR record](https://cir.nii.ac.jp/crid/1390001206045723520?lang=en)
- **Repeated retrieval within a session.** Nakata (SSLA) studied repeated retrieval of L2 vocabulary within a single session. Re-used, not re-fetched. — [Cambridge](https://www.cambridge.org/core/journals/studies-in-second-language-acquisition/article/does-repeated-practice-make-perfect-the-effects-of-withinsession-repeated-retrieval-on-second-language-vocabulary-learning/F14BA8A576CD2563D14CEA46E35D842E)
- **Word-card synthesis (Lei & Reynolds 2022).**
  - Most word-card studies measured receptive, not productive, knowledge.
  - The authors recommend some massed learning at first, then spaced retrieval.

  Retrieved 2026-12-07, search abstract. — [Frontiers in Psychology 2022, PMC9485613](https://pmc.ncbi.nlm.nih.gov/articles/PMC9485613)
- **Spaced retrieval needs enough prior successful retrievals.** It helps only once learners have had enough earlier repetitions to retrieve the item successfully. This supports a short massed or receptive first exposure. Retrieved 2026-12-07, search abstract. — [NSF PAR 10620812](https://par.nsf.gov/servlets/purl/10620812)
- **Kang (2016), "Spaced Repetition Promotes Efficient and Effective Learning"** (Policy Insights from the Behavioral and Brain Sciences 3(1):12–19, DOI 10.1177/2372732215624708).
  - Massed practice can win on an immediate test, while spaced practice wins on a delayed test.
  - It is a policy review, not a meta-analysis.

  Retrieved 2026-12-07 from an unofficial Scribd copy; the DOI was checked via Altmetric. — [Scribd copy](https://www.scribd.com/document/526506992/Kang-Spaced-Repetition); [Altmetric](https://www.altmetric.com/details.php?citation_id=5731798)
- **Flashcards were the most effective** of four intentional vocabulary activities (Webb et al. 2020), per a search snippet. Re-used, not re-fetched. — [Cambridge record](https://www.cambridge.org/core/product/4D03D1F5169B719D90F14BBE474015F5)
- **Screen reading.** Paper beat digital reading for L2 vocabulary at g = −0.21 (21 studies). Re-used, not re-fetched. — [Springer 2024](https://link.springer.com/content/pdf/10.1007/s10639-023-11969-1.pdf)

### Inferences

#### (a) What the app does
- **First exposure:** the learner hears and sees the word or sentence with its meaning, then answers one receptive multiple-choice item. This builds the "enough prior retrievals" floor.
- **Every later encounter:** the cue is in the learner's language (or is audio), and the learner produces the target form before any reveal. Tiers by difficulty:
  1. tile-build (ordering given words);
  2. typed answer;
  3. spoken answer, with a word-level check only (see section 6).
- **Reveal:** after the attempt, show the Tatoeba sentence with audio.
- **Promotion:** after two successful tile-builds, the card moves up to typing. This is a design bet.

#### (c) Honest numbers
- **"Recall accuracy, last 7 days"**
  - Formula: productive attempts correct on the first try ÷ all productive attempts, over the last 7 days.
  - Shown only when there are at least 20 attempts.
  - Excludes multiple choice and guess-first.
  - Format is shown separately (tiles / typed / spoken), because tiles are easier.
  - Not a fluency or CEFR measure.
- **"Words you can produce"**
  - Count of items with at least one unaided typed or spoken success more than 1 day after the first exposure, and with no lapse since.
  - Caption: "produced from memory at least once after a day".

#### (d) Do not build
- Multiple choice as the main review format after first exposure. Receptive retrieval does not build productive knowledge, per Yanagisawa 2016.
- A "words learned" number that counts any card merely seen.
- Tile-building as a terminal format. Tiles narrow retrieval to recognition of order; this is an inference.

### Gaps
- No 2023–2026 L2-specific meta-analysis of retrieval practice was found, in this run or on 2026-12-05.
- No study comparing typing, saying and tile-building as L2 retrieval formats was found. The search returned nothing; the **format ladder is a bet**.
- Nakata's 2024 *Second Language* review (J-SLA symposium) was located but not read. — [J-STAGE](https://www.jstage.jst.go.jp/article/secondlanguage/24/0/24_102/_article/-char/en)

---

## 2. Prompt-before-reveal corrective feedback (locate error, one retry, then reveal + short why)

### Takeaway
**Evidence-backed** mechanism: corrective feedback works, and prompts beat recasts for self-correction.

**Bet to measure** for the app form: typed, automated, a single retry, with feedback timing still open. Lyster & Saito is oral classroom feedback. Computer-mediated written CF shows large but very heterogeneous effects.

### Cited Findings
- **Li (2010)** meta-analysis, *Language Learning* 60(2):309–365, DOI 10.1111/j.1467-9922.2010.00561.x. The abstract reports:
  - a **medium overall effect** of corrective feedback, **maintained over time**;
  - implicit feedback **better maintained** than explicit feedback;
  - lab studies showing larger effects than classroom studies;
  - foreign-language settings larger than second-language settings.

  No numeric effect size was confirmed this run. Retrieved 2026-12-07, abstract via a repository record. — [Auckland ResearchSpace](https://researchspace.auckland.ac.nz/handle/2292/24985?show=full)
- **Lyster & Saito (2010).** Classroom oral CF meta-analysis of 15 studies. **Prompts** (elicitation, metalinguistic clues) outperformed recasts. Re-used, not re-fetched. — [Cambridge](https://resolve.cambridge.org/core/journals/studies-in-second-language-acquisition/article/oral-feedback-in-classroom-sla/4999EE1C8379B2BF026B148EAF373CA1)
- **Do not confuse posttest timing with feedback timing.** Earlier classroom meta-analyses report d = 0.57 on immediate and d = 0.76 on delayed *posttests*. Mackey & Goo report 0.71 immediate and 1.09 delayed *posttests*. These describe when learning was tested, not when feedback was given. Retrieved 2026-12-07, search abstract. — [McGill eScholarship](https://escholarship.mcgill.ca/downloads/6w924g64b)
- **Computer-mediated written CF.** A meta-analysis of 14 L2 writing studies (N = 1,220) found d = 1.21:
  - medium for automated writing evaluation tools;
  - large for other technologies.

  Retrieved 2026-12-07, search abstract. — [J. Educational Computing Research, 2022](https://journals.sagepub.com/doi/abs/10.1177/07356331211064066)
- **Park (2025).** Computer-mediated feedback in L2 writing (studies 2021–2024): g = 1.602, highly heterogeneous. Moderators included **feedback timing**, source, proficiency and task. The direction of the timing effect was not retrieved. Retrieved 2026-12-07, search abstract. — [IDEAS/RePEc](https://ideas.repec.org/a/asi/ijells/v14y2025i1p17-30id5328.html)
- **Feedback timing.** A 2023 systematic review found few studies directly comparing immediate and delayed CF, and those showed no clear difference. Retrieved 2026-12-07, search abstract. — [Frontiers in Psychology 2023](https://www.frontiersin.org/articles/10.3389/fpsyg.2023.1026174)
- **Timing primary study.** A video-based CMC study compared immediate and delayed explicit CF for Spanish learners. Results were not retrieved. — [UOC open access](https://openaccess.uoc.edu/bitstream/10609/146841/1/The%20relative%20effectiveness%20of%20immediate%20and%20delayed%20corrective%20feedback%20in%20video-based%20computer-mediated%20communication.docx.pdf)
- **Hints, not answers.** An unrestricted GPT-4 tutor raised practice scores but lowered later unaided exam scores. A hint-only version largely avoided the harm. This is maths, not L2. Re-used, from memory, not fetched. — [Bastani et al., PNAS 2025](https://www.pnas.org/doi/10.1073/pnas.2422633122)

### Inferences

#### (a) What the app does
On a wrong typed or tile answer:
1. **Locate.** Mark the first wrong token with a character-level diff. Show no answer yet.
2. **One retry.** The learner tries again.
3. **Reveal.** If the retry is still wrong, show the full Tatoeba answer plus a short "why" from a curated, human-written note per pattern (agreement, particle, word order). If no note exists, show none.

The hint ladder is available only on request: first letter, then the key word, then the full answer. Any hint marks the attempt "helped".

Timing stays immediate within the card, because that is the only way a self-correction prompt works in a drill. Whether a delayed summary card at session end adds anything is a bet to A/B.

#### (c) Honest numbers
- **"Fixed on retry"**
  - Formula: retries correct ÷ first attempts wrong, last 30 days.
  - Shown only when there are at least 10 first-attempt errors.
  - Means "you corrected yourself when shown where the error was"; it is not accuracy.
- **FSRS grading**
  - A first-try success counts as a pass.
  - A success only after a retry or a hint counts as **Again or Hard** (pick one and document it), never as Good.
  - This keeps the retention statistic honest.

#### (d) Do not build
- Instant full-answer reveal on every error, which is a recast-only design.
- Unlimited retries until correct, then graded as correct.
- Auto-generated grammar "why" text shown as authoritative. Notes must be human-written or absent.
- "Score: 87%" per lesson.

### Gaps
- Li (2010) and Park (2025) numeric moderator results, including the direction of the timing effect, were not retrieved.
- No study of the specific "locate, one retry, reveal" ladder in drill-type L2 apps was found.
- No newer (2023–2026) meta-analysis of oral or computer-mediated CF for drills, as opposed to writing, was found.

---

## 3. Forgiving weekly rhythm instead of a fragile daily streak

### Takeaway
- **Evidence-informed:** avoid loss framing and pressure UI. Loss aversion is robust, and regulators name time pressure as harmful choice architecture.
- **Evidence-backed:** occasional misses do not break habit formation (Lally 2010).
- **Bet to measure:** that a weekly rhythm beats a daily streak for retention. There is no L2 or app trial; the evidence is health-habit research plus company data.

### Cited Findings
- **Lally et al. (2010), *European Journal of Social Psychology*.** 96 participants performed a self-chosen daily health behaviour for 84 days.
  - Time to peak automaticity averaged **66 days**, ranging from 18 to a predicted 254 days.
  - "Missing one opportunity… did not materially affect" habit formation.
  - Repeated omissions had a cumulative negative effect.
  - The UCL summary calls the 66 days an average; the paper itself is often quoted as a median. Check before quoting.

  Retrieved 2026-12-07, search abstract and summaries. — [UCL news](https://www.ucl.ac.uk/news/2009/aug/how-long-does-it-take-form-habit); [BPS Research Digest](https://bps.org.uk/research-digest/how-form-habit); [UCL science of habits](https://www.ucl.ac.uk/epidemiology-health-care/research/behavioural-science-health/research/healthy-habits/science-of-habits)
- **Singh et al. (2024) meta-analysis.**
  - Median 59–66 days to automaticity; range 4–335 days.
  - Habit-strength SMD = 0.69.
  - Self-chosen and morning habits were stronger.
  - Health behaviours only.

  Re-used, not re-fetched. — [PubMed 39685110](https://pubmed.ncbi.nlm.nih.gov/39685110/)
- **Loss aversion.** λ = 1.955 (607 estimates). Re-used, not re-fetched. — [Brown et al. 2024, JEL](https://www.aeaweb.org/doi/10.1257/jel.20221698)
- **Broken streaks.** People who break streaks are more likely to stop altogether. Re-used, not re-fetched. — [INSEAD Knowledge](https://knowledge.insead.edu/marketing/consumer-streaks-are-motivating-key-keeping-them-alive)
- **Duolingo A/B tests** (company source; all relative changes). Retrieved 2026-12-07, search abstract.
  - Separating the daily goal from the streak: Day-14 retention +3.3%, daily active learners +1%.
  - Streak milestone animation: Day-7 retention of new learners +1.7%.
  - Letting learners hold two Streak Freezes: daily users +0.38%.
  - Learners on a 7-day streak are 2.4× more likely to return the next day. This is correlational.
  - A third-party claim of "Freeze cut churn 21%" is unverified.

  — [Duolingo: improving the streak](https://blog.duolingo.com/improving-the-streak); [Duolingo: how the streak builds habit](https://blog.duolingo.com/how-duolingo-streak-builds-habit); [Duolingo streak research](https://blog.duolingo.com/duolingo-streak-research/)
- **Fresh-start effect.** It helps under-performers but demotivated above-average players by about 5%. Re-used, not re-fetched. — [Wharton Knowledge](https://knowledge.wharton.upenn.edu/article/need-fresh-start-heres-begin/)
- **UK CMA.** Its taxonomy of online choice architecture has three groups: choice structure, choice information and **choice pressure** ("time pressure or through the display of messaging"). The CMA has guidance and an open letter on **urgency claims**, and investigated countdown clocks (Emma Group). Retrieved 2026-12-07, search abstract. — [CMA OCA discussion paper](https://assets.publishing.service.gov.uk/media/624c27c68fa8f527710aaf58/Online_choice_architecture_discussion_paper.pdf); [gov.uk OCA collection](https://www.gov.uk/government/collections/online-choice-architecture); [CMS law note](https://cms.law/en/gbr/legal-updates/tangled-web-uk-regulators-crack-down-on-harmful-online-choice-architecture)
- **EU DSA Article 25(1).**
  - It bars *online platforms* from designing interfaces that "deceive or manipulate" users or "materially distort or impair" their free choices.
  - Article 25(2) excludes practices already covered by the UCPD or GDPR.
  - The term "dark patterns" appears in Recital 67.

  A standalone learning app is likely not an "online platform" under the DSA, so treat this as a borrowed principle, not an obligation. Retrieved 2026-12-07, search abstract. — [Springlex DSA Art. 25](https://www.springlex.eu/en/packages/dsa/dsa-regulation/article-25/); [Cambridge commentary](https://www.cambridge.org/core/product/B2C04326235DD360A456762AEB5BAB76/core-reader)
- **EU Digital Fairness Act** (proposal stage) targets dark patterns and addictive design. Retrieved 2026-12-07, search abstract. — [Osborne Clarke](https://www.osborneclarke.com/insights/digital-fairness-act-unpacked-dark-patterns); [Pinsent Masons](https://www.pinsentmasons.com/Out-Law/Analysis/Digital-Fairness-Act-addictive-design-dark-patterns-crosshairs)

### Inferences

#### (a) What the app does
- The learner picks a weekly target of 3–7 days and a cue time.
- The week shows filled days only. Unfilled days are neutral, with no red Xs.
- **Rest days are automatic:** 7 − target. Nothing is bought, earned or "frozen".
- **Copy is gain-framed only**, for example "3 of 4 days this week". Never "you'll lose…".
- A reminder fires once, at the chosen cue, and never again after a skipped day.
- After 3 or more inactive days, an opt-in "new week, new plan" card appears. Active learners are never reset.

#### (c) Honest numbers
- **"Days practised this week: X of target"**
  - A day counts if at least 1 card was completed, using the local calendar day of the device.
  - This is a count, not a score.
- **"Weeks on rhythm"**
  - Consecutive ISO weeks with days practised ≥ target.
  - One missed week does not reset it to zero; it shows "best run" and "current run". This is a design choice.
- **"Days practised in the last 66"**
  - Rolling count. The caption cites "habits take about 2 months for many people, sometimes much longer".

#### (d) Do not build
- Daily streak counters with loss copy.
- Countdown timers or "streak in danger" notifications.
- Paid or ad-unlocked streak repair, and gems.
- Leaderboards or leagues.
- Repeated nags.
- Promises like "21 days to a habit". Lally and Singh contradict them.

### Gaps
- No peer-reviewed L2-app study comparing a weekly target with a daily streak was found.
- The CMA urgency-claims guidance text was not opened.
- Whether the DSA or the UK DMCC Act applies to a standalone app was not established. This needs legal advice, not research.

---

## 4. Can-do checks (CEFR descriptors + self-rating paired with an objective task)

### Takeaway
**Evidence-backed:**
- CEFR "I can" descriptors are the Council of Europe's validated, scaled framework.
- Self-assessment correlates only moderately with performance (r ≈ .47).
- Lower-proficiency learners tend to overestimate.

So a self-rating must sit beside an objective task, and wording must describe content, not the learner's level.

### Cited Findings
- **CEFR Companion Volume.** Updates CEFR 2001 and contains all illustrative descriptors. The descriptors were updated in a large international project and are "validated and scaled". It adds online interaction and mediation scales; the self-assessment grid is in an appendix. A provisional version was published in 2018 and the final edition in 2020. Retrieved 2026-12-07, search abstract. — [Council of Europe, CEFR CV PDF](https://rm.coe.int/16809ea0d4); [Bank of supplementary descriptors](https://coe.int/web/common-european-framework-reference-languages/bank-of-supplementary-descriptors); [CoE CEFR portfolio page](https://www.coe.int/en/web/portfolio/the-common-european-framework-of-reference-for-languages-learning-teaching-assessment-cefr-)
- **Self-assessment is done with "I can" checklists** by activity and level, summarised on the self-assessment grid. Retrieved 2026-12-07, search abstract. — [CoE CEFR portfolio page](https://www.coe.int/en/web/portfolio/the-common-european-framework-of-reference-for-languages-learning-teaching-assessment-cefr-)
- **Li & Zhang (2021), *Language Testing* 38(2):189–218.**
  - 67 studies, 97 samples, more than 68,500 participants.
  - Overall self-assessment–performance correlation **r = .466**.
  - Several moderators were non-significant.

  Retrieved 2026-12-07, search abstract. — [British Library record](https://eld.bl.uk/catalog/100119085133_0x000001)
- **Task-specific items correlate better.** Self-assessment items that describe concrete, real-life tasks correlate better with external tests (as cited in later reviews). Retrieved 2026-12-07, search abstract. — [Cambridge core reader](https://www.cambridge.org/core/product/00D73BD54F6227D484297EEAB8F51BC0/core-reader)
- **Overestimation.** Lower-proficiency and less experienced learners tend to overestimate (Butler review, *Language Teaching*, linked to Dunning–Kruger). This is a separate source from Li & Zhang. — [Cambridge, Language Teaching review PDF](https://www.cambridge.org:443/core/services/aop-cambridge-core/content/view/00D73BD54F6227D484297EEAB8F51BC0/S0261444822000489a.pdf/selfassessment_in_second_language_learning.pdf)

### Inferences

#### (a) What the app does
At each unit landing:
1. Show 1–3 concrete Companion Volume-style statements tied to that unit's content, for example "I can ask where someone is from".
2. The learner taps "Yes / Not yet".
3. Immediately run a 3–5 item objective task on unseen Tatoeba sentences from the unit (listen-and-choose, typed reply).
4. Show both results side by side: "You said: yes. Task: 4 of 5."

Wording rules:
- Use "This unit's content is aligned to A1 can-do goals".
- Never use "You are A1" or "CEFR certified".

#### (c) Honest numbers
- **Task score:** "X of N correct" on a fixed N (3–5), first attempt, no hints.
- **Self-rating:** shown as the learner's own words ("You said yes"), never converted into a number.
- **"Matches"**
  - Units where the self-rating agrees with the task: yes plus at least 80% correct, or not-yet plus less than 80%. The 80% cut-off is a design choice; document it.
  - Shown only after 5 units.
  - Means calibration, not proficiency.

#### (d) Do not build
- A CEFR level badge or "you reached A2" claim.
- Placement into a CEFR level from self-rating alone.
- Any "fluency %" or extrapolation such as "equal to a semester".
- Paraphrases of Council of Europe descriptors presented as official.

### Gaps
- Li & Zhang's direction of bias by proficiency was not retrieved; overestimation rests on Butler's review.
- The Companion Volume's own guidance on using descriptors in apps or for self-assessment validity was not read in full.
- No validated, free, multi-language CEFR placement test was identified (also a gap on 2026-12-05).

---

## 5. Reading at about 95% known words

### Takeaway
- **Evidence-backed for English L2:** 95% coverage gives minimal comprehension and 98% gives adequate unassisted reading. Comprehension rises roughly linearly with coverage, with no sharp threshold.
- **Bet to measure** for ja, zh, ko, th, ar, tr and id: no validated thresholds were found. The counting unit is itself contested even for English, where evidence favours lemma or flemma over the broad word family.

### Cited Findings
- **Hu & Nation (2000).** Fiction text tested at 80, 90, 95 and 100% coverage. Some readers managed at 95%, but **most needed about 98%** for adequate unassisted comprehension. Retrieved 2026-12-07, search abstract. — [ScholarSpace record](https://scholarspace.manoa.hawaii.edu/items/dfe724c0-c66f-4afe-9164-d6c6a59585d4/full)
- **Replication (Kremmel et al. 2023).** 104 Sri Lankan adult L2 learners. Hu & Nation's results **could not be fully replicated**. Retrieved 2026-12-07, search abstract. — [Lancaster eprints](https://eprints.lancs.ac.uk/id/eprint/210922)
- **Laufer & Ravenhorst-Kalovski (2010), *Reading in a Foreign Language* 22(1):15–30.**
  - Optimal: about 8,000 word families give 98% coverage.
  - Minimal: 4,000–5,000 families give 95% coverage, with proper nouns included.
  - 95% suits "readers with support"; 98% suits independent readers.

  Retrieved 2026-12-07, search abstract. — [ScholarSpace](https://scholarspace.manoa.hawaii.edu/items/eaead47e-853e-4797-ba6f-596df150c1d7/full); [PDF](https://scholarspace.manoa.hawaii.edu/bitstream/10125/66648/1/22_1_10125_66648_laufer.pdf)
- **Schmitt, Jiang & Grabe (2011).** The coverage–comprehension relationship is roughly linear, with no dramatic threshold. Re-used, not re-fetched. — [Schmitt et al. 2011 PDF](https://www.lextutor.ca/cover/papers/schmitt_etal_2011.pdf)
- **Nation (2006).** About 6–7k families for 98% of spoken English, and 8–9k for written. Re-used, not re-fetched. — [Nation 2006 PDF](https://www.wgtn.ac.nz/__data/assets/pdf_file/0018/1626120/2006-How-large-a-vocab.pdf)
- **Extensive reading.**
  - Nakanishi (2015): d = .46 between groups, .71 pre-post.
  - Hamada (2020) reanalysis cut one benchmark from .55 to .37.
  - Jeon & Day (2016): larger effects in EFL than ESL settings.

  Re-used, not re-fetched. — [Hamada 2020, PMC7188915](https://pmc.ncbi.nlm.nih.gov/articles/PMC7188915); [Jeon & Day, ScholarSpace](https://scholarspace.manoa.hawaii.edu/server/api/core/bitstreams/eebea128-afb4-47cd-8a16-453a7eff6ca1/content)
- **Reading-while-listening.** Reading, listening and reading-while-listening give similar incidental vocabulary gains (Webb, Uchihara & Yanagisawa 2023). Re-used, not re-fetched. — [Cambridge](https://cambridge.org/core/services/aop-cambridge-core/content/view/S0261444822000507)
- **Counting unit.** Brown, Stoeckel, McLean & Stewart (*Applied Linguistics* 43(3), 2022; online 2020) argue:
  - the broad **word family is not supported** for receptive L2 knowledge, because it assumes affix knowledge learners lack;
  - the **lemma or flemma** is more appropriate.

  McLean (2018; Japanese EFL, N = 279) favoured the flemma. The point is contested in SSLA commentaries by Laufer 2021, Webb 2021 and Gablasova & Brezina. All of this is L2 English only. Retrieved 2026-12-07, search abstract. — [BL record](https://eld.bl.uk/catalog/100156647547_0x000001); [Laufer 2021, SSLA](https://resolve.cambridge.org/core/journals/studies-in-second-language-acquisition/article/lemmas-flemmas-word-families-and-common-sense/EFF40C11BA7E66327E2ACFDC2DF8E183); [Webb 2021, "Lemma dilemma"](https://resolve.cambridge.org/core/journals/studies-in-second-language-acquisition/article/abs/lemma-dilemma/7A0EA6CD155775FB34F55908DC62292A); [Gablasova & Brezina commentary](https://eprints.lancs.ac.uk/159054/6/Gablasova_Brezina_commentary.pdf)
- **Japanese.** A figure of 96% coverage needed for general Japanese text (Komori, Mikuni & Kondo) appears only as a **secondary citation** in Tamaoka et al. (2023). That study's sample was 281 Chinese-L1 learners of Japanese, who share kanji knowledge, so the figure does not generalise. Retrieved 2026-12-07, search abstract. — [Tamaoka et al. 2023 PDF](https://pure.mpg.de/pubman/item/item_3505545_2/component/file_3505546/Tamaoka_etal_2023_sentential%20inference%20bridging%20between....pdf)
- **Turkish.**
  - Suffixes can shift meaning and even part of speech, so a lemma does not capture what the learner knows.
  - L2 learners may access frequent inflected forms whole and parse the rest.
  - TURLEC (about 97k tokens) is the first L2-Turkish learner corpus with a vocabulary profile.
  - No coverage threshold study was found.

  Retrieved 2026-12-07, search abstract. — [arXiv 2010.11089](https://arxiv.org/pdf/2010.11089); [IJCL TURLEC](https://www.jbe-platform.com/content/journals/10.1075/ijcl.24022.sav)

### Inferences

#### (a) What the app does
- **Story shelves:** short Tatoeba sentence sets.
- **Per-sentence coverage:** tokens whose counting unit the learner "knows" ÷ all tokens, with proper nouns and numbers excluded.
- **Unlock:** at 95% or more; shelves at 98% or more are labelled "easy read".
- Reading-while-listening is on by default.
- Tap to gloss; long-press to add to review.

Counting unit by language (inference; not validated for these languages):
- **Alphabetic Western languages (en, es, fr, de, it, pt):** lemma or flemma (Brown et al.).
- **Turkish and Indonesian:** stem/lemma **plus** a separate, small list of taught affixes. A token counts as known only if both the stem and every productive affix on it are known. This is stricter than word families, which matches the Brown et al. argument against assuming affix knowledge.
- **zh, ja, th:** text has no spaces, so it needs a segmenter. Use the segmentation shipped with the course data, and do not segment at runtime with an untested heuristic.
  - For ja, count a word known only if its written form (kanji/kana) has been produced or recognised. Kanji are a separate gate.
- **ar:** consonant-root families are too broad; use lemma with clitics split.

#### (c) Honest numbers
- **"Known word"**
  - Definition: a counting unit whose FSRS card has had at least one successful review more than 1 day after first exposure, and whose current retrievability is at least 0.8. State this definition on screen.
- **"Coverage of this shelf: X%"**
  - Known tokens ÷ countable tokens, recomputed live.
- **"You know N words"**
  - Always labelled with the unit, for example "N lemmas".
  - No "enough for X% of everyday text" outside languages with a real frequency list and a declared unit.
  - For languages without one, hide the extrapolation.

#### (d) Do not build
- "You can read 80% of Japanese newspapers" style claims.
- Word-family counts for Turkish or Indonesian that assume affix knowledge.
- Treating 95% as a hard cliff. Comprehension is linear, so show the coverage, not a pass/fail on comprehension.
- AI-generated or edited "graded readers". Content stays Tatoeba-only.

### Gaps
- No validated coverage thresholds were found for ja, zh, ko, th, ar, tr or id. The Japanese 96% is unverified and from a secondary citation.
- No guidance on counting units for agglutinative L2s from L2 reading research was found.
- The 2025 *Educational Psychology Review* extensive-reading meta-analysis (DOI 10.1007/s10648-025-10068-6) is still unread (paywalled).
- No meta-analysis of extensive listening or narrow reading was found.

---

## 6. Speaking checks at word and sound level only; minimal-pair perception training

### Takeaway
**Evidence-backed:**
- ASR feedback helps segmentals (g = 0.69 overall), but prosody effects are small.
- Perception training with many voices (HVPT) has medium-to-large effects on perception (g = 0.67 vs control).

**Bet to measure:**
- device TTS voices as HVPT talkers;
- device ASR accuracy on learner speech in the app's 15 languages.

ASR accuracy drops for lower-proficiency speakers, and aggregate error rates hide this. That alone rules out percentage scores.

### Cited Findings
- **Ngo & Chen (2024), ReCALL.** ASR pronunciation meta-analysis: g = 0.69. Explicit feedback and segmentals worked best; prosody effects were small. ESL/EFL only. Re-used, not re-fetched. — [Cambridge](https://www.cambridge.org/core/journals/recall/article/effectiveness-of-automatic-speech-recognition-in-eslefl-pronunciation-a-metaanalysis/A915444CF252B61D14961D2FE733822D)
- **HVPT perception meta-analysis (Uchihara, Karas & Thomson 2025, SSLA).**
  - 79 studies.
  - g = 0.92 pre-post (k = 96); **g = 0.67 treatment vs control (k = 32)**.
  - Gains were retained long-term.
  - Moderators include the number of talkers, the training task, response labels, total training time and the target phones.

  Retrieved 2026-12-07, search abstract. — [SSLA 2025 PDF](https://resolve.cambridge.org/core/services/aop-cambridge-core/content/view/6ABB8C1F32D88D53EA8D05A4565E76F6/S0272263125100879a.pdf/high-variability-phonetic-training-hvpt-a-meta-analysis-of-l2-perceptual-training-studies.pdf); [core reader](https://www.cambridge.org/core/product/6ABB8C1F32D88D53EA8D05A4565E76F6/core-reader)
- **HVPT and production** (same group, 2024, Applied Psycholinguistics). 31 studies; small-to-medium production gains after perceptual training. Retrieved 2026-12-07, search abstract. — [Cambridge PDF](https://cambridge.org/core/services/aop-cambridge-core/content/view/E38D8F5CE65DC708137B0E95F97C6BC7/S0142716424000195a.pdf/does_perceptual_high_variability_phonetic_training_improve_l2_speech_production_a_metaanalysis_of_perceptionproduction_connection.pdf)
- **ASR on non-native English read speech.** Whisper and AssemblyAI reached a mean match error rate (MER) of about 0.054 on L2-ARCTIC (6 L1s). This is cloud models on read English speech; MER is not WER. Retrieved 2026-12-07, search abstract. — [arXiv 2503.06924](https://export.arxiv.org/pdf/2503.06924)
- **Error rates by proficiency.** On the CEFR-graded Speak & Improve corpus, naive Whisper fine-tuning lowered average WER but **widened disparities across proficiency levels**. Aggregate WER hides poorer accuracy for low-proficiency learners. Retrieved 2026-12-07, search abstract. — [arXiv 2510.10738](https://arxiv.org/html/2510.10738v1)
- **Whisper on accents and speech type.** It performs better on North American than British or Irish accents, and better on read than conversational speech. Retrieved 2026-12-07, search abstract. — [Cambridge Engage 2023](https://www.cambridge.org/engage/coe/article-details/65490ca0a8b423585a102952)
- **Whisper on French learners (LANGSNAP corpus).** The authors found no prior studies linking ASR performance to learner proficiency. Retrieved 2026-12-07, search abstract. — [NLP4CALL 2024](https://aclanthology.org/2024.nlp4call-1.4.pdf)
- **Shadowing.** No meta-analysis exists. A 2024 dissertation review reports fluency and comprehensibility gains, with inconclusive results for segmentals. Re-used, not re-fetched. — [Oxford ORA](https://ora.ox.ac.uk/ark:/29072/ora_3104cae13a6b400ab173de44384238d2)

### Inferences

#### (a) What the app does
**Speaking check**
- The learner says a target word or a short sentence.
- On-device ASR returns a transcript, and the app shows **which target words were recognised** (word-level match after normalisation).
- If a word is not recognised, the app says "the recogniser did not catch *X*". It does not say "you mispronounced X", because the recogniser may be wrong.
- The learner can replay their own recording beside the model audio.

**"Which did you hear?" drills**
- Two-alternative forced choice on minimal pairs for each language's hard contrasts: tones (zh, th), emphatics (ar), long vowels (ja), tense consonants (ko).
- Rotate every available TTS voice; talker count is an HVPT moderator.
- Immediate right/wrong feedback, then replay of both words.

#### (c) Honest numbers
- **"Recognised N of M words"** for this attempt. Caption: "by your phone's speech recogniser; it can miss correct speech, especially from learners".
- **"Heard correctly: X of N"** per contrast in the last session, first try. Shown only when N ≥ 10.

#### (d) Do not build
- Pronunciation percentages or "native-likeness" scores.
- Prosody or intonation scores.
- Accent-reduction claims.
- Phoneme-level "you said /l/ not /r/" from a general ASR. Device recognisers are not pronunciation scorers.
- Blocking progress on ASR failure. Always allow "I said it, skip check" for fairness at low proficiency, given the error-rate disparity.

### Gaps
- No device ASR (Android/iOS/Web Speech) accuracy data for non-native speech in the 15 target languages was found; all accuracy data found is English, cloud Whisper-class models.
- No HVPT study using synthetic or TTS voices was found.
- Ngo & Chen moderator details were not re-fetched.

---

## 7. Interleaving, pretesting/guess-first, session length/dose

### Takeaway
- **Interleaving:** evidence-backed only for confusable categories; null or negative for word lists.
- **Prequestions/guess-first:** evidence-backed in general learning (g = 0.54, larger when learners generate an answer); a bet for L2 words.
- **Session dose:** a bet. No evidence pins optimal minutes per day.

### Cited Findings
- **Interleaving.** g = 0.42 overall, but null or negative for word lists (Brunmair & Richter 2019). Re-used, not re-fetched. — [PubMed 31556629](https://pubmed.ncbi.nlm.nih.gov/31556629/)
- **Prequestion meta-analysis (St. Hilaire, Chan & Ahn 2024),** *Psychonomic Bulletin & Review* 31:411–441, preregistered.
  - **g = 0.54 (k = 97)**.
  - Stronger when learners **generate** an answer (g = 0.65) than when they only read the question (g = 0.22), as cited by a later paper.
  - The authors separate this from the pretesting effect and point to Chan et al. (2018).

  Retrieved 2026-12-07, search abstract. — [DOI 10.3758/s13423-023-02353-8](https://doi.org/10.3758/s13423-023-02353-8); [Bohrium record](https://www.bohrium.com/paper-details/guessing-as-a-learning-intervention-a-meta-analytic-review-of-the-prequestion-effect/903820706179973241-12382)
- **Pretesting vs posttesting.** Pretesting beat posttesting (Pan & Sana 2021). A 2023 review says the effect "often" helps, depending on procedure. Re-used, not re-fetched. — [PubMed 33793291](https://pubmed.ncbi.nlm.nih.gov/33793291/); [Educ. Psych. Review 2023](https://link.springer.com/10.1007/s10648-023-09814-5)
- **Spacing and the number of sessions.** In L2 spacing studies, the number of sessions moderates the effect (Kim & Webb 2022). Kang (2016) shows spaced practice wins on delayed tests. Re-used, not re-fetched. — [BL record](https://eld.bl.uk/catalog/100152978253_0x000001); [Kang 2016 copy](https://www.scribd.com/document/526506992/Kang-Spaced-Repetition)

### Inferences
- **Interleaving: what the app does.** Mixed blocks only for curated confusable pairs, for example ser/estar, は/が, or Arabic gender agreement. Never shuffle unrelated word lists for the sake of "interleaving".
  - Do not build: interleaving as a generic shuffle claim.
- **Guess-first: what the app does.** Before a new word's first card, show the Tatoeba sentence and ask the learner to **type or pick** a guess at the meaning (generation beats reading, 0.65 vs 0.22). Then teach.
  - The guess is never graded, never shown as accuracy, and never counted as an FSRS lapse.
  - Measure: the A/B difference in first-review recall between words with and without the guess, aggregated with opt-in consent.
- **Session dose: what the app does.** The learner picks 5, 10 or 15 minutes; the default is 10 (a design choice). The app suggests two short sessions over one long one.
  - Honest number: "minutes practised this week", from foreground time on cards.
  - Do not build: "X min/day = fluent by Y" claims.

### Gaps
- No L2-specific prequestion or pretesting meta-analysis was found.
- The Chan et al. (2018) pretesting meta-analysis was not opened.
- No study of optimal daily minutes for app-based L2 learning exists in what was found.
- No 2023–2026 interleaving meta-analysis was found.
