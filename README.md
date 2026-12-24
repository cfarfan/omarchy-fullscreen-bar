# omarchy-fullscreen-bar

**A title bar for full-screen windows in [Omarchy](https://omarchy.org/):** push the pointer to
the top of a full-screen window and a bar slides down with its title, a close button and an exit
full screen button.

It's an Omarchy shell plugin (Quickshell/QML). While a window is full screen, a 3 px invisible
strip waits along the top of its screen; touching it reveals the bar, and moving away hides it.

## Which windows get the bar

Only full-screen windows tagged `space-fullscreen`. Games and videos that go full screen on their
own are left alone, so the strip never gets in their way.

[omarchy-spaces](https://github.com/cfarfan/omarchy-spaces) does the tagging: its `fullscreen.lua`
puts a window full screen in a Space of its own, tags it, and provides
`o.space_fullscreen(address)`, which the exit button calls with `hyprctl eval`. Without it (or a
config of your own that does the same), the plugin does nothing.

The close button closes the window directly through Hyprland.

## Install

```bash
git clone https://github.com/cfarfan/omarchy-fullscreen-bar.git ~/.config/omarchy/plugins/cfarfan.fullscreen-bar
omarchy plugin enable cfarfan.fullscreen-bar
```

## License

[MIT](LICENSE)
