# Sins for Good — build spec

Charity tracker for Andrijana's birthday party on **Saturday 12.12.** Guests scan a QR code, confess "sins" from a priced menu, pick a charity, sign with their name and get sent to that charity's own donation page to pay. A projector shows the live totals.

**The site never touches money.** Totals are what guests pledge, not checked payments.

## What's in this folder

| File | What it is |
|---|---|
| `index.html` | The real site, already working. Runs in demo mode until you add Supabase keys. |
| `mock.html` | Click-through mock (same code, in-memory data, tabs to switch views). Reference only, don't deploy. |
| `SPEC.md` | This file. |

Your job is mostly wiring and shipping, not building from scratch. Change the code where you need to, but keep the look of the mock.

## How it works

- **`/`** shows the projector screen (16:9, scales to any window).
- **`/?give`** shows the guest phone form. The QR code on the projector points here; it's generated automatically from the page URL.
- The phone form writes one row to Supabase, then redirects to the charity's donation page.
- The projector re-reads all rows every 3 seconds and recalculates everything.

**Projector shows:** running total, number of sinners, Team Kids vs Team Paws race, group goal with Andrijana's dare, top 3 named sinners (grouped by name, case-insensitive), and the last 4 confessions (name and sins only, no amounts or charity).

**Phone form, one screen:** tick sins → pick charity → type name (or tick "Stay anonymous", which shows a nudge) → "Pay €X to [charity] →".

**Teams:** Team Kids is Die Arche and Björn Schulz Stiftung. Team Paws is Tierheim Berlin and Deutscher Tierschutzbund.

**Leaderboard titles:** under €50 Repeat Offender, €50–99 Certified Degenerate, €100+ Lost Cause.

## Step 1 — Supabase (≈15 min)

1. Create a free project at supabase.com.
2. In the SQL Editor, run:

```sql
create table pledges (
  id bigint generated always as identity primary key,
  created_at timestamptz default now(),
  name text,                 -- null = anonymous
  sins jsonb not null,       -- array of sin ids, e.g. ["drink","ex"]
  amount int not null,       -- euros
  charity text not null      -- charity id from CONFIG
);
alter table pledges enable row level security;
create policy "insert" on pledges for insert to anon with check (true);
create policy "read"   on pledges for select to anon using (true);
```

3. Copy the **Project URL** and the **anon / publishable key** (Project Settings → API).

No update or delete policy, on purpose: guests can add and read, nothing else.

## Step 2 — Config (≈10 min)

Everything editable is in the `CONFIG` block at the top of `index.html`:

- `SUPABASE_URL`, `SUPABASE_KEY` — from step 1.
- `GOAL`, `DARE` — **waiting on Chris.**
- `SINS` — id, phone label, feed phrase, price. **Current list is placeholder; Chris to confirm.** Keep ids stable once the party starts.
- `CHARITIES` — **verify each donation URL opens the right page on a phone.**

## Step 3 — Test locally (≈10 min)

- With empty keys: open `index.html?seed` for sample data, and `index.html?give` in a second tab. Submissions show up within 3 seconds (localStorage demo mode).
- With keys: submit from `?give`, check the row appears in Supabase's table view and on the projector.

## Step 4 — Deploy (≈15 min)

1. Push `index.html` to a GitHub repo and turn on GitHub Pages.
2. Open the Pages URL. The QR code should point to `<url>?give`.
3. Scan it with two different phones and submit one pledge each.

Fonts (Google Fonts) and the QR library (jsDelivr) load from CDNs, so the projector laptop needs internet.

## Step 5 — Party-day checklist

- [ ] Clear test rows: `truncate pledges;` in the SQL Editor.
- [ ] Projector laptop: open the site in Chrome, full screen (F11), disable sleep.
- [ ] Do one real €10 pledge to confirm the whole flow end to end.
- [ ] Keep Supabase open on a phone in case something needs fixing live.

## Done means

- [ ] Scanning the QR opens the form on iPhone and Android.
- [ ] A submitted pledge appears on the projector within ~3 seconds.
- [ ] Team bars, goal bar, leaderboard and feed all update correctly.
- [ ] Anonymous pledges count toward totals but not the leaderboard.
- [ ] Every charity button goes to the right donation page.

## Known limits (accepted)

- Pledges are self-reported; there's no way to confirm payment on the charities' sites.
- No moderation. Anyone with the link can add rows. Fine for one night.
- Projector polls every 3 s instead of using realtime. Simpler and fast enough.

## Open items for Chris

1. Goal amount and Andrijana's dare.
2. Final sin menu and prices.
3. Check the four charity donation links (and whether Die Arche / Björn Schulz take PayPal).
4. Guest and newcomer count for the "Partners in Crime" paper cards (not part of this build).
