-- ====================================================================
-- ⚡ 7Z HUB v3.1
-- ====================================================================

-- Non-blocking game load check (safe on Delta & mobile)
pcall(function()
    if not game:IsLoaded() then
        local t = 0
        while not game:IsLoaded() and t < 5 do
            t = t + task.wait(0.5)
        end
    end
end)

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local VirtualUser = game:GetService("VirtualUser")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
while not LocalPlayer do
    LocalPlayer = Players.LocalPlayer
    task.wait(0.1)
end

local Remotes = ReplicatedStorage:FindFirstChild("Remotes") or ReplicatedStorage:WaitForChild("Remotes", 5)

local function safeRequire(fn)
    local ok, res = pcall(fn)
    if ok and res then return res end
    return nil
end

local RaidsManager = nil
local EnemyManager = nil
local MapManager = nil
local AgentManager = nil
local BattleService = nil
local PlayerManager = nil
local UIManager = nil
local ProtocolManager = nil
local TipsManager = nil
local ConfigManager = nil
local PlayerEntityHelper = nil
local SoundManager = nil
local hookItemDropServices = nil
local hookTipsManager = nil
local hookUIManager = nil

local function ensureManagers()
    if not RaidsManager then RaidsManager = safeRequire(function() return require(ReplicatedStorage.Scripts.Client.Manager.RaidsManager) end) end
    if not EnemyManager then EnemyManager = safeRequire(function() return require(ReplicatedStorage.Scripts.Client.Manager.EnemyManager) end) end
    if not MapManager then MapManager = safeRequire(function() return require(ReplicatedStorage.Scripts.Client.Manager.MapManager) end) end
    if not AgentManager then AgentManager = safeRequire(function() return require(ReplicatedStorage.Scripts.Share.Manager.AgentManager) end) end
    if not BattleService then BattleService = safeRequire(function() return require(ReplicatedStorage.Scripts.Client.Services.BattleService) end) end
    if not PlayerManager then PlayerManager = safeRequire(function() return require(ReplicatedStorage.Scripts.Client.Manager.PlayerManager) end) end
    if not UIManager then UIManager = safeRequire(function() return require(ReplicatedStorage.Scripts.Client.Manager.UIManager) end) end
    if not ProtocolManager then ProtocolManager = safeRequire(function() return require(ReplicatedStorage.Scripts.Share.Manager.ProtocolManager) end) end
    if not TipsManager then TipsManager = safeRequire(function() return require(ReplicatedStorage.Scripts.Client.Manager.TipsManager) end) end
    if not ConfigManager then ConfigManager = safeRequire(function() return require(ReplicatedStorage.Scripts.Share.Manager.ConfigManager) end) end
    if not PlayerEntityHelper then PlayerEntityHelper = safeRequire(function() return require(ReplicatedStorage.Scripts.Share.PlayerEntityHelper) end) end
    if not SoundManager then SoundManager = safeRequire(function() return require(ReplicatedStorage.Scripts.Client.Manager.SoundManager) end) end
    if hookTipsManager then hookTipsManager() end
    if hookUIManager then hookUIManager() end
    if hookItemDropServices then hookItemDropServices() end
    return MapManager ~= nil and RaidsManager ~= nil
end

-- ไม่เรียก ensureManagers() ตรงนี้ เพื่อไม่ให้ require โมดูลเกมก่อนที่เกมจะโหลดเสร็จ (แก้ค้างหน้าโหลด 100%)

-- Forward declarations of GUI elements used across functions
local RaidStatusLabel = nil
local FarmStatusLabel = nil
local InfoText = nil
local TierSelector = nil
local MapSelector = nil
local TypeSelector = nil
local ToggleRaidBtn = nil
local ToggleFarmBtn = nil
local TierModal = nil

local OPT = {
    hideDamageEnabled = false,
    damageHooked = false,
    HideDamageBtn = nil,
    hideSkillEffectsEnabled = false,
    skillEffectsHooked = false,
    HideSkillEffectsBtn = nil,
    secConn = nil,
    isMinimized = false,
    currentTab = 1,
    MinimizeBtn = nil,
    minKeyConn = nil,
    redeemingCodes = false,
    CodesBtn = nil,
    db = {
        featureId = 900001,
        autoLoop = false,
        collecting = false,
        snap = nil,
        lastFetchAt = 0,
        lastCollectedRound = nil,
        retryAfter = 0,
        retryRound = nil,
        retryCount = 0,
        StatusLabel = nil,
        ListLabel = nil,
        ScanBtn = nil,
        CollectBtn = nil,
        AutoBtn = nil,
    },
    ascQueue = {
        allowMapRune = false,
        targets = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
        gained = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
        lastBag = {},
        sessionBaseId = nil,
        itemIdCache = {},
        ConfigBtn = nil,
        ResetBtn = nil,
        ProgressBox = nil,
        RuneSummaryLbl = nil,
        Modal = nil,
        ModalRows = {},
        ModalRuneLbl = nil,
        ModalMapRuneBtn = nil,
    },
    sb = {
        isRunning = false,
        lock1Guid = nil,
        lock1Name = nil,
        speedIndex = 1,
        speeds = {
            { label = "Fast (0.12s)", delay = 0.12 },
            { label = "Turbo (0.06s)", delay = 0.06 },
            { label = "Safe (0.28s)", delay = 0.28 },
        },
        isAngryReady = false,
        hooksBound = false,
        activeMainGuid = nil,
        ultHoldUntil = 0,
        bsLocked = false,
        origGetTargetInfo = nil,
        Lock1Btn = nil,
        SpeedBtn = nil,
        StatusLabel = nil,
        ToggleBtn = nil,
        EnemyModal = nil,
        ModalTitle = nil,
        ModalRefreshBtn = nil,
        ModalAutoBtn = nil,
        ModalCloseBtn = nil,
        ModalScroll = nil,
    },
}

-- ====================================================================
-- ระบบแจ้งเตือนดาเมจ 1% บนหัวตัวละคร (Boss 1% Indicator)
-- ====================================================================
local BossAlert = {
    enabled = true,
    targetGuid = nil,
    targetName = nil,
    targetMaxHp = nil,
    targetInitialHp = nil,
    reached1Pct = false,
    lastReachedGuid = nil,
    clearAt = 0,
    billboard = nil,
    mainFrame = nil,
    titleLabel = nil,
    pctLabel = nil,
    barFill = nil,
    stroke = nil,
    Button = nil,
}

