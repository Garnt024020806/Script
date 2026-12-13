-- The Forge: auto mine rock + auto farm monster
-- 1. The script scans Workspace for zones, so you do not type zone or world
--    names. It works in every world.
-- 2. Put this in StarterPlayerScripts (your own game) or run it with your executor.
-- 3. Pick a zone, then press Start.

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local player = Players.LocalPlayer

--============================== CONFIG ==============================--

local CONFIG = {
	speed = 45,          -- tween speed, studs per second (5..100)
	range = 10,          -- stop this far from the rock or monster
	tick = 0.3,          -- time between tool clicks
	useTime = 30,        -- max seconds on one rock or monster before it gives up
	mine = {
		prompt = true,         -- use the ProximityPrompt on the rock (this game uses prompts)
		tool = "Pickaxe",
		remote = "",           -- path to the mine RemoteEvent, "" = use the tool
		remoteArg = "target",   -- "target", "part", "position" or "none"
		names = { "Basalt Rock", "Ore", "Rock" }, -- rock model names
		part = "Hitbox",                       -- part to walk to, "" = any part
	},
	farm = {
		prompt = true,         -- use the ProximityPrompt on the monster
		tool = "Sword",
		remote = "",           -- path to the attack RemoteEvent, "" = use the tool
		remoteArg = "target",   -- "target", "part", "position" or "none"
		part = "HumanoidRootPart",             -- part to walk to, "" = any part
		spawnName = "SpawnedObject",           -- ObjectValue that points at the live monster
		searchRadius = 200,                    -- fallback: monsters this close to the zone spawn
	},
}

local MODES = { "mine", "farm" }

--============================== HELPERS ==============================--

-- "Workspace.Rocks.Zone1" -> the Instance, or nil
local function resolve(path)
	local node = game
	for part in string.gmatch(path, "[^%.]+") do
		local nextNode = node:FindFirstChild(part)
		if not nextNode then
			return nil
		end
		node = nextNode
	end
	return node
end

-- the part we walk to
local function nodePart(obj)
	if obj:IsA("BasePart") then
		return obj
	end
	if obj:IsA("Model") and obj.PrimaryPart then
		return obj.PrimaryPart
	end
	return obj:FindFirstChildWhichIsA("BasePart", true)
end

-- the named part of the target, or the closest thing to it
local function targetPart(obj, partName)
	if partName and partName ~= "" then
		local part = obj:FindFirstChild(partName, true)
		if part and part:IsA("BasePart") then
			return part
		end
	end
	return nodePart(obj)
end

-- rock or monster still alive
local function isAlive(obj)
	local humanoid = obj:FindFirstChildOfClass("Humanoid")
	if humanoid then
		return humanoid.Health > 0
	end
	local health = obj:FindFirstChild("Health") or obj:FindFirstChild("Hp") or obj:FindFirstChild("HP")
	if health and health:IsA("ValueBase") then
		return health.Value > 0
	end
	local attribute = obj:GetAttribute("Health")
	if typeof(attribute) == "number" then
		return attribute > 0
	end
	return true
end

-- rocks in a zone
local function rocks(root)
	local names = {}
	for _, name in ipairs(CONFIG.mine.names) do
		names[name] = true
	end
	local found = {}
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("Model") and names[d.Name] and nodePart(d) then
			table.insert(found, d)
		end
	end
	return found
end

