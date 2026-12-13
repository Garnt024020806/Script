--[[
  The Forge | Mine Rock + Sell Ore   (v0.2 merged)
  ขุดหิน + ขายแร่ / mine rocks + sell ore

  หลักการ / How it works
  1) หาหินที่ใกล้ที่สุด -> บินไปหา -> ตีด้วย ToolService.ToolActivated จนเลือดหินหมด
  2) เลือดหินเป็น 0 / หินหาย = จบก้อนนั้น รอเกมลบหินก่อน แล้วบินไปก้อนถัดไปทันที
     (หินที่ HP=0 แต่เกมยังไม่ลบ จะไม่ถูกเลือกซ้ำ)
  3) ระหว่างขุด ถ้ามีมอนในระยะ จะหยุดขุดชั่วคราว ถืออาวุธ ตีมอนให้ตาย แล้วกลับไปขุดต่อ
     ยกเว้นมอนที่ชื่อซ้ำกับผู้เล่นใน Players และ "DPS Dummy"
  4) โหมดตีมอน: หามอนใน workspace.Living -> บินไปเหนือมอน -> ToolActivated("Weapon")
  5) ขายแร่: เลือกเฉพาะแร่ที่ชื่อตรงเป๊ะใน oreRarity, rarity ที่เลือก และไม่ใช่ Fav -> ส่ง SellAnywhere({ [ชื่อแร่]=จำนวน })
]]

-- กันรันซ้ำ / stop old copy
local genv = (getgenv and getgenv()) or _G
if genv.__ForgeMS then pcall(genv.__ForgeMS.stop) end

if not game:IsLoaded() then game.Loaded:Wait() end