-- ====================================================================
-- ข้อมูลเรดปกติ (Normal Raids: แมพ 1 Event, แมพ 13 - 22)
-- ====================================================================
local NORMAL_RAID_LIST = {
    { name = "Map 1: Vampire Event",      mapId = 50001, raidMapId = 50403, isEvent = true, eventRaidId = 937102 },
    { name = "Map 13: Lava Hell",          mapId = 50013, raidMapId = 50113, baseId = 930120, validRaidMin = 930121, validRaidMax = 930130 },
    { name = "Map 14: Illusory World",     mapId = 50014, raidMapId = 50114, baseId = 930130, validRaidMin = 930131, validRaidMax = 930140 },
    { name = "Map 15: Inferno Altar",      mapId = 50015, raidMapId = 50115, baseId = 930140, validRaidMin = 930141, validRaidMax = 930150 },
    { name = "Map 16: Shadow Throne",      mapId = 50016, raidMapId = 50116, baseId = 930150, validRaidMin = 930151, validRaidMax = 930160 },
    { name = "Map 17: Angel Holy",         mapId = 50017, raidMapId = 50117, baseId = 930160, validRaidMin = 930161, validRaidMax = 930170 },
    { name = "Map 18: Golden Throne",      mapId = 50018, raidMapId = 50118, baseId = 930170, validRaidMin = 930171, validRaidMax = 930180 },
    { name = "Map 19: Dragonball City",    mapId = 50019, raidMapId = 50119, baseId = 930180, validRaidMin = 930181, validRaidMax = 930190 },
    { name = "Map 20: DB Wasteland",       mapId = 50020, raidMapId = 50120, baseId = 930190, validRaidMin = 930191, validRaidMax = 930200 },
    { name = "Map 21: Cursed City",        mapId = 50021, raidMapId = 50121, baseId = 930200, validRaidMin = 930201, validRaidMax = 930210 },
    { name = "Map 22: Subway Station",     mapId = 50022, raidMapId = 50122, baseId = 930210, validRaidMin = 930211, validRaidMax = 930220 },
}

-- ====================================================================
-- ข้อมูลหอคอยไต่ระดับ (Ascension Tower Raids: ชั้น 1 - 21 แยกอิสระ 100%)
-- ====================================================================
local ASCENSION_BOSS_NAMES = {
    [1] = "Baran",
    [2] = "Baran+1",
    [3] = "Grendal",
    [4] = "Grendal+1",
    [5] = "Demon Lord",
    [6] = "Demon Lord+1",
    [7] = "Frost Monarch",
    [8] = "Frost Monarch+1",
    [9] = "Beast Monarch",
    [10] = "Beast Monarch+1",
    [11] = "Iron Monarch",
    [12] = "Iron Monarch+1",
    [13] = "Flame Monarch",
    [14] = "Flame Monarch+1",
    [15] = "Plague Monarch",
    [16] = "Plague Monarch+1",
    [17] = "Light Monarch",
    [18] = "Light Monarch+1",
    [19] = "Dominion",
    [20] = "Dominion+1",
    [21] = "Ashborn+1",
}

local ASCENSION_RAID_LIST = {}
for i = 1, 21 do
    local base = (i == 21) and 937200 or (935000 + i * 100)
    local bossName = ASCENSION_BOSS_NAMES[i] or ("Tower " .. i)
    table.insert(ASCENSION_RAID_LIST, {
        name = string.format("Asc %d: %s", i, bossName),
        mapNumber = i,
        mapId = 50000 + i,
        raidMapId = 50302,
        baseId = base,
        validRaidMin = base + 1,
        validRaidMax = base + 10,
        isAscension = true
    })
end

-- โหมด Rejoin / Server Hop เมื่อไม่พบเรดที่ต้องการ
local AUTO_REJOIN_MODES = {
    { name = "Auto Rejoin: OFF (ยืนรอในเซิร์ฟ)", mode = "OFF" },
    { name = "Auto Rejoin: Public Hop (ย้ายเซิร์ฟ)", mode = "HOP" },
}
local autoRejoinIndex = 1
local autoStartOnJoin = false -- รอให้ผู้ใช้กด Start หรือโหลดสถานะเดิม

-- สถานะการทำงาน
local raidTypeIndex = 1       -- 1 = ⚔️ Normal Raid, 2 = 🗼 Ascension Tower, 3 = 💎 Asc + Rune Queue
local selectedNormalIndex = 10 -- เริ่มต้นที่ Normal Map 21: Cursed City
local selectedAscIndex = 21   -- เริ่มต้นที่ Asc 21: Ashborn+1
local farmFilterIndex = 1     -- All Mobs
local ATTACK_INTERVAL = 0.20  -- ความเร็วรอบฟันที่เสถียรที่สุด สอดคล้องกับคูลดาวน์เซิร์ฟเวอร์

local FARM_FILTER_MODES = {
    { name = "Target: All Mobs (ทั้งหมด)" },
    { name = "Target: Boss Only (เฉพาะบอส)" },
    { name = "Target: Normal Only (มอนทั่วไป)" }
}

local function getCurrentRaidList()
    if raidTypeIndex == 1 then
        return NORMAL_RAID_LIST
    else
        return ASCENSION_RAID_LIST
    end
end

local function getCurrentSelectedMapIndex()
    if raidTypeIndex == 1 then
        return selectedNormalIndex
    else
        return selectedAscIndex
    end
end

local function setCurrentSelectedMapIndex(idx)
    if raidTypeIndex == 1 then
        selectedNormalIndex = idx
    else
        selectedAscIndex = idx
    end
end

local function getCurrentMapConfig()
    local list = getCurrentRaidList()
    local idx = getCurrentSelectedMapIndex()
    return list[idx] or list[1]
end

-- ====================================================================
-- ระดับความยากเรดปกติ (Normal Raid: D ถึง ULT)
-- ====================================================================
local NORMAL_TIER_DEFINITIONS = {
    { name = "[D]",   offset = 1 },
    { name = "[B]",   offset = 2 },
    { name = "[S]",   offset = 3 },
    { name = "[SS]",  offset = 4 },
    { name = "[G]",   offset = 5 },
    { name = "[N]",   offset = 6 },
    { name = "[M+]",  offset = 7 },
    { name = "[M++]", offset = 8 },
    { name = "[XM]",  offset = 9 },
    { name = "[ULT]", offset = 10 },
}

-- ====================================================================
-- ระดับความยากหอคอยไต่ระดับ (Ascension Tower: E ถึง M)
-- ====================================================================
local ASCENSION_TIER_DEFINITIONS = {
    { name = "[E]",  offset = 1 },
    { name = "[D]",  offset = 2 },
    { name = "[C]",  offset = 3 },
    { name = "[B]",  offset = 4 },
    { name = "[A]",  offset = 5 },
    { name = "[S]",  offset = 6 },
    { name = "[SS]", offset = 7 },
    { name = "[G]",  offset = 8 },
    { name = "[N]",  offset = 9 },
    { name = "[M]",  offset = 10 },
}

local selectedNormalTiers = {
    [1] = true,  -- [D]
    [2] = true,  -- [B]
    [3] = true,  -- [S]
    [4] = true,  -- [SS]
    [5] = true,  -- [G]
    [6] = true,  -- [N]
    [7] = true,  -- [M+]
    [8] = true,  -- [M++]
    [9] = true,  -- [XM]
    [10] = true, -- [ULT]
}

