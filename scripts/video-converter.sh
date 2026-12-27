#!/bin/sh
set -e
width=164
height=81
fps=20
video=$1
cwd=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}" )" && pwd)
if (( width % 2 == 1 )); then
  echo "Width must be even!"
  exit
elif (( width > 255 || height > 255 || fps > 255 )); then
  echo "Width, height, and fps cannot exceed 255!"
  exit
elif (( width < 0 || height < 0 || fps < 0 )); then
  echo "Width, height, and fps cannot be negative!"
fi
mkdir -p $cwd/temp
if [ ! -f $video ]; then
  yt-dlp $video -o $cwd/temp/video
  video=$cwd/temp/video.webm
fi
ffmpeg -i $video -filter_complex \
  "[0:v]split[a][b]; \
  [a]fps=10,scale=82:40:scaler=lanczos,palettegen=max_colors=16:reserve_transparent=0[pgen]; \
  [pgen]split[puse][pout]; \
  [b]fps=$fps,scale=$width:$height:scaler=lanczos[scaled]; \
  [scaled][puse]paletteuse=dither=bayer:bayer_scale=5[out]" \
  -map "[pout]" -update 1 -frames:v 1 $cwd/temp/palette.png \
  -map "[out]" -f rawvideo -pix_fmt rgb24 -y $cwd/temp/video.rgb
filesize=$(stat -c%s $cwd/temp/video.rgb)
framesize=$(( width * height * 3 ))
if (( filesize / framesize % 2 != 0 )); then
  truncate -s $(( filesize -= framesize )) $cwd/temp/video.rgb
fi
mkdir -p $cwd/output
printf '%b' '\x63\xdd' > $cwd/output/video.bv2
printf '%b' "\x$(printf '%02x' $width)" >> $cwd/output/video.bv2
printf '%b' "\x$(printf '%02x' $height)" >> $cwd/output/video.bv2
printf '%b' "\x$(printf '%02x' $fps)" >> $cwd/output/video.bv2
mapfile -t c < <(magick $cwd/temp/palette.png -depth 8 txt:- | grep -oE '[A-Fa-f0-9]{6}' | head -16)
for color in ${c[@]}; do
  printf '%b' "\x${color:0:2}"
  printf '%b' "\x${color:2:2}"
  printf '%b' "\x${color:4:2}"
done >> $cwd/output/video.bv2
vsize=$(( filesize / (2 * framesize) ))
printf '%b' $(printf '\\x%02x\\x%02x\\x%02x' \
  $((vsize >> 16 & 255)) \
  $((vsize >> 8 & 255)) \
  $((vsize & 255))) >> $cwd/output/video.bv2
./bin/rgb_to_blit
ffmpeg -i $video -vn -ac 1 -c:a dfpwm -ar 48k -f dfpwm -y - >> $cwd/output/video.bv2
rm -r $cwd/temp
