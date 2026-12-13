# ScanGo — Setup & Demo Guide

A step-by-step guide to clone, set up, and run ScanGo on a laptop, and open it on a phone for a demo.

ScanGo has three parts that run together:

| Part | Folder | Command | URL |
|---|---|---|---|
| Backend API | `server/` | `npm run server` | `https://<laptop-ip>:5000` |
| Customer app | root (`src/`) | `npm run dev` | `https://<laptop-ip>:5173` |
| Guard / Cashier terminal | `scango-guard/` | `npm run dev` | `https://<laptop-ip>:5174` |

All three use HTTPS with self-signed certificates (the camera scanner only works over HTTPS), so the browser will show certificate warnings that you need to accept once.

---

## 1. Prerequisites

Install these once:

- **Git**: https://git-scm.com/downloads
- **Node.js LTS** (v20 or newer): https://nodejs.org
  On Windows you can also run: `winget install -e --id OpenJS.NodeJS.LTS`

Open a **new** terminal after installing, then check:

```bash
git --version
node -v
npm -v
```

---

## 2. Clone the project

```bash
git clone https://github.com/sohanroy676/scango_modified.git
cd scango_modified
```

All commands below are run from inside this `scango_modified` folder.

---

## 3. Install dependencies

The customer app/backend and the guard terminal have separate dependencies:

```bash
npm install
cd scango-guard
npm install
cd ..
```

---

## 4. Add the `.env` files

The `.env` files hold the Supabase keys and are **not** in the repository; you will receive them separately. There are **two** of them:

| File you receive | Put it at |
|---|---|
| root `.env` | `scango_modified/.env` |
| guard `.env` | `scango_modified/scango-guard/.env` |

Templates showing the expected variables are in `.env.example` and `scango-guard/.env.example`.

The files should look like this:

```env
# scango_modified/.env
VITE_SUPABASE_URL=https://<project>.supabase.co
VITE_SUPABASE_ANON_KEY=<anon key>
VITE_BACKEND_URL=https://<laptop-ip>:5000/api
VITE_GROQ_API_KEY=<optional, enables the AI chat>
PORT=5000
```

```env
# scango_modified/scango-guard/.env
VITE_SUPABASE_URL=https://<project>.supabase.co
VITE_SUPABASE_ANON_KEY=<anon key>
VITE_BACKEND_URL=https://<laptop-ip>:5000
```

> Note: the guard terminal's `VITE_BACKEND_URL` has **no** `/api` at the end (it adds it itself). The root one **does**.

### Set your laptop's IP address

`VITE_BACKEND_URL` must contain **your** laptop's IP address on the Wi-Fi, not someone else's (on the phone, `localhost` would mean the phone itself).

Find your IP:

- **Windows:** run `ipconfig` and look under *Wireless LAN adapter Wi-Fi* → **IPv4 Address** (e.g. `192.168.1.23`)
- **macOS:** run `ipconfig getifaddr en0`
- **Linux:** run `hostname -I`

Replace `<laptop-ip>` in **both** `.env` files with that address, for example:

```env
VITE_BACKEND_URL=https://192.168.1.23:5000/api     # root .env
VITE_BACKEND_URL=https://192.168.1.23:5000         # scango-guard/.env
```

> The IP changes when you join a different Wi-Fi network. If the phone stops connecting, check the IP again, update both files, and restart the `npm run dev` terminals (Vite only reads `.env` at startup).

---

## 5. Allow connections through the firewall (Windows)

Phones on the same Wi-Fi need to be able to reach the laptop.

- If Windows marks your Wi-Fi as a **Public** network, it blocks incoming connections. For a home/trusted network, switch it to **Private**:
  *Settings → Network & internet → Wi-Fi → (your network) → Private network*
- The first time Node starts, Windows Firewall may show a pop-up: click **Allow access**.

> Some college/office/public Wi-Fi networks block devices from talking to each other ("client isolation"). If the phone can't connect at all, turn on your **phone's hotspot** and connect the laptop to it, then re-check the laptop's IP (step 4).

---

## 6. Run the project

Open **three terminals**, each in the `scango_modified` folder:

**Terminal 1: Backend API**
```bash
npm run server
```
Wait for: `🚀 Secure Backend server running on port 5000`

**Terminal 2: Customer app**
```bash
npm run dev
```
It prints a `Network:` URL like `https://192.168.1.23:5173/`.

