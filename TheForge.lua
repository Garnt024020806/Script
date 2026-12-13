--[[
  The Forge | Mine Rock + Sell Ore   (v0.1)
  ขุดหิน + ขายแร่ / mine rocks + sell ore

  หลักการ / How it works
  1) หาหินที่ใกล้ที่สุด -> tween ไปหา -> ตีด้วย ToolService.ToolActivated จนหินหาย
     Find nearest rock -> tween to it -> hit it with ToolService.ToolActivated until it is gone
  2) ขาย: สคริปต์ "จำ" วิธีขายจากที่คุณกดขายเองในเกม 1 ครั้ง แล้วเล่นซ้ำให้
     Sell: the script LEARNS how to sell from one manual sell you do in-game, then replays it
     (เพราะยังไม่รู้ argument ของ remote ขาย จึงไม่เดา / sell remote args are unknown, so we do not guess)
  3) ตีหินด้วย ToolService.ToolActivated("Pickaxe") (ยืนยันแล้วจากผู้ใช้ / confirmed by the user)
     Mining uses ToolService.ToolActivated("Pickaxe")
  4) โหมดตีมอน: หามอนใน workspace.Living (รวมชื่อซ้ำ) -> บินไปเหนือมอน -> ToolActivated("Weapon")
     Monster mode: find monsters in workspace.Living (same names merged) -> fly above -> ToolActivated("Weapon")

  จุดที่แก้ได้ง่าย / Easy to edit: CONFIG ด้านล่าง (areas, tweenSpeed, sellInterval, ...)
]]

-- กันรันซ้ำ: ถ้ามีตัวเก่าอยู่ให้ปิดก่อน / stop the old copy if it is still running
local genv = (getgenv and getgenv()) or _G
if genv.__ForgeMS then pcall(genv.__ForgeMS.stop) end

if not game:IsLoaded() then game.Loaded:Wait() end

local Players      = game:GetService("Players")
local RS           = game:GetService("ReplicatedStorage")
local RunService   = game:GetService("RunService")
local lp           = Players.LocalPlayer

------------------------------------------------------------
-- 1) CONFIG  (แก้ตรงนี้ / edit here)
------------------------------------------------------------
local CFG = {
    lang         = "TH",   -- "TH" หรือ "EN" (กดปุ่มในเมนูสลับได้ / toggle in the menu)
    tweenSpeed   = 45,     -- 1-100 (studs/วินาที / studs per second)
    mining       = false,  -- สถานะเริ่ม/หยุด / running state
    autoSell     = true,   -- ขายอัตโนมัติ / auto sell
    sellInterval = 60,     -- ขายทุกกี่วินาที / seconds between sells
    hitDelay     = 0.25,   -- หน่วงระหว่างตี / delay between hits
    mineArg      = "Pickaxe", -- argument ของ ToolActivated ตอนขุด / arg sent to ToolActivated when mining
    mode         = "mine", -- "mine" = ขุดหิน, "mob" = ตีมอน (สลับได้ในเมนู / switch in the menu)
    weaponArg    = "Weapon", -- argument ของ ToolActivated ตอนตีมอน / arg sent when hitting monsters
    monsterHeight = 3,     -- ลอยเหนือมอนกี่ studs (ปรับถ้าตีไม่ถึง) / hover height above a monster (tune if out of reach)
    monsterTimeout = 30,   -- ตีมอนตัวเดียวนานสุดกี่วิ แล้วข้าม / max seconds on one monster
    monsterScanInterval = 1, -- สแกนมอนใหม่ทุกกี่วิ / seconds between monster scans
    -- ชื่อมอนเริ่มต้น (ว่าง = ทุกตัว) เช่น {"Zombie"} / initial monster names, empty = all
    monsters = {},
    rockTimeout  = 20,     -- ตีหินก้อนเดียวนานสุดกี่วิ แล้วข้าม / max seconds on one rock
    stuckSeconds = 6,      -- HP หินไม่ลดนานกี่วิ แล้วข้ามไปก้อนอื่น / skip a rock whose HP has not dropped for this long
    skipHPAbove  = 0,      -- ข้ามหินที่ HP สูงกว่าค่านี้ (0 = ปิด) / skip rocks with HP above this (0 = off)
    critDistance = 3,      -- ยืนห่างจากจุดคริกี่ studs (ปรับถ้าตีไม่โดน) / stand this many studs from the crit spot (tune if hits miss)
    critHeight   = 0,      -- ปรับความสูงที่ยืนเทียบกับจุดคริ / vertical offset from the crit spot
    hitCrit      = true,   -- ตีติดคริ: หันตัวละครเข้าหา <หิน>.RockCritical ตอนตี / face <rock>.RockCritical while hitting
    debugCrit    = true,   -- พิมพ์โครงสร้างของ RockCritical ลง console 1 ครั้งต่อชนิดหิน / print RockCritical's structure once per rock type
    oreSkipSeconds = 300,  -- หินที่ไม่มีแร่ที่ต้องการ ข้ามกี่วิ / seconds to ignore a rock that has no wanted ore
    debugOre     = true,   -- พิมพ์โครงสร้างของ <หิน>.Ore ลง console 1 ครั้งต่อชนิดหิน (ปิดได้เมื่อใช้งานได้แล้ว)
                           -- print the structure of <rock>.Ore to the console once per rock type (turn off when it works)
    -- แร่ที่ต้องการเริ่มต้น (ว่าง = ทุกแร่ ไม่ข้ามหินเลย) / initial wanted ores (empty = all, nothing skipped)
    ores = {},
    scanInterval = 5,      -- สแกนหาหินใหม่ทุกกี่วิ / seconds between rock scans
    -- โฟลเดอร์โซนใน workspace.Rocks ที่จะขุด เช่น {"I4_Bamboo_Outside_01"}
    -- ว่าง {} = ขุดทุกโซน / area folders inside workspace.Rocks to mine, empty = all areas
    areas = {},
}

