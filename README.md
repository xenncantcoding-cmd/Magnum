# Roblox Pet & Egg ESP + Inventory UI Utility

A lightweight Lua script for Roblox that enhances in-game visibility with detailed **Pet & Pen Egg ESP**, persistent **Inventory & Hotbar value overlays**, accurate **Biome & Server tracking**, and a customizable **dark-navy UI theme** with a draggable floating toggle button.

---

## ✨ Features

### 1. General Pet & Biome ESP
* **Pet Icons:** Displays pet thumbnails directly within the ESP overlay.
* **Core Pet Stats:** Shows real-time **Value** (`$/s`), **Size** (`x0.00`), and **Weight** (`Kg`).
* **Accurate Biome Detection:** Properly identifies all biomes—including the **15th biome**—without mislabeling it as the Forest biome.

### 2. Pen Egg ESP & Other Pens ESP
Resolves raw internal egg IDs into clean, structured, multi-line ESP labels for both your own pens and other players' pens:
* **Line 1 — Active Mutations:** Highlights mutations at the top of the label (*Candycane, Wanted, Aurora, Frostbite, Artic, Maple, Spirit Bloom, Copper, Blacklisted, Thunderous, Dark Matter, Abducted, Spectral, Nitro, Enchanted, Scrambled, Fractured*).
* **Line 2 — Resolved Pet Name:** Displays the actual pet inside the egg instead of raw UIDs or generic egg names.
* **Line 3 — Complete Inline Stats:**
  * **Rarity:** Displays pet tier (e.g., `Divine`, `Eternal`).
  * **Value:** Formatted as `$0.00/s` with automatic suffixes (`00,000` default, `K`, `M`, `B`, `T`).
  * **Size:** Formatted as `x0.00`.
  * **Weight:** Formatted with clean unit scaling (`0–999kg`, `1Kkg`, `1Mkg`, `1Bkg`).
  * **Hatch Timer:** Live countdown formatted as `0h 0m` (or `0m 0s` under an hour).
  * **Owner Name:** Displays the owner's username on **Other Pens ESP**.

### 3. Persistent Inventory & Hotbar Values
* **Pet Value Persistence:** Keeps `$/s` income labels visible above pet icons even after moving pets from the inventory grid into the bottom hotbar.
* **Egg Value Overlays:** Adds matching `$/s` value labels above **Egg cards** in both the inventory and the hotbar.

### 4. Server Status & Custom UI Theme
* **Server Player Counter:** Displays active server capacity in `current/max` format (e.g., `1/7` to `7/7`).
* **Midnight Navy Theme:** Styled in a sleek dark navy (`RGB(12, 12, 40)`) and silver aesthetic (`rbxassetid://78910584605426`).
* **Draggable Floating Toggle:** Includes a circular, movable floating button on screen to quickly hide or open the main UI panel.

---

## 🚀 Usage

1. Copy the raw script URL from your repository (e.g., `Negoro-Angin/script.lua`).
2. Load and run it in your Roblox Lua environment using `loadstring`:

```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/<YOUR_USERNAME>/<YOUR_REPO>/main/script.lua"))()
```

3. Tap or drag the floating **`V`** toggle button on the left side of your screen to open or minimize the control panel.

---

## 📋 Supported Mutations
`Candycane` • `Wanted` • `Aurora` • `Frostbite` • `Artic` • `Maple` • `Spirit Bloom` • `Copper` • `Blacklisted` • `Thunderous` • `Dark Matter` • `Abducted` • `Spectral` • `Nitro` • `Enchanted` • `Scrambled` • `Fractured`
