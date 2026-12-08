## Install

Download `peek-desktop-1.0.0.plasmoid` from the Releases page, then:

```bash
kpackagetool6 -t Plasma/Applet -i peek-desktop-1.0.0.plasmoid
```

Or in Plasma: Add Widgets → Get New Widgets → Install Widget From Local File.

Update with `-u` instead of `-i`, then run `systemctl --user restart plasma-plasmashell`.

Note: It may flicker back and forth during peek when quickly moving the cursor to bottom right corner if the floating taskbar is enabled, so disable it or don't move the cursor to bottom right corner, place it a bit about on the right edge of the taskbar.
