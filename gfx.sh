#!/bin/bash
# Software rendering for GL + Vulkan in the xrdp session
set -x
apt-get update -qq
DEBIAN_FRONTEND=noninteractive apt-get install -y libgl1-mesa-dri libglx-mesa0 libegl-mesa0 mesa-vulkan-drivers libvulkan1 mesa-utils vulkan-tools xclip
ls /usr/share/vulkan/icd.d/
cat > /etc/profile.d/mc-gfx.sh <<'E'
export LIBGL_ALWAYS_SOFTWARE=1
export GALLIUM_DRIVER=llvmpipe
export MESA_GL_VERSION_OVERRIDE=4.5
export MESA_GLSL_VERSION_OVERRIDE=450
export VK_ICD_FILENAMES=/usr/share/vulkan/icd.d/lvp_icd.x86_64.json
E
cat > /usr/local/bin/mc-launcher <<'E'
#!/bin/bash
. /etc/profile.d/mc-gfx.sh
exec minecraft-launcher "$@"
E
chmod +x /usr/local/bin/mc-launcher
echo GFX-INSTALLED
