# Inclusão Digital (TCC 2.0) — product questions

> Source of truth: the document "Inclusão Digital (TCC 2.0) — questões de produto" (product questions) in Claude (https://claude.ai/artifact/QB36niKCDw3Y1SRpR2irHk), revision 11, copied to the repository on 04/12/2026 and translated to English on 02/01/2027. Product changes are made there, or here with a notice in `docs/memoria/README.md`.

The final version of the TCC's computing education app: a new layout, code rewritten in Flutter and publication on the web, the App Store and Google Play, ready to be used by public schools.

## Idea and differentiator

The final version turns a TCC prototype, already used by real students, into a published product: the same purpose, with expanded content, in an app that runs on the web, on Android and on the iPhone.

**What changes compared with the TCC**

- **Layout:** a new, accessible design system, designed in Figma and carried into the code as components.
- **Code:** Flutter with Clean Architecture, widget and layout tests, and CI publishing to the stores.
- **Content:** the three modules revised, and new modules aligned with BNCC Computação.
- **Use at school:** a teacher role, with classes and progress tracking.
- **Publication:** App Store, Google Play and web.

**Why it fits the portfolio**

- It is the only mobile piece published in a store, and it shows UI/UX, which is on your résumé but has no recent proof.
- It already has a history of real use, with students of Escola Monsenhor Seckler, in Porto Feliz.
- It connects with the other projects: a digital scams module can reuse the detector's catalog, and the audio narration comes from your experience with TTS.
- **Cost to consider:** Flutter is a new stack for you. The gain is showing breadth; the price is the learning curve (decision 2).

## Starting point

The TCC already solved the hardest part to validate: real students used the app in a public school. The final version reuses the purpose and the content, not the code.

| Item | TCC version (Feb. 2024) |
|---|---|
| Goal | Teach computing fundamentals with gamification |
| Content | História da Computação (History of Computing), História da Internet (History of the Internet) and Arquitetura de Computadores (Computer Architecture) |
| Stack | React, Node.js with Express and MongoDB |
| Real use | High school students of Escola Monsenhor Seckler, in Porto Feliz (SP) |
| Code | [computer-education-for-teenagers-app](https://github.com/Ryan-R-C/computer-education-for-teenagers-app) |

This table comes from your résumé: GitHub limited access and I could not read the repository. The first step of the implementation is an inventory of the current version: screens, questions, scoring rules and stored data.

**Something similar already exists:** [BNCC+](https://www.bdm.ufpa.br/bitstreams/3431a758-232c-4ab2-a8fa-161fe29dc3fe/download), a UFPA work built in Flutter to support teaching the BNCC Computação axes in public schools. It is worth reading before designing the content, to learn from their usability evaluation and to stand apart from it.

## Audience and context of use

The app has to work in the public school's worst case: an entry-level phone, an old computer in the lab and an internet connection that drops.

- **Students:** high school, usually 15 to 17 years old. They are minors, so the rules in the privacy section apply.
- **Teachers:** create the class, choose the modules, follow the progress and use the app in class, including projected.
- **Devices and network:**
  - entry-level Android phones with little storage: the app has to be light;
  - lab computers with old browsers: the web version needs a plan for them (architecture section);
  - unstable internet: after the first access, everything works offline and progress syncs when the network comes back.
- **Accessibility:** screen reader, text that grows without breaking the layout, good contrast, nothing that depends on color alone, audio narration and plain language. Digital inclusion that excludes people who see poorly or read with difficulty is not inclusion.

## Content

Aligning the content with BNCC Computação is what makes a school adopt the app, rather than just find it pretty. The standard was made official by Parecer CNE/CEB nº 2/2022 (opinion) and Resolução CNE/CEB nº 1/2022 (resolution) and is organized into three axes: Computational Thinking (Pensamento Computacional), Digital World (Mundo Digital) and Digital Culture (Cultura Digital) ([Nova Escola](https://novaescola.org.br/bncc/conteudo/9/cultura-digital-tambem-e-competencia-presente-na-bncc)). School systems are adapting their curricula now, as documents from [São Paulo](https://acervodigital.sme.prefeitura.sp.gov.br/wp-content/uploads/2025/11/Diretrizes-complementares-para-a-implementacao-da-educacao-digital-e-computacao.pdf) and [Belo Horizonte](https://prefeitura.pbh.gov.br/sites/default/files/estrutura-de-governo/educacao/2026/resolucao-001-de-2026.pdf) show.

| Module | BNCC Computação axis | Status |
|---|---|---|
| História da Computação (History of Computing) | Digital Culture | Revise |
| História da Internet (History of the Internet) | Digital World and Digital Culture | Revise |
| Arquitetura de Computadores (Computer Architecture) | Digital World | Revise |
| Pensamento computacional (Computational thinking): breaking problems down, finding patterns and building algorithms in challenges | Computational Thinking | New |
| Como a internet e os dados funcionam (How the internet and data work): networks, the cloud and where your data lives | Digital World | New |
| Segurança digital e golpes (Digital security and scams), with the detector's catalog | Digital Culture | New |
| IA no dia a dia (AI in everyday life): what it is, where it gets things wrong and how to recognize fake content | Digital World and Digital Culture | New |

The mapping is a proposal. Before writing each module, check the high school skills in the official document and validate with a teacher.

**Content as data:** each module is a set of versioned files (lessons, challenges, glossary and audio), separate from the code. A new module does not require a new version of the app, and a teacher can propose corrections.

## Experience and layout

Gamification rewards learning and never holds attention through anxiety. That is a design choice and, for minors, also a legal requirement.

**Healthy gamification**

| Use | Do not use |
|---|---|
| Points and levels per completed lesson | Random reward boxes (ECA Digital forbids them) |
| Medals for clear achievements ("terminou o módulo de Internet", finished the Internet module) | A daily streak that punishes those who miss a day |
| A visual progress trail per module | Public individual ranking |
| Class challenges, with a group goal | Purchases, ads or virtual coins |

**Design system**

- Color, typography and spacing tokens defined in Figma and mirrored in the code, with a light and a dark theme.
- Own components (lesson card, challenge, medal, progress bar) documented in a catalog.
- Original illustrations, with diverse characters.

**Accessibility**

- A screen reader description on every interactive element.
- Large touch targets, text that grows without breaking screens, and adequate contrast.
- Audio narration of each lesson, generated in advance and downloaded with the module, so it works offline and with no per-use cost.
- A simplified reading mode, with short sentences.

**Offline**

The student downloads the whole module at once, for example on the school's Wi-Fi. Lessons, challenges and audio work without internet, and progress syncs when the network comes back.

## Architecture and code in Flutter

A single Flutter codebase serves Android, iPhone and web, with the domain in pure Dart at the center and the content outside the app.

> Diagram in the original document: app architecture · 3 platforms, 3 layers, content and backend separate.  
> Android, iPhone (iOS) and web (at /app) use a single Flutter codebase, in three layers (presentation: screens, design system and state with Riverpod; domain: lessons, challenges, medals and progress in pure Dart; data: repositories, local database and sync queue). Outside the app: versioned content packages (downloaded once per module) and the backend (in the diagram, "API em Python (FastAPI)" (Python API) with PostgreSQL and access per class; see decision 4, which recommends Supabase).

The domain knows neither Flutter nor the database, so the scoring, medal and progress rules are tested in isolation.

**Layers and patterns**

- Clean Architecture organized by feature (lessons, challenges, class), with dependencies pointing to the domain.
- A local database for progress and downloaded content, with a sync queue. In a conflict, the greater progress wins, because progress does not go backwards.
- The design system as a separate package inside the repository.

**Tests and delivery**

- Unit tests of the domain and widget tests of the screens.
- Layout tests with reference images (golden tests), which catch any unintended visual change.
- Accessibility guidelines inside the tests: contrast and touch target size.
- Integration tests on the main flows and CI on GitHub Actions, with macOS for the iPhone build.

**Flutter's limits on the web**

- **Accessibility:** it is Flutter's biggest gap on the web; screen readers behave inconsistently with content drawn on a canvas ([Softaims](https://softaims.com/blog/flutter-web-desktop-production-ready-2026)). For an inclusion app, the web needs specific testing with a screen reader, and the guaranteed accessible path is the app on the phone.
- **Loading:** the initial bundle is between 1.5 and 2 MB compressed in JavaScript mode, and WebAssembly mode only works in recent browsers (Chrome 119+, Firefox 120+, Safari 18+) ([Softaims](https://softaims.com/blog/flutter-web-desktop-production-ready-2026)). The lab computers need to be tested early, with caching after the first access.
- **Google Search:** Flutter is not suited to content pages. The presentation, the teacher's guide and the privacy policy live on an HTML site, and the app lives at /app.

## Privacy and rules for minors

The simplest way to comply with the rules for minors is to not need the students' personal data.

**What the law requires now**

- ECA Digital (Lei nº 15.211/2025) has been in force since 17 March 2026 ([Machado Meyer](https://www.machadomeyer.com.br/images/ebooks/Factsheet_ECA_Digital.pdf)).
- Platforms used by minors need age verification and parental controls ([Congresso em Foco](https://www.congressoemfoco.com.br/noticia/117235/eca-digital-entra-em-vigor-o-que-muda-com-a-nova-lei)). The law also forbids reward boxes ([Conjur](https://www.conjur.com.br/?p=867279)).
- ANPD enforces the law ([Conjur](https://www.conjur.com.br/?p=893305)), and fines reach R$ 50 million per violation ([Olhar Digital](https://olhardigital.com.br/2026/03/16/internet-e-redes-sociais/eca-digital-comeca-a-valer-na-terca-feira-17-saiba-o-que-muda-nas-redes/)).
- LGPD requires teenagers' data to be processed in their best interest.

**Design decisions**

1. **No personal sign-up for students.** They enter with the class code and a nickname. No email, phone number, photo or date of birth.
2. **No social features.** No chat, public profile or student content visible to other students.
3. **No ads, purchases or third-party analytics tools.**
4. **The teacher is the responsible adult in the app.** The teacher has an account and follows the class, and the school informs the parents or guardians before use.
5. **Data with a deadline.** Progress is stored per class and deleted at the end of the school year, or earlier if the school asks.

Since the app has no inappropriate content and no social features, the heaviest requirements probably do not apply. But that depends on ANPD's rules and needs validation by someone from the legal field before launch; I am not a lawyer.

**Stores:** Apple asks for the age rating and the privacy information; Google asks for the content rating and the data safety section ([FlutterFlow Docs](https://docs.flutterflow.io/ffx/store-requirements)). Both require a published privacy policy.

## Launch

Publishing costs little in money and more in time: Google requires two weeks of closed testing before the first publication.

| Channel | Cost | What it requires |
|---|---|---|
| App Store | US$ 99 a year ([Magora](https://magora-systems.com/apple-developer-fee/)). Apple waives the fee for qualifying nonprofits, schools and public bodies ([Choicely](https://www.choicely.com/tutorials/how-much-does-it-cost-to-publish-an-app)) | A Mac or CI with macOS to build; TestFlight for the beta; Apple's review |
| Google Play | US$ 25, one time only ([Magora](https://magora-systems.com/apple-developer-fee/)) | A new personal account needs closed testing with at least 12 testers for 14 days in a row ([Google](https://support.google.com/googleplay/android-developer/answer/14151465)). An organization account is exempt, but requires a D-U-N-S number ([Choicely](https://www.choicely.com/blog/google-play-12-tester-rule)) |
| Web | Static hosting, with a free tier on several services | An HTML site with the presentation, the teacher's guide and the privacy policy; the Flutter app at /app |

**Google's 12 testers** must be adults (teachers, colleagues and family), not underage students. The pilot with students comes later, with the school.

**Steps**

1. Closed beta: TestFlight and Google Play closed testing, with the 12 testers.
2. Pilot with one class, with the school's authorization.
3. Fixes based on the pilot.
4. Publication in the stores and on the web.
5. Case study with the pilot's results.

## Blocking decisions

Twelve decisions hold up everything else. Decision 2 already has your preference (Flutter); the options stay on record so the README can explain the choice.

| # | Decision | Options | Recommendation | Status |
|---|---|---|---|---|
| 1 | Goal | Portfolio only · product for schools · both | Portfolio with a real pilot at a school, with no commitment to long-term support | Closed on 04/12/2026, as recommended |
| 2 | Technology | Flutter · React Native (Expo) · PWA | Flutter, as you proposed: one codebase for the three platforms and a new stack in the portfolio. React Native would build on your React; a PWA would be cheaper, but without stores | Closed on 04/12/2026: Flutter |
| 3 | State management | Riverpod · Bloc | Riverpod: less repeated code and easy to test | Closed on 04/12/2026: Riverpod |
| 4 | Backend | Current Node and MongoDB · Supabase · Firebase | Supabase: PostgreSQL with per-class rules in the database and teacher sign-in ready to use. The backend is small, so the effort goes into the app | Closed on 04/12/2026: Supabase, with anonymous student entry linked to the class. The diagram in the architecture section (FastAPI) is out of date |
| 5 | Student account | Sign-up with email · class code and nickname · no account | Class code and nickname | Closed on 04/12/2026: class code and nickname |
| 6 | Content at launch | Only the 3 modules · the 3 plus 4 new ones · full curriculum | The 3 revised and the 4 new ones | Closed on 04/12/2026, with a cut: the 3 revised and 2 new ones (computational thinking; security and scams). "Como a internet e os dados funcionam" (How the internet and data work) and "IA no dia a dia" (AI in everyday life) come after launch |
| 7 | AI | No AI · tutor restricted to the content · AI for the author only | AI on the author's side only (drafts of challenges and narration, reviewed by you). A tutor for students only in a second version, after legal review | Closed on 04/12/2026: AI on the author's side only, always with human review |
| 8 | Teacher dashboard | No dashboard · separate dashboard · teacher role in the app itself | Teacher role in the app itself, on the web too | Closed on 04/12/2026: teacher role in the app itself, on the web too |
| 9 | Offline | Always online · offline after the module download | Offline after the module download | Closed on 04/12/2026: offline after the module download |
| 10 | Platforms at launch | Web and Android · web, Android and iOS | Web and Android first (one-time fee, no Mac); iOS next | Closed on 04/12/2026: web and Android first; iOS later |
| 11 | Store account | Personal · the school's or a partner NGO's | Personal on Google Play; on iOS, look into a partnership that allows the fee waiver | Closed on 04/12/2026: personal on Google Play; iOS through a partnership. Accounts and payment stay with Ryan in the beta stage |
| 12 | Name | Inclusão Digital · Bit a Bit · Trilha Digital | Bit a Bit: short, easy to remember and speaks of learning little by little | Postponed on 04/12/2026: "Bit a Bit" and "Trilha Digital" have conflicts (see `docs/memoria/etapa-01.md`). Choose before the logo (stage 2) and at the latest before stage 17 |

## Evaluation

The headline is about learning, not downloads: how much the students of a real class improved between the pre-test and the post-test, in an app that works offline on an entry-level phone.

- **Learning:** short pre- and post-tests per module, compared per class, only in aggregate numbers.
- **Usage:** modules completed, time per lesson and at which lesson students give up, to find the weak lessons.
- **Accessibility:** automated contrast and touch target tests, plus a manual round with TalkBack, VoiceOver and a screen reader on the web.
- **Performance:** app size, startup time on an entry-level phone and web load time on a lab computer.
- **Teachers:** a short interview after the pilot.
- **Ethics:** pilot only with the school's authorization and notice to the parents or guardians, publishing only aggregate data.

## Implementation order

1. Inventory of the TCC version and closing of the decisions.
2. Design system and prototype in Figma, with a quick test with a few students, mediated by the school.
3. The content-as-data format and migration of the three modules.
4. Flutter app: domain, offline data and content packages.
5. Screens, gamification and narration.
6. Accessibility and tests (widget, layout and accessibility guidelines).
7. Teacher role, classes and sync.
8. Web: HTML site and app at /app, tested on the lab computers.
9. Closed beta, with the 12 Google Play testers and TestFlight.
10. Pilot with one class, and fixes.
11. Publication, case study and post.

**Out of scope for now:** AI tutor for students, chat, public ranking, purchases and other languages.

## Sources

- [BNCC Computação: the three axes (Nova Escola)](https://novaescola.org.br/bncc/conteudo/9/cultura-digital-tambem-e-competencia-presente-na-bncc)
- [Digital education and computing guidelines (SME São Paulo)](https://acervodigital.sme.prefeitura.sp.gov.br/wp-content/uploads/2025/11/Diretrizes-complementares-para-a-implementacao-da-educacao-digital-e-computacao.pdf)
- [Resolution 001/2026 (Belo Horizonte City Hall)](https://prefeitura.pbh.gov.br/sites/default/files/estrutura-de-governo/educacao/2026/resolucao-001-de-2026.pdf)
- [BNCC+, a Flutter app for BNCC Computação (UFPA)](https://www.bdm.ufpa.br/bitstreams/3431a758-232c-4ab2-a8fa-161fe29dc3fe/download)
- [ECA Digital: factsheet (Machado Meyer)](https://www.machadomeyer.com.br/images/ebooks/Factsheet_ECA_Digital.pdf)
- [ECA Digital comes into force (Congresso em Foco)](https://www.congressoemfoco.com.br/noticia/117235/eca-digital-entra-em-vigor-o-que-muda-com-a-nova-lei)
- [ECA Digital and electronic games (Conjur)](https://www.conjur.com.br/?p=867279)
- [ANPD and ECA Digital penalties (Conjur)](https://www.conjur.com.br/?p=893305)
- [ECA Digital fines (Olhar Digital)](https://olhardigital.com.br/2026/03/16/internet-e-redes-sociais/eca-digital-comeca-a-valer-na-terca-feira-17-saiba-o-que-muda-nas-redes/)
- [Store requirements (FlutterFlow Docs)](https://docs.flutterflow.io/ffx/store-requirements)
- [Apple and Google fees (Magora)](https://magora-systems.com/apple-developer-fee/)
- [Cost of publishing and Apple's waiver (Choicely)](https://www.choicely.com/tutorials/how-much-does-it-cost-to-publish-an-app)
- [Closed testing for new personal accounts (Google)](https://support.google.com/googleplay/android-developer/answer/14151465)
- [The 12-tester rule and organization accounts (Choicely)](https://www.choicely.com/blog/google-play-12-tester-rule)
- [Flutter on the web in 2026 (Softaims)](https://softaims.com/blog/flutter-web-desktop-production-ready-2026)
- [WebAssembly support (Flutter documentation)](https://docs.flutter.dev/to/wasm)