local Players         = game:GetService("Players")
local RS              = game:GetService("ReplicatedStorage")
local RunService      = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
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
    hitDelay     = 0.25,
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
    rockTimeout  = 20,
    stuckSeconds = 6,
    skipHPAbove  = 0,
    critDistance = 3,
    critHeight   = 0,
    hitCrit      = true,
    oreSkipSeconds = 300,
    ores = {},
    skipRocks = {}, -- ชื่อหินที่จะข้าม ตรงเป๊ะเท่านั้น ไม่เลือกเลย = ไม่ข้าม
    scanInterval = 5,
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
        cardMob = "มอนที่จะตี", cardMobDesc = "ชื่อซ้ำรวมเป็นรายการเดียว ไม่เลือกเลย = ทุกตัว ตัวเลข = จำนวนที่เจอ",
        cardSell = "ขายออโต้", cardSellDesc = "ขายแร่ผ่านหน้าขายในเกมตาม rarity ที่เลือกด้านล่าง ตัวที่ติด Fav จะไม่ถูกขาย",
        cardRarity = "Rarity ที่จะขาย", cardRarityDesc = "เลือกได้หลาย rarity จากในเกม ไม่เลือกเลย = ไม่ขายแร่ ตัวที่ติด Fav ไม่ขายเสมอ",
        rarityNone = "ไม่ขาย (ยังไม่เลือก)", allRaritiesBtn = "ล้าง rarity ที่เลือก", refreshRarities = "รีเฟรชรายชื่อ rarity",
        searchPlaceholder = "ค้นหา...", searchNone = "ไม่พบรายการที่ตรงกับการค้นหา",
        cardSpeed = "ความเร็วบิน", cardSpeedDesc = "studs ต่อวินาที ปรับได้ 1-100 ยิ่งสูงยิ่งเสี่ยงโดนเตะ",
        cardLang = "ภาษา", cardLangDesc = "สลับภาษาของเมนู ไทย / English", valLang = "ไทย",
        cardOre = "แร่ที่ต้องการ", cardOreDesc = "ข้ามหินที่ไม่มีแร่ที่เลือก ไม่เลือกเลย = ขุดทุกหิน รายชื่อเพิ่มเองเมื่อสคริปต์เห็นแร่ใหม่",
        oreAll = "ทุกแร่", allOresBtn = "ทุกแร่ (ล้างที่เลือก)", refreshOres = "รีเฟรชรายชื่อแร่",
        cardSkip = "หินที่จะข้าม", cardSkipDesc = "ข้ามเฉพาะหินที่ชื่อตรงเป๊ะกับที่เลือก (ทำงานคู่กับการกรองแร่) ไม่เลือกเลย = ไม่ข้าม",
        skipNone = "ไม่ข้ามหิน", allSkipBtn = "ไม่ข้ามหิน (ล้างที่เลือก)", refreshSkip = "รีเฟรชรายชื่อหิน",
        cardCrit = "ตีติดคริ", cardCritDesc = "ไปยืนหน้าจุดคริ (RockCritical) ของหินแล้วหันเข้าหา ให้การขุดโดน part นั้น",
        showUi = "เปิดเมนู (Ctrl)",
        selling = "กำลังขายแร่...", noSellItems = "ไม่มีแร่ตาม rarity ที่เลือก (ข้าม Fav)",
        sellUiMissing = "ไม่พบ remote SellAnywhere",
        sold = "ขายแล้ว",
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
        cardMob = "Target mobs", cardMobDesc = "Same names are merged into one entry, none = all. Number = how many found",
        cardSell = "Auto sell", cardSellDesc = "Sells ores in the game sell UI by the rarities selected below. Favourited ores are never sold",
        cardRarity = "Rarities to sell", cardRarityDesc = "Pick one or more rarities from the game, none = sell nothing. Favourited ores are never sold",
        rarityNone = "Sell none (not picked)", allRaritiesBtn = "Clear selected rarities", refreshRarities = "Refresh rarity list",
        searchPlaceholder = "Search...", searchNone = "No matching items",
        cardSpeed = "Fly speed", cardSpeedDesc = "Studs per second, 1-100. Higher = more risk of a kick",
        cardLang = "Language", cardLangDesc = "Switch the menu language: ไทย / English", valLang = "English",
        cardOre = "Wanted ores", cardOreDesc = "Skips rocks without a selected ore, none = mine every rock. The list grows as new ores are seen",
        oreAll = "All ores", allOresBtn = "All ores (clear selection)", refreshOres = "Refresh ore list",
        cardSkip = "Rocks to skip", cardSkipDesc = "Skip only rocks whose name matches exactly (works alongside the ore filter), none = skip nothing",
        skipNone = "Skip none", allSkipBtn = "Skip none (clear selection)", refreshSkip = "Refresh rock list",
        cardCrit = "Hit crits", cardCritDesc = "Stands in front of the rock's critical spot (RockCritical) and faces it so the hit lands on that part",
        showUi = "Show UI (Ctrl)",
        selling = "Selling ores...", noSellItems = "No ores for the selected rarities (Fav skipped)",
        sellUiMissing = "SellAnywhere remote not found",
        sold = "Sold",
    },
}
local function L(key) return TEXT[CFG.lang][key] end

------------------------------------------------------------
-- 3) state / helpers
------------------------------------------------------------
local alive        = true
local skipped      = {}
-- ล้างการข้ามตามเวลาทั้งหมดทันทีเมื่อแก้รายการแร่/หินใน UI ไม่งั้นก้อนที่เคยถูกข้ามยังติดเวลาเดิมไป 300 วิ
local function clearRockSkips()
    for k in pairs(skipped) do skipped[k] = nil end
end
local rockCache    = {}
local lastScan     = 0
local hoverCF      = nil
local critFn       = nil
local hoverConn    = nil
local charConn     = nil
local hideConn     = nil
local uiHidden     = false
local gui, statusLabel, startBtn, sellBtn, langBtn, speedLabel, zoneBtn, zoneFrame, tabRockBtn, tabMobBtn, modeAccent, modeSubtitle, mobBtn, mobFrame, oreBtn, oreFrame, mainFrame, showUiBtn, rarityBtn, rarityFrame, skipBtn, skipFrame
local dropdownSearch = {zone="", ore="", mob="", rarity="", skip=""}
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

-- เครื่องมือทุกชิ้นในตัวละคร + กระเป๋า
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
    return t.Parent == lp.Character -- สำเร็จเฉพาะเมื่อ Tool มาอยู่ในตัวละครจริง
end

-- เช็กเครื่องมือในมือตรงงานจริง: wantPickaxe=true ต้องเป็นพิกแอกซ์, false ต้องไม่ใช่พิกแอกซ์
-- true only when the held tool really matches the job (pickaxe for mine, non-pickaxe for mob)
local function heldToolMatches(wantPickaxe)
    local t = getTool()
    return t ~= nil and isPickaxeTool(t) == wantPickaxe
