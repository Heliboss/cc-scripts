#!/bin/sh
set -e
height=81
width=164
video=$1
cwd=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}" )" && pwd)
if [ ! -f $video ]; then
  mkdir -p $cwd/temp
  yt-dlp $video -t mp4 -o $cwd/temp/video.mp4
  video=$cwd/temp/video.mp4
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
  [scaled][1:v]paletteuse=dither=none[out]" \
  -map "[out]" -f rawvideo -pix_fmt rgb24 $cwd/temp/output.rgb
byteperframe=$(( $height * $width * 3 ))
totalframes=$(( $(stat -c%s $cwd/temp/output.rgb) / $byteperframe))
mkdir -p $cwd/output
for (( i=0; i < totalframes; i++ )); do
  exec 3> $cwd/output/frame_$i.lua
  echo -ne "\rFrame: $(( i + 1 ))/$totalframes" >&2
  printf "local frame = {}\n" >&3
  printf "frame.blits = {" >&3
  j=0
  while read -r line; do
    if (( j % width == 0 && j < byteperframe / 3 )); then
      printf "\"" >&3
    fi
    case "${line^^}" in
      "$c1")  printf "0" >&3 ;;
      "$c2")  printf "1" >&3 ;;
      "$c3")  printf "2" >&3 ;;
      "$c4")  printf "3" >&3 ;;
      "$c5")  printf "4" >&3 ;;
      "$c6")  printf "5" >&3 ;;
      "$c7")  printf "6" >&3 ;;
      "$c8")  printf "7" >&3 ;;
      "$c9")  printf "8" >&3 ;;
      "$c10") printf "9" >&3 ;;
      "$c11") printf "a" >&3 ;;
      "$c12") printf "b" >&3 ;;
      "$c13") printf "c" >&3 ;;
      "$c14") printf "d" >&3 ;;
      "$c15") printf "e" >&3 ;;
      "$c16") printf "f" >&3 ;;
    esac
    if (( (j + 1) % width == 0 )); then
      printf "\"," >&3
    fi
    (( ++j ))
  done < <(od -An -vt x1 -j $(( byteperframe * i )) -N $byteperframe \
    $cwd/temp/output.rgb | tr -d ' \n' | fold -w6 | sed '$a\\')
  printf "}\n" >&3
  printf "return frame" >&3
  exec 3>&-
done
rm -r $cwd/temp
