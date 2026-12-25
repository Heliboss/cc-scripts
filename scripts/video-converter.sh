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
ffmpeg -i $video -vn -ac 1 -c:a dfpwm $cwd/output/audio.dfpwm -ar 48k
i=1
while read -r line; do
  case "${line^^}" in
    "$c1")  echo -n "0" ;;
    "$c2")  echo -n "1" ;;
    "$c3")  echo -n "2" ;;
    "$c4")  echo -n "3" ;;
    "$c5")  echo -n "4" ;;
    "$c6")  echo -n "5" ;;
    "$c7")  echo -n "6" ;;
    "$c8")  echo -n "7" ;;
    "$c9")  echo -n "8" ;;
    "$c10") echo -n "9" ;;
    "$c11") echo -n "a" ;;
    "$c12") echo -n "b" ;;
    "$c13") echo -n "c" ;;
    "$c14") echo -n "d" ;;
    "$c15") echo -n "e" ;;
    "$c16") echo -n "f" ;;
  esac
  if (( i % width == 0 )); then
    echo ""
  fi
  (( ++i ))
done < <(dd if=$cwd/temp/video.rgb status=progress \
  | od -An -vt x1 -w3 | tr -d ' ') > $cwd/output/video.blit
rm -r $cwd/temp
