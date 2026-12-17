#!/bin/bash

(
    # put monitor into Standy mode
    ddcutil setvcp d6 2
    # set screensaver to 1 second.
    xset s 1
    # wait 3 seconds, screensaver kicks in, video
    # card stops putting out signal.
    sleep 3
    # reset screensaver to 600 seconds, which does not
    # actually wake video card back up.
    xset s 600
    # reset monitor to DPM: On mode, so since video card
    # is now not putting out a signal, means it stays in Standby.
    ddcutil setvcp d6 1
    # wiggle mouse or hit key to wake monitor back up.
)&

exit 0
