# ⌨️ XWay48 Remote Programming & Clipboard Paste FAT Test

> **Author & Maintainer:** Sergio Melas (<sergiomelas@gmail.com>) © 2026  
> **Source Example:** `Documentation/USER_GUIDE.md` — Chapter 24.1 (*Iterative Fibonacci with Execution Benchmark `FIB`*, compatible with both **HP 48SX** and **HP 48GX**)

This folder verifies **`Edit → Paste Numbers`** and **`Edit → Paste String / Command`** across all 3 HP 48 source formats (**Unicode**, **Full ASCII**, and **Classic HP 48 / Kermit backslash-escaped**), in both **Real-Time (`Throttle CPU` ON)** and **Accelerated (`Throttle CPU` OFF)** modes.

---

## 0. Test Files Matrix

| File | Syntax Format | Scope | How to Paste |
| :--- | :--- | :--- | :--- |
| [`fib_program_full.txt`](fib_program_full.txt) | Unicode (`«`, `»`, `→`) | Complete + `'FIB' STO` | Paste from normal stack prompt (Method B) |
| [`fib_program_body.txt`](fib_program_body.txt) | Unicode (`«`, `»`, `→`) | Body only (no outer `« »`) | Open Programming Mode (`LShift` + `-`), then paste (Method A) |
| [`fib_program_ascii_full.txt`](fib_program_ascii_full.txt) | Full ASCII (`<<`, `>>`, `->`) | Complete + `'FIB' STO` | Paste from normal stack prompt (Method B) |
| [`fib_program_ascii_body.txt`](fib_program_ascii_body.txt) | Full ASCII (`<<`, `>>`, `->`) | Body only (no outer `<< >>`) | Open Programming Mode (`LShift` + `-`), then paste (Method A) |
| [`fib_program_kermit_full.txt`](fib_program_kermit_full.txt) | Classic HP 48 / Kermit (`\<<`, `\>>`, `\->`) | Complete + `'FIB' STO` | Paste from normal stack prompt (Method B) |
| [`fib_program_kermit_body.txt`](fib_program_kermit_body.txt) | Classic HP 48 / Kermit (`\<<`, `\>>`, `\->`) | Body only (no outer `\<< \>>`) | Open Programming Mode (`LShift` + `-`), then paste (Method A) |

> **String-Literal Safety Rule:** Inside double-quoted strings (`"..."`), `<<`, `>>`, and `->` are **never** translated into program delimiters so literal text like `"A -> B"` or `"<<OK>>"` stays intact.

---

## 1. Quick Test — `Edit → Paste Numbers`
1. Ensure the HP 48 stack is empty (press `Esc` / `ON` if needed).
2. Copy `12345` to the host clipboard.
3. In XWay48 click **`Edit → Paste Numbers`**.
4. **Expected:** `12345` appears cleanly on the HP 48 command line (zero dropped digits). Press `Enter` to push `12345` to Stack Level 1.
5. Repeat with `-123.45` and `1.5e-3` → verify negative sign and scientific exponent render identically on SX and GX.

---

## 2. Method A — Paste Directly Inside HP 48 Programming Mode (`*_body.txt`)
Use any of [`fib_program_body.txt`](fib_program_body.txt), [`fib_program_ascii_body.txt`](fib_program_ascii_body.txt), or [`fib_program_kermit_body.txt`](fib_program_kermit_body.txt):

1. On XWay48, enter **Programming Mode** by pressing **Left-Shift** (`[` or `Left Ctrl`) followed by **`-`** (`−`).
   - The HP 48 opens the multi-line program editor showing `«  »` with the cursor inside (`PRG` mode).
2. Open one of the `*_body.txt` files, select all (`Ctrl+A`), and copy (`Ctrl+C`).
3. In XWay48 click **`Edit → Paste String / Command`**.
   - XWay48 types the multi-line body using native HP 48 `↵` (`Right-Shift + .`) newlines without closing the editor prematurely.
   - *(Tip: press `Esc` at any moment to abort an active paste cleanly.)*
4. Once typing finishes, press **`Enter`** to compile and push the program onto Stack Level 1.
5. Store the program into variable `FIB`:
   - Copy `'FIB' STO` → **`Edit → Paste String / Command`** → press **`Enter`** (or type `'FIB'` `Enter` `STO` manually).

---

## 3. Method B — One-Shot Full Paste & Store (`*_full.txt`)
Use any of [`fib_program_full.txt`](fib_program_full.txt), [`fib_program_ascii_full.txt`](fib_program_ascii_full.txt), or [`fib_program_kermit_full.txt`](fib_program_kermit_full.txt):

1. From the normal HP 48 stack prompt (not inside `EDIT`), open one of the `*_full.txt` files, select all (`Ctrl+A`), and copy (`Ctrl+C`).
2. In XWay48 click **`Edit → Paste String / Command`**.
3. Wait for the full command line to finish typing (`'FIB' STO` must appear cleanly **after** the outer `»`), then press **`Enter`**.
   - **Expected:** Zero syntax errors; `FIB` is compiled and stored in `{ HOME }` (`VAR` menu now shows a `FIB` softkey).

---

## 4. Run & Verify `FIB` (Real-Time vs. Accelerated + SX & GX Parity)
1. Press **`VAR`** — verify the `FIB` softkey appears on the bottom menu row.
2. Type `12` `Enter`, then press **`FIB`** (or paste `12 FIB` → `Enter`):
   - **Expected Level 2:** `:Fib: 144`
   - **Expected Level 1:** `:Sec: <elapsed seconds>` (derived from synchronized `8192 Hz` `TICKS`)
3. Type `20` `Enter`, then press **`FIB`**:
   - **Expected Level 2:** `:Fib: 6765`
   - **Expected Level 1:** `:Sec: <elapsed seconds>`
4. **Clock Speed Parity Check:** Toggle **`File → Preferences… → Throttle CPU`** OFF (Accelerated), purge `'FIB' PURGE`, and repeat Method A & Method B — results must be 100% identical with zero dropped or repeated keys.
5. Optional cleanup: run `'FIB' PURGE` when done.
