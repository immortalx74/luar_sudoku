-- What the form does. How it looks is in MainForm.form.
local forms = require("forms")
local MainForm = forms.Load("MainForm.form")

local DIFFICULTY_PRESETS = { 20, 40, 48, 54 }

local COLORS_DARK = {
	form_bg = "#1c1c1c",
	text = "#c8c8c8",
	text_wrong = "#cc3333",
	match = "#6c7dcb",
	affected = "#525252",
	highlight = "#2e49bf",
	button = "#3c3c3c"
}

local COLORS_LIGHT = {
	form_bg = "#ffffff",
	text = "#3c3c3c",
	text_wrong = "#cc3333",
	match = "#a6afdd",
	affected = "#b5b5b5",
	highlight = "#5a74e7",
	button = "#d6d6d6"
}

local colors = COLORS_DARK

local generator = require("generator")
local difficulty = DIFFICULTY_PRESETS[2]
local cur_cell_idx = 1
local cells = {}
local hidden = {}

local function IndexToCoords(index)
	local row = math.floor((index - 1) / 9) + 1
	local col = ((index - 1) % 9) + 1

	return row, col
end

local function CoordsToIndex(row, col)
	return (row - 1) * 9 + col
end

local function IndexToBlock(index)
	local row, col = IndexToCoords(index)

	local block_row = math.floor((row - 1) / 3) + 1
	local block_col = math.floor((col - 1) / 3) + 1

	local block_index = (block_row - 1) * 3 + block_col

	return block_index
end

local function SetAffected()
	local cur_row, cur_col = IndexToCoords(cur_cell_idx)
	local cur_block_index = IndexToBlock(cur_cell_idx)

	for i, v in ipairs(cells) do
		local row, col = IndexToCoords(i)
		local block_index = IndexToBlock(i)

		if row == cur_row or col == cur_col or block_index == cur_block_index then
			v.color = colors.affected
		else
			-- v.color = nil
			v.color = colors.button
		end

		if row == cur_row and col == cur_col then
			v.color = colors.highlight
		end
	end
end

local function SetMatched()
	for i, v in ipairs(cells) do
		if i ~= cur_cell_idx and v.num and v.num == cells[cur_cell_idx].num then
			v.color = colors.match
		end
	end
end

local function SetWrong()
	for i, v in ipairs(cells) do
		if v.num and v.editable then
			local row, col = IndexToCoords(i)
			for j, k in ipairs(hidden) do
				if row == k.row and col == k.col then
					if v.num == k.num then
						v.text_color = colors.text
					else
						v.text_color = colors.text_wrong
					end
				end
			end
		end
	end
end

local function UpdateButtons(frm)
	SetAffected()
	SetMatched()
	SetWrong()

	for row = 1, 9 do
		for col = 1, 9 do
			local btn = "btn_" .. row .. col
			local idx = CoordsToIndex(row, col)
			local val = cells[idx].num
			frm[btn].Text = val

			frm[btn].BackColor = cells[idx].color
			frm[btn].ForeColor = cells[idx].text_color
		end
	end

end

local function ToggleColorTheme(frm)
	frm.BackColor = colors.form_bg
	frm.lbl_difficulty.ForeColor = colors.text
	frm.lbl_theme.ForeColor = colors.text
	frm.cbo_difficulty.ForeColor = colors.text
	frm.cbo_difficulty.BackColor = colors.button
	frm.rdo_light.ForeColor = colors.text
	frm.rdo_dark.ForeColor = colors.text
	frm.btn_generate.ForeColor = colors.text
	frm.btn_generate.BackColor = colors.button

	for i = 1, #cells do
		cells[i].text_color = colors.text
	end

	for i = 1, 9 do
		frm["btn_" .. i].ForeColor = colors.text
		frm["btn_" .. i].BackColor = colors.button
	end

	UpdateButtons(frm)
end