-- monsters in a zone: the game keeps the live monster in SpawnedObject
local function monsters(root)
	local found, seen = {}, {}
	for _, d in ipairs(root:GetDescendants()) do
		if d:IsA("ObjectValue") and d.Name == CONFIG.farm.spawnName then
			local mob = d.Value
			if mob and mob:IsDescendantOf(Workspace) and isAlive(mob) and not seen[mob] then
				seen[mob] = true
				table.insert(found, mob)
			end
		end
	end
	if #found > 0 then
		return found
	end
	-- fallback: live monsters around the zone spawn, when SpawnedObject is empty
	local spawn = root:FindFirstChild("SpawnLocation", true)
	local center = spawn and nodePart(spawn)
	if not center then
		return found
	end
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local character = player.Character
	params.FilterDescendantsInstances = character and { character } or {}
	for _, part in ipairs(Workspace:GetPartBoundsInRadius(center.Position, CONFIG.farm.searchRadius, params)) do
		local model = part.Parent
		if model and model:IsA("Model") and not seen[model]
			and model:FindFirstChildOfClass("Humanoid")
			and not Players:GetPlayerFromCharacter(model) and isAlive(model) then
			seen[model] = true
			table.insert(found, model)
		end
	end
	return found
end

-- closest live target to the player
local function nearest(list, partName)
	local character = player.Character
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not rootPart then
		return nil
	end
	local best, bestPart, bestDist
	for _, obj in ipairs(list) do
		if obj.Parent and isAlive(obj) then
			local part = targetPart(obj, partName)
			if part then
				local dist = (part.Position - rootPart.Position).Magnitude
				if not bestDist or dist < bestDist then
					best, bestPart, bestDist = obj, part, dist
				end
			end
		end
	end
	return best, bestPart
end

-- tween to a position at CONFIG.speed, true when close enough
local function approach(position, stopDistance)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local rootPart = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not rootPart or humanoid.Health <= 0 then
		return false
	end
	local stop = stopDistance or CONFIG.range
	local from = rootPart.Position
	local distance = (position - from).Magnitude
	if distance <= stop then
		return true
	end
	local speed = math.clamp(CONFIG.speed or 45, 5, 100)
	local dir = (position - from).Unit
	local goal = CFrame.new(position - dir * math.min(stop, distance))
	local travel = (goal.Position - from).Magnitude
	local tween = TweenService:Create(
		rootPart,
		TweenInfo.new(travel / speed, Enum.EasingStyle.Linear),
		{ CFrame = goal }
	)
	local diedConn = humanoid.Died:Connect(function()
		tween:Cancel()
	end)
	rootPart.Anchored = true
	tween:Play()
	while tween.PlaybackState == Enum.PlaybackState.Playing do
		if humanoid.Health <= 0 then
			tween:Cancel()
		end
		task.wait(0.05)
	end
	diedConn:Disconnect()
	rootPart.Anchored = false
	return humanoid.Health > 0
end

-- equip the named tool, nil when the player does not have it
local function equip(name)
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		return nil
	end
	local held = character:FindFirstChildOfClass("Tool")
	if held and held.Name == name then
		return held
	end
	local backpack = player:FindFirstChild("Backpack")
	local tool = backpack and backpack:FindFirstChild(name, true)
	if not tool then
		tool = character:FindFirstChild(name, true)
	end
	if tool and tool:IsA("Tool") then
		if tool.Parent ~= character then
			humanoid:EquipTool(tool)
			task.wait(0.15)
		end
		return tool
	end
	return nil
end

local function use(tool)
	pcall(function()
		tool:Activate()
	end)
end

-- RemoteEvent from CONFIG, nil when the path is empty or not found
local warned = {}
local function getRemote(mode)
	local path = CONFIG[mode].remote
	if not path or path == "" then
		return nil
	end
	local remote = resolve(path)
	if remote and remote:IsA("RemoteEvent") then
		return remote
	end
	if not warned[path] then
		warn("[Forge] RemoteEvent not found: " .. path .. " — using the tool instead")
		warned[path] = true
	end
	return nil
end

-- send one action to the remote, true when it worked
local function fire(remote, kind, target, part)
	return pcall(function()
		if kind == "none" then
			remote:FireServer()
		elseif kind == "part" then
			remote:FireServer(part)
		elseif kind == "position" then
			remote:FireServer(part.Position)
		else
			remote:FireServer(target)
		end
	end)
