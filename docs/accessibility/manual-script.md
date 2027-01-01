# Manual accessibility script (stage 12)

Automated tests check contrast, touch targets, labels and layout at 200% text, but not how the app *sounds* or whether it can be used without seeing the screen. This script is run by a person with a screen reader on, before the closed beta (stage 19) and after any big change to a screen. Plan item: `docs/plano/etapa-12-acessibilidade-e-testes.md` (it names `docs/acessibilidade/roteiro-manual.md`; the file is in English per rule 7 of `CLAUDE.md`).

Who runs it, and on which phone and lab computer, is still Ryan's decision (see `docs/STATUS.md`).

## Setup

Record on each run: date, person, device model, Android or Windows version, screen reader and version, browser and version, and the app build (commit).

- **Android (main target):** an entry-level phone if possible. Turn on TalkBack (Settings > Accessibility > TalkBack). Swipe right or left to move, double-tap to activate, two-finger swipe to scroll.
- **Web, lab computer:** Windows with NVDA (free) and Chrome or Firefox. Flutter web turns on its accessibility tree only after the hidden **"Enable accessibility"** button is activated: press Tab once after the page loads and then Enter. Note whether NVDA finds that button.
- **Web, optional:** ChromeVox on a Chromebook.
- Use a module that is already downloaded, so the run also works offline, and a class code from the teacher (or the simulated entry until stage 14).

## Steps

For each step, write in the table below what the screen reader said, and mark it **OK**, **Problem** or **Blocker**. A blocker is anything that stops the task without sight.

### 1. Entry
1. Open the app. Expect focus on the title "Entrar na turma", then the short explanation.
2. Move to "Código da turma". Expect the label, the hint "ABC-234" and the help text about the hyphen.
3. Type a wrong code and tap "Entrar". Expect the error to be read without moving focus by hand (for example "Não achamos uma turma com esse código…").
4. Move to "Seu apelido", type one letter and tap "Entrar". Expect "O apelido precisa ter pelo menos 2 caracteres."
5. Enter with a valid code and nickname.

### 2. Trail and download
1. Expect "Trilha" as the selected tab, then "Nível N · P pontos" and the progress to the next level ("Faltam … pontos para o nível …", or "Falta 1 ponto…").
2. Move through the modules. Each one says its title and state: "Para baixar · size" with "Baixar (size)", or "Baixado · X de Y …" with "Continuar" or "Rever lições".
3. Start a download ("Baixar (size)"). Expect "Baixando "title"…" and progress to be announced, and the end of the download to be announced too.
4. Turn on airplane mode and try another download. Expect "Sem internet agora. O que já foi baixado fica guardado. …" to be read, and a "Tentar de novo" button.

### 3. Module
1. Open a downloaded module. Expect the title, then the lessons in order.
2. Each lesson says its state: the next one "Próxima lição · toque para começar", a done one "Melhor resultado: X de Y …" and "Toque para refazer", a locked one "Conclua "title" para abrir".

### 4. Lesson
1. Open a lesson. Expect the lesson title read as a heading, then the paragraphs in order.
2. Images: expect the description (alt text), not the file name; the credit line is read after it.
3. Glossary: activate a highlighted term. Expect the sheet "Glossário" to open with focus inside it, the term and its meaning, and "Fechar". After closing, focus goes back to the term.
4. Switch on "Leitura simplificada" ("Frases mais curtas"). Expect the switch state to be read, and the text to change.

### 5. Narration
1. Activate "Ouvir narração". Expect the button to become "Pausar" and the position "m:ss de m:ss".
2. Check that the narration and TalkBack can be told apart: does TalkBack talk over the audio when moving focus?
3. "Pausar", then "Continuar"; change "Velocidade: 1x" through 1,25x, 1,5x and 0,75x.
4. Let it play to the end. Expect "Você ouviu a narração até o fim." and the button "Ouvir de novo".
5. In airplane mode, the narration of a downloaded module still plays.

### 6. Challenges
1. "Começar os desafios". Expect "Pergunta N de M".
2. **Multiple choice:** choose an option, "Confirmar". Expect "Certo" or "Ainda não" and the explanation to be read without moving focus; after a miss, "Resposta certa: …".
3. **Order the words** ("Toque nas palavras na ordem certa…"): build the answer under "Sua resposta" and remove a word with "Toque para tirar". This is the hardest one without sight: note how long it takes.
4. **Image options:** each option is read by its description.
5. "Próxima" and, on the last question, "Ver resultado".

### 7. Lesson end, Medals, Reading
1. End: expect "Lição concluída!" or "Quase lá! Tente de novo.", "Você acertou X de Y", the points and the level. Then "Próxima lição", "Refazer a lição" and "Voltar ao módulo".
2. "Medalhas" tab: each medal says its description (for example "Ouvir a narração de uma lição até o fim") and whether it was earned; "Meta da turma" says "Quando o professor criar uma meta, a barra da turma aparece aqui."
3. "Leitura" tab: the reading settings are read with their states.
4. Moving between tabs says which tab is selected.

### 8. Sair
1. On "Trilha", move to "Sair". Activate it. Expect the dialog "Sair da turma?" to be read with its text, then "Cancelar" and "Sair".
2. "Cancelar" closes it and focus goes back to "Sair".
3. In airplane mode, after a lesson: "Sair". Expect "Enviando seu progresso…" to be read, then the dialog "Progresso não enviado" with "Cancelar" and "Sair mesmo assim". Choose "Cancelar".
4. With the network on: "Sair", then "Sair". Expect the entry screen, read from the title.

### 9. Large text, dark theme and color
Repeat steps 2, 4, 6 and 8 with:
1. The largest font size on the phone (and display size), checking that nothing is cut or overlaps.
2. The dark theme.
3. Grayscale (Android: Settings > Accessibility > Color correction > Grayscale): right and wrong answers must still be clear without color.
4. Web only: keyboard alone (Tab, Shift+Tab, Enter, Space, Esc on the glossary sheet), with a visible focus.

## Results

Copy this table for each run.

| Step | What was said or seen | OK / Problem / Blocker | Notes |
|---|---|---|---|
| 1.1 | | | |
| 1.2 | | | |
| … | | | |

## After the run

- Write the date, device and the blockers in `docs/memoria/etapa-12.md`.
- Open one issue per Problem or Blocker, with the step number and the device.
- A blocker must be fixed before the closed beta (stage 19).
