# The web version

The same app, opened from a link. It works on iPhone and computers too, and can be added to the home screen.

## What is different from the Android app

| | Android app | Web version |
|---|---|---|
| Records | on the phone | in the browser, and online if the seller makes an account |
| Reading receipt photos and TNG screenshots | yes | no, type it in (bank statements in PDF and CSV work) |
| Closing-time reminder | yes | no, a closed page can't ring |
| Without internet | yes | yes, after the first visit; it saves online later |

## How saving online works

- The browser's own database stays the one the app works on. About 3 seconds after a change, the whole set of records (the same as a backup file, zipped) goes to the server.
- Each save has a number. A save is only accepted on top of the number that browser last saw. So two devices can't wipe out each other: if both changed, the seller is shown both and picks one. The other one is kept for 30 days.
- Older saves: the last 3, and the last one of each day for 7 days.
- An account is a name and a password. There is no email or SMS, so no cost and no "reset" mail: a recovery code, shown once, is the only way back in. **Nobody can help a seller who loses both.**
- The password is scrambled in the browser before it is sent; the server never sees it. Ten wrong tries mean a 15-minute wait.
- **You, the owner, can open the database in Cloudflare and could read a seller's records.** They are not encrypted against you. The app and the privacy policy don't claim otherwise.

Code: `lib/online/` (app), `server/` (Cloudflare Worker and D1 database), `web/` (page), `tool/build_web.sh`.

## Put it online (once, about 10 minutes)

1. Make a free account at [dash.cloudflare.com](https://dash.cloudflare.com/sign-up). No card is needed for the free plan.
2. Open **Workers & Pages** once. Cloudflare then gives you an address ending in `workers.dev`. Copy the **Account ID** shown there.
3. Open **Account API tokens** and press **Create Token**. Choose **Edit Cloudflare Workers**, then also add **D1: Edit**, which that choice leaves out. Create it and copy the token.
4. In GitHub, open the repo's **Settings → Secrets and variables → Actions** and add two secrets:
   - `CLOUDFLARE_API_TOKEN`: the token
   - `CLOUDFLARE_ACCOUNT_ID`: the Account ID

   Never put the token in a chat, an email or a file.
5. In GitHub, open **Actions → Web → Run workflow** on `main`. When it is green, its last step shows the link.

After that, every change merged to `main` goes online by itself.

## Cost

Free plan: 100,000 requests a day and 500 MB for the database. Going over makes saving wait; it does not make a bill, unless you choose a paid plan. My estimate is that 500 MB holds a few hundred busy sellers. Look at the size under **D1** once a month.

## Before giving the link to real sellers

- Fill in the name and email in `docs/privacy-policy.md` and put it on a public page (`privacyPolicyUrl` in `lib/features/me/your_data_screen.dart`).
- Try it on a real iPhone. It was only tested in Chrome.
- Malaysia's data protection law (PDPA) may apply once you hold other people's records. Check this before a public launch.

## Try it on your computer

```
tool/build_web.sh
cd server
npm ci
npm run dev
```

Then open http://localhost:8787. On Windows, run the first line in Git Bash.
