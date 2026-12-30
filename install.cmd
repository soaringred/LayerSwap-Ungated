@echo off
rem Windows: adds LayerSwap Ungated to the end of LayerSwap.lua. This folder must sit in the game's AddOns folder,
rem next to LayerSwap. Double-click it.
cd /d "%~dp0"
set "layerswap=..\LayerSwap\LayerSwap.lua"
set "unpatched=..\LayerSwap\LayerSwap-unpatched.lua"

if not exist "%layerswap%" (
  echo LayerSwap was not found next to this folder. Put this folder in the game's Interface\AddOns folder.
  goto done
)

rem If LayerSwap.lua has no patch in it yet, keep a copy of it as LayerSwap-unpatched.lua.
findstr /c:"==== LayerSwapUngated" "%layerswap%" >nul
if errorlevel 1 (
  copy /y "%layerswap%" "%unpatched%" >nul
  if errorlevel 1 (
    echo LayerSwap-unpatched.lua could not be written, so nothing was installed.
    goto done
  )
) else if not exist "%unpatched%" (
  echo LayerSwap.lua already has an older copy of the patch. Remove it as README.md says, then run this again.
  goto done
)

rem LayerSwap.lua = LayerSwap-unpatched.lua + LayerSwapUngated.lua
copy /y /b "%unpatched%" + "LayerSwapUngated.lua" "%layerswap%" >nul
if errorlevel 1 (
  echo LayerSwap.lua could not be changed, so nothing was installed.
  goto done
)
echo Installed. Type /reload in the game, or restart it.

:done
pause