local selectedAscTiers = {
    [1] = true,  -- [E]
    [2] = true,  -- [D]
    [3] = true,  -- [C]
    [4] = true,  -- [B]
    [5] = true,  -- [A]
    [6] = true,  -- [S]
    [7] = true,  -- [SS]
    [8] = true,  -- [G]
    [9] = true,  -- [N]
    [10] = true, -- [M]
}


-- ====================================================================
-- ข้อมูลระบบสุ่ม Quirk & Grade อัตโนมัติ (Hero Quirk, Weapon Quirk, Equip Grade & Locking)
-- ====================================================================
local HERO_QUIRK_SLOTS = {
    { slot = 1, drawId = 920001, itemId = 10030, name = "Slot 1 (Red Core)", short = "Red Core" },
    { slot = 2, drawId = 920002, itemId = 10031, name = "Slot 2 (Yellow Core)", short = "Yellow Core" },
    { slot = 3, drawId = 920003, itemId = 10032, name = "Slot 3 (Blue Core)", short = "Blue Core" },
}

local WEAPON_QUIRK_SLOTS = {
    { slot = 1, drawId = 960001, itemId = 10325, name = "Slot 1 (Stone 1)", short = "Wpn Stone 1" },
    { slot = 2, drawId = 960002, itemId = 10349, name = "Slot 2 (Stone 2)", short = "Wpn Stone 2" },
    { slot = 3, drawId = 960003, itemId = 10350, name = "Slot 3 (Stone 3)", short = "Wpn Stone 3" },
}

local EQUIP_GRADE_SLOTS = {
    { slot = 1, drawId = 980001, itemId = 10340, name = "Slot 1 (Weapon Equip)", short = "G-Stone 1" },
    { slot = 2, drawId = 980002, itemId = 10341, name = "Slot 2 (Armor Equip)", short = "G-Stone 2" },
    { slot = 3, drawId = 980003, itemId = 10342, name = "Slot 3 (Accessory Equip)", short = "G-Stone 3" },
}

local QUIRK_SPEED_MODES = {
    { name = "⚡ Speed: FAST (0.15s)", delay = 0.15 },
    { name = "⏱️ Speed: NORMAL (0.40s)", delay = 0.40 },
    { name = "🚀 Speed: TURBO (0.08s)", delay = 0.08 },
}

local QUIRK_PRESET_MODES = {
    { name = "🎯 Target: 🌟 Mythic Only (Q5+)", minScore = 5 },
    { name = "🎯 Target: ✨ Leg + Mythic (Q4+)", minScore = 4 },
    { name = "🎯 Target: 📝 Custom Locked Quirks", minScore = 0 },
}

local GRADE_PRESET_MODES = {
    { name = "🎯 Target: 👑 Primordial+ (G+)", minScore = 8 },
    { name = "🎯 Target: 🌟 Mythic+ (S+)", minScore = 6 },
    { name = "🎯 Target: ⚡ Transcendent (M)", minScore = 10 },
    { name = "🎯 Target: 📝 Custom Locked Grades", minScore = 0 },
}

local isQuirkRunning = false
local quirkTypeIndex = 1   -- 1 = 👤 Hero Quirk, 2 = ⚔️ Weapon Quirk, 3 = 🛡️ Equip Grade
local quirkSlotIndex = 1   -- 1 = Slot 1, 2 = Slot 2, 3 = Slot 3
local quirkSpeedIndex = 1  -- 1 = Fast (0.15s)
local quirkPresetIndex = 1 -- 1 = Mythic Only / Primordial+
local quirkCustomTargets = {} -- [targetId] = true
local quirkRollCount = 0

