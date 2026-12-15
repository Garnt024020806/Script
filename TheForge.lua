--[[
  The Forge | Mine Rock + Sell Ore   (v0.3.1)
  ขุดหิน + ขายแร่ / mine rocks + sell ore

  >>> แก้อะไรไปในเวอร์ชันนี้ (v0.3.0 -> v0.3.1) <<<
  1) Farm Monster: มอนชื่อต่างกันแค่เลขท้าย (a1 a2 a3 a4) รวมเป็นรายการเดียวชื่อ "a" (mobBaseName)
     ค่า monsters ที่เซฟไว้เป็นชื่อมีเลขท้าย จะถูกแปลงเป็นชื่อรวมให้ตอนโหลด
  2) Farm Monster: เพิ่มการ์ด "โซนที่จะตีมอน" ใช้ลิสต์โซนเดียวกับโหมดขุด (zoneNameList)
     ตีเฉพาะมอนที่อยู่ห่างหินของโซนนั้นไม่เกิน CFG.mobZoneRange (ผมไม่รู้ว่าเกมเก็บโซนของมอนไว้ตรงไหน
     เลยใช้ตำแหน่งหินของโซนแทน) ไม่เลือกโซนเลย = ทุกโซน

  >>> เวอร์ชันก่อนหน้า (v0.2.3 -> v0.3.0) <<<
  1) ขายแร่: เพิ่ม "เก็บแร่ไว้ชนิดละ N ชิ้น" (CFG.keepOre) แร่ใน rarity ที่เลือกจะขายเฉพาะส่วนที่เกิน N
     (0 = ขายหมดเหมือนเดิม) ถ้าอ่านจำนวนในกระเป๋าไม่ได้จะไม่ขายตัวนั้น กันขายเกิน
  2) โหลดรายชื่อแร่/หินจากหน้า Index เอง (autoLoadIndex) รอเมนูสร้างเสร็จแล้วกดแท็บให้ ไม่ต้องเปิด Index เอง
     และอ่านทุก Grid ถ้าชื่อเกาะไม่ตรงตาราง ISLAND_INDEX_SECTIONS
  3) กันยืนนิ่งค้าง: (ก) ตายแล้วเกิดใหม่ให้ลอยกลับไปหินเอง (ข) จุดคริหายไม่ต้องรอ 30 วิ
     (ค) remote ตี/ขาย มีเวลาหมด (ง) watchdog ไม่ขยับนานเกิน CFG.watchdogSeconds = ข้ามหินก้อนนั้น

  >>> เวอร์ชันก่อนหน้า (v0.2.2 -> v0.2.3) <<<
  1) หินที่ถูกข้ามเพราะแร่ไม่ตรง: จำ HP ตอนข้ามไว้ (markSkip) ถ้า HP เปลี่ยน/รี (skipExpired)
     จะกลับไปขุดก้อนนั้นใหม่ทันที ไม่ต้องรอครบ oreSkipSeconds
  2) findRock + mineRock: ทุกจุดที่ตั้ง skipped[] ของหินเปลี่ยนมาใช้ markSkip เพื่อเก็บ HP ด้วย
]]

-- กันรันซ้ำ / stop old copy
local genv = (getgenv and getgenv()) or _G
if genv.__ForgeMS then pcall(genv.__ForgeMS.stop) end

if not game:IsLoaded() then game.Loaded:Wait() end

local Players         = game:GetService("Players")
local RS              = game:GetService("ReplicatedStorage")
local RunService      = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService     = game:GetService("HttpService")
local lp              = Players.LocalPlayer

------------------------------------------------------------
-- 1) CONFIG
------------------------------------------------------------
local CFG = {
    lang         = "TH",
    tweenSpeed   = 45,
    mining       = false,
    autoSell     = true,
    sellInterval = 60,
    sellRarities = {}, -- rarity ที่จะขายผ่าน SellAnywhere (ว่าง = ไม่ขาย)
    hitDelay     = 0.001,
    mineArg      = "Pickaxe",
    mode         = "mine", -- "mine" = ขุดหิน, "mob" = ตีมอน
    weaponArg    = "Weapon",
    monsterHeight = 3,
    monsterBack = 4, -- ยืนตีด้านหลังมอน ห่าง 4 stud
    monsterTimeout = 30,
    monsterScanInterval = 1,
    monsterInterrupt = true, -- ขุดอยู่แล้วเจอมอนรอบๆ ให้หยุดขุดไปตีมอนก่อน
    monsterRange = 30,       -- ระยะรอบตัว (studs) ที่ถือว่าเจอมอน
    monsters = {},
    mobZoneRange = 80,       -- มอนต้องอยู่ห่างหินของโซนที่เลือกไม่เกินกี่ studs ถึงนับว่าอยู่ในโซน / max studs from a selected zone's rocks
    rockTimeout  = 20,
    stuckSeconds = 6,
    skipHPAbove  = 0,
    critDistance = 3,
    critHeight   = 0,
    hitCrit      = true,
    oreSkipSeconds = 300,
    ores = {},
    skipRocks = {}, -- หินที่ต้องเช็คแร่ (ชื่อตรงเป๊ะ) ไม่เลือกเลย = เช็คทุกก้อน
    scanInterval = 5,
    keepOre      = 0,    -- เก็บแร่แต่ละชนิดไว้กี่ชิ้น เกินนี้ขายทิ้ง 0 = ขายหมด / keep N of each ore, sell the rest, 0 = sell all
    sellTimeout  = 10,   -- รอ remote ขายสูงสุดกี่วิ / max seconds to wait for the sell remote
    hitTimeout   = 3,    -- รอ remote ตีสูงสุดกี่วิ กันเกมไม่ตอบแล้วยืนค้าง / max seconds to wait for a hit remote
    watchdogSeconds = 25, -- ไม่ขยับ/ไม่ตีโดนนานเกินนี้ = ข้ามหินก้อนนี้ / no progress this long = skip the rock
    areas = {},
}

------------------------------------------------------------
-- 2) ข้อความ TH / EN
------------------------------------------------------------
local TEXT = {
    TH = {
        title = "The Forge | ขุด + ขาย",
        start = "เริ่มขุด", stop = "หยุด",
        sellOn = "ขายออโต้: เปิด", sellOff = "ขายออโต้: ปิด",
        lang = "ภาษา: ไทย", speed = "ความเร็ว ",
        idle = "พร้อมแล้ว",
        mining = "กำลังขุด: ",
        noTool = "ไม่เจอพิกแอกซ์ในมือ ถือไว้ก่อน",
        noRock = "ไม่เจอหิน รอสแกนใหม่...",
        zone = "โซน: ", zoneAll = "ทุกโซน", zones = "โซน",
        allZonesBtn = "ทุกโซน (ล้างที่เลือก)", refreshZones = "รีเฟรชรายชื่อโซน",
        mob = "มอน: ", mobAll = "ทุกมอน", kinds = "ชนิด",
        allMobsBtn = "ทุกมอน (ล้างที่เลือก)", refreshMobs = "รีเฟรชรายชื่อมอน",
        modeMine = "โหมด: ขุดหิน", modeMob = "โหมด: ตีมอน", startMob = "เริ่มตีมอน",
        noMob = "ไม่เจอมอน รอสแกนใหม่...", noWeapon = "ไม่เจอของในมือ ถืออาวุธไว้ก่อน",
        attacking = "กำลังตี: ",
        cardMode = "โหมดการทำงาน", cardModeDesc = "สลับระหว่างขุดหินกับตีมอน (ถ้ากำลังทำงานอยู่จะหยุดให้ก่อน)",
        valMine = "ขุดหิน", valMob = "ตีมอน",
        tabRock = "Farm Rock", tabMonster = "Farm Monster",
        tabRockDesc = "ขุดหินตามโซน/แร่ที่เลือก + ขายออโต้",
        tabMonsterDesc = "ตีมอนสเตอร์ใน Living ตามรายการที่เลือก",
        cardZone = "โซนที่จะขุด", cardZoneDesc = "เลือกได้หลายโซน ไม่เลือกเลย = ทุกโซน",
        cardMob = "มอนที่จะตี", cardMobDesc = "ชื่อซ้ำ/เลขท้ายต่างกัน (a1 a2 a3) รวมเป็นอันเดียว ไม่เลือก = ทุกตัว เลข = จำนวนที่เจอ",
        cardMobZone = "โซนที่จะตีมอน", cardMobZoneDesc = "ใช้ลิสต์โซนเดียวกับโหมดขุด ตีเฉพาะมอนที่อยู่ใกล้หินของโซนนั้น ไม่เลือก = ทุกโซน",
        cardSell = "ขายออโต้", cardSellDesc = "ขายแร่ผ่านหน้าขายในเกมตาม rarity ที่เลือกด้านล่าง ตัวที่ติด Fav จะไม่ถูกขาย",
        cardRarity = "Rarity ที่จะขาย", cardRarityDesc = "เลือกได้หลาย rarity จากในเกม ไม่เลือกเลย = ไม่ขายแร่ ตัวที่ติด Fav ไม่ขายเสมอ",
        rarityNone = "ไม่ขาย (ยังไม่เลือก)", allRaritiesBtn = "ล้าง rarity ที่เลือก", refreshRarities = "รีเฟรชรายชื่อ rarity",
        searchPlaceholder = "ค้นหา...", searchNone = "ไม่พบรายการที่ตรงกับการค้นหา",
        cardSpeed = "ความเร็วบิน", cardSpeedDesc = "studs ต่อวินาที ปรับได้ 1-100 ยิ่งสูงยิ่งเสี่ยงโดนเตะ",
        cardLang = "ภาษา", cardLangDesc = "สลับภาษาของเมนู ไทย / English", valLang = "ไทย",
        cardOre = "แร่ที่ต้องการ", cardOreDesc = "ข้ามหินที่ไม่มีแร่ที่เลือก ไม่เลือกเลย = ขุดทุกหิน รายชื่อเพิ่มเองเมื่อสคริปต์เห็นแร่ใหม่",
        oreAll = "ทุกแร่", allOresBtn = "ทุกแร่ (ล้างที่เลือก)", refreshOres = "รีเฟรชรายชื่อแร่",
        cardSkip = "หินที่ต้องเช็คแร่", cardSkipDesc = "หินที่ติ๊ก: ตีจนแร่โผล่ ถ้าไม่ตรงค่อยข้าม ก้อนอื่นขุดปกติ ไม่ติ๊กเลย = เช็คทุกก้อน",
        skipNone = "เช็คทุกก้อน", allSkipBtn = "เช็คทุกก้อน (ล้างที่เลือก)", refreshSkip = "รีเฟรชรายชื่อหิน",
        cardCrit = "ตีติดคริ", cardCritDesc = "ไปยืนหน้าจุดคริ (RockCritical) ของหินแล้วหันเข้าหา ให้การขุดโดน part นั้น",
        showUi = "เปิดเมนู (Ctrl)",
        selling = "กำลังขายแร่...", noSellItems = "ไม่มีแร่ตาม rarity ที่เลือก (ข้าม Fav)",
        sellUiMissing = "ไม่พบ remote SellAnywhere",
        sold = "ขายแล้ว",
        cardKeep = "เก็บแร่ไว้ชนิดละ", cardKeepDesc = "เก็บแร่แต่ละชนิดไว้กี่ชิ้น (ใน rarity ที่เลือก) เกินจากนี้ขายทิ้ง 0 = ขายหมด",
        unstuck = "ยืนค้างนานเกินไป ข้ามหินก้อนนี้", noRockSkipped = "หินที่เหลือถูกข้ามอยู่ รอหินรีเกิด...",
    },
    EN = {
        title = "The Forge | Mine + Sell",
        start = "Start mining", stop = "Stop",
        sellOn = "Auto sell: ON", sellOff = "Auto sell: OFF",
        lang = "Language: EN", speed = "Speed ",
        idle = "Ready",
        mining = "Mining: ",
        noTool = "No pickaxe in hand, equip it first",
        noRock = "No rock found, rescanning...",
        zone = "Zone: ", zoneAll = "All zones", zones = "zones",
        allZonesBtn = "All zones (clear selection)", refreshZones = "Refresh zone list",
        mob = "Mob: ", mobAll = "All mobs", kinds = "types",
        allMobsBtn = "All mobs (clear selection)", refreshMobs = "Refresh mob list",
        modeMine = "Mode: Mine rocks", modeMob = "Mode: Hit mobs", startMob = "Start hitting mobs",
        noMob = "No monster found, rescanning...", noWeapon = "Nothing in hand, equip your weapon first",
        attacking = "Hitting: ",
        cardMode = "Mode", cardModeDesc = "Switch between mining rocks and hitting mobs (stops the current job first)",
        valMine = "Mine rocks", valMob = "Hit mobs",
        tabRock = "Farm Rock", tabMonster = "Farm Monster",
        tabRockDesc = "Mine rocks by selected zone/ore + auto sell",
        tabMonsterDesc = "Hit monsters in Living by selected list",
        cardZone = "Target zones", cardZoneDesc = "Pick one or more zones, none = all zones",
        cardMob = "Target mobs", cardMobDesc = "Same names / trailing numbers (a1 a2 a3) merge into one entry, none = all. Number = how many found",
        cardMobZone = "Mob zones", cardMobZoneDesc = "Uses the same zone list as mining. Only mobs near that zone's rocks are hit, none = all zones",
        cardSell = "Auto sell", cardSellDesc = "Sells ores in the game sell UI by the rarities selected below. Favourited ores are never sold",
        cardRarity = "Rarities to sell", cardRarityDesc = "Pick one or more rarities from the game, none = sell nothing. Favourited ores are never sold",
        rarityNone = "Sell none (not picked)", allRaritiesBtn = "Clear selected rarities", refreshRarities = "Refresh rarity list",
        searchPlaceholder = "Search...", searchNone = "No matching items",
        cardSpeed = "Fly speed", cardSpeedDesc = "Studs per second, 1-100. Higher = more risk of a kick",
        cardLang = "Language", cardLangDesc = "Switch the menu language: ไทย / English", valLang = "English",
        cardOre = "Wanted ores", cardOreDesc = "Skips rocks without a selected ore, none = mine every rock. The list grows as new ores are seen",
        oreAll = "All ores", allOresBtn = "All ores (clear selection)", refreshOres = "Refresh ore list",
        cardSkip = "Rocks to ore-check", cardSkipDesc = "Ticked rocks: hit until ore shows, leave if it does not match. Others mine normally. None ticked = check all",
        skipNone = "Check all", allSkipBtn = "Check all rocks (clear selection)", refreshSkip = "Refresh rock list",
        cardCrit = "Hit crits", cardCritDesc = "Stands in front of the rock's critical spot (RockCritical) and faces it so the hit lands on that part",
        showUi = "Show UI (Ctrl)",
        selling = "Selling ores...", noSellItems = "No ores for the selected rarities (Fav skipped)",
        sellUiMissing = "SellAnywhere remote not found",
        sold = "Sold",
        cardKeep = "Keep per ore", cardKeepDesc = "Keep this many of each ore (in selected rarities), sell the extra. 0 = sell all",
        unstuck = "Stuck too long, skipping this rock", noRockSkipped = "Remaining rocks are skipped, waiting for respawn...",
    },
}
local function L(key) return TEXT[CFG.lang][key] end

