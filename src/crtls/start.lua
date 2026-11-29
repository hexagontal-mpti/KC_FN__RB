---@module start
--- Brnfck / start state: set of available blocks + empty SEQ.
--- Self-contained: no draw / no input.
--- Requires only modules inside src/crtls ( lng.lua ).
---
--- CONTRACT ( public API, fix it ):
---   start.init()        -> state          reset SEQ, build fresh start state
---   start.get_state()   -> state          read-only snapshot of current state
---   start.get_blocks()  -> { {id,name,icon}, ... }
---
--- state = {
---   blocks   = { {id, name, icon}, ... },  -- 4 blocks available on the left side
---   seq      = { block_id, ... },           -- empty at start
---   max_seq  = number,                      -- lng.MAX_SEQ
---   tape    = number,                       -- lng.TAPE_SIZE
--- }
---
--- NOTE: SEQ itself lives in lng ( single source of truth ),
---       start.lua only packs it into the state table.
---
---@class start
local lng = require("src.crtls.lng")

local M = {}

local function build()
    return {
        blocks = lng.get_blocks(),
        seq = lng.get_seq(),
        max_seq = lng.MAX_SEQ,
        tape_size = lng.TAPE_SIZE,
    }
end

--- start point of the game: clear SEQ, return start state
--- @return state
function M.init()
    lng.reset()
    return build()
end

--- actual state ( snapshot, safe to read / draw )
--- @return state
function M.get_state()
    return build()
end

--- shortcut to the block set
--- @return { {id,name,icon}, ... }
function M.get_blocks()
    return lng.get_blocks()
end

return M
