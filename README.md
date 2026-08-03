

```markdown
# PixelXP Start Menu

**Windows XP–style Start Menu for KDE Plasma 5**

A faithful recreation of the classic Windows XP Start Menu as a Plasma applet.  
Built on top of the [Avalon Menu](https://store.kde.org/p/1386465/) plasmoid and visually redesigned to match the original XP look while keeping full KDE integration.

![Screenshot](xp-start-menu-screenshot.png)

---

## Features

- Classic two-column Windows XP layout
- Authentic XP-style Start button
- User avatar + username header with XP blue gradient
- Left panel: pinned / recent applications + “All Programs”
- Right panel: My Computer, Documents, Music, Pictures, Control Panel, Search, Run…
- XP-style footer with **Log Off** and **Turn Off Computer** buttons
- Custom XP icons
- Search support (with optional extra runners)
- Keyboard navigation
- Fully integrated with Plasma (favorites, drag & drop, power management, etc.)

---

## Requirements

- **KDE Plasma 5** (Plasma 6 is **not** supported at the moment)
- Qt 5 / KF5

---

## Installation

### Method 1 — Recommended (`plasmapkg2`)

1. Download or clone this repository.
2. Open a terminal in the folder that contains `metadata.desktop`.
3. Install / upgrade the plasmoid:

```bash
# Install
plasmapkg2 --install .

# Or upgrade if already installed
plasmapkg2 --upgrade .
```

### Method 2 — Manual

```bash
# Create the plasmoids directory if it doesn't exist
mkdir -p ~/.local/share/plasma/plasmoids/

# Copy the plasmoid (folder MUST be named exactly like the plugin ID)
cp -r xp-start-menu-avalon ~/.local/share/plasma/plasmoids/org.archon.pixelxpstart.avalon
```

> **Important:** The target folder name must be `org.archon.pixelxpstart.avalon`  
> (this is the value of `X-KDE-PluginInfo-Name` in `metadata.desktop`).

### Restart Plasma

After installation run:

```bash
kquitapp5 plasmashell && kstart5 plasmashell
```

or simply log out and log back in.

---

## How to use

1. Right-click on the panel → **Add Widgets…**
2. Search for **“Windows XP Start”**
3. Drag it onto the panel (preferably the left side, like a real Start button)

**Alternative way:**
- Right-click an existing application launcher → **Show Alternatives…** → select **Windows XP Start**

---

## Configuration

Right-click the Start button → **Configure Windows XP Start…**

Available options:

- Custom icon / Start button image
- Application name format (Name only / Description only / etc.)
- Switch categories on hover
- Expand search to bookmarks, files and emails
- Number of visible rows

---

## Credits

- **Original Avalon Menu** — [adhe](https://store.kde.org/p/1386465/)
- **Windows XP visual redesign & QML modifications** — Project ARCHON / TheHOST
- **Icons** — derived from the Windows-XP icon theme  
  (see `AUTHORS` and `COPYING` for original authors and license)

---

## License

- **Code**: GPL-2.0-or-later (inherited from Avalon Menu / Kicker)
- **Icons & visual assets**: see `COPYING` and `AUTHORS`  
  (Windows-XP icon theme, CC BY-NC-SA in some cases)

---

## Notes / Known limitations

- Designed and tested only on **Plasma 5**.
- Plasma 6 uses a completely different QML API — a port would require significant work.
- The “Log Off” button currently locks the screen (Plasma power management behaviour).
- “Turn Off Computer” opens the standard Plasma shutdown dialog.

---

Enjoy the nostalgia! 🟦
```

