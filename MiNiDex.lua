--[[
  Mini Dex (TH/EN)
  - ซ้าย: ต้นไม้ instance ของเกม (กดเพื่อเลือก/กางดู children)
  - ขวา: properties ของที่เลือก (แตะค่า string/number/boolean/Vector3/Color3 เพื่อแก้)
  - ช่องค้นหา: ค้นตามชื่อ (สูงสุด 300 ผลลัพธ์)
  - ปุ่ม TH/EN มุมบนสลับภาษา
  - ปุ่มล่าง: คัดลอก path / ลบ / รีเฟรช / ส่งออก Tree / ส่งออก Props
  - Export ไปที่ workspace/MiniDex/ (ต้อง executor รองรับ writefile)
  หมายเหตุ: แก้ค่าได้เฉพาะฝั่ง client ของเรา
  วิธีแก้ Vector3/Color3: พิมพ์ "1, 2, 3" (Color3 ใช้ค่า 0-1)
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

---------------- ภาษา / Language ----------------
local LANG = "TH"
local TXT = {
	TH = {title = "Mini Dex", search = "ค้นหาชื่อ...", props = "Properties", copy = "คัดลอก path",
		del = "ลบ", refresh = "รีเฟรช", copied = "คัดลอกแล้ว", nosel = "ยังไม่ได้เลือกอะไร",
		noclip = "ไม่รองรับ setclipboard",
		exptree = "ส่งออก Tree", expprops = "ส่งออก Props", exported = "บันทึกแล้ว", nofs = "ไม่รองรับ writefile"},
	EN = {title = "Mini Dex", search = "Search name...", props = "Properties", copy = "Copy path",
		del = "Delete", refresh = "Refresh", copied = "Copied", nosel = "Nothing selected",
		noclip = "setclipboard not supported",
		exptree = "Export Tree", expprops = "Export Props", exported = "Saved", nofs = "writefile not supported"},
}
local function L(k) return TXT[LANG][k] end

---------------- ตัวช่วยสร้าง UI ----------------
local function new(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end

local BG, PANEL, BTN, TXTC = Color3.fromRGB(30,30,34), Color3.fromRGB(40,40,46), Color3.fromRGB(60,60,70), Color3.fromRGB(235,235,235)

local gui = Instance.new("ScreenGui")
gui.Name = "MiniDex"
gui.ResetOnSpawn = false
-- ลองใส่ gethui ก่อน (ซ่อนจากเกม) ไม่มีก็ CoreGui ไม่ได้ก็ PlayerGui
pcall(function() gui.Parent = (gethui and gethui()) or game:GetService("CoreGui") end)
if not gui.Parent then gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui") end

local main = new("Frame", {Size = UDim2.new(0,520,0,360), Position = UDim2.new(0.5,-260,0.5,-180),
	BackgroundColor3 = BG, BorderSizePixel = 0}, gui)

local top = new("Frame", {Size = UDim2.new(1,0,0,28), BackgroundColor3 = PANEL, BorderSizePixel = 0}, main)
local title = new("TextLabel", {Size = UDim2.new(1,-90,1,0), Position = UDim2.new(0,8,0,0), BackgroundTransparency = 1,
	TextColor3 = TXTC, TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.GothamBold, TextSize = 14}, top)
local langBtn = new("TextButton", {Size = UDim2.new(0,40,0,22), Position = UDim2.new(1,-82,0,3), BackgroundColor3 = BTN,
	TextColor3 = TXTC, Font = Enum.Font.Gotham, TextSize = 13, BorderSizePixel = 0}, top)
local closeBtn = new("TextButton", {Size = UDim2.new(0,30,0,22), Position = UDim2.new(1,-38,0,3), BackgroundColor3 = Color3.fromRGB(170,50,50),
	Text = "X", TextColor3 = TXTC, Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0}, top)

local search = new("TextBox", {Size = UDim2.new(1,-8,0,24), Position = UDim2.new(0,4,0,32), BackgroundColor3 = PANEL,
	TextColor3 = TXTC, PlaceholderColor3 = Color3.fromRGB(150,150,150), Text = "", ClearTextOnFocus = false,
	Font = Enum.Font.Gotham, TextSize = 13, BorderSizePixel = 0}, main)

local tree = new("ScrollingFrame", {Size = UDim2.new(0.55,-6,1,-92), Position = UDim2.new(0,4,0,60), BackgroundColor3 = PANEL,
	BorderSizePixel = 0, ScrollBarThickness = 5, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.XY}, main)
new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, tree)

local props = new("ScrollingFrame", {Size = UDim2.new(0.45,-6,1,-92), Position = UDim2.new(0.55,2,0,60), BackgroundColor3 = PANEL,
	BorderSizePixel = 0, ScrollBarThickness = 5, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y}, main)
new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, props)

local bottom = new("Frame", {Size = UDim2.new(1,-8,0,26), Position = UDim2.new(0,4,1,-30), BackgroundTransparency = 1}, main)
new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0,4)}, bottom)
-- ปุ่มล่าง 5 ปุ่ม กว้างปุ่มละ 20% ของแถบ
local function bbtn() return new("TextButton", {Size = UDim2.new(0.2,-4,1,0), BackgroundColor3 = BTN, TextColor3 = TXTC,
	Font = Enum.Font.Gotham, TextSize = 12, BorderSizePixel = 0}, bottom) end