------------------------------------------------------------
-- 3) state / helpers
------------------------------------------------------------
local alive        = true
local skipped      = {}
local skipHP       = {} -- HP ตอนที่ข้ามหิน ไว้เช็คว่าเลือดรี/เปลี่ยนแล้วหรือยัง
local function clearRockSkips()
    for k in pairs(skipped) do skipped[k] = nil end
    for k in pairs(skipHP) do skipHP[k] = nil end
end
local rockCache    = {}
local lastScan     = 0
local hoverCF      = nil
local critFn       = nil
local hoverConn    = nil
local charConn     = nil
local hideConn     = nil
local oreWatchConn = nil
local indexWatchConn = nil
local uiHidden     = false
-- watchdog: เก็บเวลาที่ "ขยับ/ตีโดน" ล่าสุด ถ้านิ่งนานเกิน CFG.watchdogSeconds จะสั่งเลิกหินก้อนนี้
local lastProgress = os.clock()
local abortRock    = false
local lastHoverPos = Vector3.new(0, 0, 0)
local function markProgress() lastProgress = os.clock() end
local gui, statusLabel, startBtn, sellBtn, langBtn, speedLabel, zoneBtn, zoneFrame, tabRockBtn, tabMobBtn, modeAccent, modeSubtitle, mobBtn, mobFrame, oreBtn, oreFrame, mainFrame, showUiBtn, rarityBtn, rarityFrame, skipBtn, skipFrame, mobZoneBtn, mobZoneFrame
local dropdownSearch = {zone="", ore="", mob="", rarity="", skip="", mobzone=""}
local dropdownSearchBox = {}
local function searchMatches(kind, text)
    local q = dropdownSearch[kind]
    if not q or q == "" then return true end
    return text:lower():find(q:lower(), 1, true) ~= nil
end

local function setStatus(text)
    if statusLabel then statusLabel.Text = text end
end

local function getRemote(service, name)
    local ok, remote = pcall(function()
        return RS.Shared.Packages.Knit.Services[service].RF[name]
    end)
    return ok and remote or nil
end

local function hrp()
    local c = lp.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getTool()
    local c = lp.Character
    return c and c:FindFirstChildOfClass("Tool")
end

------------------------------------------------------------
-- 4) เดินทาง / movement + ถือเครื่องมือ
------------------------------------------------------------
local function getHumanoid()
    local c = lp.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function allTools()
    local list = {}
    local c = lp.Character
    if c then
        for _, t in ipairs(c:GetChildren()) do
            if t:IsA("Tool") then table.insert(list, t) end
        end
    end
    local bp = lp:FindFirstChildOfClass("Backpack")
    if bp then
        for _, t in ipairs(bp:GetChildren()) do
            if t:IsA("Tool") then table.insert(list, t) end
        end
    end
    return list
end

local function isPickaxeTool(t)
    return t.Name == CFG.mineArg or t.Name:lower():find("pickaxe") ~= nil
end

local function equipTool(t)
    if not t then return false end
    if t.Parent == lp.Character then return true end
    local hum = getHumanoid()
    if not hum then return false end
    hum:EquipTool(t)
    task.wait(0.15)
    return t.Parent == lp.Character
end

local function heldToolMatches(wantPickaxe)
    local t = getTool()
    return t ~= nil and isPickaxeTool(t) == wantPickaxe
end

local function equipHotbar(n, wantPickaxe)
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    local slot = pg and pg:FindFirstChild("BackpackGui")
    slot = slot and slot:FindFirstChild("Backpack")
    slot = slot and slot:FindFirstChild("Hotbar")
    slot = slot and slot:FindFirstChild(tostring(n))
    if not slot then return false end
    if not firesignal then return false end
    firesignal(slot.MouseButton1Click)
    task.wait(0.2)
    return heldToolMatches(wantPickaxe)
end

local function equipWeaponTool()
    if equipHotbar(2, false) then return true end
    for _, t in ipairs(allTools()) do
        if not isPickaxeTool(t) and equipTool(t) then return true end
    end
    return false
end

local function equipPickaxeTool()
    if equipHotbar(1, true) then return true end
    for _, t in ipairs(allTools()) do
        if isPickaxeTool(t) then return equipTool(t) end
    end
    return false
end

local function ensureModeTool()
    local wantPickaxe = (CFG.mode ~= "mob")
    if heldToolMatches(wantPickaxe) then return getTool() end
    if wantPickaxe then
        equipPickaxeTool()
    else
        equipWeaponTool()
    end
    if heldToolMatches(wantPickaxe) then return getTool() end
    return nil
end

local function releaseHover()
    hoverCF = nil
    critFn = nil
    local h = getHumanoid()
    if h then h.PlatformStand = false end
end

local function startHover()
    local root = hrp()
    if root and not hoverCF then
        hoverCF = root.CFrame
        local h = getHumanoid()
        if h then h.PlatformStand = true end
    end
end

local function stepToward(goal, dt)
    local cur   = hoverCF.Position
    local delta = goal - cur
    local dist  = delta.Magnitude
    local step  = CFG.tweenSpeed * dt
    local rot   = hoverCF.Rotation
    if dist <= step then
        hoverCF = CFrame.new(goal) * rot
        return true
    end
    hoverCF = CFrame.new(cur + delta.Unit * step) * rot
    return false
end

hoverConn = RunService.Heartbeat:Connect(function(dt)
    local root = hrp()
    if hoverCF and root then
        if critFn then
            local ok, goal, look = pcall(critFn)
            if ok and goal and look then
                stepToward(goal, dt)
                local pos  = hoverCF.Position
                local flat = Vector3.new(look.X, pos.Y, look.Z)
                if (flat - pos).Magnitude > 0.05 then hoverCF = CFrame.lookAt(pos, flat) end
            end
        end
        root.CFrame = hoverCF
        if (hoverCF.Position - lastHoverPos).Magnitude > 0.2 then
            lastHoverPos = hoverCF.Position
            markProgress() -- ตัวละครกำลังบินอยู่ = ไม่ค้าง
        end
        root.AssemblyLinearVelocity = Vector3.new(0, 0, 0)
        root.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
    end
end)

charConn = lp.CharacterAdded:Connect(function() hoverCF = nil end)

local function moveTo(part)
    if not part then return false end
    startHover()
    if not hoverCF then return false end
    local goal = part.Position + Vector3.new(0, 4, 0)
    local dist = (goal - hoverCF.Position).Magnitude
    local deadline = os.clock() + math.max(10, dist / math.max(1, CFG.tweenSpeed) * 2 + 5)
    while alive and CFG.mining and hoverCF and not abortRock do
        if os.clock() > deadline then return false end
        local dt = RunService.Heartbeat:Wait()
        if not hoverCF then return false end
        if stepToward(goal, dt) then return true end
    end
    return false
end

------------------------------------------------------------
-- 5) หาหิน / find rocks
------------------------------------------------------------
local selectedAreas = {}
for _, n in ipairs(CFG.areas) do selectedAreas[n] = true end

local function indexListFolder()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    local menu = pg and pg:FindFirstChild("Menu")
    menu = menu and menu:FindFirstChild("Frame")
    menu = menu and menu:FindFirstChild("Frame")
    menu = menu and menu:FindFirstChild("Menus")
    menu = menu and menu:FindFirstChild("Index")
    menu = menu and menu:FindFirstChild("List")
    return menu
end

local function caveNameFromIndex(name)
    local prefix, cave = name:match("^([^:]+):(.+)$")
    if prefix ~= "Rocks" or not cave or cave == "" then return nil end
    cave = cave:gsub("%s*Grid%s*$", "")
    if cave == "" then return nil end
    return cave
end

local function indexCaves()
    local caves, seen = {}, {}
    local list = indexListFolder()
    if list then
        for _, child in ipairs(list:GetChildren()) do
            local cave = caveNameFromIndex(child.Name)
            if cave and not seen[cave] then seen[cave] = true; table.insert(caves, cave) end
        end
    end
    table.sort(caves)
    return caves
end

local function currentWorldAreas()
    local names, seen = {}, {}
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if rocksRoot then
        for _, area in ipairs(rocksRoot:GetChildren()) do
            if not seen[area.Name] then seen[area.Name] = true; table.insert(names, area.Name) end
        end
    end
    table.sort(names)
    return names
end

local function zoneNameList()
    local caves = indexCaves()
    if #caves > 0 then
        local present = currentWorldAreas()
        local presentSet = {}
        for _, n in ipairs(present) do presentSet[n] = true end
        local out = {}
        for _, c in ipairs(caves) do if presentSet[c] then table.insert(out, c) end end
        if #out > 0 then return out, true end
        return caves, true
    end
    return currentWorldAreas(), false
end

local function areaAllowed(name)
    return next(selectedAreas) == nil or selectedAreas[name] == true
end

local function zoneSummary()
    local n, only = 0, nil
    for k in pairs(selectedAreas) do n = n + 1; only = k end
    if n == 0 then return L("zoneAll") end
    if n == 1 then return only end
    return n .. " " .. L("zones")
end

local readRockHP

-- บันทึกการข้าม + HP ตอนนั้น / remember the skip and the rock HP at that moment
local function markSkip(obj, sec)
    skipped[obj] = os.clock() + sec
    skipHP[obj] = readRockHP and readRockHP(obj) or nil
end

-- หมดเวลาข้าม หรือ HP เปลี่ยนจากตอนที่ข้าม (หินรีเลือด / มีคนขุดต่อ) = ให้ลองใหม่
local function skipExpired(obj)
    local untilT = skipped[obj]
    if not untilT then return true end
    if untilT < os.clock() then
        skipped[obj] = nil
        skipHP[obj] = nil
        return true
    end
    local hp0, hp = skipHP[obj], (readRockHP and readRockHP(obj) or nil)
    if hp0 ~= nil and hp ~= nil and hp ~= hp0 then
        print(("[ForgeMS][SkipRock] hp-reset rock=%s hp %s -> %s"):format(tostring(obj.Name), tostring(hp0), tostring(hp)))
        skipped[obj] = nil
        skipHP[obj] = nil
        return true
    end
    return false
end

local function rockPart(r)
    if r:IsA("BasePart") then return r end
    return r:FindFirstChildWhichIsA("BasePart", true)
end