-- remote ขายที่ยอมให้จำ / sell remotes we are allowed to learn (InventoryService)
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
        -- ข้อความบนการ์ดตั้งค่า / settings-card texts
        cardMode = "โหมดการทำงาน", cardModeDesc = "สลับระหว่างขุดหินกับตีมอน (ถ้ากำลังทำงานอยู่จะหยุดให้ก่อน)",
        valMine = "ขุดหิน", valMob = "ตีมอน",
        cardZone = "โซนที่จะขุด", cardZoneDesc = "เลือกได้หลายโซน ไม่เลือกเลย = ทุกโซน ตัวเลข = (หินที่มี/จุดเกิด)",
        cardMob = "มอนที่จะตี", cardMobDesc = "ชื่อซ้ำรวมเป็นรายการเดียว ไม่เลือกเลย = ทุกตัว ตัวเลข = จำนวนที่เจอ",
        cardSell = "ขายออโต้", cardSellDesc = "ขายตามเวลาด้วยวิธีที่จำจากการขายเอง (ไปกดขายเองในเกม 1 ครั้งก่อน)",
        cardSpeed = "ความเร็วบิน", cardSpeedDesc = "studs ต่อวินาที ปรับได้ 1-100 ยิ่งสูงยิ่งเสี่ยงโดนเตะ",
        cardLang = "ภาษา", cardLangDesc = "สลับภาษาของเมนู ไทย / English", valLang = "ไทย",
        cardOre = "แร่ที่ต้องการ", cardOreDesc = "ข้ามหินที่ไม่มีแร่ที่เลือก ไม่เลือกเลย = ขุดทุกหิน รายชื่อเพิ่มเองเมื่อสคริปต์เห็นแร่ใหม่",
        oreAll = "ทุกแร่", allOresBtn = "ทุกแร่ (ล้างที่เลือก)", refreshOres = "รีเฟรชรายชื่อแร่",
        cardCrit = "ตีติดคริ", cardCritDesc = "ไปยืนหน้าจุดคริ (RockCritical) ของหินแล้วหันเข้าหา ให้การขุดโดน part นั้น",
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
        learnSell = "Sell not learned: sell once manually in-game",
        learnedSell = "Sell learned",
        zone = "Zone: ", zoneAll = "All zones", zones = "zones",
        allZonesBtn = "All zones (clear selection)", refreshZones = "Refresh zone list",
        mob = "Mob: ", mobAll = "All mobs", kinds = "types",
        allMobsBtn = "All mobs (clear selection)", refreshMobs = "Refresh mob list",
        modeMine = "Mode: Mine rocks", modeMob = "Mode: Hit mobs", startMob = "Start hitting mobs",
        noMob = "No monster found, rescanning...", noWeapon = "Nothing in hand, equip your weapon first",
        attacking = "Hitting: ",
        -- settings-card texts
        cardMode = "Mode", cardModeDesc = "Switch between mining rocks and hitting mobs (stops the current job first)",
        valMine = "Mine rocks", valMob = "Hit mobs",
        cardZone = "Target zones", cardZoneDesc = "Pick one or more zones, none = all zones. Number = (rocks alive/spawn points)",
        cardMob = "Target mobs", cardMobDesc = "Same names are merged into one entry, none = all. Number = how many found",
        cardSell = "Auto sell", cardSellDesc = "Sells on a timer using the way you sold manually (sell once in-game first)",
        cardSpeed = "Fly speed", cardSpeedDesc = "Studs per second, 1-100. Higher = more risk of a kick",
        cardLang = "Language", cardLangDesc = "Switch the menu language: ไทย / English", valLang = "English",
        cardOre = "Wanted ores", cardOreDesc = "Skips rocks without a selected ore, none = mine every rock. The list grows as new ores are seen",
        oreAll = "All ores", allOresBtn = "All ores (clear selection)", refreshOres = "Refresh ore list",
        cardCrit = "Hit crits", cardCritDesc = "Stands in front of the rock's critical spot (RockCritical) and faces it so the hit lands on that part",
        sold = "Sold",
    },
}
local function L(key) return TEXT[CFG.lang][key] end

------------------------------------------------------------
-- 3) state / helpers
------------------------------------------------------------
local alive        = true   -- false หลัง stop() / false after stop()
local skipped      = {}     -- rock -> เวลาที่หมดโทษข้าม / time until we retry it
local rockCache    = {}
local lastScan     = 0
local lastSell     = 0
local hoverCF      = nil    -- ตำแหน่งที่ล็อกตัวละครไว้ทุกเฟรม / CFrame we pin the character to every frame
local critFn       = nil    -- โหมดตีติดคริ: ฟังก์ชันที่คืน (จุดที่ให้ยืน, จุดคริที่ให้หันหน้าไปหา) หรือ nil
                                -- crit mode: returns (stand position, crit position to face) or nil
local hoverConn    = nil    -- Heartbeat connection ที่ล็อกตำแหน่ง / the pinning connection
local charConn     = nil    -- CharacterAdded connection
local sellCall     = nil    -- { remote = RemoteFunction, args = packed } จำจากการกดขายเอง
local gui, statusLabel, startBtn, sellBtn, langBtn, speedLabel, zoneBtn, zoneFrame, modeBtn, mobBtn, mobFrame, oreBtn, oreFrame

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
-- 4) จำวิธีขายจาก remote ที่เกมเรียกเอง (ตอนคุณกดขายเอง)
--    Learn the sell args from the call the GAME makes when you sell manually
------------------------------------------------------------
-- ติดตั้ง hook แค่ "ครั้งเดียวต่อเซสชัน" กัน hook ซ้อนกันทุกครั้งที่รันซ้ำ (ซ้อนมาก = C stack overflow)
-- Install the hook only ONCE per session: re-running used to stack a new hook each time -> C stack overflow
-- ตัว hook เรียก genv.__ForgeNamecall ซึ่งเราเปลี่ยนเนื้อหาได้ทุกครั้งที่รัน
-- the hook calls genv.__ForgeNamecall, which we can swap on every run
if not genv.__ForgeHookInstalled then
    genv.__ForgeHookInstalled = true
    local oldNamecall
    oldNamecall = hookmetamethod(game, "__namecall", newcclosure(function(self, ...)
        local handler = genv.__ForgeNamecall
        if handler and getnamecallmethod() == "InvokeServer" and not checkcaller() then
            pcall(handler, self, ...)   -- pcall กัน error ของเราไปทำให้ remote ของเกมพัง
        end
        return oldNamecall(self, ...)
    end))
end