end

-- ถือเครื่องมือช่อง Hotbar: 1 = พิกแอกซ์, 2 = อาวุธ (path ตามที่ผู้ใช้ให้มา)
-- ช่องเป็น GuiButton ที่เกมฟัง MouseButton1Click: กดช่องตรงๆ ด้วย firesignal
-- หลังกด ต้องเช็กว่าเครื่องมือในมือตรงงาน (wantPickaxe) จริง ไม่ตรงให้คืน false เพื่อใช้วิธีสำรอง
-- equip a Hotbar slot: 1 = pickaxe, 2 = weapon. After the click the held tool must match wantPickaxe.
local function equipHotbar(n, wantPickaxe)
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    local slot = pg and pg:FindFirstChild("BackpackGui")
    slot = slot and slot:FindFirstChild("Backpack")
    slot = slot and slot:FindFirstChild("Hotbar")
    slot = slot and slot:FindFirstChild(tostring(n))
    if not slot then return false end
    if not firesignal then return false end -- ไม่มี firesignal ให้ caller ใช้วิธีสำรอง / caller falls back
    firesignal(slot.MouseButton1Click)
    task.wait(0.2)
    return heldToolMatches(wantPickaxe)
end

-- ถืออาวุธ = ช่อง 2 (ต้องได้เครื่องมือที่ไม่ใช่พิกแอกซ์จริง) ไม่งั้นเครื่องมือแรกที่ไม่ใช่พิกแอกซ์จากกระเป๋า
local function equipWeaponTool()
    if equipHotbar(2, false) then return true end
    for _, t in ipairs(allTools()) do
        if not isPickaxeTool(t) and equipTool(t) then return true end
    end
    return false
end

-- ถือพิกแอกซ์ = ช่อง 1 (ต้องได้พิกแอกซ์จริง) ไม่งั้นเครื่องมือที่ชื่อตรง/มี pickaxe จากกระเป๋า
local function equipPickaxeTool()
    if equipHotbar(1, true) then return true end
    for _, t in ipairs(allTools()) do
        if isPickaxeTool(t) then return equipTool(t) end
    end
    return false
end

-- ถือเครื่องมือให้ตรงโหมด: ขุด = พิกแอกซ์ (Hotbar 1), มอน = ไม่ใช่พิกแอกซ์ (Hotbar 2)
-- คืนเครื่องมือเฉพาะเมื่อตรงงานจริงเท่านั้น ไม่งั้นคืน nil ให้ลูปหลักแจ้ง noTool/noWeapon
-- return the held tool only if it really matches the mode; otherwise nil (main loop reports noTool/noWeapon)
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
    -- เส้นตายการบิน: เกินนี้ถือว่าไปไม่ถึง เลิกค้างแล้วให้ลูปหลักไปหาหินก้อนอื่นต่อ
    local deadline = os.clock() + math.max(10, dist / math.max(1, CFG.tweenSpeed) * 2 + 5)
    while alive and CFG.mining and hoverCF do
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

-- โซน/ถ้ำอ่านจาก Index.List ที่ลงท้ายด้วย ":<ถ้ำ>" ของกลุ่ม Rocks (เช่น "Rocks:Goblin Cave")
-- โลกปัจจุบันเช็กจากโฟลเดอร์ใต้ Workspace.Rocks ที่มีอยู่จริง ถ้า Index ไม่มีกลุ่มนี้ใช้ชื่อโฟลเดอร์แทน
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
    cave = cave:gsub("%s*Grid%s*$", "") -- โชว์แค่ชื่อถ้ำ ตัดคำว่า Grid ทิ้ง (เช่น "Goblin Cave Grid")
    if cave == "" then return nil end
    return cave
end

-- รายชื่อถ้ำทั้งหมดที่ Index มีในโลกนี้ (คืน {} ถ้า Index ไม่มีกลุ่ม Rocks)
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

-- โลก/โฟลเดอร์ปัจจุบันจาก Workspace.Rocks: ชื่อโฟลเดอร์ลูกที่อยู่จริงตอนนี้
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

-- รายการโซนสำหรับ UI: ถ้ำจาก Index ที่ตรงกับโลกปัจจุบันก่อน ไม่มีค่อยใช้โฟลเดอร์จริง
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

