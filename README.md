# Simple realisation "Brnfck"

#Defold #Simple #Lua

Structure project - in src II folders: crtls and iae -> 2 files for 1 folder + main module ( main.lua ) and component main/lng.gui_script 

Logic - src/crtls/lng.lua and src/crtls/start.lua: 4 blocks left which can transport ( add ) to main screen and make working sequences by 4 icons ( "<.+>" ). User can run SEQ and see result in main screen

Input - scr/iae/npt.lua make click from button with icon to reacting element which need move to main screen for adding in seq, src/iae/drw.lua smart draw buttons, icons and output for seq

### Sctructure ( in src folder )

```
- src
  - core
    - board.lua
    - game.lua
  - render
    - input.lua
    - draw.lua
  - main.lua

- main
  - board.gui
  - board.gui_script
  - atlas/board.atlas, white.png, circle.png
  - main.collection
```

Author - hexagontal

---