end

-- ProximityPrompt on the target: this game uses prompts, not tools, for
-- mine and attack (see StarterPlayerScripts.ProximityPromptScript)
local function promptOf(target)
	for _, d in ipairs(target:GetDescendants()) do
		if d:IsA("ProximityPrompt") and d.Enabled then
			return d
		end
	end
end

-- nearest enabled prompt in the same zone, close to the target part
local function promptNear(zone, position)
	local best, bestDist
	for _, d in ipairs(zone:GetDescendants()) do
		if d:IsA("ProximityPrompt") and d.Enabled then
			local anchor = d.Parent
			local anchorPart = anchor and (anchor:IsA("BasePart") and anchor or nodePart(anchor))
			if anchorPart then
				local dist = (anchorPart.Position - position).Magnitude
				if dist <= 30 and (not bestDist or dist < bestDist) then
					best, bestDist = d, dist
				end
			end
		end
	end
	return best
end

-- hold a prompt for its full hold time so the game accepts it
local function holdPrompt(prompt)
	pcall(function()
		prompt:InputHoldBegin()
	end)
	task.wait(math.max(prompt.HoldDuration or 0, 0) + 0.2)
	pcall(function()
		prompt:InputHoldEnd()
	end)
end

--============================== ZONES ==============================--

local zones = { mine = {}, farm = {} }

local rockNames = {}
for _, name in ipairs(CONFIG.mine.names) do
	rockNames[name] = true
end

local function hasRock(zone)
	for _, d in ipairs(zone:GetDescendants()) do
		if d:IsA("Model") and rockNames[d.Name] and nodePart(d) then
			return true
		end
	end
	return false
end

local function zoneLabel(zone)
	return (zone:GetFullName():gsub("^Workspace%.", ""))
end

-- No zone or world name is typed here. A zone is any container with a
-- SpawnLocation: rocks inside = mine zone, SpawnedObject inside = farm zone.
-- The scan reads Workspace itself, so it finds the zones of the world you are in.
local function detect()
	zones.mine, zones.farm = {}, {}
	local seen = {}
	for _, d in ipairs(Workspace:GetDescendants()) do
		if d.Name == "SpawnLocation" and d.Parent and not seen[d.Parent] then
			seen[d.Parent] = true
			local zone = d.Parent
			if hasRock(zone) then
				table.insert(zones.mine, zone)
			elseif zone:FindFirstChild(CONFIG.farm.spawnName, true) then
				table.insert(zones.farm, zone)
			end
		end
	end
	for _, mode in ipairs(MODES) do
		table.sort(zones[mode], function(a, b)
			return zoneLabel(a) < zoneLabel(b)
		end)
	end
end

detect()

--============================== RUNNER ==============================--

local session = { mode = nil, gen = 0, zones = { mine = 1, farm = 1 } }