-- อ่าน HP หิน ประกาศล่วงหน้า (ตัวจริงอยู่หัวข้อ 7)
local readRockHP

local function rockPart(r)
    if r:IsA("BasePart") then return r end
    return r:FindFirstChildWhichIsA("BasePart", true)
end

-- ===== แร่ในหิน / ore inside a rock =====
local selectedOres = {}
for _, n in ipairs(CFG.ores) do selectedOres[n] = true end
-- ชื่อแร่จากเกมและจากรายการ Index ต้องตรงแบบเป๊ะ ๆ แค่ตัดช่องว่างหัวท้าย (newline) ออก ตัวพิมพ์ต้องตรง
local function cleanOreName(n)
    return tostring(n):gsub("^%s+", ""):gsub("%s+$", "")
end
local selectedSkipRocks = {}
for _, n in ipairs(CFG.skipRocks) do selectedSkipRocks[n] = true end
local seenRockNames = {}
-- ชื่อหินที่จะข้าม: ตรงเป๊ะกับชื่อในรายการเท่านั้น ไม่ยุ่งกับตัวกรองแร่
local function isSkipRockName(name) return selectedSkipRocks[name] == true end
local function skipSummary()
    local n, only = 0, nil
    for k in pairs(selectedSkipRocks) do n = n + 1; only = k end
    if n == 0 then return L("skipNone") end
    if n == 1 then return only end
    return n .. " " .. L("kinds")
end
local seenOres = {}
local oreRarity = {} -- ชื่อแร่ -> ระดับแร่ อ่านจากใต้ Ore ของหินโดยตรง (Attribute/Value/ชื่อ Rarity)

local function oreSummary()
    local n, only = 0, nil
    for k in pairs(selectedOres) do n = n + 1; only = k end
    if n == 0 then return L("oreAll") end
    if n == 1 then return only end
    return n .. " " .. L("kinds")
end

-- อ่านชื่อแร่จริงจากใต้ Ore: เช่น ...Crimson Crystal.Ore.<ชื่อแร่>
-- StringValue/ObjectValue ใช้ .Value, ส่วนรุ่นอื่นใช้ชื่อของ descendant ที่ไม่ใช่ตัวแปรระบบ
-- read the real ore name under Ore: e.g. ...Crimson Crystal.Ore.<ore name>
local IGNORE_ORE_NAMES = { Ore = true, Name = true, Value = true, Type = true, Rarity = true, Amount = true, Count = true }
local IGNORE_ORE_ATTRS = { Type = true, Rarity = true }
local function readRockOres(rock)
    -- Ore อาจอยู่ใต้ rock หรือลึกกว่านั้น หาแบบ recursive กันเกมเปลี่ยนชั้น / Ore may be nested deeper; search recursively
    local obj = rock:FindFirstChild("Ore")
    if not obj then obj = rock:FindFirstChild("Ore", true) end
    if not obj then return nil end
    local function recordRarity(oreName, rarity)
        if type(oreName) == "string" and oreName ~= "" and type(rarity) == "string" and rarity ~= "" then
            oreRarity[oreName] = rarity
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
        if o.Name == "Rarity" then
            if o:IsA("ValueBase") then
                local v = o.Value
                if type(v) == "string" and v ~= "" then return v end
                if type(v) == "number" then return tostring(v) end
            end
            return nil
        end
        return nil
    end
    local names, any = {}, false
    local function add(n)
        if type(n) == "string" then
            local c = cleanOreName(n)
            if c ~= "" then names[c] = true; any = true; seenOres[c] = true end
        end
    end
    local function addAttrs(o)
        for k, v in pairs(o:GetAttributes()) do
            if type(v) == "string" and not IGNORE_ORE_ATTRS[k] then add(v) end
        end
    end
    local function fromValue(o)
        if o:IsA("StringValue") then add(o.Value); return true end
        if o:IsA("ObjectValue") and o.Value then add(o.Value.Name); return true end
        return false
    end
    -- เก็บ Attribute ของทุกก้อนเสมอ ไม่ใช่แค่ String/ObjectValue
    addAttrs(obj)
    fromValue(obj)
    local function walk(o, parentRarity)
        local hereRarity = parentRarity or nodeRarity(o)
        for _, c in ipairs(o:GetChildren()) do
            local cr = nodeRarity(c) or hereRarity
            addAttrs(c)
            if fromValue(c) then
                local oreNm = nil
                if c:IsA("StringValue") then oreNm = c.Value
                elseif c:IsA("ObjectValue") and c.Value then oreNm = c.Value.Name end
                if oreNm and cr then recordRarity(oreNm, cr) end
                -- ใช้ค่าใน String/ObjectValue แล้ว ไม่ใช้ชื่อของตัวแปรเอง
            elseif c:IsA("ValueBase") then
                -- ตัวแปรตัวเลข/บูลใต้ Ore ไม่ใช่ชื่อแร่ ข้ามไป (แต่ยังเดินต่อ)
                if cr and c.Name ~= "Rarity" then
                    local up = o
                    if up and not IGNORE_ORE_NAMES[up.Name] then recordRarity(up.Name, cr) end
                end
            elseif not IGNORE_ORE_NAMES[c.Name] then
                add(c.Name)
                if cr then recordRarity(c.Name, cr) end
            end
            walk(c, cr)
        end
    end
    local rootRarity = nodeRarity(obj)
    if rootRarity then
        for _, c in ipairs(obj:GetChildren()) do
            if not IGNORE_ORE_NAMES[c.Name] and not c:IsA("ValueBase") then recordRarity(c.Name, rootRarity) end
            if c:IsA("StringValue") then recordRarity(c.Value, rootRarity) end
            if c:IsA("ObjectValue") and c.Value then recordRarity(c.Value.Name, rootRarity) end
        end
    end
    walk(obj)
    if not any then return nil end
    return names