genv.__ForgeNamecall = function(self, ...)
    if not alive then return end
    if typeof(self) == "Instance" and self.ClassName == "RemoteFunction" then
        local rf  = self.Parent                 -- โฟลเดอร์ RF
        local svc = rf and rf.Parent            -- โฟลเดอร์ service
        if svc and svc.Name == "InventoryService" and SELL_NAMES[self.Name] then
            sellCall = { remote = self, args = table.pack(...) }
            setStatus(L("learnedSell"))
        end
    end
end

------------------------------------------------------------
-- 5) เดินทาง / movement
------------------------------------------------------------
-- วิธีใหม่: ไม่ใช้ TweenService แล้ว เพราะมันสู้กับฟิสิกส์ของตัวละคร (แรงโน้มถ่วง/ชน) ทำให้ภาพกระตุก
-- New way: no TweenService. It fought the character physics (gravity/collisions) and made the screen jitter.
-- เราคำนวณตำแหน่งเองทุกเฟรม (Heartbeat) แล้ว "ล็อก" ตัวละครไว้ที่ตำแหน่งนั้นพร้อมเคลียร์ความเร็ว
-- We compute the position every frame (Heartbeat) and pin the character there with zeroed velocity.

local function getHumanoid()
    local c = lp.Character
    return c and c:FindFirstChildOfClass("Humanoid")
end

-- ปล่อยตัวละครกลับสู่ฟิสิกส์ปกติ / give physics back to the character
local function releaseHover()
    hoverCF = nil
    critFn = nil
    local h = getHumanoid()
    if h then h.PlatformStand = false end
end

-- เริ่มล็อกที่ตำแหน่งปัจจุบัน (ถ้ายังไม่ได้ล็อก) / start pinning at the current position
local function startHover()
    local root = hrp()
    if root and not hoverCF then
        hoverCF = root.CFrame
        local h = getHumanoid()
        if h then h.PlatformStand = true end -- กันท่าตกพื้น/สู้ฟิสิกส์ / avoid fall animation and physics fights
    end
end

-- ขยับ hoverCF เข้าหา goal 1 เฟรม คืน true ถ้าถึงแล้ว / move hoverCF toward goal for one frame, true when arrived
local function stepToward(goal, dt)
    local cur   = hoverCF.Position
    local delta = goal - cur
    local dist  = delta.Magnitude
    local step  = CFG.tweenSpeed * dt
    local rot   = hoverCF.Rotation            -- เก็บทิศที่หันไว้ / keep facing direction
    if dist <= step then
        hoverCF = CFrame.new(goal) * rot
        return true
    end
    hoverCF = CFrame.new(cur + delta.Unit * step) * rot
    return false
end

