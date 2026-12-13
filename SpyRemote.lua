--!strict
--[[
	RemoteSpy.luau - log every call on your own remotes.

	Put this module in ReplicatedStorage.

	Server or client:
		local RemoteSpy = require(game.ReplicatedStorage.RemoteSpy)
		local DamageEvent = RemoteSpy.wrap(game.ReplicatedStorage.DamageEvent)
		DamageEvent:FireClient(player, 25)

	Client, show the panel:
		RemoteSpy.showUi()

	Same remote + same method called more than `RemoteSpy.collapseAfter` times:
	the single lines stop, and the panel shows one row with the total count.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local RemoteSpy = {}

RemoteSpy.enabled = true

-- Calls shown one by one. Calls above this number get grouped.
RemoteSpy.collapseAfter = 3

-- Oldest lines are dropped above this number.
RemoteSpy.maxLines = 2000

-- Return true to hide a remote from the log.
RemoteSpy.filter = nil :: ((remote: Instance) -> boolean)?

local PREFIX = "[RemoteSpy]"
local MAX_STRING = 120
local MAX_KEYS = 10
local MAX_EXPORT_LINES = 5000

local lines: { string } = {}
local entries: { any } = {}
local entriesByKey: { [string]: any } = {}

-- Full names of remotes with logging stopped. Other remotes keep logging.
local paused: { [string]: boolean } = {}

--------------------------------------------------------------------------------
-- Formatting
--------------------------------------------------------------------------------

local function format(value: any, depth: number): string
	local kind = typeof(value)

	if kind == "nil" or kind == "number" or kind == "boolean" then
		return tostring(value)
	elseif kind == "string" then
		if #value > MAX_STRING then
			value = string.sub(value, 1, MAX_STRING) .. "..."
		end
		return string.format("%q", value)
	elseif kind == "Instance" then
		return value:GetFullName()
	elseif kind == "table" then
		if depth >= 1 then
			return "{...}"
		end

		local count = 0
		for _ in pairs(value) do
			count += 1
			if count > MAX_KEYS then
				return "{...}"
			end
		end

		local parts = {}
		for key, item in pairs(value) do
			table.insert(parts, `{format(key, depth + 1)} = {format(item, depth + 1)}`)
		end
		table.sort(parts)
		return `{` .. table.concat(parts, ", ") .. `}`
	elseif kind == "function" then
		return "<function>"
	else
		-- Vector3, CFrame, Color3, UDim2, Enum and so on
		return tostring(value) or `<{kind}>`
	end
end

local function formatArgs(...: any): string
	local args = table.pack(...)
	local parts = table.create(args.n)
	for index = 1, args.n do
		parts[index] = format(args[index], 0)
	end
	return table.concat(parts, ", ")
end

local function side(): string
	return if RunService:IsServer() then "server" else "client"
end

--------------------------------------------------------------------------------
-- Log store
--------------------------------------------------------------------------------

local function addLine(text: string)
	table.insert(lines, text)
	while #lines > RemoteSpy.maxLines do
		table.remove(lines, 1)
	end
end

local function log(remote: Instance, method: string, ...: any)
	if not RemoteSpy.enabled then
		return
	end
	if RemoteSpy.filter and RemoteSpy.filter(remote) then
		return
	end

	local fullName = remote:GetFullName()
	if paused[fullName] then
		return
	end

	local args = formatArgs(...)
	local key = `{fullName}|{method}`

	local entry = entriesByKey[key]
	if not entry then
		entry = {
			key = key,
			name = fullName,
			method = method,
			side = side(),
			count = 0,
			lastArgs = args,
			firstAt = os.clock(),
			lastAt = os.clock(),
		}
		entriesByKey[key] = entry
		table.insert(entries, entry)
	end

	entry.count += 1
	entry.lastArgs = args
	entry.lastAt = os.clock()

	local stamp = os.date("%H:%M:%S")
	local currentSide = side()
	entry.side = currentSide

	if entry.count <= RemoteSpy.collapseAfter then
		local text = `[{stamp}] {currentSide} {fullName} {method}({args})`
		addLine(text)
		print(`{PREFIX} {stamp} {currentSide} {fullName} {method}({args})`)
	elseif entry.count == RemoteSpy.collapseAfter + 1 then
		addLine(`[{stamp}] {currentSide} {fullName} {method} - grouped from here, see the count in the panel`)
	end
end

--------------------------------------------------------------------------------
-- Wrap
--------------------------------------------------------------------------------

local function wrapRemote(remote: Instance): any
	assert(
		remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction"),
		"RemoteSpy.wrap: pass a RemoteEvent or a RemoteFunction"
	)

	-- One logger per signal, so each signal is hooked only once.
	local loggedSignals: { [string]: boolean } = {}

	return setmetatable({}, {
		__index = function(_, key)
			-- Log calls that come in from the other side.
			if key == "OnClientEvent" or key == "OnServerEvent" then
				local signal = (remote :: any)[key]
				if not loggedSignals[key] then
					loggedSignals[key] = true
					signal:Connect(function(...)
						log(remote, `IN {key}`, ...)
					end)
				end
				return signal
			end

			local member = (remote :: any)[key]
			if type(member) == "function" then
				return function(_, ...)
					log(remote, key, ...)
					local result = member(remote, ...)
					if string.find(key, "Invoke") then
						log(remote, `RETURN {key}`, result)
					end
					return result
				end
			end

			return member
		end,
		__newindex = function(_, key, value)
			(remote :: any)[key] = value
		end,
		__tostring = function()
			return remote:GetFullName()
		end,
	})
end

RemoteSpy.wrap = wrapRemote

-- Wrap every remote inside a container. Returns a table keyed by remote name.
function RemoteSpy.wrapAll(container: Instance): { [string]: any }
	local wrapped = {}
	for _, child in container:GetDescendants() do
		if child:IsA("RemoteEvent") or child:IsA("RemoteFunction") then
			wrapped[child.Name] = wrapRemote(child)
		end
	end
	return wrapped
end

--------------------------------------------------------------------------------
-- Export
--------------------------------------------------------------------------------

function RemoteSpy.exportText(): string
	local total = 0
	for _, entry in entries do
		total += entry.count
	end

	local out: { string } = {
		"-- RemoteSpy log",
		`-- exported: {os.date("%Y-%m-%d %H:%M:%S")} ({side()})`,
		`-- calls: {total}, unique remote calls: {#entries}`,
		"",
		"-- calls in order",
	}

	local pausedNames = {}
	for name in paused do
		table.insert(pausedNames, name)
	end
	if #pausedNames > 0 then
		table.sort(pausedNames)
		table.insert(out, `-- paused: {table.concat(pausedNames, ", ")}`)
	end

	for index = 1, math.min(#lines, MAX_EXPORT_LINES) do
		table.insert(out, lines[index])
	end
	if #lines > MAX_EXPORT_LINES then
		table.insert(out, `-- ... {#lines - MAX_EXPORT_LINES} older lines dropped`)
	end

	table.insert(out, "")
	table.insert(out, "-- grouped by remote (count above the line limit)")

	local grouped = {}
	for _, entry in entries do
		if entry.count > RemoteSpy.collapseAfter then
			table.insert(grouped, entry)
		end
	end
	table.sort(grouped, function(a, b)
		return a.count > b.count
	end)

	for _, entry in grouped do
		table.insert(out, `{entry.name} {entry.method} x{entry.count}  last: ({entry.lastArgs})`)
	end

	return table.concat(out, "\n")
end

function RemoteSpy.clear()
	table.clear(lines)
	table.clear(entries)
	table.clear(entriesByKey)
end

local function pauseKey(remote: any): string
	if typeof(remote) == "Instance" then
		return remote:GetFullName()
	end
	return tostring(remote)
end

-- Stop or restart the log for one remote. Accepts the remote or its full name.
function RemoteSpy.setPaused(remote: any, value: boolean)
	if value then
		paused[pauseKey(remote)] = true
	else
		paused[pauseKey(remote)] = nil
	end
end

function RemoteSpy.isPaused(remote: any): boolean
	return paused[pauseKey(remote)] == true
end

-- Flips the pause state and returns the new state.
function RemoteSpy.togglePaused(remote: any): boolean
	local key = pauseKey(remote)
	local nowPaused = not (paused[key] == true)
	paused[key] = if nowPaused then true else nil
	return nowPaused
end

--------------------------------------------------------------------------------
-- Mobile friendly panel
--------------------------------------------------------------------------------

local ui: any = nil

local function escapeRichText(text: string): string
	text = string.gsub(text, "&", "&amp;")
	text = string.gsub(text, "<", "&lt;")
	text = string.gsub(text, ">", "&gt;")
	return text
end

local function makeButton(parent: Instance, text: string, width: UDim): TextButton
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(width, -6, 1, 0)
	button.AutoButtonColor = true
	button.BackgroundColor3 = Color3.fromRGB(58, 62, 74)
	button.BorderSizePixel = 0
	button.Font = Enum.Font.GothamMedium
	button.Text = text
	button.TextColor3 = Color3.fromRGB(255, 255, 255)
	button.TextSize = 16
	button.TextTruncate = Enum.TextTruncate.AtEnd
	button.Parent = parent

	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = button

	return button
end

local function buildUi()
	local player = Players.LocalPlayer
	if not player then
		return
	end

	local playerGui = player:WaitForChild("PlayerGui")

	local screen = Instance.new("ScreenGui")
	screen.Name = "RemoteSpyUI"
	screen.ResetOnSpawn = false
	screen.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	screen.DisplayOrder = 50
	screen.Parent = playerGui

	-- Floating open button. 52 px is a good touch target on phones.
	local openButton = Instance.new("TextButton")
	openButton.Name = "Open"
	openButton.AnchorPoint = Vector2.new(1, 0)
	openButton.Position = UDim2.new(1, -10, 0, 10)
	openButton.Size = UDim2.fromOffset(52, 52)
	openButton.BackgroundColor3 = Color3.fromRGB(32, 34, 44)
	openButton.BackgroundTransparency = 0.15
	openButton.BorderSizePixel = 0
	openButton.Font = Enum.Font.GothamBold
	openButton.Text = "RS"
	openButton.TextColor3 = Color3.fromRGB(120, 220, 255)
	openButton.TextSize = 18
	openButton.Parent = screen
	local openCorner = Instance.new("UICorner")
	openCorner.CornerRadius = UDim.new(1, 0)
	openCorner.Parent = openButton

	-- Panel: scaled size plus size limits, so phones and desktops both look fine.
	local panel = Instance.new("Frame")
	panel.Name = "Panel"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.fromScale(0.5, 0.5)
	panel.Size = UDim2.fromScale(0.94, 0.7)
	panel.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
	panel.BackgroundTransparency = 0.05
	panel.BorderSizePixel = 0
	panel.Visible = false
	panel.Parent = screen
	local panelCorner = Instance.new("UICorner")
	panelCorner.CornerRadius = UDim.new(0, 12)
	panelCorner.Parent = panel
	local panelLimit = Instance.new("UISizeConstraint")
	panelLimit.MinSize = Vector2.new(280, 300)
	panelLimit.MaxSize = Vector2.new(560, 680)
	panelLimit.Parent = panel
	local panelPadding = Instance.new("UIPadding")
	panelPadding.PaddingTop = UDim.new(0, 10)
	panelPadding.PaddingBottom = UDim.new(0, 10)
	panelPadding.PaddingLeft = UDim.new(0, 10)
	panelPadding.PaddingRight = UDim.new(0, 10)
	panelPadding.Parent = panel

	local header = Instance.new("TextLabel")
	header.Size = UDim2.new(1, 0, 0, 24)
	header.BackgroundTransparency = 1
	header.Font = Enum.Font.GothamBold
	header.Text = "RemoteSpy"
	header.TextColor3 = Color3.fromRGB(255, 255, 255)
	header.TextSize = 18
	header.TextXAlignment = Enum.TextXAlignment.Left
	header.Parent = panel

	-- Close button in the header, 40 px touch target.
	local closeButton = Instance.new("TextButton")
	closeButton.AnchorPoint = Vector2.new(1, 0)
	closeButton.Position = UDim2.new(1, 0, 0, 0)
	closeButton.Size = UDim2.fromOffset(40, 40)
	closeButton.BackgroundColor3 = Color3.fromRGB(48, 50, 60)
	closeButton.BorderSizePixel = 0
	closeButton.Font = Enum.Font.GothamBold
	closeButton.Text = "X"
	closeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
	closeButton.TextSize = 16
	closeButton.Parent = panel
	local closeCorner = Instance.new("UICorner")
	closeCorner.CornerRadius = UDim.new(0, 8)
	closeCorner.Parent = closeButton

	local status = Instance.new("TextLabel")
	status.Position = UDim2.new(0, 0, 0, 28)
	status.Size = UDim2.new(1, -50, 0, 18)
	status.BackgroundTransparency = 1
	status.Font = Enum.Font.Gotham
	status.Text = "waiting for calls"
	status.TextColor3 = Color3.fromRGB(150, 155, 170)
	status.TextSize = 13
	status.TextXAlignment = Enum.TextXAlignment.Left
	status.Parent = panel

	local list = Instance.new("ScrollingFrame")
	list.Name = "List"
	list.Position = UDim2.new(0, 0, 0, 92)
	list.Size = UDim2.new(1, 0, 1, -150)
	list.BackgroundColor3 = Color3.fromRGB(16, 18, 23)
	list.BackgroundTransparency = 0
	list.BorderSizePixel = 0
	list.ScrollBarThickness = 8
	list.CanvasSize = UDim2.new(0, 0, 0, 0)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.ScrollingDirection = Enum.ScrollingDirection.Y
	list.ClipsDescendants = true
	list.Parent = panel
	local listCorner = Instance.new("UICorner")
	listCorner.CornerRadius = UDim.new(0, 8)
	listCorner.Parent = list
	local listPadding = Instance.new("UIPadding")
	listPadding.PaddingTop = UDim.new(0, 6)
	listPadding.PaddingBottom = UDim.new(0, 6)
	listPadding.PaddingLeft = UDim.new(0, 8)
	listPadding.PaddingRight = UDim.new(0, 8)
	listPadding.Parent = list
	local listLayout = Instance.new("UIListLayout")
	listLayout.Padding = UDim.new(0, 6)
	listLayout.SortOrder = Enum.SortOrder.LayoutOrder
	listLayout.Parent = list

	-- Search box: filters rows by remote name. 36 px tall so it is easy to tap.
	local searchBox = Instance.new("TextBox")
	searchBox.Name = "Search"
	searchBox.Position = UDim2.new(0, 0, 0, 50)
	searchBox.Size = UDim2.new(1, 0, 0, 36)
	searchBox.BackgroundColor3 = Color3.fromRGB(32, 35, 44)
	searchBox.BorderSizePixel = 0
	searchBox.ClearTextOnFocus = false
	searchBox.Font = Enum.Font.Gotham
	searchBox.PlaceholderText = "search remote name"
	searchBox.PlaceholderColor3 = Color3.fromRGB(130, 136, 150)
	searchBox.Text = ""
	searchBox.TextColor3 = Color3.fromRGB(235, 238, 245)
	searchBox.TextSize = 15
	searchBox.TextXAlignment = Enum.TextXAlignment.Left
	searchBox.Parent = panel
	local searchCorner = Instance.new("UICorner")
	searchCorner.CornerRadius = UDim.new(0, 8)
	searchCorner.Parent = searchBox
	local searchPadding = Instance.new("UIPadding")
	searchPadding.PaddingLeft = UDim.new(0, 8)
	searchPadding.PaddingRight = UDim.new(0, 8)
	searchPadding.Parent = searchBox

	-- Export view: selectable text the user can copy into a .txt file.
	local exportFrame = Instance.new("Frame")
	exportFrame.Name = "Export"
	exportFrame.Size = UDim2.fromScale(1, 1)
	exportFrame.BackgroundColor3 = Color3.fromRGB(22, 24, 30)
	exportFrame.BorderSizePixel = 0
	exportFrame.Visible = false
	exportFrame.ZIndex = 5
	exportFrame.Parent = panel
	local exportCorner = Instance.new("UICorner")
	exportCorner.CornerRadius = UDim.new(0, 12)
	exportCorner.Parent = exportFrame

	local exportHint = Instance.new("TextLabel")
	exportHint.Size = UDim2.new(1, 0, 0, 40)
	exportHint.BackgroundTransparency = 1
	exportHint.Font = Enum.Font.Gotham
	exportHint.Text = "copy the text below into a .txt file (Ctrl+A then Ctrl+C on a computer)"
	exportHint.TextColor3 = Color3.fromRGB(180, 185, 200)
	exportHint.TextSize = 13
	exportHint.TextWrapped = true
	exportHint.TextXAlignment = Enum.TextXAlignment.Left
	exportHint.Parent = exportFrame

	local exportBox = Instance.new("TextBox")
	exportBox.Position = UDim2.new(0, 0, 0, 44)
	exportBox.Size = UDim2.new(1, 0, 1, -98)
	exportBox.BackgroundColor3 = Color3.fromRGB(16, 18, 23)
	exportBox.BorderSizePixel = 0
	exportBox.ClearTextOnFocus = false
	exportBox.Font = Enum.Font.Code
	exportBox.MultiLine = true
	exportBox.TextSize = 13
	exportBox.TextColor3 = Color3.fromRGB(220, 225, 235)
	exportBox.TextXAlignment = Enum.TextXAlignment.Left
	exportBox.TextYAlignment = Enum.TextYAlignment.Top
	exportBox.TextWrapped = true
	exportBox.Text = ""
	exportBox.Parent = exportFrame
	local exportBoxPadding = Instance.new("UIPadding")
	exportBoxPadding.PaddingTop = UDim.new(0, 6)
	exportBoxPadding.PaddingBottom = UDim.new(0, 6)
	exportBoxPadding.PaddingLeft = UDim.new(0, 6)
	exportBoxPadding.PaddingRight = UDim.new(0, 6)
	exportBoxPadding.Parent = exportBox

	local exportButtons = Instance.new("Frame")
	exportButtons.AnchorPoint = Vector2.new(0, 1)
	exportButtons.Position = UDim2.new(0, 0, 1, 0)
	exportButtons.Size = UDim2.new(1, 0, 0, 44)
	exportButtons.BackgroundTransparency = 1
	exportButtons.Parent = exportFrame
	local exportButtonsLayout = Instance.new("UIListLayout")
	exportButtonsLayout.FillDirection = Enum.FillDirection.Horizontal
	exportButtonsLayout.Padding = UDim.new(0, 6)
	exportButtonsLayout.Parent = exportButtons

	local selectAll = makeButton(exportButtons, "select all", 0.5)
	local backButton = makeButton(exportButtons, "back", 0.5)

	local buttons = Instance.new("Frame")
	buttons.AnchorPoint = Vector2.new(0, 1)
	buttons.Position = UDim2.new(0, 0, 1, 0)
	buttons.Size = UDim2.new(1, 0, 0, 44)
	buttons.BackgroundTransparency = 1
	buttons.Parent = panel
	local buttonsLayout = Instance.new("UIListLayout")
	buttonsLayout.FillDirection = Enum.FillDirection.Horizontal
	buttonsLayout.Padding = UDim.new(0, 6)
	buttonsLayout.Parent = buttons

	local clearButton = makeButton(buttons, "clear", 0.333)
	local exportButton = makeButton(buttons, "export .txt", 0.333)
	local hideButton = makeButton(buttons, "close", 0.333)

	local rows: { [string]: any } = {}
	local nextLayoutOrder = 0

	local function rowText(entry: any): string
		local name = escapeRichText(entry.name)
		local count = if entry.count > 1
			then `  <font color="#ffc04d">x{entry.count}</font>`
			else ""
		local pausedTag = if paused[entry.name] then `  <font color="#ff8f66">paused</font>` else ""
		return `{name}{pausedTag}\n<font color="#8fd6ff">{escapeRichText(entry.method)}</font>{count}\n<font color="#9aa0b0">{escapeRichText(entry.lastArgs)}</font>`
	end

	local function refresh()
		local query = string.lower(searchBox.Text)
		local matched = 0

		for _, entry in entries do
			local visible = query == "" or string.find(string.lower(entry.name), query, 1, true) ~= nil
			if visible then
				matched += 1
			end

			local row = rows[entry.key]
			if row then
				row.frame.Visible = visible
			end
			if visible and not row then
				nextLayoutOrder += 1

				local frame = Instance.new("Frame")
				frame.Size = UDim2.new(1, 0, 0, 0)
				frame.AutomaticSize = Enum.AutomaticSize.Y
				frame.BackgroundColor3 = Color3.fromRGB(28, 31, 39)
				frame.BorderSizePixel = 0
				frame.LayoutOrder = nextLayoutOrder
				frame.Parent = list

				local rowCorner = Instance.new("UICorner")
				rowCorner.CornerRadius = UDim.new(0, 6)
				rowCorner.Parent = frame

				local label = Instance.new("TextLabel")
				label.Position = UDim2.fromOffset(6, 0)
				label.Size = UDim2.new(1, -58, 0, 0)
				label.AutomaticSize = Enum.AutomaticSize.Y
				label.BackgroundTransparency = 1
				label.Font = Enum.Font.Gotham
				label.RichText = true
				label.TextSize = 14
				label.TextColor3 = Color3.fromRGB(235, 238, 245)
				label.TextWrapped = true
				label.TextXAlignment = Enum.TextXAlignment.Left
				label.TextYAlignment = Enum.TextYAlignment.Top
				label.Parent = frame

				local labelPadding = Instance.new("UIPadding")
				labelPadding.PaddingTop = UDim.new(0, 6)
				labelPadding.PaddingBottom = UDim.new(0, 6)
				labelPadding.Parent = label

				-- Pause button: stops the log for this remote only. 40 px touch target.
				local pauseButton = Instance.new("TextButton")
				pauseButton.AnchorPoint = Vector2.new(1, 0)
				pauseButton.Position = UDim2.new(1, -6, 0, 6)
				pauseButton.Size = UDim2.fromOffset(40, 40)
				pauseButton.BackgroundColor3 = Color3.fromRGB(58, 62, 74)
				pauseButton.BorderSizePixel = 0
				pauseButton.Font = Enum.Font.GothamMedium
				pauseButton.Text = "stop"
				pauseButton.TextColor3 = Color3.fromRGB(255, 255, 255)
				pauseButton.TextSize = 12
				pauseButton.Parent = frame

				local pauseCorner = Instance.new("UICorner")
				pauseCorner.CornerRadius = UDim.new(0, 8)
				pauseCorner.Parent = pauseButton

				pauseButton.Activated:Connect(function()
					RemoteSpy.togglePaused(entry.name)
					refresh()
				end)

				row = { frame = frame, label = label, button = pauseButton }
				rows[entry.key] = row
			end

			if row then
				local isPaused = paused[entry.name] == true
				row.label.Text = rowText(entry)
				row.button.Text = if isPaused then "start" else "stop"
				row.button.BackgroundColor3 = if isPaused
					then Color3.fromRGB(120, 62, 50)
					else Color3.fromRGB(58, 62, 74)
				row.label.TextTransparency = if isPaused then 0.45 else 0
			end
		end

		local total = 0
		for _, entry in entries do
			total += entry.count
		end
		if #entries == 0 then
			status.Text = "waiting for calls"
		elseif query ~= "" then
			status.Text = `showing {matched} of {#entries} remote calls, {total} total`
		else
			status.Text = `{#entries} remote calls, {total} total`
		end
	end

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		list.CanvasPosition = Vector2.new(0, 0)
		refresh()
	end)

	local refreshLoop = 0
	local function startLoop()
		if refreshLoop ~= 0 then
			return
		end
		refreshLoop = task.spawn(function()
			while ui and ui.screen.Parent do
				if ui.panel.Visible then
					if not exportFrame.Visible then
						refresh()
					end
				end
				task.wait(0.2)
			end
			refreshLoop = 0
		end)
	end

	openButton.Activated:Connect(function()
		panel.Visible = true
		exportFrame.Visible = false
		refresh()
		startLoop()
	end)

	closeButton.Activated:Connect(function()
		panel.Visible = false
	end)

	hideButton.Activated:Connect(function()
		panel.Visible = false
	end)

	clearButton.Activated:Connect(function()
		RemoteSpy.clear()
		for _, row in rows do
			row.frame:Destroy()
		end
		table.clear(rows)
		status.Text = "waiting for calls"
	end)

	exportButton.Activated:Connect(function()
		exportBox.Text = RemoteSpy.exportText()
		exportFrame.Visible = true
	end)

	selectAll.Activated:Connect(function()
		exportBox:CaptureFocus()
		exportBox.CursorPosition = #exportBox.Text + 1
		exportBox.SelectionStart = 1
	end)

	backButton.Activated:Connect(function()
		exportFrame.Visible = false
	end)

	ui = {
		screen = screen,
		panel = panel,
		exportFrame = exportFrame,
		refresh = refresh,
	}
end

function RemoteSpy.showUi()
	if not ui then
		buildUi()
	end
	if ui then
		ui.panel.Visible = true
		ui.exportFrame.Visible = false
		ui.refresh()
	end
end

function RemoteSpy.hideUi()
	if ui then
		ui.panel.Visible = false
	end
end

return RemoteSpy