end

local function oreDecision(rock)
    -- ลำดับเดียว: 1) ชื่อหินอยู่ในรายการข้าม -> skip 2) กรองแร่ที่เลือก -> keep ถ้ามีแร่ที่เลือก ไม่งั้น skip 3) อ่านแร่ไม่ได้ -> unknown (ขุดต่อ)
    -- ชื่อแร่ในเกมมักมี newline หัวท้าย ตัดออกก่อนเทียบแบบเป๊ะ ๆ (ตัวพิมพ์ต้องตรง) และใช้ชื่อที่ตัดแล้วทุกที่
    local ores = readRockOres(rock)
    local list, text = {}, ""
    if ores then
        for n in pairs(ores) do table.insert(list, cleanOreName(n)) end
        table.sort(list)
        text = table.concat(list, ", ")
    end
    if isSkipRockName(rock.Name) then
        print(("[ForgeMS][SkipRock] name-skip rock=%s ores=%s"):format(tostring(rock.Name), text))
        return "skip", text
    end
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
        out = Vector3.new(0, 0, 1) -- ทิศคงที่ กันจุดยืนสับซ้ายขวาทุกเฟรมจนบินวนไม่ถึงสักที
    end
    if out.Magnitude < 0.01 then out = Vector3.new(0, 0, 1) end
    return Vector3.new(cpos.X, cpos.Y + CFG.critHeight, cpos.Z) + out.Unit * CFG.critDistance
end


local function collectRockNames()
    local function add(n) if type(n) == "string" and n ~= "" then seenRockNames[n] = true end end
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
    -- เก็บหินใต้ CometRocks ทุกชั้นไว้ใน cache ไม่สนระยะและไม่สนโซนที่เลือก แล้ว findRock เลือกใกล้สุด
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
    scanRocks() -- ใช้ cache เดียวกับตอนขุด ไม่เดิน Workspace รอบสอง
    for _, rock in ipairs(rockCache) do readRockOres(rock) end
end

-- ข้ามหินที่ HP เป็น 0 เสมอ (PATCH: หินเลือดหมดแต่เกมยังไม่ลบ จะไม่ถูกเลือกซ้ำ)
local function findRock()
    local root = hrp()
    if not root then return nil end
    local best, bestDist = nil, math.huge
    for _, r in ipairs(rockCache) do
        seenRockNames[r.Name] = true
        -- ไม่กรองชื่อหินตรงนี้: เลือกใกล้สุดก่อน แล้ว mineRock/oreDecision ค่อยเช็กแร่ว่าต้องข้ามหรือไม่
        if r:IsDescendantOf(workspace) and (skipped[r] or 0) < os.clock() then
            local hp = readRockHP and readRockHP(r)
            if hp ~= nil and hp <= 0 then
                skipped[r] = os.clock() + 30
            else
                local p = rockPart(r)
                if p then
                    local d = (p.Position - root.Position).Magnitude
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

