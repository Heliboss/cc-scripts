#!/bin/sh
set -e
width=164
height=81
video=$1
cwd=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}" )" && pwd)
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
mapfile -t c < <(magick $cwd/temp/palette.png -depth 8 txt:- | grep -oE '[A-Fa-f0-9]{6}' | head -16)
for color in ${c[@]}; do
  echo $color
done > $cwd/output/palette.color
declare -A lut=(
  ["${c[0]:0:2} ${c[0]:2:2} ${c[0]:4:2}"]=0  ["${c[1]:0:2} ${c[1]:2:2} ${c[1]:4:2}"]=1
  ["${c[2]:0:2} ${c[2]:2:2} ${c[2]:4:2}"]=2  ["${c[3]:0:2} ${c[3]:2:2} ${c[3]:4:2}"]=3
  ["${c[4]:0:2} ${c[4]:2:2} ${c[4]:4:2}"]=4  ["${c[5]:0:2} ${c[5]:2:2} ${c[5]:4:2}"]=5
  ["${c[6]:0:2} ${c[6]:2:2} ${c[6]:4:2}"]=6  ["${c[7]:0:2} ${c[7]:2:2} ${c[7]:4:2}"]=7
  ["${c[8]:0:2} ${c[8]:2:2} ${c[8]:4:2}"]=8  ["${c[9]:0:2} ${c[9]:2:2} ${c[9]:4:2}"]=9
  ["${c[10]:0:2} ${c[10]:2:2} ${c[10]:4:2}"]=a ["${c[11]:0:2} ${c[11]:2:2} ${c[11]:4:2}"]=b
  ["${c[12]:0:2} ${c[12]:2:2} ${c[12]:4:2}"]=c ["${c[13]:0:2} ${c[13]:2:2} ${c[13]:4:2}"]=d
  ["${c[14]:0:2} ${c[14]:2:2} ${c[14]:4:2}"]=e ["${c[15]:0:2} ${c[15]:2:2} ${c[15]:4:2}"]=f
)
b=""
i=0
while read -r line; do
  b+=${lut[${line^^}]}
  if (( ++i == width )); then
    echo $b
    b=""
    i=0
  fi
done < <(od -An -vt x1 -w3 $cwd/temp/video.rgb) > $cwd/output/video.blit
rm -r $cwd/temp
