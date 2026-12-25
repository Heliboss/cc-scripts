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
c1="F0F0F0"
c2="F2B233"
c3="E57FD8"
c4="99B2F2"
c5="DEDE6C"
c6="7FCC19"
c7="F2B2CC"
c8="4C4C4C"
c9="999999"
c10="4C99B2"
c11="B266E5"
c12="3366CC"
c13="7F664C"
c14="57A64E"
c15="CC4C4C"
c16="111111"
magick -size 16x16 xc:black \
  -fill \#$c1 -draw "rectangle 0,0 0,15" \
  -fill \#$c2 -draw "rectangle 1,0 1,15" \
  -fill \#$c3 -draw "rectangle 2,0 2,15" \
  -fill \#$c4 -draw "rectangle 3,0 3,15" \
  -fill \#$c5 -draw "rectangle 4,0 4,15" \
  -fill \#$c6 -draw "rectangle 5,0 5,15" \
  -fill \#$c7 -draw "rectangle 6,0 6,15" \
  -fill \#$c8 -draw "rectangle 7,0 7,15" \
  -fill \#$c9 -draw "rectangle 8,0 8,15" \
  -fill \#$c10 -draw "rectangle 9,0 9,15" \
  -fill \#$c11 -draw "rectangle 10,0 10,15" \
  -fill \#$c12 -draw "rectangle 11,0 11,15" \
  -fill \#$c13 -draw "rectangle 12,0 12,15" \
  -fill \#$c14 -draw "rectangle 13,0 13,15" \
  -fill \#$c15 -draw "rectangle 14,0 14,15" \
  -fill \#$c16 -draw "rectangle 15,0 15,15" \
  $cwd/temp/palette.png
ffmpeg -i $video -i $cwd/temp/palette.png -filter_complex \
  "[0:v]fps=20,scale=$width:$height:flags=neighbor[scaled]; \
  [scaled][1:v]paletteuse=dither=none[out]" -y \
  -map "[out]" -f rawvideo -pix_fmt rgb24 $cwd/temp/video.rgb
mkdir -p $cwd/output
ffmpeg -i $video -vn -ac 1 -c:a dfpwm $cwd/output/audio.dfpwm -ar 48k -y
declare -A lut=(
  ["${c1:0:2} ${c1:2:2} ${c1:4:2}"]=0  ["${c2:0:2} ${c2:2:2} ${c2:4:2}"]=1
  ["${c3:0:2} ${c3:2:2} ${c3:4:2}"]=2  ["${c4:0:2} ${c4:2:2} ${c4:4:2}"]=3
  ["${c5:0:2} ${c5:2:2} ${c5:4:2}"]=4  ["${c6:0:2} ${c6:2:2} ${c6:4:2}"]=5
  ["${c7:0:2} ${c7:2:2} ${c7:4:2}"]=6  ["${c8:0:2} ${c8:2:2} ${c8:4:2}"]=7
  ["${c9:0:2} ${c9:2:2} ${c9:4:2}"]=8  ["${c10:0:2} ${c10:2:2} ${c10:4:2}"]=9
  ["${c11:0:2} ${c11:2:2} ${c11:4:2}"]=a ["${c12:0:2} ${c12:2:2} ${c12:4:2}"]=b
  ["${c13:0:2} ${c13:2:2} ${c13:4:2}"]=c ["${c14:0:2} ${c14:2:2} ${c14:4:2}"]=d
  ["${c15:0:2} ${c15:2:2} ${c15:4:2}"]=e ["${c16:0:2} ${c16:2:2} ${c16:4:2}"]=f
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
