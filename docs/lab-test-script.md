# Lab computer test script (stage 17)

This script checks the site and the web app on the school lab computers: which browser and version, how long things take to load, and whether the app works offline. An adult runs it at the school. Who runs it, and when, is Ryan's decision, and so is any authorization the school needs. Plan item: `docs/plano/etapa-17-site-e-web.md`. Record the results in the memory (`docs/memoria/`), as the stage's done criterion asks.

For screen readers, use `docs/accessibility/manual-script.md`. This script covers only a short keyboard check.

## Before the visit

These are open, and the run needs them settled:

- **An address to open.** Hosting waits for decision 12. The offline copy only works over HTTPS (or on `localhost`, the computer itself). Over plain HTTP on the school network, the app loads but never works offline. Ryan chooses between a temporary private preview address and waiting for the real host.
- **A build with `CONTENT_BASE_URL`,** so a module can be downloaded (`docs/web.md`).
- **A way in.**
  - If the build is connected to a Supabase project, use the code of a test class created from a teacher account.
  - Otherwise, use the build's simulated entry.
  - Use a test nickname such as "Teste 1", never a student's name.

Ask the school's IT staff beforehand, and write the answers down:

- Does the lab wipe the browser data at logout or restart (for example with restore-on-reboot software)?
- Is there a proxy or content filter, and does it block the address, the content origin or the Supabase project?
- Which browsers are installed, and are they kept up to date?
- Do students use the same computer in different classes, or with a different student in the next class?
- May the tester unplug the network cable or turn off the Wi-Fi?

## What to record for each computer

| Item | How to find it |
|---|---|
| Label | The lab's number for the computer, not a person's name |
| System and version | Windows: run `winver`. Linux: the system's "About" window. ChromeOS: Settings > About ChromeOS |
| Processor, memory (RAM), free disk | Windows: Settings > System > About, and File Explorer > This PC |
| Screen resolution and scale | The system's display settings |
| Browser and version | Chrome: `chrome://version`. Edge: `edge://version`. Firefox: menu > Help > About Firefox |
| Other browsers installed | The Start menu or the app list |
| Network | Cable or Wi-Fi, and whether other computers were using it at the time |
| Browser data wiped at logout or restart | The IT staff's answer, then step 5 |
| Screen reader installed | NVDA or another one, with its version |

## Steps

Mark each step **OK**, **Problem** or **Blocker**, and write down what happened. A blocker is anything that stops a student from using the app on that computer. Use a stopwatch or a phone for times. Screenshots of the screen help; never photograph students.

### 1. Site

1. Open the address. Time it from pressing Enter until the page is fully shown.
2. Open the teacher guide and the privacy page from the menu. On the privacy page, the table scrolls sideways on its own, not the whole page.
3. Zoom the browser to 200% (Ctrl and +). Text must not be cut or overlap, and only the privacy table may scroll sideways.

### 2. App, first visit (online)

1. Close every tab of the app. Open `<address>/app/`. Time it from pressing Enter until "Entrar na turma" appears, and note what is shown meanwhile (a blank page, for instance).
2. If nothing appears after 3 minutes, mark a blocker. Press F12, open "Console", and take a screenshot of any red lines.
3. Enter with the test code and the test nickname.
4. Download one module. Write down the size shown in "Baixar (size)" and time the download.
5. Open a lesson. Text must be readable and images must show. Play the narration if the computer has speakers or headphones.
6. Answer the challenges up to the end of the lesson.
7. Leave the app open for 5 minutes, so it can finish saving its offline copy. The app shows no notice when that ends (an open question in the PR that added the offline copy).
   - To check it in Chrome or Edge: press F12, open "Application", then "Cache storage". A cache whose name starts with `app-shell|` holds the copy.
   - It is complete when the app opens offline in step 3.

### 3. App offline

1. Close the whole browser.
2. Disconnect the network (unplug the cable or turn off the Wi-Fi).
3. Open the browser and `<address>/app/`. Time it until the trail appears. Expected: the app opens, the test student is still in, and the downloaded module and its lessons open.
4. Do another lesson offline, with its narration and challenges. Expected: it works the same as online, and the points appear at the end.
5. Reconnect the network and go back to the app. Expected: the offline lesson reaches the server. If there is a teacher account, the class screen shows it on another device. Do not project the class screen in the lab (RN-39).

### 4. A second visit, later

1. Restart the computer, or log out and in again as the lab's usual user.
2. With the network off, open `<address>/app/`. Expected: the app opens offline, unless the lab wipes the browser data. If it does not open, write that down; it means every class needs an online first visit on each computer (`docs/web.md`, "Limits").
3. If possible, repeat this on another day, after the lab's usual routine (updates, cleanup).

### 5. Another student on the same computer

1. With the test student still in, tap "Sair" on "Trilha", then "Sair" in the dialog. Expected: the entry screen, with no trail, nickname or progress of the test student.
2. With the network off, do a lesson, then "Sair". Expected: the warning "Progresso não enviado"; "Cancelar" keeps the student, and "Sair mesmo assim" goes to the entry screen.
3. Enter again with the same test nickname. Expected: the app refuses it and says to ask the teacher, who must allow a change of device (RN-51). After the teacher does, the same nickname gets its progress back.
4. Write down whether students remember to tap "Sair" at the end of a class, and how long the teacher spends allowing changes of device at the start of the next one.

### 6. Keyboard

1. Reload the app. Press Tab once and then Enter, to turn on the "Enable accessibility" button that Flutter adds.
2. Move through the entry screen (or the trail) with Tab and Shift+Tab, and activate with Enter or Space. Every control must be reachable, with a visible focus.

### 7. Teacher's computer (optional)

If the teacher will use a lab computer or the projector computer, test the teacher's sign-in there only with the teacher present. Whether a teacher session should stay signed in on a shared computer is still open (#76), so just record what happens after the browser is closed and opened again.

## Results table

Copy one row per computer.

| Label | System | Browser and version | Site load (s) | App first visit (s) | Module size and download (s) | Offline open (s) | Still offline after restart | Steps with Problem or Blocker |
|---|---|---|---|---|---|---|---|---|
| | | | | | | | | |

Also record the date, the tester, the app build (the commit) and the address used.

## After the run

1. Delete the test class (teacher screen > the class > delete), so no test data is left on the server. Clear the browser data for the address on each computer, so the test student is not left behind.
2. Write the results and the IT staff's answers into a stage 17 lab report in `docs/memoria/`, and update the plan item.
3. Every blocker becomes an open item for Ryan in `docs/memoria/README.md`.
