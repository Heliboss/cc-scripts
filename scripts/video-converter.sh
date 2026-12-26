#!/bin/sh
set -e
width=164
height=81
video=$1
cwd=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}" )" && pwd)
if (( width % 2 == 1 )); then
  echo "Width must be even!"
  exit
fi
mkdir -p $cwd/temp
if [ ! -f $video ]; then
  yt-dlp $video -t mkv -o $cwd/temp/video.mkv
  video=$cwd/temp/video.mkv
fi
ffmpeg -i $video -vf \
  "fps=20,scale=$width:$height:flags=lanczos,palettegen=max_colors=16:reserve_transparent=0" \
  $cwd/temp/palette.png -y
ffmpeg -i $video -i $cwd/temp/palette.png -filter_complex \
  "[0:v]fps=20,scale=$width:$height:flags=lanczos[scaled]; \
  [scaled][1:v]paletteuse=dither=bayer:bayer_scale=3[out]" -y \
  -map "[out]" -f rawvideo -pix_fmt rgb24 $cwd/temp/video.rgb
mkdir -p $cwd/output
ffmpeg -i $video -vn -ac 1 -c:a dfpwm $cwd/output/audio.dfpwm -ar 48k -y
echo $width > $cwd/output/palette.color
echo $height >> $cwd/output/palette.color
mapfile -t c < <(magick $cwd/temp/palette.png -depth 8 txt:- | grep -oE '[A-Fa-f0-9]{6}' | head -16)
for color in ${c[@]}; do
  echo $color
done >> $cwd/output/palette.color
./bin/rgb_to_blit
rm -r $cwd/temp
