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

	Remote + method called more than `RemoteSpy.collapseAfter` times:
		the single lines stop, and the panel shows one row with the total count.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

-- Executor helpers live in the global environment, not in _G. loadstring is
-- nil in a normal Roblox script, so both of these stay false there.
local function executorValue(name: string): any
	local loader = loadstring :: any
	if type(loader) ~= "function" then
		return nil
	end
	local compiled, chunk = pcall(loader, `return {name}`)
	if not compiled or type(chunk) ~= "function" then
		return nil
	end
	local ran, value = pcall(chunk)
	return if ran then value else nil
end

local isExecutor = executorValue("getgenv") ~= nil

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

local COLORS = {
	panel = Color3.fromRGB(22, 24, 30),
	row = Color3.fromRGB(28, 31, 39),
	field = Color3.fromRGB(16, 18, 23),
	button = Color3.fromRGB(58, 62, 74),
	buttonStopped = Color3.fromRGB(120, 62, 50),
	text = Color3.fromRGB(235, 238, 245),
	dim = Color3.fromRGB(150, 155, 170),
	accent = Color3.fromRGB(143, 214, 255),
	count = Color3.fromRGB(255, 192, 77),
	stopped = Color3.fromRGB(255, 143, 102),
}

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

		local parts = {}
		for key, item in pairs(value) do
			if #parts >= MAX_KEYS then
				return "{...}"
			end
			table.insert(parts, `{format(key, depth + 1)} = {format(item, depth + 1)}`)
		end
		table.sort(parts)
		return `{` .. table.concat(parts, ", ") .. `}`
	elseif kind == "function" then
		return "<function>"
	else
		-- Vector3, CFrame, Color3, UDim2, Enum and so on
		return tostring(value)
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

-- Adds one line to the buffer and to the Output window.
local function record(text: string)
	table.insert(lines, text)
	while #lines > RemoteSpy.maxLines do
		table.remove(lines, 1)
	end
	print(`{PREFIX} {text}`)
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
			lowerName = string.lower(fullName),
			method = method,
			count = 0,
			lastArgs = args,
		}
		entriesByKey[key] = entry
		table.insert(entries, entry)
	end

	entry.count += 1
	entry.lastArgs = args

	if entry.count <= RemoteSpy.collapseAfter then
		record(`[{os.date("%H:%M:%S")}] {side()} {fullName} {method}({args})`)
	elseif entry.count == RemoteSpy.collapseAfter + 1 then
		record(`[{os.date("%H:%M:%S")}] {side()} {fullName} {method} - grouped from here, see the count in the panel`)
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
					if string.find(key, "Invoke", 1, true) then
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
-- Export and control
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
	}

	local pausedNames = {}
	for name in paused do
		table.insert(pausedNames, name)
	end
	if #pausedNames > 0 then
		table.sort(pausedNames)
		table.insert(out, `-- stopped: {table.concat(pausedNames, ", ")}`)
	end

	table.insert(out, "")
	table.insert(out, "-- calls in order")
	for _, line in lines do
		table.insert(out, line)
	end

	local grouped = {}
	for _, entry in entries do
		if entry.count > RemoteSpy.collapseAfter then
			table.insert(grouped, entry)
		end
	end
	table.sort(grouped, function(a, b)
		return a.count > b.count
	end)

	table.insert(out, "")
	table.insert(out, "-- grouped by remote, most calls first")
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
	paused[pauseKey(remote)] = if value then true else nil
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
	return (string.gsub(text, "[&<>]", {
		["&"] = "&amp;",
		["<"] = "&lt;",
		[">"] = "&gt;",
	}))
end

local function make(className: string, props: { [string]: any }, parent: Instance?): any
	local object = Instance.new(className)
	for key, value in props do
		object[key] = value
	end
	if parent then
		object.Parent = parent
	end
	return object
end

local function addCorner(gui: Instance, radius: number)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, gui)
end

local function addPadding(gui: Instance, top: number, bottom: number, left: number, right: number)
	make("UIPadding", {
		PaddingTop = UDim.new(0, top),
		PaddingBottom = UDim.new(0, bottom),
		PaddingLeft = UDim.new(0, left),
		PaddingRight = UDim.new(0, right),
	}, gui)
end

local function addRow(parent: Instance, fillDirection: Enum.FillDirection)
	make("UIListLayout", { FillDirection = fillDirection, Padding = UDim.new(0, 6) }, parent)
end

local function makeButton(parent: Instance, text: string, width: number): TextButton
	local button = make("TextButton", {
		Size = UDim2.new(width, -6, 1, 0),
		AutoButtonColor = true,
		BackgroundColor3 = COLORS.button,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamMedium,
		Text = text,
		TextColor3 = COLORS.text,
		TextSize = 16,
		TextTruncate = Enum.TextTruncate.AtEnd,
	}, parent)
	addCorner(button, 8)
	return button
end

