--[[
  The Forge | Mine Rock + Sell Ore   (v0.2 merged)
  ขุดหิน + ขายแร่ / mine rocks + sell ore

  หลักการ / How it works
  1) หาหินที่ใกล้ที่สุด -> บินไปหา -> ตีด้วย ToolService.ToolActivated จนเลือดหินหมด
  2) เลือดหินเป็น 0 / หินหาย = จบก้อนนั้น รอเกมลบหินก่อน แล้วบินไปก้อนถัดไปทันที
     (หินที่ HP=0 แต่เกมยังไม่ลบ จะไม่ถูกเลือกซ้ำ)
  3) ขาย: สคริปต์จำวิธีขายจากที่คุณกดขายเองในเกม 1 ครั้ง แล้วเล่นซ้ำให้
  4) ระหว่างขุด ถ้ามีมอนในระยะ จะหยุดขุดชั่วคราว ถืออาวุธ ตีมอนให้ตาย แล้วกลับไปขุดต่อ
     ยกเว้นมอนที่ชื่อซ้ำกับผู้เล่นใน Players และ "DPS Dummy"
  5) โหมดตีมอน: หามอนใน workspace.Living -> บินไปเหนือมอน -> ToolActivated("Weapon")
  6) ขายแร่: เลือกแร่ใน Stash.SellPick ตาม rarity ที่เลือก (ข้าม Fav) -> กดหน้าขาย MiscSell -> กดยืนยัน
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
    sellRarities = {}, -- rarity ที่จะขายในหน้าขายแร่ (ว่าง = ไม่ขาย)
    hitDelay     = 0.25,
    mineArg      = "Pickaxe",
    mode         = "mine", -- "mine" = ขุดหิน, "mob" = ตีมอน
    weaponArg    = "Weapon",
    monsterHeight = 3,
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
    debugCrit    = true,
    oreSkipSeconds = 300,
    debugOre     = true,
    debugRarityDump = true,
    rarityDumpDepth = 8,
    rarityDumpLimit = 400,
    ores = {},
    scanInterval = 5,
    areas = {},
}

