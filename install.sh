#!/bin/sh
# macOS: adds LayerSwap Ungated to the end of LayerSwap.lua. This folder must sit in the game's AddOns folder,
# next to LayerSwap. Run it in Terminal with:  sh install.sh
cd "$(dirname "$0")" || exit 1
layerswap="../LayerSwap/LayerSwap.lua"
unpatched="../LayerSwap/LayerSwap-unpatched.lua"

if [ ! -f "$layerswap" ]; then
  echo "LayerSwap was not found next to this folder. Put this folder in the game's Interface/AddOns folder."
  exit 1
fi

# If LayerSwap.lua has no patch in it yet, keep a copy of it as LayerSwap-unpatched.lua.
if ! grep -q "==== LayerSwapUngated" "$layerswap"; then
  cp "$layerswap" "$unpatched" || exit 1
elif [ ! -f "$unpatched" ]; then
  echo "LayerSwap.lua already has an older copy of the patch. Remove it as README.md says, then run this again."
  exit 1
fi

# LayerSwap.lua = LayerSwap-unpatched.lua + LayerSwapUngated.lua
if cat "$unpatched" LayerSwapUngated.lua > "$layerswap"; then
  echo "Installed. Type /reload in the game, or restart it."
else
  echo "LayerSwap.lua could not be changed, so nothing was installed."
  exit 1
fi
