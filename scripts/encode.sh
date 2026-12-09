#!/usr/bin/env bash
# Cuts and encodes the web videos in videos/ from the raw recordings in raw_videos/
# (git-ignored, left untouched). Each video is written twice: <name>.av1.mp4 (AV1, small,
# for browsers that decode it) and <name>.mp4 (H.264, for the rest); AAC stereo, 30 fps.
# The recordings are HDR (HLG, BT.2020); they are shown as SDR BT.709 the way HLG is meant
# to be on an SDR screen, so their white is the page's white and their colours hold.
# Sped-up stretches keep their sound, its tempo raised at the same pitch.
# Run from the website root: scripts/encode.sh
set -euo pipefail
cd "$(dirname "$0")/.."

FONT=/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf
RAW=raw_videos
OUT=videos
mkdir -p $OUT/highlights $OUT/grasping

SDR="zscale=tin=bt709:pin=2020:min=2020_ncl:t=bt709:p=709:m=709:r=tv,format=yuv420p"

audio() { # the recording's stereo AAC track, as a filtergraph input label
  echo "[0:$(ffprobe -v error -select_streams a -show_entries stream=index,codec_name \
    -of csv=p=0 "$1" | grep aac | cut -d, -f1)]"
}

encode() { # input output (without extension) filtergraph (outputs [v], [a]) [input options...]
  local input=$1 output=$2 graph=$3
  shift 3
  local common=(-pix_fmt yuv420p -r 30 -colorspace bt709 -color_primaries bt709
    -color_trc bt709 -color_range tv -c:a aac -b:a 128k -movflags +faststart)
  ffmpeg -v error -y "$@" -i "$input" \
    -filter_complex "$graph;[v]split[v1][v2];[a]asplit[a1][a2]" \
    -map "[v1]" -map "[a1]" -c:v libx264 -preset slow -crf 21 "${common[@]}" "$output.mp4" \
    -map "[v2]" -map "[a2]" -c:v libaom-av1 -crf 30 -b:v 0 -cpu-used 6 -row-mt 1 -tiles 2x2 \
    "${common[@]}" "$output.av1.mp4"
  echo "$output $(du -h "$output.mp4" | cut -f1) h264, $(du -h "$output.av1.mp4" | cut -f1) av1"
}

# Labels: a clock of the recording's time (top left) and the playback speed (top right).
LABEL="fontfile=$FONT:fontcolor=white:fontsize=48:box=1:boxcolor=black@0.45:boxborderw=16"
clock() { echo "drawtext=$LABEL:x=32:y=32:text='%{eif\:trunc(t/60)\:d}\:%{eif\:mod(trunc(t),60)\:d\:2}'"; }
speed() { echo "drawtext=$LABEL:x=w-tw-32:y=32:text='$1×'"; }

# The marker-spinning camera is portrait; a square around the hand.
PEN_CROP="crop=1080:1080:0:780"
# The screwing inset: the screw and the block at 2x, framed in white, over the empty wall at
# the top left.
INSET="crop=320:180:735:690,scale=640:360:flags=lanczos,pad=648:368:4:4:white"

# 1. Highlights, at full resolution.
HAMMER=$RAW/hammer_10_trials_edited.mp4
encode $HAMMER $OUT/highlights/hammer "[0:v]$SDR[v];$(audio $HAMMER)anull[a]"

PEN=$RAW/pen_closeloop_1min.MOV
encode $PEN $OUT/highlights/marker \
  "[0:v]$SDR,$PEN_CROP,$(clock),split=3[v0][v1][v2];
   $(audio $PEN)asplit=3[a0][a1][a2];
   [v0]trim=0:8,setpts=PTS-STARTPTS[va];   [a0]atrim=0:8,asetpts=PTS-STARTPTS[aa];
   [v1]trim=8:52,setpts=(PTS-STARTPTS)/4,fps=30,$(speed 4)[vb];
   [a1]atrim=8:52,asetpts=PTS-STARTPTS,atempo=2,atempo=2[ab];
   [v2]trim=52:60,setpts=PTS-STARTPTS[vc]; [a2]atrim=52:60,asetpts=PTS-STARTPTS[ac];
   [va][aa][vb][ab][vc][ac]concat=n=3:v=1:a=1[v][a]"

SCREW=$RAW/screw.MOV
encode $SCREW $OUT/highlights/screw \
  "[0:v]$SDR,split[full][zoom];[zoom]$INSET[inset];[full][inset]overlay=40:40,split=3[v0][v1][v2];
   $(audio $SCREW)asplit=3[a0][a1][a2];
   [v0]trim=7:20,setpts=PTS-STARTPTS[va];    [a0]atrim=7:20,asetpts=PTS-STARTPTS[aa];
   [v1]trim=20:100,setpts=(PTS-STARTPTS)/8,fps=30,$(speed 8)[vb];
   [a1]atrim=20:100,asetpts=PTS-STARTPTS,atempo=2,atempo=2,atempo=2[ab];
   [v2]trim=100:108,setpts=PTS-STARTPTS[vc]; [a2]atrim=100:108,asetpts=PTS-STARTPTS[ac];
   [va][aa][vb][ab][vc][ac]concat=n=3:v=1:a=1[v][a]"

# 2. Functional grasping: 4:3, cropped to the hand and the object.
grasp() { # name input crop
  encode $RAW/grasp/$2 $OUT/grasping/$1 \
    "[0:v]$SDR,$3,scale=960:720:flags=lanczos,setsar=1[v];$(audio $RAW/grasp/$2)anull[a]"
}
grasp bowl bowl.mov "crop=1149:862:38:0"
grasp mug cup.MOV "crop=1440:1080:400:0"
grasp pan pan.mov "crop=1315:986:40:0"
grasp plate plate.MOV "crop=1440:1080:400:0"
grasp marker marker.MOV "crop=1440:1080:240:0"