local SELL_NAMES = { Sell = true, SellAnywhere = true, SellAllStash = true, SellMisc = true }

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
        learnSell = "ยังไม่รู้วิธีขาย: ไปกดขายเองในเกม 1 ครั้ง",
        learnedSell = "จำวิธีขายแล้ว",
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
        cardZone = "โซนที่จะขุด", cardZoneDesc = "เลือกได้หลายโซน ไม่เลือกเลย = ทุกโซน ตัวเลข = (หินที่มี/จุดเกิด)",
        cardMob = "มอนที่จะตี", cardMobDesc = "ชื่อซ้ำรวมเป็นรายการเดียว ไม่เลือกเลย = ทุกตัว ตัวเลข = จำนวนที่เจอ",
        cardSell = "ขายออโต้", cardSellDesc = "ขายแร่ผ่านหน้าขายในเกมตาม rarity ที่เลือกด้านล่าง ตัวที่ติด Fav จะไม่ถูกขาย",
        cardRarity = "Rarity ที่จะขาย", cardRarityDesc = "เลือกได้หลาย rarity จากในเกม ไม่เลือกเลย = ไม่ขายแร่ ตัวที่ติด Fav ไม่ขายเสมอ",
        rarityNone = "ไม่ขาย (ยังไม่เลือก)", allRaritiesBtn = "ล้าง rarity ที่เลือก", refreshRarities = "รีเฟรชรายชื่อ rarity",
        searchPlaceholder = "ค้นหา...", searchNone = "ไม่พบรายการที่ตรงกับการค้นหา",
        cardSpeed = "ความเร็วบิน", cardSpeedDesc = "studs ต่อวินาที ปรับได้ 1-100 ยิ่งสูงยิ่งเสี่ยงโดนเตะ",
        cardLang = "ภาษา", cardLangDesc = "สลับภาษาของเมนู ไทย / English", valLang = "ไทย",
        cardOre = "แร่ที่ต้องการ", cardOreDesc = "ข้ามหินที่ไม่มีแร่ที่เลือก ไม่เลือกเลย = ขุดทุกหิน รายชื่อเพิ่มเองเมื่อสคริปต์เห็นแร่ใหม่",
        oreAll = "ทุกแร่", allOresBtn = "ทุกแร่ (ล้างที่เลือก)", refreshOres = "รีเฟรชรายชื่อแร่",
        cardCrit = "ตีติดคริ", cardCritDesc = "ไปยืนหน้าจุดคริ (RockCritical) ของหินแล้วหันเข้าหา ให้การขุดโดน part นั้น",
        showUi = "เปิดเมนู (Ctrl)",
        selling = "กำลังขายแร่...", noSellItems = "ไม่มีแร่ตาม rarity ที่เลือก (ข้าม Fav)",
        sellUiMissing = "ไม่พบหน้าขายแร่ในเกม", sellConfirmMissing = "ไม่พบปุ่มยืนยันขาย",
        sold = "ขายแล้ว",
        dumpRarity = "พิมพ์โครงสร้าง rarity (ดู console)",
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
        learnSell = "Sell not learned: sell once manually in-game",
        learnedSell = "Sell learned",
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
        cardZone = "Target zones", cardZoneDesc = "Pick one or more zones, none = all zones. Number = (rocks alive/spawn points)",
        cardMob = "Target mobs", cardMobDesc = "Same names are merged into one entry, none = all. Number = how many found",
        cardSell = "Auto sell", cardSellDesc = "Sells ores in the game sell UI by the rarities selected below. Favourited ores are never sold",
        cardRarity = "Rarities to sell", cardRarityDesc = "Pick one or more rarities from the game, none = sell nothing. Favourited ores are never sold",
        rarityNone = "Sell none (not picked)", allRaritiesBtn = "Clear selected rarities", refreshRarities = "Refresh rarity list",
        searchPlaceholder = "Search...", searchNone = "No matching items",
        cardSpeed = "Fly speed", cardSpeedDesc = "Studs per second, 1-100. Higher = more risk of a kick",
        cardLang = "Language", cardLangDesc = "Switch the menu language: ไทย / English", valLang = "English",
        cardOre = "Wanted ores", cardOreDesc = "Skips rocks without a selected ore, none = mine every rock. The list grows as new ores are seen",
        oreAll = "All ores", allOresBtn = "All ores (clear selection)", refreshOres = "Refresh ore list",
        cardCrit = "Hit crits", cardCritDesc = "Stands in front of the rock's critical spot (RockCritical) and faces it so the hit lands on that part",
        showUi = "Show UI (Ctrl)",
        selling = "Selling ores...", noSellItems = "No ores for the selected rarities (Fav skipped)",
        sellUiMissing = "Sell UI not found in game", sellConfirmMissing = "Confirm sell button not found",
        sold = "Sold",
        dumpRarity = "Dump rarity structure (see console)",
    },
}
local function L(key) return TEXT[CFG.lang][key] end

------------------------------------------------------------
-- 3) state / helpers
------------------------------------------------------------
local alive        = true
local skipped      = {}
local rockCache    = {}
local lastScan     = 0
local lastSell     = 0
local hoverCF      = nil
local critFn       = nil
local hoverConn    = nil
local charConn     = nil
local hideConn     = nil
local uiHidden     = false
local sellCall     = nil
local gui, statusLabel, startBtn, sellBtn, langBtn, speedLabel, zoneBtn, zoneFrame, tabRockBtn, tabMobBtn, modeAccent, modeSubtitle, mobBtn, mobFrame, oreBtn, oreFrame, mainFrame, showUiBtn, rarityBtn, rarityFrame
local dropdownSearch = {zone="", ore="", mob="", rarity=""}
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
-- 4) จำวิธีขายจาก remote ที่เกมเรียกเอง
------------------------------------------------------------
if not genv.__ForgeHookInstalled then
    genv.__ForgeHookInstalled = true
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local handler = genv.__ForgeNamecall
        if handler and getnamecallmethod() == "InvokeServer" and not checkcaller() then
            pcall(handler, self, ...)
        end
        return oldNamecall(self, ...)
    end))
end

genv.__ForgeNamecall = function(self, ...)
    if not alive then return end
    if typeof(self) == "Instance" and self.ClassName == "RemoteFunction" then
        local rf  = self.Parent
        local svc = rf and rf.Parent
        if svc and svc.Name == "InventoryService" and SELL_NAMES[self.Name] then
            sellCall = { remote = self, args = table.pack(...) }
            setStatus(L("learnedSell"))
        end
    end
end

