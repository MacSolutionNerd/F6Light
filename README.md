<p align="center">
  <a href="https://buymeacoffee.com/macsolution_nerd"><img src="https://img.shields.io/badge/Buy%20me%20a%20coffee-☕-FFDD00?style=for-the-badge&logo=buymeacoffee&logoColor=black" alt="Buy me a coffee"></a><br>
  <sub>F6Light is free, with no ads and no tracking. If it saves you a trip to Control Center, a coffee helps me keep building small tools like this. Thank you! 🙏</sub>
</p>

<h1 align="center">F6Light</h1>

<p align="center">
  <b>One key for your MacBook's keyboard light.</b><br>
  Press F6: the backlight turns on at its lowest level. Press it again: off.
</p>

<p align="center">
  <img src="https://img.shields.io/badge/macOS-15%20tested-blue" alt="Tested on macOS 15">
  <img src="https://img.shields.io/badge/Apple%20Silicon-MacBook-lightgrey" alt="Apple Silicon MacBook">
  <img src="https://img.shields.io/badge/CPU%20when%20idle-0%25-brightgreen" alt="0% CPU when idle">
  <img src="https://img.shields.io/badge/license-MIT-green" alt="MIT license">
</p>

---

## The problem

Newer MacBooks (2021 and later) no longer have keyboard backlight keys. F5 is Dictation, F6 is Do Not Disturb, and the backlight lives in Control Center, several clicks away.

Most of the time you only want two states: **a soft glow in the dark**, or **off**. Getting there means opening Control Center and dragging a slider.

## What F6Light does

- **F6 toggles the keyboard backlight.** If the light is off, it turns on at the lowest step. If it is on, at any level, it turns off.
- **It reads the real light level on every press**, so it never gets out of sync. If you change the light in Control Center, after a restart or after sleep, the next press still does the right thing.
- **Rapid presses work.** Tap F6 as fast as you like; every press counts.
- **fn+F6 works the same way.**

## Why not Karabiner-Elements?

You can do something similar with a Karabiner rule that sends "brightness down" 16 times and "brightness up" once. It works most of the time, but:

- Karabiner **cannot read the backlight**. It has to remember the state in a variable. That variable resets whenever Karabiner restarts, which happens several times a day (sleep, lock, login). Then F6 turns the light **up** when you wanted it **off**.
- Karabiner keeps a background service running all the time, and it uses some CPU.

F6Light reads the actual hardware state and sleeps until you press the key.

## Install

You need the Xcode Command Line Tools (`xcode-select --install` if you don't have them).

```bash
git clone https://github.com/MacSolutionNerd/F6Light.git
cd F6Light
./install.sh
```

That's it. F6Light starts now and at every login. No permissions to grant, no menu bar icon, no Dock icon.

> If Karabiner-Elements is running, quit it first (or remove its F6 rule). Karabiner takes over the keyboard and F6 never reaches macOS.

## Uninstall

```bash
./uninstall.sh
```

F6 goes back to Do Not Disturb, and the program and its login item are removed.

## How it works

It is one small file, [`main.m`](main.m).

1. **Key mapping:** it uses the same mechanism as Apple's `hidutil` to map F6 (both the Do Not Disturb key and the plain F6 key) to F18. This happens inside macOS's keyboard driver and costs nothing. Any key mappings you already have are kept.
2. **Hotkey:** it registers F18 as a system hotkey. It does not watch your keyboard, so it needs no Accessibility or Input Monitoring permission.
3. **Backlight:** on each press it reads the backlight level and sets it to off or to the lowest step, with a short 0.25 s fade.

When idle it uses **0% CPU** and about 20 MB of memory. It only wakes up when you press F6, and after sleep to put the key mapping back.

### A note on the fade

The fade is required. Asking macOS to set the backlight **instantly** (fade speed 0) hits a bug: the light flashes on and the hardware switches off again about 18 ms later, while the system still reports it as on. With a fade, as the built-in brightness keys use, the light stays on.

## Pairs well with

[**F5Link**](https://github.com/MacSolutionNerd/F5Link): make F5 open your favorite website, like YouTube. Both run side by side and keep each other's key mappings.

## Good to know

- **F6 no longer toggles Do Not Disturb.** You can still turn on Focus from Control Center.
- It uses `CoreBrightness`, a private Apple framework that Control Center itself uses. A future macOS update could change it. If F6 stops working after an update, please open an issue.
- Tested on a MacBook Air (M2) with macOS 15.

## Support

F6Light is free and always will be. If it made your evenings a little easier, you can buy me a coffee:

<p>
  <a href="https://buymeacoffee.com/macsolution_nerd"><img src="https://img.shields.io/badge/Buy%20me%20a%20coffee-☕-FFDD00?style=for-the-badge&logo=buymeacoffee&logoColor=black" alt="Buy me a coffee"></a>
</p>

👉 [buymeacoffee.com/macsolution_nerd](https://buymeacoffee.com/macsolution_nerd)

## License

MIT. See [LICENSE](LICENSE).