-- ===== แร่ในหิน / ore inside a rock =====
local selectedOres = {}
for _, n in ipairs(CFG.ores) do selectedOres[n] = true end

local function cleanOreName(n)
    return (tostring(n):gsub("^%s+", ""):gsub("%s+$", ""))
end
local selectedSkipRocks = {}
for _, n in ipairs(CFG.skipRocks) do selectedSkipRocks[n] = true end
local seenRockNames = {}
local function isSkipRockName(name) return selectedSkipRocks[name] == true end
local function skipSummary()
    local n, only = 0, nil
    for k in pairs(selectedSkipRocks) do n = n + 1; only = k end
    if n == 0 then return L("skipNone") end
    if n == 1 then return only end
    return n .. " " .. L("kinds")
end
local seenOres = {}
local oreRarity = {}

local function oreSummary()
    local n, only = 0, nil
    for k in pairs(selectedOres) do n = n + 1; only = k end
    if n == 0 then return L("oreAll") end
    if n == 1 then return only end
    return n .. " " .. L("kinds")
end

local IGNORE_ORE_NAMES = { Ore = true, Name = true, Value = true, Type = true, Rarity = true, Amount = true, Count = true,
    Plastic = true, Attachment = true, TrailElectricityBlur = true } -- 3 ตัวหลังเป็นของตกแต่งในหิน ไม่ใช่แร่
local IGNORE_ORE_ATTRS = { Type = true, Rarity = true }

local function readRockOres(rock)
    local names, any = {}, false
    local function add(n)
        if type(n) == "string" then
            local c = cleanOreName(n)
            if c ~= "" and not IGNORE_ORE_NAMES[c] then
                names[c] = true
                any = true
                seenOres[c] = true
            end
        end
    end

    local function recordRarity(oreName, rarity)
        if type(oreName) == "string" and oreName ~= "" and type(rarity) == "string" and rarity ~= "" then
            oreRarity[cleanOreName(oreName)] = rarity
        end
    end

    local function nodeRarity(o)
        for k, v in pairs(o:GetAttributes()) do
            if type(k) == "string" and k:lower() == "rarity" and type(v) == "string" and v ~= "" then return v end
        end
        if o:IsA("ValueBase") then
            local v = o.Value
            if type(v) == "string" and v ~= "" then return v end
        end
        if o.Name == "Rarity" and o:IsA("ValueBase") then
            local v = o.Value
            if type(v) == "string" and v ~= "" then return v end
            if type(v) == "number" then return tostring(v) end
        end
        return nil
    end

    local function addAttrs(o)
        for k, v in pairs(o:GetAttributes()) do
            if type(v) == "string" and not IGNORE_ORE_ATTRS[k] then add(v) end
        end
    end

    local function fromValue(o)
        if o:IsA("StringValue") then add(o.Value); return true end
        if o:IsA("ObjectValue") and o.Value then add(o.Value.Name); return true end
        if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.Text ~= "" then
            add(o.Text)
            return true
        end
        return false
    end

    -- 1) เช็ก Attribute บนตัวหินเองก่อน
    local rockOreAttr = rock:GetAttribute("Ore") or rock:GetAttribute("OreName")
    if type(rockOreAttr) == "string" then add(rockOreAttr) end

    -- 2) หา Instance ชื่อ "Ore" ทั้งหมดใต้หิน
    local oreObjs = {}
    for _, d in ipairs(rock:GetDescendants()) do
        if d.Name == "Ore" then table.insert(oreObjs, d) end
    end

    -- ชื่อแร่จริงอยู่ใน attribute "Ore" ของ Model ชื่อ "Ore" (หินก้อนนึงมีได้หลายอัน)
    -- ถ้าเจอ ใช้แค่นี้เลย ไม่ไปกวาดอย่างอื่นข้างใน (เคยได้ของมั่ว เช่น Plastic จาก @GfxOrigMaterial)
    for _, obj in ipairs(oreObjs) do add(obj:GetAttribute("Ore")) end
    if any then return names end

    local function walk(o, parentRarity)
        local hereRarity = parentRarity or nodeRarity(o)
        for _, c in ipairs(o:GetChildren()) do
            local cr = nodeRarity(c) or hereRarity
            addAttrs(c)
            if fromValue(c) then
                local oreNm = nil
                if c:IsA("StringValue") then oreNm = c.Value
                elseif c:IsA("ObjectValue") and c.Value then oreNm = c.Value.Name
                elseif c:IsA("TextLabel") or c:IsA("TextButton") then oreNm = c.Text end
                if oreNm and cr then recordRarity(oreNm, cr) end
            elseif c:IsA("ValueBase") then
                if cr and c.Name ~= "Rarity" and not IGNORE_ORE_NAMES[o.Name] then
                    recordRarity(o.Name, cr)
                end
            elseif not c:IsA("BasePart") and not c:IsA("JointInstance") and not IGNORE_ORE_NAMES[c.Name] then
                add(c.Name)
                if cr then recordRarity(c.Name, cr) end
            end
            walk(c, cr)
        end
    end

    for _, obj in ipairs(oreObjs) do
        addAttrs(obj)
        fromValue(obj)
        local rootRarity = nodeRarity(obj)
        if rootRarity then
            for _, c in ipairs(obj:GetChildren()) do
                if not c:IsA("BasePart") and not c:IsA("JointInstance") and not IGNORE_ORE_NAMES[c.Name] and not c:IsA("ValueBase") then
                    recordRarity(c.Name, rootRarity)
                end
                if c:IsA("StringValue") then recordRarity(c.Value, rootRarity) end
                if c:IsA("ObjectValue") and c.Value then recordRarity(c.Value.Name, rootRarity) end
            end
        end
        walk(obj)
    end

    if not any then return nil end
    return names
end

-- ดักจับ Ore และหินที่โผล่ใน workspace (ทั้งที่เราขุดและคนอื่นขุด) เก็บเข้า seenOres / seenRockNames อัตโนมัติ
oreWatchConn = workspace.DescendantAdded:Connect(function(d)
    if not alive then return end
    local rocksRoot = workspace:FindFirstChild("Rocks")
    local cometRoot = workspace:FindFirstChild("CometRocks")
    local inRocks = rocksRoot and d:IsDescendantOf(rocksRoot)
    local inComet = cometRoot and d:IsDescendantOf(cometRoot)
    if not inRocks and not inComet then return end

    if d.Name == "Ore" then
        task.delay(0.05, function()
            if alive and d.Parent then
                readRockOres(d.Parent)
            end
        end)
    elseif (d:IsA("Model") or d:IsA("BasePart")) and d.Parent and d.Parent.Parent == rocksRoot then
        if d.Name ~= "" then seenRockNames[d.Name] = true end
    elseif (d:IsA("Model") or d:IsA("BasePart")) and inComet then
        if d.Name ~= "" then seenRockNames[d.Name] = true end
    end
end)

local function oreDecision(rock)
    local ores = readRockOres(rock)
    local list, text = {}, ""
    if ores then
        for n in pairs(ores) do
            local c = cleanOreName(n)
            table.insert(list, c)
        end
        table.sort(list)
        text = table.concat(list, ", ")
    end
    -- ลิสต์หิน = หินที่ต้องเช็คแร่ / ก้อนที่ไม่ได้ติ๊กขุดปกติ (ไม่ติ๊กเลย = เช็คแร่ทุกก้อน)
    if next(selectedSkipRocks) ~= nil and not isSkipRockName(rock.Name) then return "keep", text end
    if not ores then return "unknown", "" end
    if next(selectedOres) == nil then return "keep", text end
    for _, n in ipairs(list) do if selectedOres[n] then return "keep", text end end
    print(("[ForgeMS][SkipRock] ore-skip rock=%s ores=%s"):format(tostring(rock.Name), text))
    return "skip", text
end

-- ===== จุดคริของหิน / the rock's critical spot =====
local function readCritPos(rock)
    local obj = rock:FindFirstChild("RockCritical")
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj.Position end
    if obj:IsA("Attachment") then return obj.WorldPosition end
    if obj:IsA("Model") then
        local ok, piv = pcall(function() return obj:GetPivot() end)
        if ok and piv then return piv.Position end
        return nil
    end
    local part = obj:FindFirstChildWhichIsA("BasePart", true)
    if part then return part.Position end
    local att = obj:FindFirstChildWhichIsA("Attachment", true)
    if att then return att.WorldPosition end
    return nil
end

local function critStandPoint(rock, cpos)
    local center
    if rock:IsA("Model") then center = rock:GetPivot().Position
    elseif rock:IsA("BasePart") then center = rock.Position end
    local out = Vector3.new(0, 0, 0)
    if center then out = Vector3.new(cpos.X - center.X, 0, cpos.Z - center.Z) end
    if out.Magnitude < 0.5 then
        out = Vector3.new(0, 0, 1)
    end
    if out.Magnitude < 0.01 then out = Vector3.new(0, 0, 1) end
    return Vector3.new(cpos.X, cpos.Y + CFG.critHeight, cpos.Z) + out.Unit * CFG.critDistance
end

local ISLAND_INDEX_SECTIONS = {
    Island1 = { "Iron Valley" },
    Island2 = { "Forgotten Kingdom", "Goblin Cave" },
    Island3 = { "Frostspire Expanse", "The Peak", "Raven Cave" },
}