------------------------------------------------------------
-- 5) เดินทาง / movement + ถือเครื่องมือ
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
    if not part then return end
    startHover()
    if not hoverCF then return end
    local goal = part.Position + Vector3.new(0, 4, 0)
    while alive and CFG.mining and hoverCF do
        local dt = RunService.Heartbeat:Wait()
        if not hoverCF then return end
        if stepToward(goal, dt) then return end
    end
end
------------------------------------------------------------
-- 6) หาหิน / find rocks
------------------------------------------------------------
local selectedAreas = {}
for _, n in ipairs(CFG.areas) do selectedAreas[n] = true end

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
local seenOres = {}
local oreRarity = {} -- ชื่อแร่ -> ระดับแร่ อ่านจากใต้ Ore ของหินโดยตรง (Attribute/Value/ชื่อ Rarity)
local dumpedOre = {}

local function oreSummary()
    local n, only = 0, nil
    for k in pairs(selectedOres) do n = n + 1; only = k end
    if n == 0 then return L("oreAll") end
    if n == 1 then return only end
    return n .. " " .. L("kinds")
end

-- dump ลูกทุกชั้นใต้ Ore เพื่อdebug แร่ใหม่ / dump every descendant under Ore for new-ore debugging
local function dumpOre(rock, obj)
    if not CFG.debugOre or dumpedOre[rock.Name] then return end
    dumpedOre[rock.Name] = true
    local tree = {}
    local function edge(o, indent)
        local v = o:IsA("ValueBase") and ("=" .. tostring(o.Value)) or ""
        table.insert(tree, indent .. o.Name .. ":" .. o.ClassName .. v)
        for _, c in ipairs(o:GetChildren()) do edge(c, indent .. "  ") end
    end
    edge(obj, "")
    local attrs = {}
    for k, v in pairs(obj:GetAttributes()) do table.insert(attrs, k .. "=" .. tostring(v)) end
    local own = obj:IsA("ValueBase") and ("=" .. tostring(obj.Value)) or ""
    local rr = {}
    for k3, v3 in pairs(obj:GetAttributes()) do table.insert(rr, k3 .. "=" .. tostring(v3)) end
    local rn = obj:FindFirstChild("Rarity", true)
    local rtxt = ""
    if rn then
        local rv = rn:IsA("ValueBase") and tostring(rn.Value) or tostring(rn.Name)
        rtxt = " | RarityChild=" .. rn.ClassName .. ":" .. rv
    end
    print(("[ForgeMS] Ore of %s -> %s%s | tree: %s | attrs: %s%s"):format(
        rock.Name, obj.ClassName, own, table.concat(tree, "\n"), table.concat(attrs, ", "), rtxt))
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
    dumpOre(rock, obj)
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
        if type(n) == "string" and n ~= "" then names[n] = true; any = true end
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
    for n in pairs(names) do seenOres[n] = true end
    return names
end

-- สแกนหินทุกก้อนที่เห็นตอนนี้เพื่อเติม seenOres (ใช้เปิด/รีเฟรชรายการแร่)
-- กริดที่ไม่ใช้: Aurelia Hall / Tower of Hell / Void (ชื่อเต็มลงท้าย Grid เหมือนกัน คนละโซน)
local EXCLUDE_ORE_GRIDS = {
    ["Ores:Aurelia Hall Grid"] = true,
    ["Ores:Tower of Hell Grid"] = true,
    ["Ores:Void Grid"] = true,
}
local IGNORE_MENU_ORE_NAMES = { Frame = true, List = true, Index = true, Menus = true, Menu = true, UIListLayout = true, UIPadding = true, UICorner = true, UIStroke = true, UIGradient = true, ImageLabel = true, ImageButton = true, TextButton = true, TextLabel = true, ScrollingFrame = true }

local function collectOreName(inst, add)
    -- ชื่อแร่จริงอาจอยู่ Text ของ TextLabel/TextButton ใต้ช่อง หรือใน Attribute
    if inst:IsA("TextLabel") or inst:IsA("TextButton") then
        local t = inst.Text
        -- ตัดหัวข้อ/ปุ่มระบบของกริดที่จะโผล่ในรายการโดยไม่จำเป็น
        if type(t) == "string" and t ~= "" and not IGNORE_MENU_ORE_NAMES[t] then add(t) end
    end
    for k, v in pairs(inst:GetAttributes()) do
        if type(v) == "string" and k ~= "Type" and k ~= "Rarity" then add(v) end
    end
    if inst:IsA("ValueBase") then
        local v = inst.Value
        if type(v) == "string" and v ~= "" then add(v)
        elseif typeof(v) == "Instance" then add(v.Name) end
    end
    if inst:GetAttribute("OreName") then add(tostring(inst:GetAttribute("OreName"))) end