local copyBtn, delBtn, refBtn, expTreeBtn, expPropBtn = bbtn(), bbtn(), bbtn(), bbtn(), bbtn()

---------------- ลากหน้าต่าง (เมาส์/นิ้ว) ----------------
do
	local dragging, startPos, startInput
	top.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, startInput, startPos = true, i.Position, main.Position
		end
	end)
	UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startInput
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UIS.InputEnded:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
	end)
end

---------------- Properties ----------------
-- รายการ property ที่พบบ่อย (ไม่มี API ดึงทั้งหมดแบบเป็นกลางทุก executor)
-- อยากให้โชว์อันไหนเพิ่ม เติมชื่อในลิสต์นี้ได้เลย
local PROP_LIST = {"Name","ClassName","Parent","Position","Size","CFrame","Anchored","CanCollide","Transparency","Color",
	"Material","Text","Visible","Value","Enabled","Disabled","Health","MaxHealth","WalkSpeed","JumpPower",
	"Archivable","Locked","Massless","BackgroundColor3","TextColor3","Image","SoundId","Volume","Looped","Playing"}
local READONLY = {ClassName = true, Parent = true}

local selected

local function renderProps()
	for _, c in ipairs(props:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
	if not selected then
		new("TextLabel", {Size = UDim2.new(1,0,0,22), BackgroundTransparency = 1, Text = L("nosel"), TextColor3 = TXTC,
			Font = Enum.Font.Gotham, TextSize = 13}, props)
		return
	end
	for _, p in ipairs(PROP_LIST) do
		local ok, val = pcall(function() return selected[p] end) -- ไม่มี property นี้ใน class = error = ข้าม
		if ok then
			local row = new("Frame", {Size = UDim2.new(1,0,0,22), BackgroundTransparency = 1}, props)
			new("TextLabel", {Size = UDim2.new(0.4,0,1,0), BackgroundTransparency = 1, Text = " " .. p, TextColor3 = Color3.fromRGB(170,170,190),
				TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd}, row)
			local box = new("TextBox", {Size = UDim2.new(0.6,0,1,0), Position = UDim2.new(0.4,0,0,0), BackgroundColor3 = BG,
				Text = tostring(val), TextColor3 = TXTC, TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false,
				Font = Enum.Font.Gotham, TextSize = 12, BorderSizePixel = 0, TextTruncate = Enum.TextTruncate.AtEnd}, row)
			local t = typeof(val)
			local editable = not READONLY[p] and (t == "string" or t == "number" or t == "boolean" or t == "Vector3" or t == "Color3")
			if editable then
				box.FocusLost:Connect(function()
					local newVal = box.Text
					if t == "number" then
						newVal = tonumber(newVal)
					elseif t == "boolean" then
						newVal = (newVal == "true")
					elseif t == "Vector3" or t == "Color3" then
						-- พิมพ์แบบ "1, 2, 3" (Color3 ใช้ค่า 0-1)
						local a, b2, c = newVal:match("(%-?[%d%.]+)%s*,%s*(%-?[%d%.]+)%s*,%s*(%-?[%d%.]+)")
						if a then
							newVal = (t == "Vector3") and Vector3.new(tonumber(a), tonumber(b2), tonumber(c))
								or Color3.new(tonumber(a), tonumber(b2), tonumber(c))
						else newVal = nil end
					end
					if newVal ~= nil then pcall(function() selected[p] = newVal end) end
					renderProps()
				end)
			else
				box.TextEditable = false
			end
		end
	end
end

---------------- Tree ----------------
local expanded, MAX_ROWS = {}, 1500

local function clearTree()
	for _, c in ipairs(tree:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
end

local function addRow(inst, depth)
	local hasKids = #inst:GetChildren() > 0
	local arrow = hasKids and (expanded[inst] and "v " or "> ") or "  "
	local b = new("TextButton", {Size = UDim2.new(1,0,0,20), BackgroundColor3 = (inst == selected) and BTN or PANEL, BorderSizePixel = 0,
		Text = string.rep("   ", depth) .. arrow .. inst.Name .. "  [" .. inst.ClassName .. "]", TextColor3 = TXTC,
		TextXAlignment = Enum.TextXAlignment.Left, Font = Enum.Font.Gotham, TextSize = 12}, tree)
	b.MouseButton1Click:Connect(function()
		selected = inst
		if hasKids then expanded[inst] = not expanded[inst] end
		renderTree()
		renderProps()
	end)
end

function renderTree()
	clearTree()
	local count = 0
	local q = search.Text:lower()
	if q ~= "" then
		-- โหมดค้นหา: แสดงผลแบบลิสต์เรียบ
		for _, d in ipairs(game:GetDescendants()) do
			if d.Name:lower():find(q, 1, true) then
				count += 1
				addRow(d, 0)
				if count >= 300 then break end
			end
		end
		return
	end
	-- โหมดปกติ: เดินต้นไม้เฉพาะโหนดที่กางอยู่
	local function walk(inst, depth)
		if count >= MAX_ROWS then return end
		count += 1
		addRow(inst, depth)
		if expanded[inst] then
			for _, c in ipairs(inst:GetChildren()) do walk(c, depth + 1) end
		end
	end
	for _, svc in ipairs(game:GetChildren()) do walk(svc, 0) end
end

---------------- ข้อความ / ปุ่ม ----------------
local function applyLang()
	title.Text = L("title")
	langBtn.Text = LANG
	search.PlaceholderText = L("search")
	copyBtn.Text, delBtn.Text, refBtn.Text = L("copy"), L("del"), L("refresh")
	expTreeBtn.Text, expPropBtn.Text = L("exptree"), L("expprops")
	renderProps()
end

langBtn.MouseButton1Click:Connect(function() LANG = (LANG == "TH") and "EN" or "TH"; applyLang() end)
closeBtn.MouseButton1Click:Connect(function() gui:Destroy() end)
refBtn.MouseButton1Click:Connect(function() renderTree(); renderProps() end)
search:GetPropertyChangedSignal("Text"):Connect(renderTree)

copyBtn.MouseButton1Click:Connect(function()
	if not selected then return end
	local path = "game." .. selected:GetFullName()
	if setclipboard then
		setclipboard(path)
		copyBtn.Text = L("copied")
	else
		copyBtn.Text = L("noclip")
	end
	task.delay(1.2, function() copyBtn.Text = L("copy") end)
end)

delBtn.MouseButton1Click:Connect(function()
	if selected then
		pcall(function() selected:Destroy() end)
		selected = nil
		renderTree(); renderProps()
	end
end)

---------------- Export ลง workspace ----------------
local FOLDER = "MiniDex"

-- เขียนไฟล์ + แจ้งผลบนปุ่ม (btn) / ถ้า executor ไม่มี writefile จะบอกในปุ่ม
local function saveFile(btn, labelKey, name, content)
	if not writefile then
		btn.Text = L("nofs")
	else
		pcall(function() if makefolder and not (isfolder and isfolder(FOLDER)) then makefolder(FOLDER) end end)
		local ok = pcall(writefile, FOLDER .. "/" .. name, content)
		btn.Text = ok and L("exported") or L("nofs")
	end
	task.delay(1.5, function() btn.Text = L(labelKey) end)
end

-- export tree: dump ลูกหลานของที่เลือก (ไม่เลือก = ทั้งเกม) ลึกสุด 12 ชั้น สูงสุด 20000 บรรทัด
expTreeBtn.MouseButton1Click:Connect(function()
	local lines, n = {}, 0
	local function walk(inst, depth)
		if n >= 20000 or depth > 12 then return end
		n += 1
		lines[#lines+1] = string.rep("  ", depth) .. inst.Name .. " [" .. inst.ClassName .. "]"
		for _, c in ipairs(inst:GetChildren()) do walk(c, depth + 1) end
	end
	walk(selected or game, 0)
	local safe = ((selected and selected.Name) or "game"):gsub("[^%w_]", "_")
	saveFile(expTreeBtn, "exptree", "tree_" .. safe .. ".txt", table.concat(lines, "\n"))
end)

-- export props: เซฟค่า property ของที่เลือกทั้งหมดใน PROP_LIST
expPropBtn.MouseButton1Click:Connect(function()
	if not selected then return end
	local lines = {"path: game." .. selected:GetFullName()}
	for _, p in ipairs(PROP_LIST) do
		local ok, v = pcall(function() return selected[p] end)
		if ok then lines[#lines+1] = p .. " = " .. tostring(v) end
	end
	local safe = selected.Name:gsub("[^%w_]", "_")
	saveFile(expPropBtn, "expprops", "props_" .. safe .. ".txt", table.concat(lines, "\n"))
end)

applyLang()
renderTree()