-- อ่านรายชื่อจาก Grid ในหน้า Index (prefix = "Ores:" หรือ "Rocks:")
-- เลือกเฉพาะ Grid ของเกาะที่อยู่ใน workspace.Rocks ตอนนี้ ถ้าเทียบชื่อไม่เจอสักอัน จะอ่านทุก Grid แทน
-- (เดิมถ้าชื่อโซนไม่ตรงตารางด้านบน ลิสต์จะว่างเปล่า)
local function loadWorldIndexItems(prefix, targetSet)
    local list = indexListFolder()
    if not list then return end
    local sections = {}
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if rocksRoot then
        for _, area in ipairs(rocksRoot:GetChildren()) do
            local island = area.Name:match("^(Island%d+)")
            if island and ISLAND_INDEX_SECTIONS[island] then
                for _, s in ipairs(ISLAND_INDEX_SECTIONS[island]) do sections[s] = true end
            end
        end
    end
    local allGrids, wantedGrids = {}, {}
    for _, g in ipairs(list:GetChildren()) do
        local gname = g.Name
        if gname:sub(1, #prefix) == prefix and gname:match("Grid%s*$") then
            table.insert(allGrids, g)
            local sec = gname:sub(#prefix + 1):gsub("%s*Grid%s*$", "")
            if sections[sec] then table.insert(wantedGrids, g) end
        end
    end
    for _, grid in ipairs((#wantedGrids > 0) and wantedGrids or allGrids) do
        for _, b in ipairs(grid:GetChildren()) do
            if b:IsA("TextButton") then
                local c = cleanOreName(b.Name)
                if c ~= "" then targetSet[c] = true end
            end
        end
    end
end

-- โหลดหน้า Index เองโดยไม่ต้องเปิดดู: รอเมนูสร้างเสร็จ -> กดแท็บ Ores / Rocks ให้ -> อ่านรายชื่อ
-- เรียกซ้ำได้ (มี cooldown 15 วิ) ตอนเริ่มสคริปต์ / กดเริ่มขุด / เปิดหรือรีเฟรชลิสต์แร่และหิน
-- ต้องมี firesignal หรือ getconnections ใน executor ถึงจะกดแท็บให้ได้ ถ้าไม่มีจะอ่านได้แค่ที่เกมโหลดไว้แล้ว
local indexLoading, lastIndexLoad = false, -math.huge
local function autoLoadIndex()
    if indexLoading or os.clock() - lastIndexLoad < 15 then return end
    indexLoading = true
    lastIndexLoad = os.clock()
    task.spawn(function()
        local list
        for _ = 1, 40 do -- รอเมนูสร้างเสร็จสูงสุด ~20 วิ
            list = indexListFolder()
            if list or not alive then break end
            task.wait(0.5)
        end
        if list and alive then
            local function sync()
                loadWorldIndexItems("Ores:", seenOres)
                loadWorldIndexItems("Rocks:", seenRockNames)
            end
            sync()

            local tabs = list.Parent and list.Parent:FindFirstChild("Tabs")
            local function press(btn)
                if not (btn and btn:IsA("GuiButton")) then return end
                if firesignal then
                    pcall(firesignal, btn.MouseButton1Click)
                elseif getconnections then
                    pcall(function()
                        for _, c in ipairs(getconnections(btn.MouseButton1Click)) do c:Fire() end
                    end)
                end
                task.wait(0.4) -- ให้ Grid สร้างเสร็จก่อนอ่าน
                sync()
            end
            press(tabs and tabs:FindFirstChild("Ores") and tabs.Ores:FindFirstChild("Ores"))
            press(tabs and tabs:FindFirstChild("Rocks") and tabs.Rocks:FindFirstChild("Rocks"))

            if not indexWatchConn then
                indexWatchConn = list.ChildAdded:Connect(function(c)
                    if not alive then return end
                    if c.Name:match("^Ores:.*Grid$") or c.Name:match("^Rocks:.*Grid$") then
                        task.delay(0.1, function()
                            if alive then sync() end
                        end)
                    end
                end)
            end
        end
        indexLoading = false
    end)
end
autoLoadIndex()

local function collectRockNames()
    autoLoadIndex()
    local function add(n) if type(n) == "string" and n ~= "" then seenRockNames[n] = true end end
    loadWorldIndexItems("Rocks:", seenRockNames)
    for _, r in ipairs(rockCache) do add(r.Name) end
    local cometRoot = workspace:FindFirstChild("CometRocks")
    if cometRoot then
        for _, d in ipairs(cometRoot:GetDescendants()) do
            if d:IsA("Model") or d:IsA("BasePart") then add(d.Name) end
        end
    end
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if rocksRoot then
        for _, area in ipairs(rocksRoot:GetChildren()) do
            for _, spawnLoc in ipairs(area:GetChildren()) do
                for _, rock in ipairs(spawnLoc:GetChildren()) do add(rock.Name) end
            end
        end
    end
end

local function scanRocks()
    if os.clock() - lastScan < CFG.scanInterval then return end
    lastScan = os.clock()
    rockCache = {}
    local cometRoot = workspace:FindFirstChild("CometRocks")
    if cometRoot then
        local function addCometDescendants(node)
            for _, c in ipairs(node:GetChildren()) do
                if c:IsA("Model") or c:IsA("BasePart") then
                    table.insert(rockCache, c)
                end
                addCometDescendants(c)
            end
        end
        addCometDescendants(cometRoot)
    end
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if not rocksRoot then return end
    for _, area in ipairs(rocksRoot:GetChildren()) do
        if areaAllowed(area.Name) then
            for _, spawnLoc in ipairs(area:GetChildren()) do
                for _, rock in ipairs(spawnLoc:GetChildren()) do
                    if rock:IsA("Model") or rock:IsA("BasePart") then
                        table.insert(rockCache, rock)
                    end
                end
            end
        end
    end
end

local function collectOres()
    autoLoadIndex()
    loadWorldIndexItems("Ores:", seenOres)
    lastScan = 0 -- บังคับสแกนใหม่ทันทีเมื่อเปิด/รีเฟรชรายการแร่
    scanRocks()
    for _, rock in ipairs(rockCache) do readRockOres(rock) end
end

local function findRock()
    local root = hrp()
    if not root then return nil end
    local best, bestDist = nil, math.huge
    for _, r in ipairs(rockCache) do
        seenRockNames[r.Name] = true
        if r:IsDescendantOf(workspace) and skipExpired(r) then
            local hp = readRockHP and readRockHP(r)
            if hp ~= nil and hp <= 0 then
                markSkip(r, 30)
            else
                local p = rockPart(r)
                if p then
                    local d = (p.Position - root.Position).Magnitude
                    -- หินที่แร่โผล่แล้วและมีแร่ที่เลือก ให้ไปก่อนก้อนอื่น ถึงจะอยู่ไกลกว่า
                    if next(selectedOres) ~= nil then
                        for n in pairs(readRockOres(r) or {}) do
                            if selectedOres[n] then d = d - 1000000; break end
                        end
                    end
                    if d < bestDist then
                        best, bestDist = r, d
                    end
                end
            end
        end
    end
    return best
end

------------------------------------------------------------
-- 5b) มอนสเตอร์ใน workspace.Living
------------------------------------------------------------
local selectedMobs = {}
for _, n in ipairs(CFG.monsters) do selectedMobs[n] = true end

-- ตัดเลขท้ายชื่อ (และช่องว่าง/_/- ที่ติดเลข) ให้ a1 a2 a3 a4 กลายเป็น "a" ตัวเดียว
-- ถ้าตัดแล้วว่าง (ชื่อเป็นเลขล้วน) ใช้ชื่อเดิม
local function mobBaseName(name)
    local base = name:gsub("[%s_%-]*%d+$", "")
    if base == "" then return name end
    return base
end

-- โซนของโหมดตีมอน: ใช้ชื่อโซนเดียวกับโหมดขุด (ชื่อลูกของ workspace.Rocks)
-- เกมไม่ได้บอกว่ามอนอยู่โซนไหน เลยเช็คจากระยะถึงหินของโซนที่เลือก (CFG.mobZoneRange)
local selectedMobAreas = {}
local mobZonePts, mobZonePtsAt = {}, -math.huge
local function mobZonePoints()
    if os.clock() - mobZonePtsAt < 10 then return mobZonePts end -- แคช 10 วิ ไม่ต้องไล่หินทุกรอบสแกน
    mobZonePtsAt = os.clock()
    mobZonePts = {}
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if rocksRoot then
        for _, area in ipairs(rocksRoot:GetChildren()) do
            if selectedMobAreas[area.Name] then
                for _, spawnLoc in ipairs(area:GetChildren()) do
                    for _, rock in ipairs(spawnLoc:GetChildren()) do
                        local p = rockPart(rock)
                        if p then table.insert(mobZonePts, p.Position) end
                    end
                end
            end
        end
    end
    return mobZonePts
end

local function inMobZone(part)
    if next(selectedMobAreas) == nil then return true end -- ไม่เลือกโซน = ทุกโซน
    local pos = part.Position
    for _, p in ipairs(mobZonePoints()) do
        if (p - pos).Magnitude <= CFG.mobZoneRange then return true end
    end
    return false
end

local function mobZoneSummary()
    local n, only = 0, nil
    for k in pairs(selectedMobAreas) do n = n + 1; only = k end
    if n == 0 then return L("zoneAll") end
    if n == 1 then return only end
    return n .. " " .. L("zones")
end

local function mobAllowed(name)
    return next(selectedMobs) == nil or selectedMobs[name] == true
end

local function mobSummary()
    local n, only = 0, nil
    for k in pairs(selectedMobs) do n = n + 1; only = k end
    if n == 0 then return L("mobAll") end
    if n == 1 then return only end
    return n .. " " .. L("kinds")
end

local function monsterPart(m)
    if m:IsA("BasePart") then return m end
    local hrpPart = m:FindFirstChild("HumanoidRootPart")
    if hrpPart and hrpPart:IsA("BasePart") then return hrpPart end
    if m:IsA("Model") and m.PrimaryPart then return m.PrimaryPart end
    return m:FindFirstChildWhichIsA("BasePart", true)
end

local function monsterAlive(m)
    if not m:IsDescendantOf(workspace) then return false end
    local hum = m:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    return monsterPart(m) ~= nil
end

local function playerNameSet()
    local s = {}
    for _, p in ipairs(Players:GetPlayers()) do s[p.Name] = true end
    return s
end

local function isMonster(m, playerNames)
    return (m:IsA("Model") or m:IsA("BasePart"))
        and m.Name ~= "DPS Dummy"
        and not (playerNames and playerNames[m.Name])
        and Players:GetPlayerFromCharacter(m) == nil
        and monsterAlive(m)
end

local function groupMonsters()
    local groups = {}
    local living = workspace:FindFirstChild("Living")
    if not living then return groups end
    local playerNames = playerNameSet()
    for _, m in ipairs(living:GetChildren()) do
        if isMonster(m, playerNames) then
            local key = mobBaseName(m.Name) -- a1 a2 a3 -> a
            local g = groups[key]
            if not g then g = {}; groups[key] = g end
            table.insert(g, m)
        end
    end
    return groups
end

local mobCache, lastMobScan = {}, 0
local function scanMonsters()
    if os.clock() - lastMobScan < CFG.monsterScanInterval then return end
    lastMobScan = os.clock()
    mobCache = groupMonsters()
end

local function findMonster()
    local root = hrp()
    if not root then return nil end
    local best, bestDist = nil, math.huge
    for name, list in pairs(mobCache) do
        if mobAllowed(name) then
            for _, m in ipairs(list) do
                if monsterAlive(m) and (skipped[m] or 0) < os.clock() then
                    local part = monsterPart(m)
                    if part and inMobZone(part) then
                        local d = (part.Position - root.Position).Magnitude
                        if d < bestDist then best, bestDist = m, d end
                    end
                end
            end
        end
    end
    return best
end

local function findNearbyMonster()
    if not CFG.monsterInterrupt then return nil end
    local root = hrp()
    if not root then return nil end
    local living = workspace:FindFirstChild("Living")
    if not living then return nil end
    local playerNames = playerNameSet()
    local best, bestDist = nil, CFG.monsterRange
    for _, m in ipairs(living:GetChildren()) do
        if isMonster(m, playerNames) and (skipped[m] or 0) < os.clock() then
            local part = monsterPart(m)
            if part then
                local d = (part.Position - root.Position).Magnitude
                if d < bestDist then best, bestDist = m, d end
            end
        end
    end
    return best
end

local function attackMonster(m)
    setStatus(L("attacking") .. m.Name)
    startHover()
    if not hoverCF then return end
    local hitting = true
    task.spawn(function()
        local remote = getRemote("ToolService", "ToolActivated")
        while hitting and alive and CFG.mining do
            if remote then pcall(function() remote:InvokeServer(CFG.weaponArg) end) end
            task.wait(CFG.hitDelay)
        end
    end)
    local t0 = os.clock()
    while alive and CFG.mining and hoverCF and monsterAlive(m)
        and os.clock() - t0 < CFG.monsterTimeout do
        local dt = RunService.Heartbeat:Wait()
        markProgress() -- กำลังสู้กับมอน ไม่ใช่ค้าง (มี monsterTimeout คุมเวลาอยู่แล้ว)
        local part = monsterPart(m)
        if not part or not hoverCF then break end
        local back = part.Position - part.CFrame.LookVector * CFG.monsterBack
        stepToward(back + Vector3.new(0, CFG.monsterHeight, 0), dt)
        local pos = hoverCF.Position
        local flat = Vector3.new(part.Position.X, pos.Y, part.Position.Z)
        if (flat - pos).Magnitude > 0.05 then hoverCF = CFrame.lookAt(pos, flat) end
    end
    hitting = false
    if monsterAlive(m) then skipped[m] = os.clock() + 30 end
end

------------------------------------------------------------
-- 6) ตี + ขาย / hit + sell
------------------------------------------------------------
-- เรียก remote แบบมีเวลาหมด: ถ้าเซิร์ฟเวอร์ไม่ตอบ ลูปหลักจะไม่ค้างตลอดไป (เดิม InvokeServer รอไม่จำกัด)
-- คืนค่า ok, ผลลัพธ์ (ถ้าหมดเวลาได้ false, "timeout")
local function invokeWithTimeout(remote, timeout, ...)
    local args = table.pack(...)
    local done, ok, res = false, false, nil
    task.spawn(function()
        ok, res = pcall(function() return remote:InvokeServer(table.unpack(args, 1, args.n)) end)
        done = true
    end)
    local t0 = os.clock()
    while not done and alive and os.clock() - t0 < timeout do
        RunService.Heartbeat:Wait()
    end
    if not done then return false, "timeout" end
    return ok, res
end

local function doHit()
    local remote = getRemote("ToolService", "ToolActivated")
    if not remote then return end
    invokeWithTimeout(remote, CFG.hitTimeout, CFG.mineArg)
end

function readRockHP(rock)
    local obj = rock:FindFirstChild("infoFrame")
    obj = obj and obj:FindFirstChild("Frame")
    obj = obj and obj:FindFirstChild("rockHP")
    if not obj then return nil end
    if obj:IsA("ValueBase") then
        return tonumber(obj.Value)
    end
    local ok, text = pcall(function() return obj.Text end)
    if not ok or type(text) ~= "string" then return nil end
    local cleaned = (text:gsub(",", ""))
    return tonumber(cleaned:match("%d+%.?%d*"))
end

local function mineRock(rock, tool)
    setStatus(L("mining") .. rock.Name)
    abortRock = false
    markProgress()

    local hp0 = readRockHP(rock)
    if hp0 and hp0 <= 0 then
        markSkip(rock, 30)
        return true
    end
    if hp0 and CFG.skipHPAbove > 0 and hp0 > CFG.skipHPAbove then
        markSkip(rock, 60)
        return false
    end

    local function skipForSeconds(sec, reason, txt)
        print(("[ForgeMS][SkipRock] skip-for %ds rock=%s reason=%s ores=%s"):format(sec, tostring(rock.Name), reason, tostring(txt or "")))
        markSkip(rock, sec)
    end
    local decision: string, oreText = oreDecision(rock)
    if decision == "skip" then
        skipForSeconds(CFG.oreSkipSeconds, "decision", oreText)
        return false
    end

    -- ไว้เช็คว่ากำลังจะบินไปหินอะไร และลิสต์ข้ามตอนนี้มีอะไร
    local skipNames = {}
    for name in pairs(selectedSkipRocks) do table.insert(skipNames, ("%q"):format(name)) end
    print(("[ForgeMS][Target] rock=%q skiplist=%s"):format(rock.Name, table.concat(skipNames, ", ")))

    local useCrit, arrived = false, false
    local arriveDeadline = os.clock() + 30
    local function enableCrit()
        useCrit, arrived = true, false
        startHover()
        -- เวลารอบินไปถึงจุดคริ คิดจากระยะจริง / ความเร็วบิน (เดิมตายตัว 30 วิ)
        local rp = rockPart(rock)
        local dist = (rp and hoverCF) and (rp.Position - hoverCF.Position).Magnitude or 0
        arriveDeadline = os.clock() + math.max(10, dist / math.max(1, CFG.tweenSpeed) * 2 + 5)
        critFn = function()
            local cpos = readCritPos(rock)
            if not cpos then return nil end
            return critStandPoint(rock, cpos), cpos
        end
    end
    if CFG.hitCrit and readCritPos(rock) then
        enableCrit()
    else
        moveTo(rockPart(rock))
    end

    local t0 = os.clock()
    local skipFor = 30
    local bestHP, lastDrop = nil, os.clock()
    local finished = false
    local lastMobCheck = 0
    local lastToolCheck = 0

    while alive and CFG.mining and rock:IsDescendantOf(workspace) and not abortRock
        and ((useCrit and not arrived) or os.clock() - t0 < CFG.rockTimeout) do

        -- ตายแล้วเกิดใหม่: hoverCF ถูกเคลียร์ไว้ (CharacterAdded) ต้องเริ่มลอยใหม่
        -- ไม่งั้นตัวละครยืนรออยู่ที่จุดเกิดจนหมดเวลา (สาเหตุยืนนิ่งค้างที่น่าจะเจอบ่อยสุด)
        if not hoverCF then
            if not hrp() then
                RunService.Heartbeat:Wait() -- ตัวละครยังโหลดไม่เสร็จ
                continue
            end
            if CFG.hitCrit and readCritPos(rock) then
                enableCrit()
            else
                useCrit, critFn = false, nil
                moveTo(rockPart(rock))
            end
            t0, lastDrop = os.clock(), os.clock()
            RunService.Heartbeat:Wait()
            continue
        end

        -- ไม่ได้ถือพิกแอกซ์ (เช่นเพิ่งเกิดใหม่ หรือหลังสู้มอน) ให้หยิบใหม่ เช็คทุก 1 วิ
        if os.clock() - lastToolCheck >= 1 then
            lastToolCheck = os.clock()
            local hum = getHumanoid()
            if hum and hum.Health > 0 and not heldToolMatches(true) then equipPickaxeTool() end
        end

        if os.clock() - lastMobCheck >= 0.5 then
            lastMobCheck = os.clock()
            local mob = findNearbyMonster()
            if mob then
                if equipWeaponTool() then
                    critFn = nil
                    attackMonster(mob)
                    equipPickaxeTool()
                    if rock:IsDescendantOf(workspace) then
                        if useCrit then
                            enableCrit()
                        else
                            moveTo(rockPart(rock))
                        end
                    end
                    t0, lastDrop = os.clock(), os.clock()
                else
                    skipped[mob] = os.clock() + 30
                end
            end
        end

        if CFG.hitCrit and not useCrit and readCritPos(rock) then enableCrit() end

        local ready = true
        if useCrit and not arrived then
            local goal = critFn and critFn()
            if goal and hoverCF and (hoverCF.Position - goal).Magnitude < 2 then
                arrived = true
                t0, lastDrop = os.clock(), os.clock()
            elseif not goal then
                -- จุดคริหาย (หินแตก/เปลี่ยนสภาพ) บินหาจุดนั้นไม่ได้ เปลี่ยนไปบินหาตัวหินแทน ไม่ยืนรอ 30 วิ
                useCrit, critFn = false, nil
                moveTo(rockPart(rock))
                t0, lastDrop = os.clock(), os.clock()
            elseif os.clock() > arriveDeadline then
                arrived = true
                t0, lastDrop = os.clock(), os.clock()
            else
                ready = false
            end
        end

        if not ready then
            RunService.Heartbeat:Wait()
        else
            if decision == "unknown" then
                decision, oreText = oreDecision(rock)
                if (decision :: string) == "skip" then
                    skipForSeconds(CFG.oreSkipSeconds, "recheck", oreText)
                    skipFor = CFG.oreSkipSeconds
                    break
                end
            end

            local hp = readRockHP(rock)
            -- เคยอ่านเลือดได้แล้วป้ายเลือดหายไป = หินแตกแล้ว ไม่ต้องรอ model หาย
            if (hp and hp <= 0) or (hp == nil and bestHP ~= nil) then
                finished = true
                break
            end
            local line = L("mining") .. rock.Name
            if oreText ~= "" then line = line .. " | " .. oreText end
            if useCrit then line = line .. " | crit" end
            if hp then
                line = line .. " | HP " .. tostring(hp)
                if bestHP == nil or hp < bestHP then
                    bestHP, lastDrop = hp, os.clock()
                    markProgress() -- เลือดหินลด = ตีโดน
                elseif os.clock() - lastDrop > CFG.stuckSeconds then
                    break
                end
            else
                markProgress() -- อ่านเลือดไม่ได้ ตัดสินไม่ได้ว่าติดไหม ให้ rockTimeout คุมเวลาแทน
            end
            setStatus(line)

            doHit()
            task.wait(CFG.hitDelay)
        end
    end
    critFn = nil
    -- ไว้หาว่าเสียเวลาตรงไหน: ออกจากหินหลังเลือดลดครั้งสุดท้ายกี่วิ
    print(("[ForgeMS][Timing] rock=%s wait=%.1fs hp=%s"):format(rock.Name, os.clock() - lastDrop, tostring(readRockHP(rock))))

    if finished then
        markSkip(rock, 30)
        return true
    end

    local gone = not rock:IsDescendantOf(workspace)
    if not gone then skipForSeconds(skipFor, "loop-end", oreText) end
    return gone
end

local selectedSellRarities = {}
for _, n in ipairs(CFG.sellRarities) do selectedSellRarities[n] = true end
local seenSellRarities = {}
local sellItemCache = {}
local lastSellOres = 0

local function stashSellPick()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    local stash = pg and pg:FindFirstChild("Menu")
    stash = stash and stash:FindFirstChild("Frame")
    stash = stash and stash:FindFirstChild("Frame")
    stash = stash and stash:FindFirstChild("Menus")
    stash = stash and stash:FindFirstChild("Stash")
    stash = stash and stash:FindFirstChild("SellPick")
    return stash
end

local function collectSellItems()
    sellItemCache = {}
    for _, r in pairs(oreRarity) do seenSellRarities[r] = true end
    local pick = stashSellPick()
    if not pick then return sellItemCache end
    local function isFav(o)
        local cur = o
        while cur and cur ~= pick do
            for k, v in pairs(cur:GetAttributes()) do
                local lk = k:lower()
                if lk:find("fav") and v ~= false and v ~= nil and v ~= "" then return true end
            end
            for _, name in ipairs({ "Fav", "Favorite", "Favourited", "Favorited" }) do
                local c = cur:FindFirstChild(name)
                if c and c:IsA("ValueBase") and c.Value == true then return true end
            end
            if cur:IsA("GuiButton") then
                for _, d in ipairs(cur:GetDescendants()) do
                    if d.Name:lower():find("fav") then return true end
                end
            end
            cur = cur.Parent
        end
        return false
    end
    -- คืนค่า (จำนวน, อ่านได้จริงไหม) ถ้าอ่านไม่ได้คืน (1, false) ระบบ keep จะไม่ขายตัวนั้นเพื่อกันขายเกิน
    local function countOf(o)
        for _, k in ipairs({ "Amount", "Count", "Quantity", "Qty", "Stack", "Num" }) do
            local v = tonumber(o:GetAttribute(k))
            if v and v >= 1 then return math.floor(v), true end
        end
        for _, c in ipairs(o:GetChildren()) do
            if c:IsA("ValueBase") then local v = tonumber(c.Value); if v and v >= 1 then return math.floor(v), true end end
        end
        -- สำรอง: ป้ายข้อความบนปุ่มที่เขียนแบบ x12 หรือ 12x เท่านั้น (ไม่เอาเลขลอยๆ กันอ่านผิดเป็นราคา)
        for _, d in ipairs(o:GetDescendants()) do
            if d:IsA("TextLabel") then
                local v = tonumber(d.Text:match("^%s*[xX]%s*(%d+)%s*$") or d.Text:match("^%s*(%d+)%s*[xX]%s*$"))
                if v and v >= 1 then return math.floor(v), true end
            end
        end
        return 1, false
    end
    local function scan(o, depth)
        if depth > 8 then return end
        if o:IsA("GuiButton") then
            local attrs = o:GetAttributes()
            local oreName = attrs.Name or attrs.OreName or attrs.Ore or o.Name
            local name = oreName and cleanOreName(oreName)
            if name and name ~= "" and oreRarity[name] then
                local rarity = oreRarity[name]
                seenSellRarities[rarity] = true
                local cnt, counted = countOf(o)
                table.insert(sellItemCache, {
                    name = name, rarity = rarity, fav = isFav(o), count = cnt, counted = counted,
                })
                return
            end
        end
        for _, c in ipairs(o:GetChildren()) do scan(c, depth + 1) end
    end
    scan(pick, 0)
    return sellItemCache
end

local function raritySummary()
    local n, only = 0, nil
    for k in pairs(selectedSellRarities) do n = n + 1; only = k end
    if n == 0 then return L("rarityNone") end
    if n == 1 then return only end
    return n .. " " .. L("kinds")
end

local function trySellOres()
    if not CFG.autoSell then return end
    if next(selectedSellRarities) == nil then return end
    if os.clock() - lastSellOres < CFG.sellInterval then return end
    lastSellOres = os.clock()
    local items = collectSellItems()
    local sellMap, total = {}, 0
    local detail = {}
    local keep = math.max(0, math.floor(tonumber(CFG.keepOre) or 0))
    -- 1) รวมจำนวนต่อชนิดแร่ (เฉพาะ rarity ที่เลือก และไม่ติด Fav; ตัวที่ติด Fav ไม่นับเข้ากับ keep)
    local perOre, order = {}, {}
    for _, it in ipairs(items) do
        if it.rarity and selectedSellRarities[it.rarity] and not it.fav then
            local e = perOre[it.name]
            if not e then
                e = { name = it.name, rarity = it.rarity, count = 0, counted = true }
                perOre[it.name] = e
                table.insert(order, e)
            end
            e.count = e.count + math.max(1, math.floor(tonumber(it.count) or 1))
            if not it.counted then e.counted = false end
        end
    end
    -- 2) ขายเฉพาะส่วนที่เกิน keep (keep = 0 ขายหมดเหมือนเดิม)
    for _, e in ipairs(order) do
        local n = e.count
        if keep > 0 then
            if e.counted then
                n = e.count - keep
            else
                n = 0 -- อ่านจำนวนจริงไม่ได้ ไม่กล้าขาย เดี๋ยวขายเกินที่ตั้งเก็บไว้
                print(("[ForgeMS][SellKeep] cannot read count of %s -> not selling it"):format(tostring(e.name)))
            end
        end
        if n > 0 then
            sellMap[e.name] = n
            total = total + n
            table.insert(detail, { name = e.name, rarity = e.rarity, fav = false, count = n })
        end
    end
    if total == 0 then setStatus(L("noSellItems")); return end
    local okRemote, remote = pcall(getRemote, "InventoryService", "SellAnywhere")
    if not okRemote or not remote then
        print("[ForgeMS][SellAbort] SellAnywhere remote not found")
        setStatus(L("sellUiMissing")); return
    end
    setStatus(L("selling"))
    for idx, d in ipairs(detail) do
        print(("[ForgeMS][SellAnywhere] #%d name=%s rarity=%s fav=%s count=%d"):format(idx, tostring(d.name), tostring(d.rarity), tostring(d.fav), d.count))
    end
    local ok, err = invokeWithTimeout(remote, CFG.sellTimeout, sellMap)
    if not ok then
        print("[ForgeMS][SellAbort] SellAnywhere failed: " .. tostring(err))
        setStatus(L("noSellItems"))
        return
    end
    print("[ForgeMS][SellAnywhere] result=" .. tostring(err))
    print(("[ForgeMS][SellAnywhere] sold %d items"):format(total))
    setStatus(L("sold"))