end

-- อ่านชื่อแร่จาก PlayerGui.Menu...Index.List: ดึงทุกตัวที่ชื่อลงท้ายด้วย Grid ยกเว้น 3 กริดใน EXCLUDE_ORE_GRIDS
-- ใช้ lp แทนชื่อผู้เล่นใน path เพื่อให้ใช้กับไอดีอื่นได้
-- read ore names from every *Grid child under PlayerGui.Menu...Index.List, except the three excluded grids (via lp)
local function collectMenuOres()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    local menu = pg and pg:FindFirstChild("Menu")
    menu = menu and menu:FindFirstChild("Frame")
    menu = menu and menu:FindFirstChild("Frame")
    menu = menu and menu:FindFirstChild("Menus")
    menu = menu and menu:FindFirstChild("Index")
    menu = menu and menu:FindFirstChild("List")
    if not menu then return end
    local function add(n)
        if type(n) == "string" and n ~= "" then seenOres[n] = true end
    end
    for _, grid in ipairs(menu:GetChildren()) do
        if grid.Name:sub(-4) == "Grid" and not EXCLUDE_ORE_GRIDS[grid.Name] then
            local function walk(o)
                collectOreName(o, add)
                for _, c in ipairs(o:GetChildren()) do walk(c) end
            end
            walk(grid)
        end
    end
end

local function collectOres()
    collectMenuOres() -- อ่านชื่อแร่จากกริดในเมนู Index ก่อน / read names from the Index grids first
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if not rocksRoot then return end
    for _, area in ipairs(rocksRoot:GetChildren()) do
        for _, spawnLoc in ipairs(area:GetChildren()) do
            for _, rock in ipairs(spawnLoc:GetChildren()) do
                if rock:IsA("Model") or rock:IsA("BasePart") then
                    readRockOres(rock)
                end
            end
        end
    end
end

local function oreDecision(rock)
    local ores = readRockOres(rock)
    if not ores then return "unknown", "" end
    local list = {}
    for n in pairs(ores) do table.insert(list, n) end
    table.sort(list)
    local text = table.concat(list, ", ")
    if next(selectedOres) == nil then return "keep", text end
    for n in pairs(ores) do
        if selectedOres[n] then return "keep", text end
    end
    return "skip", text
end

-- ===== จุดคริของหิน / the rock's critical spot =====
local dumpedCrit = {}
local function dumpCrit(rock, obj)
    if not CFG.debugCrit or dumpedCrit[rock.Name] then return end
    dumpedCrit[rock.Name] = true
    local extra = ""
    if obj:IsA("BasePart") then
        extra = (" Position=%s Transparency=%s"):format(tostring(obj.Position), tostring(obj.Transparency))
    end
    local kids = {}
    for _, c in ipairs(obj:GetChildren()) do table.insert(kids, c.Name .. ":" .. c.ClassName) end
    print(("[ForgeMS] RockCritical of %s -> %s%s | children: %s"):format(
        rock.Name, obj.ClassName, extra, table.concat(kids, ", ")))
end

local function readCritPos(rock)
    local obj = rock:FindFirstChild("RockCritical")
    if not obj then return nil end
    dumpCrit(rock, obj)
    if obj:IsA("BasePart") then return obj.Position end
    if obj:IsA("Attachment") then return obj.WorldPosition end
    if obj:IsA("Model") then return obj:GetPivot().Position end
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
        local root = hrp()
        local from = (hoverCF and hoverCF.Position) or (root and root.Position)
        if from then out = Vector3.new(from.X - cpos.X, 0, from.Z - cpos.Z) end
    end
    if out.Magnitude < 0.01 then out = Vector3.new(0, 0, 1) end
    return Vector3.new(cpos.X, cpos.Y + CFG.critHeight, cpos.Z) + out.Unit * CFG.critDistance
end


