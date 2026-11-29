# Name Them All — Ultimate

Script auto-answer untuk Roblox **Name Them All** by Word Play.
Kirim jawaban lewat `ReplicatedStorage.Remotes.SubmitWord`. Tanpa hook, kompatibel dengan **Flow**.

## Struktur

```
NTA/
├─ src/
│  ├─ core.lua       # database kategori, deteksi, submitter, state
│  ├─ ui.lua         # wiring UI (Main / Categories / Logs)
│  ├─ main.lua       # entry point
│  └─ lib/
│     └─ glass.lua   # GlassUILibrary (di-embed saat build, tanpa HttpGet runtime)
├─ dist/
│  └─ main.lua   # FILE RUNTIME — hasil build, satu file, siap load di Flow
├─ build.ps1     # generator dist/main.lua
└─ README.md
```

## Loader (GitHub)

File `loader.lua` dipakai kalau script sudah di-push ke GitHub:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/WiMProject/nta-sc/main/dist/main.lua"))()
```

Atau load file `loader.lua` langsung di executor.

Setelah edit `src/`, jalankan `build.ps1`, lalu commit + push supaya `dist/main.lua` ikut ter-update.

## Cara pakai

1. Buka game **Name Them All** di Roblox.
2. Load `dist/main.lua` (atau `loader.lua`) di executor (Flow).
3. Klik **DETECT** saat round mulai, atau buka tab **CATEGORIES** dan pilih manual.
4. Nyalain toggle **AUTO SUBMIT**, lalu klik **START**.
5. Tombol **DELAY** mengatur jeda antar jawaban (0.08 – 0.40 detik).

## Fitur

- ~85 kategori (semua prompt yang ada di game), jawaban Indonesia + English
- Deteksi kategori aktif dari `CategoryStripGui` / `RoundUI.Title.Category`
- Auto-start saat round terdeteksi
- Anti-duplicate jawaban per sesi
- Status real-time + log panel + COPY LOG + CLEAR LOG
- UI GlassUILibrary: window glass, tab Main / Categories / Logs, toggle, slider, dropdown
- Dropdown 89 kategori dengan mapping tampilan → key yang benar
- Library di-embed di `dist/main.lua` (cuma satu HttpGet dari loader)
- Minimize jadi floating `◈`, close = destroy

## Build

Executor Roblox umumnya tidak bisa `require()` file lokal, jadi `dist/main.lua` adalah **satu file gabungan** hasil build.

```powershell
powershell -File build.ps1
```

Setiap selesai edit `src/core.lua` atau `src/ui.lua`, jalankan build ulang.

## Catatan

- File lama di luar folder ini (`NTA_*.lua` di root) adalah versi development dan tidak dipakai.
- Script tidak memakai `hookmetamethod` (stack overflow di Flow).
- Deteksi kategori bergantung pada struktur UI game; kalau game update, alias di `core.lua` yang perlu disesuaikan.
