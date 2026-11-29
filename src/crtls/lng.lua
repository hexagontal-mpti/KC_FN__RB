---@module lng
--- Brnfck / engine of sequences ( data + logic ).
--- Self-contained: no draw / no input, no external dependencies.
--- Only allowed require: inside src/crtls ( this file requires nothing ).
---
--- CONTRACT ( public API, fix it ):
---   lng.get_blocks()          -> { {id, name, icon}, ... }   4 blocks for the line "<.+>"
---   lng.add_to_seq(id)        -> ok:boolean, err:string|nil
---   lng.run_seq()             -> output_str:string, err:string|nil
---   lng.remove_from_seq(idx)  -> ok:boolean, err:string|nil
---
--- HELPERS ( also exported, used by start.lua / iae ):
---   lng.get_seq()             -> { block_id, ... }   copy of current SEQ
---   lng.validate_seq()        -> ok:boolean, err:string|nil
---   lng.reset()               -> nil                 SEQ := empty
---   lng.MAX_SEQ, lng.TAPE_SIZE ( numbers )
---
--- BLOCKS ( 4 pieces, icons of the main line ):
---   b_left   "<"  move cursor of tape left
---   b_print  "."  print current cell as letter a..z
---   b_plus   "+"  increment current cell ( 0..25 wrap )
---   b_right  ">"  move cursor of tape right
---
--- RULES:
---   SEQ is valid when 1 <= #SEQ <= MAX_SEQ and every element is a known block id.
---   Machine: tape = 4 cells ( 0..25 ), cursor = 1, output = string of letters.
---   add_to_seq() accepts block id ( "b_left" ) or its icon ( "<" ) - both are valid keys.
---
---@class lng
local M = {}

M.MAX_SEQ = 16
M.TAPE_SIZE = 4

--- 4 blocks - descriptions ( tables ), immutable outside of module.
local BLOCKS = {
    { id = "b_left",  name = "Left",  icon = "<" },
    { id = "b_print", name = "Print", icon = "." },
    { id = "b_plus",  name = "Plus",  icon = "+" },
    { id = "b_right", name = "Right", icon = ">" },
}

local BY_ID = {}
local BY_ICON = {}
for i = 1, #BLOCKS do
    local b = BLOCKS[i]
    BY_ID[b.id] = b
    if not BY_ICON[b.icon] then
        BY_ICON[b.icon] = b
    end
end

--- current sequence of block ids
local seq = {}

--- resolve block by id, or by icon
local function resolve(key)
    if type(key) ~= "string" then
        return nil
    end
    return BY_ID[key] or BY_ICON[key]
end

local function copy_of(t)
    local out = {}
    for i = 1, #t do
        out[i] = t[i]
    end
    return out
end

--- @return { {id,name,icon}, ... } copy of block descriptions
function M.get_blocks()
    return copy_of(BLOCKS)
end

--- @return { block_id, ... } copy of current SEQ
function M.get_seq()
    return copy_of(seq)
end

--- SEQ is empty / too long / contains unknown id ?
--- @return ok, err
function M.validate_seq()
    if #seq == 0 then
        return false, "seq is empty"
    end
    if #seq > M.MAX_SEQ then
        return false, "seq is too long, max " .. tostring(M.MAX_SEQ)
    end
    for i = 1, #seq do
        if not BY_ID[seq[i]] then
            return false, "unknown block at index " .. tostring(i)
        end
    end
    return true, nil
end

--- add block to the end of SEQ
--- @param key block id ( "b_plus" ) or icon ( "+" )
--- @return ok, err
function M.add_to_seq(key)
    local b = resolve(key)
    if not b then
        return false, "unknown block: " .. tostring(key)
    end
    if #seq >= M.MAX_SEQ then
        return false, "seq is full, max " .. tostring(M.MAX_SEQ)
    end
    seq[#seq + 1] = b.id
    return true, nil
end

--- remove block from SEQ by 1-based index
--- @return ok, err
function M.remove_from_seq(idx)
    if type(idx) ~= "number" or idx < 1 or idx > #seq or idx % 1 ~= 0 then
        return false, "bad index: " .. tostring(idx)
    end
    table.remove(seq, idx)
    return true, nil
end

--- run SEQ on the machine, build output string
--- @return output_str ( nil + err when SEQ is not valid )
function M.run_seq()
    local ok, err = M.validate_seq()
    if not ok then
        return nil, err
    end

    local tape = {}
    for i = 1, M.TAPE_SIZE do
        tape[i] = 0
    end
    local cursor = 1
    local out = {}

    for i = 1, #seq do
        local icon = BY_ID[seq[i]].icon
        if icon == "<" then
            cursor = math.max(1, cursor - 1)
        elseif icon == ">" then
            cursor = math.min(M.TAPE_SIZE, cursor + 1)
        elseif icon == "+" then
            tape[cursor] = (tape[cursor] + 1) % 26
        elseif icon == "." then
            out[#out + 1] = string.char(97 + tape[cursor])
        end
    end

    return table.concat(out), nil
end

--- drop SEQ ( back to start state )
function M.reset()
    seq = {}
end

return M