-- ชื่อผู้เล่นทั้งหมดตอนนี้ (ใช้กรองมอนชื่อซ้ำกับผู้เล่น)
local function playerNameSet()
    local s = {}
    for _, p in ipairs(Players:GetPlayers()) do s[p.Name] = true end
    return s
end

-- มอนที่เล่นได้: ไม่ใช่ผู้เล่น, ไม่ใช่ DPS Dummy, ชื่อไม่ซ้ำผู้เล่น, ยังมีชีวิต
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
            local g = groups[m.Name]
            if not g then g = {}; groups[m.Name] = g end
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
                    if part then
                        local d = (part.Position - root.Position).Magnitude
                        if d < bestDist then best, bestDist = m, d end
                    end
                end
            end
        end
    end
    return best
end

-- หามอนใกล้ที่สุดในระยะ (ใช้ตอนขุดอยู่ / PATCH สลับไปตีมอน)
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
        local part = monsterPart(m)
        if not part or not hoverCF then break end
        -- ยืนข้างหลังมอน ห่าง monsterBack stud: ใช้ -LookVector ของ part มอน
        local back = part.Position - part.CFrame.LookVector * CFG.monsterBack
        stepToward(back + Vector3.new(0, CFG.monsterHeight, 0), dt)
        -- หันหน้าเข้าหามอน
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
local function doHit()
    local remote = getRemote("ToolService", "ToolActivated")
    if not remote then return end
    pcall(function() remote:InvokeServer(CFG.mineArg) end)
end

-- อ่าน HP ของหินจาก <หิน>.infoFrame.Frame.rockHP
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

-- คืน true ถ้าหินก้อนนี้จบแล้ว (เลือดหมด/หายไป) เพื่อให้ลูปหลักสแกนทันทีแล้วไปก้อนถัดไป
local function mineRock(rock, tool)
    setStatus(L("mining") .. rock.Name)

    local hp0 = readRockHP(rock)
    if hp0 and hp0 <= 0 then
        skipped[rock] = os.clock() + 30
        return true
    end
    if hp0 and CFG.skipHPAbove > 0 and hp0 > CFG.skipHPAbove then
        skipped[rock] = os.clock() + 60
        return false
    end

    -- เลือกหินใกล้สุดมาแล้ว ขั้นนี้ค่อยดูแร่ข้างใน: ไม่มีแร่ที่เลือกถึงข้าม
    -- อ่านแร่ไม่ได้ = "unknown" ให้ขุดต่อ ไม่ข้าม (กันข้ามทุกก้อนที่อ่าน Ore ไม่ได้ทั้งที่ไม่ได้ตั้งกรอง)
    local function skipForSeconds(sec, reason, txt)
        print(("[ForgeMS][SkipRock] skip-for %ds rock=%s reason=%s ores=%s"):format(sec, tostring(rock.Name), reason, tostring(txt or "")))
        skipped[rock] = os.clock() + sec
    end
    local decision, oreText = oreDecision(rock)
    if decision == "skip" then
        skipForSeconds(CFG.oreSkipSeconds, "decision", oreText)
        return false
    end

    local useCrit, arrived = false, false
    local function enableCrit()
        useCrit, arrived = true, false
        startHover()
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

    local tStart = os.clock()
    local t0 = os.clock()
    local skipFor = 30
    local bestHP, lastDrop = nil, os.clock()
    local finished = false
    local lastMobCheck = 0

    while alive and CFG.mining and rock:IsDescendantOf(workspace)
        and ((useCrit and not arrived) or os.clock() - t0 < CFG.rockTimeout) do

        -- PATCH: เจอมอนรอบๆ ระหว่างขุด -> ถืออาวุธ (Hotbar 2) ตีมอนให้ตาย แล้วถือพิกแอกซ์ (Hotbar 1) กลับมาขุดต่อ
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
            elseif os.clock() - tStart > 30 then
                arrived = true -- เข้าไม่ถึงจุดคริใน 30 วิ: ลงมือขุดตรงตำแหน่งปัจจุบันแทน ไม่ค้างบินวน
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
                if decision == "skip" then
                    skipForSeconds(CFG.oreSkipSeconds, "recheck", oreText)
                    skipFor = CFG.oreSkipSeconds
                    break
                end
                -- ยังอ่านแร่ไม่ได้: ขุดต่อไป ไม่ข้าม
            end

            local hp = readRockHP(rock)
            -- PATCH: เลือดหินหมด -> ออกจากลูปทันที ไม่ตีต่อ
            if hp and hp <= 0 then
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
                elseif os.clock() - lastDrop > CFG.stuckSeconds then
                    break
                end
            end
            setStatus(line)

            doHit()
            task.wait(CFG.hitDelay)
        end
    end
    critFn = nil

    -- เลือดหมด: ข้ามก้อนนี้เลยแล้วคืน true (ลูปหลักสแกนใหม่ทันทีไปก้อนถัดไป)
    -- findRock จะเห็น HP เป็น 0 และข้ามก้อนนี้ 30 วิ ไม่กลับมาเลือกซ้ำ
    if finished then
        skipped[rock] = os.clock() + 30
        return true
    end

    local gone = not rock:IsDescendantOf(workspace)
    if not gone then skipForSeconds(skipFor, "loop-end", oreText) end
    return gone