local function GenerateGrid(frm)
	cells = {}
	hidden = {}
	local puzzle
	puzzle, hidden = generate_sudoku_flat(difficulty)
	for i, v in ipairs(puzzle) do
		local editable = false
		if v == 0 then
			v = nil
			editable = true
		end
		local cell = { num = v, editable = editable, color = nil, text_color = colors.text }
		table.insert(cells, cell)
	end

	UpdateButtons(frm)
end

function MainForm:OnCellClick(sender, e)
	local row = string.sub(sender.Name, 5, 5)
	local col = string.sub(sender.Name, 6, 6)
	cur_cell_idx = CoordsToIndex(row, col)
	UpdateButtons(self)
end

function MainForm:OnDigitClick(sender, e)
	if cells[cur_cell_idx].editable then
		cells[cur_cell_idx].num = tonumber(sender.Text)
		UpdateButtons(self)
	end
end

function MainForm:Form_Load(sender, e)
	GenerateGrid(self)
end

function MainForm:btn_generate_Click(sender, e)
	GenerateGrid(self)
end

function MainForm:cbo_difficulty_SelectedIndexChanged(sender, e)
	difficulty = DIFFICULTY_PRESETS[sender.SelectedIndex]
end

function MainForm:rdo_light_CheckedChanged(sender, e)
	colors = COLORS_LIGHT
	ToggleColorTheme(self)
end

function MainForm:rdo_dark_CheckedChanged(sender, e)
	colors = COLORS_DARK
	ToggleColorTheme(self)
end

function MainForm:Form_KeyDown(sender, e)
	local row, col = IndexToCoords(cur_cell_idx)

	if e.Key == "Right" then
		if col < 9 then
			cur_cell_idx = CoordsToIndex(row, col + 1)
		end
	elseif e.Key == "Left" then
		if col > 1 then
			cur_cell_idx = CoordsToIndex(row, col - 1)
		end
	elseif e.Key == "Up" then
		if row > 1 then
			cur_cell_idx = CoordsToIndex(row - 1, col)
		end
	elseif e.Key == "Down" then
		if row < 9 then
			cur_cell_idx = CoordsToIndex(row + 1, col)
		end
	elseif e.Key == "Delete" or e.Key == "Backspace" then
		if cells[cur_cell_idx].editable then
			cells[cur_cell_idx].num = nil
		end
	elseif e.Key == "1" or e.Key == "Keypad 1" then
		if cells[cur_cell_idx].editable then
			cells[cur_cell_idx].num = 1
		end
	elseif e.Key == "2" or e.Key == "Keypad 2" then
		if cells[cur_cell_idx].editable then
			cells[cur_cell_idx].num = 2
		end
	elseif e.Key == "3" or e.Key == "Keypad 3" then
		if cells[cur_cell_idx].editable then
			cells[cur_cell_idx].num = 3
		end
	elseif e.Key == "4" or e.Key == "Keypad 4" then
		if cells[cur_cell_idx].editable then
			cells[cur_cell_idx].num = 4
		end
	elseif e.Key == "5" or e.Key == "Keypad 5" then
		if cells[cur_cell_idx].editable then
			cells[cur_cell_idx].num = 5
		end
	elseif e.Key == "6" or e.Key == "Keypad 6" then
		if cells[cur_cell_idx].editable then
			cells[cur_cell_idx].num = 6
		end
	elseif e.Key == "7" or e.Key == "Keypad 7" then
		if cells[cur_cell_idx].editable then
			cells[cur_cell_idx].num = 7
		end
	elseif e.Key == "8" or e.Key == "Keypad 8" then
		if cells[cur_cell_idx].editable then
			cells[cur_cell_idx].num = 8
		end
	elseif e.Key == "9" or e.Key == "Keypad 9" then
		if cells[cur_cell_idx].editable then
			cells[cur_cell_idx].num = 9
		end
	end

	UpdateButtons(self)
end

return MainForm