local STATIC_QUIRK_POOLS = {
    [920001] = {
        { Id = 99001, QuirksName = "Silver Purse", Score = 1, QuirksDes = "Gold drop +5%" },
        { Id = 99002, QuirksName = "Raw Strength", Score = 1, QuirksDes = "Attack +5%" },
        { Id = 99003, QuirksName = "Tiny Luck", Score = 1, QuirksDes = "Arise Luck +3%" },
        { Id = 99004, QuirksName = "Precise Strike", Score = 2, QuirksDes = "Attack +8%" },
        { Id = 99005, QuirksName = "Combo Rhythm", Score = 2, QuirksDes = "Attack Speed +7%" },
        { Id = 99006, QuirksName = "Lucky Charm", Score = 2, QuirksDes = "Arise Luck +5%" },
        { Id = 99007, QuirksName = "Gold Sense", Score = 3, QuirksDes = "Gold drop +12%" },
        { Id = 99008, QuirksName = "Berserker\'s Rage", Score = 3, QuirksDes = "Attack +12%" },
        { Id = 99009, QuirksName = "Rapid Slash", Score = 3, QuirksDes = "Attack Speed +10%" },
        { Id = 99010, QuirksName = "Godslayer", Score = 4, QuirksDes = "Attack +25%,Gold drop +20%" },
        { Id = 99011, QuirksName = "Phantom Rush", Score = 4, QuirksDes = "SPD +50%,Attack +20%" },
        { Id = 99012, QuirksName = "Legend Hunter", Score = 4, QuirksDes = "Equip Drop +20%,Arise Luck +15%" },
        { Id = 99013, QuirksName = "Midas Touch", Score = 5, QuirksDes = "Gold drop +50%,Equip Drop +20%" },
        { Id = 99014, QuirksName = "Hyper Sprint", Score = 5, QuirksDes = "Attack +50%,Attack Speed +20%" },
        { Id = 99015, QuirksName = "Time Skipper", Score = 5, QuirksDes = "SPD +150%,Attack +40%" },
        { Id = 99016, QuirksName = "Cosmic Luck", Score = 5, QuirksDes = "Gold drop +120%,Equip Drop +40%,Arise Luck +40%" },
        { Id = 99017, QuirksName = "Destiny Rewriter", Score = 5, QuirksDes = "SPD +300%,Attack +60%,Attack Speed +60%" },
        { Id = 99018, QuirksName = "Final Judgment", Score = 5, QuirksDes = "Attack +150%,Attack Speed +40%,SPD +100%" },
        { Id = 99109, QuirksName = "Golden Era", Score = 6, QuirksDes = "Gold drop +300%,Equip Drop +80%,Arise Luck +60%" },
        { Id = 99110, QuirksName = "The Chosen Singularity", Score = 6, QuirksDes = "SPD +450%,Attack +120%,Arise Luck +80%" },
        { Id = 99111, QuirksName = "Axiom of Value", Score = 6, QuirksDes = "Attack +300%,Gold drop +400%,SPD +200%" },
    },
    [920002] = {
        { Id = 99019, QuirksName = "Thrifty Novice", Score = 1, QuirksDes = "Upgrade Cost - 5%" },
        { Id = 99020, QuirksName = "Sharp Instinct", Score = 1, QuirksDes = "Crit Rate +5%" },
        { Id = 99021, QuirksName = "Mana Surge", Score = 1, QuirksDes = "Skill DMG +4%" },
        { Id = 99022, QuirksName = "Meticulous", Score = 2, QuirksDes = "Upgrade Cost - 8%" },
        { Id = 99023, QuirksName = "Keen Eyes", Score = 2, QuirksDes = "Crit Rate +7%" },
        { Id = 99024, QuirksName = "Elemental Affinity", Score = 2, QuirksDes = "Skill DMG +6%" },
        { Id = 99025, QuirksName = "Resource Master", Score = 3, QuirksDes = "Upgrade Cost - 12%" },
        { Id = 99026, QuirksName = "Killer Instinct", Score = 3, QuirksDes = "Crit Rate +10%" },
        { Id = 99027, QuirksName = "Arcane Mastery", Score = 3, QuirksDes = "Skill DMG +8%" },
        { Id = 99028, QuirksName = "Combat Optimization", Score = 4, QuirksDes = "All DMG +8%,Item Drop +5%" },
        { Id = 99029, QuirksName = "Efficient Destruction", Score = 4, QuirksDes = "Upgrade Cost - 20%,Skill DMG +20%" },
        { Id = 99030, QuirksName = "Savage Blow", Score = 4, QuirksDes = "Crit Rate +15%,Crit DMG +15%" },
        { Id = 99031, QuirksName = "Resource Conqueror", Score = 5, QuirksDes = "Item Drop +20%,Upgrade Cost - 30%" },
        { Id = 99032, QuirksName = "Elemental Overload", Score = 5, QuirksDes = "All DMG +10%,Skill DMG +50%" },
        { Id = 99033, QuirksName = "Crimson Executioner", Score = 5, QuirksDes = "Crit Rate +40%,Crit DMG +40%" },
        { Id = 99034, QuirksName = "God\'s Gift", Score = 5, QuirksDes = "All DMG +20%,Upgrade Cost - 50%,Item Drop +50%" },
        { Id = 99035, QuirksName = "Apocalypse Carnival", Score = 5, QuirksDes = "Skill DMG +100%,Crit Rate +50%,Crit DMG +50%" },
        { Id = 99036, QuirksName = "Divine Judgment", Score = 5, QuirksDes = "Crit Rate +60%,Crit DMG +60%,All DMG +15%" },
        { Id = 99112, QuirksName = "Celestial Benediction", Score = 6, QuirksDes = "All DMG +40%,Upgrade Cost - 90%,Item Drop +90%" },
        { Id = 99113, QuirksName = "Eclipse Masquerade", Score = 6, QuirksDes = "Skill DMG +200%,Crit Rate +80%,Crit DMG +80%" },
        { Id = 99114, QuirksName = "Sovereign Verdict", Score = 6, QuirksDes = "Crit Rate +90%,Crit DMG +90%,All DMG +35%" },
    },
    [920003] = {
        { Id = 99037, QuirksName = "Awakening Will", Score = 1, QuirksDes = "All ATK +1%" },
        { Id = 99038, QuirksName = "Omen of Doom", Score = 1, QuirksDes = "Divine Strike Chance +1%" },
        { Id = 99041, QuirksName = "Breath of the End", Score = 2, QuirksDes = "Divine Strike Chance +2%" },
        { Id = 99042, QuirksName = "Sharp Edge", Score = 2, QuirksDes = "All Crit Rate +2%" },
        { Id = 99043, QuirksName = "Boiling Fury", Score = 3, QuirksDes = "All ATK +3%" },
        { Id = 99045, QuirksName = "Breaking Power", Score = 3, QuirksDes = "All Crit Rate +3%" },
        { Id = 99047, QuirksName = "Whisper of Death", Score = 4, QuirksDes = "Divine Strike Chance +5%,Divine Strike DMG +5%" },
        { Id = 99048, QuirksName = "Annihilation Boost", Score = 4, QuirksDes = "All Crit Rate +6%,All Crit DMG +6%" },
        { Id = 99049, QuirksName = "Slayer\'s Instinct", Score = 5, QuirksDes = "All ATK +12%,Divine Strike Chance +6%" },
        { Id = 99050, QuirksName = "Harbinger of Ruin", Score = 5, QuirksDes = "Divine Strike Chance +10%,Divine Strike DMG +10%" },
        { Id = 99052, QuirksName = "Godslayer\'s Fury", Score = 5, QuirksDes = "All ATK +25%,Divine Strike Chance +8%,All Crit Rate +8%" },
        { Id = 99053, QuirksName = "Deicide\'s Endgame", Score = 5, QuirksDes = "Divine Strike Chance +20%,Divine Strike DMG +20%,All Crit Rate +10%" },
        { Id = 99054, QuirksName = "Final Arbiter", Score = 5, QuirksDes = "All Crit Rate +22%,All Crit DMG +22%,Divine Strike Chance +6%" },
        { Id = 99115, QuirksName = "Cosmic Cataclysm", Score = 6, QuirksDes = "All ATK +70%,Divine Strike Chance +12%,All Crit Rate +12%" },
        { Id = 99116, QuirksName = "Omega Oblivion", Score = 6, QuirksDes = "Divine Strike Chance +30%,Divine Strike DMG +40%,All Crit Rate +14%" },
        { Id = 99117, QuirksName = "Sovereign Axiom", Score = 6, QuirksDes = "All Crit Rate +30%,All Crit DMG +30%,Divine Strike Chance +10%" },
    },
    [960001] = {
        { Id = 99055, QuirksName = "Improved Drop Rate", Score = 1, QuirksDes = "Equip Drop +3%" },
        { Id = 99056, QuirksName = "Party ATK", Score = 1, QuirksDes = "All ATK +1%" },
        { Id = 99057, QuirksName = "Divine Proc Chance", Score = 1, QuirksDes = "Divine Strike Chance +1%" },
        { Id = 99058, QuirksName = "Team Crit Rate", Score = 2, QuirksDes = "All Crit Rate +2%" },
        { Id = 99059, QuirksName = "Group Skill DMG", Score = 2, QuirksDes = "All Skill DMG +3%" },
        { Id = 99060, QuirksName = "Serendipity", Score = 2, QuirksDes = "Arise Luck +6%" },
        { Id = 99061, QuirksName = "Master Looter", Score = 3, QuirksDes = "Equip Drop +7%" },
        { Id = 99062, QuirksName = "Gold Gain", Score = 3, QuirksDes = "Gold drop +15%" },
        { Id = 99063, QuirksName = "Divine Intervention", Score = 3, QuirksDes = "Divine Strike Chance +3%" },
        { Id = 99064, QuirksName = "Item Drop Rate", Score = 4, QuirksDes = "Item Drop +8%,Arise Luck +12%" },
        { Id = 99065, QuirksName = "Critical Resonance", Score = 4, QuirksDes = "All Crit Rate +5%,All Crit DMG +5%" },
        { Id = 99066, QuirksName = "Prosperous Hunter", Score = 4, QuirksDes = "Equip Drop +15%,Gold drop +20%" },
        { Id = 99067, QuirksName = "Celestial Onslaught", Score = 5, QuirksDes = "Divine Strike Chance +10%,Divine Strike DMG +10%" },
        { Id = 99068, QuirksName = "Lucky Scavenger", Score = 5, QuirksDes = "Gold drop +50%,Arise Luck +25%" },
        { Id = 99069, QuirksName = "Titan\'s Wrath", Score = 5, QuirksDes = "All ATK +10%,All Skill DMG +10%" },
        { Id = 99070, QuirksName = "Omnipotent Benefactor", Score = 5, QuirksDes = "Gold drop +120%,Equip Drop +40%,Item Drop +50%" },
        { Id = 99071, QuirksName = "Archangel\'s Judgment", Score = 5, QuirksDes = "All Skill DMG +25%,Divine Strike Chance +20%,Divine Strike DMG +20%" },
        { Id = 99072, QuirksName = "Avatar of Destruction", Score = 5, QuirksDes = "All ATK +15%,All Skill DMG +15%,All Crit Rate +15%" },
        { Id = 99118, QuirksName = "Eternal Sovereign", Score = 6, QuirksDes = "Gold drop +240%,Equip Drop +80%,Item Drop +80%" },
        { Id = 99119, QuirksName = "Seraphic Verdict", Score = 6, QuirksDes = "All Skill DMG +50%,Divine Strike Chance +40%,Divine Strike DMG +40%" },
        { Id = 99120, QuirksName = "Doombringer Ascendant", Score = 6, QuirksDes = "All ATK +30%,All Skill DMG +30%,All Crit Rate +30%" },
    },
    [960002] = {
        { Id = 99073, QuirksName = "Improved Drop Rate", Score = 1, QuirksDes = "Equip Drop +3%" },
        { Id = 99074, QuirksName = "Party ATK", Score = 1, QuirksDes = "All ATK +1%" },
        { Id = 99075, QuirksName = "Divine Proc Chance", Score = 1, QuirksDes = "Divine Strike Chance +1%" },
        { Id = 99076, QuirksName = "Team Crit Rate", Score = 2, QuirksDes = "All Crit Rate +2%" },
        { Id = 99077, QuirksName = "Group Skill DMG", Score = 2, QuirksDes = "All Skill DMG +3%" },
        { Id = 99078, QuirksName = "Serendipity", Score = 2, QuirksDes = "Arise Luck +6%" },
        { Id = 99079, QuirksName = "Master Looter", Score = 3, QuirksDes = "Equip Drop +7%" },
        { Id = 99080, QuirksName = "Gold Gain", Score = 3, QuirksDes = "Gold drop +15%" },
        { Id = 99081, QuirksName = "Divine Intervention", Score = 3, QuirksDes = "Divine Strike Chance +3%" },
        { Id = 99082, QuirksName = "Item Drop Rate", Score = 4, QuirksDes = "Item Drop +8%,Arise Luck +12%" },
        { Id = 99083, QuirksName = "Critical Resonance", Score = 4, QuirksDes = "All Crit Rate +5%,All Crit DMG +5%" },
        { Id = 99084, QuirksName = "Prosperous Hunter", Score = 4, QuirksDes = "Equip Drop +15%,Gold drop +20%" },
        { Id = 99085, QuirksName = "Celestial Onslaught", Score = 5, QuirksDes = "Divine Strike Chance +10%,Divine Strike DMG +10%" },
        { Id = 99086, QuirksName = "Lucky Scavenger", Score = 5, QuirksDes = "Gold drop +50%,Arise Luck +25%" },
        { Id = 99087, QuirksName = "Titan\'s Wrath", Score = 5, QuirksDes = "All ATK +10%,All Skill DMG +10%" },
        { Id = 99088, QuirksName = "Omnipotent Benefactor", Score = 5, QuirksDes = "Gold drop +120%,Equip Drop +40%,Item Drop +50%" },
        { Id = 99089, QuirksName = "Archangel\'s Judgment", Score = 5, QuirksDes = "All Skill DMG +25%,Divine Strike Chance +20%,Divine Strike DMG +20%" },
        { Id = 99090, QuirksName = "Avatar of Destruction", Score = 5, QuirksDes = "All ATK +15%,All Skill DMG +15%,All Crit Rate +15%" },
        { Id = 99121, QuirksName = "Eternal Sovereign", Score = 6, QuirksDes = "Gold drop +240%,Equip Drop +80%,Item Drop +80%" },
        { Id = 99122, QuirksName = "Seraphic Verdict", Score = 6, QuirksDes = "All Skill DMG +50%,Divine Strike Chance +40%,Divine Strike DMG +40%" },
        { Id = 99123, QuirksName = "Doombringer Ascendant", Score = 6, QuirksDes = "All ATK +30%,All Skill DMG +30%,All Crit Rate +30%" },
    },
    [960003] = {
        { Id = 99091, QuirksName = "Improved Drop Rate", Score = 1, QuirksDes = "Equip Drop +3%" },
        { Id = 99092, QuirksName = "Party ATK", Score = 1, QuirksDes = "All ATK +1%" },
        { Id = 99093, QuirksName = "Divine Proc Chance", Score = 1, QuirksDes = "Divine Strike Chance +1%" },
        { Id = 99094, QuirksName = "Team Crit Rate", Score = 2, QuirksDes = "All Crit Rate +2%" },
        { Id = 99095, QuirksName = "Group Skill DMG", Score = 2, QuirksDes = "All Skill DMG +3%" },
        { Id = 99096, QuirksName = "Serendipity", Score = 2, QuirksDes = "Arise Luck +6%" },
        { Id = 99097, QuirksName = "Master Looter", Score = 3, QuirksDes = "Equip Drop +7%" },
        { Id = 99098, QuirksName = "Gold Gain", Score = 3, QuirksDes = "Gold drop +15%" },
        { Id = 99099, QuirksName = "Divine Intervention", Score = 3, QuirksDes = "Divine Strike Chance +3%" },
        { Id = 99100, QuirksName = "Item Drop Rate", Score = 4, QuirksDes = "Item Drop +8%,Arise Luck +12%" },
        { Id = 99101, QuirksName = "Critical Resonance", Score = 4, QuirksDes = "All Crit Rate +5%,All Crit DMG +5%" },
        { Id = 99102, QuirksName = "Prosperous Hunter", Score = 4, QuirksDes = "Equip Drop +15%,Gold drop +20%" },
        { Id = 99103, QuirksName = "Celestial Onslaught", Score = 5, QuirksDes = "Divine Strike Chance +10%,Divine Strike DMG +10%" },
        { Id = 99104, QuirksName = "Lucky Scavenger", Score = 5, QuirksDes = "Gold drop +50%,Arise Luck +25%" },
        { Id = 99105, QuirksName = "Titan\'s Wrath", Score = 5, QuirksDes = "All ATK +10%,All Skill DMG +10%" },
        { Id = 99106, QuirksName = "Omnipotent Benefactor", Score = 5, QuirksDes = "Gold drop +120%,Equip Drop +40%,Item Drop +50%" },
        { Id = 99107, QuirksName = "Archangel\'s Judgment", Score = 5, QuirksDes = "All Skill DMG +25%,Divine Strike Chance +20%,Divine Strike DMG +20%" },
        { Id = 99108, QuirksName = "Avatar of Destruction", Score = 5, QuirksDes = "All ATK +15%,All Skill DMG +15%,All Crit Rate +15%" },
        { Id = 99124, QuirksName = "Eternal Sovereign", Score = 6, QuirksDes = "Gold drop +240%,Equip Drop +80%,Item Drop +80%" },
        { Id = 99125, QuirksName = "Seraphic Verdict", Score = 6, QuirksDes = "All Skill DMG +50%,Divine Strike Chance +40%,Divine Strike DMG +40%" },
        { Id = 99126, QuirksName = "Doombringer Ascendant", Score = 6, QuirksDes = "All ATK +30%,All Skill DMG +30%,All Crit Rate +30%" },
    },
}