end

------------------------------------------------------------
-- 7) ลูปหลัก / main loop
------------------------------------------------------------
local refreshUI
local watchdogId = 0

local function startMining()
    if CFG.mining then return end
    CFG.mining = true
    refreshUI()
    markProgress()
    abortRock = false
    autoLoadIndex() -- โหลดรายชื่อแร่/หินจาก Index ให้เอง (มี cooldown)
    -- watchdog: ไม่ขยับ/ตีไม่โดนนานเกิน CFG.watchdogSeconds ในโหมดขุดหิน = สั่งเลิกหินก้อนนี้ (กันยืนนิ่งค้าง)
    watchdogId = watchdogId + 1
    local myId = watchdogId
    task.spawn(function()
        while alive and CFG.mining and myId == watchdogId do
            task.wait(1)
            if CFG.mining and CFG.mode ~= "mob" and os.clock() - lastProgress > CFG.watchdogSeconds then
                print(("[ForgeMS][Watchdog] no progress %.0fs -> abort current rock"):format(os.clock() - lastProgress))
                setStatus(L("unstuck"))
                abortRock = true
                critFn = nil
                markProgress()
            end
        end
    end)
    task.spawn(function()
        while alive and CFG.mining do
          local ok, err = pcall(function()
            local tool = ensureModeTool()
            if not tool then
                setStatus(L(CFG.mode == "mob" and "noWeapon" or "noTool"))
                markProgress() -- ไม่มีของในมือ = รอผู้ใช้ ไม่ใช่ค้าง
                task.wait(1)
            elseif CFG.mode == "mob" then
                scanMonsters()
                local mob = findMonster()
                if not mob then
                    setStatus(L("noMob"))
                    markProgress()
                    lastMobScan = 0
                    task.wait(1)
                else
                    attackMonster(mob)
                end
            else
                scanRocks()
                local rock = findRock()
                if not rock then
                    -- แยกให้เห็นว่ายืนรอเพราะไม่มีหินเลย หรือเพราะหินที่เหลือถูกข้ามอยู่
                    local anySkipped = false
                    for _, t in pairs(skipped) do
                        if t > os.clock() then anySkipped = true; break end
                    end
                    setStatus(L(anySkipped and "noRockSkipped" or "noRock"))
                    markProgress() -- รอหินรีเกิดคือรอปกติ ไม่ใช่ค้าง
                    lastScan = 0
                    task.wait(0.3) -- เดิม 2 วิ: สแกนใหม่ให้ไวจะได้ไม่ยืนค้าง
                else
                    local done = mineRock(rock, tool)
                    trySellOres()
                    if done then lastScan = 0 end
                end
            end
          end)
          if not ok then
            print("[ForgeMS] loop error recovered: " .. tostring(err))
            critFn = nil
            task.wait(1)
          end
        end
        if alive then setStatus(L("idle")) end
    end)
