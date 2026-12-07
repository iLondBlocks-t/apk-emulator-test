#!/usr/bin/env bash
# usage: ctl.sh <script-file> ; sends it to the persistent emulator, waits for result, prints it
F=/home/sandbox/.vault/github-token-brawl-rogue-standing-efa665/password
B=$(printf 'x-access-token:%s' "$(cat $F)" | base64 -w0)
URL=https://github.com/iLondBlocks-t/apk-emulator-test.git
g(){ git -c user.name=ctl -c user.email=ctl@local -c "http.extraheader=Authorization: Basic $B" "$@"; }
ID=${2:-c$(date +%s)}
rm -rf /tmp/cmdrepo; mkdir /tmp/cmdrepo; cd /tmp/cmdrepo; git init -q -b cmd
cp "$1" cmd.sh; echo "$ID" > id; git add -A; g commit -qm "$ID"
S=$(date +%s.%N); g push -qf "$URL" cmd 2>&1 | tail -1
rm -rf /tmp/getout; mkdir /tmp/getout; cd /tmp/getout; git init -q -b out
for i in $(seq 1 ${WAITN:-50}); do
  g fetch -q "$URL" out:refs/remotes/o 2>/dev/null && git ls-tree -d --name-only refs/remotes/o | grep -qx "$ID" && break; sleep 2
done
git checkout -q refs/remotes/o 2>/dev/null
echo "turnaround $(python3 -c "import time;print(round(time.time()-$S,1))")s"
ls $ID 2>/dev/null; cat $ID/output.txt 2>/dev/null
mkdir -p /downloads/pe-$ID; cp $ID/*.png /downloads/pe-$ID/ 2>/dev/null
