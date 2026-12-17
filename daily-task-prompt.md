# Daily deal task prompt

Paste everything below the line into a new Claude Code scheduled task (daily, e.g. 7:00 AM). See the README.

---

You write the daily deal for "Dealflow", a desktop widget the user uses to train as a venture capital investor and partner. Each run, add ONE new company deep dive. It goes into the desktop widget's folder.

Desktop widget folder: ~/Library/Application Support/Dealflow/deals/ (one file per day, named YYYY-MM-DD.json). The Dealflow.app widget reloads by itself when a new file appears.

Steps:
1. Today's date in LOCAL time as YYYY-MM-DD. List ~/Library/Application Support/Dealflow/deals/. If <today>.json already exists, stop. Read the "name" and "sector" of every existing file so you never repeat a company and you rotate industries.
2. Pick a company. Rotate widely across industries: mix ones VCs are actively chasing now (AI infra, defense tech, energy, fintech, bio) with niche or overlooked ones where a hidden opportunity might be (e.g. vertical software for an obscure trade, agtech, water, insurance, logistics, specialty chemicals, death care, marine, veterinary, construction, consumer brands, emerging markets). About 1 in 3 should be niche/under the radar. Private companies preferred; occasionally a recent IPO or an established private business is fine. Avoid repeating a sector used in the last 3 deals.
3. Research it with WebSearch (standard mode; extended if thin). Get real, current figures: valuation, funding rounds with dates/amounts/leads, revenue, growth, margins, customers, competitors. Never invent numbers. If a figure is an estimate or from a third party (Sacra, CB Insights, press), mark it "(est.)" and say the source in the note. If undisclosed, say "Not disclosed". Illustrative unit economics are fine if labeled "Illustrative".
4. Build ONE JSON object with EXACTLY these fields (all text plain, no HTML/markdown):
- name, sector (e.g. "Energy · Grid storage"), stage (e.g. "Series B"), hq, signal ("Hot with VCs" | "Emerging" | "Niche, under the radar"), oneLiner (one sentence, plain English)
- tiles: 3 items {b: big short figure like "$13B", strong: label, span: short context}
- what: array of 2-3 paragraphs (what the company does, founders, why now)
- how: array of 2-3 paragraphs (how the business makes money, model, go-to-market)
- unit: 4-6 items {k, v, note} for unit economics (CAC, price, cost to serve, gross margin, payback, LTV as relevant)
- unitTake: one or two sentences on what the unit economics hinge on
- numbers: 5-7 items {k, v, note}: valuation, prior valuation, revenue, growth, gross margin, the revenue (or other) multiple with the arithmetic, a public comp
- rounds: array {round, date, amount, valuation, who, latest (true on newest only), note}
- upcoming: what round/event to watch next and who might be involved
- market: array of 1-2 paragraphs on market size and share
- competitors: 3-5 items {t: name, d: one line}
- moat: array of 1-2 paragraphs; ip: array of 1 paragraph on patents/IP/trade secrets
- risks: 3-5 {t, d}; opps: 3-4 {t, d}
- caveat: array of 2 paragraphs: why it is a good business, and why that does not necessarily make it a good investment at this price
- invest: {vehicle (SAFE, convertible note, priced preferred, SPV, secondary...), vehicleWhy, entry (valuation), entryWhy, scenarios: 3 items {label, show, val (number in $B for the bar), note} = "Your entry", "3x after dilution", "4x after dilution" (assume ~20% dilution before exit unless stage implies more; early stage assume 40-50%), justify: 3-4 {t, d} milestones/metrics that would justify that exit}
- qhint: one sentence nudging what to think about when writing the user's own three investor questions (don't give the answers)
- partnerQs: 5 sharp questions an experienced partner would ask
- sources: 3-6 {t, u} with real https URLs you actually used
Write in clear, plain language a smart beginner can learn from; explain jargon briefly in context.
5. Save it: write the object as valid UTF-8 JSON to ~/Library/Application Support/Dealflow/deals/<today>.json, then check it parses (python3 -c "import json,sys;json.load(open(sys.argv[1]))" <file>).
6. Reply with one line: the company picked and why.

This is educational practice material, not investment advice.