local function scanRocks()
    if os.clock() - lastScan < CFG.scanInterval then return end
    lastScan = os.clock()
    rockCache = {}
    -- CometRocks มาก่อนเสมอ: เก็บแยกไว้หัวคิว ไม่สนระยะและไม่สนโซนที่เลือก
    local cometRoot = workspace:FindFirstChild("CometRocks")
    if cometRoot then
        local function addCometDescendants(node)
            for _, c in ipairs(node:GetChildren()) do
                if c:IsA("Model") or c:IsA("BasePart") then
                    table.insert(rockCache, c)
                    readRockOres(c)
                end
                addCometDescendants(c)
            end
        end
        addCometDescendants(cometRoot)
        -- กรณีหินอยู่ใต้ CometRocks โดยตรงเป็น BasePart/Model เองก็เก็บด้วย (กันพลาด)
        if cometRoot:IsA("Model") or cometRoot:IsA("BasePart") then
            table.insert(rockCache, cometRoot)
        end
    end
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if not rocksRoot then return end
    for _, area in ipairs(rocksRoot:GetChildren()) do
        if areaAllowed(area.Name) then
            for _, spawnLoc in ipairs(area:GetChildren()) do
                for _, rock in ipairs(spawnLoc:GetChildren()) do
                    if rock:IsA("Model") or rock:IsA("BasePart") then
                        table.insert(rockCache, rock)
                        readRockOres(rock)
                    end
                end
            end
        end
    end
end

-- ข้ามหินที่ HP เป็น 0 เสมอ (PATCH: หินเลือดหมดแต่เกมยังไม่ลบ จะไม่ถูกเลือกซ้ำ)
local function findRock()
    local root = hrp()
    if not root then return nil end
    local best, bestDist = nil, math.huge
    for _, r in ipairs(rockCache) do
        if r:IsDescendantOf(workspace) and (skipped[r] or 0) < os.clock() then
            local hp = readRockHP and readRockHP(r)
            if hp and hp <= 0 then
                skipped[r] = os.clock() + 30
            else
                local p = rockPart(r)
                if p then
                    local d = (p.Position - root.Position).Magnitude
                    if d < bestDist then best, bestDist = r, d end
                end
            end
        end
    end
    return best
end

------------------------------------------------------------
-- 6b) มอนสเตอร์ใน workspace.Living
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
                    local d = (monsterPart(m).Position - root.Position).Magnitude
                    if d < bestDist then best, bestDist = m, d end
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
        stepToward(part.Position + Vector3.new(0, CFG.monsterHeight, 0), dt)
    end
    hitting = false
    if monsterAlive(m) then skipped[m] = os.clock() + 30 end
end
------------------------------------------------------------
-- 7) ตี + ขาย / hit + sell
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

    local decision, oreText = oreDecision(rock)
    if decision == "skip" then
        skipped[rock] = os.clock() + CFG.oreSkipSeconds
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
            else
                ready = false
            end
        end

        if not ready then
            if os.clock() - tStart > 30 then break end
            RunService.Heartbeat:Wait()
        else
            if decision == "unknown" then
                decision, oreText = oreDecision(rock)
                if decision == "skip" then
                    skipFor = CFG.oreSkipSeconds
                    break
                end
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
    if not gone then skipped[rock] = os.clock() + skipFor end
    return gone
end

local function trySell()
    if not CFG.autoSell then return end
    if not sellCall then setStatus(L("learnSell")) return end
    if os.clock() - lastSell < CFG.sellInterval then return end
    lastSell = os.clock()
    pcall(function()
        sellCall.remote:InvokeServer(table.unpack(sellCall.args, 1, sellCall.args.n))
    end)
    setStatus(L("sold"))
end

-- ขายแร่ผ่านหน้าขายในเกม: Stash.SellPick -> MiscSell.Accept -> ยืนยัน Yes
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

local function fmtVal(v)
    local t = type(v)
    if t == "string" then
        if #v > 120 then v = v:sub(1, 120) .. "...[len=" .. #v .. "]" end
        return ("%q"):format(v)
    elseif t == "boolean" or t == "number" then
        return tostring(v)
    elseif t == "Instance" then
        return "<" .. v.ClassName .. " " .. v.Name .. ">"
    elseif t == "Color3" or t == "UDim2" or t == "Vector3" or t == "EnumItem" then
        return tostring(v)
    end
    return "<" .. t .. ">"
end