local STATIC_EQUIP_GRADE_POOLS = {
    [980001] = {
        { Id = 990001, Name = "E", Desc = "Initial", Score = 1, Scale = 100 },
        { Id = 990002, Name = "D", Desc = "Uncommon", Score = 2, Scale = 115 },
        { Id = 990003, Name = "C", Desc = "Rare", Score = 3, Scale = 130 },
        { Id = 990004, Name = "B", Desc = "Epic", Score = 4, Scale = 150 },
        { Id = 990005, Name = "A", Desc = "Legendary", Score = 5, Scale = 200 },
        { Id = 990006, Name = "S", Desc = "Mythic", Score = 6, Scale = 300 },
        { Id = 990007, Name = "SS", Desc = "Celestial", Score = 7, Scale = 600 },
        { Id = 990008, Name = "G", Desc = "Primordial", Score = 8, Scale = 1100 },
        { Id = 990009, Name = "N", Desc = "Ethereal", Score = 9, Scale = 2100 },
        { Id = 990010, Name = "M", Desc = "Transcendent", Score = 10, Scale = 5100 },
    },
    [980002] = {
        { Id = 990011, Name = "E", Desc = "Initial", Score = 1, Scale = 100 },
        { Id = 990012, Name = "D", Desc = "Uncommon", Score = 2, Scale = 115 },
        { Id = 990013, Name = "C", Desc = "Rare", Score = 3, Scale = 130 },
        { Id = 990014, Name = "B", Desc = "Epic", Score = 4, Scale = 150 },
        { Id = 990015, Name = "A", Desc = "Legendary", Score = 5, Scale = 200 },
        { Id = 990016, Name = "S", Desc = "Mythic", Score = 6, Scale = 300 },
        { Id = 990017, Name = "SS", Desc = "Celestial", Score = 7, Scale = 600 },
        { Id = 990018, Name = "G", Desc = "Primordial", Score = 8, Scale = 1100 },
        { Id = 990019, Name = "N", Desc = "Ethereal", Score = 9, Scale = 2100 },
        { Id = 990020, Name = "M", Desc = "Transcendent", Score = 10, Scale = 5100 },
    },
    [980003] = {
        { Id = 990021, Name = "E", Desc = "Initial", Score = 1, Scale = 100 },
        { Id = 990022, Name = "D", Desc = "Uncommon", Score = 2, Scale = 115 },
        { Id = 990023, Name = "C", Desc = "Rare", Score = 3, Scale = 130 },
        { Id = 990024, Name = "B", Desc = "Epic", Score = 4, Scale = 150 },
        { Id = 990025, Name = "A", Desc = "Legendary", Score = 5, Scale = 200 },
        { Id = 990026, Name = "S", Desc = "Mythic", Score = 6, Scale = 300 },
        { Id = 990027, Name = "SS", Desc = "Celestial", Score = 7, Scale = 600 },
        { Id = 990028, Name = "G", Desc = "Primordial", Score = 8, Scale = 1100 },
        { Id = 990029, Name = "N", Desc = "Ethereal", Score = 9, Scale = 2100 },
        { Id = 990030, Name = "M", Desc = "Transcendent", Score = 10, Scale = 5100 },
    },
}

