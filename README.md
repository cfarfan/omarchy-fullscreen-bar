# omarchy-fullscreen-bar

**The macOS full-screen title bar for [Omarchy](https://omarchy.org/):** push the pointer to the
top of a full-screen window and a bar slides down with its title, a close button and an exit
full screen button.

It's an Omarchy shell plugin (Quickshell/QML). While a window is full screen, a 3 px invisible
strip waits along the top of its screen; touching it reveals the bar, and moving away hides it.

## Which windows get the bar

Only full-screen windows tagged `mac-space`. Games and videos that go full screen on their own
are left alone, so the strip never gets in their way.

Tagging is up to your Hyprland config. The plugin expects:

- full-screen windows you want the bar on to carry the tag `mac-space`
  (`hl.dsp.window.tag({ tag = "+mac-space", window = ... })`);
- a Lua function `o.mac_fullscreen(address)` that takes a window out of full screen,
  which the exit button calls with `hyprctl eval`.

It was written alongside a macOS-style "full screen in its own Space" Lua config that does both.
That config is not part of this repo. Without one, the plugin does nothing.

The close button closes the window directly through Hyprland.

## Install

```bash
git clone https://github.com/cfarfan/omarchy-fullscreen-bar.git ~/.config/omarchy/plugins/cfarfan.fullscreen-bar
omarchy plugin enable cfarfan.fullscreen-bar
```

## License

[MIT](LICENSE)
