#!/bin/sh
# Print KEY=VALUE env for the compositor's render GPU; shared by sway-session and hyprland.lua
# $1: compositor DRM device var (WLR_DRM_DEVICES for sway, AQ_DRM_DEVICES for Hyprland)
# Render GPU: drives a connected internal panel (eDP/LVDS) > boot_vga > first PCI DRM card
drm_var=${1:?usage: gpu-env.sh DRM_DEVICES_VAR}

gpu= vga= first= n=0
for d in /sys/class/drm/card[0-9]*; do
  card=${d##*/}
  case $card in *-*) continue ;; esac     # connector, not a card
  [ -r "$d/device/vendor" ] || continue    # non-PCI (simpledrm)
  n=$((n + 1)); : "${first:=$card}"
  [ "$(cat "$d/device/boot_vga" 2>/dev/null)" = 1 ] && vga=$card
  [ -n "$gpu" ] && continue
  for c in "$d"-eDP-* "$d"-LVDS-*; do
    [ "$(cat "$c/status" 2>/dev/null)" = connected ] && { gpu=$card; break; }
  done
done
gpu=${gpu:-${vga:-$first}}
[ -n "$gpu" ] || exit 0
read -r vendor < "/sys/class/drm/$gpu/device/vendor"

# Multi-GPU: pin the compositor to the render GPU
[ "$n" -gt 1 ] && echo "$drm_var=/dev/dri/$gpu"

# NVIDIA loaded but not rendering: keep libglvnd off NVIDIA EGL (holds /dev/nvidia*, blocks D3cold)
# prime-run apps then need: env -u __EGL_VENDOR_LIBRARY_FILENAMES prime-run <app>
mesa_egl=/usr/share/glvnd/egl_vendor.d/50_mesa.json
[ -d /proc/driver/nvidia ] && [ "$vendor" != 0x10de ] && [ -e "$mesa_egl" ] &&
  echo "__EGL_VENDOR_LIBRARY_FILENAMES=$mesa_egl"

# Unknown vendors (VMs etc.): leave unset so libva autodetects
case $vendor in
  0x8086) echo LIBVA_DRIVER_NAME=iHD ;;
  0x1002) echo LIBVA_DRIVER_NAME=radeonsi ;;
  0x10de) echo LIBVA_DRIVER_NAME=nvidia ;;
esac
exit 0