-- one loop for both modes: mine or farm the chosen zone
local function run(mode, generation)
	local conf = CONFIG[mode]
	while session.mode == mode and generation == session.gen do
		if not zones[mode][session.zones[mode]] then
			detect()
			if #zones[mode] > 0 then
				session.zones[mode] = math.clamp(session.zones[mode], 1, #zones[mode])
			end
		end
		local zone = zones[mode][session.zones[mode]]
		local list = zone and (mode == "mine" and rocks(zone) or monsters(zone))
		local target, part = nearest(list or {}, conf.part)

		if not part then
			task.wait(1)
		else
			local remote = getRemote(mode)
			local tool = (not conf.prompt and not remote) and equip(conf.tool) or nil
			local left = CONFIG.useTime
			while session.mode == mode and generation == session.gen
				and left > 0 and target.Parent and isAlive(target) do
				part = targetPart(target, conf.part)
				if not part then
					break
				end
				local prompt = conf.prompt and (promptOf(target) or promptNear(zone, part.Position)) or nil
				local stop = CONFIG.range
				if prompt then
					stop = math.clamp(prompt.MaxActivationDistance - 2, 2, CONFIG.range)
				end
				if not approach(part.Position, stop) then
					break -- could not reach it, try another one
				end
				if prompt then
					holdPrompt(prompt)
				elseif remote then
					fire(remote, conf.remoteArg, target, part)
				elseif tool then
					use(tool)
				else
					break -- nothing to press
				end
				task.wait(CONFIG.tick)
				left = left - CONFIG.tick
			end
		end
	end
end

--============================== GUI ==============================--

local playerGui = player:WaitForChild("PlayerGui")
local oldGui = playerGui:FindFirstChild("ForgeFarm")
if oldGui then
	oldGui:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "ForgeFarm"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local ACCENT = Color3.fromRGB(255, 200, 90)
local DARK = Color3.fromRGB(24, 24, 28)
local ROW = Color3.fromRGB(52, 52, 60)
local GREEN = Color3.fromRGB(48, 130, 70)
local RED = Color3.fromRGB(150, 60, 60)
local GREY = Color3.fromRGB(64, 64, 74)
local TEXT = Color3.fromRGB(235, 235, 240)

local main = Instance.new("Frame")
main.Size = UDim2.fromOffset(300, 520)
main.Position = UDim2.new(0, 20, 0.5, -260)
main.BackgroundColor3 = DARK
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = main

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -32, 0, 26)
title.Position = UDim2.fromOffset(16, 14)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "The Forge — Auto"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextSize = 17
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

-- what the script is doing right now
local status = Instance.new("TextLabel")
status.Size = UDim2.new(1, -32, 0, 16)
status.Position = UDim2.fromOffset(16, 40)
status.BackgroundTransparency = 1
status.Font = Enum.Font.Gotham
status.Text = "Idle"
status.TextColor3 = Color3.fromRGB(150, 150, 160)
status.TextSize = 12
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextTruncate = Enum.TextTruncate.AtEnd
status.Parent = main

local list = Instance.new("ScrollingFrame")
list.Size = UDim2.new(1, -32, 1, -134)
list.Position = UDim2.fromOffset(16, 66)
list.BackgroundTransparency = 1
list.BorderSizePixel = 0
list.ScrollBarThickness = 4
list.CanvasSize = UDim2.new()
list.AutomaticCanvasSize = Enum.AutomaticSize.Y
list.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.Parent = list

local ui = { buttons = { mine = {}, farm = {} }, toggles = {} }
local build -- filled in after the sections are built

local function makeLabel(text, textSize)
	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 0, 18)
	label.BackgroundTransparency = 1
	label.Font = Enum.Font.GothamBold
	label.Text = text
	label.TextColor3 = ACCENT
	label.TextSize = textSize or 13
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Parent = list
	return label
end

local function makeButton(text, color, parent, height, centered)
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, height or 30)
	button.BackgroundColor3 = color
	button.BorderSizePixel = 0
	button.AutoButtonColor = true
	button.Font = Enum.Font.Gotham
	button.Text = text
	button.TextColor3 = TEXT
	button.TextSize = 13
	button.TextXAlignment = centered and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
	button.TextTruncate = Enum.TextTruncate.AtEnd
	button.Parent = parent
	local padding = Instance.new("UIPadding")
	padding.PaddingLeft = UDim.new(0, 10)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = button
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 6)
	corner.Parent = button
	return button
end

