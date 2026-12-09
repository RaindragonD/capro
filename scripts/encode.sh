#!/usr/bin/env bash
# Cuts and encodes the web videos in videos/ from the raw recordings in raw_videos/
# (git-ignored, left untouched): H.264 at 30 fps, AAC stereo, moov atom first.
# The recordings are HDR (HLG, BT.2020); they are tone-mapped to SDR BT.709 so their white
# is the page's white.
# Sped-up stretches keep their sound, its tempo raised at the same pitch.
# Run from the website root: scripts/encode.sh
set -euo pipefail
cd "$(dirname "$0")/.."

FONT=/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf
RAW=raw_videos
OUT=videos
mkdir -p $OUT/highlights $OUT/grasping $OUT/full

audio() { # the recording's stereo AAC track, as a filtergraph input label
  echo "[0:$(ffprobe -v error -select_streams a -show_entries stream=index,codec_name \
    -of csv=p=0 "$1" | grep aac | cut -d, -f1)]"
}

encode() { # input output crf filtergraph (with outputs [v] and [a]) [input options...]
  local input=$1 output=$2 crf=$3 graph=$4
  shift 4
  ffmpeg -v error -y "$@" -i "$input" -filter_complex "$graph" -map "[v]" -map "[a]" \
    -c:v libx264 -preset slow -crf "$crf" -pix_fmt yuv420p -r 30 \
    -colorspace bt709 -color_primaries bt709 -color_trc bt709 -color_range tv \
    -c:a aac -b:a 128k -movflags +faststart "$output"
  echo "$output $(du -h "$output" | cut -f1)"
}

SDR="zscale=t=linear:npl=203,format=gbrpf32le,zscale=p=bt709,tonemap=mobius:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p"

# Labels: a clock of the recording's time (top left) and the playback speed (top right).
LABEL="fontfile=$FONT:fontcolor=white:fontsize=48:box=1:boxcolor=black@0.45:boxborderw=16"
clock() { echo "drawtext=$LABEL:x=32:y=32:text='%{eif\:trunc(t/60)\:d}\:%{eif\:mod(trunc(t),60)\:d\:2}'"; }
speed() { echo "drawtext=$LABEL:x=w-tw-32:y=32:text='$1×'"; }

# The marker-spinning camera is portrait; a square around the hand.
PEN_CROP="crop=1080:1080:0:780"
# The screwing camera is grainy, so its video is denoised (hqdn3d).
# The screwing zoom: 2x on the screwdriver's shaft and the block, eased in and out over 20 frames.
EASE="st(0,clip(min(on,300-on)/20,0,1));ld(0)*ld(0)*(3-2*ld(0))"
ZOOM="zoompan=z='1+($EASE)':x='900-iw/zoom/2':y='620-ih/zoom/2':d=1:s=1920x1080:fps=30"

# 1. Highlights, at full resolution.
HAMMER=$RAW/hammer_10_trials_edited.mp4
encode $HAMMER $OUT/highlights/hammer.mp4 20 "[0:v]$SDR[v];$(audio $HAMMER)anull[a]" -ss 27.25 -t 16.25

PEN=$RAW/pen_closeloop_1min.MOV
encode $PEN $OUT/highlights/marker.mp4 20 \
  "[0:v]$SDR,$PEN_CROP,$(clock),split=3[v0][v1][v2];
   $(audio $PEN)asplit=3[a0][a1][a2];
   [v0]trim=0:8,setpts=PTS-STARTPTS[va];   [a0]atrim=0:8,asetpts=PTS-STARTPTS[aa];
   [v1]trim=8:52,setpts=(PTS-STARTPTS)/4,fps=30,$(speed 4)[vb];
   [a1]atrim=8:52,asetpts=PTS-STARTPTS,atempo=2,atempo=2[ab];
   [v2]trim=52:60,setpts=PTS-STARTPTS[vc]; [a2]atrim=52:60,asetpts=PTS-STARTPTS[ac];
   [va][aa][vb][ab][vc][ac]concat=n=3:v=1:a=1[v][a]"

SCREW=$RAW/screw.MOV
encode $SCREW $OUT/highlights/screw.mp4 20 \
  "[0:v]$SDR,hqdn3d=2:2:6:6,split=3[v0][v1][v2];
   $(audio $SCREW)asplit=3[a0][a1][a2];
   [v0]trim=7:20,setpts=PTS-STARTPTS[va];    [a0]atrim=7:20,asetpts=PTS-STARTPTS[aa];
   [v1]trim=20:100,setpts=(PTS-STARTPTS)/8,fps=30,$ZOOM,$(speed 8)[vb];
   [a1]atrim=20:100,asetpts=PTS-STARTPTS,atempo=2,atempo=2,atempo=2[ab];
   [v2]trim=100:108,setpts=PTS-STARTPTS[vc]; [a2]atrim=100:108,asetpts=PTS-STARTPTS[ac];
   [va][aa][vb][ab][vc][ac]concat=n=3:v=1:a=1[v][a]"

# 2. Functional grasping: 4:3, cropped to the hand and the object.
grasp() { # name input crop
  encode $RAW/grasp/$2 $OUT/grasping/$1.mp4 22 \
    "[0:v]$SDR,$3,scale=960:720,setsar=1[v];$(audio $RAW/grasp/$2)anull[a]"
}
grasp bowl bowl.mov "crop=1149:862:38:0"
grasp mug cup.MOV "crop=1440:1080:400:0"
grasp pan pan.mov "crop=1315:986:40:0"
grasp plate plate.MOV "crop=1440:1080:400:0"
grasp marker marker.MOV "crop=1440:1080:240:0"

# 3. Full runs at real time.
encode $HAMMER $OUT/full/hammer.mp4 22 "[0:v]$SDR,scale=1280:720[v];$(audio $HAMMER)anull[a]"
encode $PEN $OUT/full/marker.mp4 22 "[0:v]$SDR,$PEN_CROP,scale=720:720,$(clock)[v];$(audio $PEN)anull[a]"
encode $SCREW $OUT/full/screw.mp4 22 "[0:v]$SDR,hqdn3d=2:2:6:6,scale=1280:720[v];$(audio $SCREW)anull[a]"
