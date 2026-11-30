# Trust, Honesty, Regulatory and Accessibility Requirements for a Consumer Language-Learning App (status as of late November 2026)

Context: Spark Lingo is a web PWA plus an Android app (Capacitor) on Google Play. Storage is local-first and there are no accounts today. Supabase sync, an AI tutor and subscriptions may come later. Content comes from Tatoeba (CC BY 2.0 FR), and some users may be teens. The app previously showed fabricated progress metrics (fake streaks, fake pronunciation scores, fake "AI" labels), all of which must be removed.

Research method note: most dates below come from law-firm client alerts and Google or regulator help pages found by web search in November 2026. Where only secondary sources were available, or sources disagreed, this is flagged. Items marked "(background, not re-verified this session)" are well-established primary sources cited from prior knowledge, not fetched during this research.

---

## 1. Deceptive design and dark patterns law, and what counts as misleading progress or "AI" claims

### Takeaway
Fabricated streaks, invented pronunciation scores and "AI" labels on non-AI features are plain deception under FTC Act Section 5 and the EU UCPD. The FTC has kept bringing "AI washing" cases into 2026, including one over an inflated accuracy claim (Workado: claimed 98%, actual about 53%), which is the closest analogy to a fake pronunciation score. For subscriptions, the FTC's click-to-cancel rule was vacated in July 2025, but ROSCA, Section 5, the $2.5B Amazon Prime settlement and state auto-renewal laws still apply. The UK DMCC subscription regime is expected in January 2027. The EU Digital Fairness Act was proposed on 11 November 2026 and is not yet law.

### Cited Findings