local function getQuirksForDraw(drawId)
    local list = {}
    if drawId >= 980001 and drawId <= 980003 then
        -- Equip Grade Pool
        pcall(function()
            if ConfigManager and ConfigManager.GetConfig then
                local gCfg = ConfigManager.GetConfig("HeroEquipGrade")
                if gCfg and gCfg.GetDatasByField then
                    local datas = gCfg:GetDatasByField("DrawId", drawId)
                    if datas and #datas > 0 then
                        list = datas
                    end
                end
            end
        end)
        if #list == 0 and STATIC_EQUIP_GRADE_POOLS[drawId] then
            list = STATIC_EQUIP_GRADE_POOLS[drawId]
        end
        for _, g in ipairs(list) do
            if not g.QuirksName then g.QuirksName = "Grade " .. (g.Name or "") end
            if not g.QuirksDes then g.QuirksDes = (g.Desc or "") .. string.format(" (x%d%%)", g.Scale or 100) end
            if not g.Score then g.Score = g.Order or 1 end
            g.Quality = g.Score
        end
        return list
    end

    pcall(function()
        if ConfigManager and ConfigManager.GetConfig then
            local qCfg = ConfigManager.GetConfig("QuirksNew")
            if qCfg and qCfg.GetDatasByField then
                local datas = qCfg:GetDatasByField("DrawId", drawId)
                if datas and #datas > 0 then
                    list = datas
                end
            end
        end
    end)
    if #list == 0 and STATIC_QUIRK_POOLS[drawId] then
        list = STATIC_QUIRK_POOLS[drawId]
    end
    return list
end

local function isTargetQuirk(qId, qCfg)
    if not qId then return false end
    local score = 1
    if qCfg then
        score = qCfg.Score or qCfg.Order or qCfg.Quality or 1
    end
    if quirkTypeIndex == 3 then
        -- โหมดสุ่ม Grade อุปกรณ์ (Score 1..10: E=1, D=2, C=3, B=4, A=5, S=6, SS=7, G=8, N=9, M=10)
        if quirkPresetIndex == 1 then
            return score >= 8 -- G, N, M (Primordial ขึ้นไป)
        elseif quirkPresetIndex == 2 then
            return score >= 6 -- S, SS, G, N, M (Mythic ขึ้นไป)
        elseif quirkPresetIndex == 3 then
            return score >= 10 -- M Only (Transcendent ระดับสูงสุด)
        elseif quirkPresetIndex == 4 then
            return quirkCustomTargets[qId] == true
        end
        return score >= 8
    else
        -- โหมดสุ่ม Quirk ตัวละคร & อาวุธ (Score 1..6)
        if quirkPresetIndex == 1 then
            return score >= 5
        elseif quirkPresetIndex == 2 then
            return score >= 4
        elseif quirkPresetIndex == 3 then
            return quirkCustomTargets[qId] == true
        end
        return score >= 5
    end
