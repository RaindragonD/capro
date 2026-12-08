#!/usr/bin/env bash
# Cuts and encodes the web videos in videos/ from the raw recordings in raw_videos/
# (git-ignored, left untouched): H.264, 30 fps, no audio, moov atom first.
# Run from the website root: scripts/encode.sh
set -euo pipefail
cd "$(dirname "$0")/.."

FONT=/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf
RAW=raw_videos
OUT=videos
mkdir -p $OUT/highlights $OUT/grasping $OUT/full

encode() { # input output filtergraph [extra input options...]
  local input=$1 output=$2 graph=$3
  shift 3
  ffmpeg -v error -y "$@" -i "$input" -filter_complex "$graph" -map "[v]" -an \
    -c:v libx264 -preset slow -crf 26 -pix_fmt yuv420p -r 30 -movflags +faststart "$output"
  echo "$output $(du -h "$output" | cut -f1)"
}

# Labels: a clock of the recording's time (top left) and the playback speed (top right).
LABEL="fontfile=$FONT:fontcolor=white:fontsize=34:box=1:boxcolor=black@0.45:boxborderw=12"
clock() { echo "drawtext=$LABEL:x=24:y=24:text='%{eif\:trunc(t/60)\:d}\:%{eif\:mod(trunc(t),60)\:d\:2}'"; }
speed() { echo "drawtext=$LABEL:x=w-tw-24:y=24:text='$1×'"; }

# The marker-spinning camera is portrait; a square around the hand.
PEN_CROP="crop=1080:1080:0:780,scale=720:720"
# The screwing zoom: 2x on the screwdriver's shaft and the block, eased in and out over 20 frames.
EASE="st(0,clip(min(on,300-on)/20,0,1));ld(0)*ld(0)*(3-2*ld(0))"
ZOOM="zoompan=z='1+($EASE)':x='900-iw/zoom/2':y='620-ih/zoom/2':d=1:s=1280x720:fps=30"

# 1. Highlights.
encode $RAW/hammer_10_trials_edited.mp4 $OUT/highlights/hammer.mp4 \
  "[0:v]scale=1280:720[v]" -ss 26.5 -t 17

encode $RAW/pen_closeloop_1min.MOV $OUT/highlights/marker.mp4 \
  "[0:v]$PEN_CROP,$(clock),split=3[a][b][c];
   [a]trim=0:8,setpts=PTS-STARTPTS[a1];
   [b]trim=8:52,setpts=(PTS-STARTPTS)/4,fps=30,$(speed 4)[b1];
   [c]trim=52:60,setpts=PTS-STARTPTS[c1];
   [a1][b1][c1]concat=n=3[v]"

encode $RAW/screw.MOV $OUT/highlights/screw.mp4 \
  "[0:v]split=3[a][b][c];
   [a]trim=7:20,setpts=PTS-STARTPTS,scale=1280:720[a1];
   [b]trim=20:100,setpts=(PTS-STARTPTS)/8,fps=30,$ZOOM,$(speed 8)[b1];
   [c]trim=100:108,setpts=PTS-STARTPTS,scale=1280:720[c1];
   [a1][b1][c1]concat=n=3[v]"

# 2. Functional grasping: 4:3, cropped to the hand and the object.
grasp() { # name input crop
  encode $RAW/grasp/$2 $OUT/grasping/$1.mp4 "[0:v]$3,scale=960:720,setsar=1[v]"
}
grasp bowl bowl.mov "crop=1149:862:38:0"
grasp mug cup.MOV "crop=1440:1080:400:0"
grasp pan pan.mov "crop=1315:986:40:0"
grasp plate plate.MOV "crop=1440:1080:400:0"
grasp marker marker.MOV "crop=1440:1080:240:0"

# 3. Full runs at real time.
encode $RAW/hammer_10_trials_edited.mp4 $OUT/full/hammer.mp4 "[0:v]scale=1280:720[v]"
encode $RAW/pen_closeloop_1min.MOV $OUT/full/marker.mp4 "[0:v]$PEN_CROP,$(clock)[v]"
encode $RAW/screw.MOV $OUT/full/screw.mp4 "[0:v]scale=1280:720[v]"
