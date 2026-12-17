# Dealflow ~

A desktop widget for macOS that trains you to think like a VC. Each morning it shows one startup or business, picked from a wide range of industries, from the ones VCs are chasing now to niche companies few people have heard of.

Each deal covers:

- what the company does and how the business works
- unit economics
- the latest numbers: revenue, margins, valuation and multiples
- funding rounds: who invested, and what's coming next
- market share and key competitors
- moat and IP
- risks and opportunities
- **Good business, not necessarily a good investment**: why the two can differ
- **If you invested**: which vehicle (SAFE, priced round, SPV, secondary), what entry valuation, and how big the exit has to be for a 3x or 4x after dilution
- **Your turn**: write the three questions you'd ask the founders, then compare them with a partner's

The widget is horizontal and sits on the desktop behind your other windows. Drag it by the top bar, resize it from the edges, and click a past deal to reopen it.

## Install (macOS)

You need the Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/SamyudhaR/dealflow.git
cd dealflow
./install.sh
```

This does four things:

1. Builds `~/Applications/Dealflow.app`.
2. Copies the page and the starter deals to `~/Library/Application Support/Dealflow/`.
3. Sets the widget to start at login.
4. Opens it.

Your saved questions are stored in `answers.json` in that same folder, on your Mac only.

To remove it:

```bash
launchctl unload ~/Library/LaunchAgents/com.dealflow.widget.plist; rm ~/Library/LaunchAgents/com.dealflow.widget.plist; rm -rf ~/Applications/Dealflow.app
```

## Getting a new deal every day

New deals are written by [Claude Code](https://claude.com/claude-code). In the Claude desktop app, create a scheduled task that runs daily (for example at 7:00 AM) and paste the prompt from [daily-task-prompt.md](daily-task-prompt.md). Each run:

1. Researches one new company.
2. Writes it to `~/Library/Application Support/Dealflow/deals/<date>.json`.
3. The widget then picks it up by itself.

You can also add a deal by hand: write a JSON file with the same fields as the ones in [deals/](deals/).

## Files

| File | What it is |
| --- | --- |
| `dealflow.html` | The widget page |
| `Dealflow.swift` | The macOS app: a borderless window at desktop level that shows the page |
| `install.sh` | Build, install, start at login |
| `deals/` | Starter deals: Base Power, Hadrian, Gecko Robotics |
| `daily-task-prompt.md` | Instructions for the daily research task |

Figures marked "est." come from third-party estimates (Sacra, CB Insights, press), not company disclosures. Sources are listed in each deal. This is practice material, not investment advice.