end

local function stopMining()
    CFG.mining = false
    releaseHover()
    if refreshUI then refreshUI() end
end

------------------------------------------------------------
-- 8) เมนู / menu
------------------------------------------------------------
local function makeButton(parent, text, x, y, w, onClick)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, 28)
    b.Position = UDim2.fromOffset(x, y)
    b.BackgroundColor3 = Color3.fromRGB(38, 39, 48)
    b.TextColor3 = Color3.fromRGB(240, 241, 245)
    b.TextSize = 14
    b.Font = Enum.Font.SourceSansBold
    b.BorderSizePixel = 0
    b.Text = text
    b.Parent = parent
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = b
    local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(62, 63, 76); st.Thickness = 1; st.Parent = b
    b.MouseButton1Click:Connect(onClick)
    return b
end

local function makeLabel(parent, x, y, w, h)
    local l = Instance.new("TextLabel")
    l.Size = UDim2.fromOffset(w, h)
    l.Position = UDim2.fromOffset(x, y)
    l.BackgroundTransparency = 1
    l.TextColor3 = Color3.fromRGB(235, 235, 235)
    l.TextSize = 13
    l.Font = Enum.Font.SourceSans
    l.TextWrapped = true
    l.Parent = parent
    return l
end

local function makeSearchBox(panel, kind, onChange)
    local b = Instance.new("TextBox")
    b.Name = "SearchBox"
    b.Size = UDim2.new(1, -8, 0, 26)
    b.BackgroundColor3 = Color3.fromRGB(17, 18, 24)
    b.TextColor3 = Color3.fromRGB(240, 241, 245)
    b.PlaceholderText = L("searchPlaceholder")
    b.PlaceholderColor3 = Color3.fromRGB(150, 152, 168)
    b.Text = dropdownSearch[kind] or ""
    b.TextSize = 12
    b.Font = Enum.Font.SourceSans
    b.BorderSizePixel = 0
    b.ClearTextOnFocus = false
    b.Parent = panel
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, 6); c.Parent = b
    local st = Instance.new("UIStroke"); st.Color = Color3.fromRGB(62, 63, 76); st.Thickness = 1; st.Parent = b
    dropdownSearchBox[kind] = b
    b:GetPropertyChangedSignal("Text"):Connect(function()
        dropdownSearch[kind] = b.Text
        onChange()
    end)
    return b
end

local function addPickerRow(panel, text, selected, onClick)
    local b = makeButton(panel, text, 0, 0, 186, onClick)
    b.Size = UDim2.new(1, -8, 0, 26)
    b.TextSize = 12
    b.TextTruncate = Enum.TextTruncate.AtEnd
    if selected then b.BackgroundColor3 = Color3.fromRGB(124, 82, 210) end
    return b
end

local function rebuildZoneList()
    if not zoneFrame then return end
    for _, c in ipairs(zoneFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    local function addRow(text, selected, onClick)
        local b = makeButton(zoneFrame, text, 0, 0, 186, onClick)
        b.Size = UDim2.new(1, -8, 0, 26)
        b.TextSize = 12
        b.TextTruncate = Enum.TextTruncate.AtEnd
        if selected then b.BackgroundColor3 = Color3.fromRGB(124, 82, 210) end
        return b
    end
    if not zoneFrame:FindFirstChild("SearchBox") then makeSearchBox(zoneFrame, "zone", function() rebuildZoneList() end) end
    addRow(L("allZonesBtn"), next(selectedAreas) == nil, function()
        selectedAreas = {}
        lastScan = 0
        refreshUI(); rebuildZoneList()
    end)
    addRow(L("refreshZones"), false, function() rebuildZoneList() end)
    local names = zoneNameList()
    local shownZones = 0
    for _, name in ipairs(names) do
        if searchMatches("zone", name) then
        shownZones = shownZones + 1
        addRow(name, selectedAreas[name] == true, function()
            if selectedAreas[name] then selectedAreas[name] = nil else selectedAreas[name] = true end
            lastScan = 0
            refreshUI(); rebuildZoneList()
        end)
        end
    end
    if shownZones == 0 and dropdownSearch.zone ~= "" then addRow(L("searchNone"), false, function() end) end
end

local function rebuildMobList()
    if not mobFrame then return end
    for _, c in ipairs(mobFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    if not mobFrame:FindFirstChild("SearchBox") then makeSearchBox(mobFrame, "mob", function() rebuildMobList() end) end
    addPickerRow(mobFrame, L("allMobsBtn"), next(selectedMobs) == nil, function()
        selectedMobs = {}
        refreshUI(); rebuildMobList()
    end)
    addPickerRow(mobFrame, L("refreshMobs"), false, function() rebuildMobList() end)
    local groups = groupMonsters()
    local names, seen = {}, {}
    for name in pairs(groups) do table.insert(names, name); seen[name] = true end
    for name in pairs(selectedMobs) do
        if not seen[name] then table.insert(names, name) end
    end
    table.sort(names)
    local shownMobs = 0
    for _, name in ipairs(names) do
        if searchMatches("mob", name) then
        shownMobs = shownMobs + 1
        local count = groups[name] and #groups[name] or 0
        addPickerRow(mobFrame, ("%s (%d)"):format(name, count), selectedMobs[name] == true, function()
            if selectedMobs[name] then selectedMobs[name] = nil else selectedMobs[name] = true end
            refreshUI(); rebuildMobList()
        end)
        end
    end
    if shownMobs == 0 and dropdownSearch.mob ~= "" then addPickerRow(mobFrame, L("searchNone"), false, function() end) end
end

local function rebuildMobZoneList()
    if not mobZoneFrame then return end
    for _, c in ipairs(mobZoneFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    if not mobZoneFrame:FindFirstChild("SearchBox") then makeSearchBox(mobZoneFrame, "mobzone", function() rebuildMobZoneList() end) end
    addPickerRow(mobZoneFrame, L("allZonesBtn"), next(selectedMobAreas) == nil, function()
        selectedMobAreas = {}
        mobZonePtsAt = -math.huge
        refreshUI(); rebuildMobZoneList()
    end)
    addPickerRow(mobZoneFrame, L("refreshZones"), false, function() rebuildMobZoneList() end)
    local names, seen = {}, {}
    for _, n in ipairs((zoneNameList())) do table.insert(names, n); seen[n] = true end
    for n in pairs(selectedMobAreas) do
        if not seen[n] then table.insert(names, n) end
    end
    table.sort(names)
    local shown = 0
    for _, name in ipairs(names) do
        if searchMatches("mobzone", name) then
            shown = shown + 1
            addPickerRow(mobZoneFrame, name, selectedMobAreas[name] == true, function()
                if selectedMobAreas[name] then selectedMobAreas[name] = nil else selectedMobAreas[name] = true end
                mobZonePtsAt = -math.huge
                refreshUI(); rebuildMobZoneList()
            end)
        end
    end
    if shown == 0 and dropdownSearch.mobzone ~= "" then addPickerRow(mobZoneFrame, L("searchNone"), false, function() end) end
end

local function rebuildOreList()
    collectOres()
    if not oreFrame then return end
    for _, c in ipairs(oreFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    if not oreFrame:FindFirstChild("SearchBox") then makeSearchBox(oreFrame, "ore", function() rebuildOreList() end) end
    addPickerRow(oreFrame, L("allOresBtn"), next(selectedOres) == nil, function()
        selectedOres = {}
        clearRockSkips()
        lastScan = 0
        refreshUI(); rebuildOreList()
    end)
    addPickerRow(oreFrame, L("refreshOres"), false, function() rebuildOreList() end)
    local keyToDisplay, keys = {}, {}
    local function regName(n)
        local k = cleanOreName(n)
        if k ~= "" and not keyToDisplay[k] then keyToDisplay[k] = k; table.insert(keys, k) end
    end
    for name in pairs(seenOres) do regName(name) end
    for name in pairs(selectedOres) do regName(name) end
    table.sort(keys)
    local shownOres = 0
    for _, key in ipairs(keys) do
        local name = keyToDisplay[key]
        if searchMatches("ore", name) then
        shownOres = shownOres + 1
        addPickerRow(oreFrame, name, selectedOres[key] == true, function()
            if selectedOres[key] then selectedOres[key] = nil else selectedOres[key] = true end
            clearRockSkips()
            lastScan = 0
            refreshUI(); rebuildOreList()
        end)
        end
    end
    if shownOres == 0 and dropdownSearch.ore ~= "" then addPickerRow(oreFrame, L("searchNone"), false, function() end) end
end

local function rebuildSkipList()
    collectRockNames()
    if not skipFrame then return end
    for _, c in ipairs(skipFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    if not skipFrame:FindFirstChild("SearchBox") then makeSearchBox(skipFrame, "skip", function() rebuildSkipList() end) end
    addPickerRow(skipFrame, L("allSkipBtn"), next(selectedSkipRocks) == nil, function()
        selectedSkipRocks = {}
        clearRockSkips()
        lastScan = 0
        refreshUI(); rebuildSkipList()
    end)
    addPickerRow(skipFrame, L("refreshSkip"), false, function() rebuildSkipList() end)
    local names, seen = {}, {}
    for name in pairs(seenRockNames) do table.insert(names, name); seen[name] = true end
    for name in pairs(selectedSkipRocks) do
        if not seen[name] then table.insert(names, name) end
    end
    table.sort(names)
    local shown = 0
    for _, name in ipairs(names) do
        if searchMatches("skip", name) then
        shown = shown + 1
        addPickerRow(skipFrame, name, selectedSkipRocks[name] == true, function()
            if selectedSkipRocks[name] then selectedSkipRocks[name] = nil else selectedSkipRocks[name] = true end
            clearRockSkips()
            lastScan = 0
            refreshUI(); rebuildSkipList()
        end)
        end
    end
    if shown == 0 and dropdownSearch.skip ~= "" then addPickerRow(skipFrame, L("searchNone"), false, function() end) end
end

local function rebuildRarityList()
    collectSellItems()
    if not rarityFrame then return end
    for _, c in ipairs(rarityFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    if not rarityFrame:FindFirstChild("SearchBox") then makeSearchBox(rarityFrame, "rarity", function() rebuildRarityList() end) end
    addPickerRow(rarityFrame, L("allRaritiesBtn"), next(selectedSellRarities) == nil, function()
        selectedSellRarities = {}
        refreshUI(); rebuildRarityList()
    end)
    addPickerRow(rarityFrame, L("refreshRarities"), false, function() rebuildRarityList() end)
    local names, seen = {}, {}
    for name in pairs(seenSellRarities) do table.insert(names, name); seen[name] = true end
    for name in pairs(selectedSellRarities) do
        if not seen[name] then table.insert(names, name) end
    end
    table.sort(names)
    local shownRarities = 0
    for _, name in ipairs(names) do
        if searchMatches("rarity", name) then
        shownRarities = shownRarities + 1
        addPickerRow(rarityFrame, name, selectedSellRarities[name] == true, function()
            if selectedSellRarities[name] then selectedSellRarities[name] = nil else selectedSellRarities[name] = true end
            refreshUI(); rebuildRarityList()
        end)
        end
    end
    if shownRarities == 0 and dropdownSearch.rarity ~= "" then addPickerRow(rarityFrame, L("searchNone"), false, function() end) end
end

local function makePanel(parent, order)
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, -18, 0, 170)
    f.LayoutOrder = order
    f.BackgroundColor3 = Color3.fromRGB(20, 21, 27)
    f.BorderSizePixel = 0
    f.ScrollBarThickness = 4
    f.ScrollBarImageColor3 = Color3.fromRGB(90, 91, 105)
    f.AutomaticCanvasSize = Enum.AutomaticSize.Y
    f.CanvasSize = UDim2.new(0, 0, 0, 0)
    f.Visible = false
    f.Parent = parent
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 8); corner.Parent = f
    local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 4); layout.Parent = f
    local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0, 4); pad.PaddingLeft = UDim.new(0, 4); pad.Parent = f
    return f
end

local function round(obj, radius)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius or 8); c.Parent = obj
end
local function outline(obj, color)
    local st = Instance.new("UIStroke"); st.Color = color or Color3.fromRGB(45, 45, 52); st.Thickness = 1; st.Parent = obj
end

local function makeCard(parent, order)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -18, 0, 66)
    card.LayoutOrder = order
    card.BackgroundColor3 = Color3.fromRGB(27, 28, 36)
    card.BorderSizePixel = 0
    card.Parent = parent
    round(card, 10); outline(card, Color3.fromRGB(56, 57, 70))
    local bar = Instance.new("Frame")
    bar.Size = UDim2.fromOffset(4, 38)
    bar.Position = UDim2.fromOffset(10, 14)
    bar.BackgroundColor3 = Color3.fromRGB(124, 82, 210)
    bar.BorderSizePixel = 0
    bar.Parent = card
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 2); bc.Parent = bar
    local t = makeLabel(card, 22, 8, 250, 18)
    t.Font = Enum.Font.SourceSansBold
    t.TextSize = 15
    t.TextColor3 = Color3.fromRGB(245, 246, 250)
    t.TextXAlignment = Enum.TextXAlignment.Left
    local d = makeLabel(card, 22, 27, 250, 34)
    d.TextSize = 12
    d.TextColor3 = Color3.fromRGB(156, 158, 172)
    d.TextXAlignment = Enum.TextXAlignment.Left
    d.TextYAlignment = Enum.TextYAlignment.Top
    return card, t, d, bar