end

local function getCurrentQuirkEntity()
    ensureManagers()
    local entityGuid = nil
    local entityName = "None"
    local currentQuirkId = nil
    local currentQuirkName = "None"

    if quirkTypeIndex == 1 then
        -- Hero Quirk
        -- 1. ตรวจสอบจาก QuirkNewPanel ที่เปิดอยู่บนจอเกมก่อนเป็นอันดับแรก
        pcall(function()
            if UIManager and UIManager.panelDict then
                local qp = UIManager.panelDict["QuirkNewPanel"]
                if qp and qp.selectHeroGuid and PlayerManager and PlayerManager.localPlayerData and PlayerManager.localPlayerData.heros and PlayerManager.localPlayerData.heros[qp.selectHeroGuid] then
                    entityGuid = qp.selectHeroGuid
                end
            end
        end)

        -- 2. ถ้าไม่ได้เปิด ให้ค้นหาตัวที่ Equip อยู่
        if not entityGuid and PlayerManager and PlayerManager.localPlayerData and PlayerManager.localPlayerData.heros then
            for guid, h in pairs(PlayerManager.localPlayerData.heros) do
                if h.isEquip == true or h.isFight == true or h.isMain == true then
                    entityGuid = guid
                    break
                end
            end
            -- 3. ถ้าไม่มีตัว Equip ให้หยิบตัวแรกในกระเป๋า
            if not entityGuid then
                for guid, _ in pairs(PlayerManager.localPlayerData.heros) do
                    entityGuid = guid
                    break
                end
            end
        end

        if entityGuid and PlayerManager and PlayerManager.localPlayerData and PlayerManager.localPlayerData.heros then
            local h = PlayerManager.localPlayerData.heros[entityGuid]
            if h then
                local hId = h.id or h.heroId or h.ConfigId
                local cfg = nil
                pcall(function()
                    if ConfigManager and ConfigManager.GetConfig then
                        cfg = ConfigManager.GetConfig("HeroConfig"):GetDataById(hId)
                    end
                end)
                entityName = (cfg and cfg.RoleName) or (h.name or ("Hero " .. tostring(hId)))
                if h.quirks and h.quirks[quirkSlotIndex] then
                    currentQuirkId = h.quirks[quirkSlotIndex]
                end
            end
        end
    elseif quirkTypeIndex == 2 then
        -- Weapon Quirk
        pcall(function()
            if UIManager and UIManager.panelDict then
                local wp = UIManager.panelDict["QuirkWeaponPanel"]
                if wp and wp.selectWeaponGuid and PlayerManager and PlayerManager.localPlayerData and PlayerManager.localPlayerData.weapons and PlayerManager.localPlayerData.weapons[wp.selectWeaponGuid] then
                    entityGuid = wp.selectWeaponGuid
                end
            end
        end)

        if not entityGuid and PlayerManager and PlayerManager.localPlayerData and PlayerManager.localPlayerData.weapons then
            for guid, w in pairs(PlayerManager.localPlayerData.weapons) do
                if w.isEquip == true then
                    entityGuid = guid
                    break
                end
            end
            if not entityGuid then
                for guid, _ in pairs(PlayerManager.localPlayerData.weapons) do
                    entityGuid = guid
                    break
                end
            end
        end

        if entityGuid and PlayerManager and PlayerManager.localPlayerData and PlayerManager.localPlayerData.weapons then
            local w = PlayerManager.localPlayerData.weapons[entityGuid]
            if w then
                local wId = w.id or w.weaponId or w.ConfigId
                local cfg = nil
                pcall(function()
                    if ConfigManager and ConfigManager.GetConfig then
                        cfg = ConfigManager.GetConfig("Weapon"):GetDataById(wId)
                    end
                end)
                entityName = (cfg and cfg.Name) or (w.name or ("Weapon " .. tostring(wId)))
                if w.quirks and w.quirks[quirkSlotIndex] then
                    currentQuirkId = w.quirks[quirkSlotIndex]
                end
            end
        end
    elseif quirkTypeIndex == 3 then
        -- Equip Grade
        pcall(function()
            if UIManager and UIManager.panelDict then
                local hp = UIManager.panelDict["HeroEquipGradePanel"]
                if hp and hp.selectHeroEquipGuid and PlayerManager and PlayerManager.localPlayerData and PlayerManager.localPlayerData.heroEquips and PlayerManager.localPlayerData.heroEquips[hp.selectHeroEquipGuid] then
                    entityGuid = hp.selectHeroEquipGuid
                end
            end
        end)

        if not entityGuid and PlayerManager and PlayerManager.localPlayerData and PlayerManager.localPlayerData.heroEquips then
            for guid, eq in pairs(PlayerManager.localPlayerData.heroEquips) do
                if eq.isEquip == true and (eq.type == quirkSlotIndex or eq.HeroEquipType == quirkSlotIndex) then
                    entityGuid = guid
                    break
                end
            end
            if not entityGuid then
                for guid, eq in pairs(PlayerManager.localPlayerData.heroEquips) do
                    if eq.type == quirkSlotIndex or eq.HeroEquipType == quirkSlotIndex then
                        entityGuid = guid
                        break
                    end
                end
            end
            if not entityGuid then
                for guid, _ in pairs(PlayerManager.localPlayerData.heroEquips) do
                    entityGuid = guid
                    break
                end
            end
        end

        if entityGuid and PlayerManager and PlayerManager.localPlayerData and PlayerManager.localPlayerData.heroEquips then
            local eq = PlayerManager.localPlayerData.heroEquips[entityGuid]
            if eq then
                local typeNames = { [1] = "Weapon Equip", [2] = "Armor Equip", [3] = "Acc Equip" }
                local tName = typeNames[eq.type or quirkSlotIndex] or ("Equip " .. tostring(eq.type or quirkSlotIndex))
                entityName = tName
                currentQuirkId = eq.grade
            end
        end
    end

    if currentQuirkId and currentQuirkId ~= 0 then
        if quirkTypeIndex == 3 then
            pcall(function()
                if ConfigManager and ConfigManager.GetConfig then
                    local gCfg = ConfigManager.GetConfig("HeroEquipGrade"):GetDataById(currentQuirkId)
                    if gCfg then
                        currentQuirkName = "Grade " .. (gCfg.Name or "") .. " (" .. (gCfg.Desc or "") .. ")"
                    end
                end
            end)
            if currentQuirkName == "None" and STATIC_EQUIP_GRADE_POOLS then
                local slots = EQUIP_GRADE_SLOTS
                local drawId = slots[quirkSlotIndex].drawId
                if STATIC_EQUIP_GRADE_POOLS[drawId] then
                    for _, sg in ipairs(STATIC_EQUIP_GRADE_POOLS[drawId]) do
                        if sg.Id == currentQuirkId then
                            currentQuirkName = "Grade " .. sg.Name .. " (" .. sg.Desc .. ")"
                            break
                        end
                    end
                end
            end
        else
            pcall(function()
                if ConfigManager and ConfigManager.GetConfig then
                    local qCfg = ConfigManager.GetConfig("QuirksNew"):GetDataById(currentQuirkId)
                    if qCfg then
                        currentQuirkName = qCfg.QuirksName or ("Quirk " .. tostring(currentQuirkId))
                    end
                end
            end)
            if currentQuirkName == "None" then
                local slots = (quirkTypeIndex == 1) and HERO_QUIRK_SLOTS or WEAPON_QUIRK_SLOTS
                local drawId = slots[quirkSlotIndex].drawId
                if STATIC_QUIRK_POOLS[drawId] then
                    for _, sq in ipairs(STATIC_QUIRK_POOLS[drawId]) do
                        if sq.Id == currentQuirkId then
                            currentQuirkName = sq.QuirksName
                            break
                        end
                    end
                end
            end
        end
    end

    return entityGuid, entityName, currentQuirkId, currentQuirkName
