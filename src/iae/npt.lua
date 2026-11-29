---@module "src.iae.npt"
---@class npt
--- npt — приём кликов + позиционирование кнопок на экране.
--- Экран 960x640, координаты GUI: центр = (0,0), X вправо, Y вверх.
---
--- КОНТРАКТ (общий для проекта Brnfck, меняется только по согласованию):
---
---   npt.init(gui) -> nil
---     Вызывается один раз из init() gui_script. Расставляет ноды по layout
---     (позиция + размер) и центрирует дочерние подписи в (0,0).
---
---   npt.handle(action_id, action) -> npt.Event|nil
---     { type = "block_clicked", id = 1..4 }   -- клик по кнопке с иконкой
---     { type = "seq_run_clicked" }           -- клик по кнопке RUN
---     nil                                     -- мимо / не то событие
---
--- Ноды, которые должен содержать main/board.gui (см. отчёт):
---   block_1..block_4 (box) + block_1_txt..block_4_txt (text, ребёнок box)
---   seq_1..seq_4     (box) + seq_1_txt..seq_4_txt     (text, ребёнок box)
---   run             (box) + run_txt                   (text, ребёнок box)
---   seq_title       (text, корневой, опционален)
---   output_bg       (box, опционален) + output (text, ребёнок output_bg)
---
--- Зависимости: только gui/vmath (билиблиотеки движка). Логики SEQ здесь нет —
--- state приходит снаружи (владелец — src/crtls, Агент 1).
---
---@field layout npt.Slot[] позиции/размеры кнопок, можно смотреть в отладке

---@class npt.Event
---@field type "block_clicked"|"seq_run_clicked" имя события
---@field id number|nil только для block_clicked (1..4)

---@class npt.Slot
---@field id string id ноды в .gui
---@field x number
---@field y number
---@field w number|nil
---@field h number|nil
---@field lbl string|nil id дочерней текстовой ноды (пишется в (0,0))

local M = {}

local BLOCK_COUNT = 4
local BLOCK_SIZE = 120
local BLOCK_GAP = 40
local BLOCK_Y = 210

local SLOT_SIZE = 90
local SLOT_GAP = 30
local SLOT_Y = 40
local TITLE_Y = 116

local RUN_W = 260
local RUN_H = 76
local RUN_Y = -80

local OUT_W = 700
local OUT_H = 110
local OUT_Y = -215

local TOUCH = hash("touch")

local G = nil
local hit_blocks = {}
local hit_run = nil

local function row(count, size, gap, y, prefix, suffix, with_size)
	local total = count * size + (count - 1) * gap
	local x0 = -total / 2 + size / 2
	local step = size + gap
	local list = {}
	for i = 1, count do
		local e = {
			id = prefix .. i,
			x = x0 + (i - 1) * step,
			y = y,
			lbl = prefix .. i .. suffix,
		}
		if with_size then
			e.w = size
			e.h = size
		end
		list[#list + 1] = e
	end
	return list
end

local function build_layout()
	local list = row(BLOCK_COUNT, BLOCK_SIZE, BLOCK_GAP, BLOCK_Y, "block_", "_txt", true)
	local slots = row(BLOCK_COUNT, SLOT_SIZE, SLOT_GAP, SLOT_Y, "seq_", "_txt", true)
	for i = 1, #slots do
		list[#list + 1] = slots[i]
	end
	list[#list + 1] = { id = "seq_title", x = 0, y = TITLE_Y, lbl = nil }
	list[#list + 1] = { id = "run", x = 0, y = RUN_Y, w = RUN_W, h = RUN_H, lbl = "run_txt" }
	list[#list + 1] = { id = "output_bg", x = 0, y = OUT_Y, w = OUT_W, h = OUT_H, lbl = "output" }
	return list
end

M.layout = build_layout()

---@param gui table модуль gui (передаётся из gui_script)
---@return nil
function M.init(gui)
	G = gui
	hit_blocks = {}
	hit_run = nil
	for i = 1, #M.layout do
		local e = M.layout[i]
		local node = gui.get_node(e.id)
		if node then
			gui.set_position(node, vmath.vector3(e.x, e.y, 0))
			if e.w then
				gui.set_size(node, vmath.vector3(e.w, e.h, 0))
			end
			if e.id == "run" then
				hit_run = node
			elseif e.id:sub(1, 6) == "block_" then
				local idx = tonumber(e.id:sub(7))
				if idx then
					hit_blocks[idx] = node
				end
			end
		end
		if e.lbl then
			local lbl = gui.get_node(e.lbl)
			if lbl then
				gui.set_position(lbl, vmath.vector3(0, 0, 0))
			end
		end
	end
end

---@param action_id hash
---@param action table
---@return npt.Event|nil
function M.handle(action_id, action)
	if action_id ~= TOUCH then
		return nil
	end
	if not action or not action.pressed or not action.x then
		return nil
	end
	local g = G or gui
	local x = action.x
	local y = action.y
	for i = 1, BLOCK_COUNT do
		local block = hit_blocks[i]
		if block and g.pick_node(block, x, y) then
			return { type = "block_clicked", id = i }
		end
	end
	if hit_run and g.pick_node(hit_run, x, y) then
		return { type = "seq_run_clicked" }
	end
	return nil
end

return M
