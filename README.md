# ASLI Verify on GitHub Pages

Product authentication for medicine packs. Every pack has a unique QR code and a serial signed by the manufacturer. Scanning the code opens:

```
https://YOUR-NAME.github.io/YOUR-REPO/verify/ASLI-MED-001
```

The page checks the signature, the registry (recalls, expiry) and the scan history, then shows a full-screen result: **Verified**, **Scanned before**, **Likely copy**, **Recalled**, **Expired**, **Counterfeit alert** or **Not registered**.

All products, the manufacturer ("Demo Pharma Ltd.") and the sample scan history are samples.

## 1. Upload the site

1. On github.com, create a new **public** repository, for example `asli-verify`.
2. Click **Add file > Upload files** and drag in **everything in this folder**, including `.nojekyll` and the `vendor` folder.
   - On a Mac, press Cmd+Shift+. in Finder to see `.nojekyll`. If it won't upload, create it on GitHub instead: **Add file > Create new file**, name it `.nojekyll`, leave it empty.
3. **Never upload `asli-signing-key.json`.** It lives in the separate `KEEP-PRIVATE` folder for a reason (see step 5).

## 2. Turn on GitHub Pages

1. In the repository, open **Settings > Pages**.
2. Under **Build and deployment**, set **Source** to **Deploy from a branch**, set the branch to **main** and the folder to **/ (root)**, then click **Save**.
3. After one to three minutes, the page shows your link: `https://YOUR-NAME.github.io/asli-verify/`.

Check it by opening `https://YOUR-NAME.github.io/asli-verify/verify/ASLI-MED-001`. You should see the green VERIFIED screen.

GitHub Pages has no server, so verification links like `/verify/ASLI-MED-001` are answered by `404.html`, which is a copy of the site. Browsers and phone cameras open these links normally. **If you edit `index.html`, copy the same change into `404.html`.**

## 3. Optional: your own domain

In **Settings > Pages > Custom domain**, enter for example `verify.asli.in`, then add the DNS record GitHub shows you at your domain provider. Turn on **Enforce HTTPS** once it's offered. QR codes always use the address the site is opened on.

## 4. Optional: shared scan history (recommended)

Without a database, **each phone remembers only its own scans**. A copied code is then caught only if the same phone scans it again. To count scans from every phone together, and to collect reports in one place, connect a free Supabase database:

1. Create a free account at https://supabase.com and a new project. Any name, any region; India users should pick Mumbai.
2. Open **SQL Editor > New query**, paste the contents of `supabase-setup.sql`, and click **Run**.
3. Open **Project Settings > API** (it may be labelled **API Keys** or **Data API**). Copy the **Project URL** and the **anon / public** key.
4. On GitHub, open `config.js`, click the pencil icon, paste the two values between the quotes, and commit:

   ```js
   supabaseUrl: "https://abcdefgh.supabase.co",
   supabaseAnonKey: "eyJhbGciOi...",
   ```

The anon key is designed to be public; the database rules in `supabase-setup.sql` only let visitors add scans, read scans and file reports. **Never put the service_role key in `config.js`.** To read reports in the console, paste the service_role key under **Console > Settings**. It stays in that browser tab only. You can also read reports in Supabase under **Table Editor > reports**.

Without Supabase, you can still receive reports by email: put your address in `reportEmail` in `config.js`. After filing a report, the visitor gets a **Send by email** button with everything filled in.

## 5. Recalls and new batches

The registry is the file `packs.json`. Every pack in it is signed with the manufacturer's private key, which is **not** in the repository.

**To recall a pack:** open `/console`, click **Recall** on the pack, then click **Download packs.json** in the yellow box. Upload the new file to the repository, replacing the old one. The recall is live for everyone within a few minutes.

**To register new packs:** open `/console > Register batch`. Paste the contents of `KEEP-PRIVATE/asli-signing-key.json` when asked; it stays in that browser tab only. Fill in the product and quantity, and click **Sign packs**. Then download `packs.json` and upload it, as for a recall. Use **QR** on any pack, or **Download label sheet**, to get printable labels.

Keep `asli-signing-key.json` somewhere safe and private, such as a password manager. Anyone with it can create packs that pass as genuine. If you lose it, you can't sign new packs for the existing registry.

GitHub Pages can cache files for up to 10 minutes, so a new `packs.json` may take that long to appear everywhere.

## How it works

- **Signatures.** Each pack's ID, serial, product, batch and dates are signed with ECDSA P-256. The visitor's browser checks the signature against the public key in `packs.json`. Changing one character in a record makes the result **Counterfeit alert**; sample pack 005 shows this.
- **Repeat-scan detection.** Each phone gets an anonymous device ID. A second scan from the same phone stays green. A scan from a different phone turns amber. Three or more other phones, or three or more places, turn red. Across different phones this needs step 4.
- **Location** comes from the phone's time zone, not GPS.

## Limits to know before real use

- With the shared database, anyone who knows the anon key can add fake scans and make a genuine code look copied. That's fine for a demo. For production, record scans through a server function with rate limiting.
- The console page is public. It can't change anything without the signing key (for new packs) or a re-upload to GitHub (for any registry change). Reports stay private unless the service key is entered.

## Files

```
index.html             the website: home, verify, report, console
404.html               identical copy of index.html; makes /verify/... links work on GitHub Pages
packs.json             the signed registry (products, serials, status, public key)
config.js              optional settings: Supabase and report email
supabase-setup.sql     database setup for step 4
vendor/                QR code generator and reader (MIT licensed)
.nojekyll              tells GitHub Pages to serve files as they are
```