local function dumpAttrs(o, parts)
    local attrs = o:GetAttributes()
    local keys = {}
    for k in pairs(attrs) do keys[#keys + 1] = k end
    table.sort(keys)
    for _, k in ipairs(keys) do
        parts[#parts + 1] = " @" .. k .. "=" .. fmtVal(attrs[k])
    end
    if o:IsA("StringValue") or o:IsA("ObjectValue") or o:IsA("BoolValue") or o:IsA("NumberValue") or o:IsA("IntValue") then
        local ok, val = pcall(function() return o.Value end)
        if ok then parts[#parts + 1] = " Value=" .. fmtVal(val) end
    end
    if o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox") then
        parts[#parts + 1] = " Text=" .. fmtVal(o.Text or "")
        if o:IsA("TextButton") then
            parts[#parts + 1] = " AutoButtonColor=" .. tostring(o.AutoButtonColor)
        end
    end
    if o:IsA("GuiObject") then
        parts[#parts + 1] = " Vis=" .. tostring(o.Visible) .. " AbsPos=(" .. tostring(o.AbsolutePosition) .. ") AbsSize=(" .. tostring(o.AbsoluteSize) .. ")"
    end
    if o:IsA("ImageLabel") or o:IsA("ImageButton") then
        parts[#parts + 1] = " Image=" .. fmtVal(o.Image or "")
    end
end

local function dumpTree(root, title, maxDepth, maxLines)
    if not CFG.debugRarityDump then return 0 end
    maxDepth = maxDepth or CFG.rarityDumpDepth or 8
    maxLines = maxLines or CFG.rarityDumpLimit or 400
    print("[ForgeMS][RarityDump] ===== " .. title .. " =====")
    if not root then
        print("[ForgeMS][RarityDump] " .. title .. ": <nil root - path not found>")
        return 0
    end
    print("[ForgeMS][RarityDump] ROOT " .. root.ClassName .. " :: " .. root.Name .. " FullName=" .. root:GetFullName())
    local count = 0
    local function walk(o, depth, prefix)
        if count >= maxLines then return end
        if depth > maxDepth then return end
        count = count + 1
        local parts = {}
        dumpAttrs(o, parts)
        print("[ForgeMS][RarityDump] " .. prefix .. string.rep("  ", depth) .. o.ClassName .. " :: " .. o.Name .. table.concat(parts))
        local kids = o:GetChildren()
        for i, c in ipairs(kids) do
            local branch = (i < #kids) and "|   " or "`--- "
            walk(c, depth + 1, prefix .. branch)
            if count >= maxLines then return end
        end
    end
    walk(root, 0, "")
    if count >= maxLines then
        print("[ForgeMS][RarityDump] ... TRUNCATED at " .. maxLines .. " lines (raise CFG.rarityDumpLimit)")
    end
    print("[ForgeMS][RarityDump] " .. title .. ": dumped " .. count .. " nodes, depth<=" .. maxDepth)
    return count
end

local function dumpRarityStructures()
    print("[ForgeMS][RarityDump] ######## DUMP START ########")
    print("[ForgeMS][RarityDump] LocalPlayer=" .. lp.Name .. " PlaceId=" .. tostring(game.PlaceId))
    dumpTree(stashSellPick(), "Stash.SellPick", CFG.rarityDumpDepth, CFG.rarityDumpLimit)
    print("[ForgeMS][RarityDump] ######## DUMP END ########")
end

local function findByPath(root, ...)
    local cur = root
    for i = 1, select("#", ...) do
        local name = select(i, ...)
        if not cur then return nil end
        cur = cur:FindFirstChild(name)
    end
    return cur
end

local function instVisible(inst)
    local cur = inst
    while cur and not cur:IsA("ScreenGui") do
        if cur:IsA("GuiObject") and not cur.Visible then return false end
        cur = cur.Parent
    end
    return true
end

local function fireGuiButton(btn)
    if not btn then return false end
    if firesignal then
        pcall(function() firesignal(btn.MouseButton1Click) end)
        return true
    end
    if btn:IsA("GuiButton") then
        pcall(function() btn.Activated:Fire() end)
        return true
    end
    return false
end

local function pressGui(inst)
    if not inst then return false end
    local cur = inst
    while cur and not cur:IsA("GuiButton") and not cur:IsA("ScreenGui") do
        cur = cur.Parent
    end
    local target = (cur and cur:IsA("GuiButton")) and cur or inst
    return fireGuiButton(target)
end

local function pressPath(root, ...)
    return pressGui(findByPath(root, ...))
end

local function collectSellItems()
    sellItemCache = {}
    local pick = stashSellPick()
    if not pick then return sellItemCache end
    for _, r in pairs(oreRarity) do seenSellRarities[r] = true end
    local function isFav(o)
        for k, v in pairs(o:GetAttributes()) do
            local lk = k:lower()
            if lk:find("fav") and v ~= false and v ~= nil and v ~= "" then return true end
        end
        for _, name in ipairs({ "Fav", "Favorite", "Favourited", "Favorited" }) do
            local c = o:FindFirstChild(name)
            if c and c:IsA("ValueBase") and c.Value == true then return true end
        end
        return false
    end
    local function scan(o, depth)
        if depth > 8 then return end
        local rowBtn = o:IsA("GuiButton")
        local hasChildren = #o:GetChildren() > 0
        if rowBtn or hasChildren then
            local attrs = o:GetAttributes()
            local oreName = attrs.Name or attrs.OreName or o.Name
            -- ระดับแร่แหล่งเดียวที่ยืนยันแล้ว: oreRarity อ่านจากใต้ Ore ของหินตอนสแกนหิน
            local rarity = oreRarity[oreName]
            if rarity then seenSellRarities[rarity] = true end
            if CFG.debugRarityDump and rowBtn then
                local parts = {}
                dumpAttrs(o, parts)
                print("[ForgeMS][RarityDumpItem] " .. o.ClassName .. " :: " .. o.Name ..
                    " | oreName=" .. tostring(oreName) ..
                    " | rarity=" .. tostring(rarity) ..
                    " | isGuiButton=true | kids=" .. #o:GetChildren() ..
                    table.concat(parts))
            end
            table.insert(sellItemCache, {
                inst = o, button = rowBtn and o or nil, name = oreName,
                rarity = rarity, fav = isFav(o), attrs = attrs,
            })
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
    local targets = {}
    for _, it in ipairs(items) do
        if it.rarity and selectedSellRarities[it.rarity] and not it.fav then
            table.insert(targets, it)
        end
    end
    if #targets == 0 then setStatus(L("noSellItems")) return end
    setStatus(L("selling"))
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    -- ห้ามใช้ SelectAll เด็ดขาด: จะเลือกทุกชิ้นรวม Fav ที่กรองไม่ได้
    -- กดเฉพาะ targets ที่ผ่าน rarity ที่เลือกและไม่ใช่ Fav เท่านั้น ถ้าไม่มีให้หยุดขายด้านบนแล้ว
    pressPath(pg, "Menu", "Frame", "Frame", "Menus", "Stash", "SellPick", "Frame", "Title")
    task.wait(0.6)
    pressPath(pg, "Sell", "MiscSell", "Frame", "TabBar", "Tabs", "Ore", "HoverLight")
    task.wait(0.35)
    for _, it in ipairs(targets) do
        if it.button then pressGui(it.button) end
        task.wait(0.05)
    end
    task.wait(0.35)
    pressPath(pg, "Sell", "MiscSell", "Frame", "Accept", "Frame", "Title")
    task.wait(0.35)
    local yesBtn = findByPath(pg, "Sell", "MiscSell", "Frame", "YesNo", "Frame", "Buttons", "Yes", "TextLabel")
    if not yesBtn or not instVisible(yesBtn) then setStatus(L("sellConfirmMissing")) return end
    pressGui(yesBtn)
    setStatus(L("sold"))
end

------------------------------------------------------------
-- 8) ลูปหลัก / main loop
------------------------------------------------------------
local refreshUI

local function startMining()
    if CFG.mining then return end
    CFG.mining = true
    refreshUI()
    task.spawn(function()
        while alive and CFG.mining do
            -- มือว่างหรือถือผิดชิ้น: กด Hotbar ตามโหมดก่อน (ขุด=1, มอน=2) แล้วเริ่มงานต่อทันที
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
                    trySell()
                    trySellOres()
                    if done then lastScan = 0 end -- ก้อนจบแล้ว: สแกนใหม่ทันที ไปก้อนถัดไป
                end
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
-- 9) เมนู / menu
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

local function areaCount(area)
    local live, total = 0, 0
    for _, spawnLoc in ipairs(area:GetChildren()) do
        total = total + 1
        if #spawnLoc:GetChildren() > 0 then live = live + 1 end
    end
    return live, total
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
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if not rocksRoot then return end
    local areas = rocksRoot:GetChildren()
    table.sort(areas, function(a, b) return a.Name < b.Name end)
    local shownZones = 0
    for _, area in ipairs(areas) do
        local name = area.Name
        if searchMatches("zone", name) then
        shownZones = shownZones + 1
        local live, total = areaCount(area)
        addRow(("%s (%d/%d)"):format(name, live, total), selectedAreas[name] == true, function()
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
        refreshUI(); rebuildOreList()
    end)
    addPickerRow(oreFrame, L("refreshOres"), false, function() rebuildOreList() end)
    local names, seen = {}, {}
    for name in pairs(seenOres) do table.insert(names, name); seen[name] = true end
    for name in pairs(selectedOres) do
        if not seen[name] then table.insert(names, name) end
    end
    table.sort(names)
    local shownOres = 0
    for _, name in ipairs(names) do
        if searchMatches("ore", name) then
        shownOres = shownOres + 1
        addPickerRow(oreFrame, name, selectedOres[name] == true, function()
            if selectedOres[name] then selectedOres[name] = nil else selectedOres[name] = true end
            refreshUI(); rebuildOreList()
        end)
        end
    end
    if shownOres == 0 and dropdownSearch.ore ~= "" then addPickerRow(oreFrame, L("searchNone"), false, function() end) end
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
    addPickerRow(rarityFrame, L("dumpRarity"), false, function() dumpRarityStructures() end)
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
        setStatus(L("idle"))
        refreshUI()
    end

    tabRockBtn = makeTab(4, 206, function() switchMode("mine") end)
    tabMobBtn = makeTab(218, 206, function() switchMode("mob") end)

    local zoneCard, zoneT, zoneD = makeCard(body, 10)
    zoneBtn = makeDropdown(zoneCard, function()
        mobFrame.Visible = false
        oreFrame.Visible = false
        if rarityFrame then rarityFrame.Visible = false end
        zoneFrame.Visible = not zoneFrame.Visible
        if zoneFrame.Visible then rebuildZoneList() end
        refreshUI()
    end)
    zoneFrame = makePanel(body, 11)

    local oreCard, oreT, oreD = makeCard(body, 12)
    oreBtn = makeDropdown(oreCard, function()
        zoneFrame.Visible = false
        if rarityFrame then rarityFrame.Visible = false end
        oreFrame.Visible = not oreFrame.Visible
        if oreFrame.Visible then rebuildOreList() end
        refreshUI()
    end)
    oreFrame = makePanel(body, 13)

    local mobCard, mobT, mobD = makeCard(body, 20)
    mobBtn = makeDropdown(mobCard, function()
        zoneFrame.Visible = false
        oreFrame.Visible = false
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
        sellT.Text, sellD.Text = L("cardSell"), L("cardSellDesc")
        rarityT.Text, rarityD.Text = L("cardRarity"), L("cardRarityDesc")
        critT.Text, critD.Text = L("cardCrit"), L("cardCritDesc")
        speedT.Text, speedD.Text = L("cardSpeed"), L("cardSpeedDesc")
        langT.Text, langD.Text = L("cardLang"), L("cardLangDesc")
        zoneCard.Visible = not mobMode
        oreCard.Visible = not mobMode
        sellCard.Visible = not mobMode
        rarityCard.Visible = not mobMode
        critCard.Visible = not mobMode
        mobCard.Visible = mobMode
        if mobMode then zoneFrame.Visible = false; oreFrame.Visible = false; if rarityFrame then rarityFrame.Visible = false end else mobFrame.Visible = false end
        zoneBtn.Text = zoneSummary() .. (zoneFrame.Visible and "  v" or "  >")
        mobBtn.Text = mobSummary() .. (mobFrame.Visible and "  v" or "  >")
        oreBtn.Text = oreSummary() .. (oreFrame.Visible and "  v" or "  >")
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
-- 10) ปิดสคริปต์ / shutdown
------------------------------------------------------------
genv.__ForgeMS = {
    stop = function()
        alive = false
        CFG.mining = false
        genv.__ForgeNamecall = nil
        if hoverConn then hoverConn:Disconnect() end
        if charConn then charConn:Disconnect() end
        if hideConn then hideConn:Disconnect() end
        releaseHover()
        if gui then gui:Destroy() end
    end,
}