end

local function getQuirkCoreCount()
    ensureManagers()
    local slots = (quirkTypeIndex == 1 and HERO_QUIRK_SLOTS) or (quirkTypeIndex == 2 and WEAPON_QUIRK_SLOTS) or EQUIP_GRADE_SLOTS
    local slotData = slots[quirkSlotIndex] or slots[1]
    local itemId = slotData.itemId
    local count = 0

    pcall(function()
        if PlayerEntityHelper and PlayerEntityHelper.GetItemCount and PlayerManager and PlayerManager.localPlayerData then
            count = PlayerEntityHelper.GetItemCount(PlayerManager.localPlayerData, itemId)
        end
    end)

    if count <= 0 then
        pcall(function()
            if PlayerManager and PlayerManager.localPlayerData and PlayerManager.localPlayerData.items then
                for _, it in pairs(PlayerManager.localPlayerData.items) do
                    if it.itemId == itemId or it.id == itemId then
                        count = it.count or 0
                        break
                    end
                end
            end
        end)
    end

    -- Fallback: อ่านจาก UI ของตัวเกมโดยตรง (เช่น "1.5M")
    if count <= 0 then
        pcall(function()
            if UIManager and UIManager.panelDict then
                local panelName = (quirkTypeIndex == 3 and "HeroEquipGradePanel") or (quirkTypeIndex == 2 and "QuirkWeaponPanel") or "QuirkNewPanel"
                local panel = UIManager.panelDict[panelName]
                if panel and panel.itemFrame and panel.itemFrame.GoldText and panel.itemFrame.GoldText.Text ~= "" then
                    local txt = panel.itemFrame.GoldText.Text
                    if txt:find("M") then
                        local n = tonumber(txt:gsub("M", "")) or 1
                        count = math.floor(n * 1000000)
                    elseif txt:find("K") then
                        local n = tonumber(txt:gsub("K", "")) or 1
                        count = math.floor(n * 1000)
                    else
                        count = tonumber(txt) or 0
                    end
                end
            end
        end)
    end

    return count, slotData
end

local function getCurrentTierDefinitions()
    return (raidTypeIndex == 1) and NORMAL_TIER_DEFINITIONS or ASCENSION_TIER_DEFINITIONS
end

local function getCurrentSelectedTiers()
    return (raidTypeIndex == 1) and selectedNormalTiers or selectedAscTiers
end

local function getSelectedTiersText()
    local curMap = getCurrentMapConfig()
    if curMap and curMap.isEvent then
        return "Tier: Event Only"
    end

    local defs = getCurrentTierDefinitions()
    local tiers = getCurrentSelectedTiers()

    local names = {}
    local count = 0
    for i = 1, 10 do
        if tiers[i] and defs[i] then
            count = count + 1
            table.insert(names, defs[i].name)
        end
    end

    if count == 10 then
        return (raidTypeIndex == 1) and "Tier: All [D-ULT]" or "Tier: All [E-M]"
    elseif count == 0 then
        return "Tier: None (คลิกเพื่อเลือก)"
    elseif count <= 3 then
        return "Tier: " .. table.concat(names, ", ")
    else
        return string.format("Tier: %s, %s + %d more", names[1], names[2], count - 2)
    end
end

local isRaidRunning = false
local isFarmRunning = false
local antiAfkEnabled = true
local combatGroundMode = true -- ยืนบนพื้น (ไม่ลอยฟ้า) ตามที่ต้องการ
local bossPriorityEnabled = true
local hideDropsEnabled = false -- false = แสดงผลปกติ, true = ซ่อนของดรอปและป๊อปอัปบนหน้าจอ
local lastMainMapId = 50001 -- แมพหลักล่าสุดที่ผู้เล่นยืนอยู่จริง (ปลอดภัยเสมอ 100%)
local safePlatform = nil

local raidWinCount = 0
local mobKillCount = 0

local function getRootPart()
    local char = LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

-- ====================================================================
-- Anti-AFK
-- ====================================================================
pcall(function()
    LocalPlayer.Idled:Connect(function()
        if antiAfkEnabled then
            VirtualUser:CaptureController()
            VirtualUser:ClickButton2(Vector2.new())
        end
    end)
end)

-- ====================================================================
-- ====================================================================
-- ระบบ Noclip ขณะเปิดฟาร์มหรือลงเรด (แก้บัคตัวละครชนมอนสเตอร์แล้วกระตุก/ค้าง)
-- [แก้ไข] ปิด CanCollide ที่ตัวมอนสเตอร์ เพื่อไม่ให้ดันตัวผู้เล่น และไม่ทำให้ผู้เล่นตกแมพ/ตก Void
-- ====================================================================
local findTargetRaidEnemy
local findChestInRaid

RunService.Stepped:Connect(function()
    if isFarmRunning or isRaidRunning then
        local enemysFolder = Workspace:FindFirstChild("Enemys")
        if enemysFolder then
            for _, enemy in pairs(enemysFolder:GetChildren()) do
                for _, part in pairs(enemy:GetChildren()) do
                    if part:IsA("BasePart") and part.CanCollide then
                        part.CanCollide = false
                    end
                end
            end
        end

        -- ป้องกันตกเหว / Void ในหอคอย Ascension (50302) เฉพาะขณะกำลังต่อสู้หรือเก็บของ
        local hrp = getRootPart()
        if hrp and isRaidRunning then
            local curMap = MapManager and MapManager.currentMapData and MapManager.currentMapData.mapSlotInfo and MapManager.currentMapData.mapSlotInfo.mapId
            if curMap == 50302 and (safePlatform ~= nil or ... (เหลืออีก 334 KB)