-- ล็อกตำแหน่งทุกเฟรม / pin the position every frame
hoverConn = RunService.Heartbeat:Connect(function(dt)
    local root = hrp()
    if hoverCF and root then
        -- โหมดตีติดคริ: เคลื่อนที่ไปยืนหน้าจุดคริ แล้วหันหน้าเข้าหามัน (หมุนแค่แกนซ้าย-ขวา)
        -- crit mode: move to the stand point in front of the crit spot and face it (yaw only)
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

-- ตายแล้วเกิดใหม่ = ยกเลิกการล็อก / on respawn drop the pin
charConn = lp.CharacterAdded:Connect(function() hoverCF = nil end)

-- เคลื่อนที่ไปเหนือ part ด้วยความเร็ว CFG.tweenSpeed (studs/วินาที) เป็นเส้นตรงเรียบๆ
-- move above a part at CFG.tweenSpeed (studs/second) in a smooth straight line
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
-- โซนที่เลือก: ว่าง = ทุกโซน / selected zones: empty = all zones
-- ค่าเริ่มต้นมาจาก CFG.areas แล้วเปลี่ยนได้จากเมนู / starts from CFG.areas, changeable in the menu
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

-- ===== แร่ในหิน / ore inside a rock =====
-- อ่านจาก <หิน>.Ore  ชนิดของ Ore ยังไม่ยืนยัน จึงรองรับหลายแบบ:
--   StringValue (ค่าคือชื่อแร่), ObjectValue (ชื่อของ object), ลูกของ Ore (ชื่อลูกหรือค่าของลูก), Attribute ที่เป็นข้อความ
-- Read from <rock>.Ore. Its class is not confirmed yet, so several shapes are supported:
--   a StringValue (value = ore name), an ObjectValue (name of the target), children of Ore (child name or value), string attributes
-- ถ้าเปิด CFG.debugOre จะพิมพ์โครงสร้างจริงลง console ให้ดู / with CFG.debugOre the real structure is printed to the console
local selectedOres = {}
for _, n in ipairs(CFG.ores) do selectedOres[n] = true end
local seenOres = {}      -- ชื่อแร่ที่เคยเห็นทั้งหมด (ใช้ทำรายชื่อในเมนู) / every ore name seen so far (feeds the menu list)
local dumpedOre = {}     -- ชนิดหินที่พิมพ์โครงสร้างไปแล้ว / rock types already printed

local function oreSummary()
    local n, only = 0, nil
    for k in pairs(selectedOres) do n = n + 1; only = k end
    if n == 0 then return L("oreAll") end
    if n == 1 then return only end
    return n .. " " .. L("kinds")
end

local function dumpOre(rock, obj)
    if not CFG.debugOre or dumpedOre[rock.Name] then return end
    dumpedOre[rock.Name] = true
    local kids = {}
    for _, c in ipairs(obj:GetChildren()) do
        local v = c:IsA("ValueBase") and ("=" .. tostring(c.Value)) or ""
        table.insert(kids, c.Name .. ":" .. c.ClassName .. v)
    end
    local attrs = {}
    for k, v in pairs(obj:GetAttributes()) do table.insert(attrs, k .. "=" .. tostring(v)) end
    local own = obj:IsA("ValueBase") and ("=" .. tostring(obj.Value)) or ""
    print(("[ForgeMS] Ore of %s -> %s%s | children: %s | attrs: %s"):format(
        rock.Name, obj.ClassName, own, table.concat(kids, ", "), table.concat(attrs, ", ")))
end

-- คืน table ชื่อแร่ -> true หรือ nil ถ้ายังไม่มี/อ่านไม่ได้ / returns {oreName = true} or nil when absent/unreadable
local function readRockOres(rock)
    local obj = rock:FindFirstChild("Ore")
    if not obj then return nil end
    dumpOre(rock, obj)

    local names, any = {}, false
    local function add(n)
        if type(n) == "string" and n ~= "" then names[n] = true; any = true end
    end
    if obj:IsA("StringValue") then
        add(obj.Value)
    elseif obj:IsA("ObjectValue") and obj.Value then
        add(obj.Value.Name)
    end
    for _, c in ipairs(obj:GetChildren()) do
        if c:IsA("StringValue") then
            add(c.Value)
        elseif c:IsA("ObjectValue") and c.Value then
            add(c.Value.Name)
        else
            add(c.Name)
        end
    end
    for _, v in pairs(obj:GetAttributes()) do
        if type(v) == "string" then add(v) end
    end
    if not any then return nil end
    for n in pairs(names) do seenOres[n] = true end
    return names
end

-- ตัดสินใจกับหิน: "keep" ขุด / "skip" ข้าม / "unknown" ยังไม่รู้ (แร่อาจโผล่หลังตีครั้งแรก)
-- decision for a rock: "keep" mine it / "skip" ignore it / "unknown" not known yet (ore may only show after the first hit)
-- คืนค่าที่ 2 = ชื่อแร่เป็นข้อความ (ไว้โชว์ในสถานะ) / 2nd return = ore names as text (for the status line)
local function oreDecision(rock)
    local ores = readRockOres(rock)
    if not ores then return "unknown", "" end
    local list = {}
    for n in pairs(ores) do table.insert(list, n) end
    table.sort(list)
    local text = table.concat(list, ", ")
    if next(selectedOres) == nil then return "keep", text end   -- ไม่ได้เลือกแร่ = ขุดทุกหิน
    for n in pairs(ores) do
        if selectedOres[n] then return "keep", text end
    end
    return "skip", text
end

-- ===== จุดคริของหิน / the rock's critical spot =====
-- อ่านตำแหน่งจาก <หิน>.RockCritical (ชนิดยังไม่ยืนยัน รองรับ Part, Attachment, Model หรือ part/attachment ข้างใน)
-- Position comes from <rock>.RockCritical (class not confirmed: supports a Part, Attachment, Model, or a part/attachment inside)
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
    return nil -- เช่น GUI 2 มิติ หาตำแหน่งในโลกไม่ได้ / e.g. a 2D GUI has no world position
end

-- จุดที่ให้ตัวละครไปยืน: อยู่ "นอกหิน" ด้านเดียวกับจุดคริ ห่าง CFG.critDistance และสูงเท่าจุดคริ
-- ให้การขุดโดน part RockCritical (เกมตัดสินคริจากที่ตัวละครขุดไปโดน part นั้น)
-- Where to stand: OUTSIDE the rock on the crit spot's side, CFG.critDistance away, at the crit spot's height,
-- so the mining hit lands on the RockCritical part (the game decides a crit by whether the hit touches that part)
local function critStandPoint(rock, cpos)
    local center
    if rock:IsA("Model") then center = rock:GetPivot().Position
    elseif rock:IsA("BasePart") then center = rock.Position end

    local out = Vector3.new(0, 0, 0)
    if center then out = Vector3.new(cpos.X - center.X, 0, cpos.Z - center.Z) end
    if out.Magnitude < 0.5 then                  -- จุดคริอยู่เหนือกลางหินพอดี: ใช้ด้านที่เราอยู่ / crit is right above the middle: use our own side
        local root = hrp()
        local from = (hoverCF and hoverCF.Position) or (root and root.Position)
        if from then out = Vector3.new(from.X - cpos.X, 0, from.Z - cpos.Z) end
    end
    if out.Magnitude < 0.01 then out = Vector3.new(0, 0, 1) end
    return Vector3.new(cpos.X, cpos.Y + CFG.critHeight, cpos.Z) + out.Unit * CFG.critDistance
end

local function rockPart(r)
    if r:IsA("BasePart") then return r end
    return r:FindFirstChildWhichIsA("BasePart", true)
end

-- โครงสร้างใน workspace / structure in workspace:
--   Rocks > <โฟลเดอร์โซน area folder> > SpawnLocation > <หินที่เกิดอยู่ the live rock>
-- SpawnLocation ที่ไม่มีลูก = ยังไม่เกิดหิน (กำลังรีสปอน) จึงข้ามไป
-- A SpawnLocation with no children = no rock right now (respawning), so it is skipped
local function scanRocks()
    if os.clock() - lastScan < CFG.scanInterval then return end
    lastScan = os.clock()
    rockCache = {}
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if not rocksRoot then return end
    for _, area in ipairs(rocksRoot:GetChildren()) do
        if areaAllowed(area.Name) then
            for _, spawnLoc in ipairs(area:GetChildren()) do
                for _, rock in ipairs(spawnLoc:GetChildren()) do
                    if rock:IsA("Model") or rock:IsA("BasePart") then
                        table.insert(rockCache, rock)
                        readRockOres(rock) -- จดชื่อแร่ไว้ทำรายชื่อ / note its ores for the menu list
                    end
                end
            end
        end
    end
end

local function findRock()
    local root = hrp()
    if not root then return nil end
    local best, bestDist = nil, math.huge
    for _, r in ipairs(rockCache) do
        if r:IsDescendantOf(workspace) and (skipped[r] or 0) < os.clock() then
            local p = rockPart(r)
            if p then
                local d = (p.Position - root.Position).Magnitude
                if d < bestDist then best, bestDist = r, d end
            end
        end
    end
    return best
end

------------------------------------------------------------
-- 6b) มอนสเตอร์ใน workspace.Living / monsters in workspace.Living
------------------------------------------------------------
-- โครงสร้าง: Living > <มอน> (มี part อยู่ข้างใน) ตัวละครผู้เล่นก็อยู่ใน Living ด้วย จึงต้องกรองออก
-- Structure: Living > <monster> (with parts inside). Player characters also live there, so they are filtered out.
-- ชื่อซ้ำถูกรวมเป็นชื่อเดียว (เลือกชื่อเดียว = ตีทุกตัวที่ชื่อนั้น) / same-name monsters merge into one entry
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