end

local function makeDropdown(card, onClick)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(130, 28)
    b.AnchorPoint = Vector2.new(1, 0.5)
    b.Position = UDim2.new(1, -12, 0.5, 0)
    b.BackgroundColor3 = Color3.fromRGB(17, 18, 24)
    b.TextColor3 = Color3.fromRGB(240, 241, 245)
    b.Font = Enum.Font.SourceSansBold
    b.TextSize = 13
    b.TextTruncate = Enum.TextTruncate.AtEnd
    b.BorderSizePixel = 0
    b.Parent = card
    round(b, 8); outline(b, Color3.fromRGB(62, 63, 76))
    b.MouseButton1Click:Connect(onClick)
    return b
end

local function makeToggle(card, onClick)
    local pill = Instance.new("TextButton")
    pill.Size = UDim2.fromOffset(46, 24)
    pill.AnchorPoint = Vector2.new(1, 0.5)
    pill.Position = UDim2.new(1, -12, 0.5, 0)
    pill.Text = ""
    pill.AutoButtonColor = false
    pill.BorderSizePixel = 0
    pill.Parent = card
    round(pill, 12)
    local knob = Instance.new("Frame")
    knob.Size = UDim2.fromOffset(18, 18)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = pill
    round(knob, 9)
    pill.MouseButton1Click:Connect(onClick)
    local function set(on)
        pill.BackgroundColor3 = on and Color3.fromRGB(40, 170, 90) or Color3.fromRGB(70, 70, 78)
        knob.Position = on and UDim2.fromOffset(25, 3) or UDim2.fromOffset(3, 3)
    end
    return pill, set
end

local CONFIG_FILE = "ForgeMineSell_config.json"

local function setToArray(t)
    local out = {}
    for k, v in pairs(t) do
        if v then table.insert(out, k) end
    end
    table.sort(out)
    return out
end

local function arrayToSet(arr, target)
    for k in pairs(target) do target[k] = nil end
    if type(arr) == "table" then
        for _, v in ipairs(arr) do
            if type(v) == "string" and v ~= "" then target[v] = true end
        end
    end
end

local function saveConfig()
    if not writefile then return end
    pcall(function()
        local data = {
            lang = CFG.lang,
            tweenSpeed = CFG.tweenSpeed,
            autoSell = CFG.autoSell,
            keepOre = CFG.keepOre,
            hitCrit = CFG.hitCrit,
            mode = CFG.mode,
            areas = setToArray(selectedAreas),
            ores = setToArray(selectedOres),
            skipRocks = setToArray(selectedSkipRocks),
            monsters = setToArray(selectedMobs),
            mobAreas = setToArray(selectedMobAreas),
            sellRarities = setToArray(selectedSellRarities),
        }
        writefile(CONFIG_FILE, HttpService:JSONEncode(data))
    end)
end

local function loadConfig()
    if not (isfile and readfile and isfile(CONFIG_FILE)) then return end
    pcall(function()
        local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
        if type(data) ~= "table" then return end
        if data.lang == "TH" or data.lang == "EN" then CFG.lang = data.lang end
        if type(data.tweenSpeed) == "number" then CFG.tweenSpeed = math.clamp(data.tweenSpeed, 1, 100) end
        if type(data.autoSell) == "boolean" then CFG.autoSell = data.autoSell end
        if type(data.keepOre) == "number" then CFG.keepOre = math.clamp(math.floor(data.keepOre), 0, 999999) end
        if type(data.hitCrit) == "boolean" then CFG.hitCrit = data.hitCrit end
        if data.mode == "mine" or data.mode == "mob" then CFG.mode = data.mode end
        if data.areas then arrayToSet(data.areas, selectedAreas) end
        if data.ores then arrayToSet(data.ores, selectedOres) end
        if data.skipRocks then arrayToSet(data.skipRocks, selectedSkipRocks) end
        if data.monsters then
            arrayToSet(data.monsters, selectedMobs)
            -- config เก่าเซฟชื่อมีเลขท้าย (a1 a2) แปลงเป็นชื่อรวม (a) ให้ตรงกับลิสต์ใหม่
            local merged = {}
            for n in pairs(selectedMobs) do merged[mobBaseName(n)] = true end
            selectedMobs = merged
        end
        if data.mobAreas then arrayToSet(data.mobAreas, selectedMobAreas) end
        if data.sellRarities then arrayToSet(data.sellRarities, selectedSellRarities) end
    end)
end

loadConfig()

