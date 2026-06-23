#!/bin/bash
# Crop the Android status bar (~135px) off raw 1080x2400 captures before framing.
# Run from repo root. Outputs to /tmp/psframes/cropped/.
mkdir -p /tmp/psframes/cropped
for f in 1_today_paper 2_stones 3_themes 4_notes_empty 5_today_night; do
  magick "store_screenshots/$f.png" -crop 1080x2265+0+135 +repage "/tmp/psframes/cropped/$f.png"
done
echo "cropped to /tmp/psframes/cropped/"