-- part ของมอน: HumanoidRootPart -> PrimaryPart -> part ไหนก็ได้ข้างใน
-- a monster's part: HumanoidRootPart -> PrimaryPart -> any BasePart inside
local function monsterPart(m)
    if m:IsA("BasePart") then return m end
    local hrpPart = m:FindFirstChild("HumanoidRootPart")
    if hrpPart and hrpPart:IsA("BasePart") then return hrpPart end
    if m:IsA("Model") and m.PrimaryPart then return m.PrimaryPart end
    return m:FindFirstChildWhichIsA("BasePart", true)
end

-- ยังมีชีวิต: อยู่ใน workspace + มี part + (ถ้ามี Humanoid) เลือดมากกว่า 0
-- alive: still in workspace, has a part, and (if it has a Humanoid) health > 0
local function monsterAlive(m)
    if not m:IsDescendantOf(workspace) then return false end
    local hum = m:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    return monsterPart(m) ~= nil
end

-- จัดกลุ่มตามชื่อ: ชื่อ -> รายการมอนชื่อนั้น / group by name: name -> list of monsters
local function groupMonsters()
    local groups = {}
    local living = workspace:FindFirstChild("Living")
    if not living then return groups end
    for _, m in ipairs(living:GetChildren()) do
        if (m:IsA("Model") or m:IsA("BasePart"))
            and Players:GetPlayerFromCharacter(m) == nil
            and monsterAlive(m) then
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

-- บินไปเหนือมอน ตามมันไปเรื่อยๆ และตีด้วย ToolActivated("Weapon") จนตาย/หมดเวลา
-- fly above the monster, follow it, and hit with ToolActivated("Weapon") until it dies / times out
local function attackMonster(m)
    setStatus(L("attacking") .. m.Name)
    startHover()
    if not hoverCF then return end

    local hitting = true
    task.spawn(function() -- ตีในอีกเธรด เพราะ InvokeServer ต้องรอเซิร์ฟเวอร์ / separate thread: InvokeServer yields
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
    -- ตัวที่ไม่ตายภายในเวลา = ข้ามไป 30 วิ / still alive after the timeout: skip for 30s
    if monsterAlive(m) then skipped[m] = os.clock() + 30 end
end

------------------------------------------------------------
-- 7) ตี + ขาย / hit + sell
------------------------------------------------------------
local function doHit()
    local remote = getRemote("ToolService", "ToolActivated")
    if not remote then return end
    -- ขุด = "Pickaxe" (ใช้อาวุธ = "Weapon" ไว้ทำฟาร์มมอนสเตอร์ทีหลัง)
    -- mine = "Pickaxe" (weapon = "Weapon", reserved for monster farming later)
    pcall(function() remote:InvokeServer(CFG.mineArg) end)
end

-- อ่าน HP ของหินจาก <หิน>.infoFrame.Frame.rockHP / read a rock's HP from <rock>.infoFrame.Frame.rockHP
-- รองรับ: ตัวเลข (IntValue/NumberValue) หรือข้อความ (TextLabel) ที่มีตัวเลข เช่น "3,840 HP" หรือ "1200/3840"
-- (ถ้ามีเลขหลายตัว ใช้ตัวแรก = HP ปัจจุบัน) คืน nil ถ้าอ่านไม่ได้
-- supports a number value or a text label containing numbers; with several numbers the FIRST is used
-- (current HP); returns nil when it cannot be read
local function readRockHP(rock)
    local obj = rock:FindFirstChild("infoFrame")
    obj = obj and obj:FindFirstChild("Frame")
    obj = obj and obj:FindFirstChild("rockHP")
    if not obj then return nil end
    if obj:IsA("ValueBase") then
        return tonumber(obj.Value)
    end
    local ok, text = pcall(function() return obj.Text end)
    if not ok or type(text) ~= "string" then return nil end
    local cleaned = (text:gsub(",", ""))         -- ลบคอมมา "3,840" -> "3840"
    return tonumber(cleaned:match("%d+%.?%d*"))  -- เลขตัวแรกที่เจอ / first number found
end

local function mineRock(rock, tool)
    setStatus(L("mining") .. rock.Name)

    -- 1) ข้ามหินที่ HP สูงเกินก่อนบินไปหา (ถ้าอ่านได้และเปิดใช้) / skip over-HP rocks before flying there
    local hp0 = readRockHP(rock)
    if hp0 and CFG.skipHPAbove > 0 and hp0 > CFG.skipHPAbove then
        skipped[rock] = os.clock() + 60
        return
    end

    -- 2) ข้ามหินที่ไม่มีแร่ที่ต้องการ ถ้าเห็นแร่ตั้งแต่ก่อนตี / skip rocks without a wanted ore when it is visible before hitting
    local decision, oreText = oreDecision(rock)
    if decision == "skip" then
        skipped[rock] = os.clock() + CFG.oreSkipSeconds
        return
    end

    -- 3) โหมดตีติดคริ: ไปยืนหน้าจุดคริ (ตามจุดไปทุกเฟรม) ถ้าไม่มีจุดคริ ก็ลอยเหนือหินเหมือนเดิม
    --    crit mode: go stand in front of the crit spot (follows it every frame); without a crit spot hover above the rock as before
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

    local tStart = os.clock()                   -- ไว้กันเดินทางนานเกิน / guards against a very long trip
    local t0 = os.clock()
    local skipFor = 30                          -- ถ้าออกจากลูปแล้วหินยังอยู่ ข้ามกี่วิ / how long to ignore the rock if it is still there afterwards
    local bestHP, lastDrop = nil, os.clock()    -- HP ต่ำสุดที่เคยเห็น + เวลาที่ HP ลดล่าสุด / lowest HP seen + when it last dropped
    -- ระหว่างเดินทางไปจุดยืน ยังไม่นับ rockTimeout / the rock timeout does not run while still travelling to the stand point
    while alive and CFG.mining and rock:IsDescendantOf(workspace)
        and ((useCrit and not arrived) or os.clock() - t0 < CFG.rockTimeout) do

        -- จุดคริอาจโผล่ทีหลัง / the crit spot may appear later
        if CFG.hitCrit and not useCrit and readCritPos(rock) then enableCrit() end

        -- ถึงจุดยืนหรือยัง / have we reached the stand point?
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
            if os.clock() - tStart > 30 then break end   -- เดินทางนานเกิน = ข้าม / trip too long: give up on this rock
            RunService.Heartbeat:Wait()
        else
            -- แร่อาจโผล่หลังตีครั้งแรก: เช็คซ้ำจนกว่าจะรู้ / the ore may appear after the first hit: re-check until known
            if decision == "unknown" then
                decision, oreText = oreDecision(rock)
                if decision == "skip" then
                    skipFor = CFG.oreSkipSeconds
                    break
                end
            end

            local hp = readRockHP(rock)
            local line = L("mining") .. rock.Name
            if oreText ~= "" then line = line .. " | " .. oreText end
            if useCrit then line = line .. " | crit" end
            if hp then
                line = line .. " | HP " .. tostring(hp)
                if bestHP == nil or hp < bestHP then
                    bestHP, lastDrop = hp, os.clock()       -- HP ลดลง = ตีเข้า / HP dropped = our hits land
                elseif os.clock() - lastDrop > CFG.stuckSeconds then
                    break                                   -- HP ไม่ลดนานเกินไป = ข้ามไปก้อนอื่น / HP stuck: move on
                end
            end
            setStatus(line)

            doHit()
            task.wait(CFG.hitDelay)
        end
    end
    critFn = nil -- เลิกตามจุดคริของก้อนนี้ / stop following this rock's crit spot
    -- หินยังอยู่หลังออกจากลูป (หมดเวลา/HP ไม่ลด/ไม่มีแร่ที่ต้องการ) = ข้ามไปก่อน / rock still there: ignore it for a while
    if rock:IsDescendantOf(workspace) then skipped[rock] = os.clock() + skipFor end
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