**FTC: general framework and dark patterns**
- FTC staff report "Bringing Dark Patterns to Light" (15 Sept 2022) defines dark patterns as "design practices that trick or manipulate users into making choices they would not otherwise have made and that may cause harm" — [Hunton](https://www.hunton.com/privacy-and-cybersecurity-law-blog/ftc-releases-report-on-dark-patterns); primary PDF: [FTC report](https://www.ftc.gov/system/files/ftc_gov/pdf/P214800%20Dark%20Patterns%20Report%209.14.2022%20-%20FINAL.pdf)
- The report covers design elements that create false beliefs: false scarcity, fake countdown timers, fake activity messages (e.g. "39 other people are viewing this item") and fake or undisclosed endorsements and social proof — [Venable](https://www.venable.com/insights/blogs/2022/09/the-ftc-brings-more-light-to-dark-patterns-in-new); [AGG](https://www.agg.com/news-insights/publications/the-ftc-blacklists-dark-patterns/)
- The report is a staff report, not a binding rule. Summaries disagree on its taxonomy (four vs. eight categories), so cite the PDF directly — [WilmerHale](https://www.wilmerhale.com/en/sitecore/content/whlaunch/home/research/news-publications/20221103-ftc-renews-focus-on-digital-dark-patterns-with-release-of-new-staff-report); [Venable](https://www.venable.com/insights/blogs/2022/09/the-ftc-brings-more-light-to-dark-patterns-in-new)
- FTC guidance warns against exaggerating what an AI product can do, against claiming a product uses AI when it does not, and requires claims to be substantiated (background, not re-verified this session) — [FTC blog "Keep your AI claims in check" (Feb 2023)](https://www.ftc.gov/business-guidance/blog/2023/02/keep-your-ai-claims-check)

**FTC: "AI washing" enforcement 2024–2026**
- Operation AI Comply launched in September 2024 with five enforcement actions against unsubstantiated or misleading AI claims — [Benesch](https://www.beneschlaw.com/insight/one-year-in-ftcs-operation-ai-comply-continues-under-new-administration-signaling-enduring-enforcement-focus/)
- Workado: the FTC challenged a claim that its AI-detection tool was 98% accurate when testing showed about 53%. The order bars unsubstantiated accuracy claims and requires compliance monitoring, with no monetary penalty — [Benesch](https://www.beneschlaw.com/insight/one-year-in-ftcs-operation-ai-comply-continues-under-new-administration-signaling-enduring-enforcement-focus/)
- Air AI (August 2025): the FTC sued over claims about what the AI tool could do. Commentators counted it as the fourth AI-washing case of 2025 and the twelfth since 2024 — [DLA Piper](https://www.dlapiper.com/en/insights/publications/2025/08/ftcs-latest-ai-washing-case)
- Enforcement continued under the new FTC leadership. An August 2026 review says the FTC has also charged vendors that supplied deceptive AI marketing material — [Benesch](https://www.beneschlaw.com/insight/one-year-in-ftcs-operation-ai-comply-continues-under-new-administration-signaling-enduring-enforcement-focus/); [Holland & Knight, Aug 2026](https://www.hklaw.com/en/insights/publications/2026/08/operation-ai-comply-2-years-later-continued-enforcement)

**FTC: subscriptions (negative option, ROSCA)**
- On 8 July 2025 the Eighth Circuit vacated the whole FTC negative option ("click-to-cancel") rule in *Custom Communications, Inc. v. FTC*. The ground was procedural (no preliminary regulatory analysis), not the rule's substance — [Fenwick](https://www.fenwick.com/insights/publications/eighth-circuit-vacates-ftcs-click-to-cancel-rule); [Morgan Lewis](https://www.morganlewis.com/pubs/2025/07/ftcs-click-to-cancel-rule-vacated-ahead-of-planned-july-14-effective-date)
- In mid-2025 commentators predicted the FTC would neither appeal nor re-propose the rule. Over half of US states have auto-renewal laws, many as strict as the vacated rule or stricter (e.g. California) — [WilmerHale](https://www.wilmerhale.com/en/sitecore/content/whlaunch/home/research/news-publications/20250801-eighth-circuit-vacates-the-ftcs-click-to-cancel-rule-but-federal-and-state-regulators-likely-to-remain-active); [Lowenstein](https://www.lowenstein.com/news-insights/publications/client-alerts/ftc-click-to-cancel-rule-on-hold-but-california-s-automatic-renewal-law-remains-intact-what-companies-need-to-know-privacy)
- Amazon Prime (25 Sept 2025): a $2.5B settlement under ROSCA and Section 5, made up of a $1B civil penalty and $1.5B in consumer redress for about 35M consumers. Amazon must offer a clear way to decline Prime and let users cancel by the same method they used to sign up — [Goodwin](https://goodwinlaw.com/en/insights/blogs/2025/09/ftc-settles-with-amazon-over-enrollment-and-cancellation-processes-for-prime-memberships); [Alston & Bird](https://www.alston.com/en/insights/publications/2025/10/ftc-settlement-prime-subscription-practices); [Jurist](https://www.jurist.org/news/2025/09/ftc-settles-amazon-prime-deceptive-practices-suit-for-2-5b/)

**EU**
- DSA Art. 25 bans dark patterns only for *online platforms* (intermediaries) and excludes practices already covered by the UCPD or GDPR. It does not reach direct-to-consumer apps that are not platforms — [Cambridge (academic article)](https://www.cambridge.org/core/product/B2C04326235DD360A456762AEB5BAB76/core-reader); [SVR policy brief](https://www.svr-verbraucherfragen.de/wp-content/uploads/2026/01/Policy_Brief_Perspectives_for_a_Digital_Fairness_Act.pdf)
- The UCPD Annex I blacklist already covers some dark patterns, such as fake likes or followers (point 22). The European Parliament has said many dark patterns can be tackled under the existing Annex I — [EPRS, Jan 2025](https://epthinktank.eu/2025/01/14/regulating-dark-patterns-in-the-eu-towards-digital-fairness/); [Cambridge](https://www.cambridge.org/core/product/B2C04326235DD360A456762AEB5BAB76/core-reader)
- Digital Fairness Act: the Commission adopted the proposal on 11 November 2026 as part of a Consumer Package. It targets dark patterns, addictive design, unfair personalisation, influencer marketing and subscription traps (cancellation, auto-renewal). It is now with Parliament and Council — [European Commission DFA page](https://commission.europa.eu/law/law-topic/consumer-protection-law/digital-fairness-act_en); [Baker McKenzie, Nov 2026](https://www.bakermckenzie.com/en/insight/publications/2026/11/european-union-the-eu-digital-fairness-act-proposal); [EP Legislative Train](https://www.europarl.europa.eu/legislative-train/theme-protecting-our-democracy-upholding-our-values/file-digital-fairness-act)
- CMS reports the proposal would turn the UCPD into a directly applicable regulation and does not expect the DFA to be in force before end-2028 at the earliest — [CMS](https://cms.law/en/deu/legal-updates/the-digital-fairness-act-how-brussels-plans-to-reshape-eu-digital-consumer-law)
- Under the DFA proposal, Art. 25 DSA would not apply to dark patterns covered by the DFA as B2C practices (Recital 51) — [SVR policy brief](https://www.svr-verbraucherfragen.de/wp-content/uploads/2026/01/Policy_Brief_Perspectives_for_a_Digital_Fairness_Act.pdf)

**UK (DMCC Act 2024)**
- The subscription contracts regime was delayed from autumn 2026 to spring 2027 (April 2026 consultation response) — [Lewis Silkin, Apr 2026](https://www.lewissilkin.com/insights/2026/04/02/consumer-law-update-subscriptions-regime-delayed-again-to-spring-2027-102mops); [Reed Smith](https://www.reedsmith.com/articles/dmcc-subscription-rules-delayed-to-spring-2027-key-takeaways-from-the-consultation-response/)
- Later reports say commencement moved forward to January 2027, but secondary legislation and guidance were still unpublished as of October 2026 — [Baker McKenzie](https://connectontech.bakermckenzie.com/?p=6257); [DWF, Oct 2026](https://dwfgroup.com/en-ie/news-and-insights/insights/2026/10/dmcca-subscription-contracts-regime-preparing-for-the-new-restrictions)
- The regime gives a 14-day cooling-off right after a free trial converts or a 12-month-plus contract auto-renews, with a full or proportionate refund — [CMS](https://cms.law/en/gbr/legal-updates/cancel-culture-uk-subscription-contracts-regime-takes-shape); [DWF](https://dwfgroup.com/en-ie/news-and-insights/insights/2026/10/dmcca-subscription-contracts-regime-preparing-for-the-new-restrictions)

### Inferences
- A displayed streak, score, accuracy figure or "AI" badge is a factual performance claim. Each must reflect real computation on real user data, and any "AI" label needs an actual model behind it. The Workado case shows the FTC treats unsupported accuracy numbers as deceptive even without a money penalty, so fake pronunciation scores are high-risk.
- Fake streaks and fake activity or "X learners online" counters map directly to the FTC's false-belief patterns and to UCPD misleading-action rules. Fake "learners like you" social proof falls under Annex I-style bans.
- Streak-loss pressure (loss-aversion nudges, guilt notifications) is legal today if the streak is real. It is, however, exactly what the DFA's "addictive design" strand and the ICO's nudge standard (see section 3) target. A low-pressure design such as streak freezes and no shaming copy is the safer path.
- If subscriptions are added, design to the strictest regime: same-medium cancellation, clear pre-checkout disclosure, a trial-end reminder and no retention mazes (ROSCA plus California, Amazon order terms, the DMCC from January 2027 and Google Play policy).
- Removing the fake elements is the core fix, but the legacy builds that showed them also matter. If any were live to the public, keep an internal record of what was removed and when. Old screenshots on the store listing must be replaced too.

### Gaps
- No 2026 primary source confirms whether the FTC has re-proposed a negative-option rule or petitioned for certiorari. The mid-2025 forecasts said neither was likely.
- The final court entry of the Amazon order was not confirmed (sources differ).
- The UK January 2027 date rests on law-firm reports, not a government statutory instrument.
- No FTC or EU enforcement action specifically against an edtech or language app for fake progress metrics was found.

---

## 2. Google Play policies

### Takeaway
For the Android build, the requirements that bind now are: target API level 36 (Android 16) for new apps and updates since 31 August 2026, an accurate Data safety form (purely on-device data is not "collected"), and an honest Target Audience declaration. If any users are under 13, that declaration pulls in Families policy and neutral age-screen duties. Account deletion (in-app plus a web link) becomes mandatory as soon as Supabase accounts arrive. Subscriptions require explicit price, billing period and renewal terms plus easy cancellation. A generative AI tutor requires in-app reporting of offensive output.

### Cited Findings
- **Target API:** from 31 August 2026, new apps and updates on phones and tablets must target Android 16 (API 36). Existing apps must target at least API 35 to stay visible to new users. An extension request lets developers keep distributing until 1 November 2026 — [Google Play Console Help](https://support.google.com/googleplay/android-developer/answer/11926878?hl=en); [Android Developers target SDK](https://developer.android.com/google/play/requirements/target-sdk)
- **Data safety, the "collected" definition:** collection means transmitting data off the user's device. Data processed only on device does not need to be disclosed as collected. Ephemeral processing and end-to-end encrypted data have their own exemptions. Transferring data to another app on the device still counts as "sharing" — [Play Console Help: Data safety form](https://support.google.com/googleplay/android-developer/answer/10787469?hl=en); [Google Play Help: Data safety](https://support.google.com/googleplay/answer/11416267?hl=en)
- **Account deletion:** all developers must answer the data deletion questions in the Data safety form. Apps that allow account creation must offer in-app account deletion and a web deletion resource that doesn't require reinstalling the app. Accounts created and run offline are out of scope. If accounts exist anywhere in the app, deletion is required even if accounts are optional — [Play Console Help: account deletion](https://support.google.com/googleplay/android-developer/answer/13327111?hl=en-GB); [Android Developers Blog, Apr 2023](https://android-developers.googleblog.com/2023/04/giving-people-more-control-over-their-data.html)
- **Subscriptions:** apps must clearly disclose offer terms, price, billing frequency and auto-renewal, and state trial terms up front. They must explain how to manage or cancel and provide an easy online cancellation method. A missing "manage/cancel subscription" link in settings is a cited violation — [Play Console Help: Subscriptions](https://support.google.com/googleplay/android-developer/answer/9900533?hl=en); [Android Developers Blog, Apr 2020](https://android-developers.googleblog.com/2020/04/building-user-trust-through-more.html)
- **Families and target audience:** the target audience is declared in Play Console and Google may override an inaccurate declaration. Imagery and wording count toward the assessment. Mixed-audience apps need a neutral age screen so that children see only non-personalised ads. Select child age groups only if the app is truly designed for them. A Families policy expansion dated 26 August 2026 bans anonymous chat apps from targeting children — [Play Console Help: Families / target audience](https://support.google.com/googleplay/android-developer/answer/9893335?hl=en)
- **AI-generated content:** apps that generate content with AI, including chatbots where the chat is central, must include in-app reporting or flagging of offensive content without leaving the app, and should use reports to improve filtering. Prohibited outputs include content that encourages self-harm or dangerous activity — [Play Console Help: AI-Generated Content](https://support.google.com/googleplay/android-developer/answer/14094294); [Android Developers Blog, Jun 2024](https://android-developers.googleblog.com/2024/06/enabling-safe-ai-experiences.html)

### Inferences
- Under the current local-first, no-account design, the Data safety form can likely say "no data collected", but only if no analytics, crash reporting, CDN-fetched audio with identifiers, or third-party SDKs send data off the device. Tatoeba audio fetched from audio.tatoeba.org exposes the IP address to a third party, so check how Google treats that.
- Store listing text and screenshots must not show the removed fake metrics or "AI" features. Play's metadata and misleading-claims rules (not fetched this session) prohibit misleading descriptions.
- A Capacitor WebView build still needs a native targetSdkVersion of 36 in `android/app/build.gradle` (or `variables.gradle`).
- Once Supabase sync ships, add in-app delete-account and a public web deletion URL, and update the Data safety form at the same time.

### Gaps
- The Play Misleading Claims, Impersonation and Metadata policy pages and the User Data policy text were not fetched this session. Cite them from the Policy Center when writing the final report.
- No source covers specific Families rules for generative AI apps aimed at children.
- The API 37 requirement expected for 2027 is not confirmed by Google.

---

## 3. Children's and teen privacy

### Takeaway
Spark Lingo is a general-audience app likely to be used by teens, and the UK Children's Code (all under-18s) applies on a "likely to be accessed" basis. COPPA's amended rule (fully in force since 22 April 2026) applies if the app is directed to under-13s or the developer has actual knowledge of under-13 users. The local-first, no-account, no-analytics design is the strongest compliance posture, and adding sync, AI or ads changes that substantially.

### Cited Findings
- **Amended COPPA rule:** published 22 April 2025, effective 23 June 2025, full compliance required by 22 April 2026 (some safe-harbor provisions excepted) — [Federal Register](https://www.federalregister.gov/documents/2025/04/22/2025-05904/childrens-online-privacy-protection-rule); [Hunton](https://www.hunton.com/privacy-and-cybersecurity-law-blog/coppa-rule-amendment-compliance-deadline-approaches)
- New obligations include separate verifiable parental consent before disclosing children's data to third parties (e.g. for targeted advertising) and a written information security program — [Davis Polk](https://www.davispolk.com/insights/client-update/ftc-prioritizes-coppa-enforcement-new-compliance-obligations-take-effect); [White & Case](https://www.whitecase.com/insight-alert/unpacking-ftcs-coppa-amendments-what-you-need-know)
- Law firms describe the rule as "now in full effect" as of 22 April 2026 — [Finnegan](https://www.finnegan.com/en/insights/articles/coppas-amended-rule-is-now-in-full-effect-what-operators-need-to-know.html); [Bass Berry](https://www.bassberry.com/news/amendments-to-the-coppa-rule-now-in-effect/)
- **UK Age Appropriate Design Code (Children's Code):** it applies to online services "likely to be accessed by children", meaning anyone under 18, through 15 standards backed by UK GDPR — [ICO Code PDF v2.1](https://ico.org.uk/media/for-organisations/uk-gdpr-guidance-and-resources/childrens-information/childrens-code-guidance-and-resources/age-appropriate-design-a-code-of-practice-for-online-services-2-1.pdf)
- Standard 13 (nudge techniques) says services must not use nudges to get children to give unnecessary data, turn off privacy protections, or lie about their age. Pro-wellbeing nudges such as encouraging breaks are encouraged — [ICO: Nudge techniques](https://ico.org.uk/for-organisations/guide-to-data-protection/ico-codes-of-practice/age-appropriate-design-a-code-of-practice-for-online-services/13-nudge-techniques)
- **GDPR Art. 8:** where consent is the legal basis for information society services offered directly to a child, parental consent is needed below 16. Member states may lower the age to no less than 13 (background, not re-verified this session) — [GDPR, EUR-Lex](https://eur-lex.europa.eu/eli/reg/2016/679/oj)

### Inferences
- Under COPPA, a general-audience app without actual knowledge of under-13 users has limited obligations. But child-appealing visuals, a mascot ("Sparky Coach"), or any age field that collects under-13 ages can create "directed to children" or actual-knowledge exposure. If the app asks for age, use a neutral age screen. Under-13 handling is then either blocking or a child mode with no data leaving the device.
- The Children's Code points to: high-privacy defaults, no geolocation, profiling off by default, data minimisation, child-readable privacy information and no manipulative streak pressure for teens. Local-first storage already meets most of these.
- When Supabase sync or an AI tutor arrives, consent, the legal basis, Art. 8 age thresholds (which vary by EU state, 13–16) and a DPIA come into play. AI tutor chats with teens are personal data processed by a third-party model provider.

### Gaps
- Primary GDPR Art. 8 text and current EU member-state age thresholds were not fetched.
- The ICO's 2025–2026 enforcement priorities for the Children's Code and the Online Safety Act's interplay with education apps were not researched.
- US state teen laws (e.g. age-appropriate design codes, app-store age verification laws in Utah and Texas with 2026 dates) were not covered. Flag them as a gap worth checking.

---

## 4. Accessibility

### Takeaway
The European Accessibility Act has applied since 28 June 2025 to e-commerce services, including mobile apps used to conclude consumer contracts, which would cover in-app subscription sales. Microenterprises (under 10 staff and at most €2M turnover or balance sheet) are exempt for services. The harmonised standard is moving from EN 301 549 v3.2.1 (WCAG 2.1 AA) to v4.1.1 (WCAG 2.2 AA), with Official Journal citation expected in late 2026. Target WCAG 2.2 AA now.

### Cited Findings
- The EAA has applied since 28 June 2025. Services provided after that date must comply even if launched earlier. E-commerce services include websites and mobile apps used to conclude consumer contracts — [Greenberg Traurig](https://www.gtlaw.com/en/insights/2025/7/european-accessibility-act-compliance-what-businesses-in-the-eu-market-need-to-know); [Taylor Wessing](https://www.taylorwessing.com/en/interface/2025/accessibility/key-eu-accessibility-act-exemptions-and-the-challenges-they-pose)
- Microenterprises providing services are exempt (fewer than 10 employees and at most €2M turnover or balance sheet) — [Irish CCPC microenterprise guidance](https://ccpc.ie/business/?p=51685); [Taylor Wessing](https://www.taylorwessing.com/en/interface/2025/accessibility/key-eu-accessibility-act-exemptions-and-the-challenges-they-pose). Some secondary sources wrongly present the thresholds as the EAA's scope, and national transposition varies (e.g. German BFSG) — [Taylor Wessing](https://www.taylorwessing.com/en/interface/2025/accessibility/key-eu-accessibility-act-exemptions-and-the-challenges-they-pose)
- EN 301 549 v4.1.1 was adopted on 24 August 2026 and published on 2 September 2026. It aligns with WCAG 2.2 A/AA and adds an EAA mapping annex (ZB). v3.2.1 (WCAG 2.1) stays the operative presumption-of-conformity standard until Official Journal citation. Expected citation dates differ: November 2026 per Level Access, 16 December 2026 per the Irish NDA — [NDA Ireland](https://nda.ie/news/en301549-published); [Davis Wright Tremaine, Sept 2026](https://www.dwt.com/insights/2026/09/european-accessibility-act-ict-standards-update); [Deque](https://www.deque.com/blog/en-301-549-v4-1-1-is-final-what-changed-what-it-means-and-what-you-should-do/); [Level Access](https://www.levelaccess.com/topics/laws-and-standards/european-union/european-accessibility-act)
- WCAG 2.2 was approved as ISO/IEC international standard (ISO/IEC 40500:2025) — [W3C news](https://www.w3.org/news/2025/web-content-accessibility-guidelines-wcag-2-2-approved-as-iso-iec-international-standard)

### Inferences
- A solo or small-team Spark Lingo likely falls under the microenterprise exemption for now, but this is fact-dependent: confirm headcount and turnover, and revisit if the business grows. Accessibility also affects Play quality and covers users with disabilities in any case, so WCAG 2.2 AA is the sensible target either way.
- Language-app specifics: every audio item needs a text equivalent (the sentence text), so audio is never the only channel. Do not use colour alone for correct and incorrect feedback. Timed exercises need a way to turn off or extend the timer (WCAG 2.2.1). Tap targets must be at least 24×24 CSS px (WCAG 2.2, 2.5.8). Drag-and-drop exercises need a single-pointer alternative (2.5.7). Set the `lang` attribute on foreign-language text so screen readers switch voices (3.1.2). Respect reduced-motion settings. In the Capacitor WebView, test with TalkBack.
- Speech or pronunciation exercises need a skip or alternative path for users who cannot speak.

### Gaps
- Android-specific accessibility requirements in Play policy (none are mandatory beyond the AccessibilityService API policy) and Google's accessibility guidelines were not fetched.
- Official Journal citation of EN 301 549 v4.1.1 is unconfirmed as of 29 November 2026.

---

## 5. Content licensing (Tatoeba text and audio, fonts, TTS)

### Takeaway
Tatoeba sentence text is CC BY 2.0 FR, with some sentences under CC0. Attribution must name Tatoeba, link to it and name the licence. Audio is licensed per contributor and can be CC BY, CC BY-SA, CC BY-NC or carry no public licence at all. For a commercial or subscription app, each audio file's licence must be checked, and NC or unlicensed audio must be excluded.

### Cited Findings
- Tatoeba text sentences default to CC BY 2.0 FR, and some are CC0 1.0 — [Tatoeba downloads](https://tatoeba.org/ca/downloads); [Tatoeba wiki (terms/licensing)](https://en.wiki.tatoeba.org/history/show-version/3365)
- Recommended attribution names Tatoeba as the source, links to tatoeba.org and names CC BY 2.0 FR. For audio, list each contributor's username and licence, e.g. "All the audio comes from Tatoeba" followed by contributors and licences — [Tatoeba wiki](https://en.wiki.tatoeba.org/history/show-version/3365)
- The audio licence is chosen by each contributor and is shown on that contributor's audio page. Licences include CC BY, CC BY-SA, CC BY-NC or no public licence. Tatoeba warns commercial projects to be careful — [Tatoeba wiki](https://en.wiki.tatoeba.org/history/show-version/3336); [Tatoeba downloads](https://tatoeba.org/ca/downloads)
- The "Sentences with audio" export lists audio IDs along with licence and attribution data. There is no bulk audio ZIP, and files are fetched one by one from `https://audio.tatoeba.org/sentences/{lang}/{id}.mp3` — [Tatoeba downloads](https://tatoeba.org/oc/downloads)

### Inferences
- Build-time gate: `scripts/build_content.mjs` (or an equivalent) should keep each sentence's ID, licence and author fields, and should drop or flag audio whose licence is NC (if the app is monetised), unlicensed, or SA (which brings share-alike duties). Show an in-app "Credits & Licences" screen listing Tatoeba, CC BY 2.0 FR and the audio contributors with their licences, and link each sentence back to its Tatoeba page where feasible.
- CC BY requires noting modifications. If sentences are edited, normalised or trimmed, say so.
- Fonts: most Google Fonts are under the SIL Open Font License, which allows bundling with attribution of the licence file. Check each bundled font's licence and ship the licence text (background, not re-verified this session).
- TTS: the Web Speech API or Android system voices are rendered on the device, so there is no redistribution. Pre-generating TTS audio files with a cloud provider or a downloaded voice model is a separate licence question (provider terms, voice-model licence). Labelling such audio "native speaker" when it is synthetic would be misleading.

### Gaps
- The current tatoeba.org Terms of Use page was not fetched directly, and the wiki pages found are historic versions.
- Font licences and specific TTS vendor terms were not researched this session.

---

## 6. AI tutor considerations (if added)

### Takeaway
EU AI Act Article 50 transparency obligations have applied since 2 August 2026. Users must be told they are interacting with an AI unless it is obvious, and AI-generated synthetic content must be machine-marked. The Digital Omnibus delayed only the 50(2) marking duty for generative systems already on the market, to 2 December 2026. Combined with the FTC's AI-washing enforcement and Google Play's AI-content policy, an AI tutor needs clear AI disclosure, truthful capability and accuracy claims, accuracy disclaimers on language feedback, and in-app reporting.

### Cited Findings
- Article 50 became generally applicable and enforceable on 2 August 2026 — [Goodwin, Aug 2026](https://www.goodwinlaw.com/en/insights/publications/2026/08/alerts-technology-dpc-eu-ai-act-transparency-obligations-now-in-force); [Ropes & Gray, Aug 2026](https://www.ropesgray.com/en/insights/viewpoints/2026/08/102nfqm/you-talkin-to-me-operationalising-the-eu-ai-acts-transparency-obligations)
- The Digital Omnibus on AI did not change Art. 50(1) (disclosing AI interaction), 50(3) or 50(4). It gave generative systems placed on the market before 2 August 2026 until 2 December 2026 for the 50(2) marking and detection duty. An earlier figure of 2 February 2027 appears to be superseded. High-risk obligations were pushed to December 2027 — [Goodwin](https://www.goodwinlaw.com/en/insights/publications/2026/08/alerts-technology-dpc-eu-ai-act-transparency-obligations-now-in-force); [Gibson Dunn](https://www.gibsondunn.com/eu-ai-act-omnibus-agreement-postponed-high-risk-deadlines-and-other-key-changes/); [Orrick](https://www.orrick.com/en/Insights/2026/05/EUs-Digital-Omnibus-on-AI-7-Key-Changes-You-Need-to-Know); [CMS](https://cms.law/en/bel/legal-updates/eu-ai-act-developments-key-political-agreement-on-the-digital-omnibus-on-ai-implementation-timeline-and-transparency-consultation)
- The Commission's AI Act Explorer flags Article 50 as amended by the Omnibus without yet showing the updated text — [Goodwin](https://www.goodwinlaw.com/en/insights/publications/2026/08/alerts-technology-dpc-eu-ai-act-transparency-obligations-now-in-force)
- Google Play requires in-app reporting for generative AI chatbots and content generators — [Play Console Help: AI-Generated Content](https://support.google.com/googleplay/android-developer/answer/14094294)
- The FTC treats unsupported AI accuracy or capability claims as deceptive (Workado, Air AI) — [Benesch](https://www.beneschlaw.com/insight/one-year-in-ftcs-operation-ai-comply-continues-under-new-administration-signaling-enduring-enforcement-focus/); [DLA Piper](https://www.dlapiper.com/en/insights/publications/2025/08/ftcs-latest-ai-washing-case)

### Inferences
- An AI tutor needs: a persistent "AI tutor" label and a first-use disclosure (Art. 50(1)); an accuracy caveat ("AI feedback can be wrong; check with the sentence source"); machine-readable marking of any generated audio or images (Art. 50(2)); a "report this response" control (Play); teen-appropriate safety filtering; and no claims of "native-level accuracy" or "certified" pronunciation scoring without validation data.
- Education uses that *evaluate learning outcomes* can be high-risk under AI Act Annex III(3). Those obligations are now postponed to December 2027, but if the AI tutor's scores determine certification or placement, check whether this applies. Informal practice feedback in a consumer app is probably outside it.
- A pronunciation score, AI-based or not, must come from a real speech-assessment method, and the UI should say what it measures and its limits. "AI" may be used only where a model actually runs.

### Gaps
- The Official Journal text of the Digital Omnibus on AI was not fetched, so dates rest on law-firm summaries. The Commission's Art. 50 Code of Practice and guidelines (consultation status) were not verified.
- No source was found that applies Annex III(3) specifically to consumer language-learning apps.

---

## Consolidated checklist (derived from the findings above)

**Remove and replace fake elements (immediate)**
- [ ] Streak shows only real consecutive-day activity computed from local data, with no seeded or default values. Mitigations such as streak freezes are honest and disclosed. (FTC §5 / UCPD)
- [ ] Remove pronunciation scores unless they are produced by a real assessment, with a "what this measures" note. (Workado analogy)
- [ ] "AI" labels appear only on features that actually run a model. (FTC AI Comply)
- [ ] No fake social proof, learner counts, testimonials, ratings or "X% of learners" figures. (FTC dark-patterns report; UCPD Annex I)
- [ ] No fake urgency or scarcity (countdowns, "offer ends"). Notifications carry no guilt or shame copy, especially for teens. (FTC; ICO Std 13; DFA direction)
- [ ] Update store listing screenshots and descriptions to match the real feature set. (Play metadata/misleading claims, to be verified)
- [ ] Keep an internal changelog of removed fabricated features.

**Google Play**
- [ ] targetSdk 36. (Play, from 31 Aug 2026)
- [ ] Data safety form matches reality (on-device only, or list every off-device flow including SDKs and audio CDN).
- [ ] Target audience declared honestly. If under-13s are included: Families policy plus a neutral age screen.
- [ ] Before accounts launch: in-app account deletion plus a web deletion link.
- [ ] Before subscriptions launch: explicit price, period, renewal and trial terms, plus a manage/cancel link in settings.
- [ ] Before AI tutor launch: in-app report or flag control.

**Privacy and children**
- [ ] Keep the local-first default and no third-party analytics or ads. High-privacy defaults. (ICO Children's Code)
- [ ] If asking age: neutral age gate, no pre-selected older ages. (ICO Std 13; Play)
- [ ] Before sync or AI: privacy policy update, legal basis, GDPR Art. 8 age handling, DPIA, written security program (COPPA if under-13s are knowingly served).

**Accessibility**
- [ ] WCAG 2.2 AA (EN 301 549 v4.1.1 alignment): text alternatives for audio, `lang` on foreign text, no colour-only feedback, adjustable timers, 24px targets, drag alternatives, TalkBack test.
- [ ] Confirm microenterprise status under the EAA and record the assessment.

**Licensing**
- [ ] Credits screen: Tatoeba, link, CC BY 2.0 FR, modification note.
- [ ] Per-audio licence filter that excludes NC and unlicensed audio if monetised, plus a contributor and licence list.
- [ ] Bundle font licence files. Check TTS and voice terms before shipping pre-generated audio.

**Subscriptions (future)**
- [ ] Same-medium, simple cancellation. Clear disclosure. Trial-end reminder. DMCC cooling-off from January 2027 (expected). California and other state ARLs. No retention mazes. (ROSCA; Amazon order; Play)

**AI tutor (future)**
- [ ] AI interaction disclosure (Art. 50(1), in force). Marking of synthetic audio or images (Art. 50(2)). Accuracy disclaimer. No unsupported accuracy claims. Teen safety filtering. Report button.
