# VN हिशोब (VN Hishob)

A simple daily bookkeeping app for a vegetable trading business. It looks and works like the paper notebook it replaces, and it does the calculations automatically.

**Open the app:** https://nikhilnaikwadi.github.io/VN-Hishob/

> **मराठीत:** भाजीपाला व्यवसायाचा रोजचा हिशोब ठेवण्यासाठी सोपे ॲप. वहीसारखेच दिसते; बेरीज, हमाली, माफी, नफा आणि बाकी आपोआप निघते.

## Why it exists

The daily accounts were kept by hand: purchases, buyer bills, labour, profit and running balances. The same numbers were copied and added up several times each evening. With this app each purchase is entered once, and every other page fills itself from it.

## Pages

| Page | What it does |
|---|---|
| **रोज** (Daily) | The day's purchases, laid out like the notebook. Works out quantity, amount, हमाली (loading charge), माफी (market fee), labour, sales and profit, and keeps the supplier balances. |
| **बिल** (Bill) | A bill for each buyer, filled from the daily page. Quantities and rates can be changed. |
| **उधारी** (Credit) | What each buyer owes: today's bill, previous balance, payment received and final balance. Only the payment is typed in. |
| **उषाबाई** and **सोमा** | Weekly and monthly labour totals, based on the number of crates. |
| **सेटिंग** (Settings) | Rates, vegetable codes, supplier codes, buyer (partner) codes, opening balances and backup. |

## Adding entries

- **+ नवीन नोंद:** tap the supplier and vegetable, then type the quantity and either the rate or the amount.
- **📝 चिठ्ठी:** type several lines in shorthand, check the preview, then add them all.

| Shorthand | Meaning |
|---|---|
| `H SM 10x200 B/8 SS/2` | 10 crates at rate 200: 8 to BLS and 2 to SS |
| `H SM 10/2000 SS` | 10 crates for a total of 2000, all to SS |
| `BJ KD 4/8/2400 SS` | 4 crates out of a lot of 8 that cost 2400 |

Yellow means something still has to be filled in. Faded means it was filled automatically and can be changed.

## Adding a buyer, vegetable or supplier

In **सेटिंग**, add one line in the form `code=name`, for example `RK=राजू`. It then appears on the other pages.

Buyer codes use 1 to 5 English letters. For each buyer you also choose how the bill is worked out:

- **Green:** purchase rate + हमाली + माफी
- **White:** you type the selling rate yourself

## Your data

- The app opens on a login page. Nothing can be seen or used without an email and password.
- Entries are saved automatically to a private Supabase database. All approved logins share one notebook, and nothing is saved in this public repository.
- Two people can work at the same time. The app picks up the other person's entries within about 30 seconds.
- If the connection drops while the app is open, entries wait on the phone and are sent when it returns. Logging out clears them from the phone.
- To use another phone, log in there with the same email.
- There is no public sign-up. The owner creates users in Supabase under **Authentication > Users**, then approves them with the last statement in `supabase_setup.sql`.
- **Forgot password** emails a reset link through Supabase. Its built-in email only reaches members of the Supabase team, so other addresses need custom SMTP set up in Supabase.
- Optional: connect a **private** GitHub repository under **सेटिंग → बॅकअप**. Each tap on the backup button then adds a dated file to its `backups` folder. The app refuses to upload to a public repository. The access token stays in that browser only.
- To go back to an older version, download its file and open it with **📥 बॅकअप परत आणा**.

## Install on an Android phone

1. Open the link in Chrome.
2. Tap ⋮, then **Add to Home screen**.
3. In सेटिंग, enter the starting date and opening balances.

The app needs an internet connection and a login.

## Technical notes

The whole app is one file, `index.html`, written in plain HTML, CSS and JavaScript with no build step. It is hosted on GitHub Pages from the `main` branch. Cloud saving uses Supabase; `supabase_setup.sql` creates its table and access rules. Fonts come from Google Fonts, and [html2canvas](https://html2canvas.hertzen.com/) is loaded only when a page is shared as an image.
