#!/bin/bash
# boots MC 1.21.4 modded (offline). Usage: mcboot.sh [display-mode: real|xvfb]
. /etc/profile.d/mc-gfx.sh
cd $HOME/mc-proof
CPFAB=$(find $HOME/.minecraft/libraries -name '*.jar' | tr '\n' ':')
exec java -Xmx3G -Xms512m \
  -Djava.library.path=$HOME/mc-proof/natives -Djna.tmpdir=$HOME/mc-proof/natives \
  -Dfabric.gameJarPath=$HOME/.minecraft/versions/1.21.4/1.21.4.jar \
  -cp "$CPFAB$HOME/.minecraft/versions/1.21.4/1.21.4.jar" \
  net.fabricmc.loader.impl.launch.knot.KnotClient \
  --username Lond --version 1.21.4 \
  --gameDir $HOME/.minecraft --assetsDir $HOME/.minecraft/assets --assetIndex "$(cat assetindex.txt)" \
  --accessToken 0 --uuid 00000000-0000-0000-0000-000000000001 \
  --userType legacy --versionType release