**Terminal 3: Guard / Cashier terminal**
```bash
cd scango-guard
npm run dev
```
It prints a `Network:` URL like `https://192.168.1.23:5174/`.

To stop any part, press `Ctrl + C` in its terminal.

---

## 7. Open it on the phone

Connect the phone to the **same Wi-Fi** as the laptop, then in the phone's browser:

1. **Open `https://<laptop-ip>:5000` first** and accept the certificate warning (*Advanced → Proceed*). A page saying `Cannot GET /` is expected; that means it worked.
   **Do not skip this.** If you do, the apps can't reach the backend and checkout silently falls back to an `OFFLINE-...` order.
2. **Customer app:** open `https://<laptop-ip>:5173` and accept the warning.
3. **Guard terminal** (on another phone, a tablet, or the laptop): open `https://<laptop-ip>:5174` and accept the warning.

Allow camera access when the browser asks.

> Tip: if a page won't load on the phone, first try the same `https://<laptop-ip>:...` URL on the laptop itself. If it works there but not on the phone, it is a firewall/Wi-Fi issue (step 5).

---

## 8. Demo walkthrough

### Logins

| Where | Login |
|---|---|
| Customer app | Any phone number; any OTP works (OTP is bypassed in this build. If the backend isn't reachable, use `123456`) |
| Employee screen in the customer app | `cashier1` / `1234` or `guard1` / `1234` |
| Guard terminal | Any non-empty ID and password |

### Suggested flow

1. **Customer app:** log in, then choose the store **ScanGo Malad West** (this store has the full price list in the database).
2. **Scan products:** point the camera at a product barcode, or type the barcode into the manual entry box. Barcodes available in the database:

   | Product | Barcode |
   |---|---|
   | Classmate Long Notebook | `8902519002983` |
   | Cotton Buds | `8904117400314` |
   | Fevicol MR | `8901725013745` |
   | Nivea Body Lotion | `8904256023283` |
   | Parachute Coconut Hair Oil | `8905110003205` |
   | Stapples | `9556781001107` |
   | Volini Pain Relief Spray | `8901296038567` |

3. **Cart → Checkout:** pay with **UPI/Card** (marked paid immediately) or **Cash** (stays *pending* until a cashier confirms it).
4. A **QR code** is shown for the order (also available later under *History*).
5. **Guard terminal:**
   - *Cashier mode:* scan the QR of a cash order to mark it as paid.
   - *Guard mode:* scan the QR at the exit; it shows **Exit allowed**.

   > With the blockchain mocked (the default, see *Notes*), the backend accepts every QR, so re-scanning a used QR or an unpaid cash order is also allowed. One-time use and payment checks are only enforced with a real blockchain contract configured.
6. **AI assistant:** the chat in the customer app answers store/product questions (needs `VITE_GROQ_API_KEY` in the root `.env`).

---

## 9. Troubleshooting

| Problem | Fix |
|---|---|
| `node` / `npm` not recognized | Install Node.js LTS and open a **new** terminal. |
| Checkout gives an `OFFLINE-...` order / guard shows network error | Open `https://<laptop-ip>:5000` in that browser and accept the certificate; check `VITE_BACKEND_URL` in both `.env` files; make sure `npm run server` is running. |
| Phone can't open any page | Same Wi-Fi? Firewall set to Private / Node allowed? Try the phone hotspot (step 5). |
| Scanning finds no products | Check the Supabase values in `.env`, restart `npm run dev`. The Supabase project may be **paused** (free projects pause after inactivity); the project owner needs to resume it from the Supabase dashboard. |
| Changed `.env` but nothing happened | Restart the `npm run dev` terminal(s); Vite reads `.env` only at startup. |
| `Port 5173 is in use` | Another copy is already running; close it (`Ctrl + C`) or close that terminal. |
| AI chat says it isn't configured | Add `VITE_GROQ_API_KEY` to the root `.env` and restart `npm run dev`. |

---

## Notes

- **Blockchain is mocked** when no blockchain keys are set in `.env`: order hashes are generated and logged by the backend (`[MOCK BLOCKCHAIN] ...`), no real network is used.
- `supabase/schema.sql` is only for creating a **brand-new** Supabase project with demo data. Do **not** run it against the existing project.
- `npm run build` currently fails on TypeScript type errors; use `npm run dev` for demos.