local function refresh()
	for _, mode in ipairs(MODES) do
		for i, button in ipairs(ui.buttons[mode]) do
			local zone = zones[mode][i]
			local active = i == session.zones[mode]
			button.Text = (active and "▸ " or "   ") .. (zone and zoneLabel(zone) or "?")
			button.BackgroundColor3 = active and ACCENT or ROW
			button.TextColor3 = active and DARK or TEXT
			button.Font = active and Enum.Font.GothamBold or Enum.Font.Gotham
		end
		local toggle = ui.toggles[mode]
		local running = session.mode == mode
		toggle.Text = (running and "■ Stop " or "▶ Start ") .. mode
		toggle.BackgroundColor3 = running and RED or GREEN
	end
	local zone = session.mode and zones[session.mode][session.zones[session.mode]]
	status.Text = zone and ((session.mode == "mine" and "Mining · " or "Farming · ") .. zoneLabel(zone)) or "Idle"
	status.TextColor3 = zone and ACCENT or Color3.fromRGB(150, 150, 160)
end

local function toggle(mode)
	if session.mode == mode then
		session.mode = nil
	else
		if not zones[mode][1] then
			detect()
			build()
		end
		if not zones[mode][1] then
			warn("[Forge] no " .. mode .. " zone found in Workspace")
			return
		end
		session.mode = mode
		session.gen = session.gen + 1
		task.spawn(run, mode, session.gen)
	end
	refresh()
end

local function buildSection(mode)
	makeLabel(mode == "mine" and "MINE ROCK" or "FARM MONSTER", 14)
	for i, zone in ipairs(zones[mode]) do
		local button = makeButton(zoneLabel(zone), ROW, list, 30)
		button.MouseButton1Click:Connect(function()
			session.zones[mode] = i
			refresh()
		end)
		ui.buttons[mode][i] = button
	end
	local toggleButton = makeButton("", GREEN, list, 34, true)
	toggleButton.MouseButton1Click:Connect(function()
		toggle(mode)
	end)
	ui.toggles[mode] = toggleButton
end

function build()
	for _, child in ipairs(list:GetChildren()) do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	ui.buttons = { mine = {}, farm = {} }
	ui.toggles = {}
	buildSection("mine")
	buildSection("farm")
	local rescan = makeButton("Rescan zones", GREY, list, 34, true)
	rescan.MouseButton1Click:Connect(function()
		session.mode = nil
		detect()
		build()
	end)
	refresh()
end

build()

local footer = Instance.new("Frame")
footer.Size = UDim2.new(1, -32, 0, 34)
footer.Position = UDim2.new(0, 16, 1, -50)
footer.BackgroundTransparency = 1
footer.Parent = main

local footerLayout = Instance.new("UIGridLayout")
footerLayout.CellSize = UDim2.new(0.5, -4, 1, 0)
footerLayout.CellPadding = UDim2.new(0, 8, 0, 0)
footerLayout.Parent = footer

local stopAll = makeButton("Stop all", RED, footer, 34, true)
stopAll.MouseButton1Click:Connect(function()
	session.mode = nil
	refresh()
end)

local dump = makeButton("Print names", GREY, footer, 34, true)
dump.MouseButton1Click:Connect(function()
	print("--- The Forge: zone folders ---")
	for _, mode in ipairs(MODES) do
		print(mode == "mine" and "Mine zones:" or "Farm zones:")
		for _, zone in ipairs(zones[mode]) do
			print("  " .. zoneLabel(zone))
		end
	end
	print("--- ProximityPrompts in Workspace ---")
	local promptCount = 0
	for _, obj in ipairs(Workspace:GetDescendants()) do
		if obj:IsA("ProximityPrompt") then
			promptCount = promptCount + 1
			if promptCount <= 30 then
				print(obj:GetFullName())
				print("   action=" .. tostring(obj.ActionText) .. " object=" .. tostring(obj.ObjectText)
					.. " hold=" .. tostring(obj.HoldDuration) .. " distance=" .. tostring(obj.MaxActivationDistance))
			end
		end
	end
	print("prompt count: " .. promptCount)
	print("--- RemoteEvents in ReplicatedStorage ---")
	for _, obj in ipairs(ReplicatedStorage:GetDescendants()) do
		if obj:IsA("RemoteEvent") then
			print(obj:GetFullName())
		end
	end
end)

refresh()