local function buildGui()
    gui = Instance.new("ScreenGui")
    gui.Name = "ForgeMineSell"
    gui.ResetOnSpawn = false
    gui.Parent = (gethui and gethui()) or lp:WaitForChild("PlayerGui")

    local frame = Instance.new("Frame")
    mainFrame = frame
    frame.Size = UDim2.fromOffset(452, 452)
    frame.Position = UDim2.fromOffset(20, 60)
    frame.BackgroundColor3 = Color3.fromRGB(15, 16, 22)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = gui
    round(frame, 12); outline(frame, Color3.fromRGB(58, 59, 74))

    modeAccent = Instance.new("Frame")
    modeAccent.Size = UDim2.new(1, -24, 0, 4)
    modeAccent.Position = UDim2.fromOffset(12, 0)
    modeAccent.BackgroundColor3 = Color3.fromRGB(124, 82, 210)
    modeAccent.BorderSizePixel = 0
    modeAccent.Parent = frame
    round(modeAccent, 2)

    local titleLabel = makeLabel(frame, 14, 10, 340, 20)
    titleLabel.Font = Enum.Font.SourceSansBold
    titleLabel.TextSize = 17
    titleLabel.TextColor3 = Color3.fromRGB(248, 249, 252)
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    modeSubtitle = makeLabel(frame, 14, 30, 360, 16)
    modeSubtitle.Font = Enum.Font.SourceSans
    modeSubtitle.TextSize = 12
    modeSubtitle.TextColor3 = Color3.fromRGB(150, 152, 168)
    modeSubtitle.TextXAlignment = Enum.TextXAlignment.Left
    local closeBtn = makeButton(frame, "X", 0, 0, 30, function()
        if genv.__ForgeMS then pcall(genv.__ForgeMS.stop) end
    end)
    closeBtn.AnchorPoint = Vector2.new(1, 0)
    closeBtn.Position = UDim2.new(1, -8, 0, 6)
    closeBtn.Size = UDim2.fromOffset(30, 24)
    closeBtn.BackgroundColor3 = Color3.fromRGB(176, 52, 62)
    closeBtn.TextSize = 13
    round(closeBtn, 7)

    local hideBtn = makeButton(frame, "Ctrl", 0, 0, 30, function()
        uiHidden = true
        mainFrame.Visible = false
        if showUiBtn then showUiBtn.Visible = true end
    end)
    hideBtn.AnchorPoint = Vector2.new(1, 0)
    hideBtn.Position = UDim2.new(1, -46, 0, 6)
    hideBtn.Size = UDim2.fromOffset(34, 24)
    hideBtn.BackgroundColor3 = Color3.fromRGB(35, 36, 46)
    hideBtn.TextSize = 12
    round(hideBtn, 7)

    local body = Instance.new("ScrollingFrame")
    body.Position = UDim2.fromOffset(0, 88)
    body.Size = UDim2.new(1, 0, 1, -156)
    body.BackgroundTransparency = 1
    body.BorderSizePixel = 0
    body.ScrollBarThickness = 4
    body.ScrollBarImageColor3 = Color3.fromRGB(90, 91, 105)
    body.AutomaticCanvasSize = Enum.AutomaticSize.Y
    body.CanvasSize = UDim2.new(0, 0, 0, 0)
    body.Parent = frame
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = body
    local pad = Instance.new("UIPadding")
    pad.PaddingTop = UDim.new(0, 4); pad.PaddingLeft = UDim.new(0, 8); pad.PaddingBottom = UDim.new(0, 8)
    pad.Parent = body

    local tabBox = Instance.new("Frame")
    tabBox.Size = UDim2.new(1, -24, 0, 38)
    tabBox.Position = UDim2.fromOffset(12, 50)
    tabBox.BackgroundColor3 = Color3.fromRGB(23, 24, 32)
    tabBox.BorderSizePixel = 0
    tabBox.Parent = frame
    round(tabBox, 10)
    outline(tabBox, Color3.fromRGB(55, 56, 70))

    local function makeTab(x, w, onClick)
        local b = Instance.new("TextButton")
        b.Size = UDim2.fromOffset(w, 30)
        b.Position = UDim2.fromOffset(x, 4)
        b.BackgroundColor3 = Color3.fromRGB(35, 36, 46)
        b.TextColor3 = Color3.fromRGB(180, 183, 197)
        b.Font = Enum.Font.SourceSansBold
        b.TextSize = 15
        b.AutoButtonColor = false
        b.BorderSizePixel = 0
        b.Parent = tabBox
        round(b, 8)
        b.MouseButton1Click:Connect(onClick)
        return b
    end

    local function switchMode(newMode)
        if CFG.mode == newMode then return end
        if CFG.mining then stopMining() end
        CFG.mode = newMode
        if zoneFrame then zoneFrame.Visible = false end
        if oreFrame then oreFrame.Visible = false end
        if mobFrame then mobFrame.Visible = false end
        if rarityFrame then rarityFrame.Visible = false end
        if skipFrame then skipFrame.Visible = false end
        setStatus(L("idle"))
        refreshUI()
    end

    tabRockBtn = makeTab(4, 206, function() switchMode("mine") end)
    tabMobBtn = makeTab(218, 206, function() switchMode("mob") end)

    local zoneCard, zoneT, zoneD = makeCard(body, 10)
    zoneBtn = makeDropdown(zoneCard, function()
        mobFrame.Visible = false
        oreFrame.Visible = false
        if skipFrame then skipFrame.Visible = false end
        if rarityFrame then rarityFrame.Visible = false end
        zoneFrame.Visible = not zoneFrame.Visible
        if zoneFrame.Visible then rebuildZoneList() end
        refreshUI()
    end)
    zoneFrame = makePanel(body, 11)

    local oreCard, oreT, oreD = makeCard(body, 12)
    oreBtn = makeDropdown(oreCard, function()
        zoneFrame.Visible = false
        if skipFrame then skipFrame.Visible = false end
        if rarityFrame then rarityFrame.Visible = false end
        oreFrame.Visible = not oreFrame.Visible
        if oreFrame.Visible then rebuildOreList() end
        refreshUI()
    end)
    oreFrame = makePanel(body, 13)

    local skipCard, skipT, skipD = makeCard(body, 14)
    skipBtn = makeDropdown(skipCard, function()
        zoneFrame.Visible = false
        oreFrame.Visible = false
        mobFrame.Visible = false
        if rarityFrame then rarityFrame.Visible = false end
        skipFrame.Visible = not skipFrame.Visible
        if skipFrame.Visible then rebuildSkipList() end
        refreshUI()
    end)
    skipFrame = makePanel(body, 15)

    local mobCard, mobT, mobD = makeCard(body, 20)
    mobBtn = makeDropdown(mobCard, function()
        zoneFrame.Visible = false
        oreFrame.Visible = false
        if skipFrame then skipFrame.Visible = false end
        if rarityFrame then rarityFrame.Visible = false end
        if mobZoneFrame then mobZoneFrame.Visible = false end
        mobFrame.Visible = not mobFrame.Visible
        if mobFrame.Visible then rebuildMobList() end
        refreshUI()
    end)
    mobFrame = makePanel(body, 21)

    -- การ์ดโซนของโหมดตีมอน (ใช้ลิสต์โซนเดียวกับโหมดขุด)
    local mobZoneCard, mobZoneT, mobZoneD = makeCard(body, 22)
    mobZoneBtn = makeDropdown(mobZoneCard, function()
        mobFrame.Visible = false
        mobZoneFrame.Visible = not mobZoneFrame.Visible
        if mobZoneFrame.Visible then rebuildMobZoneList() end
        refreshUI()
    end)
    mobZoneFrame = makePanel(body, 23)

    local sellCard, sellT, sellD = makeCard(body, 30)
    local setSell
    sellBtn, setSell = makeToggle(sellCard, function()
        CFG.autoSell = not CFG.autoSell
        refreshUI()
    end)

    local rarityCard, rarityT, rarityD = makeCard(body, 32)
    rarityBtn = makeDropdown(rarityCard, function()
        zoneFrame.Visible = false
        oreFrame.Visible = false
        if skipFrame then skipFrame.Visible = false end
        mobFrame.Visible = false
        rarityFrame.Visible = not rarityFrame.Visible
        if rarityFrame.Visible then rebuildRarityList() end
        refreshUI()
    end)
    rarityFrame = makePanel(body, 33)

    -- การ์ด "เก็บแร่ไว้ชนิดละ N ชิ้น" พิมพ์ตัวเลขแล้วกด Enter / คลิกที่อื่น ค่า 0 = ขายหมด
    local keepCard, keepT, keepD = makeCard(body, 34)
    local keepBox = Instance.new("TextBox")
    keepBox.Size = UDim2.fromOffset(100, 28)
    keepBox.AnchorPoint = Vector2.new(1, 0.5)
    keepBox.Position = UDim2.new(1, -12, 0.5, 0)
    keepBox.BackgroundColor3 = Color3.fromRGB(17, 18, 24)
    keepBox.TextColor3 = Color3.fromRGB(240, 241, 245)
    keepBox.Font = Enum.Font.SourceSansBold
    keepBox.TextSize = 14
    keepBox.ClearTextOnFocus = false
    keepBox.BorderSizePixel = 0
    keepBox.Text = tostring(CFG.keepOre)
    keepBox.Parent = keepCard
    round(keepBox, 8); outline(keepBox, Color3.fromRGB(62, 63, 76))
    keepBox.FocusLost:Connect(function()
        local n = tonumber(keepBox.Text)
        if n then CFG.keepOre = math.clamp(math.floor(n), 0, 999999) end
        refreshUI() -- ใส่ค่าที่ถูกต้องกลับเข้าช่อง + เซฟ config
    end)

    local critCard, critT, critD = makeCard(body, 31)
    local critBtn, setCrit
    critBtn, setCrit = makeToggle(critCard, function()
        CFG.hitCrit = not CFG.hitCrit
        if not CFG.hitCrit then critFn = nil end
        refreshUI()
    end)

    local speedCard, speedT, speedD = makeCard(body, 40)
    local sp = Instance.new("Frame")
    sp.Size = UDim2.fromOffset(130, 28)
    sp.AnchorPoint = Vector2.new(1, 0.5)
    sp.Position = UDim2.new(1, -12, 0.5, 0)
    sp.BackgroundTransparency = 1
    sp.Parent = speedCard
    makeButton(sp, "-", 0, 0, 32, function()
        CFG.tweenSpeed = math.clamp(CFG.tweenSpeed - 5, 1, 100)
        refreshUI()
    end)
    speedLabel = makeLabel(sp, 34, 0, 62, 28)
    speedLabel.TextSize = 16
    speedLabel.Font = Enum.Font.SourceSansBold
    makeButton(sp, "+", 98, 0, 32, function()
        CFG.tweenSpeed = math.clamp(CFG.tweenSpeed + 5, 1, 100)
        refreshUI()
    end)

    local langCard, langT, langD = makeCard(body, 50)
    langBtn = makeDropdown(langCard, function()
        CFG.lang = (CFG.lang == "TH") and "EN" or "TH"
        refreshUI()
    end)

    local footer = Instance.new("Frame")
    footer.Size = UDim2.new(1, -20, 0, 60)
    footer.Position = UDim2.new(0, 10, 1, -68)
    footer.BackgroundColor3 = Color3.fromRGB(23, 24, 32)
    footer.BorderSizePixel = 0
    footer.Parent = frame
    round(footer, 10)
    outline(footer, Color3.fromRGB(55, 56, 70))
    statusLabel = makeLabel(footer, 12, 8, 250, 44)
    statusLabel.TextColor3 = Color3.fromRGB(196, 198, 214)
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.TextYAlignment = Enum.TextYAlignment.Center
    startBtn = makeButton(footer, "", 0, 0, 150, function()
        if CFG.mining then stopMining() else startMining() end
    end)
    startBtn.AnchorPoint = Vector2.new(1, 0.5)
    startBtn.Position = UDim2.new(1, -12, 0.5, 0)
    startBtn.Size = UDim2.fromOffset(150, 40)
    round(startBtn, 9)

    refreshUI = function()
        local mobMode = (CFG.mode == "mob")
        local accent = mobMode and Color3.fromRGB(220, 102, 62) or Color3.fromRGB(124, 82, 210)
        titleLabel.Text = L("title")
        modeSubtitle.Text = mobMode and L("tabMonsterDesc") or L("tabRockDesc")
        tabRockBtn.Text = L("tabRock")
        tabMobBtn.Text = L("tabMonster")
        tabRockBtn.BackgroundColor3 = mobMode and Color3.fromRGB(35, 36, 46) or accent
        tabMobBtn.BackgroundColor3 = mobMode and accent or Color3.fromRGB(35, 36, 46)
        tabRockBtn.TextColor3 = mobMode and Color3.fromRGB(180, 183, 197) or Color3.fromRGB(255, 255, 255)
        tabMobBtn.TextColor3 = mobMode and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(180, 183, 197)
        modeAccent.BackgroundColor3 = accent
        zoneT.Text, zoneD.Text = L("cardZone"), L("cardZoneDesc")
        mobT.Text, mobD.Text = L("cardMob"), L("cardMobDesc")
        mobZoneT.Text, mobZoneD.Text = L("cardMobZone"), L("cardMobZoneDesc")
        oreT.Text, oreD.Text = L("cardOre"), L("cardOreDesc")
        skipT.Text, skipD.Text = L("cardSkip"), L("cardSkipDesc")
        sellT.Text, sellD.Text = L("cardSell"), L("cardSellDesc")
        rarityT.Text, rarityD.Text = L("cardRarity"), L("cardRarityDesc")
        critT.Text, critD.Text = L("cardCrit"), L("cardCritDesc")
        keepT.Text, keepD.Text = L("cardKeep"), L("cardKeepDesc")
        speedT.Text, speedD.Text = L("cardSpeed"), L("cardSpeedDesc")
        langT.Text, langD.Text = L("cardLang"), L("cardLangDesc")
        zoneCard.Visible = not mobMode
        oreCard.Visible = not mobMode
        skipCard.Visible = not mobMode
        sellCard.Visible = not mobMode
        rarityCard.Visible = not mobMode
        critCard.Visible = not mobMode
        keepCard.Visible = not mobMode
        mobCard.Visible = mobMode
        mobZoneCard.Visible = mobMode
        if mobMode then zoneFrame.Visible = false; oreFrame.Visible = false; if skipFrame then skipFrame.Visible = false end; if rarityFrame then rarityFrame.Visible = false end else mobFrame.Visible = false; mobZoneFrame.Visible = false end
        zoneBtn.Text = zoneSummary() .. (zoneFrame.Visible and "  v" or "  >")
        mobBtn.Text = mobSummary() .. (mobFrame.Visible and "  v" or "  >")
        mobZoneBtn.Text = mobZoneSummary() .. (mobZoneFrame.Visible and "  v" or "  >")
        oreBtn.Text = oreSummary() .. (oreFrame.Visible and "  v" or "  >")
        if skipFrame then skipBtn.Text = skipSummary() .. (skipFrame.Visible and "  v" or "  >") end
        if rarityFrame then rarityBtn.Text = raritySummary() .. (rarityFrame.Visible and "  v" or "  >") end
        setSell(CFG.autoSell)
        setCrit(CFG.hitCrit)
        speedLabel.Text = tostring(CFG.tweenSpeed)
        keepBox.Text = tostring(CFG.keepOre)
        langBtn.Text = L("valLang") .. "  >"
        if showUiBtn then showUiBtn.Text = L("showUi") end
        startBtn.Text = CFG.mining and L("stop") or (mobMode and L("startMob") or L("start"))
        startBtn.BackgroundColor3 = CFG.mining and Color3.fromRGB(176, 52, 62) or accent
        if not CFG.mining and statusLabel.Text == "" then statusLabel.Text = L("idle") end
        saveConfig()
    end
    refreshUI()

    showUiBtn = makeButton(gui, L("showUi"), 0, 0, 120, function()
        uiHidden = false
        mainFrame.Visible = true
        showUiBtn.Visible = false
    end)
    showUiBtn.AnchorPoint = Vector2.new(0, 0)
    showUiBtn.Position = UDim2.fromOffset(20, 20)
    showUiBtn.Size = UDim2.fromOffset(120, 30)
    showUiBtn.BackgroundColor3 = Color3.fromRGB(124, 82, 210)
    showUiBtn.TextSize = 13
    showUiBtn.Visible = false
    round(showUiBtn, 8)

    local function setUiHidden(hidden)
        uiHidden = hidden
        mainFrame.Visible = not hidden
        showUiBtn.Visible = hidden
        if hidden then
            if zoneFrame then zoneFrame.Visible = false end
            if oreFrame then oreFrame.Visible = false end
            if mobFrame then mobFrame.Visible = false end
            if skipFrame then skipFrame.Visible = false end
            refreshUI()
        end
    end

    hideConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed or not alive then return end
        if input.KeyCode == Enum.KeyCode.LeftControl or input.KeyCode == Enum.KeyCode.RightControl then
            setUiHidden(not uiHidden)
        end
    end)
end

buildGui()

------------------------------------------------------------
-- 9) ปิดสคริปต์ / shutdown
------------------------------------------------------------
genv.__ForgeMS = {
    stop = function()
        alive = false
        CFG.mining = false
        if hoverConn then hoverConn:Disconnect() end
        if charConn then charConn:Disconnect() end
        if hideConn then hideConn:Disconnect() end
        if oreWatchConn then oreWatchConn:Disconnect() end
        if indexWatchConn then indexWatchConn:Disconnect() end
        releaseHover()
        if gui then gui:Destroy() end
    end,
}
