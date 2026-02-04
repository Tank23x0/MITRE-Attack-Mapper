# MITRE Attack Mapper

## 🧭 Overview
MITRE Attack Mapper is a PowerShell GUI that turns a short incident description into an interactive MITRE ATT&CK map. Type up to 255 characters, and the matrix filters and highlights the tactics that match your keywords in real-time. Export the current map for incident response briefings or presentations.

## ✨ Features
- Real-time keyword matching and auto-filtering of MITRE ATT&CK tactics.
- Interactive PowerShell GUI with collapsible cards.
- Export the current map view to a PNG for reports and presentations.
- MITRE ATT&CK source link included for quick reference.

## ✅ Requirements
- Windows PowerShell 5.1+ or PowerShell 7+.
- .NET Framework (for WPF) available on Windows.

## 🧩 Source URLs
- MITRE ATT&CK Enterprise Matrix: https://attack.mitre.org/matrices/enterprise/

## 🛠️ Setup (one-time)
Run the setup script to validate your PowerShell environment and execution policy.

```powershell
./scripts/setup.ps1
```

## ▶️ Run (start the GUI)
Use the run script to launch the application.

```powershell
./scripts/run.ps1
```

## 🧪 How to Follow Along (workflow)
1. Start the app with `./scripts/run.ps1`.
2. Type a short incident statement (up to 255 characters).
3. Watch the MITRE ATT&CK map auto-filter and highlight matching tactics.
4. Click **Export Map** to save a PNG for your briefing deck.

## 🧠 Keyword Matching Logic
- Each word in the input is compared to tactic keywords.
- Matching tactics stay visible and highlight in green.
- Non-matching tactics collapse to keep focus on relevant areas.

## 🗂️ Repository Layout
- `src/AttackMapper.ps1`: Main WPF GUI application.
- `data/attack-map.json`: MITRE ATT&CK tactics and keyword map.
- `scripts/setup.ps1`: Environment validation (one-time).
- `scripts/run.ps1`: Launch the GUI.

## 📦 Exporting the Map
Click **Export Map** to save the current map view as a PNG file. This is ideal for incident response snapshots when chat or ticket systems are down.

## 🔧 Customize the Mapping
Edit `data/attack-map.json` to tune keywords, add tactics, or adapt to your org’s terminology.
