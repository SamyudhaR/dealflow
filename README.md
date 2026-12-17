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

**Easiest: download the app**

1. Download **[Dealflow.zip](https://github.com/SamyudhaR/dealflow/releases/latest/download/Dealflow.zip)** and double-click it to unzip.
2. Drag **Dealflow.app** into your **Applications** folder.
3. Double-click it. The first time, macOS will say it can't verify the developer, because the app isn't from the App Store. Click **Done**, open **System Settings → Privacy & Security**, scroll down, and click **Open Anyway** next to Dealflow. You only do this once.

The widget appears on your desktop with three companies loaded. It also opens by itself when you log in.

**Or build it from source** (needs the Xcode Command Line Tools: `xcode-select --install`):

```bash
git clone https://github.com/SamyudhaR/dealflow.git
cd dealflow
./install.sh
```

Your page, deals and saved questions live in `~/Library/Application Support/Dealflow/`, on your Mac only.

**To remove it:** quit it (`pkill Dealflow`), delete Dealflow.app, then delete `~/Library/LaunchAgents/com.dealflow.widget.plist` and `~/Library/Application Support/Dealflow`.

## A new deal every day

Nothing to set up. Each morning a new company is added to [deals/](deals/) in this repo. Every Dealflow widget checks for new ones when it starts, every hour, and when your Mac wakes, then shows the new one.

Want your own private feed instead? Create a daily scheduled task in Claude Code using [daily-task-prompt.md](daily-task-prompt.md). It writes deals straight to `~/Library/Application Support/Dealflow/deals/`.

## Files

| File | What it is |
| --- | --- |
| `dealflow.html` | The widget page |
| `Dealflow.swift` | The macOS app: a borderless window at desktop level that shows the page |
| `build.sh` | Builds `dist/Dealflow.app` and `dist/Dealflow.zip` |
| `install.sh` | Builds, installs to ~/Applications, and opens it |
| `deals/` | All deals so far, plus `index.json`, the list widgets check |
| `publish_deal.sh` | Shares a new deal with every widget (used by the daily task) |
| `daily-task-prompt.md` | Instructions for the daily research task |

Figures marked "est." come from third-party estimates (Sacra, CB Insights, press), not company disclosures. Sources are listed in each deal. This is practice material, not investment advice.