end

-- ขายแร่ผ่าน remote: อ่านรายการจริงจาก Stash.SellPick แล้วส่ง SellAnywhere({ [ชื่อแร่]=จำนวน })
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
    local function countOf(o)
        for _, k in ipairs({ "Amount", "Count", "Quantity", "Qty", "Stack", "Num" }) do
            local v = tonumber(o:GetAttribute(k))
            if v and v >= 1 then return math.floor(v) end
        end
        for _, c in ipairs(o:GetChildren()) do
            if c:IsA("ValueBase") then local v = tonumber(c.Value); if v and v >= 1 then return math.floor(v) end end
        end
        return 1
    end
    -- กองแร่จริงคือใบ GuiButton ที่ชื่อตรงเป๊ะกับ key ใน oreRarity เท่านั้น
    -- กล่องห่อรอบนอกทิ้งไป กันนับซ้ำและกันชื่อระบบหลุดเข้า SellAnywhere
    local function scan(o, depth)
        if depth > 8 then return end
        if o:IsA("GuiButton") then
            local attrs = o:GetAttributes()
            local oreName = attrs.Name or attrs.OreName or attrs.Ore or o.Name
            local name = oreName and cleanOreName(oreName)
            if name and name ~= "" and oreRarity[name] then
                local rarity = oreRarity[name]
                seenSellRarities[rarity] = true
                table.insert(sellItemCache, {
                    name = name, rarity = rarity, fav = isFav(o), count = countOf(o),
                })
                return -- ใบนี้คือกองแล้ว ไม่เดินลูกต่อ กันนับซ้ำ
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
    for _, it in ipairs(items) do
        -- ชื่อแร่ตรงเป๊ะกับ oreRarity แล้วตั้งแต่ตอนเก็บ ไม่ใช่ Fav และ rarity อยู่ในรายการที่เลือก
        if it.rarity and selectedSellRarities[it.rarity] and not it.fav then
            local n = math.max(1, math.floor(tonumber(it.count) or 1))
            sellMap[it.name] = (sellMap[it.name] or 0) + n
            total = total + n
            table.insert(detail, { name = it.name, rarity = it.rarity, fav = it.fav, count = n })
        end
    end
    if total == 0 then setStatus(L("noSellItems")) return end
    local okRemote, remote = pcall(getRemote, "InventoryService", "SellAnywhere")
    if not okRemote or not remote then
        print("[ForgeMS][SellAbort] SellAnywhere remote not found")
        setStatus(L("sellUiMissing")) return
    end
    setStatus(L("selling"))
    for idx, d in ipairs(detail) do
        print(("[ForgeMS][SellAnywhere] #%d name=%s rarity=%s fav=%s count=%d"):format(idx, tostring(d.name), tostring(d.rarity), tostring(d.fav), d.count))
    end
    local ok, err = pcall(function() return remote:InvokeServer(sellMap) end)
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

