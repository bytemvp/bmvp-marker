!macro NSIS_HOOK_POSTINSTALL
  ; Refresh existing desktop shortcut on upgrades so Windows does not keep stale binary target or cached icon
  IfFileExists "$DESKTOP\${PRODUCTNAME}.lnk" 0 +4
    Delete "$DESKTOP\${PRODUCTNAME}.lnk"
    CreateShortcut "$DESKTOP\${PRODUCTNAME}.lnk" "$INSTDIR\${MAINBINARYNAME}.exe" "" "$INSTDIR\${MAINBINARYNAME}.exe" 0
    !insertmacro SetLnkAppUserModelId "$DESKTOP\${PRODUCTNAME}.lnk"

  ; Notify Windows Shell to flush cached icons for the updated executable and shortcuts
  System::Call 'shell32.dll::SHChangeNotify(i 0x08000000, i 0x1000, i 0, i 0)'
!macroend

!macro NSIS_HOOK_POSTUNINSTALL
  System::Call 'shell32.dll::SHChangeNotify(i 0x08000000, i 0x1000, i 0, i 0)'
!macroend
