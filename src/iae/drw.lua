---@module "src.iae.drw"
---@class drw
--- drw — отрисовка главного экрана (только рендер, никакой логики валидации).
---
--- КОНТРАКТ (общий для проекта Brnfck, меняется только по согласованию):
---
---   drw.init(gui) -> table
---     Собирает ссылки на gui-ноды. Возвращает таблицу {id = node}
---     (дублируется в drw.nodes). Вызывается один раз из init() gui_script.
---
---   drw.render(state) -> nil
---     state = {
---       blocks = { ... },  -- 4 значения: number 1..4 (индекс иконки),
---                                   -- string "<" "." "+" ">", true/false,
---                                   -- table {.icon} | {.id}; false/nil = приглушить
---       seq    = { ... },  -- уже выбранные иконки (максимум 4), та же типизация
---       output = "..." ,   -- строка результата SEQ (или number/table)
---     }
---     Любой из полей можно не передавать — берётся значение по умолчанию.
---
--- Иконки (по README): "<" "." "+" ">", 4 штуки, state.blocks[i] по умолчанию = i.
---
--- Ноды .gui, которые рисует drw (см. отчёт): block_1..4 (+_txt),
--- seq_1..4 (+_txt), seq_title, run (+run_txt), output_bg (+output).
--- Отсутствующие ноды просто пропускаются (без падения).
---
--- Зависимости: только gui/vmath (билиблиотеки движка). State приходит снаружи
--- (владелец — src/crtls, Агент 1); drw.seq-логику не содержит.
---
---@field nodes table<string, any> id ноды -> gui node
---@field init fun(gui: table): table
---@field render fun(state: drw.State?): nil

---@class drw.State
---@field blocks any[]|nil доступные/активные блоки
---@field seq any[]|nil выбранные иконки (до 4)
---@field output any|nil строка результата

local M = {}

local BLOCK_COUNT = 4
local ICONS = { "<", ".", "+", ">" }

local COL = {
	block_on = vmath.vector4(0.17, 0.20, 0.26, 1),
	block_off = vmath.vector4(0.10, 0.11, 0.14, 1),
	icon_on = vmath.vector4(0.96, 0.96, 0.90, 1),
	icon_off = vmath.vector4(0.42, 0.44, 0.48, 1),
	slot_empty = vmath.vector4(0.22, 0.25, 0.31, 1),
	slot_full = vmath.vector4(0.18, 0.46, 0.76, 1),
	run_bg = vmath.vector4(0.18, 0.55, 0.34, 1),
	frame = vmath.vector4(0.11, 0.12, 0.15, 1),
	text = vmath.vector4(1, 1, 1, 1),
	text_dim = vmath.vector4(0.72, 0.74, 0.78, 1),
}

local function set_text(n, s)
	if n then
		gui.set_text(n, s)
	end
end

local function set_color(n, c)
	if n then
		gui.set_color(n, c)
	end
end

local function icon_of(v)
	if v == nil or v == false or v == true or v == "" then
		return nil
	end
	if type(v) == "number" then
		if v == math.floor(v) and v >= 1 and v <= #ICONS then
			return ICONS[v]
		end
		return tostring(v)
	end
	if type(v) == "string" then
		return v
	end
	if type(v) == "table" then
		if v.icon ~= nil then
			return icon_of(v.icon)
		end
		if v.id ~= nil then
			return icon_of(v.id)
		end
		if v[1] ~= nil then
			return icon_of(v[1])
		end
	end
	return nil
end

local function to_str(v)
	if v == nil then
		return ""
	end
	if type(v) == "string" then
		return v
	end
	if type(v) == "number" then
		return tostring(v)
	end
	if type(v) == "table" then
		if v.output ~= nil then
			return to_str(v.output)
		end
		local parts = {}
		for i = 1, #v do
			parts[#parts + 1] = tostring(v[i])
		end
		return table.concat(parts, " ")
	end
	return tostring(v)
end

local IDS = {
	"block_1",
	"block_1_txt",
	"block_2",
	"block_2_txt",
	"block_3",
	"block_3_txt",
	"block_4",
	"block_4_txt",
	"seq_1",
	"seq_1_txt",
	"seq_2",
	"seq_2_txt",
	"seq_3",
	"seq_3_txt",
	"seq_4",
	"seq_4_txt",
	"seq_title",
	"run",
	"run_txt",
	"output_bg",
	"output",
}

---@param gui table модуль gui (передаётся из gui_script)
---@return table
function M.init(gui)
	local out = {}
	for i = 1, #IDS do
		local id = IDS[i]
		local n = gui.get_node(id)
		if n then
			out[id] = n
		end
	end
	M.nodes = out
	return out
end

---@param state drw.State|nil
---@return nil
function M.render(state)
	state = state or {}
	local n = M.nodes or {}
	local blocks = state.blocks or {}
	local seq = state.seq or {}

	for i = 1, BLOCK_COUNT do
		local v = blocks[i]
		local on = (v ~= false)
		local box = n["block_" .. i]
		local lbl = n["block_" .. i .. "_txt"]
		set_color(box, on and COL.block_on or COL.block_off)
		set_color(lbl, on and COL.icon_on or COL.icon_off)
		set_text(lbl, icon_of(v) or ICONS[i])
	end

	for i = 1, BLOCK_COUNT do
		local s = icon_of(seq[i])
		local box = n["seq_" .. i]
		local lbl = n["seq_" .. i .. "_txt"]
		if s then
			set_color(box, COL.slot_full)
			set_color(lbl, COL.icon_on)
			set_text(lbl, s)
		else
			set_color(box, COL.slot_empty)
			set_color(lbl, COL.text_dim)
			set_text(lbl, "")
		end
	end

	set_text(n["seq_title"], "SEQ")
	set_color(n["seq_title"], COL.text_dim)

	set_color(n["run"], COL.run_bg)
	set_color(n["run_txt"], COL.text)
	set_text(n["run_txt"], "RUN")

	set_color(n["output_bg"], COL.frame)
	set_color(n["output"], COL.text)
	set_text(n["output"], to_str(state.output))
end

return M