local function startMining()
    if CFG.mining then return end
    CFG.mining = true
    refreshUI()
    task.spawn(function()
        while alive and CFG.mining do
          -- กันเธรดลูปตายจาก error ก้อนเดียว: พังแล้วพิมพ์แล้วเริ่มรอบใหม่ ห้ามค้างนิ่งถาวร
          local ok, err = pcall(function()
            local tool = ensureModeTool()
            if not tool then
                setStatus(L(CFG.mode == "mob" and "noWeapon" or "noTool"))
                task.wait(1)
            elseif CFG.mode == "mob" then
                scanMonsters()
                local mob = findMonster()
                if not mob then
                    setStatus(L("noMob"))
                    lastMobScan = 0
                    task.wait(1)
                else
                    attackMonster(mob)
                end
            else
                scanRocks()
                local rock = findRock()
                if not rock then
                    setStatus(L("noRock"))
                    lastScan = 0
                    task.wait(2)
                else
                    local done = mineRock(rock, tool)
                    trySellOres()
                    if done then lastScan = 0 end -- ก้อนจบแล้ว: สแกนใหม่ทันที ไปก้อนถัดไป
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

local function rebuildOreList()
    collectOres() -- สแกนหินสดก่อนแสดง เพื่อให้เห็นแร่แม้ยังไม่ได้เริ่มขุด / scan fresh rocks first so ores appear before mining starts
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
    -- รวมชื่อด้วย key ที่ตัดช่องว่างแล้ว กันชื่อซ้ำแบบ Thunder Core / "Thunder Core\n" ขึ้นสองแถว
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
    collectSellItems() -- อ่าน rarity สดจากหน้าขายในเกม / read fresh rarities from the in-game sell UI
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
        -- ปิดแผงรายชื่อที่เปิดอยู่ทั้งหมด/ close every open picker panel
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
        mobFrame.Visible = not mobFrame.Visible
        if mobFrame.Visible then rebuildMobList() end
        refreshUI()
    end)
    mobFrame = makePanel(body, 21)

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
        oreT.Text, oreD.Text = L("cardOre"), L("cardOreDesc")
        skipT.Text, skipD.Text = L("cardSkip"), L("cardSkipDesc")
        sellT.Text, sellD.Text = L("cardSell"), L("cardSellDesc")
        rarityT.Text, rarityD.Text = L("cardRarity"), L("cardRarityDesc")
        critT.Text, critD.Text = L("cardCrit"), L("cardCritDesc")
        speedT.Text, speedD.Text = L("cardSpeed"), L("cardSpeedDesc")
        langT.Text, langD.Text = L("cardLang"), L("cardLangDesc")
        zoneCard.Visible = not mobMode
        oreCard.Visible = not mobMode
        skipCard.Visible = not mobMode
        sellCard.Visible = not mobMode
        rarityCard.Visible = not mobMode
        critCard.Visible = not mobMode
        mobCard.Visible = mobMode
        if mobMode then zoneFrame.Visible = false; oreFrame.Visible = false; if skipFrame then skipFrame.Visible = false end; if rarityFrame then rarityFrame.Visible = false end else mobFrame.Visible = false end
        zoneBtn.Text = zoneSummary() .. (zoneFrame.Visible and "  v" or "  >")
        mobBtn.Text = mobSummary() .. (mobFrame.Visible and "  v" or "  >")
        oreBtn.Text = oreSummary() .. (oreFrame.Visible and "  v" or "  >")
        if skipFrame then skipBtn.Text = skipSummary() .. (skipFrame.Visible and "  v" or "  >") end
        if rarityFrame then rarityBtn.Text = raritySummary() .. (rarityFrame.Visible and "  v" or "  >") end
        setSell(CFG.autoSell)
        setCrit(CFG.hitCrit)
        speedLabel.Text = tostring(CFG.tweenSpeed)
        langBtn.Text = L("valLang") .. "  >"
        if showUiBtn then showUiBtn.Text = L("showUi") end
        startBtn.Text = CFG.mining and L("stop") or (mobMode and L("startMob") or L("start"))
        startBtn.BackgroundColor3 = CFG.mining and Color3.fromRGB(176, 52, 62) or accent
        if not CFG.mining and statusLabel.Text == "" then statusLabel.Text = L("idle") end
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
        releaseHover()
        if gui then gui:Destroy() end
    end,
}