-- The executor gives gethui(), which stays above game GUIs. A normal client
-- falls back to PlayerGui.
local function uiParent(): Instance?
	local getHui = executorValue("gethui")
	if getHui then
		local ok, container = pcall(getHui)
		if ok and typeof(container) == "Instance" then
			return container
		end
	end

	local player = Players.LocalPlayer
	if not player then
		return nil
	end
	return player:FindFirstChild("PlayerGui") or player:WaitForChild("PlayerGui", 5)
end

local function buildUi()
	local parent = uiParent()
	if not parent then
		-- This is the usual reason "nothing shows up": a server script has no screen.
		warn(`{PREFIX} no place for the UI. Run this on the client, not on the server.`)
		return
	end

	local screen = make("ScreenGui", {
		Name = "RemoteSpyUI",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		DisplayOrder = 50,
	}, parent)

	-- Floating open button. 52 px is a good touch target on phones.
	local openButton = make("TextButton", {
		Name = "Open",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -10, 0, 10),
		Size = UDim2.fromOffset(52, 52),
		BackgroundColor3 = Color3.fromRGB(32, 34, 44),
		BackgroundTransparency = 0.15,
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		Text = "RS",
		TextColor3 = COLORS.accent,
		TextSize = 18,
	}, screen)
	addCorner(openButton, 26)

	-- Panel: scaled size plus limits, so phones and desktops both look fine.
	local panel = make("Frame", {
		Name = "Panel",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(0.94, 0.7),
		BackgroundColor3 = COLORS.panel,
		BackgroundTransparency = 0.05,
		BorderSizePixel = 0,
		Visible = false,
	}, screen)
	addCorner(panel, 12)
	addPadding(panel, 10, 10, 10, 10)
	make("UISizeConstraint", { MinSize = Vector2.new(280, 300), MaxSize = Vector2.new(560, 680) }, panel)

	make("TextLabel", {
		Size = UDim2.new(1, 0, 0, 24),
		BackgroundTransparency = 1,
		Font = Enum.Font.GothamBold,
		Text = "RemoteSpy",
		TextColor3 = COLORS.text,
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, panel)

	-- 40 px touch target.
	local closeButton = make("TextButton", {
		AnchorPoint = Vector2.new(1, 0),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = Color3.fromRGB(48, 50, 60),
		BorderSizePixel = 0,
		Font = Enum.Font.GothamBold,
		Text = "X",
		TextColor3 = COLORS.text,
		TextSize = 16,
	}, panel)
	closeButton.Position = UDim2.new(1, 0, 0, 0)
	addCorner(closeButton, 8)

	local status = make("TextLabel", {
		Position = UDim2.new(0, 0, 0, 28),
		Size = UDim2.new(1, -50, 0, 18),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = "waiting for calls",
		TextColor3 = COLORS.dim,
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, panel)

	-- Search box: filters rows by remote name. 36 px tall so it is easy to tap.
	local searchBox = make("TextBox", {
		Name = "Search",
		Position = UDim2.new(0, 0, 0, 50),
		Size = UDim2.new(1, 0, 0, 36),
		BackgroundColor3 = Color3.fromRGB(32, 35, 44),
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = Enum.Font.Gotham,
		PlaceholderText = "search remote name",
		PlaceholderColor3 = Color3.fromRGB(130, 136, 150),
		Text = "",
		TextColor3 = COLORS.text,
		TextSize = 15,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, panel)
	addCorner(searchBox, 8)
	addPadding(searchBox, 0, 0, 8, 8)

	local list = make("ScrollingFrame", {
		Name = "List",
		Position = UDim2.new(0, 0, 0, 92),
		Size = UDim2.new(1, 0, 1, -150),
		BackgroundColor3 = COLORS.field,
		BorderSizePixel = 0,
		ScrollBarThickness = 8,
		CanvasSize = UDim2.new(0, 0, 0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ClipsDescendants = true,
	}, panel)
	addCorner(list, 8)
	addPadding(list, 6, 6, 8, 8)
	make("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }, list)

	-- Export view: selectable text the user can copy into a .txt file.
	local exportFrame = make("Frame", {
		Name = "Export",
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = COLORS.panel,
		BorderSizePixel = 0,
		Visible = false,
		ZIndex = 5,
	}, panel)
	addCorner(exportFrame, 12)

	make("TextLabel", {
		Size = UDim2.new(1, 0, 0, 40),
		BackgroundTransparency = 1,
		Font = Enum.Font.Gotham,
		Text = "select all, then copy this text into a .txt file",
		TextColor3 = Color3.fromRGB(180, 185, 200),
		TextSize = 13,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, exportFrame)

	local exportBox = make("TextBox", {
		Position = UDim2.new(0, 0, 0, 44),
		Size = UDim2.new(1, 0, 1, -98),
		BackgroundColor3 = COLORS.field,
		BorderSizePixel = 0,
		ClearTextOnFocus = false,
		Font = Enum.Font.Code,
		MultiLine = true,
		Text = "",
		TextColor3 = Color3.fromRGB(220, 225, 235),
		TextSize = 13,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
	}, exportFrame)
	addPadding(exportBox, 6, 6, 6, 6)

	local exportButtons = make("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
	}, exportFrame)
	addRow(exportButtons, Enum.FillDirection.Horizontal)
	local selectAll = makeButton(exportButtons, "select all", 0.5)
	local backButton = makeButton(exportButtons, "back", 0.5)

	local buttons = make("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, 44),
		BackgroundTransparency = 1,
	}, panel)
	addRow(buttons, Enum.FillDirection.Horizontal)
	local clearButton = makeButton(buttons, "clear", 0.5)
	local exportButton = makeButton(buttons, "export .txt", 0.5)

	local rows: { [string]: any } = {}
	local nextLayoutOrder = 0

	local function rowText(entry: any): string
		local count = if entry.count > 1
			then `  <font color="#ffc04d">x{entry.count}</font>`
			else ""
		local stoppedTag = if paused[entry.name] then `  <font color="#ff8f66">stopped</font>` else ""
		return `{escapeRichText(entry.name)}{stoppedTag}\n<font color="#8fd6ff">{escapeRichText(entry.method)}</font>{count}\n<font color="#9aa0b0">{escapeRichText(entry.lastArgs)}</font>`
	end

	local function makeRow(entry: any, order: number)
		local frame = make("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = COLORS.row,
			BorderSizePixel = 0,
			LayoutOrder = order,
		}, list)
		addCorner(frame, 6)

		local label = make("TextLabel", {
			Position = UDim2.fromOffset(6, 0),
			Size = UDim2.new(1, -58, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Font = Enum.Font.Gotham,
			RichText = true,
			Text = "",
			TextColor3 = COLORS.text,
			TextSize = 14,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, frame)
		addPadding(label, 6, 6, 0, 0)

		-- Stops the log for this remote only. 40 px touch target.
		local button = make("TextButton", {
			Name = "Stop",
			AnchorPoint = Vector2.new(1, 0),
			Position = UDim2.new(1, -6, 0, 6),
			Size = UDim2.fromOffset(40, 40),
			BackgroundColor3 = COLORS.button,
			BorderSizePixel = 0,
			Font = Enum.Font.GothamMedium,
			Text = "stop",
			TextColor3 = COLORS.text,
			TextSize = 12,
		}, frame)
		addCorner(button, 8)

		return { frame = frame, label = label, button = button }
	end

	local function refresh()
		local query = string.lower(searchBox.Text)
		local total, matched = 0, 0

		for _, entry in entries do
			total += entry.count

			local visible = query == "" or string.find(entry.lowerName, query, 1, true) ~= nil
			if visible then
				matched += 1
			end

			local row = rows[entry.key]
			if not row and visible then
				nextLayoutOrder += 1
				row = makeRow(entry, nextLayoutOrder)
				row.button.Activated:Connect(function()
					RemoteSpy.togglePaused(entry.name)
					refresh()
				end)
				rows[entry.key] = row
			end

			if row then
				row.frame.Visible = visible
				if visible then
					local stopped = paused[entry.name] == true
					row.label.Text = rowText(entry)
					row.label.TextTransparency = if stopped then 0.45 else 0
					row.button.Text = if stopped then "start" else "stop"
					row.button.BackgroundColor3 = if stopped then COLORS.buttonStopped else COLORS.button
				end
			end
		end

		if #entries == 0 then
			status.Text = "waiting for calls"
		elseif query ~= "" then
			status.Text = `showing {matched} of {#entries} remote calls, {total} total`
		else
			status.Text = `{#entries} remote calls, {total} total`
		end
	end

	local loopRunning = false
	local function startLoop()
		if loopRunning then
			return
		end
		loopRunning = true
		task.spawn(function()
			while ui and ui.screen.Parent do
				if not ui.panel.Visible or ui.exportFrame.Visible then
					task.wait(0.2)
					continue
				end
				refresh()
				task.wait(0.2)
			end
			loopRunning = false
		end)
	end

	local function showPanel()
		panel.Visible = true
		exportFrame.Visible = false
		refresh()
		startLoop()
	end

	local function hidePanel()
		panel.Visible = false
	end

	openButton.Activated:Connect(showPanel)
	closeButton.Activated:Connect(hidePanel)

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

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		list.CanvasPosition = Vector2.new(0, 0)
		refresh()
	end)

	ui = {
		screen = screen,
		panel = panel,
		exportFrame = exportFrame,
		showPanel = showPanel,
	}
end

function RemoteSpy.showUi()
	if not ui then
		-- An error here used to disappear into the caller's pcall. Report it.
		local ok, err = pcall(buildUi)
		if not ok then
			warn(`{PREFIX} UI build failed: {err}`)
			return
		end
	end
	if ui then
		ui.showPanel()
	end
end

function RemoteSpy.hideUi()
	if ui then
		ui.panel.Visible = false
	end
end

-- Printed once when the module is first required, so you know it loaded.
print(`{PREFIX} loaded on the {side()}, require ok`)

-- In an executor: expose the module and open the panel, so one loadstring line
-- shows the UI without a second call.
if isExecutor then
	local ok, env = pcall(executorValue("getgenv"))
	if ok and type(env) == "table" then
		env.RemoteSpy = RemoteSpy
	end
	task.defer(RemoteSpy.showUi)
end

return RemoteSpy