------------------------------------------------------------
-- 8) ลูปหลัก / main loop
------------------------------------------------------------
local refreshUI -- ประกาศล่วงหน้า / forward declaration

local function startMining()
    if CFG.mining then return end
    CFG.mining = true
    refreshUI()
    task.spawn(function()
        while alive and CFG.mining do
            local tool = getTool()
            if not tool then
                setStatus(L(CFG.mode == "mob" and "noWeapon" or "noTool"))
                task.wait(1)
            elseif CFG.mode == "mob" then
                scanMonsters()
                local mob = findMonster()
                if not mob then
                    setStatus(L("noMob"))
                    lastMobScan = 0 -- บังคับสแกนใหม่ / force a rescan
                    task.wait(1)
                else
                    attackMonster(mob)
                end
            else
                scanRocks()
                local rock = findRock()
                if not rock then
                    setStatus(L("noRock"))
                    lastScan = 0 -- บังคับสแกนใหม่รอบหน้า / force a rescan next loop
                    task.wait(2)
                else
                    mineRock(rock, tool)
                    trySell()
                end
            end
        end
        if alive then setStatus(L("idle")) end
    end)
end

local function stopMining()
    CFG.mining = false
    releaseHover()
    refreshUI()
end

------------------------------------------------------------
-- 9) เมนู (ใช้บนมือถือได้ / mobile friendly)
------------------------------------------------------------
local function makeButton(parent, text, x, y, w, onClick)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(w, 28)
    b.Position = UDim2.fromOffset(x, y)
    b.BackgroundColor3 = Color3.fromRGB(55, 55, 65)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.TextSize = 14
    b.Font = Enum.Font.SourceSansBold
    b.BorderSizePixel = 0
    b.Text = text
    b.Parent = parent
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

-- นับหินที่เกิดอยู่ / total จุดเกิด ในโซนหนึ่ง / count live rocks vs spawn points in a zone
local function areaCount(area)
    local live, total = 0, 0
    for _, spawnLoc in ipairs(area:GetChildren()) do
        total = total + 1
        if #spawnLoc:GetChildren() > 0 then live = live + 1 end
    end
    return live, total
end

