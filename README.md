<h1 align="center">rmai</h1>
<p align="center"><b>Handwrite a question. Tap the corner. Get the answer on the page.</b><br>
An AI assistant for the reMarkable 2 and Paper Pro that writes and draws its answers with the pen.</p>
<p align="center">
<a href="../../releases/latest"><img alt="Release" src="https://img.shields.io/github/v/release/subhransusekhar/rmai-release"></a>
<img alt="Device" src="https://img.shields.io/badge/device-reMarkable%202%20%7C%20Paper%20Pro-black">
<img alt="Firmware" src="https://img.shields.io/badge/firmware-3.29-blue">
<img alt="Size" src="https://img.shields.io/badge/binary-~5%20MB-green">
</p>

---

## Contents
- [Features](#features)
- [What you need](#what-you-need)
- [Install](#install-5-minutes)
- [Use](#use)
- [Settings](#settings)
- [Firmware updates](#firmware-updates)
- [Troubleshooting](#troubleshooting)
- [FAQ](#faq)
- [Uninstall](#uninstall)
- [Privacy](#privacy)

## Features
- Works with **Anthropic (Claude), OpenAI, OpenRouter, Gemini** or any OpenAI-compatible server. You bring your own API key.
- Answers about **today's date, the time, the weather and current events** (web search).
- One small program (about 5 MB). No changes to the reMarkable software: it reads the screen and uses the pen like you do.
- Real notation in handwriting: x², H₂O, Ca²⁺, Greek letters, → ⇌ ∫ ∑ √.
- Long answers continue on a new page automatically; follow-up questions remember the page.
- Your choice of handwriting font, size and line spacing.
- Works on different screen sizes: the tablet model is detected automatically and every size can be set in the settings.

This repository contains the prebuilt program (attached to each [release](../../releases)), the installer and setup files. No programming tools are needed.

## What you need

| | |
|---|---|
| Tablet | **reMarkable 2** or **Paper Pro Move**, tested on firmware 3.29. **Paper Pro** should work but is untested. reMarkable 1 is not supported. |
| Computer | Mac, Linux or Windows (WSL) with `ssh` and `scp` (built in on Mac and Linux) |
| AI account | An API key with a model that understands images and tool calls. Recommended: Anthropic `claude-sonnet-5-5` |
| Connection | USB cable (the tablet is then at `10.11.99.1`) or the tablet's Wi-Fi address |

## Install (5 minutes)

**1. Find the tablet's SSH password.** On the tablet: Settings → Help → Copyrights and licenses. The password is at the bottom of the "GPLv3 Compliance" section. Connect the USB cable.

**2. Optional, so you aren't asked for the password every time:**
```sh
ssh-copy-id root@10.11.99.1
```

**3. Download this repository** (green "Code" button → Download ZIP, then unzip), or:
```sh
git clone https://github.com/subhransusekhar/rmai-release.git && cd rmai-release
```
Download the program from the [latest release](../../releases/latest) into the same folder: `rmai` for the reMarkable 2, `rmai-arm64` for the Paper Pro and Paper Pro Move. `install.sh` checks which tablet is connected and downloads the right one if it is missing.

**4. Make your settings file:**
```sh
cp deploy/config.env.example my.env
```
Open `my.env` in a text editor and set at least:
```
PROVIDER=anthropic
API_KEY=your-key
MODEL=claude-sonnet-5-5
```

**5. Install:**
```sh
./install.sh root@10.11.99.1 my.env
```
It copies the program and your settings to the tablet and starts rmai. On a Paper Pro the system disk is read-only, so the installer briefly makes it writable to add the start-up entry. It starts by itself whenever the tablet turns on.

## Use

1. Open a notebook and write a question, for example *"What is 12 × 17?"*, *"Draw a flowchart for making tea"* or *"Weather in Paris tomorrow?"*.
2. Tap the **bottom-right corner** of the screen (the top-right corner is the reMarkable's close button).
3. A small "thinking" note appears, then the answer is written below your writing. Text takes a few seconds; drawings take 20–60 seconds.

Tips:
- Write clearly, or circle the part you want answered.
- Follow-ups work: *"explain step 2"*, *"add a legend"*.
- Leave space below your question; if the answer doesn't fit, rmai continues on a new page (the notebook must be on its last page).
- Don't touch the screen while rmai is writing.

### For students

| Write this | You get |
|---|---|
| A problem (`∫ x² dx from 0 to 3`, `find the reaction at B`, `dose for 70 kg at 5 mg/kg`) | Step-by-step working ending in `Answer:` with units |
| `check this` next to your own working | The first wrong line, why, and the corrected step |
| `summarise` / `key points` | 3–6 bullets |
| `quiz me` | Exam-style questions; write your answers, tap again and they are marked ✓ / ✗ |
| `compare X and Y` | A table |
| `label this` beside your drawing | Labels with leader lines |
| `draw the nephron`, `free body diagram of ...`, `plot y = x² − 4`, `SN2 mechanism` | A labelled diagram, graph or structure |

Handwritten answers use real notation: Greek letters, x², H₂O, Ca²⁺, → ⇌, ∫ ∑ √ ≤ ≥ ≠ ± °.

Set `ABOUT_ME` (e.g. `ABOUT_ME=second-year medical student`) so answers match your level.

## Settings

Edit `/home/root/rmai/config.env` on the tablet (or edit `my.env` and run `./install.sh` again), then restart: `ssh root@10.11.99.1 systemctl restart rmai`.

| Setting | Default | Meaning |
|---|---|---|
| `PROVIDER` | – | `anthropic`, `openai`, `openrouter`, `gemini`, or `custom` (then set `BASE_URL`) |
| `API_KEY` | – | Your key (stored only on the tablet, readable only by root) |
| `MODEL` | – | A model with image input and tool calling |
| `BASE_URL` | from provider | For `custom`: any OpenAI-compatible server, including `/v1` |
| `ABOUT_ME` | empty | Who you are; answers adapt their depth |
| `TEXT_OUTPUT` | `auto` | `auto`, `pen` (handwritten) or `keyboard` (typed into the text box) |
| `FONT` | `rowmans` | Handwriting: `futural`, `futuram`, `rowmans`, `timesr`, `scripts`, `scriptc`, `cursive` |
| `FONT_PX` / `LINE_PX` | `30` / `44` | Handwriting size and line spacing |
| `TRIGGER_CORNER` | `LR` | Tap corner: `LR` (bottom-right), `UR`, `UL`, `LL` |
| `PEN_TOOL` | `fineliner` | Paper Pro: before writing, rmai picks the Fineliner in black for crisp text. `off` keeps the pen you chose |
| `AUTO_PAGE` | `on` | Continue long answers on a new page |
| `LOOKUPS` | `on` | Web search, weather and time before answering |
| `LOCATION` | empty | Your city for weather and local time (empty = guessed from your internet address) |
| `SEARCH_KEY` | empty | Anthropic key for web search, if your main provider isn't Anthropic. Weather and time need no key |
| `DRAW_PROFILE` | empty | Use a second, stronger model just for drawings (see below) |
| `DRAW_MODE` | `checked` | `fast` draws while the model is still writing |
| `MEMORY` | `on` | Remembers the last few questions on each page for follow-ups |

### Two models: fast text, strong drawings
Put a second settings file next to `config.env` on the tablet, e.g. `/home/root/rmai/sonnet.env`:
```
PROVIDER=anthropic
API_KEY=your-anthropic-key
MODEL=claude-sonnet-5-5
```
and add `DRAW_PROFILE=sonnet` (and `DRAW_MODE=fast`) to `config.env`. The main model answers text quickly and hands drawings to Sonnet.

### Switching setups
```sh
ssh root@10.11.99.1 /home/root/rmai/rmai profile          # list setups (*.env files)
ssh root@10.11.99.1 /home/root/rmai/rmai profile sonnet   # switch and restart
ssh root@10.11.99.1 /home/root/rmai/rmai config           # show the active setup (the key is never shown)
```

### Other tablets and screen sizes
rmai detects the tablet when it starts. It finds the pen and touch screen and reads their ranges. `rmai config` shows what it found on the `hardware:` line. You can override any of it in `config.env`, so a new screen size needs no new program:

| Setting | Meaning |
|---|---|
| `DEVICE` | `auto` (default), `rm2`, `move` (Paper Pro Move), `rmpp` (Paper Pro) |
| `SCREEN_W`, `SCREEN_H`, `SCREEN_DPI` | Screen size in pixels, and pixels per inch |
| `PEN_DEV`, `TOUCH_DEV` | Input devices, e.g. `/dev/input/event2` |
| `PEN_MAX_X`, `PEN_MAX_Y`, `TOUCH_MAX_X`, `TOUCH_MAX_Y` | Raw input ranges (read from the tablet when not set) |
| `PEN_SWAP_XY`, `PEN_INVERT_X`, `PEN_INVERT_Y` (and `TOUCH_...`) | Axis direction |
| `INK_LEFT`, `INK_TOP`, `TEXT_LEFT` | Toolbar area to ignore, and the left margin for answers |

Handwriting size is scaled to the screen's pixel density, so text is the same size on paper on every model. Typing with the on-screen keyboard is only supported on the reMarkable 2; other models always write by hand.

## Firmware updates
Updates normally remove the rmai service. On the reMarkable 2, rmai installs a small helper that copies it to the updated system, so it keeps working. On the Paper Pro this helper isn't available yet. If rmai is missing after an update, run `./install.sh` again; your settings are kept.

## Troubleshooting
```sh
ssh root@10.11.99.1 journalctl -u rmai -f        # live log: what rmai saw and answered
ssh root@10.11.99.1 'kill -USR1 $(pidof rmai)'    # ask without tapping
```
- **Nothing happens when tapping:** check the log; make sure the tap is in the very corner (about 1.5 cm).
- **"model is unavailable" / HTTP 401:** wrong API key or model name.
- **"I couldn't find a question":** write larger or circle the question.
- **Wrong tablet detected or taps land in the wrong place:** run `rmai config` and check the `hardware:` line. See [Other tablets and screen sizes](#other-tablets-and-screen-sizes).

## FAQ
**Does it work without an internet connection?** No. The tablet needs Wi-Fi to reach your AI provider.

**Which model should I use?** Claude Sonnet gives the best mix of speed and drawing quality. Claude Opus is best for detailed engineering drawings. Smaller models answer text faster but draw less well; pair them with `DRAW_PROFILE`.

**Can it write in colour?** The reMarkable 2 screen is greyscale. On the Paper Pro, rmai writes with the black Fineliner by default; set `PEN_TOOL=off` to use your own pen and colour. rmai uses whichever pen and colour is selected in the toolbar, so a coloured pen shows in colour when you export.

**Does it change the reMarkable software?** No. It runs as a separate service and can be removed completely (see below).

**What does it cost?** rmai is free; you pay your AI provider for usage. A text answer is typically a fraction of a cent; a large drawing a few cents.

## Uninstall
```sh
ssh root@10.11.99.1 'systemctl disable --now rmai rmai-persist.timer rmai-persist.service; rm -rf /home/root/rmai /etc/systemd/system/rmai*'
```
On a Paper Pro, also remove the start-up entry from the read-only system disk:
```sh
ssh root@10.11.99.1 'mount -o remount,rw / && mkdir -p /tmp/r && mount --bind / /tmp/r && rm -f /tmp/r/etc/systemd/system/rmai.service /tmp/r/etc/systemd/system/multi-user.target.wants/rmai.service; umount /tmp/r; mount -o remount,ro /'
```

## Privacy
Each time you tap, a picture of the current page is sent to the AI provider you configured, plus, for searches, the search query to Anthropic and, for weather, the place name to Open-Meteo. Nothing is sent anywhere else. Your key stays on the tablet.

## Reporting problems
Open an [issue](../../issues) with your firmware version, the provider/model you use, and the relevant lines from `journalctl -u rmai`. **Remove your API key** from anything you paste.

## Disclaimer
Unofficial; not affiliated with reMarkable AS. Use at your own risk. AI answers can be wrong: check them, especially for medical, engineering or exam work.
