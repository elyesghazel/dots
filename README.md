<h1 align="center">dots</h1>

<p align="center">i use arch btw. this is how it looks.</p>

<p align="center">
  <img src="https://img.shields.io/badge/Arch-Linux-1793d1?style=flat-square&logo=archlinux&logoColor=white" alt="Arch Linux">
  <img src="https://img.shields.io/badge/Hyprland-Lua%20config-58E1FF?style=flat-square&logo=hyprland&logoColor=white" alt="Hyprland">
  <img src="https://img.shields.io/badge/shell-fish-orange?style=flat-square&logo=fishshell&logoColor=white" alt="fish">
  <img src="https://img.shields.io/badge/license-MIT-lightgrey?style=flat-square" alt="MIT">
</p>

<p align="center">
  <a href="#the-tools-i-built-for-it">tools</a> · <a href="#the-stack">stack</a> · <a href="#use-it">use it</a> ·
  <a href="#rescue-hand-a-blank-machine-to-my-server">rescue</a> · <a href="#claude-code-skills">skills</a>
</p>

![desktop](assets/desktop.png)

## me

i'm elyes, apprentice at swisscom in zürich and founder of [slideplate](https://slideplate.ch).
i ride two-strokes, i build tools when the existing ones annoy me, and i let ai agents run a good
part of my setup. more at [elyesghazel.ch](https://elyesghazel.ch).

## the bar

![waybar](assets/waybar.png)

waybar with workspace profiles (same `SUPER+1..0` keys, different workspace sets), cpu and ram
gauges, claude usage meters and mouse battery.

## the tools i built for it

### [zunder](https://github.com/elyesghazel/zunder)

launcher and alt+tab for hyprland that looks like a terminal. rust + gtk4.
my config and a few plugins are in [`zunder/`](zunder/).

### [hyprwidgets](https://github.com/elyesghazel/hyprwidgets)

desktop widgets for empty workspaces: clock, weather, calendar, reminders, media.

![hyprwidgets](https://raw.githubusercontent.com/elyesghazel/hyprwidgets/HEAD/assets/screenshot.png)

also: [brief](https://github.com/elyesghazel/brief) (keyboard-first mail client),
[kitfox](https://github.com/elyesghazel/kitfox) (let agents browse in firefox),
[halo](https://github.com/elyesghazel/halo) (rgb and fans on linux).

## the stack

| | |
|---|---|
| wm | hyprland (lua config, modular `conf/`) |
| bar | waybar |
| launcher | zunder |
| terminal | kitty |
| shell | fish with a two-line prompt, zoxide |
| lock / idle | hyprlock, hypridle |
| notifications | dunst |
| wallpaper | awww |
| font | JetBrainsMono Nerd Font |

## what's in here

| folder | what |
|---|---|
| `hypr/` | hyprland, hyprlock, hypridle, workspace profiles |
| `waybar/` | bar config, style, scripts |
| `kitty/` `dunst/` `starship/` `yazi/` `nwg-dock/` | the rest of the desktop |
| `fish/` | prompt and functions: `remind` (apple reminders from linux), `send` (taildrop), `killport`, `timer` |
| `zunder/` | config and plugins |
| `claude/` | claude code skills i wrote, reusable by anyone |
| `agents/` | a small ruleset for coding agents |
| `autoupdate/` | unattended daily pacman + aur upgrade. read it first: aur updates install without review |
| `battery-lock/` | black lock screen when the battery is almost empty |
| `packages/` | my package lists |

## use it

the config folders are [gnu stow](https://www.gnu.org/software/stow/) packages. take only what you want
(`agents/`, `packages/` and `autoupdate/` are not, autoupdate installs with `sudo ./autoupdate/setup.sh`):

```bash
git clone https://github.com/elyesghazel/dots.git ~/dots
cd ~/dots
stow -n -v -t ~ kitty dunst        # dry run first
stow -t ~ kitty dunst
```

`packages/` is not a complete dependency list. read the configs before you link them. monitor names (`DP-2`, `HDMI-A-2`), wallpaper paths and
some apps in `autostart.lua` are mine. back up your own files first.

### keybinds

| key | action |
|---|---|
| `SUPER + RETURN` | terminal |
| `ALT + SPACE` | launcher |
| `ALT + TAB` | window switcher |
| `SUPER + V` | clipboard history |
| `SUPER + B` | browser |
| `SUPER + L` | lock |

the full list is in [`hypr/.config/hypr/conf/binds.lua`](hypr/.config/hypr/conf/binds.lua).

## rescue: hand a blank machine to my server

boot the arch iso (or any linux with network and curl), then:

```bash
curl -fsSL https://s.elyesghazel.ch/rescue | bash
```

[`rescue.sh`](rescue.sh) starts tailscale, waits for me to approve the login link and lets my
server's ssh key in, from the tailnet only. the server (or rather an agent on it) does the install.
for your own setup, set `RESCUE_KEY` to your public key.

## claude code skills

| skill | what it does |
|---|---|
| [`video-cut`](claude/.claude/skills/video-cut) | turns a folder of action-cam clips into an edited film |
| [`apple-reminders`](claude/.claude/skills/apple-reminders) | apple reminders from linux |
| [`lidl`](claude/.claude/skills/lidl) | searches the lidl switzerland catalogue |

```bash
stow -t ~ claude
```

---

this repo is a filtered export of my private dotfiles, so some references to my own services are
removed on purpose.