-- สร้างรายชื่อโซนใหม่จาก workspace.Rocks / rebuild the zone list from workspace.Rocks
local function rebuildZoneList()
    if not zoneFrame then return end
    for _, c in ipairs(zoneFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end

    local function addRow(text, selected, onClick)
        local b = makeButton(zoneFrame, text, 0, 0, 186, onClick)
        b.Size = UDim2.new(1, -8, 0, 26)  -- ใต้ UIListLayout ตำแหน่งถูกจัดให้เอง / layout handles position
        b.TextSize = 12
        b.TextTruncate = Enum.TextTruncate.AtEnd
        if selected then b.BackgroundColor3 = Color3.fromRGB(40, 120, 70) end
        return b
    end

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
    for _, area in ipairs(areas) do
        local name = area.Name
        local live, total = areaCount(area)
        addRow(("%s (%d/%d)"):format(name, live, total), selectedAreas[name] == true, function()
            if selectedAreas[name] then selectedAreas[name] = nil else selectedAreas[name] = true end
            lastScan = 0 -- บังคับสแกนใหม่ทันที / force a rescan now
            refreshUI(); rebuildZoneList()
        end)
    end
end

-- แถวในแผงเลือก / one row of a picker panel
local function addPickerRow(panel, text, selected, onClick)
    local b = makeButton(panel, text, 0, 0, 186, onClick)
    b.Size = UDim2.new(1, -8, 0, 26)
    b.TextSize = 12
    b.TextTruncate = Enum.TextTruncate.AtEnd
    if selected then b.BackgroundColor3 = Color3.fromRGB(40, 120, 70) end
    return b
end

-- สร้างรายชื่อมอนใหม่จาก workspace.Living (รวมชื่อซ้ำ) / rebuild the monster list (same names merged)
local function rebuildMobList()
    if not mobFrame then return end
    for _, c in ipairs(mobFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
    addPickerRow(mobFrame, L("allMobsBtn"), next(selectedMobs) == nil, function()
        selectedMobs = {}
        refreshUI(); rebuildMobList()
    end)
    addPickerRow(mobFrame, L("refreshMobs"), false, function() rebuildMobList() end)

    local groups = groupMonsters()
    local names, seen = {}, {}
    for name in pairs(groups) do table.insert(names, name); seen[name] = true end
    for name in pairs(selectedMobs) do -- ชื่อที่เลือกไว้แต่ตอนนี้ไม่มีในแมพ ก็ให้ยกเลิกได้ / keep selected-but-absent names so they can be unselected
        if not seen[name] then table.insert(names, name) end
    end
    table.sort(names)
    for _, name in ipairs(names) do
        local count = groups[name] and #groups[name] or 0
        addPickerRow(mobFrame, ("%s (%d)"):format(name, count), selectedMobs[name] == true, function()
            if selectedMobs[name] then selectedMobs[name] = nil else selectedMobs[name] = true end
            refreshUI(); rebuildMobList()
        end)
    end
end

-- สร้างรายชื่อแร่จากที่เคยเห็น (+ ที่เลือกไว้) / rebuild the ore list from ores seen (+ the selected ones)
local function rebuildOreList()
    if not oreFrame then return end
    for _, c in ipairs(oreFrame:GetChildren()) do
        if c:IsA("TextButton") then c:Destroy() end
    end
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
    for _, name in ipairs(names) do
        addPickerRow(oreFrame, name, selectedOres[name] == true, function()
            if selectedOres[name] then selectedOres[name] = nil else selectedOres[name] = true end
            refreshUI(); rebuildOreList()
        end)
    end
end

-- แผงเลื่อนสำหรับรายชื่อ / a scrolling panel for picker lists
-- แผงรายชื่อที่กางออกใต้การ์ด / a list panel that expands under a card
local function makePanel(parent, order)
    local f = Instance.new("ScrollingFrame")
    f.Size = UDim2.new(1, -18, 0, 170)
    f.LayoutOrder = order
    f.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
    f.BorderSizePixel = 0
    f.ScrollBarThickness = 4
    f.AutomaticCanvasSize = Enum.AutomaticSize.Y
    f.CanvasSize = UDim2.new(0, 0, 0, 0)
    f.Visible = false
    f.Parent = parent
    local corner = Instance.new("UICorner"); corner.CornerRadius = UDim.new(0, 8); corner.Parent = f
    local layout = Instance.new("UIListLayout"); layout.Padding = UDim.new(0, 4); layout.Parent = f
    local pad = Instance.new("UIPadding"); pad.PaddingTop = UDim.new(0, 4); pad.PaddingLeft = UDim.new(0, 4); pad.Parent = f
    return f
end

-- ตัวช่วยตกแต่ง / small styling helpers
local function round(obj, radius)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius or 8); c.Parent = obj
end
local function outline(obj, color)
    local st = Instance.new("UIStroke"); st.Color = color or Color3.fromRGB(45, 45, 52); st.Thickness = 1; st.Parent = obj
end

-- การ์ดตั้งค่า 1 ใบ: ชื่อ + คำอธิบายด้านซ้าย ตัวควบคุมด้านขวา
-- one settings card: title + description on the left, control on the right
local function makeCard(parent, order)
    local card = Instance.new("Frame")
    card.Size = UDim2.new(1, -18, 0, 64)
    card.LayoutOrder = order
    card.BackgroundColor3 = Color3.fromRGB(24, 24, 28)
    card.BorderSizePixel = 0
    card.Parent = parent
    round(card); outline(card)

    local t = makeLabel(card, 12, 8, 255, 18)
    t.Font = Enum.Font.SourceSansBold
    t.TextSize = 15
    t.TextXAlignment = Enum.TextXAlignment.Left
    local d = makeLabel(card, 12, 27, 255, 33)
    d.TextSize = 12
    d.TextColor3 = Color3.fromRGB(150, 150, 160)
    d.TextXAlignment = Enum.TextXAlignment.Left
    d.TextYAlignment = Enum.TextYAlignment.Top
    return card, t, d
end

-- ปุ่มแบบ dropdown ชิดขวาของการ์ด / dropdown-style button on the right of a card
local function makeDropdown(card, onClick)
    local b = Instance.new("TextButton")
    b.Size = UDim2.fromOffset(130, 28)
    b.AnchorPoint = Vector2.new(1, 0.5)
    b.Position = UDim2.new(1, -12, 0.5, 0)
    b.BackgroundColor3 = Color3.fromRGB(14, 14, 18)
    b.TextColor3 = Color3.fromRGB(255, 255, 255)
    b.Font = Enum.Font.SourceSansBold
    b.TextSize = 13
    b.TextTruncate = Enum.TextTruncate.AtEnd
    b.BorderSizePixel = 0
    b.Parent = card
    round(b, 6); outline(b)
    b.MouseButton1Click:Connect(onClick)
    return b
end

-- สวิตช์เปิด/ปิด คืน (ปุ่ม, ฟังก์ชันตั้งสถานะ) / on-off switch, returns (button, setter)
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

    -- หน้าต่างหลัก (ลากย้ายได้) / main window (draggable)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.fromOffset(440, 420)
    frame.Position = UDim2.fromOffset(20, 60)
    frame.BackgroundColor3 = Color3.fromRGB(16, 16, 20)
    frame.BorderSizePixel = 0
    frame.Active = true
    frame.Draggable = true
    frame.Parent = gui
    round(frame, 10); outline(frame)

    -- แถบชื่อ + ปุ่ม X ปิดสคริปต์ทิ้ง / title bar + X button (shuts the whole script down)
    local titleLabel = makeLabel(frame, 12, 8, 340, 20)
    titleLabel.Font = Enum.Font.SourceSansBold
    titleLabel.TextSize = 16
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    local closeBtn = makeButton(frame, "X", 0, 0, 30, function()
        if genv.__ForgeMS then pcall(genv.__ForgeMS.stop) end
    end)
    closeBtn.AnchorPoint = Vector2.new(1, 0)
    closeBtn.Position = UDim2.new(1, -8, 0, 6)
    closeBtn.Size = UDim2.fromOffset(30, 24)
    closeBtn.BackgroundColor3 = Color3.fromRGB(150, 45, 45)
    round(closeBtn, 6)

    -- พื้นที่การ์ด เลื่อนขึ้นลงได้ / scrollable card area
    local body = Instance.new("ScrollingFrame")
    body.Position = UDim2.fromOffset(0, 36)
    body.Size = UDim2.new(1, 0, 1, -104)
    body.BackgroundTransparency = 1
    body.BorderSizePixel = 0
    body.ScrollBarThickness = 4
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

    -- 1) โหมด / mode
    local modeCard, modeT, modeD = makeCard(body, 1)
    modeBtn = makeDropdown(modeCard, function()
        if CFG.mining then stopMining() end -- หยุดก่อนสลับโหมด / stop before switching mode
        CFG.mode = (CFG.mode == "mine") and "mob" or "mine"
        zoneFrame.Visible = false
        oreFrame.Visible = false
        mobFrame.Visible = false
        setStatus(L("idle"))
        refreshUI()
    end)

    -- 2) โซน (โหมดขุด) + แผงรายชื่อที่กางออก / zones (mine mode) + expanding list
    local zoneCard, zoneT, zoneD = makeCard(body, 10)
    zoneBtn = makeDropdown(zoneCard, function()
        mobFrame.Visible = false
        oreFrame.Visible = false
        zoneFrame.Visible = not zoneFrame.Visible
        if zoneFrame.Visible then rebuildZoneList() end
        refreshUI()
    end)
    zoneFrame = makePanel(body, 11)

    -- 2b) แร่ที่ต้องการ (โหมดขุด) + แผงรายชื่อ / wanted ores (mine mode) + list
    local oreCard, oreT, oreD = makeCard(body, 12)
    oreBtn = makeDropdown(oreCard, function()
        zoneFrame.Visible = false
        oreFrame.Visible = not oreFrame.Visible
        if oreFrame.Visible then rebuildOreList() end
        refreshUI()
    end)
    oreFrame = makePanel(body, 13)

    -- 3) มอน (โหมดตีมอน) + แผงรายชื่อ / monsters (mob mode) + list
    local mobCard, mobT, mobD = makeCard(body, 20)
    mobBtn = makeDropdown(mobCard, function()
        zoneFrame.Visible = false
        oreFrame.Visible = false
        mobFrame.Visible = not mobFrame.Visible
        if mobFrame.Visible then rebuildMobList() end
        refreshUI()
    end)
    mobFrame = makePanel(body, 21)

    -- 4) ขายออโต้ (สวิตช์) / auto sell (switch)
    local sellCard, sellT, sellD = makeCard(body, 30)
    local setSell
    sellBtn, setSell = makeToggle(sellCard, function()
        CFG.autoSell = not CFG.autoSell
        refreshUI()
    end)

    -- 4b) ตีติดคริ (สวิตช์) / hit crits (switch)
    local critCard, critT, critD = makeCard(body, 31)
    local critBtn, setCrit
    critBtn, setCrit = makeToggle(critCard, function()
        CFG.hitCrit = not CFG.hitCrit
        if not CFG.hitCrit then critFn = nil end
        refreshUI()
    end)

    -- 5) ความเร็ว (- / +) / speed (- / +)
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

    -- 6) ภาษา / language
    local langCard, langT, langD = makeCard(body, 50)
    langBtn = makeDropdown(langCard, function()
        CFG.lang = (CFG.lang == "TH") and "EN" or "TH"
        refreshUI()
    end)

    -- แถบล่าง: สถานะ + ปุ่มเริ่ม/หยุด / footer: status + start/stop
    local footer = Instance.new("Frame")
    footer.Size = UDim2.new(1, 0, 0, 68)
    footer.Position = UDim2.new(0, 0, 1, -68)
    footer.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
    footer.BorderSizePixel = 0
    footer.Parent = frame
    round(footer, 10)
    statusLabel = makeLabel(footer, 12, 10, 250, 48)
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    startBtn = makeButton(footer, "", 0, 0, 150, function()
        if CFG.mining then stopMining() else startMining() end
    end)
    startBtn.AnchorPoint = Vector2.new(1, 0.5)
    startBtn.Position = UDim2.new(1, -12, 0.5, 0)
    startBtn.Size = UDim2.fromOffset(150, 38)
    round(startBtn, 8)

    refreshUI = function()
        local mobMode = (CFG.mode == "mob")
        titleLabel.Text = L("title")

        modeT.Text, modeD.Text = L("cardMode"), L("cardModeDesc")
        modeBtn.Text = (mobMode and L("valMob") or L("valMine")) .. "  >"

        zoneT.Text, zoneD.Text = L("cardZone"), L("cardZoneDesc")
        mobT.Text, mobD.Text = L("cardMob"), L("cardMobDesc")
        oreT.Text, oreD.Text = L("cardOre"), L("cardOreDesc")
        sellT.Text, sellD.Text = L("cardSell"), L("cardSellDesc")
        critT.Text, critD.Text = L("cardCrit"), L("cardCritDesc")
        speedT.Text, speedD.Text = L("cardSpeed"), L("cardSpeedDesc")
        langT.Text, langD.Text = L("cardLang"), L("cardLangDesc")

        -- โหมดขุด: โซน + ขายออโต้ / โหมดมอน: มอน (อีกโหมดซ่อน)
        -- mine mode: zones + auto sell / mob mode: monsters (the other mode's cards are hidden)
        zoneCard.Visible = not mobMode
        oreCard.Visible = not mobMode
        sellCard.Visible = not mobMode
        critCard.Visible = not mobMode
        mobCard.Visible = mobMode
        if mobMode then zoneFrame.Visible = false; oreFrame.Visible = false else mobFrame.Visible = false end

        zoneBtn.Text = zoneSummary() .. (zoneFrame.Visible and "  v" or "  >")
        mobBtn.Text = mobSummary() .. (mobFrame.Visible and "  v" or "  >")
        oreBtn.Text = oreSummary() .. (oreFrame.Visible and "  v" or "  >")
        setSell(CFG.autoSell)
        setCrit(CFG.hitCrit)
        speedLabel.Text = tostring(CFG.tweenSpeed)
        langBtn.Text = L("valLang") .. "  >"

        startBtn.Text = CFG.mining and L("stop") or (mobMode and L("startMob") or L("start"))
        startBtn.BackgroundColor3 = CFG.mining and Color3.fromRGB(160, 55, 55) or Color3.fromRGB(40, 140, 80)
        if not CFG.mining and statusLabel.Text == "" then statusLabel.Text = L("idle") end
    end
    refreshUI()
end

buildGui()

------------------------------------------------------------
-- 10) ปิดสคริปต์ / shutdown (เรียกจากรันซ้ำ หรือ getgenv().__ForgeMS.stop())
------------------------------------------------------------
genv.__ForgeMS = {
    stop = function()
        alive = false
        CFG.mining = false
        genv.__ForgeNamecall = nil          -- ให้ hook ตัวเดิมเลิกทำงาน / make the installed hook go idle
        if hoverConn then hoverConn:Disconnect() end
        if charConn then charConn:Disconnect() end
        releaseHover()
        if gui then gui:Destroy() end
    end,
}
