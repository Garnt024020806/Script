--[[
  The Forge | Mine Rock + Sell Ore + Auto Parry/Boss/Comet/Potion/Forge   (v0.4.1)
  ขุดหิน + ขายแร่ / mine rocks + sell ore

  >>> แก้อะไรไปในเวอร์ชันนี้ (v0.3.1 -> v0.4.0) <<<
  1) รวม Auto Parry + Auto Boss + Auto Comet เข้าสคริปต์เดียว (ท้ายไฟล์) คุยกันผ่านตาราง Addons
     แทน genv.__AutoXxx ปิดสคริปต์ที่เดียวปิดครบ รันซ้ำไม่ซ้อน
  2) config รวมไฟล์เดียว ForgeMineSell_config.json (หัวข้อ addons) ไฟล์เก่าของ addon ยังอ่านย้ายค่าให้ครั้งแรก
  3) แก้ Boss ล้ม/ไม่พร้อมแล้ว farm ยืนนิ่ง: รอบบอสล้มติดกัน failLimit ครั้ง = พักบอส (failPauseSec, ล้มซ้ำพักนานขึ้น)
     ระหว่างพัก farm ทำงานต่อ
  4) Boss บังคับเปิด parry ผ่าน setForced (ไม่เขียนทับค่าที่ผู้ใช้ตั้ง ไม่ติดไฟล์ถ้าปิดกลางบอส)
  5) parry สลับอาวุธ (equipWeapon) ไม่ถูก main แย่งหยิบพิกแอกซ์ระหว่างสลับ (Addons.toolSwapUntil)

  >>> เวอร์ชันก่อนหน้า (v0.3.0 -> v0.3.1) <<<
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
    sellEssence  = true,  -- ขาย Essence ด้วยแท็บ Essence ในหน้า sell
    sellRune     = true,  -- ขาย Rune ด้วยแท็บ Rune ในหน้า sell
    sellInterval = 60,
    sellRarities = {}, -- rarity ที่จะขายผ่าน SellAnywhere (ว่าง = ไม่ขาย)
    mineLoadout  = 0, -- Loadout ที่ใช้ตอนขุดหิน (0 = ไม่ใช้, 1-6 = ช่อง Chips)
    mobLoadout   = 0, -- Loadout ที่ใช้ตอนตีมอน (0 = ไม่ใช้, 1-6 = ช่อง Chips)
    hitDelay     = 0.01,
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
    autoParry    = true,
    parryDelayMs = 120,
    autoComet    = true,
    cometDelayMs = 250,
    autoBoss     = false,
    bossTier     = 1,
    bossCooldown = 600,
    autoPotion   = true,
    potionIntervalMin = 3, -- กิน potion ทุกกี่นาที (1-5)
    potionBuyCount = 3,    -- ซื้อ potion เพิ่มกี่ชิ้นเมื่อหมด (1-10)
    autoForge    = true,
    forgeItemType = "Weapon", -- Weapon / Armor
    forgeOresPerCraft = 4,    -- จำนวนแร่ต่อการ forge 1 ครั้ง (3-10)
    forgePerfect = true,      -- เล่นมินิเกม Melt/Pour/Hammer เป๊ะ 100%
    forgeMelt    = true,
    forgePour    = true,
    forgeMold    = true,
    forgeHammer  = true,
    forgeAccept  = true,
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
        cardSellEssence = "ขาย Essence", cardSellEssenceDesc = "ขาย Essence ในแท็บ Essence ของหน้า sell ตาม rarity ที่เลือก",
        cardSellRune = "ขาย Rune", cardSellRuneDesc = "ขาย Rune ในแท็บ Rune ของหน้า sell ตาม rarity ที่เลือก",
        cardMineLoadout = "Loadout ขุดแร่", cardMineLoadoutDesc = "สลับ Loadout อัตโนมัติก่อนขุดหิน 0 = ไม่ใช้, 1-6 = ช่องใน Loadouts > Chips",
        cardMobLoadout = "Loadout ตีมอน", cardMobLoadoutDesc = "สลับ Loadout อัตโนมัติก่อนตีมอน 0 = ไม่ใช้, 1-6 = ช่องใน Loadouts > Chips",
        loadoutNone = "ไม่ใช้ Loadout",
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
        sellUiKeepBlocked = "ขายผ่าน UI ไม่ได้ตอนตั้งเก็บแร่ไว้ และไม่พบ remote ขาย",
        sold = "ขายแล้ว",
        sellNowBtn = "ขายของตอนนี้ (Manual Test)",
        cardSellTimer = "รอบขายอัตโนมัติ (วินาที)", cardSellTimerDesc = "ตั้งเวลาวนลูปขายแร่อัตโนมัติ 1-180 วินาที (ค่าเริ่มต้น 60)",
        cardKeep = "เก็บแร่ไว้ชนิดละ", cardKeepDesc = "เก็บแร่แต่ละชนิดไว้กี่ชิ้น (ใน rarity ที่เลือก) เกินจากนี้ขายทิ้ง 0 = ขายหมด",
        unstuck = "ยืนค้างนานเกินไป ข้ามหินก้อนนี้", noRockSkipped = "หินที่เหลือถูกข้ามอยู่ รอหินรีเกิด...",
        cardParry = "Auto parry (ปุ่ม P)", cardParryDesc = "บล็อกอัตโนมัติเมื่อมอนเริ่มโจมตี ใช้ได้เมื่อถืออาวุธ (StartBlock)",
        cardParryDelay = "Parry timing (ms)", cardParryDelayDesc = "ดีเลย์แตะครั้งแรกหลังมอนเริ่มโจมตี 0-2000 (ค่าเริ่มต้น 120)",
        cardComet = "Auto comet (ปุ่ม C)", cardCometDesc = "ถ้ามี Comet Rock ในแผนที่ ให้บินไปขุดก่อนงานอื่น",
        cardCometDelay = "Comet hit delay (ms)", cardCometDelayDesc = "ระยะห่างระหว่างการตี comet 80-2000 (ค่าเริ่มต้น 250)",
        cardPotion = "Auto potion", cardPotionDesc = "กิน LuckPotion2 + MinerPotion2 ตามinterval ถ้าหมดจะบินไปซื้อที่ร้านแล้วกลับมาฟาร์มต่อ",
        cardPotionInterval = "Potion interval (นาที)", cardPotionIntervalDesc = "กิน potion ทุกกี่นาที 1-5 (ค่าเริ่มต้น 3)",
        cardPotionBuy = "Potion buy amount", cardPotionBuyDesc = "จำนวน potion ที่ซื้อเพิ่มต่อครั้งเมื่อหมด 1-10 (ค่าเริ่มต้น 3)",
        cardForge = "Auto forge (100% Masterwork)", cardForgeDesc = "บินไปเตา forge เปิดหน้า forge เลือกแร่ใน Stash แล้ว forge อัตโนมัติ เล่นมินิเกม Melt/Pour/Hammer ให้เป๊ะ 100% ทุบแม่พิมพ์เอง แล้วกด Accept วนซ้ำจนกว่าแร่จะหมด",
        cardForgeType = "ประเภทที่ forge", cardForgeTypeDesc = "เลือก Weapon (อาวุธ) หรือ Armor (เกราะ)",
        cardForgeOres = "จำนวนแร่ต่อครั้ง", cardForgeOresDesc = "ใช้แร่กี่ชิ้นต่อการ forge 1 ครั้ง 3-10 (ค่าเริ่มต้น 4) ดึงจาก Stash อัตโนมัติ",
        cardForgePerfect = "Perfect 100% (Masterwork)", cardForgePerfectDesc = "เล่นมินิเกม Melt/Pour/Hammer อัตโนมัติแบบเป๊ะ 100%",
        cardForgeSelectOres = "เลือกแร่ที่ใช้ Forge", cardForgeSelectOresDesc = "เลือกแร่ที่ต้องการใช้ forge (เลือกได้หลายชนิด) ไม่เลือกเลย = ใช้แร่อัตโนมัติจาก Stash",
        cardForgeMelt = "Auto Melt", cardForgeMeltDesc = "เล่นมินิเกมหลอมแร่ (Melt) อัตโนมัติ",
        cardForgePour = "Auto Pour", cardForgePourDesc = "เล่นมินิเกมเทแร่ (Pour) อัตโนมัติ",
        cardForgeMold = "Auto Mold", cardForgeMoldDesc = "คลิกทุบแม่พิมพ์ (Debris.Mold) อัตโนมัติ",
        cardForgeHammer = "Auto Hammer", cardForgeHammerDesc = "ตีดาบ/กดโน้ต Hammer (HammerMinigame & SwordGlow) อัตโนมัติ",
        cardForgeAccept = "Auto Accept", cardForgeAcceptDesc = "กดปุ่ม Accept หลัง Forge เสร็จอัตโนมัติ",
        cardBoss = "Auto boss (ปุ่ม B)", cardBossDesc = "บินไป Boss Gate สร้างปาร์ตี้ ขุดเสาโล่ แล้วตีบอส หยุดรอเมื่อมี Comet",
        cardBossTier = "Boss tier (1-4)", cardBossTierDesc = "1 normal · 2 epic · 3 legendary · 4 mythic",
        cardBossCd = "Boss cooldown wait (s)", cardBossCdDesc = "รอบเกิดบอสตามเวลาจริง (วินาที) 600-3600 (ค่าเริ่มต้น 600 = ทุก 10 นาที) โดน cooldown ในรอบ 00:00-00:10 จะรอถึง 00:11",
        grpCombat = "ต่อสู้: Parry / Comet",
        grpBoss = "บอสออโต้",
        grpPotion = "โพชั่นออโต้",
        grpForge = "ฟอร์จออโต้",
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
        cardSellEssence = "Sell Essence", cardSellEssenceDesc = "Sells Essence in the Essence tab of the sell UI using the selected rarities",
        cardSellRune = "Sell Rune", cardSellRuneDesc = "Sells Rune in the Rune tab of the sell UI using the selected rarities",
        cardMineLoadout = "Mining loadout", cardMineLoadoutDesc = "Auto switch loadout before mining. 0 = off, 1-6 = slot in Loadouts > Chips",
        cardMobLoadout = "Mob loadout", cardMobLoadoutDesc = "Auto switch loadout before hitting mobs. 0 = off, 1-6 = slot in Loadouts > Chips",
        loadoutNone = "No loadout",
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
        sellUiKeepBlocked = "Cannot sell via UI while Keep per ore > 0 without a sell remote",
        sold = "Sold",
        sellNowBtn = "Sell now (Manual Test)",
        cardSellTimer = "Auto sell timer (s)", cardSellTimerDesc = "Loop interval for auto selling ores, 1-180 seconds (default 60)",
        cardKeep = "Keep per ore", cardKeepDesc = "Keep this many of each ore (in selected rarities), sell the extra. 0 = sell all",
        unstuck = "Stuck too long, skipping this rock", noRockSkipped = "Remaining rocks are skipped, waiting for respawn...",
        cardParry = "Auto parry (key P)", cardParryDesc = "Blocks automatically when a mob starts an attack, while holding a weapon (uses StartBlock)",
        cardParryDelay = "Parry timing (ms)", cardParryDelayDesc = "Delay before the first tap after the mob starts attacking, 0-2000 (default 120)",
        cardComet = "Auto comet (key C)", cardCometDesc = "If a Comet Rock exists, fly to it and mine it before other work",
        cardCometDelay = "Comet hit delay (ms)",
        cardCometDelayDesc = "Delay between comet hits, 80-2000 (default 250)",
        cardPotion = "Auto potion", cardPotionDesc = "Drinks LuckPotion2 + MinerPotion2 every interval. When empty, flies to the shop to buy more and returns to farming",
        cardPotionInterval = "Potion interval (min)", cardPotionIntervalDesc = "Drink potions every 1-5 minutes (default 3)",
        cardPotionBuy = "Potion buy amount", cardPotionBuyDesc = "How many potions to buy when empty, 1-10 (default 3)",
        cardForge = "Auto forge (100% Masterwork)", cardForgeDesc = "Flies to the forge, opens the forge UI, picks ores from the Stash and forges automatically. Completes Melt/Pour/Hammer at 100%, breaks the mold, clicks Accept and repeats until ores run out",
        cardForgeType = "Forge item type", cardForgeTypeDesc = "Pick Weapon or Armor",
        cardForgeOres = "Ores per forge", cardForgeOresDesc = "How many ore pieces per craft, 3-10 (default 4). Pulled from the Stash automatically",
        cardForgePerfect = "Perfect 100% (Masterwork)", cardForgePerfectDesc = "Auto-plays the Melt/Pour/Hammer minigames at 100% accuracy",
        cardForgeSelectOres = "Ores to forge", cardForgeSelectOresDesc = "Pick one or more ores to use for forging, none = auto-pick from Stash",
        cardForgeMelt = "Auto Melt", cardForgeMeltDesc = "Auto-completes the Melt minigame",
        cardForgePour = "Auto Pour", cardForgePourDesc = "Auto-completes the Pour minigame",
        cardForgeMold = "Auto Mold", cardForgeMoldDesc = "Auto-clicks Debris.Mold to break the mold",
        cardForgeHammer = "Auto Hammer", cardForgeHammerDesc = "Auto-hits Hammer notes and Debris SwordGlow",
        cardForgeAccept = "Auto Accept", cardForgeAcceptDesc = "Auto-clicks Accept on the Forge EndScreen",
        cardBoss = "Auto boss (key B)", cardBossDesc = "Fly to Boss Gate, create a party, break shield pillars, then hit the boss. Waits while a Comet exists",
        cardBossTier = "Boss tier (1-4)", cardBossTierDesc = "1 normal · 2 epic · 3 legendary · 4 mythic",
        cardBossCd = "Boss cooldown wait (s)", cardBossCdDesc = "Boss real-time respawn cycle in seconds, 600-3600 (default 600 = every 10 min). Cooldown inside 00:00-00:10 waits until 00:11",
        grpCombat = "Auto Parry / Auto Comet",
        grpBoss = "Auto Boss",
        grpPotion = "Auto Potion",
        grpForge = "Auto Forge",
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
local attackFaceUntil = 0 -- attackMonster เป็นเจ้าของการหันระหว่างตีมอน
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
-- ตารางกลางที่ตัวหลักกับ addon (Parry / Boss / Comet) ใช้คุยกัน แทน genv.__AutoXxx เดิม
--   ms/parry/boss/comet = API ของแต่ละส่วน, cfg = CFG ของ addon (เซฟรวมไฟล์เดียว)
--   loaded = ค่าที่อ่านจากไฟล์ config ตอนเริ่ม, toolSwapUntil = parry กำลังสลับมือ (main อย่าแย่งหยิบ)
local Addons = { ms = nil, parry = nil, boss = nil, comet = nil, potion = nil, forge = nil, cfg = {}, loaded = {}, toolSwapUntil = 0 }
-- Auto Comet (มี Comet Rock) หรือ Auto Boss ที่ถึงเวลาตี (ไม่ติด cooldown) = pause farm ของ TheForge
-- ติด cooldown บอสแล้ว shouldRun() เป็น false -> กลับไป farm rock / farm monster ต่อ
local sellRunning = false -- กำลังขายของ: farm/addon ต้องหยุดรอ
local function addonBusy()
    if sellRunning then return true end
    local af = Addons.forge
    if af and af.isBusy and af.isBusy() then return true end
    local ap = Addons.potion
    if ap and ap.isBusy and ap.isBusy() then return true end
    local ac = Addons.comet
    if ac and ac.hasComet and ac.hasComet() then return true end
    local ab = Addons.boss
    if ab then
        if ab.shouldRun then return ab.shouldRun() end
        return ab.getEnabled and ab.getEnabled() or false
    end
    return false
end
-- Auto Comet (มี Comet Rock) หรือ Auto Boss ที่ถึงเวลาตี (ไม่ติด cooldown) = pause farm ของ TheForge
-- ติด cooldown บอสแล้ว shouldRun() เป็น false -> กลับไป farm rock / farm monster ต่อ
local gui, statusLabel, startBtn, sellBtn, langBtn, speedLabel, zoneBtn, zoneFrame, tabRockBtn, tabMobBtn, modeAccent, modeSubtitle, mobBtn, mobFrame, oreBtn, oreFrame, mainFrame, showUiBtn, rarityBtn, rarityFrame, skipBtn, skipFrame, mobZoneBtn, mobZoneFrame, loadoutUI = {}
local dropdownSearch = {zone="", ore="", mob="", rarity="", skip="", mobzone=""}
local dropdownSearchBox = {}
local function searchMatches(kind, text)
    local q = dropdownSearch[kind]
    if not q or q == "" then return true end
    return text:lower():find(q:lower(), 1, true) ~= nil
end

local function setStatus(text)
    if type(statusLabel) == "table" then
        for _, lab in ipairs(statusLabel) do
            if lab and lab.UpdateName then pcall(lab.UpdateName, lab, text) end
        end
    elseif statusLabel and statusLabel.UpdateName then
        pcall(statusLabel.UpdateName, statusLabel, text)
    elseif statusLabel then
        statusLabel.Text = text
    end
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

-- noclip ระหว่าง tween: ทะลุทุกอย่าง เก็บค่า CanCollide เดิมไว้คืนตอนหยุด
-- บังคับซ้ำได้: ถ้าเกม/อาวุธที่เพิ่งถือตั้ง CanCollide กลับมาเป็น true จะถูกเซ็ตเป็น false ทันที
local noclipSaved = {}
local function setNoclip(on)
    local c = lp.Character
    if on then
        if not c then return end
        for _, d in ipairs(c:GetDescendants()) do
            if d:IsA("BasePart") then
                if noclipSaved[d] == nil then noclipSaved[d] = d.CanCollide end
                if d.CanCollide then d.CanCollide = false end
            end
        end
    else
        for d, v in pairs(noclipSaved) do
            if d and d.Parent then d.CanCollide = v end
        end
        noclipSaved = {}
    end
end

local function releaseHover()
    hoverCF = nil
    critFn = nil
    setNoclip(false)
    local h = getHumanoid()
    if h then h.PlatformStand = false end
end

local function startHover()
    local root = hrp()
    if not root then return end
    if not hoverCF then hoverCF = root.CFrame end
    setNoclip(true)
    local h = getHumanoid()
    if h then h.PlatformStand = true end
end

local function stepToward(goal, dt)
    local cur   = hoverCF.Position
    local rot   = hoverCF.Rotation
    local delta = goal - cur
    -- ขึ้น/ลงแนวตั้งแบบ instant: ยิง Y ไปทีระดััวของ waypoint ทันที (ตามตัวละครด้วย กัน heartbeat จับเป็นวาร์ป) แล้วค่อยบินราบ
    if math.abs(delta.Y) > 0.05 then
        cur = Vector3.new(cur.X, goal.Y, cur.Z)
        local root = hrp()
        if root then root.CFrame = CFrame.new(cur) * rot end
        delta = goal - cur
    end
    local dist  = delta.Magnitude
    local step  = CFG.tweenSpeed * dt
    if dist <= step then
        hoverCF = CFrame.new(goal) * rot
        return true
    end
    hoverCF = CFrame.new(cur + delta.Unit * step) * rot
    return false
end

-- บินหลบสิ่งกีดขวาง: ขึ้นตรงไป Y=100 ก่อน -> บินราบที่ Y=100 -> พอถึงจุดหมายค่อยลงมา
-- ระยะสั้น (ราบและดิ่งไม่เกิน TWEEN_CLIMB_MIN) บินตรงถึงเป้าเลย ไม่ต้องขึ้น-ลงให้เสียเวลา
local TWEEN_FLY_Y = 100
local TWEEN_CLIMB_MIN = 30
local function isDirectHop(cur, target)
    local flatD = Vector3.new(target.X - cur.X, 0, target.Z - cur.Z).Magnitude
    return flatD <= TWEEN_CLIMB_MIN and math.abs(cur.Y - target.Y) <= TWEEN_CLIMB_MIN
end
local function tweenWaypoint(cur, target, stopDist, direct)
    if direct then return target, true end
    local flatD = Vector3.new(target.X - cur.X, 0, target.Z - cur.Z).Magnitude
    local cruiseY = math.max(TWEEN_FLY_Y, target.Y)
    if flatD <= stopDist then return target, true end
    if isDirectHop(cur, target) then return target, true end
    if cur.Y >= cruiseY - 1 then
        -- อยู่ระดับบินหลบแล้ว: บินราบไปเหนือเป้าให้ตรงก่อน แล้วค่อยลงตรง ๆ กันเฉียวสิ่งกีดขวาง
        return Vector3.new(target.X, cruiseY, target.Z), false
    end
    -- ยังไม่ถึงระดับบินหลบ: ขึ้นตรงไป Y=100 ก่อน
    return Vector3.new(cur.X, cruiseY, cur.Z), false
end

-- ความยาวเส้นทางจริงผ่าน waypoint ใช้คิด timeout ให้พอที่ความเร็ว tweenSpeed ปัจจุบัน
local function tweenPathLen(cur, target, direct)
    if direct or isDirectHop(cur, target) then
        return (target - cur).Magnitude
    end
    local flatD = Vector3.new(target.X - cur.X, 0, target.Z - cur.Z).Magnitude
    local cruiseY = math.max(TWEEN_FLY_Y, target.Y)
    return math.abs(cruiseY - cur.Y) + flatD + math.abs(cruiseY - target.Y)
end

-- คิดเวลาเผื่อจากเส้นทางจริง: ปัจจัย 1.6 + 6 วิ กันเฟรมกระตุก, base = เวลาขั้นต่ำ
local function tweenTimeout(cur, target, base, direct)
    local need = (cur and target) and tweenPathLen(cur, target, direct) or 0
    return math.max(base, need / math.max(1, CFG.tweenSpeed) * 1.6 + 6)
end

-- ตัวจับเวลาการบิน: รีเซ็ตทุกครั้งที่ตัวละครขยับได้จริง (positions จริงของตัวละคร)
-- จึงไม่หมดเวลาระหว่างบินไกล แต่ถ้าติดจริงจะรู้ภายใน stall วินาที
local TWEEN_STALL = 5
local function newMoveTimer(stall)
    stall = stall or TWEEN_STALL
    local r = hrp()
    local lastPos = r and r.Position or (hoverCF and hoverCF.Position)
    local lastTime = os.clock()
    return function()
        local cur = hrp()
        local pos = cur and cur.Position or (hoverCF and hoverCF.Position)
        if not pos then return true end
        if lastPos and (pos - lastPos).Magnitude > 0.25 then
            lastPos = pos
            lastTime = os.clock()
            return false
        end
        return os.clock() - lastTime > stall
    end
end

local nextNoclipAt = 0
hoverConn = RunService.Heartbeat:Connect(function(dt)
    local root = hrp()
    if hoverCF and root then
        -- ไม่มีการขุดและไม่มี addon ทำงาน = ปล่อยตัวละครลงพื้น ไม่ค้างลอย
        if not CFG.mining and not addonBusy() then
            releaseHover()
            return
        end
        -- บังคับ noclip ซ้ำเป็นระยะ กัน part ใหม่ (เช่น Handle ของพิกแอกซ์/อาวุธที่เพิ่งถือ)
        -- หรือเกมที่ตั้ง CanCollide กลับมา ทำให้ตัวละครติดหิน/ติดกำแพงระหว่าง tween
        if os.clock() >= nextNoclipAt then
            nextNoclipAt = os.clock() + 0.1
            setNoclip(true)
            local h = getHumanoid()
            if h and not h.PlatformStand then h.PlatformStand = true end
        end
        -- เกมวาร์ป/ย้ายตัวละครเอง (กระโดดไกลเกินกว่าการบินต่อเฟรม) = ปล่อย hover กัน CFrame ค้างที่จุดเก่า
        -- เผื่อเฟรมกระตุก (dt ใหญ่): ตัวละครขยับต่อเฟรมได้ถึง tweenSpeed*dt ไม่ใช่การวาร์ป
        local jumpLimit = math.max(10, CFG.tweenSpeed * dt + 5)
        if (root.Position - hoverCF.Position).Magnitude > jumpLimit then
            releaseHover()
            return
        end
        -- ระหว่าง addon (boss/comet) ทำงาน addonTweenTo เป็นเจ้าของ hoverCF แต่เพียงผู้เดียว
        -- ไม่ให้ critFn เก่าดึงตัวละครกลับไปหิน/จุดคริระหว่าง tween ของ addon
        if critFn and not addonBusy() then
            local ok, goal, look = pcall(critFn)
            if ok and goal and look then
                stepToward((tweenWaypoint(hoverCF.Position, goal, 0.5)), dt)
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

charConn = lp.CharacterAdded:Connect(function()
    hoverCF = nil
    noclipSaved = {} -- ตัวเก่าตายแล้ว ไม่ต้องคืน CanCollide
end)

local function moveTo(part)
    if not part then return false end
    startHover()
    if not hoverCF then return false end
    local goal = part.Position + Vector3.new(0, 4, 0)
    local stuck = newMoveTimer()
    while alive and CFG.mining and hoverCF and not abortRock and not addonBusy() do
        if stuck() then
            print(("[ForgeMS][Tween] moveTo stuck %.1fs -> abort"):format(TWEEN_STALL))
            return false
        end
        local dt = RunService.Heartbeat:Wait()
        if not hoverCF then return false end
        local waypoint, final = tweenWaypoint(hoverCF.Position, goal, 0.5)
        local reached = stepToward(waypoint, dt)
        if reached and final then return true end
    end
    return false
end

-- tween กลาง ใช้ร่วมกันทุกฟีเจอร์ (farm / parry / comet / boss) ด้วย hoverCF + CFG.tweenSpeed ชุดเดียวกัน
local function addonFaceTo(pos, force)
    if not hoverCF or not pos then return false end
    -- force = สิทธิ์สูง (AutoBoss/AutoComet/addonTweenTo)
    -- ไม่ส่ง force = AutoParry (สิทธิ์ต่ำสุด) ต้องไม่หันทับเจ้าของปัจจุบัน:
    -- crit ตอนขุด / attackMonster ระหว่างตีมอน / AutoBoss-AutoComet ระหว่างทำงาน
    if not force then
        if addonBusy() then return false end
        if critFn and CFG.mining then return false end
        if os.clock() < attackFaceUntil then return false end
    end
    local p = hoverCF.Position
    local flat = Vector3.new(pos.X, p.Y, pos.Z)
    if (flat - p).Magnitude > 0.05 then hoverCF = CFrame.lookAt(p, flat) end
    return true
end

-- targetOrFn = Vector3 หรือฟังก์ชันคืน Vector3 (สำหรับเป้าที่ขยับ เช่น comet)
local function addonTweenTo(targetOrFn, stopDist, timeout, shouldContinue, direct)
    -- ระหว่าง AutoBoss สร้างห้อง/รอวาร์ป ห้าม tween เพื่อไม่ lock CFrame ทับการวาร์ป
    local ab = Addons.boss
    if ab and ab.isWarping and ab.isWarping() then return false end
    stopDist = stopDist or 3
    -- timeout = เวลาที่ไม่ขยับได้สูงสุดต่อครั้ง (ไม่ใช่เวลารวมทั้งเส้นทาง)
    local stall = math.min(timeout or TWEEN_STALL, TWEEN_STALL)
    if stall < 1 then stall = TWEEN_STALL end
    startHover()
    if not hoverCF then return false end
    local stuck = newMoveTimer(stall)
    while alive and hoverCF do
        if shouldContinue and not shouldContinue() then return false end
        if stuck() then
            print(("[ForgeMS][Tween] addonTweenTo stuck %.1fs -> abort"):format(stall))
            return false
        end
        local target = targetOrFn
        if type(target) == "function" then
            local ok, res = pcall(target)
            target = ok and res or nil
        end
        if not target then return false end
        if (target - hoverCF.Position).Magnitude <= stopDist then
            addonFaceTo(target, true)
            return true
        end
        local dt = RunService.Heartbeat:Wait()
        if not hoverCF then return false end
        stepToward((tweenWaypoint(hoverCF.Position, target, stopDist, direct)), dt)
        addonFaceTo(target, true)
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

-- เกาะ -> โซน (ใช้กรองโซนจาก workspace.Rocks ให้เหลือแค่เกาะปัจจุบัน)
local ISLAND_ZONES = {
    [1] = { "Iron Valley" },
    [2] = { "Forgotten Kingdom", "Goblin Cave" },
    [3] = { "Frostspire Expanse", "The Peak", "Raven Cave" },
    [4] = { "Bamboo Cave", "Holy Tree", "Jade Spirit Cave", "Aurelia Hall", "Void" },
}

-- เกาะปัจจุบันดูจาก workspace.Forges.IslandN (เช่น workspace.Forges.Island2 = เกาะ 2)
local function currentIsland()
    local forges = workspace:FindFirstChild("Forges")
    if not forges then return nil, nil end
    local picks = {}
    for _, c in ipairs(forges:GetChildren()) do
        local num = tonumber(c.Name:match("^Island(%d+)$"))
        if num then table.insert(picks, { name = "Island" .. num, num = num, obj = c }) end
    end
    if #picks == 0 then return nil, nil end
    if #picks == 1 then return picks[1].name, picks[1].num end
    -- มีหลายเกาะใน Forges: เลือกเกาะที่ใกล้ตัวละครที่สุด
    local root = hrp()
    local best, bestD = picks[1], math.huge
    if root then
        for _, p in ipairs(picks) do
            local ok, pos = pcall(function()
                if p.obj:IsA("Model") then return p.obj:GetPivot().Position end
                if p.obj:IsA("BasePart") then return p.obj.Position end
                local m = p.obj:FindFirstChildWhichIsA("Model", true)
                return m and m:GetPivot().Position or nil
            end)
            if ok and pos then
                local d = (pos - root.Position).Magnitude
                if d < bestD then best, bestD = p, d end
            end
        end
    end
    return best.name, best.num
end

local function areaIslandNum(areaName)
    local n = tonumber(areaName:match("^Island(%d+)"))
    if n then return n end
    for num, zones in pairs(ISLAND_ZONES) do
        for _, z in ipairs(zones) do
            if areaName == z or areaName:find(z, 1, true) then return num end
        end
    end
    return nil
end

-- โซนที่จะขุด/ตีมอน: ดึงจาก workspace.Rocks ตรงๆ และเอาเฉพาะโซนของเกาะปัจจุบัน
local function currentWorldAreas()
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if not rocksRoot then return {} end
    local islandKey, islandNum = currentIsland()
    local names, seen = {}, {}
    local function add(n)
        if type(n) == "string" and n ~= "" and not seen[n] then
            seen[n] = true
            table.insert(names, n)
        end
    end
    if islandKey then
        local islandFolder = rocksRoot:FindFirstChild(islandKey)
        if islandFolder then
            for _, c in ipairs(islandFolder:GetChildren()) do add(c.Name) end
            if #names > 0 then table.sort(names); return names end
        end
        for _, area in ipairs(rocksRoot:GetChildren()) do
            local num = areaIslandNum(area.Name)
            if area.Name:sub(1, #islandKey) == islandKey or (num ~= nil and num == islandNum) then
                add(area.Name)
            end
        end
        if #names > 0 then table.sort(names); return names end
    end
    for _, area in ipairs(rocksRoot:GetChildren()) do add(area.Name) end
    table.sort(names)
    return names
end

local function zoneNameList()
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
local function cleanOreName(n)
    return (tostring(n):gsub("^%s+", ""):gsub("%s+$", ""))
end

-- คีย์ชื่อแร่: ไม่สนตัวพิมพ์และช่องว่าง ใช้จับคู่ wiki / Index / attribute ของหิน
local function oreNameKey(n)
    return (cleanOreName(n):lower():gsub("%s+", ""))
end

-- รายการ ore สำรองจาก forgewiki.org/wiki/Ores ใช้ตอนลิสต์ในเกมยังว่าง (Index ยังไม่โหลด)
local WIKI_ORES = {
    "Amethyst", "Aqujade", "Azuryxite", "Bananite", "Blue Gem Quill", "Cardboardite", "Ceyite", "Coinite",
    "Copper", "Cuprite", "Cyanite Jade", "Darkryte", "Demonite", "Desert Lapis", "Diamond", "Earthite",
    "Emerald", "Evil Eye", "Ewalkerite", "Eye Ore", "Fichilliumorite", "Fireatacckite", "Fireite", "Frost Core",
    "Gold", "Golem Heart", "Graphite", "Grass", "Heart Of The Island", "Heat Steel", "Heavenite", "Invertite",
    "Iron", "Kokorite", "Kyomutite", "Lgarite", "Lightite", "Magmaite", "Marblite", "Matter", "Merfarukite",
    "Meteorite", "Mushroomite", "Mythril", "Obsidian", "Platinum", "Poopite", "Prismatic Heart", "Pumpkinite",
    "Pumice", "Quartz", "Rivalite", "Rock Seed", "Roosite", "Ruby", "Ruined Mask", "Sakuranite", "Sakurite",
    "Sand Stone", "Sapphire", "Scheelite", "Sealed Curse", "Shikanite", "Silver", "Starite", "Stone", "Sun Stone",
    "Tiger's Eye", "Tin", "Titanium", "Topaz", "Uranium", "Velchire", "Volcanic Rock Ore",
}

local selectedOres = {}
for _, n in ipairs(CFG.ores) do selectedOres[n] = true end

local function isOreSelected(name)
    if next(selectedOres) == nil then return false end
    if selectedOres[name] then return true end
    local k = oreNameKey(name)
    for sel in pairs(selectedOres) do
        if oreNameKey(sel) == k then return true end
    end
    return false
end
local function rockNameKey(n)
    return cleanOreName(n):lower()
end

-- รายการหินสำรองจาก forgewiki.org/wiki (Source ในหน้า Ores + หน้า Locations) แยกตามเกาะ
local WIKI_ROCKS = {
    [1] = { "Pebble", "Rock", "Boulder", "Lucky Block" },
    [2] = { "Basalt Rock", "Basalt Core", "Basalt Vein", "Volcanic Rock", "Earth Crystal", "Cyan Crystal",
        "Crimson Crystal", "Violet Crystal", "Light Crystal" },
    [3] = { "Icy Pebble", "Icy Rock", "Icy Boulder", "Small Ice Crystal", "Medium Ice Crystal", "Large Ice Crystal",
        "Iceberg", "Floating Crystal", "Small Red Crystal", "Medium Red Crystal", "Large Red Crystal",
        "Heart Of The Island Crystal" },
    [4] = { "Bamboo Pebble", "Bamboo Rock", "Bamboo Boulder", "Hana Pebble", "Glowy Rock", "Blossom Boulder",
        "Spirit Rock", "Soul Boulder", "Sakura Crystal", "Thunder Core" },
}

local selectedSkipRocks = {}
for _, n in ipairs(CFG.skipRocks) do selectedSkipRocks[n] = true end
local seenRockNames = {}
local function isSkipRockName(name)
    if selectedSkipRocks[name] then return true end
    local k = rockNameKey(name)
    for sel in pairs(selectedSkipRocks) do
        if rockNameKey(sel) == k then return true end
    end
    return false
end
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
    for _, n in ipairs(list) do if isOreSelected(n) then return "keep", text end end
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
    Island4 = { "Bamboo Cave", "Holy Tree", "Jade Spirit Cave", "Aurelia Hall", "Void" },
}

-- อ่านรายชื่อจาก Grid ในหน้า Index (prefix = "Ores:" หรือ "Rocks:")
-- เลือกเฉพาะ Grid ของเกาะที่อยู่ใน workspace.Rocks ตอนนี้ ถ้าเทียบชื่อไม่เจอสักอัน จะอ่านทุก Grid แทน
-- (เดิมถ้าชื่อโซนไม่ตรงตารางด้านบน ลิสต์จะว่างเปล่า)
local function loadWorldIndexItems(prefix, targetSet)
    local list = indexListFolder()
    if not list then return end
    local sections = {}
    local islandKey = currentIsland()
    if islandKey and ISLAND_INDEX_SECTIONS[islandKey] then
        for _, s in ipairs(ISLAND_INDEX_SECTIONS[islandKey]) do sections[s] = true end
    end
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if rocksRoot and next(sections) == nil then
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
    -- รายชื่อแร่ทั้งหมดจาก ReplicatedStorage.Data.Ore (สำรองถ้าอ่านหน้า Index ไม่ได้)
    local dataFolder = RS:FindFirstChild("Data")
    local dataOre = dataFolder and dataFolder:FindFirstChild("Ore")
    if dataOre then
        for _, d in ipairs(dataOre:GetDescendants()) do
            if d:IsA("ModuleScript") and d.Name ~= "" and not IGNORE_ORE_NAMES[d.Name] then
                seenOres[d.Name] = true
            end
        end
    end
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
                            if isOreSelected(n) then d = d - 1000000; break end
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

-- รายการมอนสำรองจาก forgewiki.org/wiki/Enemies ใช้เลือกล่วงหน้าได้แม้ยังไม่เจอมอนในแผนที่
local WIKI_MOBS = {
    "Zombie", "Delver Zombie", "Elite Zombie", "Brute Zombie", "Bomber", "Skeleton Rogue", "Axe Skeleton",
    "Deathaxe Skeleton", "Elite Rogue Skeleton", "Elite Deathaxe Skeleton", "Blight Pyromancer", "Reaper", "Slime",
    "Blazing Slime", "Crystal Spider", "Diamond Spider", "Prismarine Spider", "Common Orc", "Elite Orc", "Yeti",
    "Crystal Golem", "Golem", "Mini Demonic Spider", "Demonic Spider", "Demonic Queen Spider", "Skeleton Pirate",
    "Cthulhu", "Mountain Ape", "Savage Ape", "Samurai Ape", "Monk Panda", "Brute Oni", "Frostburn Oni",
    "Warlord Oni", "Hellflame Oni", "Asura's Incarnate", "Pale Oni", "Spirit Golem", "HellBringer",
}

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
    attackFaceUntil = os.clock() + 0.5
    local hitting = true
    task.spawn(function()
        local remote = getRemote("ToolService", "ToolActivated")
        while hitting and alive and CFG.mining do
            if addonBusy() then
                RunService.Heartbeat:Wait() -- มี addon (boss/comet) ทำงานอยู่ หยุดโจมตีก่อน
            else
                if remote then pcall(function() remote:InvokeServer(CFG.weaponArg) end) end
                task.wait(CFG.hitDelay)
            end
        end
    end)
    local t0 = os.clock()
    while alive and CFG.mining and hoverCF and monsterAlive(m)
        and os.clock() - t0 < CFG.monsterTimeout do
        if addonBusy() then
            attackFaceUntil = os.clock() + 0.5 -- ยังถือสิทธิ์การหันระหว่างพักให้ addon
            t0 = os.clock()
            RunService.Heartbeat:Wait()
            continue
        end
        local dt = RunService.Heartbeat:Wait()
        markProgress() -- กำลังสู้กับมอน ไม่ใช่ค้าง (มี monsterTimeout คุมเวลาอยู่แล้ว)
        local part = monsterPart(m)
        if not part or not hoverCF then break end
        attackFaceUntil = os.clock() + 0.5 -- ต่ออายุสิทธิ์การหันทุกเฟรมที่ยังตีมอนอยู่
        local back = part.Position - part.CFrame.LookVector * CFG.monsterBack
        local aim = back + Vector3.new(0, CFG.monsterHeight, 0)
        stepToward((tweenWaypoint(hoverCF.Position, aim, 1)), dt)
        local pos = hoverCF.Position
        local flat = Vector3.new(part.Position.X, pos.Y, part.Position.Z)
        if (flat - pos).Magnitude > 0.05 then hoverCF = CFrame.lookAt(pos, flat) end
    end
    hitting = false
    attackFaceUntil = 0 -- คืนสิทธิ์การหันให้เจ้าของอื่น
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
        local cpos0 = readCritPos(rock)
        local goal0 = cpos0 and critStandPoint(rock, cpos0)
        arriveDeadline = os.clock() + tweenTimeout(hoverCF and hoverCF.Position, goal0, 10)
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

        if addonBusy() then
            t0, lastDrop = os.clock(), os.clock()
            RunService.Heartbeat:Wait()
            continue
        end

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
        if os.clock() - lastToolCheck >= 1 and os.clock() >= Addons.toolSwapUntil then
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
local SELL_RARITIES = { "Common", "Uncommon", "Rare", "Epic", "Legendary", "Mythic", "Relic", "Exotix", "Divine" }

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

------------------------------------------------------------
-- ขายผ่านหน้า UI ในเกม (Menu > Stash > SellPick > Title -> Sell.MiscSell)
------------------------------------------------------------
local sellUi = (function()
for _, r in ipairs(SELL_RARITIES) do seenSellRarities[r] = true end

local okSellVIM, SellVIM = pcall(function()
    return game:GetService("VirtualInputManager")
end)
if not okSellVIM then SellVIM = nil end

local function isRaritySelected(name)
    local low = tostring(name):lower()
    for k, v in pairs(selectedSellRarities) do
        if v and k:lower() == low then return true end
    end
    return false
end

local function sellUiFrame()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    local sellGui = pg:FindFirstChild("Sell")
    local misc = sellGui and sellGui:FindFirstChild("MiscSell")
    local f = misc and misc:FindFirstChild("Frame")
    if f then return f end
    for _, d in ipairs(pg:GetDescendants()) do
        if d.Name == "MiscSell" then
            return d:FindFirstChild("Frame") or d
        end
    end
    return nil
end

local function guiShown(obj)
    if not obj or not obj.Parent then return false end
    local cur = obj
    while cur do
        if cur:IsA("LayerCollector") then
            if cur.Enabled == false then return false end
            break
        end
        if cur:IsA("GuiObject") then
            if cur.Visible == false then return false end
            if cur.AbsoluteSize.X <= 0 or cur.AbsoluteSize.Y <= 0 then return false end
        end
        cur = cur.Parent
    end
    return obj:IsDescendantOf(game)
end

local function findClickableButton(obj)
    if not obj then return nil end
    if obj:IsA("GuiButton") then return obj end
    local up = obj.Parent
    for _ = 1, 4 do
        if not up then break end
        if up:IsA("GuiButton") then return up end
        up = up.Parent
    end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("GuiButton") then return d end
    end
    return nil
end

local function guiSignalClick(obj)
    local btn = findClickableButton(obj)
    if not btn or not btn.Parent then return false end
    if firesignal then
        if pcall(firesignal, btn.MouseButton1Click) then return true end
        if pcall(firesignal, btn.Activated) then return true end
    end
    if getconnections then
        return pcall(function()
            for _, c in ipairs(getconnections(btn.MouseButton1Click)) do c:Fire() end
        end)
    end
    return false
end

local function findVisibleNamed(root, name, wantButton)
    if not root then return nil end
    for _, d in ipairs(root:GetDescendants()) do
        if d.Name == name and (not wantButton or d:IsA("GuiButton")) and guiShown(d) then
            return d
        end
    end
    return nil
end

local function guiClick(obj, signalOnly)
    if not obj or not obj.Parent then return false end
    if not signalOnly and SellVIM and guiShown(obj) then
        local pos, size = obj.AbsolutePosition, obj.AbsoluteSize
        if size.X > 0 and size.Y > 0 then
            local x = math.floor(pos.X + size.X / 2)
            local y = math.floor(pos.Y + size.Y / 2)
            local ok = pcall(function()
                SellVIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
            end)
            if ok then
                task.wait(0.05)
                pcall(function()
                    SellVIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
                end)
                return true
            end
        end
    end
    return guiSignalClick(obj)
end

local function widgetSelectedState(w)
    if not w then return nil end
    for _, k in ipairs({ "Selected", "IsSelected", "Active", "IsActive", "Enabled", "Toggled", "On", "Chosen" }) do
        local v = w:GetAttribute(k)
        if type(v) == "boolean" then return v end
    end
    for _, name in ipairs({ "Selected", "IsSelected", "Active", "Toggled" }) do
        local vc = w:FindFirstChild(name)
        if vc and vc:IsA("ValueBase") and type(vc.Value) == "boolean" then return vc.Value end
    end
    for _, d in ipairs(w:GetDescendants()) do
        local n = d.Name:lower()
        if n == "selected" or n == "check" or n == "checkmark" or n == "tick" or n == "indicator" or n == "on" then
            if d:IsA("ValueBase") and d.Value == true then return true end
            if d:IsA("GuiObject") and d.Visible and d.AbsoluteSize.X > 0 and d.AbsoluteSize.Y > 0 then return true end
        end
    end
    return nil
end

local function chipRarity(chip)
    local texts = {}
    if chip:IsA("TextLabel") or chip:IsA("TextButton") then table.insert(texts, chip.Text) end
    for _, d in ipairs(chip:GetDescendants()) do
        if d:IsA("TextLabel") or d:IsA("TextButton") then table.insert(texts, d.Text) end
    end
    for _, tx in ipairs(texts) do
        local low = (tostring(tx):match("^%s*(.-)%s*$") or ""):lower()
        for _, r in ipairs(SELL_RARITIES) do
            if low == r:lower() then return r end
        end
    end
    local nl = chip.Name:lower()
    for _, r in ipairs(SELL_RARITIES) do
        if nl == r:lower() then return r end
    end
    return nil
end

local function openSellUi()
    local frame = sellUiFrame()
    if guiShown(frame) then return frame end
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    local cands, seen = {}, {}
    local function add(o)
        if o and o.Parent and #cands < 4 and not seen[o] then
            seen[o] = true
            cands[#cands + 1] = o
        end
    end
    local pick = stashSellPick()
    if not pick then
        for _, d in ipairs(pg:GetDescendants()) do
            if d.Name == "SellPick" then pick = d; break end
        end
    end
    if not pick then
        print("[ForgeMS][SellUI] SellPick not found")
        return nil
    end
    local title = pick:FindFirstChild("Frame") and pick.Frame:FindFirstChild("Title")
    add(title)
    add(title and title.Parent)
    add(pick)
    for _, d in ipairs(pick:GetDescendants()) do
        if d:IsA("GuiButton") then
            local txt = (d:IsA("TextButton") and tostring(d.Text) or ""):lower()
            if d.Name:lower():find("sell") or txt:find("sell") or txt:find("ขาย") then add(d) end
        end
    end
    for _, cand in ipairs(cands) do
        for _, signalOnly in ipairs({ true, false }) do
            if signalOnly then
                guiSignalClick(cand)
            else
                guiClick(cand)
            end
            for _ = 1, 6 do
                task.wait(0.1)
                frame = sellUiFrame()
                if guiShown(frame) then return frame end
            end
        end
    end
    print("[ForgeMS][SellUI] sell UI did not open")
    return nil
end

local function selectSellRarityChips(frame)
    local row = findVisibleNamed(frame, "ChipRow", false) or frame:FindFirstChild("ChipRow", true)
    if not row then
        print("[ForgeMS][SellUI] ChipRow not found")
        return false
    end
    for _, chip in ipairs(row:GetChildren()) do
        if chip:IsA("GuiObject") then
            local rarity = chipRarity(chip)
            if rarity then
                local want = isRaritySelected(rarity)
                local state = widgetSelectedState(chip)
                local btn = findClickableButton(chip)
                if state == nil and btn and btn ~= chip then state = widgetSelectedState(btn) end
                if want and state ~= true then
                    guiClick(chip, false)
                    task.wait(0.15)
                elseif not want and state == true then
                    guiClick(chip, false)
                    task.wait(0.15)
                end
            end
        end
    end
    task.wait(0.2)
    return true
end

local function clickSellTab(frame, tabName)
    local tabBar = frame and frame:FindFirstChild("TabBar", true)
    local tabs = tabBar and tabBar:FindFirstChild("Tabs", true)
    if not tabs then return false end
    local target = nil
    for _, c in ipairs(tabs:GetChildren()) do
        if c:IsA("GuiButton") and c.Name:lower() == tostring(tabName):lower() then
            target = c
            break
        end
    end
    if not target then return false end
    guiClick(target)
    task.wait(0.25)
    return true
end

local function closeSellUi(frame)
    local cur = sellUiFrame() or frame
    if not (cur and guiShown(cur)) then return end
    for _, name in ipairs({ "Close", "CloseButton", "Exit", "X" }) do
        local c = findVisibleNamed(cur, name, true) or cur:FindFirstChild(name, true)
        if c and c:IsA("GuiButton") and guiShown(c) then
            guiClick(c)
            task.wait(0.15)
            if not guiShown(cur) then return end
        end
    end
end

local function sellOneCategory(tabName)
    local frame = openSellUi()
    if not frame then return false end
    if tabName then
        local okTab = clickSellTab(frame, tabName)
        if not okTab and tabName ~= "Ore" then
            print("[ForgeMS][SellUI] tab not found: " .. tostring(tabName))
            closeSellUi(frame)
            return false
        end
        frame = sellUiFrame() or frame
    end
    if not selectSellRarityChips(frame) then
        closeSellUi(frame)
        return false
    end
    local accept = findVisibleNamed(frame, "Accept", true) or frame:FindFirstChild("Accept", true)
    if not (accept and accept:IsA("GuiButton")) then
        print("[ForgeMS][SellUI] Accept button not found")
        closeSellUi(frame)
        return false
    end
    guiClick(accept)
    local yes
    for _ = 1, 12 do
        task.wait(0.15)
        local yesNo = findVisibleNamed(frame, "YesNo", false) or frame:FindFirstChild("YesNo", true)
        yes = findVisibleNamed(yesNo, "Yes", true)
        if not yes then
            local buttons = yesNo and yesNo:FindFirstChild("Buttons", true)
            yes = buttons and buttons:FindFirstChild("Yes", true) or (yesNo and yesNo:FindFirstChild("Yes", true))
        end
        if yes and yes:IsA("GuiButton") and guiShown(yes) then break end
        yes = nil
    end
    if not yes then
        print("[ForgeMS][SellUI] Yes button not found for " .. tostring(tabName or "Ore"))
        closeSellUi(frame)
        return false
    end
    guiClick(yes)
    -- รอหน้าขายปิดเอง ถ้ายังค้างให้กดปุ่มปิด
    local closed = false
    for _ = 1, 12 do
        task.wait(0.15)
        if not guiShown(frame) then closed = true; break end
    end
    if not closed and guiShown(frame) then closeSellUi(frame) end
    return true
end

local function uiSellOres(categories)
    local results = {}
    if type(categories) ~= "table" then categories = { "Ore" } end
    for _, cat in ipairs(categories) do
        local ok = sellOneCategory(cat)
        results[cat] = ok
        task.wait(0.15)
    end
    return results
end
return { sell = uiSellOres }
end)()

------------------------------------------------------------
-- Loadout: สลับ Loadout ในเกม (Menu > Tools > Avatar > Main > Loadouts > Chips)
------------------------------------------------------------
local loadout = (function()
    local okV, VIM = pcall(function()
        return game:GetService("VirtualInputManager")
    end)
    if not okV then VIM = nil end
    local lastKey, lastTryAt = nil, 0

    local function frame()
        local pg = lp:FindFirstChildOfClass("PlayerGui")
        local menu = pg and pg:FindFirstChild("Menu")
        local node = menu
        for _, name in ipairs({ "Frame", "Frame", "Menus", "Tools", "Avatar", "Main" }) do
            node = node and node:FindFirstChild(name)
        end
        local lo = node and node:FindFirstChild("Loadouts")
        if not (lo and lo:FindFirstChild("Chips")) and pg then
            for _, d in ipairs(pg:GetDescendants()) do
                if d.Name == "Loadouts" and d:FindFirstChild("Chips") and d:FindFirstChild("Equip") then
                    lo = d; break
                end
            end
        end
        return lo
    end

    local function chipFor(lo, n)
        local chips = lo and lo:FindFirstChild("Chips")
        return chips and chips:FindFirstChild(tostring(n))
    end

    local function chipVisible(lo, n, childName)
        local chip = chipFor(lo, n)
        local main = chip and chip:FindFirstChild("Main")
        local c = main and main:FindFirstChild(childName)
        if not c then c = chip and chip:FindFirstChild(childName) end
        return c ~= nil and c.Visible == true
    end

    local function onScreen(obj)
        if not obj or not obj.Parent then return false end
        local cur = obj
        while cur do
            if cur:IsA("LayerCollector") then
                if cur.Enabled == false then return false end
                break
            end
            if cur:IsA("GuiObject") then
                if cur.Visible == false then return false end
                if cur.AbsoluteSize.X <= 0 or cur.AbsoluteSize.Y <= 0 then return false end
            end
            cur = cur.Parent
        end
        return true
    end

    local function vimClick(obj)
        if not VIM or not onScreen(obj) then return false end
        local p, s = obj.AbsolutePosition, obj.AbsoluteSize
        if s.X <= 0 or s.Y <= 0 then return false end
        local x, y = math.floor(p.X + s.X / 2), math.floor(p.Y + s.Y / 2)
        local ok = pcall(function()
            VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
        end)
        if not ok then return false end
        task.wait(0.05)
        pcall(function()
            VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
        end)
        return true
    end

    local function signalClick(btn)
        if not btn or not btn.Parent or not firesignal then return false end
        local fired = false
        if getconnections then
            local ok, conns = pcall(getconnections, btn.MouseButton1Click)
            if ok and conns and #conns > 0 then
                fired = pcall(firesignal, btn.MouseButton1Click)
            end
            if not fired then
                ok, conns = pcall(getconnections, btn.Activated)
                if ok and conns and #conns > 0 then
                    fired = pcall(firesignal, btn.Activated)
                end
            end
        end
        if not fired then
            fired = pcall(firesignal, btn.MouseButton1Click)
        end
        return fired
    end

    local function waitWorn(lo, n)
        for _ = 1, 15 do
            task.wait(0.1)
            if chipVisible(lo, n, "Worn") then return true end
        end
        return false
    end

    local function tryEquip(lo, n, useVim)
        local chip = chipFor(lo, n)
        local equip = lo:FindFirstChild("Equip")
        if not (chip and equip) then return false end
        if useVim then vimClick(chip) else signalClick(chip) end
        task.wait(0.2)
        if useVim then vimClick(equip) else signalClick(equip) end
        return waitWorn(lo, n)
    end

    local function apply(n)
        n = tonumber(n) or 0
        if n <= 0 then return true end
        local lo = frame()
        if not lo then
            print("[ForgeMS][Loadout] Loadouts UI not found")
            return false
        end
        if chipVisible(lo, n, "Worn") then return true end
        if chipVisible(lo, n, "Locked") then
            print(("[ForgeMS][Loadout] loadout %d is locked"):format(n))
            return false
        end
        if not chipFor(lo, n) then
            print(("[ForgeMS][Loadout] loadout %d not found"):format(n))
            return false
        end
        -- ลองยิง signal ก่อน (ใช้ได้แม้เมนูเกมปิด) ถ้าไม่ติดค่อยคลิกเมาส์จริง
        if tryEquip(lo, n, false) then return true end
        if tryEquip(lo, n, true) then return true end
        return false
    end

    local function applyForMode(mode)
        local n = (mode == "mob") and (tonumber(CFG.mobLoadout) or 0) or (tonumber(CFG.mineLoadout) or 0)
        if n <= 0 then return true end
        local lo = frame()
        if lo and chipVisible(lo, n, "Worn") then return true end
        local key = mode .. ":" .. tostring(n)
        if key == lastKey and os.clock() - lastTryAt < 5 then return false end
        lastKey, lastTryAt = key, os.clock()
        local ok = apply(n)
        if ok then
            print(("[ForgeMS][Loadout] %s -> loadout %d"):format(mode, n))
            task.wait(0.35)
        end
        return ok
    end

    return { applyForMode = applyForMode, apply = apply }
end)()

------------------------------------------------------------
-- Stash (กระเป๋าในเกม): อ่านจำนวน item/แร่แต่ละหมวดจาก UI Stash
-- โครงสร้าง: Menu.Frame.Frame.Menus.Stash
--   Background (ScrollingFrame) -> การ์ด item: Main.ItemName, Quantity ("xN"), Favorite
--   TabBar.Tabs -> All / Ore / Essence / Quest / Rune / Consumables (แต่ละแท็บมี Count)
------------------------------------------------------------
local stash = (function()
    local function frame()
        local pick = stashSellPick()
        local node = pick and pick.Parent
        if node and node.Name == "Stash" and node:FindFirstChild("Background") then return node end
        local pg = lp:FindFirstChildOfClass("PlayerGui")
        local m = pg and pg:FindFirstChild("Menu")
        node = m
        for _, n in ipairs({ "Frame", "Frame", "Menus", "Stash" }) do node = node and node:FindFirstChild(n) end
        if node and node:FindFirstChild("Background") then return node end
        if pg then
            for _, d in ipairs(pg:GetDescendants()) do
                if d.Name == "Stash" and d:FindFirstChild("Background") and d:FindFirstChild("TabBar") then
                    return d
                end
            end
        end
        return nil
    end

    local function tabButton(st, tabName)
        local bar = st and st:FindFirstChild("TabBar", true)
        local tabs = bar and bar:FindFirstChild("Tabs", true)
        if not tabs then return nil end
        for _, c in ipairs(tabs:GetChildren()) do
            if c:IsA("GuiButton") and c.Name:lower() == tostring(tabName):lower() then return c end
        end
        return nil
    end

    local function counts(st)
        st = st or frame()
        if not st then return nil end
        local out = {}
        for _, name in ipairs({ "All", "Ore", "Essence", "Quest", "Rune", "Consumables" }) do
            local btn = tabButton(st, name)
            local cnt = btn and btn:FindFirstChild("Count", true)
            if cnt and cnt:IsA("TextLabel") then
                out[name] = tonumber((tostring(cnt.Text):gsub("[^%d]", ""))) or 0
            end
        end
        return out
    end

    local function rarityFromCard(card, name)
        local r = oreRarity[name]
        if r then return r end
        for _, d in ipairs(card:GetDescendants()) do
            for k, v in pairs(d:GetAttributes()) do
                if type(k) == "string" and k:lower() == "rarity" and type(v) == "string" then
                    for _, rn in ipairs(SELL_RARITIES) do
                        if rn:lower() == v:lower() then return rn end
                    end
                end
            end
            if d:IsA("TextLabel") or d:IsA("TextButton") then
                local t = (tostring(d.Text):match("^%s*(.-)%s*$") or ""):lower()
                for _, rn in ipairs(SELL_RARITIES) do
                    if t == rn:lower() then return rn end
                end
            end
        end
        return nil
    end

    local function read(st)
        st = st or frame()
        local bg = st and (st:FindFirstChild("Background") or st:FindFirstChild("Background", true))
        if not bg then return {} end
        local items = {}
        local seenCards = {}
        local function addCard(card)
            if not card or seenCards[card] then return end
            seenCards[card] = true
            local nameObj = card:FindFirstChild("ItemName", true)
            local name = (nameObj and (nameObj:IsA("TextLabel") or nameObj:IsA("TextButton"))) and cleanOreName(nameObj.Text) or ""
            if name == "" then return end
            local qObj = card:FindFirstChild("Quantity", true)
            local qty = qObj and tonumber((tostring(qObj.Text):match("(%d+)") or "")) or nil
            if not qty or qty < 1 then qty = 1 end
            local favObj = card:FindFirstChild("Favorite", true)
            local fav = favObj ~= nil and favObj:IsA("GuiObject") and favObj.Visible == true
            local rar = rarityFromCard(card, name)
            table.insert(items, { name = name, count = qty, fav = fav, rarity = rar })
        end
        for _, card in ipairs(bg:GetChildren()) do
            if card:IsA("GuiObject") then addCard(card) end
        end
        if #items == 0 then
            for _, d in ipairs(bg:GetDescendants()) do
                if d.Name == "ItemName" and (d:IsA("TextLabel") or d:IsA("TextButton")) then
                    local card = d.Parent
                    while card and card.Parent ~= bg do card = card.Parent end
                    addCard(card)
                end
            end
        end
        return items
    end

    local function summary(st)
        local c = counts(st)
        if not c then return "stash UI not found" end
        local parts = {}
        for _, name in ipairs({ "All", "Ore", "Essence", "Quest", "Rune", "Consumables" }) do
            if c[name] ~= nil then parts[#parts + 1] = name .. "=" .. tostring(c[name]) end
        end
        return table.concat(parts, " ")
    end

    return { frame = frame, counts = counts, read = read, summary = summary }
end)()

local function collectSellItems()
    sellItemCache = {}
    for _, r in pairs(oreRarity) do seenSellRarities[r] = true end
    -- 1) อ่านจากกระเป๋า Stash ก่อน (การ์ด ItemName/Quantity/Favorite ใช้ได้แม้เมนูเกมปิด)
    for _, it in ipairs(stash.read()) do
        local rarity = it.rarity
        if rarity then
            seenSellRarities[rarity] = true
            table.insert(sellItemCache, { name = it.name, rarity = rarity, fav = it.fav, count = math.max(1, it.count), counted = true })
        end
    end
    local pick = stashSellPick()
    if not pick or #sellItemCache > 0 then return sellItemCache end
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

local LOG_FILE = "ForgeMineSell_log.txt"
-- เขียนเหตุการณ์ (ขาย/forge ฯลฯ) ลงไฟล์เพิ่มจาก print เพื่อตรวจสอบภายหลัง
local function logToFile(msg)
    if not (writefile or appendfile) then return end
    pcall(function()
        local line = tostring(os.date and os.date("%Y-%m-%d %H:%M:%S") or os.clock()) .. " " .. tostring(msg) .. "\n"
        if appendfile then
            appendfile(LOG_FILE, line)
        else
            local prev = ""
            if isfile and readfile and isfile(LOG_FILE) then prev = readfile(LOG_FILE) or "" end
            -- จำกัดขนาดไฟล์ไม่ให้ใหญ่เกิน ~200KB
            if #prev > 200000 then prev = prev:sub(-100000) end
            writefile(LOG_FILE, prev .. line)
        end
    end)
end

local function trySellOres(force)
    if sellRunning then
        if force then print("[ForgeMS][SellManual] sell already running") end
        return
    end
    if not force and not CFG.autoSell then return end
    if not force and not CFG.mining then return end
    if next(selectedSellRarities) == nil then
        if force then
            print("[ForgeMS][SellManual] no rarities selected in 'Rarities to sell'")
            setStatus(L("rarityNone"))
        end
        return
    end
    if not force and (os.clock() - lastSellOres < CFG.sellInterval) then return end
    -- ห้ามขายซ้อนกับ AutoComet / AutoBoss / AutoPotion (รวมถึงตัว sell เอง)
    if addonBusy() then
        if force then print("[ForgeMS][SellManual] addon busy, try again later") end
        return
    end
    sellRunning = true
    lastSellOres = os.clock()
    logToFile("Sell: start (force=" .. tostring(force) .. ")")
    local okRun, errRun = pcall(function()
    local items = collectSellItems()
    local sellMap, total = {}, 0
    local detail = {}
    local keep = math.max(0, math.floor(tonumber(CFG.keepOre) or 0))
    local sellEssence = CFG.sellEssence and true or false
    local sellRune = CFG.sellRune and true or false
    -- 0) เช็คกระเป๋า Stash ก่อนว่ามี item ประเภทไหนอยู่จริง
    local stashCounts = stash.counts()
    if stashCounts then print("[ForgeMS][Stash] " .. stash.summary()) end
    local stashOreCount = stashCounts and stashCounts.Ore or nil
    local stashEssenceCount = stashCounts and stashCounts.Essence or nil
    local stashRuneCount = stashCounts and stashCounts.Rune or nil
    local wantEssence = sellEssence and (stashEssenceCount == nil or stashEssenceCount > 0)
    local wantRune = sellRune and (stashRuneCount == nil or stashRuneCount > 0)
    -- แร่ที่ Auto forge เลือกไว้ (เฉพาะตอน forge เปิดอยู่) ห้ามขาย ไม่งั้น forge ไม่มีแร่ใช้
    -- (ถ้า forge ไม่ได้เลือกแร่เลย = ใช้ทุกแร่ ไม่มีอะไรให้กัน)
    local forgeKeep, hasForgeKeep = {}, false
    local af = Addons.forge
    if af and af.getEnabled and af.getSelectedOres then
        local okE, forgeOn = pcall(af.getEnabled)
        local okS, sel = pcall(af.getSelectedOres)
        if okE and forgeOn and okS and type(sel) == "table" then
            for _, n in ipairs(sel) do
                forgeKeep[oreNameKey(cleanOreName(n))] = true
                hasForgeKeep = true
            end
        end
    end
    local canUiOre = (keep == 0) and (not hasForgeKeep) and (stashOreCount == nil and true or stashOreCount > 0)
    -- 1) รวมจำนวนต่อชนิดแร่ (เฉพาะ rarity ที่เลือก และไม่ติด Fav; ตัวที่ติด Fav ไม่นับเข้ากับ keep)
    local perOre, order = {}, {}
    for _, it in ipairs(items) do
        if it.rarity and selectedSellRarities[it.rarity] and not it.fav
            and not forgeKeep[oreNameKey(cleanOreName(it.name))] then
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
    logToFile("Sell: total=" .. tostring(total) .. " keep=" .. tostring(keep) .. " hasForgeKeep=" .. tostring(hasForgeKeep) .. " wantEssence=" .. tostring(wantEssence) .. " wantRune=" .. tostring(wantRune))
    if total == 0 and not wantEssence and not wantRune and not canUiOre then setStatus(L("noSellItems")); return end
    if total > 0 then
        setStatus(L("selling"))
        for idx, d in ipairs(detail) do
            print(("[ForgeMS][Sell] #%d name=%s rarity=%s fav=%s count=%d"):format(idx, tostring(d.name), tostring(d.rarity), tostring(d.fav), d.count))
        end
    end
    -- 1) ลอง remote ขายไม่ต้องเปิด UI ก่อน (ถ้าใช้ได้จะขายตามจำนวนที่หัก keep แล้ว)
    local soldRemote = false
    if total > 0 then
        local okRemote, remote = pcall(getRemote, "InventoryService", "SellAnywhere")
        if okRemote and remote then
            local ok, res = invokeWithTimeout(remote, CFG.sellTimeout, sellMap)
            if ok then
                soldRemote = true
                print("[ForgeMS][SellAnywhere] result=" .. tostring(res))
                print(("[ForgeMS][SellAnywhere] sold %d items"):format(total))
            else
                print("[ForgeMS][SellAnywhere] failed: " .. tostring(res) .. " -> fallback to UI")
            end
        else
            print("[ForgeMS][SellAnywhere] remote not found -> fallback to UI")
        end
    end
    -- 2) ขายผ่านหน้า UI: Ore / Essence / Rune ตามแท็บในหน้า sell
    local cats = {}
    if (not soldRemote) and (total > 0 or (stashOreCount ~= nil and stashOreCount > 0)) then
        if keep > 0 or hasForgeKeep then
            if total > 0 then print("[ForgeMS][SellUI] keepOre > 0 or forge ores protected, remote failed: ore UI sell skipped") end
        else
            cats[#cats + 1] = "Ore"
        end
    end
    if wantEssence then cats[#cats + 1] = "Essence" end
    if wantRune then cats[#cats + 1] = "Rune" end
    if #cats == 0 then
        if soldRemote then
            setStatus(L("sold"))
        elseif total > 0 then
            setStatus(L("sellUiKeepBlocked"))
        else
            setStatus(L("noSellItems"))
        end
        return
    end
    if not soldRemote then setStatus(L("selling")) end
    logToFile("Sell: UI cats=" .. table.concat(cats, ",") .. " soldRemote=" .. tostring(soldRemote))
    local results = sellUi.sell(cats)
    local soldAny = soldRemote
    for _, ok in pairs(results or {}) do
        if ok then soldAny = true end
    end
    logToFile("Sell: finished soldAny=" .. tostring(soldAny) .. " total=" .. tostring(total))
    if soldAny then
        print(("[ForgeMS][SellUI] sold %d ore(s), categories=%s"):format(total, table.concat(cats, ",")))
        setStatus(L("sold"))
    else
        print("[ForgeMS][SellUI] sell failed")
        if total > 0 and keep > 0 then
            setStatus(L("sellUiKeepBlocked"))
        else
            setStatus(L("noSellItems"))
        end
    end
    end)
    sellRunning = false
    if not okRun then
        print("[ForgeMS][Sell] error: " .. tostring(errRun))
        logToFile("Sell: ERROR " .. tostring(errRun))
    end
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
            if addonBusy() then
                markProgress()
                task.wait(0.2)
                return
            end
            -- parry กำลังสลับมือไปอาวุธ (เปิด equipWeapon ไว้) รอมันสลับกลับก่อน ไม่แย่งหยิบ
            if os.clock() < Addons.toolSwapUntil then
                markProgress()
                task.wait(0.1)
                return
            end
            loadout.applyForMode(CFG.mode)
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
            sellEssence = CFG.sellEssence,
            sellRune = CFG.sellRune,
            keepOre = CFG.keepOre,
            hitCrit = CFG.hitCrit,
            mode = CFG.mode,
            areas = setToArray(selectedAreas),
            ores = setToArray(selectedOres),
            skipRocks = setToArray(selectedSkipRocks),
            monsters = setToArray(selectedMobs),
            mobAreas = setToArray(selectedMobAreas),
            sellRarities = setToArray(selectedSellRarities),
            mineLoadout = CFG.mineLoadout,
            mobLoadout = CFG.mobLoadout,
        }
        -- ค่าของ addon (parry/boss/comet) เซฟรวมในไฟล์นี้ไฟล์เดียว
        -- addon ที่ยังไม่ได้ลงทะเบียน (ยังไม่โหลด) ให้คงค่าที่อ่านมาไว้ ไม่ให้หาย
        local addons = {}
        for k, v in pairs(Addons.loaded) do addons[k] = v end
        for k, v in pairs(Addons.cfg) do addons[k] = v end
        data.addons = addons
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
        if type(data.sellEssence) == "boolean" then CFG.sellEssence = data.sellEssence end
        if type(data.sellRune) == "boolean" then CFG.sellRune = data.sellRune end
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
        if type(data.mineLoadout) == "number" then CFG.mineLoadout = math.clamp(math.floor(data.mineLoadout), 0, 6) end
        if type(data.mobLoadout) == "number" then CFG.mobLoadout = math.clamp(math.floor(data.mobLoadout), 0, 6) end
        if type(data.addons) == "table" then Addons.loaded = data.addons end
    end)
end

Addons.save = saveConfig
-- addon เรียกอ่านค่าของตัวเอง: เอาจากไฟล์รวมก่อน ไม่มีค่อยลองไฟล์แยกเก่า (ย้ายค่าจากเวอร์ชันก่อน)
function Addons.readSection(name, oldFile)
    local s = Addons.loaded[name]
    if type(s) == "table" then return s end
    if oldFile and isfile and readfile and isfile(oldFile) then
        local ok, d = pcall(function() return HttpService:JSONDecode(readfile(oldFile)) end)
        if ok and type(d) == "table" then return d end
    end
    return nil
end

loadConfig()

local function buildGui()
local MacLib = (function()
local MacLib = { 
	Options = {}, 
	Folder = "Maclib", 
	GetService = function(service)
		return cloneref and cloneref(game:GetService(service)) or game:GetService(service)
	end
}

--// Services
local TweenService = MacLib.GetService("TweenService")
local RunService = MacLib.GetService("RunService")
local HttpService = MacLib.GetService("HttpService")
local ContentProvider = MacLib.GetService("ContentProvider")
local UserInputService = MacLib.GetService("UserInputService")
local Lighting = MacLib.GetService("Lighting")
local Players = MacLib.GetService("Players")

--// Variables
local isStudio = RunService:IsStudio()
local LocalPlayer = Players.LocalPlayer

local windowState
local acrylicBlur
local hasGlobalSetting

local tabs = {}
local currentTabInstance = nil
local tabIndex = 0
local unloaded = false

local assets = {
	interFont = "rbxassetid://12187365364",
	userInfoBlurred = "rbxassetid://18824089198",
	toggleBackground = "rbxassetid://18772190202",
	togglerHead = "rbxassetid://18772309008",
	buttonImage = "rbxassetid://10709791437",
	searchIcon = "rbxassetid://86737463322606",
	colorWheel = "rbxassetid://2849458409",
	colorTarget = "rbxassetid://73265255323268",
	grid = "rbxassetid://121484455191370",
	globe = "rbxassetid://108952102602834",
	transform = "rbxassetid://90336395745819",
	dropdown = "rbxassetid://18865373378",
	sliderbar = "rbxassetid://18772615246",
	sliderhead = "rbxassetid://18772834246",
}

--// Functions
local function GetGui()
	local newGui = Instance.new("ScreenGui")
	newGui.ScreenInsets = Enum.ScreenInsets.None
	newGui.ResetOnSpawn = false
	newGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	newGui.DisplayOrder = 2147483647

	local parent = RunService:IsStudio() 
		and LocalPlayer:FindFirstChild("PlayerGui")
		or (gethui and gethui())
		or (cloneref and cloneref(MacLib.GetService("CoreGui")) or MacLib.GetService("CoreGui"))

	newGui.Parent = parent
	return newGui
end

local function Tween(instance, tweeninfo, propertytable)
	return TweenService:Create(instance, tweeninfo, propertytable)
end

--// Library Functions
function MacLib:Window(Settings)
	local WindowFunctions = {Settings = Settings}
	if Settings.AcrylicBlur ~= nil then
		acrylicBlur = Settings.AcrylicBlur
	else
		acrylicBlur = true
	end

	local macLib = GetGui()

	local notifications = Instance.new("Frame")
	notifications.Name = "Notifications"
	notifications.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	notifications.BackgroundTransparency = 1
	notifications.BorderColor3 = Color3.fromRGB(0, 0, 0)
	notifications.BorderSizePixel = 0
	notifications.Size = UDim2.fromScale(1, 1)
	notifications.Parent = macLib
	notifications.ZIndex = 2

	local notificationsUIListLayout = Instance.new("UIListLayout")
	notificationsUIListLayout.Name = "NotificationsUIListLayout"
	notificationsUIListLayout.Padding = UDim.new(0, 10)
	notificationsUIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
	notificationsUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	notificationsUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
	notificationsUIListLayout.Parent = notifications

	local notificationsUIPadding = Instance.new("UIPadding")
	notificationsUIPadding.Name = "NotificationsUIPadding"
	notificationsUIPadding.PaddingBottom = UDim.new(0, 10)
	notificationsUIPadding.PaddingLeft = UDim.new(0, 10)
	notificationsUIPadding.PaddingRight = UDim.new(0, 10)
	notificationsUIPadding.PaddingTop = UDim.new(0, 10)
	notificationsUIPadding.Parent = notifications

	local base = Instance.new("Frame")
	base.Name = "Base"
	base.AnchorPoint = Vector2.new(0.5, 0.5)
	base.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
	base.BackgroundTransparency = Settings.AcrylicBlur and 0.05 or 0
	base.BorderColor3 = Color3.fromRGB(0, 0, 0)
	base.BorderSizePixel = 0
	base.Position = UDim2.fromScale(0.5, 0.5)
	base.Size = Settings.Size or UDim2.fromOffset(868, 650)

	local baseUIScale = Instance.new("UIScale")
	baseUIScale.Name = "BaseUIScale"
	baseUIScale.Parent = base

	local baseUICorner = Instance.new("UICorner")
	baseUICorner.Name = "BaseUICorner"
	baseUICorner.CornerRadius = UDim.new(0, 10)
	baseUICorner.Parent = base

	local baseUIStroke = Instance.new("UIStroke")
	baseUIStroke.Name = "BaseUIStroke"
	baseUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	baseUIStroke.Color = Color3.fromRGB(255, 255, 255)
	baseUIStroke.Transparency = 0.9
	baseUIStroke.Parent = base

	local sidebar = Instance.new("Frame")
	sidebar.Name = "Sidebar"
	sidebar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sidebar.BackgroundTransparency = 1
	sidebar.BorderColor3 = Color3.fromRGB(0, 0, 0)
	sidebar.BorderSizePixel = 0
	sidebar.Position = UDim2.fromScale(-3.52e-08, 4.69e-08)
	sidebar.Size = UDim2.fromScale(0.325, 1)

	local divider = Instance.new("Frame")
	divider.Name = "Divider"
	divider.AnchorPoint = Vector2.new(1, 0)
	divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	divider.BackgroundTransparency = 0.9
	divider.BorderColor3 = Color3.fromRGB(0, 0, 0)
	divider.BorderSizePixel = 0
	divider.Position = UDim2.fromScale(1, 0)
	divider.Size = UDim2.new(0, 1, 1, 0)
	divider.Parent = sidebar

	local dividerInteract = Instance.new("TextButton")
	dividerInteract.Name = "DividerInteract"
	dividerInteract.AnchorPoint = Vector2.new(0.5, 0)
	dividerInteract.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	dividerInteract.BackgroundTransparency = 1
	dividerInteract.BorderColor3 = Color3.fromRGB(0, 0, 0)
	dividerInteract.BorderSizePixel = 0
	dividerInteract.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
	dividerInteract.Position = UDim2.fromScale(0.5, 0)
	dividerInteract.Size = UDim2.new(1, 6, 1, 0)
	dividerInteract.Text = ""
	dividerInteract.TextColor3 = Color3.fromRGB(0, 0, 0)
	dividerInteract.TextSize = 14
	dividerInteract.Parent = divider

	local windowControls = Instance.new("Frame")
	windowControls.Name = "WindowControls"
	windowControls.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	windowControls.BackgroundTransparency = 1
	windowControls.BorderColor3 = Color3.fromRGB(0, 0, 0)
	windowControls.BorderSizePixel = 0
	windowControls.Size = UDim2.new(1, 0, 0, 31)

	local controls = Instance.new("Frame")
	controls.Name = "Controls"
	controls.BackgroundColor3 = Color3.fromRGB(119, 174, 94)
	controls.BackgroundTransparency = 1
	controls.BorderColor3 = Color3.fromRGB(0, 0, 0)
	controls.BorderSizePixel = 0
	controls.Size = UDim2.fromScale(1, 1)

	local uIListLayout = Instance.new("UIListLayout")
	uIListLayout.Name = "UIListLayout"
	uIListLayout.Padding = UDim.new(0, 5)
	uIListLayout.FillDirection = Enum.FillDirection.Horizontal
	uIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	uIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	uIListLayout.Parent = controls

	local uIPadding = Instance.new("UIPadding")
	uIPadding.Name = "UIPadding"
	uIPadding.PaddingLeft = UDim.new(0, 11)
	uIPadding.Parent = controls

	local windowControlSettings = {
		sizes = { enabled = UDim2.fromOffset(8, 8), disabled = UDim2.fromOffset(7, 7) },
		transparencies = { enabled = 0, disabled = 1 },
		strokeTransparency = 0.9,
	}

	local stroke = Instance.new("UIStroke")
	stroke.Name = "BaseUIStroke"
	stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	stroke.Color = Color3.fromRGB(255, 255, 255)
	stroke.Transparency = windowControlSettings.strokeTransparency

	local exit = Instance.new("TextButton")
	exit.Name = "Exit"
	exit.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
	exit.Text = ""
	exit.TextColor3 = Color3.fromRGB(0, 0, 0)
	exit.TextSize = 14
	exit.AutoButtonColor = false
	exit.BackgroundColor3 = Color3.fromRGB(250, 93, 86)
	exit.BorderColor3 = Color3.fromRGB(0, 0, 0)
	exit.BorderSizePixel = 0

	local uICorner = Instance.new("UICorner")
	uICorner.Name = "UICorner"
	uICorner.CornerRadius = UDim.new(1, 0)
	uICorner.Parent = exit

	exit.Parent = controls

	local minimize = Instance.new("TextButton")
	minimize.Name = "Minimize"
	minimize.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
	minimize.Text = ""
	minimize.TextColor3 = Color3.fromRGB(0, 0, 0)
	minimize.TextSize = 14
	minimize.AutoButtonColor = false
	minimize.BackgroundColor3 = Color3.fromRGB(252, 190, 57)
	minimize.BorderColor3 = Color3.fromRGB(0, 0, 0)
	minimize.BorderSizePixel = 0
	minimize.LayoutOrder = 1

	local uICorner1 = Instance.new("UICorner")
	uICorner1.Name = "UICorner"
	uICorner1.CornerRadius = UDim.new(1, 0)
	uICorner1.Parent = minimize

	minimize.Parent = controls

	local maximize = Instance.new("TextButton")
	maximize.Name = "Maximize"
	maximize.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
	maximize.Text = ""
	maximize.TextColor3 = Color3.fromRGB(0, 0, 0)
	maximize.TextSize = 14
	maximize.AutoButtonColor = false
	maximize.BackgroundColor3 = Color3.fromRGB(119, 174, 94)
	maximize.BorderColor3 = Color3.fromRGB(0, 0, 0)
	maximize.BorderSizePixel = 0
	maximize.LayoutOrder = 1

	local uICorner2 = Instance.new("UICorner")
	uICorner2.Name = "UICorner"
	uICorner2.CornerRadius = UDim.new(1, 0)
	uICorner2.Parent = maximize

	maximize.Parent = controls

	local function applyState(button, enabled)
		local size = enabled and windowControlSettings.sizes.enabled or windowControlSettings.sizes.disabled
		local transparency = enabled and windowControlSettings.transparencies.enabled or windowControlSettings.transparencies.disabled

		button.Size = size
		button.BackgroundTransparency = transparency
		button.Active = enabled
		button.Interactable = enabled

		for _, child in ipairs(button:GetChildren()) do
			if child:IsA("UIStroke") then
				child.Transparency = transparency
			end
		end
		if not enabled then
			stroke:Clone().Parent = button
		end
	end

	applyState(maximize, false)

	local controlsList = {exit, minimize}
	for _, button in pairs(controlsList) do
		local buttonName = button.Name
		local isEnabled = true

		if Settings.DisabledWindowControls and table.find(Settings.DisabledWindowControls, buttonName) then
			isEnabled = false
		end

		applyState(button, isEnabled)
	end

	controls.Parent = windowControls

	local divider1 = Instance.new("Frame")
	divider1.Name = "Divider"
	divider1.AnchorPoint = Vector2.new(0, 1)
	divider1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	divider1.BackgroundTransparency = 0.9
	divider1.BorderColor3 = Color3.fromRGB(0, 0, 0)
	divider1.BorderSizePixel = 0
	divider1.Position = UDim2.fromScale(0, 1)
	divider1.Size = UDim2.new(1, 0, 0, 1)
	divider1.Parent = windowControls

	windowControls.Parent = sidebar

	local information = Instance.new("Frame")
	information.Name = "Information"
	information.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	information.BackgroundTransparency = 1
	information.BorderColor3 = Color3.fromRGB(0, 0, 0)
	information.BorderSizePixel = 0
	information.Position = UDim2.fromOffset(0, 31)
	information.Size = UDim2.new(1, 0, 0, 60)

	local divider2 = Instance.new("Frame")
	divider2.Name = "Divider"
	divider2.AnchorPoint = Vector2.new(0, 1)
	divider2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	divider2.BackgroundTransparency = 0.9
	divider2.BorderColor3 = Color3.fromRGB(0, 0, 0)
	divider2.BorderSizePixel = 0
	divider2.Position = UDim2.fromScale(0, 1)
	divider2.Size = UDim2.new(1, 0, 0, 1)
	divider2.Parent = information

	local informationHolder = Instance.new("Frame")
	informationHolder.Name = "InformationHolder"
	informationHolder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	informationHolder.BackgroundTransparency = 1
	informationHolder.BorderColor3 = Color3.fromRGB(0, 0, 0)
	informationHolder.BorderSizePixel = 0
	informationHolder.Size = UDim2.fromScale(1, 1)

	local informationHolderUIPadding = Instance.new("UIPadding")
	informationHolderUIPadding.Name = "InformationHolderUIPadding"
	informationHolderUIPadding.PaddingBottom = UDim.new(0, 10)
	informationHolderUIPadding.PaddingLeft = UDim.new(0, 23)
	informationHolderUIPadding.PaddingRight = UDim.new(0, 22)
	informationHolderUIPadding.PaddingTop = UDim.new(0, 10)
	informationHolderUIPadding.Parent = informationHolder

	local globalSettingsButton = Instance.new("ImageButton")
	globalSettingsButton.Name = "GlobalSettingsButton"
	globalSettingsButton.Image = assets.globe
	globalSettingsButton.ImageTransparency = 0.5
	globalSettingsButton.AnchorPoint = Vector2.new(1, 0.5)
	globalSettingsButton.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	globalSettingsButton.BackgroundTransparency = 1
	globalSettingsButton.BorderColor3 = Color3.fromRGB(0, 0, 0)
	globalSettingsButton.BorderSizePixel = 0
	globalSettingsButton.Position = UDim2.fromScale(1, 0.5)
	globalSettingsButton.Size = UDim2.fromOffset(16,16)
	globalSettingsButton.Parent = informationHolder

	local function ChangeGlobalSettingsButtonState(State)
		if State == "Default" then
			Tween(globalSettingsButton, TweenInfo.new(0.2, Enum.EasingStyle.Sine), {
				ImageTransparency = 0.5
			}):Play()
		elseif State == "Hover" then
			Tween(globalSettingsButton, TweenInfo.new(0.2, Enum.EasingStyle.Sine), {
				ImageTransparency = 0.3
			}):Play()
		end
	end

	globalSettingsButton.MouseEnter:Connect(function()
		ChangeGlobalSettingsButtonState("Hover")
	end)
	globalSettingsButton.MouseLeave:Connect(function()
		ChangeGlobalSettingsButtonState("Default")
	end)

	local titleFrame = Instance.new("Frame")
	titleFrame.Name = "TitleFrame"
	titleFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	titleFrame.BackgroundTransparency = 1
	titleFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	titleFrame.BorderSizePixel = 0
	titleFrame.Size = UDim2.fromScale(1, 1)

	local title = Instance.new("TextLabel")
	title.Name = "Title"
	title.FontFace = Font.new(
		assets.interFont,
		Enum.FontWeight.SemiBold,
		Enum.FontStyle.Normal
	)
	title.Text = Settings.Title
	title.TextColor3 = Color3.fromRGB(255, 255, 255)
	title.RichText = true
	title.TextSize = 18
	title.TextTransparency = 0.1
	title.TextTruncate = Enum.TextTruncate.SplitWord
	title.TextXAlignment = Enum.TextXAlignment.Left
	title.TextYAlignment = Enum.TextYAlignment.Top
	title.AutomaticSize = Enum.AutomaticSize.Y
	title.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	title.BackgroundTransparency = 1
	title.BorderColor3 = Color3.fromRGB(0, 0, 0)
	title.BorderSizePixel = 0
	title.Size = UDim2.new(1, -20, 0, 0)
	title.Parent = titleFrame

	local subtitle = Instance.new("TextLabel")
	subtitle.Name = "Subtitle"
	subtitle.FontFace = Font.new(
		assets.interFont,
		Enum.FontWeight.Medium,
		Enum.FontStyle.Normal
	)
	subtitle.RichText = true
	subtitle.Text = Settings.Subtitle
	subtitle.RichText = true
	subtitle.TextColor3 = Color3.fromRGB(255, 255, 255)
	subtitle.TextSize = 12
	subtitle.TextTransparency = 0.7
	subtitle.TextTruncate = Enum.TextTruncate.SplitWord
	subtitle.TextXAlignment = Enum.TextXAlignment.Left
	subtitle.TextYAlignment = Enum.TextYAlignment.Top
	subtitle.AutomaticSize = Enum.AutomaticSize.Y
	subtitle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	subtitle.BackgroundTransparency = 1
	subtitle.BorderColor3 = Color3.fromRGB(0, 0, 0)
	subtitle.BorderSizePixel = 0
	subtitle.LayoutOrder = 1
	subtitle.Size = UDim2.new(1, -20, 0, 0)
	subtitle.Parent = titleFrame

	local titleFrameUIListLayout = Instance.new("UIListLayout")
	titleFrameUIListLayout.Name = "TitleFrameUIListLayout"
	titleFrameUIListLayout.Padding = UDim.new(0, 3)
	titleFrameUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	titleFrameUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	titleFrameUIListLayout.Parent = titleFrame

	titleFrame.Parent = informationHolder

	informationHolder.Parent = information

	information.Parent = sidebar

	local sidebarGroup = Instance.new("Frame")
	sidebarGroup.Name = "SidebarGroup"
	sidebarGroup.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	sidebarGroup.BackgroundTransparency = 1
	sidebarGroup.BorderColor3 = Color3.fromRGB(0, 0, 0)
	sidebarGroup.BorderSizePixel = 0
	sidebarGroup.Position = UDim2.fromOffset(0, 91)
	sidebarGroup.Size = UDim2.new(1, 0, 1, -91)

	local userInfo = Instance.new("Frame")
	userInfo.Name = "UserInfo"
	userInfo.AnchorPoint = Vector2.new(0, 1)
	userInfo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	userInfo.BackgroundTransparency = 1
	userInfo.BorderColor3 = Color3.fromRGB(0, 0, 0)
	userInfo.BorderSizePixel = 0
	userInfo.Position = UDim2.fromScale(0, 1)
	userInfo.Size = UDim2.new(1, 0, 0, 107)

	local informationGroup = Instance.new("Frame")
	informationGroup.Name = "InformationGroup"
	informationGroup.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	informationGroup.BackgroundTransparency = 1
	informationGroup.BorderColor3 = Color3.fromRGB(0, 0, 0)
	informationGroup.BorderSizePixel = 0
	informationGroup.Size = UDim2.fromScale(1, 1)

	local informationGroupUIPadding = Instance.new("UIPadding")
	informationGroupUIPadding.Name = "InformationGroupUIPadding"
	informationGroupUIPadding.PaddingBottom = UDim.new(0, 17)
	informationGroupUIPadding.PaddingLeft = UDim.new(0, 25)
	informationGroupUIPadding.Parent = informationGroup

	local informationGroupUIListLayout = Instance.new("UIListLayout")
	informationGroupUIListLayout.Name = "InformationGroupUIListLayout"
	informationGroupUIListLayout.FillDirection = Enum.FillDirection.Horizontal
	informationGroupUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	informationGroupUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
	informationGroupUIListLayout.Parent = informationGroup

	local userId = LocalPlayer.UserId
	local thumbType = Enum.ThumbnailType.AvatarBust
	local thumbSize = Enum.ThumbnailSize.Size48x48
	local headshotImage, isReady = Players:GetUserThumbnailAsync(userId, thumbType, thumbSize)

	local headshot = Instance.new("ImageLabel")
	headshot.Name = "Headshot"
	headshot.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	headshot.BackgroundTransparency = 1
	headshot.BorderColor3 = Color3.fromRGB(0, 0, 0)
	headshot.BorderSizePixel = 0
	headshot.Size = UDim2.fromOffset(32, 32)
	headshot.Image = (isReady and headshotImage) or "rbxassetid://0"

	local uICorner3 = Instance.new("UICorner")
	uICorner3.Name = "UICorner"
	uICorner3.CornerRadius = UDim.new(1, 0)
	uICorner3.Parent = headshot

	local baseUIStroke2 = Instance.new("UIStroke")
	baseUIStroke2.Name = "BaseUIStroke"
	baseUIStroke2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	baseUIStroke2.Color = Color3.fromRGB(255, 255, 255)
	baseUIStroke2.Transparency = 0.9
	baseUIStroke2.Parent = headshot

	headshot.Parent = informationGroup

	local userAndDisplayFrame = Instance.new("Frame")
	userAndDisplayFrame.Name = "UserAndDisplayFrame"
	userAndDisplayFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	userAndDisplayFrame.BackgroundTransparency = 1
	userAndDisplayFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	userAndDisplayFrame.BorderSizePixel = 0
	userAndDisplayFrame.LayoutOrder = 1
	userAndDisplayFrame.Size = UDim2.new(1, -42, 0, 32)

	local displayName = Instance.new("TextLabel")
	displayName.Name = "DisplayName"
	displayName.FontFace = Font.new(
		assets.interFont,
		Enum.FontWeight.SemiBold,
		Enum.FontStyle.Normal
	)
	displayName.Text = LocalPlayer.DisplayName
	displayName.TextColor3 = Color3.fromRGB(255, 255, 255)
	displayName.TextSize = 13
	displayName.TextTransparency = 0.1
	displayName.TextTruncate = Enum.TextTruncate.SplitWord
	displayName.TextXAlignment = Enum.TextXAlignment.Left
	displayName.TextYAlignment = Enum.TextYAlignment.Top
	displayName.AutomaticSize = Enum.AutomaticSize.XY
	displayName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	displayName.BackgroundTransparency = 1
	displayName.BorderColor3 = Color3.fromRGB(0, 0, 0)
	displayName.BorderSizePixel = 0
	displayName.Parent = userAndDisplayFrame
	displayName.Size = UDim2.fromScale(1,0)

	local userAndDisplayFrameUIPadding = Instance.new("UIPadding")
	userAndDisplayFrameUIPadding.Name = "UserAndDisplayFrameUIPadding"
	userAndDisplayFrameUIPadding.PaddingLeft = UDim.new(0, 8)
	userAndDisplayFrameUIPadding.PaddingTop = UDim.new(0, 3)
	userAndDisplayFrameUIPadding.Parent = userAndDisplayFrame

	local userAndDisplayFrameUIListLayout = Instance.new("UIListLayout")
	userAndDisplayFrameUIListLayout.Name = "UserAndDisplayFrameUIListLayout"
	userAndDisplayFrameUIListLayout.Padding = UDim.new(0, 1)
	userAndDisplayFrameUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	userAndDisplayFrameUIListLayout.Parent = userAndDisplayFrame

	local username = Instance.new("TextLabel")
	username.Name = "Username"
	username.FontFace = Font.new(
		assets.interFont,
		Enum.FontWeight.SemiBold,
		Enum.FontStyle.Normal
	)
	username.Text = "@" .. LocalPlayer.Name
	username.TextColor3 = Color3.fromRGB(255, 255, 255)
	username.TextSize = 12
	username.TextTransparency = 0.7
	username.TextTruncate = Enum.TextTruncate.SplitWord
	username.TextXAlignment = Enum.TextXAlignment.Left
	username.TextYAlignment = Enum.TextYAlignment.Top
	username.AutomaticSize = Enum.AutomaticSize.XY
	username.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	username.BackgroundTransparency = 1
	username.BorderColor3 = Color3.fromRGB(0, 0, 0)
	username.BorderSizePixel = 0
	username.LayoutOrder = 1
	username.Parent = userAndDisplayFrame
	username.Size = UDim2.fromScale(1,0)

	userAndDisplayFrame.Parent = informationGroup

	informationGroup.Parent = userInfo

	local userInfoUIPadding = Instance.new("UIPadding")
	userInfoUIPadding.Name = "UserInfoUIPadding"
	userInfoUIPadding.PaddingLeft = UDim.new(0, 10)
	userInfoUIPadding.PaddingRight = UDim.new(0, 10)
	userInfoUIPadding.Parent = userInfo

	userInfo.Parent = sidebarGroup

	local sidebarGroupUIPadding = Instance.new("UIPadding")
	sidebarGroupUIPadding.Name = "SidebarGroupUIPadding"
	sidebarGroupUIPadding.PaddingLeft = UDim.new(0, 10)
	sidebarGroupUIPadding.PaddingRight = UDim.new(0, 10)
	sidebarGroupUIPadding.PaddingTop = UDim.new(0, 31)
	sidebarGroupUIPadding.Parent = sidebarGroup

	local tabSwitchers = Instance.new("Frame")
	tabSwitchers.Name = "TabSwitchers"
	tabSwitchers.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	tabSwitchers.BackgroundTransparency = 1
	tabSwitchers.BorderColor3 = Color3.fromRGB(0, 0, 0)
	tabSwitchers.BorderSizePixel = 0
	tabSwitchers.Size = UDim2.new(1, 0, 1, -107)

	local tabSwitchersScrollingFrame = Instance.new("ScrollingFrame")
	tabSwitchersScrollingFrame.Name = "TabSwitchersScrollingFrame"
	tabSwitchersScrollingFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	tabSwitchersScrollingFrame.BottomImage = ""
	tabSwitchersScrollingFrame.CanvasSize = UDim2.new()
	tabSwitchersScrollingFrame.ScrollBarImageTransparency = 0.8
	tabSwitchersScrollingFrame.ScrollBarThickness = 1
	tabSwitchersScrollingFrame.TopImage = ""
	tabSwitchersScrollingFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	tabSwitchersScrollingFrame.BackgroundTransparency = 1
	tabSwitchersScrollingFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
	tabSwitchersScrollingFrame.BorderSizePixel = 0
	tabSwitchersScrollingFrame.Size = UDim2.fromScale(1, 1)

	local tabSwitchersScrollingFrameUIListLayout = Instance.new("UIListLayout")
	tabSwitchersScrollingFrameUIListLayout.Name = "TabSwitchersScrollingFrameUIListLayout"
	tabSwitchersScrollingFrameUIListLayout.Padding = UDim.new(0, 17)
	tabSwitchersScrollingFrameUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	tabSwitchersScrollingFrameUIListLayout.Parent = tabSwitchersScrollingFrame

	local tabSwitchersScrollingFrameUIPadding = Instance.new("UIPadding")
	tabSwitchersScrollingFrameUIPadding.Name = "TabSwitchersScrollingFrameUIPadding"
	tabSwitchersScrollingFrameUIPadding.PaddingTop = UDim.new(0, 2)
	tabSwitchersScrollingFrameUIPadding.Parent = tabSwitchersScrollingFrame

	tabSwitchersScrollingFrame.Parent = tabSwitchers

	tabSwitchers.Parent = sidebarGroup

	sidebarGroup.Parent = sidebar

	sidebar.Parent = base

	local content = Instance.new("Frame")
	content.Name = "Content"
	content.AnchorPoint = Vector2.new(1, 0)
	content.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	content.BackgroundTransparency = 1
	content.BorderColor3 = Color3.fromRGB(0, 0, 0)
	content.BorderSizePixel = 0
	content.Position = UDim2.fromScale(1, 4.69e-08)
	content.Size = UDim2.new(0, (base.AbsoluteSize.X - sidebar.AbsoluteSize.X), 1, 0)

	local resizingContent = false
	local defaultSidebarWidth = sidebar.AbsoluteSize.X
	local initialMouseX, initialSidebarWidth
	local snapRange = 20
	local minSidebarWidth = 107
	local maxSidebarWidth = base.AbsoluteSize.X - minSidebarWidth

	local TweenSettings = {
		DefaultTransparency = 0.9,
		HoverTransparency = 0.85,

		EasingStyle = Enum.EasingStyle.Sine
	}

	local function ChangeState(State)
		Tween(divider, TweenInfo.new(0.2, TweenSettings.EasingStyle), {
			BackgroundTransparency = State == "Idle" and TweenSettings.DefaultTransparency or TweenSettings.HoverTransparency
		}):Play()  
	end

	dividerInteract.MouseEnter:Connect(function()
		ChangeState("Hover")
	end)
	dividerInteract.MouseLeave:Connect(function()
		ChangeState("Idle")
	end)

	dividerInteract.MouseButton1Down:Connect(function()
		resizingContent = true
		initialMouseX = UserInputService:GetMouseLocation().X
		initialSidebarWidth = sidebar.AbsoluteSize.X
	end)

	UserInputService.InputEnded:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			resizingContent = false
		end
	end)

	UserInputService.InputChanged:Connect(function(input)
		if resizingContent and input.UserInputType == Enum.UserInputType.MouseMovement then
			local deltaX = UserInputService:GetMouseLocation().X - initialMouseX
			local newSidebarWidth = initialSidebarWidth + deltaX

			if math.abs(newSidebarWidth - defaultSidebarWidth) < snapRange then
				newSidebarWidth = defaultSidebarWidth
			else
				newSidebarWidth = math.clamp(newSidebarWidth, minSidebarWidth, maxSidebarWidth)
			end

			sidebar.Size = UDim2.new(0, newSidebarWidth, 1, 0)
			content.Size = UDim2.new(0, base.AbsoluteSize.X - newSidebarWidth, 1, 0)
		end
	end)

	local topbar = Instance.new("Frame")
	topbar.Name = "Topbar"
	topbar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	topbar.BackgroundTransparency = 1
	topbar.BorderColor3 = Color3.fromRGB(0, 0, 0)
	topbar.BorderSizePixel = 0
	topbar.Size = UDim2.new(1, 0, 0, 63)

	local divider4 = Instance.new("Frame")
	divider4.Name = "Divider"
	divider4.AnchorPoint = Vector2.new(0, 1)
	divider4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	divider4.BackgroundTransparency = 0.9
	divider4.BorderColor3 = Color3.fromRGB(0, 0, 0)
	divider4.BorderSizePixel = 0
	divider4.Position = UDim2.fromScale(0, 1)
	divider4.Size = UDim2.new(1, 0, 0, 1)
	divider4.Parent = topbar

	local elements = Instance.new("Frame")
	elements.Name = "Elements"
	elements.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	elements.BackgroundTransparency = 1
	elements.BorderColor3 = Color3.fromRGB(0, 0, 0)
	elements.BorderSizePixel = 0
	elements.Size = UDim2.fromScale(1, 1)

	local uIPadding2 = Instance.new("UIPadding")
	uIPadding2.Name = "UIPadding"
	uIPadding2.PaddingLeft = UDim.new(0, 20)
	uIPadding2.PaddingRight = UDim.new(0, 20)
	uIPadding2.Parent = elements

	local moveIcon = Instance.new("ImageButton")
	moveIcon.Name = "MoveIcon"
	moveIcon.Image = assets.transform
	moveIcon.ImageTransparency = 0.7
	moveIcon.AnchorPoint = Vector2.new(1, 0.5)
	moveIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	moveIcon.BackgroundTransparency = 1
	moveIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
	moveIcon.BorderSizePixel = 0
	moveIcon.Position = UDim2.fromScale(1, 0.5)
	moveIcon.Size = UDim2.fromOffset(15, 15)
	moveIcon.Parent = elements
	moveIcon.Visible = not Settings.DragStyle or Settings.DragStyle == 1

	local interact = Instance.new("TextButton")
	interact.Name = "Interact"
	interact.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
	interact.Text = ""
	interact.TextColor3 = Color3.fromRGB(0, 0, 0)
	interact.TextSize = 14
	interact.AnchorPoint = Vector2.new(0.5, 0.5)
	interact.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	interact.BackgroundTransparency = 1
	interact.BorderColor3 = Color3.fromRGB(0, 0, 0)
	interact.BorderSizePixel = 0
	interact.Position = UDim2.fromScale(0.5, 0.5)
	interact.Size = UDim2.fromOffset(40, 40)
	interact.Parent = moveIcon

	local function ChangemoveIconState(State)
		if State == "Default" then
			Tween(moveIcon, TweenInfo.new(0.2, Enum.EasingStyle.Sine), {
				ImageTransparency = 0.7
			}):Play()
		elseif State == "Hover" then
			Tween(moveIcon, TweenInfo.new(0.2, Enum.EasingStyle.Sine), {
				ImageTransparency = 0.4
			}):Play()
		end
	end

	interact.MouseEnter:Connect(function()
		ChangemoveIconState("Hover")
	end)
	interact.MouseLeave:Connect(function()
		ChangemoveIconState("Default")
	end)

	local dragging_ = false
	local dragInput
	local dragStart
	local startPos

	local function update(input)
		local delta = input.Position - dragStart
		base.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end

	local function onDragStart(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging_ = true
			dragStart = input.Position
			startPos = base.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging_ = false
				end
			end)
		end
	end

	local function onDragUpdate(input)
		if dragging_ and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			dragInput = input
		end
	end

	if not Settings.DragStyle or Settings.DragStyle == 1 then
		interact.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				onDragStart(input)
			end
		end)

		interact.InputChanged:Connect(onDragUpdate)

		UserInputService.InputChanged:Connect(function(input)
			if input == dragInput and dragging_ then
				update(input)
			end
		end)

		interact.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging_ = false
			end
		end)
	elseif Settings.DragStyle == 2 then
		base.InputBegan:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				onDragStart(input)
			end
		end)

		base.InputChanged:Connect(onDragUpdate)

		UserInputService.InputChanged:Connect(function(input)
			if input == dragInput and dragging_ then
				update(input)
			end
		end)

		base.InputEnded:Connect(function(input)
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				dragging_ = false
			end
		end)
	end

	local currentTab = Instance.new("TextLabel")
	currentTab.Name = "CurrentTab"
	currentTab.FontFace = Font.new(assets.interFont)
	currentTab.RichText = true
	currentTab.Text = ""
	currentTab.RichText = true
	currentTab.TextColor3 = Color3.fromRGB(255, 255, 255)
	currentTab.TextSize = 15
	currentTab.TextTransparency = 0.5
	currentTab.TextTruncate = Enum.TextTruncate.SplitWord
	currentTab.TextXAlignment = Enum.TextXAlignment.Left
	currentTab.TextYAlignment = Enum.TextYAlignment.Top
	currentTab.AnchorPoint = Vector2.new(0, 0.5)
	currentTab.AutomaticSize = Enum.AutomaticSize.Y
	currentTab.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	currentTab.BackgroundTransparency = 1
	currentTab.BorderColor3 = Color3.fromRGB(0, 0, 0)
	currentTab.BorderSizePixel = 0
	currentTab.Position = UDim2.fromScale(0, 0.5)
	currentTab.Size = UDim2.fromScale(0.9, 0)
	currentTab.Parent = elements

	elements.Parent = topbar

	topbar.Parent = content

	content.Parent = base

	local globalSettings = Instance.new("Frame")
	globalSettings.Name = "GlobalSettings"
	globalSettings.AutomaticSize = Enum.AutomaticSize.XY
	globalSettings.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
	globalSettings.BorderColor3 = Color3.fromRGB(0, 0, 0)
	globalSettings.BorderSizePixel = 0
	globalSettings.Position = UDim2.fromScale(0.298, 0.104)

	local globalSettingsUIStroke = Instance.new("UIStroke")
	globalSettingsUIStroke.Name = "GlobalSettingsUIStroke"
	globalSettingsUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	globalSettingsUIStroke.Color = Color3.fromRGB(255, 255, 255)
	globalSettingsUIStroke.Transparency = 0.9
	globalSettingsUIStroke.Parent = globalSettings

	local globalSettingsUICorner = Instance.new("UICorner")
	globalSettingsUICorner.Name = "GlobalSettingsUICorner"
	globalSettingsUICorner.CornerRadius = UDim.new(0, 10)
	globalSettingsUICorner.Parent = globalSettings

	local globalSettingsUIPadding = Instance.new("UIPadding")
	globalSettingsUIPadding.Name = "GlobalSettingsUIPadding"
	globalSettingsUIPadding.PaddingBottom = UDim.new(0, 10)
	globalSettingsUIPadding.PaddingTop = UDim.new(0, 10)
	globalSettingsUIPadding.Parent = globalSettings

	local globalSettingsUIListLayout = Instance.new("UIListLayout")
	globalSettingsUIListLayout.Name = "GlobalSettingsUIListLayout"
	globalSettingsUIListLayout.Padding = UDim.new(0, 5)
	globalSettingsUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
	globalSettingsUIListLayout.Parent = globalSettings

	local globalSettingsUIScale = Instance.new("UIScale")
	globalSettingsUIScale.Name = "GlobalSettingsUIScale"
	globalSettingsUIScale.Scale = 1e-07
	globalSettingsUIScale.Parent = globalSettings
	globalSettings.Parent = base
	base.Parent = macLib

	function WindowFunctions:UpdateTitle(NewTitle)
		title.Text = NewTitle
	end

	function WindowFunctions:UpdateSubtitle(NewSubtitle)
		subtitle.Text = NewSubtitle
	end

	local hovering
	local toggled = globalSettingsUIScale.Scale == 1 and true or false
	local function toggle()
		if not toggled then
			local intween = Tween(globalSettingsUIScale, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				Scale = 1
			})
			intween:Play()
			intween.Completed:Wait()
			toggled = true
		elseif toggled then
			local outtween = Tween(globalSettingsUIScale, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				Scale = 0
			})
			outtween:Play()
			outtween.Completed:Wait()
			toggled = false
		end
	end
	globalSettingsButton.MouseButton1Click:Connect(function()
		if not hasGlobalSetting then return end
		toggle()
	end)
	globalSettings.MouseEnter:Connect(function()
		hovering = true
	end)
	globalSettings.MouseLeave:Connect(function()
		hovering = false
	end)
	UserInputService.InputEnded:Connect(function(inp)
		if inp.UserInputType == Enum.UserInputType.MouseButton1 and toggled and not hovering then
			toggle()
		end
	end)

	local BlurTarget = base

	local HS = HttpService
	local camera = workspace.CurrentCamera
	local MTREL = "Glass"
	local binds = {}
	local wedgeguid = HS:GenerateGUID(true)

	local DepthOfField

	for _,v in pairs(Lighting:GetChildren()) do
		if not v:IsA("DepthOfFieldEffect") and v:HasTag(".") then
			DepthOfField = Instance.new('DepthOfFieldEffect')
			DepthOfField.FarIntensity = 0
			DepthOfField.FocusDistance = 51.6
			DepthOfField.InFocusRadius = 50
			DepthOfField.NearIntensity = 1
			DepthOfField.Name = HS:GenerateGUID(true)
			DepthOfField:AddTag(".")
		elseif v:IsA("DepthOfFieldEffect") and v:HasTag(".") then
			DepthOfField = v
		end
	end

	if not DepthOfField then
		DepthOfField = Instance.new('DepthOfFieldEffect')
		DepthOfField.FarIntensity = 0
		DepthOfField.FocusDistance = 51.6
		DepthOfField.InFocusRadius = 50
		DepthOfField.NearIntensity = 1
		DepthOfField.Name = HS:GenerateGUID(true)
		DepthOfField:AddTag(".")
	end

	local frame = Instance.new('Frame')
	frame.Parent = BlurTarget
	frame.Size = UDim2.new(0.97, 0, 0.97, 0)
	frame.Position = UDim2.new(0.5, 0, 0.5, 0)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.BackgroundTransparency = 1
	frame.Name = HS:GenerateGUID(true)

	do
		local function IsNotNaN(x)
			return x == x
		end
		local continue = IsNotNaN(camera:ScreenPointToRay(0,0).Origin.x)
		while not continue do
			RunService.RenderStepped:Wait()
			continue = IsNotNaN(camera:ScreenPointToRay(0,0).Origin.x)
		end
	end

	local DrawQuad; do
		local acos, max, pi, sqrt = math.acos, math.max, math.pi, math.sqrt
		local sz = 0.2

		local function DrawTriangle(v1, v2, v3, p0, p1)
			local s1 = (v1 - v2).magnitude
			local s2 = (v2 - v3).magnitude
			local s3 = (v3 - v1).magnitude
			local smax = max(s1, s2, s3)
			local A, B, C
			if s1 == smax then
				A, B, C = v1, v2, v3
			elseif s2 == smax then
				A, B, C = v2, v3, v1
			elseif s3 == smax then
				A, B, C = v3, v1, v2
			end

			local para = ( (B-A).x*(C-A).x + (B-A).y*(C-A).y + (B-A).z*(C-A).z ) / (A-B).magnitude
			local perp = sqrt((C-A).magnitude^2 - para*para)
			local dif_para = (A - B).magnitude - para

			local st = CFrame.new(B, A)
			local za = CFrame.Angles(pi/2,0,0)

			local cf0 = st

			local Top_Look = (cf0 * za).lookVector
			local Mid_Point = A + CFrame.new(A, B).lookVector * para
			local Needed_Look = CFrame.new(Mid_Point, C).lookVector
			local dot = Top_Look.x*Needed_Look.x + Top_Look.y*Needed_Look.y + Top_Look.z*Needed_Look.z

			local ac = CFrame.Angles(0, 0, acos(dot))

			cf0 = cf0 * ac
			if ((cf0 * za).lookVector - Needed_Look).magnitude > 0.01 then
				cf0 = cf0 * CFrame.Angles(0, 0, -2*acos(dot))
			end
			cf0 = cf0 * CFrame.new(0, perp/2, -(dif_para + para/2))

			local cf1 = st * ac * CFrame.Angles(0, pi, 0)
			if ((cf1 * za).lookVector - Needed_Look).magnitude > 0.01 then
				cf1 = cf1 * CFrame.Angles(0, 0, 2*acos(dot))
			end
			cf1 = cf1 * CFrame.new(0, perp/2, dif_para/2)

			if not p0 then
				p0 = Instance.new('Part')
				p0.FormFactor = 'Custom'
				p0.TopSurface = 0
				p0.BottomSurface = 0
				p0.Anchored = true
				p0.CanCollide = false
				p0.CastShadow = false
				p0.Material = MTREL
				p0.Size = Vector3.new(sz, sz, sz)
				p0.Name = HS:GenerateGUID(true)
				local mesh = Instance.new('SpecialMesh', p0)
				mesh.MeshType = 2
				mesh.Name = wedgeguid
			end
			p0[wedgeguid].Scale = Vector3.new(0, perp/sz, para/sz)
			p0.CFrame = cf0

			if not p1 then
				p1 = p0:clone()
			end
			p1[wedgeguid].Scale = Vector3.new(0, perp/sz, dif_para/sz)
			p1.CFrame = cf1

			return p0, p1
		end

		function DrawQuad(v1, v2, v3, v4, parts)
			parts[1], parts[2] = DrawTriangle(v1, v2, v3, parts[1], parts[2])
			parts[3], parts[4] = DrawTriangle(v3, v2, v4, parts[3], parts[4])
		end
	end

	if binds[frame] then
		return binds[frame].parts
	end

	local parts = {}

	local parents = {}
	do
		local function add(child)
			if child:IsA'GuiObject' then
				parents[#parents + 1] = child
				add(child.Parent)
			end
		end
		add(frame)
	end

	local function IsVisible(instance)
		while instance do
			if instance:IsA("GuiObject") then
				if not instance.Visible then
					return false
				end
			elseif instance:IsA("ScreenGui") then
				if not instance.Enabled then
					return false
				end
				break
			end
			instance = instance.Parent
		end
		return true
	end

	local function UpdateOrientation(fetchProps)
		if not IsVisible(frame) or not acrylicBlur or unloaded then
			for _, pt in pairs(parts) do
				pt.Parent = nil
				DepthOfField.Enabled = false
				DepthOfField.Parent = nil
			end
			return
		end
		if not DepthOfField.Parent then
			DepthOfField.Parent = Lighting
		end
		DepthOfField.Enabled = true
		local properties = {
			Transparency = 0.98;
			BrickColor = BrickColor.new('Institutional white');
		}
		local zIndex = 1 - 0.05*frame.ZIndex

		local tl, br = frame.AbsolutePosition, frame.AbsolutePosition + frame.AbsoluteSize
		local tr, bl = Vector2.new(br.x, tl.y), Vector2.new(tl.x, br.y)
		do
			local rot = 0;
			for _, v in ipairs(parents) do
				rot = rot + v.Rotation
			end
			if rot ~= 0 and rot%180 ~= 0 then
				local mid = tl:lerp(br, 0.5)
				local s, c = math.sin(math.rad(rot)), math.cos(math.rad(rot))
				local vec = tl
				tl = Vector2.new(c*(tl.x - mid.x) - s*(tl.y - mid.y), s*(tl.x - mid.x) + c*(tl.y - mid.y)) + mid
				tr = Vector2.new(c*(tr.x - mid.x) - s*(tr.y - mid.y), s*(tr.x - mid.x) + c*(tr.y - mid.y)) + mid
				bl = Vector2.new(c*(bl.x - mid.x) - s*(bl.y - mid.y), s*(bl.x - mid.x) + c*(bl.y - mid.y)) + mid
				br = Vector2.new(c*(br.x - mid.x) - s*(br.y - mid.y), s*(br.x - mid.x) + c*(br.y - mid.y)) + mid
			end
		end
		DrawQuad(
			camera:ScreenPointToRay(tl.x, tl.y, zIndex).Origin, 
			camera:ScreenPointToRay(tr.x, tr.y, zIndex).Origin, 
			camera:ScreenPointToRay(bl.x, bl.y, zIndex).Origin, 
			camera:ScreenPointToRay(br.x, br.y, zIndex).Origin, 
			parts
		)
		if fetchProps then
			for _, pt in pairs(parts) do
				pt.Parent = camera
			end
			for propName, propValue in pairs(properties) do
				for _, pt in pairs(parts) do
					pt[propName] = propValue
				end
			end
		end
	end

	UpdateOrientation(true)

	RunService.RenderStepped:Connect(UpdateOrientation)

	function WindowFunctions:GlobalSetting(Settings)
		hasGlobalSetting = true
		local GlobalSettingFunctions = {}
		local globalSetting = Instance.new("TextButton")
		globalSetting.Name = "GlobalSetting"
		globalSetting.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
		globalSetting.Text = ""
		globalSetting.TextColor3 = Color3.fromRGB(0, 0, 0)
		globalSetting.TextSize = 14
		globalSetting.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		globalSetting.BackgroundTransparency = 1
		globalSetting.BorderColor3 = Color3.fromRGB(0, 0, 0)
		globalSetting.BorderSizePixel = 0
		globalSetting.Size = UDim2.fromOffset(200, 30)

		local globalSettingToggleUIPadding = Instance.new("UIPadding")
		globalSettingToggleUIPadding.Name = "GlobalSettingToggleUIPadding"
		globalSettingToggleUIPadding.PaddingLeft = UDim.new(0, 15)
		globalSettingToggleUIPadding.Parent = globalSetting

		local settingName = Instance.new("TextLabel")
		settingName.Name = "SettingName"
		settingName.FontFace = Font.new(assets.interFont)
		settingName.Text = Settings.Name
		settingName.RichText = true
		settingName.TextColor3 = Color3.fromRGB(255, 255, 255)
		settingName.TextSize = 13
		settingName.TextTransparency = 0.5
		settingName.TextTruncate = Enum.TextTruncate.SplitWord
		settingName.TextXAlignment = Enum.TextXAlignment.Left
		settingName.TextYAlignment = Enum.TextYAlignment.Top
		settingName.AnchorPoint = Vector2.new(0, 0.5)
		settingName.AutomaticSize = Enum.AutomaticSize.Y
		settingName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		settingName.BackgroundTransparency = 1
		settingName.BorderColor3 = Color3.fromRGB(0, 0, 0)
		settingName.BorderSizePixel = 0
		settingName.Position = UDim2.fromScale(1.3e-07, 0.5)
		settingName.Size = UDim2.new(1,-40,0,0)
		settingName.Parent = globalSetting

		local globalSettingToggleUIListLayout = Instance.new("UIListLayout")
		globalSettingToggleUIListLayout.Name = "GlobalSettingToggleUIListLayout"
		globalSettingToggleUIListLayout.Padding = UDim.new(0, 10)
		globalSettingToggleUIListLayout.FillDirection = Enum.FillDirection.Horizontal
		globalSettingToggleUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		globalSettingToggleUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		globalSettingToggleUIListLayout.Parent = globalSetting

		local checkmark = Instance.new("TextLabel")
		checkmark.Name = "Checkmark"
		checkmark.FontFace = Font.new(
			assets.interFont,
			Enum.FontWeight.Medium,
			Enum.FontStyle.Normal
		)
		checkmark.Text = "✓"
		checkmark.TextColor3 = Color3.fromRGB(255, 255, 255)
		checkmark.TextSize = 13
		checkmark.TextTransparency = 1
		checkmark.TextXAlignment = Enum.TextXAlignment.Left
		checkmark.TextYAlignment = Enum.TextYAlignment.Top
		checkmark.AnchorPoint = Vector2.new(0, 0.5)
		checkmark.AutomaticSize = Enum.AutomaticSize.Y
		checkmark.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		checkmark.BackgroundTransparency = 1
		checkmark.BorderColor3 = Color3.fromRGB(0, 0, 0)
		checkmark.BorderSizePixel = 0
		checkmark.LayoutOrder = -1
		checkmark.Position = UDim2.fromScale(1.3e-07, 0.5)
		checkmark.Size = UDim2.fromOffset(-10, 0)
		checkmark.Parent = globalSetting

		globalSetting.Parent = globalSettings

		local tweensettings = {
			duration = 0.2,
			easingStyle = Enum.EasingStyle.Quint,
			transparencyIn = 0.2,
			transparencyOut = 0.5,
			checkSizeIncrease = 12,
			checkSizeDecrease = -globalSettingToggleUIListLayout.Padding.Offset,
			waitTime = 1
		}

		local tweens = {
			checkIn = Tween(checkmark, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle), {
				Size = UDim2.new(checkmark.Size.X.Scale, tweensettings.checkSizeIncrease, checkmark.Size.Y.Scale, checkmark.Size.Y.Offset)
			}),
			checkOut = Tween(checkmark, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle),{
				Size = UDim2.new(checkmark.Size.X.Scale, tweensettings.checkSizeDecrease, checkmark.Size.Y.Scale, checkmark.Size.Y.Offset)
			}),
			nameIn = Tween(settingName, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle),{
				TextTransparency = tweensettings.transparencyIn
			}),
			nameOut = Tween(settingName, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle),{
				TextTransparency = tweensettings.transparencyOut
			})
		}

		local function Toggle(State)
			if not State then
				tweens.checkOut:Play()
				tweens.nameOut:Play()
				checkmark:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
					if checkmark.AbsoluteSize.X <= 0 then
						checkmark.TextTransparency = 1
					end
				end)
			else
				tweens.checkIn:Play()
				tweens.nameIn:Play()
				checkmark:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
					if checkmark.AbsoluteSize.X > 0 then
						checkmark.TextTransparency = 0
					end
				end)
			end
		end

		local toggled = Settings.Default
		Toggle(toggled)

		globalSetting.MouseButton1Click:Connect(function()
			toggled = not toggled
			Toggle(toggled)

			task.spawn(function()
				if Settings.Callback then
					Settings.Callback(toggled)
				end
			end)
		end)

		function GlobalSettingFunctions:UpdateName(NewName)
			settingName.Text = NewName
		end

		function GlobalSettingFunctions:UpdateState(NewState)
			Toggle(NewState)
			toggled = NewState
		end

		return GlobalSettingFunctions
	end

	function WindowFunctions:TabGroup()
		local SectionFunctions = {}

		local tabGroup = Instance.new("Frame")
		tabGroup.Name = "Section"
		tabGroup.AutomaticSize = Enum.AutomaticSize.Y
		tabGroup.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		tabGroup.BackgroundTransparency = 1
		tabGroup.BorderColor3 = Color3.fromRGB(0, 0, 0)
		tabGroup.BorderSizePixel = 0
		tabGroup.Size = UDim2.fromScale(1, 0)

		local divider3 = Instance.new("Frame")
		divider3.Name = "Divider"
		divider3.AnchorPoint = Vector2.new(0.5, 1)
		divider3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		divider3.BackgroundTransparency = 0.9
		divider3.BorderColor3 = Color3.fromRGB(0, 0, 0)
		divider3.BorderSizePixel = 0
		divider3.Position = UDim2.fromScale(0.5, 1)
		divider3.Size = UDim2.new(1, -21, 0, 1)
		divider3.Parent = tabGroup

		local sectionTabSwitchers = Instance.new("Frame")
		sectionTabSwitchers.Name = "SectionTabSwitchers"
		sectionTabSwitchers.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		sectionTabSwitchers.BackgroundTransparency = 1
		sectionTabSwitchers.BorderColor3 = Color3.fromRGB(0, 0, 0)
		sectionTabSwitchers.BorderSizePixel = 0
		sectionTabSwitchers.Size = UDim2.fromScale(1, 1)

		local uIListLayout1 = Instance.new("UIListLayout")
		uIListLayout1.Name = "UIListLayout"
		uIListLayout1.Padding = UDim.new(0, 15)
		uIListLayout1.HorizontalAlignment = Enum.HorizontalAlignment.Center
		uIListLayout1.SortOrder = Enum.SortOrder.LayoutOrder
		uIListLayout1.Parent = sectionTabSwitchers

		local uIPadding1 = Instance.new("UIPadding")
		uIPadding1.Name = "UIPadding"
		uIPadding1.PaddingBottom = UDim.new(0, 15)
		uIPadding1.Parent = sectionTabSwitchers

		sectionTabSwitchers.Parent = tabGroup
		tabGroup.Parent = tabSwitchersScrollingFrame

		function SectionFunctions:Tab(Settings)
			local TabFunctions = {Settings = Settings}
			local tabSwitcher = Instance.new("TextButton")
			tabSwitcher.Name = "TabSwitcher"
			tabSwitcher.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
			tabSwitcher.Text = ""
			tabSwitcher.TextColor3 = Color3.fromRGB(0, 0, 0)
			tabSwitcher.TextSize = 14
			tabSwitcher.AutoButtonColor = false
			tabSwitcher.AnchorPoint = Vector2.new(0.5, 0)
			tabSwitcher.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			tabSwitcher.BackgroundTransparency = 1
			tabSwitcher.BorderColor3 = Color3.fromRGB(0, 0, 0)
			tabSwitcher.BorderSizePixel = 0
			tabSwitcher.Position = UDim2.fromScale(0.5, 0)
			tabSwitcher.Size = UDim2.new(1, -21, 0, 40)

			tabIndex += 1
			tabSwitcher.LayoutOrder = tabIndex

			local tabSwitcherUICorner = Instance.new("UICorner")
			tabSwitcherUICorner.Name = "TabSwitcherUICorner"
			tabSwitcherUICorner.Parent = tabSwitcher

			local tabSwitcherUIStroke = Instance.new("UIStroke")
			tabSwitcherUIStroke.Name = "TabSwitcherUIStroke"
			tabSwitcherUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
			tabSwitcherUIStroke.Color = Color3.fromRGB(255, 255, 255)
			tabSwitcherUIStroke.Transparency = 1
			tabSwitcherUIStroke.Parent = tabSwitcher

			local tabSwitcherUIListLayout = Instance.new("UIListLayout")
			tabSwitcherUIListLayout.Name = "TabSwitcherUIListLayout"
			tabSwitcherUIListLayout.Padding = UDim.new(0, 9)
			tabSwitcherUIListLayout.FillDirection = Enum.FillDirection.Horizontal
			tabSwitcherUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
			tabSwitcherUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
			tabSwitcherUIListLayout.Parent = tabSwitcher

			local tabImage

			if Settings.Image then
				tabImage = Instance.new("ImageLabel")
				tabImage.Name = "TabImage"
				tabImage.Image = Settings.Image
				tabImage.ImageTransparency = 0.5
				tabImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				tabImage.BackgroundTransparency = 1
				tabImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
				tabImage.BorderSizePixel = 0
				tabImage.Size = UDim2.fromOffset(18, 18)
				tabImage.Parent = tabSwitcher
			end

			local tabSwitcherName = Instance.new("TextLabel")
			tabSwitcherName.Name = "TabSwitcherName"
			tabSwitcherName.FontFace = Font.new(
				assets.interFont,
				Enum.FontWeight.Medium,
				Enum.FontStyle.Normal
			)
			tabSwitcherName.Text = Settings.Name
			tabSwitcherName.RichText = true
			tabSwitcherName.TextColor3 = Color3.fromRGB(255, 255, 255)
			tabSwitcherName.TextSize = 16
			tabSwitcherName.TextTransparency = 0.5
			tabSwitcherName.TextTruncate = Enum.TextTruncate.SplitWord
			tabSwitcherName.TextXAlignment = Enum.TextXAlignment.Left
			tabSwitcherName.TextYAlignment = Enum.TextYAlignment.Top
			tabSwitcherName.AutomaticSize = Enum.AutomaticSize.Y
			tabSwitcherName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			tabSwitcherName.BackgroundTransparency = 1
			tabSwitcherName.BorderColor3 = Color3.fromRGB(0, 0, 0)
			tabSwitcherName.BorderSizePixel = 0
			tabSwitcherName.Size = UDim2.fromScale(1, 0)
			tabSwitcherName.Parent = tabSwitcher
			tabSwitcherName.LayoutOrder = 1

			local tabSwitcherUIPadding = Instance.new("UIPadding")
			tabSwitcherUIPadding.Name = "TabSwitcherUIPadding"
			tabSwitcherUIPadding.PaddingLeft = UDim.new(0, 24)
			tabSwitcherUIPadding.PaddingRight = UDim.new(0, 35)
			tabSwitcherUIPadding.PaddingTop = UDim.new(0, 1)
			tabSwitcherUIPadding.Parent = tabSwitcher

			tabSwitcher.Parent = sectionTabSwitchers

			local elements1 = Instance.new("Frame")
			elements1.Name = "Elements"
			elements1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			elements1.BackgroundTransparency = 1
			elements1.BorderColor3 = Color3.fromRGB(0, 0, 0)
			elements1.BorderSizePixel = 0
			elements1.Position = UDim2.fromOffset(0, 63)
			elements1.Size = UDim2.new(1, 0, 1, -63)
			elements1.ClipsDescendants = true

			local elementsUIPadding = Instance.new("UIPadding")
			elementsUIPadding.Name = "ElementsUIPadding"
			elementsUIPadding.PaddingRight = UDim.new(0, 5)
			elementsUIPadding.PaddingTop = UDim.new(0, 10)
			elementsUIPadding.PaddingBottom = UDim.new(0, 10)
			elementsUIPadding.Parent = elements1

			local elementsScrolling = Instance.new("ScrollingFrame")
			elementsScrolling.Name = "ElementsScrolling"
			elementsScrolling.AutomaticCanvasSize = Enum.AutomaticSize.Y
			elementsScrolling.BottomImage = ""
			elementsScrolling.CanvasSize = UDim2.new()
			elementsScrolling.ScrollBarImageTransparency = 0.5
			elementsScrolling.ScrollBarThickness = 1
			elementsScrolling.TopImage = ""
			elementsScrolling.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			elementsScrolling.BackgroundTransparency = 1
			elementsScrolling.BorderColor3 = Color3.fromRGB(0, 0, 0)
			elementsScrolling.BorderSizePixel = 0
			elementsScrolling.Size = UDim2.fromScale(1, 1)
			elementsScrolling.ClipsDescendants = false

			local elementsScrollingUIPadding = Instance.new("UIPadding")
			elementsScrollingUIPadding.Name = "ElementsScrollingUIPadding"
			elementsScrollingUIPadding.PaddingBottom = UDim.new(0, 5)
			elementsScrollingUIPadding.PaddingLeft = UDim.new(0, 11)
			elementsScrollingUIPadding.PaddingRight = UDim.new(0, 3)
			elementsScrollingUIPadding.PaddingTop = UDim.new(0, 5)
			elementsScrollingUIPadding.Parent = elementsScrolling

			local elementsScrollingUIListLayout = Instance.new("UIListLayout")
			elementsScrollingUIListLayout.Name = "ElementsScrollingUIListLayout"
			elementsScrollingUIListLayout.Padding = UDim.new(0, 15)
			elementsScrollingUIListLayout.FillDirection = Enum.FillDirection.Horizontal
			elementsScrollingUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
			elementsScrollingUIListLayout.Parent = elementsScrolling

			local left = Instance.new("Frame")
			left.Name = "Left"
			left.AutomaticSize = Enum.AutomaticSize.Y
			left.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			left.BackgroundTransparency = 1
			left.BorderColor3 = Color3.fromRGB(0, 0, 0)
			left.BorderSizePixel = 0
			left.Position = UDim2.fromScale(0.512, 0)
			left.Size = UDim2.new(0.5, -10, 0, 0)

			local leftUIListLayout = Instance.new("UIListLayout")
			leftUIListLayout.Name = "LeftUIListLayout"
			leftUIListLayout.Padding = UDim.new(0, 15)
			leftUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
			leftUIListLayout.Parent = left

			left.Parent = elementsScrolling

			local right = Instance.new("Frame")
			right.Name = "Right"
			right.AutomaticSize = Enum.AutomaticSize.Y
			right.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
			right.BackgroundTransparency = 1
			right.BorderColor3 = Color3.fromRGB(0, 0, 0)
			right.BorderSizePixel = 0
			right.LayoutOrder = 1
			right.Position = UDim2.fromScale(0.512, 0)
			right.Size = UDim2.new(0.5, -10, 0, 0)

			local rightUIListLayout = Instance.new("UIListLayout")
			rightUIListLayout.Name = "RightUIListLayout"
			rightUIListLayout.Padding = UDim.new(0, 15)
			rightUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
			rightUIListLayout.Parent = right

			right.Parent = elementsScrolling

			elementsScrolling.Parent = elements1

			function TabFunctions:Section(Settings)
				local SectionFunctions = {}
				local section = Instance.new("Frame")
				section.Name = "Section"
				section.AutomaticSize = Enum.AutomaticSize.Y
				section.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				section.BackgroundTransparency = 0.98
				section.BorderColor3 = Color3.fromRGB(0, 0, 0)
				section.BorderSizePixel = 0
				section.Position = UDim2.fromScale(0, 6.78e-08)
				section.Size = UDim2.fromScale(1, 0)
				section.ClipsDescendants = true
				section.Parent = Settings.Side == "Left" and left or right

				local sectionUICorner = Instance.new("UICorner")
				sectionUICorner.Name = "SectionUICorner"
				sectionUICorner.Parent = section

				local sectionUIStroke = Instance.new("UIStroke")
				sectionUIStroke.Name = "SectionUIStroke"
				sectionUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
				sectionUIStroke.Color = Color3.fromRGB(255, 255, 255)
				sectionUIStroke.Transparency = 0.95
				sectionUIStroke.Parent = section

				local sectionUIListLayout = Instance.new("UIListLayout")
				sectionUIListLayout.Name = "SectionUIListLayout"
				sectionUIListLayout.Padding = UDim.new(0, 10)
				sectionUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
				sectionUIListLayout.Parent = section

				local sectionUIPadding = Instance.new("UIPadding")
				sectionUIPadding.Name = "SectionUIPadding"
				sectionUIPadding.PaddingBottom = UDim.new(0, 20)
				sectionUIPadding.PaddingLeft = UDim.new(0, 20)
				sectionUIPadding.PaddingRight = UDim.new(0, 18)
				sectionUIPadding.PaddingTop = UDim.new(0, 22)
				sectionUIPadding.Parent = section

				function SectionFunctions:Button(Settings, Flag)
					local ButtonFunctions = {Settings = Settings}
					local button = Instance.new("Frame")
					button.Name = "Button"
					button.AutomaticSize = Enum.AutomaticSize.Y
					button.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					button.BackgroundTransparency = 1
					button.BorderColor3 = Color3.fromRGB(0, 0, 0)
					button.BorderSizePixel = 0
					button.Size = UDim2.new(1, 0, 0, 38)
					button.Parent = section

					local buttonInteract = Instance.new("TextButton")
					buttonInteract.Name = "ButtonInteract"
					buttonInteract.FontFace = Font.new(assets.interFont)
					buttonInteract.RichText = true
					buttonInteract.TextColor3 = Color3.fromRGB(255, 255, 255)
					buttonInteract.TextSize = 13
					buttonInteract.TextTransparency = 0.5
					buttonInteract.TextTruncate = Enum.TextTruncate.AtEnd
					buttonInteract.TextXAlignment = Enum.TextXAlignment.Left
					buttonInteract.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					buttonInteract.BackgroundTransparency = 1
					buttonInteract.BorderColor3 = Color3.fromRGB(0, 0, 0)
					buttonInteract.BorderSizePixel = 0
					buttonInteract.Size = UDim2.fromScale(1, 1)
					buttonInteract.Parent = button
					buttonInteract.Text = ButtonFunctions.Settings.Name

					local buttonImage = Instance.new("ImageLabel")
					buttonImage.Name = "ButtonImage"
					buttonImage.Image = assets.buttonImage
					buttonImage.ImageTransparency = 0.5
					buttonImage.AnchorPoint = Vector2.new(1, 0.5)
					buttonImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					buttonImage.BackgroundTransparency = 1
					buttonImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
					buttonImage.BorderSizePixel = 0
					buttonImage.Position = UDim2.fromScale(1, 0.5)
					buttonImage.Size = UDim2.fromOffset(15, 15)
					buttonImage.Parent = button

					local TweenSettings = {
						DefaultTransparency = 0.5,
						HoverTransparency = 0.3,

						EasingStyle = Enum.EasingStyle.Sine
					}

					local function ChangeState(State)
						if State == "Idle" then
							Tween(buttonInteract, TweenInfo.new(0.2, TweenSettings.EasingStyle), {
								TextTransparency = TweenSettings.DefaultTransparency
							}):Play()
							Tween(buttonImage, TweenInfo.new(0.2, TweenSettings.EasingStyle), {
								ImageTransparency = TweenSettings.DefaultTransparency
							}):Play()
						elseif State == "Hover" then
							Tween(buttonInteract, TweenInfo.new(0.2, TweenSettings.EasingStyle), {
								TextTransparency = TweenSettings.HoverTransparency
							}):Play()
							Tween(buttonImage, TweenInfo.new(0.2, TweenSettings.EasingStyle), {
								ImageTransparency = TweenSettings.HoverTransparency
							}):Play()
						end
					end

					local function Callback()
						if ButtonFunctions.Settings.Callback then
							ButtonFunctions.Settings.Callback()
						end
					end

					buttonInteract.MouseEnter:Connect(function()
						ChangeState("Hover")
					end)
					buttonInteract.MouseLeave:Connect(function()
						ChangeState("Idle")
					end)

					buttonInteract.MouseButton1Click:Connect(Callback)
					function ButtonFunctions:UpdateName(Name)
						buttonInteract.Text = Name
					end
					function ButtonFunctions:SetVisibility(State)
						button.Visible = State
					end

					if Flag then
						MacLib.Options[Flag] = ButtonFunctions
					end
					return ButtonFunctions
				end

				function SectionFunctions:Toggle(Settings, Flag)
					local ToggleFunctions = { Settings = Settings, IgnoreConfig = false, Class = "Toggle" }
					local toggle = Instance.new("Frame")
					toggle.Name = "Toggle"
					toggle.AutomaticSize = Enum.AutomaticSize.Y
					toggle.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					toggle.BackgroundTransparency = 1
					toggle.BorderColor3 = Color3.fromRGB(0, 0, 0)
					toggle.BorderSizePixel = 0
					toggle.Size = UDim2.new(1, 0, 0, 38)
					toggle.Parent = section

					local toggleName = Instance.new("TextLabel")
					toggleName.Name = "ToggleName"
					toggleName.FontFace = Font.new(assets.interFont)
					toggleName.Text = ToggleFunctions.Settings.Name
					toggleName.RichText = true
					toggleName.TextColor3 = Color3.fromRGB(255, 255, 255)
					toggleName.TextSize = 13
					toggleName.TextTransparency = 0.5
					toggleName.TextTruncate = Enum.TextTruncate.AtEnd
					toggleName.TextXAlignment = Enum.TextXAlignment.Left
					toggleName.TextYAlignment = Enum.TextYAlignment.Top
					toggleName.AnchorPoint = Vector2.new(0, 0.5)
					toggleName.AutomaticSize = Enum.AutomaticSize.Y
					toggleName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					toggleName.BackgroundTransparency = 1
					toggleName.BorderColor3 = Color3.fromRGB(0, 0, 0)
					toggleName.BorderSizePixel = 0
					toggleName.Position = UDim2.fromScale(0, 0.5)
					toggleName.Size = UDim2.new(1, -50, 0, 0)
					toggleName.Parent = toggle

					local toggle1 = Instance.new("ImageButton")
					toggle1.Name = "Toggle"
					toggle1.Image = assets.toggleBackground
					toggle1.ImageColor3 = Color3.fromRGB(87, 86, 86)
					toggle1.AutoButtonColor = false
					toggle1.AnchorPoint = Vector2.new(1, 0.5)
					toggle1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					toggle1.BackgroundTransparency = 1
					toggle1.BorderColor3 = Color3.fromRGB(0, 0, 0)
					toggle1.BorderSizePixel = 0
					toggle1.Position = UDim2.fromScale(1, 0.5)
					toggle1.Size = UDim2.fromOffset(41, 21)
					toggle1.ImageTransparency = 0.5

					local toggleUIPadding = Instance.new("UIPadding")
					toggleUIPadding.Name = "ToggleUIPadding"
					toggleUIPadding.PaddingBottom = UDim.new(0, 1)
					toggleUIPadding.PaddingLeft = UDim.new(0, -2)
					toggleUIPadding.PaddingRight = UDim.new(0, 3)
					toggleUIPadding.PaddingTop = UDim.new(0, 1)
					toggleUIPadding.Parent = toggle1

					local togglerHead = Instance.new("ImageLabel")
					togglerHead.Name = "TogglerHead"
					togglerHead.Image = assets.togglerHead
					togglerHead.ImageColor3 = Color3.fromRGB(255, 255, 255)
					togglerHead.AnchorPoint = Vector2.new(1, 0.5)
					togglerHead.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					togglerHead.BackgroundTransparency = 1
					togglerHead.BorderColor3 = Color3.fromRGB(0, 0, 0)
					togglerHead.BorderSizePixel = 0
					togglerHead.Position = UDim2.fromScale(0.5, 0.5)
					togglerHead.Size = UDim2.fromOffset(15, 15)
					togglerHead.ZIndex = 2
					togglerHead.Parent = toggle1
					togglerHead.ImageTransparency = 0.8

					toggle1.Parent = toggle

					local toggle1Transparency = {Enabled = 0, Disabled = 0.5}
					local togglerHeadTransparency = {Enabled = 0, Disabled = 0.85}

					local TweenSettings = {
						Info = TweenInfo.new(0.15, Enum.EasingStyle.Quad),

						EnabledPosition = UDim2.new(1, 0, 0.5, 0),
						DisabledPosition = UDim2.new(0.5, 0, 0.5, 0),
					}

					local togglebool = ToggleFunctions.Settings.Default

					local function NewState(State, callback)
						local transparencyValues = State and {toggle1Transparency.Enabled, togglerHeadTransparency.Enabled}
							or {toggle1Transparency.Disabled, togglerHeadTransparency.Disabled}
						local position = State and TweenSettings.EnabledPosition or TweenSettings.DisabledPosition

						Tween(toggle1, TweenSettings.Info, {
							ImageTransparency = transparencyValues[1]
						}):Play()

						Tween(togglerHead, TweenSettings.Info, {
							ImageTransparency = transparencyValues[2]
						}):Play()

						Tween(togglerHead, TweenSettings.Info, {
							Position = position
						}):Play()

						ToggleFunctions.State = State
						if callback then
							callback(togglebool)
						end
					end

					NewState(togglebool)

					local function Toggle()
						togglebool = not togglebool
						NewState(togglebool, ToggleFunctions.Settings.Callback)
					end

					toggle1.MouseButton1Click:Connect(Toggle)

					function ToggleFunctions:Toggle()
						Toggle()
					end
					function ToggleFunctions:UpdateState(State)
						togglebool = State
						NewState(togglebool, ToggleFunctions.Settings.Callback)
					end
					function ToggleFunctions:GetState()
						return togglebool
					end
					function ToggleFunctions:UpdateName(Name)
						toggleName.Text = Name
					end
					function ToggleFunctions:SetVisibility(State)
						toggle.Visible = State
					end

					if Flag then
						MacLib.Options[Flag] = ToggleFunctions
					end
					return ToggleFunctions
				end

				function SectionFunctions:Slider(Settings, Flag)
					local SliderFunctions = { Settings = Settings, IgnoreConfig = false, Class = "Slider" }
					local slider = Instance.new("Frame")
					slider.Name = "Slider"
					slider.AutomaticSize = Enum.AutomaticSize.Y
					slider.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					slider.BackgroundTransparency = 1
					slider.BorderColor3 = Color3.fromRGB(0, 0, 0)
					slider.BorderSizePixel = 0
					slider.Size = UDim2.new(1, 0, 0, 38)
					slider.Parent = section

					local sliderName = Instance.new("TextLabel")
					sliderName.Name = "SliderName"
					sliderName.FontFace = Font.new(assets.interFont)
					sliderName.Text = SliderFunctions.Settings.Name
					sliderName.RichText = true
					sliderName.TextColor3 = Color3.fromRGB(255, 255, 255)
					sliderName.TextSize = 13
					sliderName.TextTransparency = 0.5
					sliderName.TextTruncate = Enum.TextTruncate.AtEnd
					sliderName.TextXAlignment = Enum.TextXAlignment.Left
					sliderName.TextYAlignment = Enum.TextYAlignment.Top
					sliderName.AnchorPoint = Vector2.new(0, 0.5)
					sliderName.AutomaticSize = Enum.AutomaticSize.XY
					sliderName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					sliderName.BackgroundTransparency = 1
					sliderName.BorderColor3 = Color3.fromRGB(0, 0, 0)
					sliderName.BorderSizePixel = 0
					sliderName.Position = UDim2.fromScale(1.3e-07, 0.5)
					sliderName.Parent = slider

					local sliderElements = Instance.new("Frame")
					sliderElements.Name = "SliderElements"
					sliderElements.AnchorPoint = Vector2.new(1, 0)
					sliderElements.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					sliderElements.BackgroundTransparency = 1
					sliderElements.BorderColor3 = Color3.fromRGB(0, 0, 0)
					sliderElements.BorderSizePixel = 0
					sliderElements.Position = UDim2.fromScale(1, 0)
					sliderElements.Size = UDim2.fromScale(1, 1)

					local sliderValue = Instance.new("TextBox")
					sliderValue.Name = "SliderValue"
					sliderValue.FontFace = Font.new(assets.interFont)
					sliderValue.TextColor3 = Color3.fromRGB(255, 255, 255)
					sliderValue.TextSize = 12
					sliderValue.TextTransparency = 0.1
					--sliderValue.TextTruncate = Enum.TextTruncate.AtEnd
					sliderValue.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					sliderValue.BackgroundTransparency = 0.95
					sliderValue.BorderColor3 = Color3.fromRGB(0, 0, 0)
					sliderValue.BorderSizePixel = 0
					sliderValue.LayoutOrder = 1
					sliderValue.Position = UDim2.fromScale(-0.0789, 0.171)
					sliderValue.Size = UDim2.fromOffset(41, 21)
					sliderValue.ClipsDescendants = true

					local sliderValueUICorner = Instance.new("UICorner")
					sliderValueUICorner.Name = "SliderValueUICorner"
					sliderValueUICorner.CornerRadius = UDim.new(0, 4)
					sliderValueUICorner.Parent = sliderValue

					local sliderValueUIStroke = Instance.new("UIStroke")
					sliderValueUIStroke.Name = "SliderValueUIStroke"
					sliderValueUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					sliderValueUIStroke.Color = Color3.fromRGB(255, 255, 255)
					sliderValueUIStroke.Transparency = 0.9
					sliderValueUIStroke.Parent = sliderValue

					local sliderValueUIPadding = Instance.new("UIPadding")
					sliderValueUIPadding.Name = "SliderValueUIPadding"
					sliderValueUIPadding.PaddingLeft = UDim.new(0, 2)
					sliderValueUIPadding.PaddingRight = UDim.new(0, 2)
					sliderValueUIPadding.Parent = sliderValue

					sliderValue.Parent = sliderElements

					local sliderElementsUIListLayout = Instance.new("UIListLayout")
					sliderElementsUIListLayout.Name = "SliderElementsUIListLayout"
					sliderElementsUIListLayout.Padding = UDim.new(0, 20)
					sliderElementsUIListLayout.FillDirection = Enum.FillDirection.Horizontal
					sliderElementsUIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
					sliderElementsUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
					sliderElementsUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
					sliderElementsUIListLayout.Parent = sliderElements

					local sliderBar = Instance.new("ImageLabel")
					sliderBar.Name = "SliderBar"
					sliderBar.Image = assets.sliderbar
					sliderBar.ImageColor3 = Color3.fromRGB(87, 86, 86)
					sliderBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					sliderBar.BackgroundTransparency = 1
					sliderBar.BorderColor3 = Color3.fromRGB(0, 0, 0)
					sliderBar.BorderSizePixel = 0
					sliderBar.Position = UDim2.fromScale(0.219, 0.457)
					sliderBar.Size = UDim2.fromOffset(123, 3)

					local sliderHead = Instance.new("ImageButton")
					sliderHead.Name = "SliderHead"
					sliderHead.Image = assets.sliderhead
					sliderHead.AnchorPoint = Vector2.new(0.5, 0.5)
					sliderHead.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					sliderHead.BackgroundTransparency = 1
					sliderHead.BorderColor3 = Color3.fromRGB(0, 0, 0)
					sliderHead.BorderSizePixel = 0
					sliderHead.Position = UDim2.fromScale(1, 0.5)
					sliderHead.Size = UDim2.fromOffset(12, 12)
					sliderHead.Parent = sliderBar

					sliderBar.Parent = sliderElements

					local sliderElementsUIPadding = Instance.new("UIPadding")
					sliderElementsUIPadding.Name = "SliderElementsUIPadding"
					sliderElementsUIPadding.PaddingTop = UDim.new(0, 3)
					sliderElementsUIPadding.Parent = sliderElements

					sliderElements.Parent = slider

					local dragging = false

					local DisplayMethods = {
						Hundredths = function(sliderValue) -- Deprecated use Settings.Precision
							return string.format("%.2f", sliderValue)
						end,
						Tenths = function(sliderValue) -- Deprecated use Settings.Precision
							return string.format("%.1f", sliderValue)
						end,
						Round = function(sliderValue, precision)
							if precision then
								return string.format("%." .. precision .. "f", sliderValue)
							else
								return tostring(math.round(sliderValue))
							end
						end,
						Degrees = function(sliderValue, precision)
							local formattedValue = precision and string.format("%." .. precision .. "f", sliderValue) or tostring(sliderValue)
							return formattedValue .. "°"
						end,
						Percent = function(sliderValue, precision)
							local percentage = (sliderValue - SliderFunctions.Settings.Minimum) / (SliderFunctions.Settings.Maximum - SliderFunctions.Settings.Minimum) * 100
							return precision and string.format("%." .. precision .. "f", percentage) .. "%" or tostring(math.round(percentage)) .. "%"
						end,
						Value = function(sliderValue, precision)
							return precision and string.format("%." .. precision .. "f", sliderValue) or tostring(sliderValue)
						end
					}

					local ValueDisplayMethod = DisplayMethods[SliderFunctions.Settings.DisplayMethod] or DisplayMethods.Value
					local finalValue

					local function SetValue(val, ignorecallback)
						local posXScale

						if typeof(val) == "Instance" then
							local input = val
							posXScale = math.clamp((input.Position.X - sliderBar.AbsolutePosition.X) / sliderBar.AbsoluteSize.X, 0, 1)
						else
							local value = val
							posXScale = (value - SliderFunctions.Settings.Minimum) / (SliderFunctions.Settings.Maximum - Settings.Minimum)
						end

						local pos = UDim2.new(posXScale, 0, 0.5, 0)
						sliderHead.Position = pos

						finalValue = posXScale * (SliderFunctions.Settings.Maximum - SliderFunctions.Settings.Minimum) + Settings.Minimum

						sliderValue.Text = (Settings.Prefix or "") .. ValueDisplayMethod(finalValue, SliderFunctions.Settings.Precision) .. (Settings.Suffix or "")

						if not ignorecallback then
							task.spawn(function()
								if SliderFunctions.Settings.Callback then
									SliderFunctions.Settings.Callback(finalValue)
								end
							end)
						end

						SliderFunctions.Value = finalValue
					end

					SetValue(SliderFunctions.Settings.Default, true)

					sliderHead.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							dragging = true
							SetValue(input)
						end
					end)

					sliderHead.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							dragging = false
							if SliderFunctions.Settings.onInputComplete then
								SliderFunctions.Settings.onInputComplete(finalValue)
							end
						end
					end)

					sliderValue.FocusLost:Connect(function(enterPressed)
						local inputText = sliderValue.Text
						local value, isPercent = inputText:match("^(%-?%d+%.?%d*)(%%?)$")

						if value then
							value = tonumber(value)
							isPercent = isPercent == "%"

							if isPercent then
								value = SliderFunctions.Settings.Minimum + (value / 100) * (SliderFunctions.Settings.Maximum - SliderFunctions.Settings.Minimum)
							end

							local newValue = math.clamp(value, SliderFunctions.Settings.Minimum, SliderFunctions.Settings.Maximum)
							SetValue(newValue)
						else
							sliderValue.Text = ValueDisplayMethod(sliderValue)
						end

						if SliderFunctions.Settings.onInputComplete then
							SliderFunctions.Settings.onInputComplete(finalValue)
						end
					end)

					UserInputService.InputChanged:Connect(function(input)
						if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
							SetValue(input)
						end
					end)

					local function updateSliderBarSize()
						local padding = sliderElementsUIListLayout.Padding.Offset
						local sliderValueWidth = sliderValue.AbsoluteSize.X
						local sliderNameWidth = sliderName.AbsoluteSize.X
						local totalWidth = sliderElements.AbsoluteSize.X

						local newBarWidth = (totalWidth - (padding + sliderValueWidth + sliderNameWidth + 20)) / baseUIScale.Scale
						sliderBar.Size = UDim2.new(sliderBar.Size.X.Scale, newBarWidth, sliderBar.Size.Y.Scale, sliderBar.Size.Y.Offset)
					end

					updateSliderBarSize()

					sliderName:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateSliderBarSize)
					section:GetPropertyChangedSignal("AbsoluteSize"):Connect(updateSliderBarSize)

					function SliderFunctions:UpdateName(Name)
						sliderName = Name
					end
					function SliderFunctions:SetVisibility(State)
						slider.Visible = State
					end
					function SliderFunctions:UpdateValue(Value)
						SetValue(tonumber(Value), true)
					end
					function SliderFunctions:GetValue()
						return finalValue
					end

					if Flag then
						MacLib.Options[Flag] = SliderFunctions
					end
					return SliderFunctions
				end

				function SectionFunctions:Input(Settings, Flag)
					local InputFunctions = { Settings = Settings, IgnoreConfig = false, Class = "Input" }
					local input = Instance.new("Frame")
					input.Name = "Input"
					input.AutomaticSize = Enum.AutomaticSize.Y
					input.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					input.BackgroundTransparency = 1
					input.BorderColor3 = Color3.fromRGB(0, 0, 0)
					input.BorderSizePixel = 0
					input.Size = UDim2.new(1, 0, 0, 38)
					input.Parent = section

					local inputName = Instance.new("TextLabel")
					inputName.Name = "InputName"
					inputName.FontFace = Font.new(assets.interFont)
					inputName.Text = InputFunctions.Settings.Name
					inputName.RichText = true
					inputName.TextColor3 = Color3.fromRGB(255, 255, 255)
					inputName.TextSize = 13
					inputName.TextTransparency = 0.5
					inputName.TextTruncate = Enum.TextTruncate.AtEnd
					inputName.TextXAlignment = Enum.TextXAlignment.Left
					inputName.TextYAlignment = Enum.TextYAlignment.Top
					inputName.AnchorPoint = Vector2.new(0, 0.5)
					inputName.AutomaticSize = Enum.AutomaticSize.XY
					inputName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputName.BackgroundTransparency = 1
					inputName.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputName.BorderSizePixel = 0
					inputName.Position = UDim2.fromScale(0, 0.5)
					inputName.Parent = input

					local inputBox = Instance.new("TextBox")
					inputBox.Name = "InputBox"
					inputBox.FontFace = Font.new(assets.interFont)
					inputBox.Text = "Hello world!"
					inputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
					inputBox.TextSize = 12
					inputBox.TextTransparency = 0.1
					inputBox.AnchorPoint = Vector2.new(1, 0.5)
					inputBox.AutomaticSize = Enum.AutomaticSize.X
					inputBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputBox.BackgroundTransparency = 0.95
					inputBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputBox.BorderSizePixel = 0
					inputBox.ClipsDescendants = true
					inputBox.LayoutOrder = 1
					inputBox.Position = UDim2.fromScale(1, 0.5)
					inputBox.Size = UDim2.fromOffset(21, 21)
					inputBox.TextXAlignment = Enum.TextXAlignment.Right

					local inputBoxUICorner = Instance.new("UICorner")
					inputBoxUICorner.Name = "InputBoxUICorner"
					inputBoxUICorner.CornerRadius = UDim.new(0, 4)
					inputBoxUICorner.Parent = inputBox

					local inputBoxUIStroke = Instance.new("UIStroke")
					inputBoxUIStroke.Name = "InputBoxUIStroke"
					inputBoxUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					inputBoxUIStroke.Color = Color3.fromRGB(255, 255, 255)
					inputBoxUIStroke.Transparency = 0.9
					inputBoxUIStroke.Parent = inputBox

					local inputBoxUIPadding = Instance.new("UIPadding")
					inputBoxUIPadding.Name = "InputBoxUIPadding"
					inputBoxUIPadding.PaddingLeft = UDim.new(0, 5)
					inputBoxUIPadding.PaddingRight = UDim.new(0, 5)
					inputBoxUIPadding.Parent = inputBox

					local inputBoxUISizeConstraint = Instance.new("UISizeConstraint")
					inputBoxUISizeConstraint.Name = "InputBoxUISizeConstraint"
					inputBoxUISizeConstraint.Parent = inputBox

					inputBox.Parent = input

					local Input = input
					local InputBox = inputBox
					local InputName = inputName
					local Constraint = inputBoxUISizeConstraint

					local function applyCharacterLimit(value)
						if InputFunctions.Settings.CharacterLimit then
							return value:sub(1, InputFunctions.Settings.CharacterLimit)
						end
						return value
					end

					local CharacterSubs = {
						All = function(value)
							return applyCharacterLimit(value)
						end,
						Numeric = function(value)
							local result = value:match("^%-?%d*$") and value or value:gsub("[^%d-]", ""):gsub("(%-)", function(match, pos)
								return pos == 1 and match or ""
							end)
							return applyCharacterLimit(result)
						end,
						Alphabetic = function(value)
							return applyCharacterLimit(value:gsub("[^a-zA-Z ]", ""))
						end,
						AlphaNumeric = function(value)
							return applyCharacterLimit(value:gsub("[^a-zA-Z0-9]", ""))
						end,
					}

					local AcceptedCharacters

					if type(InputFunctions.Settings.AcceptedCharacters) == "function" then
						AcceptedCharacters = InputFunctions.Settings.AcceptedCharacters
					else
						AcceptedCharacters = CharacterSubs[InputFunctions.Settings.AcceptedCharacters] or CharacterSubs.All
					end

					InputBox.AutomaticSize = Enum.AutomaticSize.X

					local function checkSize()
						local nameWidth = InputName.AbsoluteSize.X
						local totalWidth = Input.AbsoluteSize.X

						local maxWidth = (totalWidth - nameWidth - 20) / baseUIScale.Scale
						Constraint.MaxSize = Vector2.new(maxWidth, 9e9)
					end

					checkSize()
					InputName:GetPropertyChangedSignal("AbsoluteSize"):Connect(checkSize)

					InputBox.FocusLost:Connect(function()
						local inputText = InputBox.Text
						local filteredText = AcceptedCharacters(inputText)
						InputBox.Text = filteredText
						task.spawn(function()
							if InputFunctions.Settings.Callback then
								InputFunctions.Settings.Callback(filteredText)
							end
						end)
					end)
					InputBox.Text = InputFunctions.Settings.Default or ""
					InputBox.PlaceholderText = InputFunctions.Settings.Placeholder or ""

					InputBox:GetPropertyChangedSignal("Text"):Connect(function()
						InputBox.Text = AcceptedCharacters(InputBox.Text)
						if InputFunctions.Settings.onChanged then
							InputFunctions.Settings.onChanged(InputBox.Text)
						end
						InputFunctions.Text = InputBox.Text
					end)

					function InputFunctions:UpdateName(Name)
						inputName.Text = Name
					end
					function InputFunctions:SetVisibility(State)
						input.Visible = State
					end
					function InputFunctions:GetInput()
						return InputBox.Text
					end
					function InputFunctions:UpdatePlaceholder(Placeholder)
						inputBox.PlaceholderText = Placeholder
					end
					                    function InputFunctions:UpdateText(Text, ignoreCallback)
                        local filteredText = AcceptedCharacters(Text)
                        InputBox.Text = filteredText
                        InputFunctions.Text = filteredText
                        if ignoreCallback then return end
                        task.spawn(function()
                            if InputFunctions.Settings.Callback then
                                InputFunctions.Settings.Callback(filteredText)
                            end
                        end)
                    end

					if Flag then
						MacLib.Options[Flag] = InputFunctions
					end
					return InputFunctions
				end

				function SectionFunctions:Keybind(Settings, Flag)
					local KeybindFunctions = { Settings = Settings, IgnoreConfig = false, Class = "Keybind" }
					local keybind = Instance.new("Frame")
					keybind.Name = "Keybind"
					keybind.AutomaticSize = Enum.AutomaticSize.Y
					keybind.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					keybind.BackgroundTransparency = 1
					keybind.BorderColor3 = Color3.fromRGB(0, 0, 0)
					keybind.BorderSizePixel = 0
					keybind.Size = UDim2.new(1, 0, 0, 38)
					keybind.Parent = section

					local keybindName = Instance.new("TextLabel")
					keybindName.Name = "KeybindName"
					keybindName.FontFace = Font.new(assets.interFont)
					keybindName.Text = KeybindFunctions.Settings.Name
					keybindName.RichText = true
					keybindName.TextColor3 = Color3.fromRGB(255, 255, 255)
					keybindName.TextSize = 13
					keybindName.TextTransparency = 0.5
					keybindName.TextTruncate = Enum.TextTruncate.AtEnd
					keybindName.TextXAlignment = Enum.TextXAlignment.Left
					keybindName.TextYAlignment = Enum.TextYAlignment.Top
					keybindName.AnchorPoint = Vector2.new(0, 0.5)
					keybindName.AutomaticSize = Enum.AutomaticSize.XY
					keybindName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					keybindName.BackgroundTransparency = 1
					keybindName.BorderColor3 = Color3.fromRGB(0, 0, 0)
					keybindName.BorderSizePixel = 0
					keybindName.Position = UDim2.fromScale(0, 0.5)
					keybindName.Parent = keybind

					local binderBox = Instance.new("TextBox")
					binderBox.Name = "BinderBox"
					binderBox.CursorPosition = -1
					binderBox.FontFace = Font.new(assets.interFont)
					binderBox.PlaceholderText = "..."
					binderBox.Text = ""
					binderBox.TextColor3 = Color3.fromRGB(255, 255, 255)
					binderBox.TextSize = 12
					binderBox.TextTransparency = 0.1
					binderBox.AnchorPoint = Vector2.new(1, 0.5)
					binderBox.AutomaticSize = Enum.AutomaticSize.X
					binderBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					binderBox.BackgroundTransparency = 0.95
					binderBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
					binderBox.BorderSizePixel = 0
					binderBox.ClipsDescendants = true
					binderBox.LayoutOrder = 1
					binderBox.Position = UDim2.fromScale(1, 0.5)
					binderBox.Size = UDim2.fromOffset(21, 21)

					local binderBoxUICorner = Instance.new("UICorner")
					binderBoxUICorner.Name = "BinderBoxUICorner"
					binderBoxUICorner.CornerRadius = UDim.new(0, 4)
					binderBoxUICorner.Parent = binderBox

					local binderBoxUIStroke = Instance.new("UIStroke")
					binderBoxUIStroke.Name = "BinderBoxUIStroke"
					binderBoxUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					binderBoxUIStroke.Color = Color3.fromRGB(255, 255, 255)
					binderBoxUIStroke.Transparency = 0.9
					binderBoxUIStroke.Parent = binderBox

					local binderBoxUIPadding = Instance.new("UIPadding")
					binderBoxUIPadding.Name = "BinderBoxUIPadding"
					binderBoxUIPadding.PaddingLeft = UDim.new(0, 5)
					binderBoxUIPadding.PaddingRight = UDim.new(0, 5)
					binderBoxUIPadding.Parent = binderBox

					local binderBoxUISizeConstraint = Instance.new("UISizeConstraint")
					binderBoxUISizeConstraint.Name = "BinderBoxUISizeConstraint"
					binderBoxUISizeConstraint.Parent = binderBox

					binderBox.Parent = keybind

					local focused
					local isBinding = false
					local reset = false
					local binded = KeybindFunctions.Settings.Default

					local function resetFocusState()
						focused = false
						isBinding = false
						binderBox:ReleaseFocus()
					end

					if binded then
						binderBox.Text = binded.Name
					end

					binderBox.Focused:Connect(function()
						focused = true
					end)

					binderBox.FocusLost:Connect(function()
						focused = false
					end)

					UserInputService.InputBegan:Connect(function(inp)
						if focused and not isBinding then
							isBinding = true

							local Event
							Event = UserInputService.InputBegan:Connect(function(input)
								if KeybindFunctions.Settings.Blacklist and (table.find(KeybindFunctions.KeybindFunctions.Settings.Blacklist, input.KeyCode) or table.find(KeybindFunctions.Settings.Blacklist, input.UserInputType)) then
									binderBox:ReleaseFocus()
									resetFocusState()
									Event:Disconnect()
									return
								end

								if input.UserInputType == Enum.UserInputType.Keyboard then
									binded = input.KeyCode
									binderBox.Text = input.KeyCode.Name
								elseif input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.MouseButton2 then
									binded = input.UserInputType
									binderBox.Text = input.UserInputType.Name
								end

								if KeybindFunctions.Settings.onBinded then
									KeybindFunctions.Settings.onBinded(binded)
								end
								reset = true
								resetFocusState()
								Event:Disconnect()
							end)
						else
							if not reset and (inp.KeyCode == binded or inp.UserInputType == binded) then
								if KeybindFunctions.Settings.Callback then
									KeybindFunctions.Settings.Callback(binded)
								end
								if KeybindFunctions.Settings.onBindHeld then
									KeybindFunctions.Settings.onBindHeld(true, binded)
								end
							else
								reset = false
							end
						end
					end)

					UserInputService.InputEnded:Connect(function(inp)
						if not focused and not isBinding then
							if inp.KeyCode == binded or inp.UserInputType == binded then
								if Settings.onBindHeld then
									Settings.onBindHeld(false, binded)
								end
							end
						end
					end)

					function KeybindFunctions:Bind(Key)
						binded = Key
						binderBox.Text = Key.Name
					end

					function KeybindFunctions:Unbind()
						binded = nil
						binderBox.Text = ""
					end

					function KeybindFunctions:GetBind()
						return binded
					end

					function KeybindFunctions:UpdateName(Name)
						keybindName = Name
					end

					function KeybindFunctions:SetVisibility(State)
						keybind.Visible = State
					end

					if Flag then
						MacLib.Options[Flag] = KeybindFunctions
					end

					return KeybindFunctions
				end

				function SectionFunctions:Dropdown(Settings, Flag)
					local DropdownFunctions = { Settings = Settings, IgnoreConfig = false, Class = "Dropdown" }
					local Selected = {}
					local OptionObjs = {}

					local dropdown = Instance.new("Frame")
					dropdown.Name = "Dropdown"
					dropdown.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					dropdown.BackgroundTransparency = 0.985
					dropdown.BorderColor3 = Color3.fromRGB(0, 0, 0)
					dropdown.BorderSizePixel = 0
					dropdown.Size = UDim2.new(1, 0, 0, 38)
					dropdown.Parent = section
					dropdown.ClipsDescendants = true

					local dropdownUIPadding = Instance.new("UIPadding")
					dropdownUIPadding.Name = "DropdownUIPadding"
					dropdownUIPadding.PaddingLeft = UDim.new(0, 15)
					dropdownUIPadding.PaddingRight = UDim.new(0, 15)
					dropdownUIPadding.Parent = dropdown

					local interact = Instance.new("TextButton")
					interact.Name = "Interact"
					interact.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
					interact.Text = ""
					interact.TextColor3 = Color3.fromRGB(0, 0, 0)
					interact.TextSize = 14
					interact.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					interact.BackgroundTransparency = 1
					interact.BorderColor3 = Color3.fromRGB(0, 0, 0)
					interact.BorderSizePixel = 0
					interact.Size = UDim2.new(1, 0, 0, 38)
					interact.Parent = dropdown

					local dropdownName = Instance.new("TextLabel")
					dropdownName.Name = "DropdownName"
					dropdownName.FontFace = Font.new(assets.interFont)
					dropdownName.Text = Settings.Default and (DropdownFunctions.Settings.Name .. " • " .. table.concat(Selected, ", ")) or (DropdownFunctions.Settings.Name .. "...")
					dropdownName.RichText = true
					dropdownName.TextColor3 = Color3.fromRGB(255, 255, 255)
					dropdownName.TextSize = 13
					dropdownName.TextTransparency = 0.5
					dropdownName.TextTruncate = Enum.TextTruncate.SplitWord
					dropdownName.TextXAlignment = Enum.TextXAlignment.Left
					dropdownName.AutomaticSize = Enum.AutomaticSize.Y
					dropdownName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					dropdownName.BackgroundTransparency = 1
					dropdownName.BorderColor3 = Color3.fromRGB(0, 0, 0)
					dropdownName.BorderSizePixel = 0
					dropdownName.Size = UDim2.new(1, -20, 0, 38)
					dropdownName.Parent = dropdown

					local dropdownUIStroke = Instance.new("UIStroke")
					dropdownUIStroke.Name = "DropdownUIStroke"
					dropdownUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					dropdownUIStroke.Color = Color3.fromRGB(255, 255, 255)
					dropdownUIStroke.Transparency = 0.95
					dropdownUIStroke.Parent = dropdown

					local dropdownUICorner = Instance.new("UICorner")
					dropdownUICorner.Name = "DropdownUICorner"
					dropdownUICorner.CornerRadius = UDim.new(0, 6)
					dropdownUICorner.Parent = dropdown

					local dropdownImage = Instance.new("ImageLabel")
					dropdownImage.Name = "DropdownImage"
					dropdownImage.Image = assets.dropdown
					dropdownImage.ImageTransparency = 0.5
					dropdownImage.AnchorPoint = Vector2.new(1, 0)
					dropdownImage.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					dropdownImage.BackgroundTransparency = 1
					dropdownImage.BorderColor3 = Color3.fromRGB(0, 0, 0)
					dropdownImage.BorderSizePixel = 0
					dropdownImage.Position = UDim2.new(1, 0, 0, 12)
					dropdownImage.Size = UDim2.fromOffset(14, 14)
					dropdownImage.Parent = dropdown

					local dropdownFrame = Instance.new("Frame")
					dropdownFrame.Name = "DropdownFrame"
					dropdownFrame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					dropdownFrame.BackgroundTransparency = 1
					dropdownFrame.BorderColor3 = Color3.fromRGB(0, 0, 0)
					dropdownFrame.BorderSizePixel = 0
					dropdownFrame.ClipsDescendants = true
					dropdownFrame.Size = UDim2.fromScale(1, 1)
					dropdownFrame.Visible = false
					dropdownFrame.AutomaticSize = Enum.AutomaticSize.Y

					local dropdownFrameUIPadding = Instance.new("UIPadding")
					dropdownFrameUIPadding.Name = "DropdownFrameUIPadding"
					dropdownFrameUIPadding.PaddingTop = UDim.new(0, 38)
					dropdownFrameUIPadding.PaddingBottom = UDim.new(0, 10)
					dropdownFrameUIPadding.Parent = dropdownFrame

					local dropdownFrameUIListLayout = Instance.new("UIListLayout")
					dropdownFrameUIListLayout.Name = "DropdownFrameUIListLayout"
					dropdownFrameUIListLayout.Padding = UDim.new(0, 5)
					dropdownFrameUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
					dropdownFrameUIListLayout.Parent = dropdownFrame

					local search = Instance.new("Frame")
					search.Name = "Search"
					search.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					search.BackgroundTransparency = 0.95
					search.BorderColor3 = Color3.fromRGB(0, 0, 0)
					search.BorderSizePixel = 0
					search.LayoutOrder = -1
					search.Size = UDim2.new(1, 0, 0, 30)
					search.Parent = dropdownFrame
					search.Visible = DropdownFunctions.Settings.Search

					local sectionUICorner = Instance.new("UICorner")
					sectionUICorner.Name = "SectionUICorner"
					sectionUICorner.Parent = search

					local searchIcon = Instance.new("ImageLabel")
					searchIcon.Name = "SearchIcon"
					searchIcon.Image = assets.searchIcon
					searchIcon.ImageColor3 = Color3.fromRGB(180, 180, 180)
					searchIcon.AnchorPoint = Vector2.new(0, 0.5)
					searchIcon.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					searchIcon.BackgroundTransparency = 1
					searchIcon.BorderColor3 = Color3.fromRGB(0, 0, 0)
					searchIcon.BorderSizePixel = 0
					searchIcon.Position = UDim2.fromScale(0, 0.5)
					searchIcon.Size = UDim2.fromOffset(12, 12)
					searchIcon.Parent = search

					local uIPadding = Instance.new("UIPadding")
					uIPadding.Name = "UIPadding"
					uIPadding.PaddingLeft = UDim.new(0, 15)
					uIPadding.Parent = search

					local searchBox = Instance.new("TextBox")
					searchBox.Name = "SearchBox"
					searchBox.CursorPosition = -1
					searchBox.FontFace = Font.new(
						assets.interFont,
						Enum.FontWeight.Medium,
						Enum.FontStyle.Normal
					)
					searchBox.PlaceholderColor3 = Color3.fromRGB(150, 150, 150)
					searchBox.PlaceholderText = "Search..."
					searchBox.Text = ""
					searchBox.TextColor3 = Color3.fromRGB(200, 200, 200)
					searchBox.TextSize = 14
					searchBox.TextXAlignment = Enum.TextXAlignment.Left
					searchBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					searchBox.BackgroundTransparency = 1
					searchBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
					searchBox.BorderSizePixel = 0
					searchBox.Size = UDim2.fromScale(1, 1)

					local function CalculateDropdownSize()
						local totalHeight = 0
						local visibleChildrenCount = 0
						local padding = dropdownFrameUIPadding.PaddingTop.Offset + dropdownFrameUIPadding.PaddingBottom.Offset

						for _, v in pairs(dropdownFrame:GetChildren()) do
							if not v:IsA("UIComponent") and v.Visible then
								totalHeight += v.AbsoluteSize.Y
								visibleChildrenCount += 1
							end
						end

						local spacing = dropdownFrameUIListLayout.Padding.Offset * (visibleChildrenCount - 1)

						return totalHeight + spacing + padding
					end

					local function findOption()
						local searchTerm = searchBox.Text:lower()

						for _, v in pairs(OptionObjs) do
							local optionText = v.NameLabel.Text:lower()
							local isVisible = string.find(optionText, searchTerm) ~= nil

							if v.Button.Visible ~= isVisible then
								v.Button.Visible = isVisible
							end
						end

						dropdown.Size = UDim2.new(1, 0, 0, CalculateDropdownSize())
					end

					searchBox:GetPropertyChangedSignal("Text"):Connect(findOption)

					local uIPadding1 = Instance.new("UIPadding")
					uIPadding1.Name = "UIPadding"
					uIPadding1.PaddingLeft = UDim.new(0, 23)
					uIPadding1.Parent = searchBox

					searchBox.Parent = search

					local tweensettings = {
						duration = 0.2,
						easingStyle = Enum.EasingStyle.Quint,
						transparencyIn = 0.2,
						transparencyOut = 0.5,
						checkSizeIncrease = 12,
						checkSizeDecrease = -13,
						waitTime = 1
					}

					local function Toggle(optionName, State)
						local option = OptionObjs[optionName]

						if not option then return end

						local checkmark = option.Checkmark
						local optionNameLabel = option.NameLabel

						if State then
							if DropdownFunctions.Settings.Multi then
								if not table.find(Selected, optionName) then
									table.insert(Selected, optionName)
									DropdownFunctions.Value = Selected
								end
							else
								for name, opt in pairs(OptionObjs) do
									if name ~= optionName then
										Tween(opt.Checkmark, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle), {
											Size = UDim2.new(opt.Checkmark.Size.X.Scale, tweensettings.checkSizeDecrease, opt.Checkmark.Size.Y.Scale, opt.Checkmark.Size.Y.Offset)
										}):Play()
										Tween(opt.NameLabel, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle), {
											TextTransparency = tweensettings.transparencyOut
										}):Play()
										opt.Checkmark.TextTransparency = 1
									end
								end
								Selected = {optionName}
								DropdownFunctions.Value = Selected[1]
							end
							Tween(checkmark, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle), {
								Size = UDim2.new(checkmark.Size.X.Scale, tweensettings.checkSizeIncrease, checkmark.Size.Y.Scale, checkmark.Size.Y.Offset)
							}):Play()
							Tween(optionNameLabel, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle), {
								TextTransparency = tweensettings.transparencyIn
							}):Play()
							checkmark.TextTransparency = 0
						else
							if DropdownFunctions.Settings.Multi then
								local idx = table.find(Selected, optionName)
								if idx then
									table.remove(Selected, idx)
								end
							else
								Selected = {}
							end
							Tween(checkmark, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle), {
								Size = UDim2.new(checkmark.Size.X.Scale, tweensettings.checkSizeDecrease, checkmark.Size.Y.Scale, checkmark.Size.Y.Offset)
							}):Play()
							Tween(optionNameLabel, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle), {
								TextTransparency = tweensettings.transparencyOut
							}):Play()
							checkmark.TextTransparency = 1
						end

						if Settings.Required and #Selected == 0 and not State then
							return
						end

						if #Selected > 0 then
							dropdownName.Text = DropdownFunctions.Settings.Name .. " • " .. table.concat(Selected, ", ")
						else
							dropdownName.Text = DropdownFunctions.Settings.Name .. "..."
						end
					end

					local dropped = false
					local db = false

					local function ToggleDropdown()
						if db then return end
						db = true
						local defaultDropdownSize = 38
						local isDropdownOpen = not dropped
						local targetSize = isDropdownOpen and UDim2.new(1, 0, 0, CalculateDropdownSize()) or UDim2.new(1, 0, 0, defaultDropdownSize)

						local dropTween = Tween(dropdown, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
							Size = targetSize
						})
						local iconTween = Tween(dropdownImage, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
							Rotation = isDropdownOpen and -90 or 0
						})

						dropTween:Play()
						iconTween:Play()

						if isDropdownOpen then
							dropdownFrame.Visible = true
							dropTween.Completed:Connect(function()
								db = false
							end)
						else
							dropTween.Completed:Connect(function()
								dropdownFrame.Visible = false
								db = false
							end)
						end

						dropped = isDropdownOpen
					end

					interact.MouseButton1Click:Connect(ToggleDropdown)

					local function addOption(i, v)
						local option = Instance.new("TextButton")
						option.Name = "Option"
						option.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
						option.Text = ""
						option.TextColor3 = Color3.fromRGB(0, 0, 0)
						option.TextSize = 14
						option.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						option.BackgroundTransparency = 1
						option.BorderColor3 = Color3.fromRGB(0, 0, 0)
						option.BorderSizePixel = 0
						option.Size = UDim2.new(1, 0, 0, 30)

						local optionUIPadding = Instance.new("UIPadding")
						optionUIPadding.Name = "OptionUIPadding"
						optionUIPadding.PaddingLeft = UDim.new(0, 15)
						optionUIPadding.Parent = option

						local optionName = Instance.new("TextLabel")
						optionName.Name = "OptionName"
						optionName.FontFace = Font.new(assets.interFont)
						optionName.Text = v
						optionName.RichText = true
						optionName.TextColor3 = Color3.fromRGB(255, 255, 255)
						optionName.TextSize = 13
						optionName.TextTransparency = 0.5
						optionName.TextTruncate = Enum.TextTruncate.AtEnd
						optionName.TextXAlignment = Enum.TextXAlignment.Left
						optionName.TextYAlignment = Enum.TextYAlignment.Top
						optionName.AnchorPoint = Vector2.new(0, 0.5)
						optionName.AutomaticSize = Enum.AutomaticSize.XY
						optionName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						optionName.BackgroundTransparency = 1
						optionName.BorderColor3 = Color3.fromRGB(0, 0, 0)
						optionName.BorderSizePixel = 0
						optionName.Position = UDim2.fromScale(1.3e-07, 0.5)
						optionName.Parent = option

						local optionUIListLayout = Instance.new("UIListLayout")
						optionUIListLayout.Name = "OptionUIListLayout"
						optionUIListLayout.Padding = UDim.new(0, 10)
						optionUIListLayout.FillDirection = Enum.FillDirection.Horizontal
						optionUIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
						optionUIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
						optionUIListLayout.Parent = option

						local checkmark = Instance.new("TextLabel")
						checkmark.Name = "Checkmark"
						checkmark.FontFace = Font.new(assets.interFont)
						checkmark.Text = "✓"
						checkmark.TextColor3 = Color3.fromRGB(255, 255, 255)
						checkmark.TextSize = 13
						checkmark.TextTransparency = 1
						checkmark.TextXAlignment = Enum.TextXAlignment.Left
						checkmark.TextYAlignment = Enum.TextYAlignment.Top
						checkmark.AnchorPoint = Vector2.new(0, 0.5)
						checkmark.AutomaticSize = Enum.AutomaticSize.Y
						checkmark.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
						checkmark.BackgroundTransparency = 1
						checkmark.BorderColor3 = Color3.fromRGB(0, 0, 0)
						checkmark.BorderSizePixel = 0
						checkmark.LayoutOrder = -1
						checkmark.Position = UDim2.fromScale(1.3e-07, 0.5)
						checkmark.Size = UDim2.fromOffset(-10, 0)
						checkmark.Parent = option

						option.Parent = dropdownFrame

						dropdownFrame.Parent = dropdown
						OptionObjs[v] = {
							Index = i,
							Button = option,
							NameLabel = optionName,
							Checkmark = checkmark
						}

						local tweensettings = {
							duration = 0.2,
							easingStyle = Enum.EasingStyle.Quint,
							transparencyIn = 0.2,
							transparencyOut = 0.5,
							checkSizeIncrease = 12,
							checkSizeDecrease = -optionUIListLayout.Padding.Offset,
							waitTime = 1
						}
						local tweens = {
							checkIn = Tween(checkmark, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle), {
								Size = UDim2.new(checkmark.Size.X.Scale, tweensettings.checkSizeIncrease, checkmark.Size.Y.Scale, checkmark.Size.Y.Offset)
							}),
							checkOut = Tween(checkmark, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle),{
								Size = UDim2.new(checkmark.Size.X.Scale, tweensettings.checkSizeDecrease, checkmark.Size.Y.Scale, checkmark.Size.Y.Offset)
							}),
							nameIn = Tween(optionName, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle),{
								TextTransparency = tweensettings.transparencyIn
							}),
							nameOut = Tween(optionName, TweenInfo.new(tweensettings.duration, tweensettings.easingStyle),{
								TextTransparency = tweensettings.transparencyOut
							})
						}

						local isSelected = false
						if DropdownFunctions.Settings.Default then
							if DropdownFunctions.Settings.Multi then
								isSelected = table.find(DropdownFunctions.Settings.Default, v) and true or false
							else
								isSelected = (DropdownFunctions.Settings.Default == i) and true or false
							end
						end
						Toggle(v, isSelected)

						local option = OptionObjs[v].Button

						option.MouseButton1Click:Connect(function()
							local isSelected = table.find(Selected, v) and true or false
							local newSelected = not isSelected

							if DropdownFunctions.Settings.Required and not newSelected and #Selected <= 1 then
								return
							end

							Toggle(v, newSelected)

							task.spawn(function()
								if DropdownFunctions.Settings.Multi then
									local Return = {}
									for _, opt in ipairs(Selected) do
										Return[opt] = true
									end
									if DropdownFunctions.Settings.Callback then
										DropdownFunctions.Settings.Callback(Return)
									end

								else
									if newSelected and DropdownFunctions.Settings.Callback then
										DropdownFunctions.Settings.Callback(Selected[1] or nil)
									end
								end
							end)
						end)

						if dropped then
							dropdown.Size = UDim2.new(1, 0, 0, CalculateDropdownSize())
						end
					end

					if DropdownFunctions.Settings.Options then
						for i, v in pairs(DropdownFunctions.Settings.Options) do
							addOption(i, v)
						end
					end

					function DropdownFunctions:UpdateName(New)
						dropdownName.Text = New
					end
					function DropdownFunctions:SetVisibility(State)
						dropdown.Visible = State
					end
					function DropdownFunctions:UpdateSelection(newSelection)
						if not newSelection then return end

						for option, _ in pairs(OptionObjs) do
							Toggle(option, false)
						end

						local selectedOptions = {}
						if type(newSelection) == "number" then
							for option, data in pairs(OptionObjs) do
								local isSelected = data.Index == newSelection
								Toggle(option, isSelected)
								if isSelected then
									table.insert(selectedOptions, option)
								end
							end
						elseif type(newSelection) == "string" then
							for option, data in pairs(OptionObjs) do
								local isSelected = option == newSelection
								Toggle(option, isSelected)
								if isSelected then
									table.insert(selectedOptions, option)
								end
							end
						elseif type(newSelection) == "table" then
							for option, _ in pairs(OptionObjs) do
								local isSelected = table.find(newSelection, option) ~= nil
								Toggle(option, isSelected)
								if isSelected then
									table.insert(selectedOptions, option)
								end
							end
						end

						if DropdownFunctions.Settings.Callback then
							if DropdownFunctions.Settings.Multi then
								local Return = {}
								for _, opt in ipairs(selectedOptions) do
									Return[opt] = true
								end
								DropdownFunctions.Settings.Callback(Return)
							else
								DropdownFunctions.Settings.Callback(selectedOptions[1] or nil)
							end
						end
					end
					function DropdownFunctions:InsertOptions(newOptions)
						if not newOptions then return end
						DropdownFunctions.Settings.Options = newOptions
						for i, v in pairs(newOptions) do
							addOption(i, v)
						end
					end
					function DropdownFunctions:ClearOptions()
						for _, optionData in pairs(OptionObjs) do
							optionData.Button:Destroy()
						end
						OptionObjs = {}
						Selected = {}

						if dropped then
							dropdown.Size = UDim2.new(1, 0, 0, CalculateDropdownSize())
						end
					end
					function DropdownFunctions:GetOptions()
						local optionsStatus = {}

						for option, data in pairs(OptionObjs) do
							local isSelected = table.find(Selected, option) and true or false
							optionsStatus[option] = isSelected
						end

						return optionsStatus
					end

					function DropdownFunctions:RemoveOptions(remove)
						if not remove then return end
						for _, optionName in ipairs(remove) do
							local optionData = OptionObjs[optionName]

							if optionData then
								for i = #Selected, 1, -1 do
									if Selected[i] == optionName then
										table.remove(Selected, i)
									end
								end

								optionData.Button:Destroy()

								OptionObjs[optionName] = nil
							end
						end

						if dropped then
							dropdown.Size = UDim2.new(1, 0, 0, CalculateDropdownSize())
						end
					end
					function DropdownFunctions:IsOption(optionName)
						if not optionName then return end
						return OptionObjs[optionName] ~= nil
					end

					if Flag then
						MacLib.Options[Flag] = DropdownFunctions
					end

					return DropdownFunctions
				end

				function SectionFunctions:Colorpicker(Settings, Flag)
					local ColorpickerFunctions = { Settings = Settings, IgnoreConfig = false, Class = "Colorpicker" }

					local isAlpha = ColorpickerFunctions.Settings.Alpha and true or false
					ColorpickerFunctions.Color = ColorpickerFunctions.Settings.Default
					ColorpickerFunctions.Alpha = isAlpha and ColorpickerFunctions.Settings.Alpha

					local colorpicker = Instance.new("Frame")
					colorpicker.Name = "Colorpicker"
					colorpicker.AutomaticSize = Enum.AutomaticSize.Y
					colorpicker.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					colorpicker.BackgroundTransparency = 1
					colorpicker.BorderColor3 = Color3.fromRGB(0, 0, 0)
					colorpicker.BorderSizePixel = 0
					colorpicker.Size = UDim2.new(1, 0, 0, 38)
					colorpicker.Parent = section

					local colorpickerName = Instance.new("TextLabel")
					colorpickerName.Name = "KeybindName"
					colorpickerName.FontFace = Font.new(assets.interFont)
					colorpickerName.Text = Settings.Name
					colorpickerName.TextColor3 = Color3.fromRGB(255, 255, 255)
					colorpickerName.TextSize = 13
					colorpickerName.TextTransparency = 0.5
					colorpickerName.RichText = true
					colorpickerName.TextTruncate = Enum.TextTruncate.AtEnd
					colorpickerName.TextXAlignment = Enum.TextXAlignment.Left
					colorpickerName.TextYAlignment = Enum.TextYAlignment.Top
					colorpickerName.AnchorPoint = Vector2.new(0, 0.5)
					colorpickerName.AutomaticSize = Enum.AutomaticSize.XY
					colorpickerName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					colorpickerName.BackgroundTransparency = 1
					colorpickerName.BorderColor3 = Color3.fromRGB(0, 0, 0)
					colorpickerName.BorderSizePixel = 0
					colorpickerName.Position = UDim2.fromScale(0, 0.5)
					colorpickerName.Parent = colorpicker

					local colorCbg = Instance.new("ImageLabel")
					colorCbg.Name = "NewColor"
					colorCbg.Image = assets.grid
					colorCbg.ScaleType = Enum.ScaleType.Tile
					colorCbg.TileSize = UDim2.fromOffset(500, 500)
					colorCbg.AnchorPoint = Vector2.new(1, 0.5)
					colorCbg.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					colorCbg.BackgroundTransparency = 1
					colorCbg.BorderColor3 = Color3.fromRGB(0, 0, 0)
					colorCbg.BorderSizePixel = 0
					colorCbg.Position = UDim2.fromScale(1, 0.5)
					colorCbg.Size = UDim2.fromOffset(21, 21)

					local colorC = Instance.new("Frame")
					colorC.Name = "Color"
					colorC.AnchorPoint = Vector2.new(0.5, 0.5)
					colorC.BackgroundColor3 = ColorpickerFunctions.Color
					colorC.BorderSizePixel = 0
					colorC.Position = UDim2.fromScale(0.5, 0.5)
					colorC.Size = UDim2.fromScale(1, 1)
					colorC.BackgroundTransparency = ColorpickerFunctions.Alpha or 0

					local uICorner = Instance.new("UICorner")
					uICorner.Name = "UICorner"
					uICorner.CornerRadius = UDim.new(0, 6)
					uICorner.Parent = colorC

					local interact = Instance.new("TextButton")
					interact.Name = "Interact"
					interact.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
					interact.Text = ""
					interact.TextColor3 = Color3.fromRGB(0, 0, 0)
					interact.TextSize = 14
					interact.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					interact.BackgroundTransparency = 1
					interact.BorderColor3 = Color3.fromRGB(0, 0, 0)
					interact.BorderSizePixel = 0
					interact.Size = UDim2.fromScale(1, 1)
					interact.Parent = colorC

					colorC.Parent = colorCbg

					local uICorner1 = Instance.new("UICorner")
					uICorner1.Name = "UICorner"
					uICorner1.CornerRadius = UDim.new(0, 8)
					uICorner1.Parent = colorCbg

					colorCbg.Parent = colorpicker

					local colorPicker = Instance.new("Frame")
					colorPicker.Name = "ColorPicker"
					colorPicker.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					colorPicker.BackgroundTransparency = 0.5
					colorPicker.BorderColor3 = Color3.fromRGB(0, 0, 0)
					colorPicker.BorderSizePixel = 0
					colorPicker.Size = UDim2.fromScale(1, 1)
					colorPicker.Visible = false

					local baseUICorner = Instance.new("UICorner")
					baseUICorner.Name = "BaseUICorner"
					baseUICorner.CornerRadius = UDim.new(0, 10)
					baseUICorner.Parent = colorPicker

					local prompt = Instance.new("Frame")
					prompt.Name = "Prompt"
					prompt.AnchorPoint = Vector2.new(0.5, 0.5)
					prompt.AutomaticSize = Enum.AutomaticSize.Y
					prompt.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
					prompt.BorderColor3 = Color3.fromRGB(0, 0, 0)
					prompt.BorderSizePixel = 0
					prompt.Position = UDim2.fromScale(0.5, 0.5)
					prompt.Size = UDim2.fromOffset(420, 0)

					local promptUIScale = Instance.new("UIScale")
					promptUIScale.Name = "BaseUIScale"
					promptUIScale.Parent = prompt
					promptUIScale.Scale = 0.95

					local globalSettingsUIStroke = Instance.new("UIStroke")
					globalSettingsUIStroke.Name = "GlobalSettingsUIStroke"
					globalSettingsUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					globalSettingsUIStroke.Color = Color3.fromRGB(255, 255, 255)
					globalSettingsUIStroke.Transparency = 0.9
					globalSettingsUIStroke.Parent = prompt

					local globalSettingsUICorner = Instance.new("UICorner")
					globalSettingsUICorner.Name = "GlobalSettingsUICorner"
					globalSettingsUICorner.CornerRadius = UDim.new(0, 10)
					globalSettingsUICorner.Parent = prompt

					local uIListLayout = Instance.new("UIListLayout")
					uIListLayout.Name = "UIListLayout"
					uIListLayout.Padding = UDim.new(0, 10)
					uIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
					uIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
					uIListLayout.Parent = prompt

					local colorOptions = Instance.new("Frame")
					colorOptions.Name = "ColorOptions"
					colorOptions.AutomaticSize = Enum.AutomaticSize.XY
					colorOptions.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					colorOptions.BackgroundTransparency = 1
					colorOptions.BorderColor3 = Color3.fromRGB(0, 0, 0)
					colorOptions.BorderSizePixel = 0
					colorOptions.LayoutOrder = 1
					colorOptions.Size = UDim2.fromScale(1, 0)

					local value = Instance.new("TextButton")
					value.Name = "Value"
					value.FontFace = Font.new("rbxasset://fonts/families/SourceSansPro.json")
					value.Text = ""
					value.TextColor3 = Color3.fromRGB(0, 0, 0)
					value.TextSize = 14
					value.AutoButtonColor = false
					value.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					value.BorderColor3 = Color3.fromRGB(0, 0, 0)
					value.BorderSizePixel = 0
					value.LayoutOrder = 1
					value.Position = UDim2.fromScale(0.092, 0.886)
					value.Size = UDim2.new(1, 0, 0, 15)

					local uIGradient = Instance.new("UIGradient")
					uIGradient.Name = "UIGradient"
					uIGradient.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
					})
					uIGradient.Parent = value

					local slide = Instance.new("Frame")
					slide.Name = "Slide"
					slide.AnchorPoint = Vector2.new(0, 0.5)
					slide.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					slide.BorderColor3 = Color3.fromRGB(27, 42, 53)
					slide.BorderSizePixel = 0
					slide.Position = UDim2.fromScale(0, 0.5)
					slide.Size = UDim2.new(0, 13, 1, 8)

					local uICorner = Instance.new("UICorner")
					uICorner.Name = "UICorner"
					uICorner.CornerRadius = UDim.new(1, 0)
					uICorner.Parent = slide

					local uIStroke = Instance.new("UIStroke")
					uIStroke.Name = "UIStroke"
					uIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					uIStroke.Transparency = 0.5
					uIStroke.Parent = slide

					slide.Parent = value

					local uICorner1 = Instance.new("UICorner")
					uICorner1.Name = "UICorner"
					uICorner1.CornerRadius = UDim.new(0, 6)
					uICorner1.Parent = value

					local uIStroke1 = Instance.new("UIStroke")
					uIStroke1.Name = "UIStroke"
					uIStroke1.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					uIStroke1.Color = Color3.fromRGB(255, 255, 255)
					uIStroke1.Transparency = 0.9

					local uIGradient1 = Instance.new("UIGradient")
					uIGradient1.Name = "UIGradient"
					uIGradient1.Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
						ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
					})
					uIGradient1.Rotation = 180
					uIGradient1.Parent = uIStroke1

					uIStroke1.Parent = value

					value.Parent = colorOptions

					local uIListLayout1 = Instance.new("UIListLayout")
					uIListLayout1.Name = "UIListLayout"
					uIListLayout1.Padding = UDim.new(0, 25)
					uIListLayout1.SortOrder = Enum.SortOrder.LayoutOrder
					uIListLayout1.Parent = colorOptions

					local wheel = Instance.new("Frame")
					wheel.Name = "Wheel"
					wheel.AutomaticSize = Enum.AutomaticSize.Y
					wheel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					wheel.BackgroundTransparency = 1
					wheel.BorderColor3 = Color3.fromRGB(0, 0, 0)
					wheel.BorderSizePixel = 0
					wheel.Size = UDim2.new(1, 0, 0, 100)

					local wheel1 = Instance.new("ImageButton")
					wheel1.Name = "Wheel"
					wheel1.Image = assets.colorWheel
					wheel1.AutoButtonColor = false
					wheel1.Active = false
					wheel1.BackgroundColor3 = Color3.fromRGB(248, 248, 248)
					wheel1.BackgroundTransparency = 1
					wheel1.BorderColor3 = Color3.fromRGB(27, 42, 53)
					wheel1.Selectable = false
					wheel1.Size = UDim2.fromOffset(220, 220)
					wheel1.SizeConstraint = Enum.SizeConstraint.RelativeYY

					local target = Instance.new("ImageLabel")
					target.Name = "Target"
					target.Image = assets.colorTarget
					target.ImageColor3 = Color3.fromRGB(0, 0, 0)
					target.AnchorPoint = Vector2.new(0.5, 0.5)
					target.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					target.BackgroundTransparency = 1
					target.BorderColor3 = Color3.fromRGB(27, 42, 53)
					target.Position = UDim2.fromScale(0.5, 0.5)
					target.Size = UDim2.fromOffset(22, 22)
					target.SizeConstraint = Enum.SizeConstraint.RelativeYY
					target.Parent = wheel1

					wheel1.Parent = wheel

					local inputs = Instance.new("Frame")
					inputs.Name = "Inputs"
					inputs.AnchorPoint = Vector2.new(1, 0.5)
					inputs.AutomaticSize = Enum.AutomaticSize.XY
					inputs.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputs.BackgroundTransparency = 1
					inputs.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputs.BorderSizePixel = 0
					inputs.LayoutOrder = 1
					inputs.Position = UDim2.fromScale(1, 0.5)

					local uIListLayout2 = Instance.new("UIListLayout")
					uIListLayout2.Name = "UIListLayout"
					uIListLayout2.Padding = UDim.new(0, 5)
					uIListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
					uIListLayout2.Parent = inputs

					local red = Instance.new("Frame")
					red.Name = "Red"
					red.AutomaticSize = Enum.AutomaticSize.XY
					red.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					red.BackgroundTransparency = 1
					red.BorderColor3 = Color3.fromRGB(0, 0, 0)
					red.BorderSizePixel = 0
					red.LayoutOrder = 1
					red.Size = UDim2.fromOffset(0, 38)

					local inputName = Instance.new("TextLabel")
					inputName.Name = "InputName"
					inputName.FontFace = Font.new(assets.interFont)
					inputName.Text = "Red"
					inputName.TextColor3 = Color3.fromRGB(255, 255, 255)
					inputName.TextSize = 13
					inputName.TextTransparency = 0.5
					inputName.TextTruncate = Enum.TextTruncate.AtEnd
					inputName.TextXAlignment = Enum.TextXAlignment.Left
					inputName.TextYAlignment = Enum.TextYAlignment.Top
					inputName.AnchorPoint = Vector2.new(0, 0.5)
					inputName.AutomaticSize = Enum.AutomaticSize.XY
					inputName.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputName.BackgroundTransparency = 1
					inputName.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputName.BorderSizePixel = 0
					inputName.LayoutOrder = 2
					inputName.Position = UDim2.fromScale(0, 0.5)
					inputName.Parent = red

					local uIListLayout3 = Instance.new("UIListLayout")
					uIListLayout3.Name = "UIListLayout"
					uIListLayout3.Padding = UDim.new(0, 15)
					uIListLayout3.FillDirection = Enum.FillDirection.Horizontal
					uIListLayout3.SortOrder = Enum.SortOrder.LayoutOrder
					uIListLayout3.VerticalAlignment = Enum.VerticalAlignment.Center
					uIListLayout3.Parent = red

					local inputBox = Instance.new("TextBox")
					inputBox.Name = "InputBox"
					inputBox.ClearTextOnFocus = false
					inputBox.CursorPosition = -1
					inputBox.FontFace = Font.new(assets.interFont)
					inputBox.Text = "255"
					inputBox.TextColor3 = Color3.fromRGB(255, 255, 255)
					inputBox.TextSize = 12
					inputBox.TextTransparency = 0.1
					inputBox.TextXAlignment = Enum.TextXAlignment.Left
					inputBox.AnchorPoint = Vector2.new(1, 0.5)
					inputBox.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputBox.BackgroundTransparency = 0.95
					inputBox.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputBox.BorderSizePixel = 0
					inputBox.ClipsDescendants = true
					inputBox.LayoutOrder = 1
					inputBox.Position = UDim2.fromScale(1, 0.5)
					inputBox.Size = UDim2.fromOffset(75, 25)

					local inputBoxUICorner = Instance.new("UICorner")
					inputBoxUICorner.Name = "InputBoxUICorner"
					inputBoxUICorner.CornerRadius = UDim.new(0, 4)
					inputBoxUICorner.Parent = inputBox

					local inputBoxUIStroke = Instance.new("UIStroke")
					inputBoxUIStroke.Name = "InputBoxUIStroke"
					inputBoxUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					inputBoxUIStroke.Color = Color3.fromRGB(255, 255, 255)
					inputBoxUIStroke.Transparency = 0.9
					inputBoxUIStroke.Parent = inputBox

					local inputBoxUISizeConstraint = Instance.new("UISizeConstraint")
					inputBoxUISizeConstraint.Name = "InputBoxUISizeConstraint"
					inputBoxUISizeConstraint.Parent = inputBox

					local inputBoxUIPadding = Instance.new("UIPadding")
					inputBoxUIPadding.Name = "InputBoxUIPadding"
					inputBoxUIPadding.PaddingLeft = UDim.new(0, 8)
					inputBoxUIPadding.PaddingRight = UDim.new(0, 10)
					inputBoxUIPadding.Parent = inputBox

					inputBox.Parent = red

					red.Parent = inputs

					local green = Instance.new("Frame")
					green.Name = "Green"
					green.AutomaticSize = Enum.AutomaticSize.XY
					green.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					green.BackgroundTransparency = 1
					green.BorderColor3 = Color3.fromRGB(0, 0, 0)
					green.BorderSizePixel = 0
					green.LayoutOrder = 2
					green.Size = UDim2.fromOffset(0, 38)

					local inputName1 = Instance.new("TextLabel")
					inputName1.Name = "InputName"
					inputName1.FontFace = Font.new(assets.interFont)
					inputName1.Text = "Green"
					inputName1.TextColor3 = Color3.fromRGB(255, 255, 255)
					inputName1.TextSize = 13
					inputName1.TextTransparency = 0.5
					inputName1.TextTruncate = Enum.TextTruncate.AtEnd
					inputName1.TextXAlignment = Enum.TextXAlignment.Left
					inputName1.TextYAlignment = Enum.TextYAlignment.Top
					inputName1.AnchorPoint = Vector2.new(0, 0.5)
					inputName1.AutomaticSize = Enum.AutomaticSize.XY
					inputName1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputName1.BackgroundTransparency = 1
					inputName1.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputName1.BorderSizePixel = 0
					inputName1.LayoutOrder = 2
					inputName1.Position = UDim2.fromScale(0, 0.5)
					inputName1.Parent = green

					local uIListLayout4 = Instance.new("UIListLayout")
					uIListLayout4.Name = "UIListLayout"
					uIListLayout4.Padding = UDim.new(0, 15)
					uIListLayout4.FillDirection = Enum.FillDirection.Horizontal
					uIListLayout4.SortOrder = Enum.SortOrder.LayoutOrder
					uIListLayout4.VerticalAlignment = Enum.VerticalAlignment.Center
					uIListLayout4.Parent = green

					local inputBox1 = Instance.new("TextBox")
					inputBox1.Name = "InputBox"
					inputBox1.ClearTextOnFocus = false
					inputBox1.FontFace = Font.new(assets.interFont)
					inputBox1.Text = "255"
					inputBox1.TextColor3 = Color3.fromRGB(255, 255, 255)
					inputBox1.TextSize = 12
					inputBox1.TextTransparency = 0.1
					inputBox1.TextXAlignment = Enum.TextXAlignment.Left
					inputBox1.AnchorPoint = Vector2.new(1, 0.5)
					inputBox1.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputBox1.BackgroundTransparency = 0.95
					inputBox1.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputBox1.BorderSizePixel = 0
					inputBox1.ClipsDescendants = true
					inputBox1.LayoutOrder = 1
					inputBox1.Position = UDim2.fromScale(1, 0.5)
					inputBox1.Size = UDim2.fromOffset(75, 25)

					local inputBoxUICorner1 = Instance.new("UICorner")
					inputBoxUICorner1.Name = "InputBoxUICorner"
					inputBoxUICorner1.CornerRadius = UDim.new(0, 4)
					inputBoxUICorner1.Parent = inputBox1

					local inputBoxUIStroke1 = Instance.new("UIStroke")
					inputBoxUIStroke1.Name = "InputBoxUIStroke"
					inputBoxUIStroke1.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					inputBoxUIStroke1.Color = Color3.fromRGB(255, 255, 255)
					inputBoxUIStroke1.Transparency = 0.9
					inputBoxUIStroke1.Parent = inputBox1

					local inputBoxUISizeConstraint1 = Instance.new("UISizeConstraint")
					inputBoxUISizeConstraint1.Name = "InputBoxUISizeConstraint"
					inputBoxUISizeConstraint1.Parent = inputBox1

					local inputBoxUIPadding1 = Instance.new("UIPadding")
					inputBoxUIPadding1.Name = "InputBoxUIPadding"
					inputBoxUIPadding1.PaddingLeft = UDim.new(0, 8)
					inputBoxUIPadding1.PaddingRight = UDim.new(0, 10)
					inputBoxUIPadding1.Parent = inputBox1

					inputBox1.Parent = green

					green.Parent = inputs

					local blue = Instance.new("Frame")
					blue.Name = "Blue"
					blue.AutomaticSize = Enum.AutomaticSize.XY
					blue.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					blue.BackgroundTransparency = 1
					blue.BorderColor3 = Color3.fromRGB(0, 0, 0)
					blue.BorderSizePixel = 0
					blue.LayoutOrder = 3
					blue.Size = UDim2.fromOffset(0, 38)

					local inputName2 = Instance.new("TextLabel")
					inputName2.Name = "InputName"
					inputName2.FontFace = Font.new(assets.interFont)
					inputName2.Text = "Blue"
					inputName2.TextColor3 = Color3.fromRGB(255, 255, 255)
					inputName2.TextSize = 13
					inputName2.TextTransparency = 0.5
					inputName2.TextTruncate = Enum.TextTruncate.AtEnd
					inputName2.TextXAlignment = Enum.TextXAlignment.Left
					inputName2.TextYAlignment = Enum.TextYAlignment.Top
					inputName2.AnchorPoint = Vector2.new(0, 0.5)
					inputName2.AutomaticSize = Enum.AutomaticSize.XY
					inputName2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputName2.BackgroundTransparency = 1
					inputName2.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputName2.BorderSizePixel = 0
					inputName2.LayoutOrder = 2
					inputName2.Position = UDim2.fromScale(0, 0.5)
					inputName2.Parent = blue

					local uIListLayout5 = Instance.new("UIListLayout")
					uIListLayout5.Name = "UIListLayout"
					uIListLayout5.Padding = UDim.new(0, 15)
					uIListLayout5.FillDirection = Enum.FillDirection.Horizontal
					uIListLayout5.SortOrder = Enum.SortOrder.LayoutOrder
					uIListLayout5.VerticalAlignment = Enum.VerticalAlignment.Center
					uIListLayout5.Parent = blue

					local inputBox2 = Instance.new("TextBox")
					inputBox2.Name = "InputBox"
					inputBox2.ClearTextOnFocus = false
					inputBox2.FontFace = Font.new(assets.interFont)
					inputBox2.Text = "255"
					inputBox2.TextColor3 = Color3.fromRGB(255, 255, 255)
					inputBox2.TextSize = 12
					inputBox2.TextTransparency = 0.1
					inputBox2.TextXAlignment = Enum.TextXAlignment.Left
					inputBox2.AnchorPoint = Vector2.new(1, 0.5)
					inputBox2.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputBox2.BackgroundTransparency = 0.95
					inputBox2.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputBox2.BorderSizePixel = 0
					inputBox2.ClipsDescendants = true
					inputBox2.LayoutOrder = 1
					inputBox2.Position = UDim2.fromScale(1, 0.5)
					inputBox2.Size = UDim2.fromOffset(75, 25)

					local inputBoxUICorner2 = Instance.new("UICorner")
					inputBoxUICorner2.Name = "InputBoxUICorner"
					inputBoxUICorner2.CornerRadius = UDim.new(0, 4)
					inputBoxUICorner2.Parent = inputBox2

					local inputBoxUIStroke2 = Instance.new("UIStroke")
					inputBoxUIStroke2.Name = "InputBoxUIStroke"
					inputBoxUIStroke2.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					inputBoxUIStroke2.Color = Color3.fromRGB(255, 255, 255)
					inputBoxUIStroke2.Transparency = 0.9
					inputBoxUIStroke2.Parent = inputBox2

					local inputBoxUISizeConstraint2 = Instance.new("UISizeConstraint")
					inputBoxUISizeConstraint2.Name = "InputBoxUISizeConstraint"
					inputBoxUISizeConstraint2.Parent = inputBox2

					local inputBoxUIPadding2 = Instance.new("UIPadding")
					inputBoxUIPadding2.Name = "InputBoxUIPadding"
					inputBoxUIPadding2.PaddingLeft = UDim.new(0, 8)
					inputBoxUIPadding2.PaddingRight = UDim.new(0, 10)
					inputBoxUIPadding2.Parent = inputBox2

					inputBox2.Parent = blue

					blue.Parent = inputs

					local alpha = Instance.new("Frame")
					alpha.Name = "Alpha"
					alpha.AutomaticSize = Enum.AutomaticSize.XY
					alpha.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					alpha.BackgroundTransparency = 1
					alpha.BorderColor3 = Color3.fromRGB(0, 0, 0)
					alpha.BorderSizePixel = 0
					alpha.LayoutOrder = 4
					alpha.Size = UDim2.fromOffset(0, 38)
					alpha.Visible = isAlpha

					local inputName3 = Instance.new("TextLabel")
					inputName3.Name = "InputName"
					inputName3.FontFace = Font.new(assets.interFont)
					inputName3.Text = "Alpha"
					inputName3.TextColor3 = Color3.fromRGB(255, 255, 255)
					inputName3.TextSize = 13
					inputName3.TextTransparency = 0.5
					inputName3.TextTruncate = Enum.TextTruncate.AtEnd
					inputName3.TextXAlignment = Enum.TextXAlignment.Left
					inputName3.TextYAlignment = Enum.TextYAlignment.Top
					inputName3.AnchorPoint = Vector2.new(0, 0.5)
					inputName3.AutomaticSize = Enum.AutomaticSize.XY
					inputName3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputName3.BackgroundTransparency = 1
					inputName3.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputName3.BorderSizePixel = 0
					inputName3.LayoutOrder = 2
					inputName3.Position = UDim2.fromScale(0, 0.5)
					inputName3.Parent = alpha

					local uIListLayout6 = Instance.new("UIListLayout")
					uIListLayout6.Name = "UIListLayout"
					uIListLayout6.Padding = UDim.new(0, 15)
					uIListLayout6.FillDirection = Enum.FillDirection.Horizontal
					uIListLayout6.SortOrder = Enum.SortOrder.LayoutOrder
					uIListLayout6.VerticalAlignment = Enum.VerticalAlignment.Center
					uIListLayout6.Parent = alpha

					local inputBox3 = Instance.new("TextBox")
					inputBox3.Name = "InputBox"
					inputBox3.ClearTextOnFocus = false
					inputBox3.FontFace = Font.new(assets.interFont)
					inputBox3.Text = "0"
					inputBox3.TextColor3 = Color3.fromRGB(255, 255, 255)
					inputBox3.TextSize = 12
					inputBox3.TextTransparency = 0.1
					inputBox3.TextXAlignment = Enum.TextXAlignment.Left
					inputBox3.AnchorPoint = Vector2.new(1, 0.5)
					inputBox3.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputBox3.BackgroundTransparency = 0.95
					inputBox3.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputBox3.BorderSizePixel = 0
					inputBox3.ClipsDescendants = true
					inputBox3.LayoutOrder = 1
					inputBox3.Position = UDim2.fromScale(1, 0.5)
					inputBox3.Size = UDim2.fromOffset(75, 25)

					local inputBoxUICorner3 = Instance.new("UICorner")
					inputBoxUICorner3.Name = "InputBoxUICorner"
					inputBoxUICorner3.CornerRadius = UDim.new(0, 4)
					inputBoxUICorner3.Parent = inputBox3

					local inputBoxUIStroke3 = Instance.new("UIStroke")
					inputBoxUIStroke3.Name = "InputBoxUIStroke"
					inputBoxUIStroke3.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					inputBoxUIStroke3.Color = Color3.fromRGB(255, 255, 255)
					inputBoxUIStroke3.Transparency = 0.9
					inputBoxUIStroke3.Parent = inputBox3

					local inputBoxUISizeConstraint3 = Instance.new("UISizeConstraint")
					inputBoxUISizeConstraint3.Name = "InputBoxUISizeConstraint"
					inputBoxUISizeConstraint3.Parent = inputBox3

					local inputBoxUIPadding3 = Instance.new("UIPadding")
					inputBoxUIPadding3.Name = "InputBoxUIPadding"
					inputBoxUIPadding3.PaddingLeft = UDim.new(0, 8)
					inputBoxUIPadding3.PaddingRight = UDim.new(0, 10)
					inputBoxUIPadding3.Parent = inputBox3

					inputBox3.Parent = alpha

					alpha.Parent = inputs

					local hex = Instance.new("Frame")
					hex.Name = "Hex"
					hex.AutomaticSize = Enum.AutomaticSize.XY
					hex.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					hex.BackgroundTransparency = 1
					hex.BorderColor3 = Color3.fromRGB(0, 0, 0)
					hex.BorderSizePixel = 0
					hex.Size = UDim2.fromOffset(0, 38)

					local inputName4 = Instance.new("TextLabel")
					inputName4.Name = "InputName"
					inputName4.FontFace = Font.new(assets.interFont)
					inputName4.Text = "Hex"
					inputName4.TextColor3 = Color3.fromRGB(255, 255, 255)
					inputName4.TextSize = 13
					inputName4.TextTransparency = 0.5
					inputName4.TextTruncate = Enum.TextTruncate.AtEnd
					inputName4.TextXAlignment = Enum.TextXAlignment.Left
					inputName4.TextYAlignment = Enum.TextYAlignment.Top
					inputName4.AnchorPoint = Vector2.new(0, 0.5)
					inputName4.AutomaticSize = Enum.AutomaticSize.XY
					inputName4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputName4.BackgroundTransparency = 1
					inputName4.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputName4.BorderSizePixel = 0
					inputName4.LayoutOrder = 2
					inputName4.Position = UDim2.fromScale(0, 0.5)
					inputName4.Parent = hex

					local uIListLayout7 = Instance.new("UIListLayout")
					uIListLayout7.Name = "UIListLayout"
					uIListLayout7.Padding = UDim.new(0, 15)
					uIListLayout7.FillDirection = Enum.FillDirection.Horizontal
					uIListLayout7.SortOrder = Enum.SortOrder.LayoutOrder
					uIListLayout7.VerticalAlignment = Enum.VerticalAlignment.Center
					uIListLayout7.Parent = hex

					local inputBox4 = Instance.new("TextBox")
					inputBox4.Name = "InputBox"
					inputBox4.ClearTextOnFocus = false
					inputBox4.CursorPosition = -1
					inputBox4.FontFace = Font.new(assets.interFont)
					inputBox4.Text = "255"
					inputBox4.TextColor3 = Color3.fromRGB(255, 255, 255)
					inputBox4.TextSize = 12
					inputBox4.TextTransparency = 0.1
					inputBox4.TextXAlignment = Enum.TextXAlignment.Left
					inputBox4.AnchorPoint = Vector2.new(1, 0.5)
					inputBox4.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					inputBox4.BackgroundTransparency = 0.95
					inputBox4.BorderColor3 = Color3.fromRGB(0, 0, 0)
					inputBox4.BorderSizePixel = 0
					inputBox4.ClipsDescendants = true
					inputBox4.LayoutOrder = 1
					inputBox4.Position = UDim2.fromScale(1, 0.5)
					inputBox4.Size = UDim2.fromOffset(75, 25)

					local inputBoxUICorner4 = Instance.new("UICorner")
					inputBoxUICorner4.Name = "InputBoxUICorner"
					inputBoxUICorner4.CornerRadius = UDim.new(0, 4)
					inputBoxUICorner4.Parent = inputBox4

					local inputBoxUIStroke4 = Instance.new("UIStroke")
					inputBoxUIStroke4.Name = "InputBoxUIStroke"
					inputBoxUIStroke4.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
					inputBoxUIStroke4.Color = Color3.fromRGB(255, 255, 255)
					inputBoxUIStroke4.Transparency = 0.9
					inputBoxUIStroke4.Parent = inputBox4

					local inputBoxUISizeConstraint4 = Instance.new("UISizeConstraint")
					inputBoxUISizeConstraint4.Name = "InputBoxUISizeConstraint"
					inputBoxUISizeConstraint4.Parent = inputBox4

					local inputBoxUIPadding4 = Instance.new("UIPadding")
					inputBoxUIPadding4.Name = "InputBoxUIPadding"
					inputBoxUIPadding4.PaddingLeft = UDim.new(0, 8)
					inputBoxUIPadding4.PaddingRight = UDim.new(0, 10)
					inputBoxUIPadding4.Parent = inputBox4

					inputBox4.Parent = hex

					hex.Parent = inputs

					inputs.Parent = wheel

					local uIPadding = Instance.new("UIPadding")
					uIPadding.Name = "UIPadding"
					uIPadding.PaddingRight = UDim.new(0, 5)
					uIPadding.Parent = wheel

					wheel.Parent = colorOptions

					local colorWells = Instance.new("Frame")
					colorWells.Name = "ColorWells"
					colorWells.AutomaticSize = Enum.AutomaticSize.Y
					colorWells.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					colorWells.BackgroundTransparency = 1
					colorWells.BorderColor3 = Color3.fromRGB(0, 0, 0)
					colorWells.BorderSizePixel = 0
					colorWells.LayoutOrder = 2
					colorWells.Size = UDim2.fromScale(1, 0)

					local uIGridLayout = Instance.new("UIGridLayout")
					uIGridLayout.Name = "UIGridLayout"
					uIGridLayout.CellPadding = UDim2.fromOffset(10, 0)
					uIGridLayout.CellSize = UDim2.new(0.5, -5, 0, 30)
					uIGridLayout.SortOrder = Enum.SortOrder.LayoutOrder
					uIGridLayout.Parent = colorWells

					local newColor = Instance.new("ImageLabel")
					newColor.Name = "NewColor"
					newColor.Image = assets.grid
					newColor.ScaleType = Enum.ScaleType.Tile
					newColor.TileSize = UDim2.fromOffset(500, 500)
					newColor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					newColor.BackgroundTransparency = 1
					newColor.BorderColor3 = Color3.fromRGB(0, 0, 0)
					newColor.BorderSizePixel = 0
					newColor.Size = UDim2.fromOffset(100, 100)

					local uICorner2 = Instance.new("UICorner")
					uICorner2.Name = "UICorner"
					uICorner2.Parent = newColor

					local color = Instance.new("Frame")
					color.Name = "Color"
					color.AnchorPoint = Vector2.new(0.5, 0.5)
					color.BorderColor3 = Color3.fromRGB(27, 42, 53)
					color.BorderSizePixel = 0
					color.Position = UDim2.fromScale(0.5, 0.5)
					color.Size = UDim2.new(1, 1, 1, 1)

					local uICorner3 = Instance.new("UICorner")
					uICorner3.Name = "UICorner"
					uICorner3.Parent = color

					color.Parent = newColor

					newColor.Parent = colorWells

					local oldColor = Instance.new("ImageLabel")
					oldColor.Name = "OldColor"
					oldColor.Image = assets.grid
					oldColor.ScaleType = Enum.ScaleType.Tile
					oldColor.TileSize = UDim2.fromOffset(500, 500)
					oldColor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					oldColor.BackgroundTransparency = 1
					oldColor.BorderColor3 = Color3.fromRGB(0, 0, 0)
					oldColor.BorderSizePixel = 0
					oldColor.LayoutOrder = 1
					oldColor.Size = UDim2.fromOffset(100, 100)

					local uICorner4 = Instance.new("UICorner")
					uICorner4.Name = "UICorner"
					uICorner4.Parent = oldColor

					local color1 = Instance.new("Frame")
					color1.Name = "Color"
					color1.AnchorPoint = Vector2.new(0.5, 0.5)
					color1.BorderColor3 = Color3.fromRGB(27, 42, 53)
					color1.BorderSizePixel = 0
					color1.Position = UDim2.fromScale(0.5, 0.5)
					color1.Size = UDim2.new(1, 1, 1, 1)

					local uICorner5 = Instance.new("UICorner")
					uICorner5.Name = "UICorner"
					uICorner5.Parent = color1

					color1.Parent = oldColor

					oldColor.Parent = colorWells

					colorWells.Parent = colorOptions

					colorOptions.Parent = prompt

					local interactions = Instance.new("Frame")
					interactions.Name = "Interactions"
					interactions.AutomaticSize = Enum.AutomaticSize.Y
					interactions.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					interactions.BackgroundTransparency = 1
					interactions.BorderColor3 = Color3.fromRGB(0, 0, 0)
					interactions.BorderSizePixel = 0
					interactions.LayoutOrder = 2
					interactions.Size = UDim2.fromScale(1, 0)

					local uIListLayout8 = Instance.new("UIListLayout")
					uIListLayout8.Name = "UIListLayout"
					uIListLayout8.Padding = UDim.new(0, 10)
					uIListLayout8.SortOrder = Enum.SortOrder.LayoutOrder
					uIListLayout8.Parent = interactions

					local confirm = Instance.new("TextButton")
					confirm.Name = "Confirm"
					confirm.FontFace = Font.new(
						"rbxassetid://12187365364",
						Enum.FontWeight.Medium,
						Enum.FontStyle.Normal
					)
					confirm.Text = "Confirm"
					confirm.TextColor3 = Color3.fromRGB(255, 255, 255)
					confirm.TextSize = 15
					confirm.TextTransparency = 0.5
					confirm.TextTruncate = Enum.TextTruncate.AtEnd
					confirm.AutoButtonColor = false
					confirm.AutomaticSize = Enum.AutomaticSize.Y
					confirm.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
					confirm.BorderColor3 = Color3.fromRGB(0, 0, 0)
					confirm.BorderSizePixel = 0
					confirm.Size = UDim2.fromScale(1, 0)

					local uIPadding1 = Instance.new("UIPadding")
					uIPadding1.Name = "UIPadding"
					uIPadding1.PaddingBottom = UDim.new(0, 9)
					uIPadding1.PaddingLeft = UDim.new(0, 10)
					uIPadding1.PaddingRight = UDim.new(0, 10)
					uIPadding1.PaddingTop = UDim.new(0, 9)
					uIPadding1.Parent = confirm

					local baseUICorner = Instance.new("UICorner")
					baseUICorner.Name = "BaseUICorner"
					baseUICorner.CornerRadius = UDim.new(0, 10)
					baseUICorner.Parent = confirm

					confirm.Parent = interactions

					local cancel = Instance.new("TextButton")
					cancel.Name = "Cancel"
					cancel.FontFace = Font.new(
						"rbxassetid://12187365364",
						Enum.FontWeight.Medium,
						Enum.FontStyle.Normal
					)
					cancel.Text = "Cancel"
					cancel.TextColor3 = Color3.fromRGB(255, 255, 255)
					cancel.TextSize = 15
					cancel.TextTransparency = 0.5
					cancel.TextTruncate = Enum.TextTruncate.AtEnd
					cancel.AutoButtonColor = false
					cancel.AutomaticSize = Enum.AutomaticSize.Y
					cancel.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
					cancel.BorderColor3 = Color3.fromRGB(0, 0, 0)
					cancel.BorderSizePixel = 0
					cancel.Size = UDim2.fromScale(1, 0)

					local baseUICorner1 = Instance.new("UICorner")
					baseUICorner1.Name = "BaseUICorner"
					baseUICorner1.CornerRadius = UDim.new(0, 10)
					baseUICorner1.Parent = cancel

					local uIPadding2 = Instance.new("UIPadding")
					uIPadding2.Name = "UIPadding"
					uIPadding2.PaddingBottom = UDim.new(0, 9)
					uIPadding2.PaddingLeft = UDim.new(0, 10)
					uIPadding2.PaddingRight = UDim.new(0, 10)
					uIPadding2.PaddingTop = UDim.new(0, 9)
					uIPadding2.Parent = cancel

					cancel.Parent = interactions

					local uIPadding3 = Instance.new("UIPadding")
					uIPadding3.Name = "UIPadding"
					uIPadding3.PaddingTop = UDim.new(0, 10)
					uIPadding3.Parent = interactions

					interactions.Parent = prompt

					local globalSettingsUIPadding = Instance.new("UIPadding")
					globalSettingsUIPadding.Name = "GlobalSettingsUIPadding"
					globalSettingsUIPadding.PaddingBottom = UDim.new(0, 20)
					globalSettingsUIPadding.PaddingLeft = UDim.new(0, 20)
					globalSettingsUIPadding.PaddingRight = UDim.new(0, 20)
					globalSettingsUIPadding.PaddingTop = UDim.new(0, 20)
					globalSettingsUIPadding.Parent = prompt

					local paragraph = Instance.new("Frame")
					paragraph.Name = "Paragraph"
					paragraph.AutomaticSize = Enum.AutomaticSize.Y
					paragraph.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					paragraph.BackgroundTransparency = 1
					paragraph.BorderColor3 = Color3.fromRGB(0, 0, 0)
					paragraph.BorderSizePixel = 0
					paragraph.Size = UDim2.fromScale(1, 0)

					local paragraphHeader = Instance.new("TextLabel")
					paragraphHeader.Name = "ParagraphHeader"
					paragraphHeader.FontFace = Font.new(
						"rbxassetid://12187365364",
						Enum.FontWeight.SemiBold,
						Enum.FontStyle.Normal
					)
					paragraphHeader.RichText = true
					paragraphHeader.Text = ColorpickerFunctions.Settings.Name
					paragraphHeader.TextColor3 = Color3.fromRGB(255, 255, 255)
					paragraphHeader.TextSize = 18
					paragraphHeader.TextTransparency = 0.4
					paragraphHeader.TextWrapped = true
					paragraphHeader.TextYAlignment = Enum.TextYAlignment.Top
					paragraphHeader.AutomaticSize = Enum.AutomaticSize.XY
					paragraphHeader.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					paragraphHeader.BackgroundTransparency = 1
					paragraphHeader.BorderColor3 = Color3.fromRGB(0, 0, 0)
					paragraphHeader.BorderSizePixel = 0
					paragraphHeader.Size = UDim2.fromScale(1, 0)
					paragraphHeader.Parent = paragraph

					local uIListLayout9 = Instance.new("UIListLayout")
					uIListLayout9.Name = "UIListLayout"
					uIListLayout9.Padding = UDim.new(0, 15)
					uIListLayout9.HorizontalAlignment = Enum.HorizontalAlignment.Center
					uIListLayout9.SortOrder = Enum.SortOrder.LayoutOrder
					uIListLayout9.Parent = paragraph

					local uIPadding4 = Instance.new("UIPadding")
					uIPadding4.Name = "UIPadding"
					uIPadding4.PaddingBottom = UDim.new(0, 15)
					uIPadding4.Parent = paragraph

					local line = Instance.new("Frame")
					line.Name = "Line"
					line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					line.BackgroundTransparency = 0.9
					line.BorderColor3 = Color3.fromRGB(0, 0, 0)
					line.BorderSizePixel = 0
					line.LayoutOrder = 1
					line.Size = UDim2.new(1, 0, 0, 1)
					line.Parent = paragraph

					paragraph.Parent = prompt

					prompt.Parent = colorPicker

					colorPicker.Parent = base

					local fromHSV, fromRGB, v2, udim2 = Color3.fromHSV, Color3.fromRGB, Vector2.new, UDim2.new

					local wheel = wheel1
					local ring = target
					local slider = value
					local colour = color

					local modifierInputs = {
						Hex = hex.InputBox,
						Red = red.InputBox,
						Green = green.InputBox,
						Blue = blue.InputBox,
						Alpha = alpha.InputBox
					}

					local Mouse = LocalPlayer:GetMouse()

					local WheelDown, SlideDown = false, false
					local hue, saturation, value = 0, 0, 1

					local function toPolar(v)
						return math.atan2(v.y, v.x), v.magnitude
					end

					local function radToDeg(x)
						return ((x + math.pi) / (2 * math.pi)) * 360
					end

					local function degToRad(degrees)
						return degrees * (math.pi / 180)
					end

					local function hexToRGB(hex)
						hex = hex:gsub("#","")
						if #hex ~= 6 then return 0, 0, 0 end
						local r = tonumber(hex:sub(1, 2), 16) or 0
						local g = tonumber(hex:sub(3, 4), 16) or 0
						local b = tonumber(hex:sub(5, 6), 16) or 0
						return r, g, b
					end

					local function clampInput(value, min, max)
						local num = tonumber(value)
						if num then
							return math.clamp(num, min, max)
						end
						return min
					end

					local function update()
						local c = fromHSV(hue, saturation, value)
						colour.BackgroundColor3 = c
						colour.BackgroundTransparency = clampInput(modifierInputs.Alpha.Text, 0, 1)

						modifierInputs.Red.Text = tostring(math.floor(c.r * 255 + 0.5))
						modifierInputs.Green.Text = tostring(math.floor(c.g * 255 + 0.5))
						modifierInputs.Blue.Text = tostring(math.floor(c.b * 255 + 0.5))
						modifierInputs.Alpha.Text = clampInput(modifierInputs.Alpha.Text, 0, 1)

						local hexColor = string.format("#%02X%02X%02X", 
							math.floor(c.r * 255 + 0.5),
							math.floor(c.g * 255 + 0.5),
							math.floor(c.b * 255 + 0.5))
						modifierInputs.Hex.Text = hexColor
					end

					local function UpdateSlide(iX)
						local rY = iX - slider.AbsolutePosition.X
						local cY = math.clamp(rY, 0, slider.AbsoluteSize.X - slide.AbsoluteSize.X)
						slide.Position = udim2(0, cY, 0.5, 0)
						value = 1 - (cY / (slider.AbsoluteSize.X - slide.AbsoluteSize.X))
						update()
					end

					local function UpdateRing(iX, iY)
						local r = wheel.AbsoluteSize.x / 2
						local d = v2(iX, iY) - wheel.AbsolutePosition - wheel.AbsoluteSize / 2

						if d:Dot(d) > r * r then
							d = d.unit * r
						end

						ring.Position = udim2(0.5, d.x, 0.5, d.y)
						local phi, len = toPolar(d * v2(1, -1))
						hue, saturation = radToDeg(phi) / 360, math.clamp(len / r, 0, 1)
						slider.BackgroundColor3 = fromHSV(hue, saturation, 1)
						update()
					end

					local function UpdateSlideFromValue(value)
						local cY = (1 - value) * (slider.AbsoluteSize.X - slide.AbsoluteSize.X)
						slide.Position = UDim2.new(0, cY, 0.5, 0)
					end

					local function UpdateRingFromHSV(hue, saturation)
						local r = wheel.AbsoluteSize.X / 2
						local phi = degToRad(hue * 360)
						local len = saturation * r
						local x = len * math.cos(phi)
						local y = len * math.sin(phi)

						ring.Position = UDim2.new(0.5, -x, 0.5, y)
						slider.BackgroundColor3 = fromHSV(hue, saturation, 1)
					end

					local function updateFromRGB()
						local r = clampInput(modifierInputs.Red.Text, 0, 255)
						local g = clampInput(modifierInputs.Green.Text, 0, 255)
						local b = clampInput(modifierInputs.Blue.Text, 0, 255)
						modifierInputs.Red.Text = r
						modifierInputs.Green.Text = g
						modifierInputs.Blue.Text = b

						hue, saturation, value = Color3.fromRGB(r, g, b):ToHSV()

						UpdateSlideFromValue(value)
						UpdateRingFromHSV(hue, saturation)
						update()
					end

					local function updateFromHex()
						local hex = modifierInputs.Hex.Text
						local r, g, b = hexToRGB(hex)

						r = clampInput(r, 0, 255)
						g = clampInput(g, 0, 255)
						b = clampInput(b, 0, 255)

						modifierInputs.Red.Text = r
						modifierInputs.Green.Text = g
						modifierInputs.Blue.Text = b

						hue, saturation, value = Color3.fromRGB(r, g, b):ToHSV()
						UpdateSlideFromValue(value)
						UpdateRingFromHSV(hue, saturation)
						update()
					end

					local function updateFromSettings()
						local r = math.floor(ColorpickerFunctions.Color.R * 255 + 0.5)
						local g = math.floor(ColorpickerFunctions.Color.G * 255 + 0.5)
						local b = math.floor(ColorpickerFunctions.Color.B * 255 + 0.5)
						modifierInputs.Red.Text = r
						modifierInputs.Green.Text = g
						modifierInputs.Blue.Text = b
						modifierInputs.Alpha.Text = isAlpha and ColorpickerFunctions.Alpha or 0

						local hexColor = string.format("#%02X%02X%02X", r,g,b)
						modifierInputs.Hex.Text = hexColor

						hue, saturation, value = Color3.fromRGB(r, g, b):ToHSV()

						color1.BackgroundColor3 = ColorpickerFunctions.Color
						color1.BackgroundTransparency = isAlpha and ColorpickerFunctions.Alpha or 0

						colour.BackgroundColor3 = Color3.fromRGB(r,g,b)
						colour.BackgroundTransparency = isAlpha and ColorpickerFunctions.Alpha or 0

						UpdateSlideFromValue(value)
						UpdateRingFromHSV(hue, saturation)
					end

					wheel.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							WheelDown = true
							UpdateRing(Mouse.X, Mouse.Y)
						end
					end)

					slider.InputBegan:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							SlideDown = true
							UpdateSlide(Mouse.X)
						end
					end)

					slider.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							SlideDown = false
						end
					end)

					wheel.InputEnded:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
							WheelDown = false
						end
					end)

					UserInputService.InputChanged:Connect(function(input)
						if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
							if SlideDown then
								UpdateSlide(Mouse.X)
							elseif WheelDown then
								UpdateRing(Mouse.X, Mouse.Y)
							end
						end
					end)

					local function onFocusEnter(instance)
						local placeholder = instance.Text
						instance.Text = ""
						instance.PlaceholderText = placeholder
					end

					modifierInputs.Hex.FocusLost:Connect(updateFromHex)
					modifierInputs.Red.FocusLost:Connect(updateFromRGB)
					modifierInputs.Green.FocusLost:Connect(updateFromRGB)
					modifierInputs.Blue.FocusLost:Connect(updateFromRGB)
					modifierInputs.Alpha.FocusLost:Connect(update)

					modifierInputs.Hex.Focused:Connect(function()
						onFocusEnter(modifierInputs.Hex)
					end)
					modifierInputs.Red.Focused:Connect(function()
						onFocusEnter(modifierInputs.Red)
					end)
					modifierInputs.Green.Focused:Connect(function()
						onFocusEnter(modifierInputs.Green)
					end)
					modifierInputs.Blue.Focused:Connect(function()
						onFocusEnter(modifierInputs.Blue)
					end)
					modifierInputs.Alpha.Focused:Connect(function()
						onFocusEnter(modifierInputs.Alpha)
					end)

					local function makeCanvas()
						local ColorPickerCanvas = Instance.new("CanvasGroup")
						ColorPickerCanvas.Name = "ColorPickerCanvas"
						ColorPickerCanvas.BackgroundTransparency = 1
						ColorPickerCanvas.BorderSizePixel = 0
						ColorPickerCanvas.Size = UDim2.fromScale(1, 1)
						ColorPickerCanvas.ZIndex = 5
						ColorPickerCanvas.GroupTransparency = 1
						ColorPickerCanvas.Parent = base
						ColorPickerCanvas.Visible = false
						return ColorPickerCanvas
					end

					local function transition(isIn)
						local canvas = makeCanvas()
						local tweenTransparency = isIn and 0 or 1
						local tweenScale = isIn and 1 or 0.95
						local stateTransparency = isIn and 1 or 0
						local tweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Sine)
						local canvasTween = Tween(canvas, tweenInfo, { GroupTransparency = tweenTransparency })
						local scaleTween = Tween(promptUIScale, tweenInfo, { Scale = tweenScale })

						colorPicker.Visible = true
						colorPicker.Parent = canvas
						canvas.Visible = true
						canvas.GroupTransparency = stateTransparency
						canvasTween:Play()
						scaleTween:Play()
						canvasTween.Completed:Wait()

						if not isIn then
							colorPicker.Visible = false
							canvas.Visible = false
						end

						colorPicker.Parent = base
						canvas:Destroy()
					end

					local function colorpickerIn()
						transition(true)
					end

					local function colorpickerOut()
						transition(false)
					end

					interact.MouseButton1Click:Connect(colorpickerIn)

					cancel.MouseButton1Click:Connect(colorpickerOut)
					confirm.MouseButton1Click:Connect(function()
						colorpickerOut()
						local c = fromHSV(hue, saturation, value)
						ColorpickerFunctions.Color = Color3.fromRGB(c.r * 255, c.g * 255, c.b * 255)
						ColorpickerFunctions.Alpha = isAlpha and clampInput(modifierInputs.Alpha.Text, 0, 1)

						color1.BackgroundColor3 = ColorpickerFunctions.Color
						color1.BackgroundTransparency = isAlpha and ColorpickerFunctions.Alpha or 0

						colorC.BackgroundColor3 = ColorpickerFunctions.Color
						colorC.BackgroundTransparency = isAlpha and ColorpickerFunctions.Alpha or 0

						if ColorpickerFunctions.Settings.Callback then
							task.spawn(function()
								ColorpickerFunctions.Settings.Callback(ColorpickerFunctions.Color, isAlpha and ColorpickerFunctions.Alpha)
							end)
						end
					end)

					updateFromSettings()

					function ColorpickerFunctions:UpdateName(New)
						colorpickerName.Text = New
					end
					function ColorpickerFunctions:SetVisibility(State)
						colorpicker.Visible = State
					end

					function ColorpickerFunctions:SetColor(color3)
						ColorpickerFunctions.Color = color3
						colorC.BackgroundColor3 = color3

						local r = math.floor(ColorpickerFunctions.Color.R * 255 + 0.5)
						local g = math.floor(ColorpickerFunctions.Color.G * 255 + 0.5)
						local b = math.floor(ColorpickerFunctions.Color.B * 255 + 0.5)
						modifierInputs.Red.Text = r
						modifierInputs.Green.Text = g
						modifierInputs.Blue.Text = b

						local hexColor = string.format("#%02X%02X%02X", r,g,b)
						modifierInputs.Hex.Text = hexColor

						hue, saturation, value = Color3.fromRGB(r, g, b):ToHSV()

						color1.BackgroundColor3 = ColorpickerFunctions.Color
						colour.BackgroundColor3 = Color3.fromRGB(r,g,b)

						UpdateSlideFromValue(value)
						UpdateRingFromHSV(hue, saturation)

						if ColorpickerFunctions.Settings.Callback then
							task.spawn(function()
								ColorpickerFunctions.Settings.Callback(ColorpickerFunctions.Color, isAlpha and ColorpickerFunctions.Alpha)
							end)
						end
					end

					function ColorpickerFunctions:SetAlpha(alpha)
						ColorpickerFunctions.Alpha = alpha
						colorC.Transparency = alpha
						updateFromSettings()
					end

					if Flag then
						MacLib.Options[Flag] = ColorpickerFunctions
					end
					return ColorpickerFunctions
				end

				function SectionFunctions:Header(Settings, Flag)
					local HeaderFunctions = {Settings = Settings}

					local header = Instance.new("Frame")
					header.Name = "Header"
					header.AutomaticSize = Enum.AutomaticSize.Y
					header.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					header.BackgroundTransparency = 1
					header.BorderColor3 = Color3.fromRGB(0, 0, 0)
					header.BorderSizePixel = 0
					header.LayoutOrder = 0
					header.Size = UDim2.fromScale(1, 0)
					header.Parent = section

					local uIPadding = Instance.new("UIPadding")
					uIPadding.Name = "UIPadding"
					uIPadding.PaddingBottom = UDim.new(0, 5)
					uIPadding.Parent = header

					local headerText = Instance.new("TextLabel")
					headerText.Name = "HeaderText"
					headerText.FontFace = Font.new(
						assets.interFont,
						Enum.FontWeight.Medium,
						Enum.FontStyle.Normal
					)
					headerText.RichText = true
					headerText.Text = HeaderFunctions.Settings.Text or HeaderFunctions.Settings.Name
					headerText.TextColor3 = Color3.fromRGB(255, 255, 255)
					headerText.TextSize = 16
					headerText.TextTransparency = 0.3
					headerText.TextWrapped = true
					headerText.TextXAlignment = Enum.TextXAlignment.Left
					headerText.AutomaticSize = Enum.AutomaticSize.Y
					headerText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					headerText.BackgroundTransparency = 1
					headerText.BorderColor3 = Color3.fromRGB(0, 0, 0)
					headerText.BorderSizePixel = 0
					headerText.Size = UDim2.fromScale(1, 0)
					headerText.Parent = header

					function HeaderFunctions:UpdateName(New)
						headerText.Text = New
					end
					function HeaderFunctions:SetVisibility(State)
						header.Visible = State
					end

					if Flag then
						MacLib.Options[Flag] = HeaderFunctions
					end
					return HeaderFunctions
				end

				function SectionFunctions:Label(Settings, Flag)
					local LabelFunctions = {Settings = Settings}

					local label = Instance.new("Frame")
					label.Name = "Label"
					label.AutomaticSize = Enum.AutomaticSize.Y
					label.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					label.BackgroundTransparency = 1
					label.BorderColor3 = Color3.fromRGB(0, 0, 0)
					label.BorderSizePixel = 0
					label.Size = UDim2.new(1, 0, 0, 38)
					label.Parent = section

					local labelText = Instance.new("TextLabel")
					labelText.Name = "LabelText"
					labelText.FontFace = Font.new(assets.interFont)
					labelText.RichText = true
					labelText.Text = LabelFunctions.Settings.Text or LabelFunctions.Settings.Name -- Settings.Name Deprecated use Settings.Text
					labelText.TextColor3 = Color3.fromRGB(255, 255, 255)
					labelText.TextSize = 13
					labelText.TextTransparency = 0.5
					labelText.TextWrapped = true
					labelText.TextXAlignment = Enum.TextXAlignment.Left
					labelText.AutomaticSize = Enum.AutomaticSize.Y
					labelText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					labelText.BackgroundTransparency = 1
					labelText.BorderColor3 = Color3.fromRGB(0, 0, 0)
					labelText.BorderSizePixel = 0
					labelText.Size = UDim2.fromScale(1, 1)
					labelText.Parent = label

					function LabelFunctions:UpdateName(New)
						labelText.Text = New
					end
					function LabelFunctions:SetVisibility(State)
						label.Visible = State
					end

					if Flag then
						MacLib.Options[Flag] = LabelFunctions
					end
					return LabelFunctions
				end

				function SectionFunctions:SubLabel(Settings, Flag)
					local SubLabelFunctions = {Settings = Settings}

					local subLabel = Instance.new("Frame")
					subLabel.Name = "SubLabel"
					subLabel.AutomaticSize = Enum.AutomaticSize.Y
					subLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					subLabel.BackgroundTransparency = 1
					subLabel.BorderColor3 = Color3.fromRGB(0, 0, 0)
					subLabel.BorderSizePixel = 0
					subLabel.Size = UDim2.new(1, 0, 0, 0)
					subLabel.Parent = section

					local subLabelText = Instance.new("TextLabel")
					subLabelText.Name = "SubLabelText"
					subLabelText.FontFace = Font.new(assets.interFont)
					subLabelText.RichText = true
					subLabelText.Text = SubLabelFunctions.Settings.Text or SubLabelFunctions.Settings.Name -- Settings.Name Deprecated use Settings.Text
					subLabelText.TextColor3 = Color3.fromRGB(255, 255, 255)
					subLabelText.TextSize = 12
					subLabelText.TextTransparency = 0.7
					subLabelText.TextWrapped = true
					subLabelText.TextXAlignment = Enum.TextXAlignment.Left
					subLabelText.AutomaticSize = Enum.AutomaticSize.Y
					subLabelText.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					subLabelText.BackgroundTransparency = 1
					subLabelText.BorderColor3 = Color3.fromRGB(0, 0, 0)
					subLabelText.BorderSizePixel = 0
					subLabelText.Size = UDim2.fromScale(1, 1)
					subLabelText.Parent = subLabel

					function SubLabelFunctions:UpdateName(New)
						subLabelText.Text = New
					end
					function SubLabelFunctions:SetVisibility(State)
						subLabel.Visible = State
					end

					if Flag then
						MacLib.Options[Flag] = SubLabelFunctions
					end
					return SubLabelFunctions
				end

				function SectionFunctions:Paragraph(Settings, Flag)
					local ParagraphFunctions = {Settings = Settings}

					local paragraph = Instance.new("Frame")
					paragraph.Name = "Paragraph"
					paragraph.AutomaticSize = Enum.AutomaticSize.Y
					paragraph.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
					paragraph.BackgroundTransparency = 1
					paragraph.BorderColor3 = Color3.fromRGB(0, 0, 0)
					paragraph.BorderSizePixel = 0
					paragraph.Size = UDim2.new(1, 0, 0, 38)
					paragraph.Parent = section

					local paragraphHeader = Instance.new("TextLabel")
					paragraphHeader.Name = "ParagraphHeader"
					paragraphHeader.FontFace = Font.new(
						assets.interFont,
						Enum.FontWeight.Medium,
						Enum.FontStyle.Normal
					)
					paragraphHeader.RichText = true
					paragraphHeader.Text = ParagraphFunctions.Settings.Header
					paragraphHeader.TextColor3 = Color3.fromRGB(255, 255, 255)
					paragraphHeader.TextSize = 15
					paragraphHeader.TextTransparency = 0.4
					paragraphHeader.TextWrapped = true
					paragraphHeader.TextXAlignment = Enum.TextXAlignment.Left
					paragraphHeader.AutomaticSize = Enum.AutomaticSize.Y
					paragraphHeader.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					paragraphHeader.BackgroundTransparency = 1
					paragraphHeader.BorderColor3 = Color3.fromRGB(0, 0, 0)
					paragraphHeader.BorderSizePixel = 0
					paragraphHeader.Size = UDim2.fromScale(1, 0)
					paragraphHeader.Parent = paragraph

					local uIListLayout = Instance.new("UIListLayout")
					uIListLayout.Name = "UIListLayout"
					uIListLayout.Padding = UDim.new(0, 5)
					uIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
					uIListLayout.Parent = paragraph

					local paragraphBody = Instance.new("TextLabel")
					paragraphBody.Name = "ParagraphBody"
					paragraphBody.FontFace = Font.new(assets.interFont)
					paragraphBody.RichText = true
					paragraphBody.Text = ParagraphFunctions.Settings.Body
					paragraphBody.TextColor3 = Color3.fromRGB(255, 255, 255)
					paragraphBody.TextSize = 13
					paragraphBody.TextTransparency = 0.5
					paragraphBody.TextWrapped = true
					paragraphBody.TextXAlignment = Enum.TextXAlignment.Left
					paragraphBody.AutomaticSize = Enum.AutomaticSize.Y
					paragraphBody.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					paragraphBody.BackgroundTransparency = 1
					paragraphBody.BorderColor3 = Color3.fromRGB(0, 0, 0)
					paragraphBody.BorderSizePixel = 0
					paragraphBody.LayoutOrder = 1
					paragraphBody.Size = UDim2.fromScale(1, 0)
					paragraphBody.Parent = paragraph

					function ParagraphFunctions:UpdateHeader(New)
						paragraphHeader.Text = New
					end
					function ParagraphFunctions:UpdateBody(New)
						paragraphBody.Text = New
					end
					function ParagraphFunctions:SetVisibility(State)
						paragraph.Visible = State
					end

					if Flag then
						MacLib.Options[Flag] = ParagraphFunctions
					end
					return ParagraphFunctions
				end

				function SectionFunctions:Divider()
					local DividerFunctions = {}

					local divider = Instance.new("Frame")
					divider.Name = "Divider"
					divider.AnchorPoint = Vector2.new(0, 1)
					divider.AutomaticSize = Enum.AutomaticSize.Y
					divider.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					divider.BackgroundTransparency = 1
					divider.BorderColor3 = Color3.fromRGB(0, 0, 0)
					divider.BorderSizePixel = 0
					divider.Position = UDim2.fromScale(0, 1)
					divider.Size = UDim2.new(1, 0, 0, 1)
					divider.Parent = section

					local uIPadding = Instance.new("UIPadding")
					uIPadding.Name = "UIPadding"
					uIPadding.PaddingBottom = UDim.new(0, 8)
					uIPadding.PaddingTop = UDim.new(0, 8)
					uIPadding.Parent = divider

					local uIListLayout = Instance.new("UIListLayout")
					uIListLayout.Name = "UIListLayout"
					uIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
					uIListLayout.Parent = divider

					local line = Instance.new("Frame")
					line.Name = "Line"
					line.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					line.BackgroundTransparency = 0.9
					line.BorderColor3 = Color3.fromRGB(0, 0, 0)
					line.BorderSizePixel = 0
					line.Size = UDim2.new(1, 0, 0, 1)
					line.Parent = divider

					function DividerFunctions:Remove()
						divider:Destroy()
					end
					function DividerFunctions:SetVisibility(State)
						divider.Visible = State
					end

					return DividerFunctions
				end

				function SectionFunctions:Spacer()
					local SpacerFunctions = {}

					local spacer = Instance.new("Frame")
					spacer.Name = "Spacer"
					spacer.AnchorPoint = Vector2.new(0, 1)
					spacer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
					spacer.BackgroundTransparency = 1
					spacer.BorderColor3 = Color3.fromRGB(0, 0, 0)
					spacer.BorderSizePixel = 0
					spacer.Position = UDim2.fromScale(0, 1)
					spacer.Parent = section

					function SpacerFunctions:Remove()
						spacer:Destroy()
					end
					function SpacerFunctions:SetVisibility(State)
						spacer.Visible = State
					end

					return SpacerFunctions
				end

				return SectionFunctions
			end

			local function SelectCurrentTab()
				local easetime = 0.15

				if currentTabInstance then
					currentTabInstance.Parent = nil
				end

				for i, tabInfo in pairs(tabs) do
					Tween(i, TweenInfo.new(easetime, Enum.EasingStyle.Sine), {
						BackgroundTransparency = (i == tabSwitcher and 0.98 or 1)
					}):Play()

					if tabInfo.tabStroke then
						Tween(tabInfo.tabStroke, TweenInfo.new(easetime, Enum.EasingStyle.Sine), {
							Transparency = (i == tabSwitcher and 0.95 or 1)
						}):Play()
					end
					if tabInfo.switcherImage then
						Tween(tabInfo.switcherImage, TweenInfo.new(easetime, Enum.EasingStyle.Sine), {
							ImageTransparency = (i == tabSwitcher and 0.1 or 0.5)
						}):Play()
					end
					if tabInfo.switcherName then
						Tween(tabInfo.switcherName, TweenInfo.new(easetime, Enum.EasingStyle.Sine), {
							TextTransparency = (i == tabSwitcher and 0.1 or 0.5)
						}):Play()
					end
				end

				tabs[tabSwitcher].tabContent.Parent = content
				currentTabInstance = tabs[tabSwitcher].tabContent
				currentTab.Text = Settings.Name
			end

			tabSwitcher.MouseButton1Click:Connect(function()
				SelectCurrentTab()
			end)

			function TabFunctions:Select()
				SelectCurrentTab()
			end

			function TabFunctions:InsertConfigSection(Side)
				local configSection = TabFunctions:Section({ Side = "Left" })

				if isStudio then
					configSection:Label({Text = "Config system unavailable. (Environment isStudio)"})
					return "Config system unavailable." 
				end

				local inputPath = nil
				local selectedConfig = nil

				configSection:Input({
					Name = "Config Name",
					Placeholder = "Name",
					AcceptedCharacters = "All",
					Callback = function(input)
						inputPath = input
					end,
				})

				local configSelection = configSection:Dropdown({
					Name = "Select Config",
					Multi = false,
					Required = false,
					Options = MacLib:RefreshConfigList(),
					Callback = function(Value)
						selectedConfig = Value
					end,
				})

				configSection:Button({
					Name = "Create Config",
					Callback = function()
						if not inputPath or string.gsub(inputPath, " ", "") == "" then
							WindowFunctions:Notify({
								Title = "Interface",
								Description = "Config name cannot be empty."
							})
							return
						end

						local success, returned = MacLib:SaveConfig(inputPath)
						if not success then
							WindowFunctions:Notify({
								Title = "Interface",
								Description = "Unable to save config, return error: " .. returned
							})
						end

						WindowFunctions:Notify({
							Title = "Interface",
							Description = string.format("Created config %q", inputPath),
						})

						configSelection:ClearOptions()
						configSelection:InsertOptions(MacLib:RefreshConfigList())
					end,
				})

				configSection:Button({
					Name = "Load Config",
					Callback = function()
						local success, returned = MacLib:LoadConfig(configSelection.Value)
						if not success then
							WindowFunctions:Notify({
								Title = "Interface",
								Description = "Unable to load config, return error: " .. returned
							})
							return
						end

						WindowFunctions:Notify({
							Title = "Interface",
							Description = string.format("Loaded config %q", configSelection.Value),
						})
					end,
				})

				configSection:Button({
					Name = "Overwrite Config",
					Callback = function()
						local success, returned = MacLib:SaveConfig(configSelection.Value)
						if not success then
							WindowFunctions:Notify({
								Title = "Interface",
								Description = "Unable to overwrite config, return error: " .. returned
							})
							return
						end

						WindowFunctions:Notify({
							Title = "Interface",
							Description = string.format("Overwrote config %q", configSelection.Value),
						})
					end,
				})

				configSection:Button({
					Name = "Refresh Config List",
					Callback = function()
						configSelection:ClearOptions()
						configSelection:InsertOptions(MacLib:RefreshConfigList())
					end,
				})

				local autoloadLabel

				configSection:Button({
					Name = "Set as autoload",
					Callback = function()
						local name = configSelection.Value
						writefile(MacLib.Folder .. "/settings/autoload.txt", name)
						autoloadLabel:UpdateName("Autoload config: " .. name)
						WindowFunctions:Notify({
							Title = "Interface",
							Description = string.format("Set %q as autoload", name),
						})
					end,
				})

				autoloadLabel = configSection:Label({Text = "Autoload config: None"})

				if isfile(MacLib.Folder .. "/settings/autoload.txt") then
					local name = readfile(MacLib.Folder .. "/settings/autoload.txt")
					autoloadLabel:UpdateName("Autoload config: " .. name)
				end
			end

			tabs[tabSwitcher] = {
				tabContent = elements1,
				tabStroke = tabSwitcherUIStroke,
				switcherImage = tabImage,
				switcherName = tabSwitcherName,
			}

			return TabFunctions
		end

		return SectionFunctions
	end

	function WindowFunctions:Notify(Settings)
		local NotificationFunctions = {}

		local notification = Instance.new("Frame")
		notification.Name = "Notification"
		notification.AnchorPoint = Vector2.new(0.5, 0.5)
		notification.AutomaticSize = Enum.AutomaticSize.Y
		notification.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
		notification.BorderColor3 = Color3.fromRGB(0, 0, 0)
		notification.BorderSizePixel = 0
		notification.Position = UDim2.fromScale(0.5, 0.5)
		notification.Size = UDim2.fromOffset(Settings.SizeX or 250, 0)

		notification.Parent = notifications

		local notificationUIStroke = Instance.new("UIStroke")
		notificationUIStroke.Name = "NotificationUIStroke"
		notificationUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		notificationUIStroke.Color = Color3.fromRGB(255, 255, 255)
		notificationUIStroke.Transparency = 0.9
		notificationUIStroke.Parent = notification

		local notificationUICorner = Instance.new("UICorner")
		notificationUICorner.Name = "NotificationUICorner"
		notificationUICorner.CornerRadius = UDim.new(0, 10)
		notificationUICorner.Parent = notification

		local notificationUIScale = Instance.new("UIScale")
		notificationUIScale.Name = "NotificationUIScale"
		notificationUIScale.Parent = notification
		notificationUIScale.Scale = 0

		local notificationInformation = Instance.new("Frame")
		notificationInformation.Name = "NotificationInformation"
		notificationInformation.AutomaticSize = Enum.AutomaticSize.Y
		notificationInformation.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		notificationInformation.BackgroundTransparency = 1
		notificationInformation.BorderColor3 = Color3.fromRGB(0, 0, 0)
		notificationInformation.BorderSizePixel = 0
		notificationInformation.Size = UDim2.fromScale(1, 1)

		local notificationTitle = Instance.new("TextLabel")
		notificationTitle.Name = "NotificationTitle"
		notificationTitle.FontFace = Font.new(
			assets.interFont,
			Enum.FontWeight.SemiBold,
			Enum.FontStyle.Normal
		)
		notificationTitle.RichText = true
		notificationTitle.Text = Settings.Title
		notificationTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
		notificationTitle.TextSize = 13
		notificationTitle.TextTransparency = 0.2
		notificationTitle.TextTruncate = Enum.TextTruncate.SplitWord
		notificationTitle.TextXAlignment = Enum.TextXAlignment.Left
		notificationTitle.TextYAlignment = Enum.TextYAlignment.Top
		notificationTitle.AutomaticSize = Enum.AutomaticSize.XY
		notificationTitle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		notificationTitle.BackgroundTransparency = 1
		notificationTitle.BorderColor3 = Color3.fromRGB(0, 0, 0)
		notificationTitle.BorderSizePixel = 0
		notificationTitle.Size = UDim2.new(1, -12, 0, 0)

		local notificationTitleUIPadding = Instance.new("UIPadding")
		notificationTitleUIPadding.Name = "NotificationTitleUIPadding"
		notificationTitleUIPadding.PaddingRight = UDim.new(0, 25)
		notificationTitleUIPadding.Parent = notificationTitle

		notificationTitle.Parent = notificationInformation

		local notificationDescription = Instance.new("TextLabel")
		notificationDescription.Name = "NotificationDescription"
		notificationDescription.FontFace = Font.new(
			assets.interFont,
			Enum.FontWeight.Medium,
			Enum.FontStyle.Normal
		)
		notificationDescription.Text = Settings.Description
		notificationDescription.TextColor3 = Color3.fromRGB(255, 255, 255)
		notificationDescription.TextSize = 11
		notificationDescription.TextTransparency = 0.5
		notificationDescription.TextWrapped = true
		notificationDescription.RichText = true
		notificationDescription.TextXAlignment = Enum.TextXAlignment.Left
		notificationDescription.TextYAlignment = Enum.TextYAlignment.Top
		notificationDescription.AutomaticSize = Enum.AutomaticSize.XY
		notificationDescription.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		notificationDescription.BackgroundTransparency = 1
		notificationDescription.BorderColor3 = Color3.fromRGB(0, 0, 0)
		notificationDescription.BorderSizePixel = 0
		notificationDescription.Size = UDim2.new(1, -12, 0, 0)

		local notificationDescriptionUIPadding = Instance.new("UIPadding")
		notificationDescriptionUIPadding.Name = "NotificationDescriptionUIPadding"
		notificationDescriptionUIPadding.PaddingRight = UDim.new(0, 25)
		notificationDescriptionUIPadding.PaddingTop = UDim.new(0, 17)
		notificationDescriptionUIPadding.Parent = notificationDescription

		notificationDescription.Parent = notificationInformation

		local notificationUIPadding = Instance.new("UIPadding")
		notificationUIPadding.Name = "NotificationUIPadding"
		notificationUIPadding.PaddingBottom = UDim.new(0, 12)
		notificationUIPadding.PaddingLeft = UDim.new(0, 10)
		notificationUIPadding.PaddingRight = UDim.new(0, 10)
		notificationUIPadding.PaddingTop = UDim.new(0, 10)
		notificationUIPadding.Parent = notificationInformation

		notificationInformation.Parent = notification

		local notificationControls = Instance.new("Frame")
		notificationControls.Name = "NotificationControls"
		notificationControls.AutomaticSize = Enum.AutomaticSize.Y
		notificationControls.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		notificationControls.BackgroundTransparency = 1
		notificationControls.BorderColor3 = Color3.fromRGB(0, 0, 0)
		notificationControls.BorderSizePixel = 0
		notificationControls.Size = UDim2.fromScale(1, 1)

		local interactable = Instance.new("TextButton")
		interactable.Name = "Interactable"
		interactable.FontFace = Font.new(assets.interFont)
		interactable.Text = "✓"
		interactable.TextColor3 = Color3.fromRGB(255, 255, 255)
		interactable.TextSize = 17
		interactable.TextTransparency = 0.2
		interactable.AnchorPoint = Vector2.new(1, 0.5)
		interactable.AutomaticSize = Enum.AutomaticSize.XY
		interactable.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		interactable.BackgroundTransparency = 1
		interactable.BorderColor3 = Color3.fromRGB(0, 0, 0)
		interactable.BorderSizePixel = 0
		interactable.LayoutOrder = 1
		interactable.Position = UDim2.fromScale(1, 0.5)
		interactable.Parent = notificationControls

		local uIPadding = Instance.new("UIPadding")
		uIPadding.Name = "UIPadding"
		uIPadding.PaddingBottom = UDim.new(0, 6)
		uIPadding.PaddingRight = UDim.new(0, 13)
		uIPadding.PaddingTop = UDim.new(0, 6)
		uIPadding.Parent = notificationControls

		notificationControls.Parent = notification

		local tweens = {
			In = Tween(notificationUIScale, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				Scale = Settings.Scale or 1
			}),
			Out = Tween(notificationUIScale, TweenInfo.new(0.2, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out), {
				Scale = 0
			}),
		}

		local styles = {
			None = function() interactable:Destroy() end,
			Confirm = function() interactable.Text = "✓" end,
			Cancel = function() interactable.Text = "✗" end
		}

		local style = styles[Settings.Style] or function() interactable:Destroy() end
		style()

		if interactable then
			interactable.MouseButton1Click:Connect(function()
				NotificationFunctions:Cancel()
				if Settings.Callback then
					task.spawn(Settings.Callback)
				end
			end)
		end

		local AnimateNotification = task.spawn(function()
			tweens.In:Play()

			Settings.Lifetime = Settings.Lifetime or 3

			if Settings.Lifetime ~= 0 then
				task.wait(Settings.Lifetime)

				local out = tweens.Out
				out:Play()
				out.Completed:Wait()
				notification:Destroy()
			end
		end)

		function NotificationFunctions:UpdateTitle(New)
			notificationTitle.Text = New
		end

		function NotificationFunctions:UpdateDescription(New)
			notificationDescription.Text = New
		end

		function NotificationFunctions:Resize(X)
			local targ = X or 250
			notification.Size = UDim2.fromOffset(targ, 0)
		end

		function NotificationFunctions:Cancel()
			task.cancel(AnimateNotification)

			local out = tweens.Out
			out:Play()
			out.Completed:Wait()
			notification:Destroy()
		end

		return NotificationFunctions
	end

	function WindowFunctions:Dialog(Settings)
		local DialogFunctions = {}

		local dialogCanvas = Instance.new("CanvasGroup")
		dialogCanvas.Name = "DialogCanvas"
		dialogCanvas.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		dialogCanvas.BackgroundTransparency = 1
		dialogCanvas.BorderColor3 = Color3.fromRGB(0, 0, 0)
		dialogCanvas.BorderSizePixel = 0
		dialogCanvas.Size = UDim2.fromScale(1, 1)
		dialogCanvas.GroupTransparency = 1
		dialogCanvas.Parent = base

		local dialog = Instance.new("Frame")
		dialog.Name = "Dialog"
		dialog.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		dialog.BackgroundTransparency = 0.5
		dialog.BorderColor3 = Color3.fromRGB(0, 0, 0)
		dialog.BorderSizePixel = 0
		dialog.Size = UDim2.fromScale(1, 1)

		local dialogUICorner = Instance.new("UICorner")
		dialogUICorner.Name = "BaseUICorner"
		dialogUICorner.CornerRadius = UDim.new(0, 10)
		dialogUICorner.Parent = dialog

		local prompt = Instance.new("Frame")
		prompt.Name = "Prompt"
		prompt.AnchorPoint = Vector2.new(0.5, 0.5)
		prompt.AutomaticSize = Enum.AutomaticSize.Y
		prompt.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
		prompt.BorderColor3 = Color3.fromRGB(0, 0, 0)
		prompt.BorderSizePixel = 0
		prompt.Position = UDim2.fromScale(0.5, 0.5)
		prompt.Size = UDim2.fromOffset(280, 0)

		local promptUIScale = Instance.new("UIScale")
		promptUIScale.Name = "BaseUIScale"
		promptUIScale.Parent = prompt
		promptUIScale.Scale = 0.95

		local globalSettingsUIStroke = Instance.new("UIStroke")
		globalSettingsUIStroke.Name = "GlobalSettingsUIStroke"
		globalSettingsUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
		globalSettingsUIStroke.Color = Color3.fromRGB(255, 255, 255)
		globalSettingsUIStroke.Transparency = 0.9
		globalSettingsUIStroke.Parent = prompt

		local globalSettingsUICorner = Instance.new("UICorner")
		globalSettingsUICorner.Name = "GlobalSettingsUICorner"
		globalSettingsUICorner.CornerRadius = UDim.new(0, 10)
		globalSettingsUICorner.Parent = prompt

		local globalSettingsUIPadding = Instance.new("UIPadding")
		globalSettingsUIPadding.Name = "GlobalSettingsUIPadding"
		globalSettingsUIPadding.PaddingBottom = UDim.new(0, 20)
		globalSettingsUIPadding.PaddingLeft = UDim.new(0, 20)
		globalSettingsUIPadding.PaddingRight = UDim.new(0, 20)
		globalSettingsUIPadding.PaddingTop = UDim.new(0, 20)
		globalSettingsUIPadding.Parent = prompt

		local paragraph = Instance.new("Frame")
		paragraph.Name = "Paragraph"
		paragraph.AutomaticSize = Enum.AutomaticSize.Y
		paragraph.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		paragraph.BackgroundTransparency = 1
		paragraph.BorderColor3 = Color3.fromRGB(0, 0, 0)
		paragraph.BorderSizePixel = 0
		paragraph.Size = UDim2.new(1, 0, 0, 38)

		local paragraphHeader = Instance.new("TextLabel")
		paragraphHeader.Name = "ParagraphHeader"
		paragraphHeader.FontFace = Font.new(
			assets.interFont,
			Enum.FontWeight.Medium,
			Enum.FontStyle.Normal
		)
		paragraphHeader.RichText = true
		paragraphHeader.Text = Settings.Title
		paragraphHeader.TextColor3 = Color3.fromRGB(255, 255, 255)
		paragraphHeader.TextSize = 18
		paragraphHeader.TextTransparency = 0.4
		paragraphHeader.TextWrapped = true
		paragraphHeader.AutomaticSize = Enum.AutomaticSize.Y
		paragraphHeader.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		paragraphHeader.BackgroundTransparency = 1
		paragraphHeader.BorderColor3 = Color3.fromRGB(0, 0, 0)
		paragraphHeader.BorderSizePixel = 0
		paragraphHeader.Size = UDim2.fromScale(1, 0)
		paragraphHeader.Parent = paragraph

		local uIListLayout = Instance.new("UIListLayout")
		uIListLayout.Name = "UIListLayout"
		uIListLayout.Padding = UDim.new(0, 15)
		uIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
		uIListLayout.Parent = paragraph

		local paragraphBody = Instance.new("TextLabel")
		paragraphBody.Name = "ParagraphBody"
		paragraphBody.FontFace = Font.new(assets.interFont)
		paragraphBody.RichText = true
		paragraphBody.Text = Settings.Description
		paragraphBody.TextColor3 = Color3.fromRGB(255, 255, 255)
		paragraphBody.TextSize = 14
		paragraphBody.TextTransparency = 0.5
		paragraphBody.TextWrapped = true
		paragraphBody.AutomaticSize = Enum.AutomaticSize.Y
		paragraphBody.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		paragraphBody.BackgroundTransparency = 1
		paragraphBody.BorderColor3 = Color3.fromRGB(0, 0, 0)
		paragraphBody.BorderSizePixel = 0
		paragraphBody.LayoutOrder = 1
		paragraphBody.Size = UDim2.fromScale(1, 0)
		paragraphBody.Parent = paragraph

		paragraph.Parent = prompt

		local interactions = Instance.new("Frame")
		interactions.Name = "Interactions"
		interactions.AutomaticSize = Enum.AutomaticSize.Y
		interactions.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		interactions.BackgroundTransparency = 1
		interactions.BorderColor3 = Color3.fromRGB(0, 0, 0)
		interactions.BorderSizePixel = 0
		interactions.LayoutOrder = 1
		interactions.Size = UDim2.fromScale(1, 0)

		local uIListLayout1 = Instance.new("UIListLayout")
		uIListLayout1.Name = "UIListLayout"
		uIListLayout1.Padding = UDim.new(0, 10)
		uIListLayout1.SortOrder = Enum.SortOrder.LayoutOrder
		uIListLayout1.Parent = interactions

		local uIPadding = Instance.new("UIPadding")
		uIPadding.Name = "UIPadding"
		uIPadding.PaddingTop = UDim.new(0, 20)
		uIPadding.Parent = interactions

		interactions.Parent = prompt

		local uIListLayout2 = Instance.new("UIListLayout")
		uIListLayout2.Name = "UIListLayout"
		uIListLayout2.SortOrder = Enum.SortOrder.LayoutOrder
		uIListLayout2.Parent = prompt

		prompt.Parent = dialog

		dialog.Parent = dialogCanvas

		local canvasIn = Tween(dialogCanvas, TweenInfo.new(0.1, Enum.EasingStyle.Sine), { GroupTransparency = 0 })
		local canvasOut = Tween(dialogCanvas, TweenInfo.new(0.1, Enum.EasingStyle.Sine), { GroupTransparency = 1 })

		local scaleIn = Tween(promptUIScale, TweenInfo.new(0.1, Enum.EasingStyle.Sine), { Scale = 1 })
		local scaleOut = Tween(promptUIScale, TweenInfo.new(0.1, Enum.EasingStyle.Sine), { Scale = 0.95 })

		local function dialogIn()
			canvasIn:Play()
			scaleIn:Play()
			canvasIn.Completed:Wait()
			dialog.Parent = base
		end

		local function dialogOut()
			if not dialog.Parent then return end
			dialog.Parent = dialogCanvas
			canvasOut:Play()
			scaleOut:Play()
			canvasOut.Completed:Wait()
			dialogCanvas:Destroy()
		end

		for _, v in pairs(Settings.Buttons) do
			local button = Instance.new("TextButton")
			button.Name = "Button"
			button.FontFace = Font.new(assets.interFont)
			button.Text = v.Name
			button.TextColor3 = Color3.fromRGB(255, 255, 255)
			button.TextSize = 15
			button.TextTransparency = 0.5
			button.TextTruncate = Enum.TextTruncate.AtEnd
			button.AutoButtonColor = false
			button.AutomaticSize = Enum.AutomaticSize.Y
			button.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
			button.BorderColor3 = Color3.fromRGB(0, 0, 0)
			button.BorderSizePixel = 0
			button.Size = UDim2.fromScale(1, 0)

			local uIPadding1 = Instance.new("UIPadding")
			uIPadding1.Name = "UIPadding"
			uIPadding1.PaddingBottom = UDim.new(0, 9)
			uIPadding1.PaddingLeft = UDim.new(0, 10)
			uIPadding1.PaddingRight = UDim.new(0, 10)
			uIPadding1.PaddingTop = UDim.new(0, 9)
			uIPadding1.Parent = button

			local baseUICorner1 = Instance.new("UICorner")
			baseUICorner1.Name = "BaseUICorner"
			baseUICorner1.CornerRadius = UDim.new(0, 10)
			baseUICorner1.Parent = button

			button.Parent = interactions

			local TweenSettings = {
				DefaultTransparency = 0,
				DefaultTransparency2 = 0.5,
				HoverTransparency = 0.3,
				HoverTransparency2 = 0.6,

				EasingStyle = Enum.EasingStyle.Sine
			}

			local function ChangeState(State)
				if State == "Idle" then
					Tween(button, TweenInfo.new(0.2, TweenSettings.EasingStyle), {
						BackgroundTransparency = TweenSettings.DefaultTransparency,
						TextTransparency = TweenSettings.DefaultTransparency2
					}):Play()
				elseif State == "Hover" then
					Tween(button, TweenInfo.new(0.2, TweenSettings.EasingStyle), {
						BackgroundTransparency = TweenSettings.HoverTransparency,
						TextTransparency = TweenSettings.HoverTransparency2
					}):Play()
				end
			end

			button.MouseButton1Click:Connect(function()
				if dialogCanvas.GroupTransparency ~= 0 then return end
				if v.Callback then
					v.Callback()
				end

				dialogOut()
			end)

			button.MouseEnter:Connect(function()
				ChangeState("Hover")
			end)
			button.MouseLeave:Connect(function()
				ChangeState("Idle")
			end)
		end

		dialogIn()

		function DialogFunctions:UpdateTitle(New)
			paragraphHeader.Text = New
		end
		function DialogFunctions:UpdateDescription(New)
			paragraphBody.Text = New
		end

		function DialogFunctions:Cancel()
			dialogOut()
		end

		return DialogFunctions
	end

	function WindowFunctions:SetNotificationsState(State)
		notifications.Visible = State
	end

	function WindowFunctions:GetNotificationsState(State)
		return notifications.Visible
	end

	function WindowFunctions:SetState(State)
		windowState = State
		base.Visible = State
	end

	function WindowFunctions:GetState()
		return windowState
	end

	local onUnloadCallback

	function WindowFunctions:Unload()
		if onUnloadCallback then
			onUnloadCallback()  
		end
		macLib:Destroy()
		unloaded = true
	end

	function WindowFunctions.onUnloaded(callback)
		onUnloadCallback = callback
	end

	local MenuKeybind = Settings.Keybind or Enum.KeyCode.RightControl

	local function ToggleMenu()
		local state = not WindowFunctions:GetState()
		WindowFunctions:SetState(state)
		WindowFunctions:Notify({
			Title = Settings.Title,
			Description = (state and "Maximized " or "Minimized ") .. "the menu. Use " .. tostring(MenuKeybind.Name) .. " to toggle it.",
			Lifetime = 5
		})
	end

	UserInputService.InputEnded:Connect(function(inp, gpe)
		if gpe then return end
		if inp.KeyCode == MenuKeybind then
			ToggleMenu()
		end
	end)

	minimize.MouseButton1Click:Connect(ToggleMenu)
	exit.MouseButton1Click:Connect(function()
		WindowFunctions:Dialog({
			Title = Settings.Title,
			Description = "Are you sure you want to exit the menu? You will lose any unsaved configurations.",
			Buttons = {
				{
					Name = "Confirm",
					Callback = function()
						WindowFunctions:Unload()
					end,
				},
				{
					Name = "Cancel"
				}
			}
		})
	end)

	function WindowFunctions:SetKeybind(Keycode)
		MenuKeybind = Keycode
	end

	function WindowFunctions:SetAcrylicBlurState(State)
		acrylicBlur = State
		base.BackgroundTransparency = State and 0.05 or 0
	end

	function WindowFunctions:GetAcrylicBlurState()
		return acrylicBlur
	end

	local function _SetUserInfoState(State)
		if State then
			headshot.Image = (isReady and headshotImage) or "rbxassetid://0"
			username.Text = "@" .. LocalPlayer.Name
			displayName.Text = LocalPlayer.DisplayName
		else
			headshot.Image = assets.userInfoBlurred
			local nameLength = #LocalPlayer.Name
			local displayNameLength = #LocalPlayer.DisplayName
			username.Text = "@" .. string.rep(".", nameLength)
			displayName.Text = string.rep(".", displayNameLength)
		end
	end

	local showUserInfo
	if Settings.ShowUserInfo ~= nil then
		showUserInfo = Settings.ShowUserInfo
	else
		showUserInfo = true
	end

	_SetUserInfoState(showUserInfo)

	function WindowFunctions:SetUserInfoState(State)
		_SetUserInfoState(State)
	end
	function WindowFunctions:GetUserInfoState(State)
		return showUserInfo
	end

	function WindowFunctions:SetSize(Size)
		base.Size = Size
	end
	function WindowFunctions:GetSize(Size)
		return base.Size
	end

	function WindowFunctions:SetScale(Scale)
		baseUIScale.Scale = Scale
	end
	function WindowFunctions:GetScale()
		return baseUIScale.Scale
	end

	local ClassParser = {
		["Toggle"] = {
			Save = function(Flag, data)
				return {
					type = "Toggle", 
					flag = Flag, 
					state = data.State or false
				}
			end,
			Load = function(Flag, data)
				if MacLib.Options[Flag] and data.state then
					MacLib.Options[Flag]:UpdateState(data.state)
				end
			end
		},
		["Slider"] = {
			Save = function(Flag, data)
				return {
					type = "Slider", 
					flag = Flag, 
					value = (data.Value and tostring(data.Value)) or false
				}
			end,
			Load = function(Flag, data)
				if MacLib.Options[Flag] and data.value then
					MacLib.Options[Flag]:UpdateValue(data.value)
				end
			end
		},
		["Input"] = {
			Save = function(Flag, data)
				return {
					type = "Input", 
					flag = Flag, 
					text = data.Text
				}
			end,
			Load = function(Flag, data)
				if MacLib.Options[Flag] and data.text and type(data.text) == "string" then
					MacLib.Options[Flag]:UpdateText(data.text)
				end
			end
		},
		["Keybind"] = {
			Save = function(Flag, data)
				return {
					type = "Keybind", 
					flag = Flag, 
					bind = (typeof(data.Bind) == "EnumItem" and data.Bind.Name) or nil
				}
			end,
			Load = function(Flag, data)
				if MacLib.Options[Flag] and data.bind then
					MacLib.Options[Flag]:Bind(Enum.KeyCode[data.bind])
				end
			end
		},
		["Dropdown"] = {
			Save = function(Flag, data)
				return {
					type = "Dropdown", 
					flag = Flag, 
					value = data.Value
				}
			end,
			Load = function(Flag, data)
				if MacLib.Options[Flag] and data.value then
					MacLib.Options[Flag]:UpdateSelection(data.value)
				end
			end
		},
		["Colorpicker"] = {
			Save = function(Flag, data)
				local function Color3ToHex(color)
					return string.format("#%02X%02X%02X", math.floor(color.R * 255), math.floor(color.G * 255), math.floor(color.B * 255))
				end

				return {
					type = "Colorpicker", 
					flag = Flag, 
					color = Color3ToHex(data.Color) or nil,
					alpha = data.Alpha
				}
			end,
			Load = function(Flag, data)
				local function HexToColor3(hex)
					local r = tonumber(hex:sub(2, 3), 16) / 255
					local g = tonumber(hex:sub(4, 5), 16) / 255
					local b = tonumber(hex:sub(6, 7), 16) / 255
					return Color3.new(r, g, b)
				end

				if MacLib.Options[Flag] and data.color then
					MacLib.Options[Flag]:SetColor(HexToColor3(data.color)) 
					if data.alpha then
						MacLib.Options[Flag]:SetAlpha(data.alpha)
					end
				end
			end
		}
	}

	local function BuildFolderTree()
		if isStudio or not (isfolder and makefolder) then return "Config system unavailable." end

		local paths = {
			MacLib.Folder,
			MacLib.Folder .. "/settings"
		}

		for i = 1, #paths do
			local str = paths[i]
			if not isfolder(str) then
				makefolder(str)
			end
		end
	end

	function MacLib:LoadAutoLoadConfig()
		if isStudio or not (isfile and readfile) then return "Config system unavailable." end

		if isfile(MacLib.Folder .. "/settings/autoload.txt") then
			local name = readfile(MacLib.Folder .. "/settings/autoload.txt")

			local suc, err = MacLib:LoadConfig(name)
			if not suc then
				WindowFunctions:Notify({
					Title = "Interface",
					Description = "Error loading autoload config: " .. err
				})
			end

			WindowFunctions:Notify({
				Title = "Interface",
				Description = string.format("Autoloaded config: %q", name),
			})
		end
	end

	function MacLib:SetFolder(Folder)
		if isStudio then return "Config system unavailable." end

		MacLib.Folder = Folder;
		BuildFolderTree()
	end

	function MacLib:SaveConfig(Path)
		if isStudio or not writefile then return "Config system unavailable." end

		if (not Path) then
			return false, "Please select a config file."
		end

		local fullPath = MacLib.Folder .. "/settings/" .. Path .. ".json"

		local data = {
			objects = {}
		}

		for flag, option in next, MacLib.Options do
			if not ClassParser[option.Class] then continue end
			if option.IgnoreConfig then continue end

			table.insert(data.objects, ClassParser[option.Class].Save(flag, option))
		end	

		local success, encoded = pcall(HttpService.JSONEncode, HttpService, data)
		if not success then
			return false, "Unable to encode into JSON data"
		end

		writefile(fullPath, encoded)
		return true
	end

	function MacLib:LoadConfig(Path)
		if isStudio or not (isfile and readfile) then return "Config system unavailable." end

		if (not Path) then
			return false, "Please select a config file."
		end

		local file = MacLib.Folder .. "/settings/" .. Path .. ".json"
		if not isfile(file) then return false, "Invalid file" end

		local success, decoded = pcall(HttpService.JSONDecode, HttpService, readfile(file))
		if not success then return false, "Unable to decode JSON data." end

		for _, option in next, decoded.objects do
			if ClassParser[option.type] then
				task.spawn(function() 
					ClassParser[option.type].Load(option.flag, option) 
				end)
			end
		end

		return true
	end

	function MacLib:RefreshConfigList()
		if isStudio or not (isfolder and listfiles) then return "Config system unavailable." end

		local list = (isfolder(MacLib.Folder) and isfolder(MacLib.Folder .. "/settings")) and listfiles(MacLib.Folder .. "/settings") or {}

		local out = {}
		for i = 1, #list do
			local file = list[i]
			if file:sub(-5) == ".json" then
				local pos = file:find(".json", 1, true)
				local start = pos

				local char = file:sub(pos, pos)
				while char ~= "/" and char ~= "\\" and char ~= "" do
					pos = pos - 1
					char = file:sub(pos, pos)
				end

				if char == "/" or char == "\\" then
					local name = file:sub(pos + 1, start - 1)
					if name ~= "options" then
						table.insert(out, name)
					end
				end
			end
		end

		return out
	end

	macLib.Enabled = false

	local assetList = {}
	for _, assetId in pairs(assets) do
		table.insert(assetList, assetId)
	end

	ContentProvider:PreloadAsync(assetList)
	macLib.Enabled = true
	windowState = true

	return WindowFunctions
end

function MacLib:Demo()
	local Window = MacLib:Window({
		Title = "Maclib Demo",
		Subtitle = "This is a subtitle.",
		Size = UDim2.fromOffset(868, 650),
		DragStyle = 1,
		DisabledWindowControls = {},
		ShowUserInfo = true,
		Keybind = Enum.KeyCode.RightControl,
		AcrylicBlur = true,
	})

	local globalSettings = {
		UIBlurToggle = Window:GlobalSetting({
			Name = "UI Blur",
			Default = Window:GetAcrylicBlurState(),
			Callback = function(bool)
				Window:SetAcrylicBlurState(bool)
				Window:Notify({
					Title = Window.Settings.Title,
					Description = (bool and "Enabled" or "Disabled") .. " UI Blur",
					Lifetime = 5
				})
			end,
		}),
		NotificationToggler = Window:GlobalSetting({
			Name = "Notifications",
			Default = Window:GetNotificationsState(),
			Callback = function(bool)
				Window:SetNotificationsState(bool)
				Window:Notify({
					Title = Window.Settings.Title,
					Description = (bool and "Enabled" or "Disabled") .. " Notifications",
					Lifetime = 5
				})
			end,
		}),
		ShowUserInfo = Window:GlobalSetting({
			Name = "Show User Info",
			Default = Window:GetUserInfoState(),
			Callback = function(bool)
				Window:SetUserInfoState(bool)
				Window:Notify({
					Title = Window.Settings.Title,
					Description = (bool and "Showing" or "Redacted") .. " User Info",
					Lifetime = 5
				})
			end,
		})
	}

	local tabGroups = {
		TabGroup1 = Window:TabGroup()
	}

	local tabs = {
		Main = tabGroups.TabGroup1:Tab({ Name = "Demo", Image = "rbxassetid://18821914323" }),
		Settings = tabGroups.TabGroup1:Tab({ Name = "Settings", Image = "rbxassetid://10734950309" })
	}

	local sections = {
		MainSection1 = tabs.Main:Section({ Side = "Left" }),
	}

	sections.MainSection1:Header({
		Name = "Header #1"
	})

	sections.MainSection1:Button({
		Name = "Button",
		Callback = function()
			Window:Dialog({
				Title = Window.Settings.Title,
				Description = "Lorem ipsum odor amet, consectetuer adipiscing elit. Eros vestibulum aliquet mattis, ex platea nunc.",
				Buttons = {
					{
						Name = "Confirm",
						Callback = function()
							print("Confirmed!")
						end,
					},
					{
						Name = "Cancel"
					}
				}
			})
		end,
	})

	sections.MainSection1:Input({
		Name = "Input",
		Placeholder = "Input",
		AcceptedCharacters = "All",
		Callback = function(input)
			Window:Notify({
				Title = Window.Settings.Title,
				Description = "Successfully set input to " .. input
			})
		end,
		onChanged = function(input)
			print("Input is now " .. input)
		end,
	}, "Input")

	sections.MainSection1:Slider({
		Name = "Slider",
		Default = 50,
		Minimum = 0,
		Maximum = 100,
		DisplayMethod = "Percent",
		Precision = 0,
		Callback = function(Value)
			print("Changed to ".. Value)
		end
	}, "Slider")

	sections.MainSection1:Toggle({
		Name = "Toggle",
		Default = false,
		Callback = function(value)
			Window:Notify({
				Title = Window.Settings.Title,
				Description = (value and "Enabled " or "Disabled ") .. "Toggle"
			})
		end,
	}, "Toggle")

	sections.MainSection1:Keybind({
		Name = "Keybind",
		Blacklist = false,
		Callback = function(binded)
			Window:Notify({
				Title = "Demo Window",
				Description = "Pressed keybind - "..tostring(binded.Name),
				Lifetime = 3
			})
		end,
		onBinded = function(bind)
			Window:Notify({
				Title = "Demo Window",
				Description = "Successfully Binded Keybind to - "..tostring(bind.Name),
				Lifetime = 3
			})
		end,
	}, "Keybind")

	sections.MainSection1:Colorpicker({
		Name = "Colorpicker",
		Default = Color3.fromRGB(0, 255, 255),
		Callback = function(color)
			print("Color: ", color)
		end,
	}, "Colorpicker")

	local alphaColorPicker = sections.MainSection1:Colorpicker({
		Name = "Transparency Colorpicker",
		Default = Color3.fromRGB(255,0,0),
		Alpha = 0,
		Callback = function(color, alpha)
			print("Color: ", color, " Alpha: ", alpha)
		end,
	}, "TransparencyColorpicker")

	local rainbowActive
	local rainbowConnection
	local hue = 0

	sections.MainSection1:Toggle({
		Name = "Rainbow",
		Default = false,
		Callback = function(value)
			rainbowActive = value

			if rainbowActive then
				rainbowConnection = game:GetService("RunService").RenderStepped:Connect(function(deltaTime)
					hue = (hue + deltaTime * 0.1) % 1
					alphaColorPicker:SetColor(Color3.fromHSV(hue, 1, 1))
				end)
			elseif rainbowConnection then
				rainbowConnection:Disconnect()
				rainbowConnection = nil
			end
		end,
	}, "RainbowToggle")

	local optionTable = {
		"Apple",
		"Banana",
		"Orange",
		"Grapes",
		"Pineapple",
		"Mango",
		"Strawberry",
		"Blueberry",
		"Watermelon",
		"Peach"
	}

	local Dropdown = sections.MainSection1:Dropdown({
		Name = "Dropdown",
		Multi = false,
		Required = true,
		Options = optionTable,
		Default = 1,
		Callback = function(Value)
			print("Dropdown changed: ".. Value)
		end,
	}, "Dropdown")

	local MultiDropdown = sections.MainSection1:Dropdown({
		Name = "Multi Dropdown",
		Search = true,
		Multi = true,
		Required = false,
		Options = optionTable,
		Default = {"Apple", "Orange"},
		Callback = function(Value)
			local Values = {}
			for Value, State in next, Value do
				table.insert(Values, Value)
			end
			print("Mutlidropdown changed:", table.concat(Values, ", "))
		end,
	}, "MultiDropdown")

	sections.MainSection1:Button({
		Name = "Update Selection",
		Callback = function()
			Dropdown:UpdateSelection("Grapes")
			MultiDropdown:UpdateSelection({"Banana", "Pineapple"})
		end,
	})

	sections.MainSection1:Divider()

	sections.MainSection1:Header({
		Text = "Header #2"
	})

	sections.MainSection1:Paragraph({
		Header = "Paragraph",
		Body = "Paragraph body. Lorem ipsum odor amet, consectetuer adipiscing elit. Morbi tempus netus aliquet per velit est gravida."
	})

	sections.MainSection1:Label({
		Text = "Label. Lorem ipsum odor amet, consectetuer adipiscing elit."
	})

	sections.MainSection1:SubLabel({
		Text = "Sub-Label. Lorem ipsum odor amet, consectetuer adipiscing elit."
	})

	MacLib:SetFolder("Maclib")
	tabs.Settings:InsertConfigSection("Left")

	Window.onUnloaded(function()
		print("Unloaded!")
	end)

	tabs.Main:Select()
	MacLib:LoadAutoLoadConfig()
end

return MacLib
end)()

local uiRefs = {
    modeDrops = {},
    langDrops = {},
    mineLoadoutDrops = {},
    mobLoadoutDrops = {},
    startButtons = {},
    statusLabels = {},
    optionCache = {},
    loc = {},
}
local uiSyncing = true
local unloading = false
statusLabel = uiRefs.statusLabels

local function addLoc(obj, kind, key, bodyKey)
    uiRefs.loc[#uiRefs.loc + 1] = { obj = obj, kind = kind, key = key, bodyKey = bodyKey }
    return obj
end

local function addUnique(list, seen, name)
    if type(name) == "string" and name ~= "" and not seen[name] then
        seen[name] = true
        list[#list + 1] = name
    end
end

local function buildZoneOptions()
    local names, seen = {}, {}
    for _, n in ipairs(zoneNameList()) do addUnique(names, seen, n) end
    for n in pairs(selectedAreas) do addUnique(names, seen, n) end
    table.sort(names)
    return names
end

local function buildMobZoneOptions()
    local names, seen = {}, {}
    for _, n in ipairs(zoneNameList()) do addUnique(names, seen, n) end
    for n in pairs(selectedMobAreas) do addUnique(names, seen, n) end
    table.sort(names)
    return names
end

local function buildMobOptions()
    local groups = groupMonsters()
    local names, seen = {}, {}
    for name in pairs(groups) do addUnique(names, seen, name) end
    for _, name in ipairs(WIKI_MOBS) do
        local base = mobBaseName(name)
        if base ~= "" then addUnique(names, seen, base) end
    end
    for name in pairs(selectedMobs) do addUnique(names, seen, name) end
    table.sort(names)
    return names
end

local function buildOreOptions()
    collectOres()
    local keyToDisplay, keys = {}, {}
    local function regName(n)
        local d = cleanOreName(n)
        local k = oreNameKey(d)
        if k ~= "" and not keyToDisplay[k] then
            keyToDisplay[k] = d
            keys[#keys + 1] = d
        end
    end
    for name in pairs(seenOres) do regName(name) end
    if next(seenOres) == nil then
        for _, name in ipairs(WIKI_ORES) do regName(name) end
    end
    for name in pairs(selectedOres) do regName(name) end
    table.sort(keys)
    return keys
end

local function buildForgeOreOptions()
    local names = buildOreOptions()
    local seen = {}
    for _, n in ipairs(names) do seen[oreNameKey(n)] = true end
    pcall(function()
        for _, it in ipairs(stash.read()) do
            if it.name then
                local d = cleanOreName(it.name)
                local k = oreNameKey(d)
                if k ~= "" and not seen[k] then
                    seen[k] = true
                    names[#names + 1] = d
                end
            end
        end
    end)
    if Addons.forge and Addons.forge.getSelectedOres then
        local ok, sel = pcall(Addons.forge.getSelectedOres)
        if ok and type(sel) == "table" then
            for _, n in ipairs(sel) do
                local d = cleanOreName(n)
                local k = oreNameKey(d)
                if k ~= "" and not seen[k] then
                    seen[k] = true
                    names[#names + 1] = d
                end
            end
        end
    end
    table.sort(names)
    return names
end

local function buildSkipOptions()
    collectRockNames()
    local names, seen = {}, {}
    local function regName(n)
        local d = cleanOreName(n)
        local k = rockNameKey(d)
        if k ~= "" and not seen[k] then
            seen[k] = true
            names[#names + 1] = d
        end
    end
    for name in pairs(seenRockNames) do regName(name) end
    local _, islandNum = currentIsland()
    for _, name in ipairs(WIKI_ROCKS[islandNum] or {}) do regName(name) end
    for name in pairs(selectedSkipRocks) do regName(name) end
    table.sort(names)
    return names
end

local function buildRarityOptions()
    collectSellItems()
    local names, seen = {}, {}
    for name in pairs(seenSellRarities) do addUnique(names, seen, name) end
    for name in pairs(selectedSellRarities) do addUnique(names, seen, name) end
    table.sort(names)
    return names
end

local function pickSelected(options, pred)
    local out = {}
    for _, name in ipairs(options) do
        if pred(name) then out[#out + 1] = name end
    end
    return out
end

local function loadoutNoneLabel()
    return L("loadoutNone")
end

local function loadoutOptions()
    local out = { loadoutNoneLabel() }
    for n = 1, 6 do out[#out + 1] = "Loadout " .. n end
    return out
end

local function loadoutOptionFor(n)
    n = tonumber(n) or 0
    if n <= 0 then return loadoutNoneLabel() end
    return "Loadout " .. math.clamp(math.floor(n), 1, 6)
end

local function loadoutFromOption(value)
    if value == loadoutNoneLabel() then return 0 end
    return tonumber(tostring(value):match("(%d+)")) or 0
end

local function modeOptions()
    return { L("valMine"), L("valMob") }
end

local function syncDropdownOptions(drop, options)
    local cache = uiRefs.optionCache[drop]
    local same = cache ~= nil and #cache == #options
    if same then
        for i = 1, #options do
            if cache[i] ~= options[i] then same = false; break end
        end
    end
    if not same then
        drop:ClearOptions()
        drop:InsertOptions(options)
        uiRefs.optionCache[drop] = options
    end
end

local function switchMode(newMode)
    if CFG.mode == newMode then return end
    if CFG.mining then stopMining() end
    CFG.mode = newMode
    setStatus(L("idle"))
    if refreshUI then refreshUI() else saveConfig() end
end

local function makeMulti(section, nameKey, kind)
    local drop = section:Dropdown({
        Name = L(nameKey),
        Search = true,
        Multi = true,
        Required = false,
        Options = {},
        Callback = function(sel)
            if uiSyncing then return end
            if type(sel) ~= "table" then sel = {} end
            if kind == "zone" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                selectedAreas = news
                lastScan = 0
            elseif kind == "mob" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                selectedMobs = news
            elseif kind == "mobzone" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                selectedMobAreas = news
                mobZonePtsAt = -math.huge
            elseif kind == "ore" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                selectedOres = news
                clearRockSkips()
                lastScan = 0
            elseif kind == "skip" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                selectedSkipRocks = news
                clearRockSkips()
                lastScan = 0
            elseif kind == "rarity" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                selectedSellRarities = news
            elseif kind == "forgeOre" then
                local news = {}
                for name in pairs(sel) do news[name] = true end
                if Addons.forge and Addons.forge.setSelectedOres then
                    pcall(Addons.forge.setSelectedOres, news)
                end
            end
            refreshUI()
        end,
    })
    addLoc(drop, "Dropdown", nameKey)
    return drop
end

local function makeSingle(section, nameKey, callback)
    local drop = section:Dropdown({
        Name = L(nameKey),
        Search = false,
        Multi = false,
        Required = true,
        Options = {},
        Callback = function(value)
            if uiSyncing then return end
            callback(value)
        end,
    })
    addLoc(drop, "Dropdown", nameKey)
    return drop
end

local function makeToggle(section, nameKey, defaultState, callback)
    local t = section:Toggle({
        Name = L(nameKey),
        Default = defaultState and true or false,
        Callback = function(value)
            if uiSyncing then return end
            callback(value and true or false)
        end,
    })
    addLoc(t, "Toggle", nameKey)
    return t
end

local function makeNumberInput(section, nameKey, defaultText, minv, maxv, callback)
    local inp
    inp = section:Input({
        Name = L(nameKey),
        Placeholder = "0",
        AcceptedCharacters = function(v) return (tostring(v):gsub("%D", "")) end,
        Default = tostring(defaultText),
        Callback = function(text)
            if uiSyncing then return end
            local n = tonumber(text) or minv
            local v = math.clamp(math.floor(n), minv, maxv)
            callback(v)
            local fixed = tostring(v)
            if text ~= fixed and inp then
                inp:UpdateText(fixed, true)
            end
            saveConfig()
        end,
    })
    addLoc(inp, "Input", nameKey)
    return inp
end

local function addDesc(section, key, bodyKey)
    local p = section:Paragraph({ Header = L(key), Body = L(bodyKey) })
    addLoc(p, "Paragraph", key, bodyKey)
    return p
end

local win
win = MacLib:Window({
    Title = L("title"),
    Subtitle = L("tabRockDesc"),
    Size = UDim2.fromOffset(880, 640),
    DragStyle = 1,
    DisabledWindowControls = {},
    ShowUserInfo = false,
    Keybind = Enum.KeyCode.RightControl,
    AcrylicBlur = true,
})
mainFrame = {
    Unload = function()
        if unloading then return end
        unloading = true
        pcall(function() win:Unload() end)
    end,
    SetState = function(_, state)
        pcall(function() win:SetState(state) end)
    end,
    GetState = function()
        local ok, st = pcall(function() return win:GetState() end)
        return ok and st or true
    end,
}
win.onUnloaded(function()
    if unloading then return end
    unloading = true
    if Addons.ms then pcall(Addons.ms.stop) end
end)

-- ปรับขนาดหน้าต่างให้เหลือ 4.25/10 (42.5%) ของหน้าจอ และอัปเดตตามขนาดจอ
local WINDOW_SCREEN_FRACTION = 0.425
local function fitWindowToScreen()
    local cam = workspace.CurrentCamera
    local vp = cam and cam.ViewportSize or Vector2.new(1920, 1080)
    if not vp or vp.X <= 0 or vp.Y <= 0 then return end
    local okSize, baseUDim = pcall(function() return win:GetSize() end)
    local baseW = (okSize and baseUDim and baseUDim.X.Offset > 0) and baseUDim.X.Offset or 880
    local baseH = (okSize and baseUDim and baseUDim.Y.Offset > 0) and baseUDim.Y.Offset or 640
    local scale = math.min((vp.X * WINDOW_SCREEN_FRACTION) / baseW, (vp.Y * WINDOW_SCREEN_FRACTION) / baseH)
    scale = math.clamp(scale, 0.2, 2)
    pcall(function() win:SetScale(scale) end)
end
fitWindowToScreen()
task.spawn(function()
    local cam = workspace.CurrentCamera
    if cam then
        cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
            task.defer(fitWindowToScreen)
        end)
    end
end)

local tabGroup = win:TabGroup()
local tabRock = tabGroup:Tab({ Name = L("tabRock"), Image = "rbxassetid://18821914323" })
local tabMob = tabGroup:Tab({ Name = L("tabMonster"), Image = "rbxassetid://10734950309" })
local tabAddons = tabGroup:Tab({ Name = "Addons", Image = "rbxassetid://18865373378" })

-- Right side: mode, start/stop, status, language
local function buildRightSection(section)
    local modeDesc = section:Paragraph({ Header = L("cardMode"), Body = L("cardModeDesc") })
    addLoc(modeDesc, "Paragraph", "cardMode", "cardModeDesc")
    local modeDrop = makeSingle(section, "cardMode", function(value)
        switchMode(value == L("valMob") and "mob" or "mine")
    end)
    uiRefs.modeDrops[#uiRefs.modeDrops + 1] = modeDrop
    local btn = section:Button({
        Name = L("start"),
        Callback = function()
            if CFG.mining then stopMining() else startMining() end
        end,
    })
    uiRefs.startButtons[#uiRefs.startButtons + 1] = btn
    local lab = section:Label({ Text = L("idle") })
    uiRefs.statusLabels[#uiRefs.statusLabels + 1] = lab
    statusLabel[#statusLabel + 1] = lab
    section:Divider()
    local langDrop = makeSingle(section, "cardLang", function(value)
        CFG.lang = (value == "English") and "EN" or "TH"
        refreshUI()
    end)
    uiRefs.langDrops[#uiRefs.langDrops + 1] = langDrop
end

-- Farm Rock tab
local rockL = tabRock:Section({ Side = "Left" })
local rockR = tabRock:Section({ Side = "Right" })
local rockHeader = rockL:Header({ Name = L("tabRock") })
addLoc(rockHeader, "Header", "tabRock")
local rockDescLab = rockL:Label({ Text = L("tabRockDesc") })
addLoc(rockDescLab, "Label", "tabRockDesc")

addDesc(rockL, "cardZone", "cardZoneDesc")
local zoneDrop = makeMulti(rockL, "cardZone", "zone")

addDesc(rockL, "cardOre", "cardOreDesc")
local oreDrop = makeMulti(rockL, "cardOre", "ore")

addDesc(rockL, "cardSkip", "cardSkipDesc")
local skipDrop = makeMulti(rockL, "cardSkip", "skip")

addDesc(rockL, "cardMineLoadout", "cardMineLoadoutDesc")
local mineLoadoutDrop = makeSingle(rockL, "cardMineLoadout", function(value)
    CFG.mineLoadout = math.clamp(math.floor(loadoutFromOption(value)), 0, 6)
    saveConfig()
end)
uiRefs.mineLoadoutDrops[#uiRefs.mineLoadoutDrops + 1] = mineLoadoutDrop

addDesc(rockL, "cardSell", "cardSellDesc")
local sellToggle = makeToggle(rockL, "cardSell", CFG.autoSell, function(value)
    CFG.autoSell = value
    saveConfig()
    if value then
        lastSellOres = 0
        print(("[ForgeMS][AutoSell] ON (timer=%ds)"):format(CFG.sellInterval))
    else
        print("[ForgeMS][AutoSell] OFF")
    end
end)
uiRefs.autoSell = sellToggle

local sellNowBtn = rockL:Button({
    Name = L("sellNowBtn"),
    Callback = function()
        task.spawn(function()
            print("[ForgeMS][SellManual] manual sell triggered")
            trySellOres(true)
        end)
    end,
})
addLoc(sellNowBtn, "Button", "sellNowBtn")

addDesc(rockL, "cardSellEssence", "cardSellEssenceDesc")
local essenceToggle = makeToggle(rockL, "cardSellEssence", CFG.sellEssence, function(value)
    CFG.sellEssence = value
    saveConfig()
end)
uiRefs.sellEssence = essenceToggle

addDesc(rockL, "cardSellRune", "cardSellRuneDesc")
local runeToggle = makeToggle(rockL, "cardSellRune", CFG.sellRune, function(value)
    CFG.sellRune = value
    saveConfig()
end)
uiRefs.sellRune = runeToggle

addDesc(rockL, "cardRarity", "cardRarityDesc")
local rarityDrop = makeMulti(rockL, "cardRarity", "rarity")

addDesc(rockL, "cardKeep", "cardKeepDesc")
local keepInput = makeNumberInput(rockL, "cardKeep", CFG.keepOre, 0, 999999, function(v)
    CFG.keepOre = v
end)
uiRefs.keepOre = keepInput

addDesc(rockL, "cardSellTimer", "cardSellTimerDesc")
local sellTimerSlider = rockL:Slider({
    Name = L("cardSellTimer"),
    Default = math.clamp(math.floor(tonumber(CFG.sellInterval) or 60), 1, 180),
    Minimum = 1,
    Maximum = 180,
    DisplayMethod = "Value",
    Precision = 0,
    Callback = function(value)
        if uiSyncing then return end
        CFG.sellInterval = math.clamp(math.floor(tonumber(value) or CFG.sellInterval), 1, 180)
        saveConfig()
    end,
})
uiRefs.sellInterval = sellTimerSlider

addDesc(rockL, "cardCrit", "cardCritDesc")
local critToggle = makeToggle(rockL, "cardCrit", CFG.hitCrit, function(value)
    CFG.hitCrit = value
    if not value then critFn = nil end
    saveConfig()
end)
uiRefs.hitCrit = critToggle

addDesc(rockL, "cardSpeed", "cardSpeedDesc")
local speedSlider = rockL:Slider({
    Name = L("cardSpeed"),
    Default = CFG.tweenSpeed,
    Minimum = 1,
    Maximum = 100,
    DisplayMethod = "Value",
    Precision = 0,
    Callback = function(value)
        if uiSyncing then return end
        CFG.tweenSpeed = math.clamp(math.floor(tonumber(value) or CFG.tweenSpeed), 1, 100)
        saveConfig()
    end,
})
uiRefs.tweenSpeed = speedSlider

uiRefs.zoneDrop = zoneDrop
uiRefs.oreDrop = oreDrop
uiRefs.skipDrop = skipDrop
uiRefs.rarityDrop = rarityDrop

buildRightSection(rockR)

-- Farm Monster tab
local mobL = tabMob:Section({ Side = "Left" })
local mobR = tabMob:Section({ Side = "Right" })
local mobHeader = mobL:Header({ Name = L("tabMonster") })
addLoc(mobHeader, "Header", "tabMonster")
local mobDescLab = mobL:Label({ Text = L("tabMonsterDesc") })
addLoc(mobDescLab, "Label", "tabMonsterDesc")

addDesc(mobL, "cardMob", "cardMobDesc")
local mobDrop = makeMulti(mobL, "cardMob", "mob")

addDesc(mobL, "cardMobZone", "cardMobZoneDesc")
local mobZoneDrop = makeMulti(mobL, "cardMobZone", "mobzone")

addDesc(mobL, "cardMobLoadout", "cardMobLoadoutDesc")
local mobLoadoutDrop = makeSingle(mobL, "cardMobLoadout", function(value)
    CFG.mobLoadout = math.clamp(math.floor(loadoutFromOption(value)), 0, 6)
    saveConfig()
end)
uiRefs.mobLoadoutDrops[#uiRefs.mobLoadoutDrops + 1] = mobLoadoutDrop

uiRefs.mobDrop = mobDrop
uiRefs.mobZoneDrop = mobZoneDrop

buildRightSection(mobR)

-- Addons tab
local addL = tabAddons:Section({ Side = "Left" })
local addR = tabAddons:Section({ Side = "Right" })
local hdrCombat = addL:Header({ Name = L("grpCombat") })
addLoc(hdrCombat, "Header", "grpCombat")

addDesc(addL, "cardParry", "cardParryDesc")
local parryToggle = makeToggle(addL, "cardParry", CFG.autoParry, function(value)
    CFG.autoParry = value
    if Addons.parry and Addons.parry.setEnabled then pcall(Addons.parry.setEnabled, CFG.autoParry) end
    saveConfig()
end)
uiRefs.autoParry = parryToggle

addDesc(addL, "cardParryDelay", "cardParryDelayDesc")
local parryDelayInput = makeNumberInput(addL, "cardParryDelay", CFG.parryDelayMs, 0, 2000, function(v)
    CFG.parryDelayMs = v
    if Addons.parry and Addons.parry.setDelay then pcall(Addons.parry.setDelay, CFG.parryDelayMs) end
end)
uiRefs.parryDelayMs = parryDelayInput

addDesc(addL, "cardComet", "cardCometDesc")
local cometToggle = makeToggle(addL, "cardComet", CFG.autoComet, function(value)
    CFG.autoComet = value
    if Addons.comet and Addons.comet.setEnabled then pcall(Addons.comet.setEnabled, CFG.autoComet) end
    saveConfig()
end)
uiRefs.autoComet = cometToggle

addDesc(addL, "cardCometDelay", "cardCometDelayDesc")
local cometDelayInput = makeNumberInput(addL, "cardCometDelay", CFG.cometDelayMs, 80, 2000, function(v)
    CFG.cometDelayMs = v
    if Addons.comet and Addons.comet.setHitDelay then pcall(Addons.comet.setHitDelay, CFG.cometDelayMs) end
end)
uiRefs.cometDelayMs = cometDelayInput

local hdrBoss = addL:Header({ Name = L("grpBoss") })
addLoc(hdrBoss, "Header", "grpBoss")

addDesc(addL, "cardBoss", "cardBossDesc")
local bossToggle = makeToggle(addL, "cardBoss", CFG.autoBoss, function(value)
    CFG.autoBoss = value
    if Addons.boss and Addons.boss.setEnabled then pcall(Addons.boss.setEnabled, CFG.autoBoss) end
    saveConfig()
end)
uiRefs.autoBoss = bossToggle

addDesc(addL, "cardBossTier", "cardBossTierDesc")
local bossTierInput = makeNumberInput(addL, "cardBossTier", CFG.bossTier, 1, 4, function(v)
    CFG.bossTier = v
    if Addons.boss and Addons.boss.setTier then pcall(Addons.boss.setTier, CFG.bossTier) end
end)
uiRefs.bossTier = bossTierInput

addDesc(addL, "cardBossCd", "cardBossCdDesc")
local bossCdInput = makeNumberInput(addL, "cardBossCd", CFG.bossCooldown, 600, 3600, function(v)
    CFG.bossCooldown = v
    if Addons.boss and Addons.boss.setCooldownWait then pcall(Addons.boss.setCooldownWait, CFG.bossCooldown) end
end)
uiRefs.bossCooldown = bossCdInput

local hdrPotion = addL:Header({ Name = L("grpPotion") })
addLoc(hdrPotion, "Header", "grpPotion")

addDesc(addL, "cardPotion", "cardPotionDesc")
local potionToggle = makeToggle(addL, "cardPotion", CFG.autoPotion, function(value)
    CFG.autoPotion = value
    if Addons.potion and Addons.potion.setEnabled then pcall(Addons.potion.setEnabled, CFG.autoPotion) end
    saveConfig()
end)
uiRefs.autoPotion = potionToggle

addDesc(addL, "cardPotionInterval", "cardPotionIntervalDesc")
local potionIntervalInput = makeNumberInput(addL, "cardPotionInterval", CFG.potionIntervalMin, 1, 5, function(v)
    CFG.potionIntervalMin = v
    if Addons.potion and Addons.potion.setInterval then pcall(Addons.potion.setInterval, CFG.potionIntervalMin) end
end)
uiRefs.potionIntervalMin = potionIntervalInput

addDesc(addL, "cardPotionBuy", "cardPotionBuyDesc")
local potionBuyInput = makeNumberInput(addL, "cardPotionBuy", CFG.potionBuyCount, 1, 10, function(v)
    CFG.potionBuyCount = v
    if Addons.potion and Addons.potion.setBuyCount then pcall(Addons.potion.setBuyCount, CFG.potionBuyCount) end
end)
uiRefs.potionBuyCount = potionBuyInput

local hdrForge = addR:Header({ Name = L("grpForge") })
addLoc(hdrForge, "Header", "grpForge")

addDesc(addR, "cardForge", "cardForgeDesc")
local forgeToggle = makeToggle(addR, "cardForge", CFG.autoForge, function(value)
    CFG.autoForge = value
    if Addons.forge and Addons.forge.setEnabled then pcall(Addons.forge.setEnabled, CFG.autoForge) end
    saveConfig()
end)
uiRefs.autoForge = forgeToggle

addDesc(addR, "cardForgeType", "cardForgeTypeDesc")
local forgeTypeDrop = makeSingle(addR, "cardForgeType", function(value)
    CFG.forgeItemType = (value == "Armor") and "Armor" or "Weapon"
    if Addons.forge and Addons.forge.setItemType then pcall(Addons.forge.setItemType, CFG.forgeItemType) end
    saveConfig()
end)
uiRefs.forgeType = forgeTypeDrop

addDesc(addR, "cardForgeOres", "cardForgeOresDesc")
local forgeOresInput = makeNumberInput(addR, "cardForgeOres", CFG.forgeOresPerCraft, 3, 10, function(v)
    CFG.forgeOresPerCraft = v
    if Addons.forge and Addons.forge.setOresPerForge then pcall(Addons.forge.setOresPerForge, CFG.forgeOresPerCraft) end
end)
uiRefs.forgeOres = forgeOresInput

addDesc(addR, "cardForgeSelectOres", "cardForgeSelectOresDesc")
local forgeOreDrop = makeMulti(addR, "cardForgeSelectOres", "forgeOre")
uiRefs.forgeOreDrop = forgeOreDrop

addDesc(addR, "cardForgePerfect", "cardForgePerfectDesc")
local forgePerfectToggle = makeToggle(addR, "cardForgePerfect", CFG.forgePerfect, function(value)
    CFG.forgePerfect = value
    if Addons.forge and Addons.forge.setPerfect then pcall(Addons.forge.setPerfect, CFG.forgePerfect) end
    saveConfig()
end)
uiRefs.forgePerfect = forgePerfectToggle

addDesc(addR, "cardForgeMelt", "cardForgeMeltDesc")
local forgeMeltToggle = makeToggle(addR, "cardForgeMelt", CFG.forgeMelt, function(value)
    CFG.forgeMelt = value
    if Addons.forge and Addons.forge.setMelt then pcall(Addons.forge.setMelt, CFG.forgeMelt) end
    saveConfig()
end)
uiRefs.forgeMelt = forgeMeltToggle

addDesc(addR, "cardForgePour", "cardForgePourDesc")
local forgePourToggle = makeToggle(addR, "cardForgePour", CFG.forgePour, function(value)
    CFG.forgePour = value
    if Addons.forge and Addons.forge.setPour then pcall(Addons.forge.setPour, CFG.forgePour) end
    saveConfig()
end)
uiRefs.forgePour = forgePourToggle

addDesc(addR, "cardForgeMold", "cardForgeMoldDesc")
local forgeMoldToggle = makeToggle(addR, "cardForgeMold", CFG.forgeMold, function(value)
    CFG.forgeMold = value
    if Addons.forge and Addons.forge.setMold then pcall(Addons.forge.setMold, CFG.forgeMold) end
    saveConfig()
end)
uiRefs.forgeMold = forgeMoldToggle

addDesc(addR, "cardForgeHammer", "cardForgeHammerDesc")
local forgeHammerToggle = makeToggle(addR, "cardForgeHammer", CFG.forgeHammer, function(value)
    CFG.forgeHammer = value
    if Addons.forge and Addons.forge.setHammer then pcall(Addons.forge.setHammer, CFG.forgeHammer) end
    saveConfig()
end)
uiRefs.forgeHammer = forgeHammerToggle

addDesc(addR, "cardForgeAccept", "cardForgeAcceptDesc")
local forgeAcceptToggle = makeToggle(addR, "cardForgeAccept", CFG.forgeAccept, function(value)
    CFG.forgeAccept = value
    if Addons.forge and Addons.forge.setAccept then pcall(Addons.forge.setAccept, CFG.forgeAccept) end
    saveConfig()
end)
uiRefs.forgeAccept = forgeAcceptToggle

buildRightSection(addR)

tabRock:Select()

local function syncToggle(obj, state)
    if obj and obj:GetState() ~= (state and true or false) then
        obj:UpdateState(state and true or false)
    end
end

local function syncInput(obj, text)
    if obj and obj:GetInput() ~= text then
        obj:UpdateText(text, true)
    end
end

refreshUI = function()
    if unloading or not win then return end
    uiSyncing = true

    -- sync addon values into CFG (same as old UI)
    if Addons.parry then
        if Addons.parry.getEnabled then CFG.autoParry = Addons.parry.getEnabled() and true or false end
        if Addons.parry.getDelay then CFG.parryDelayMs = Addons.parry.getDelay() end
    end
    if Addons.comet then
        if Addons.comet.getEnabled then CFG.autoComet = Addons.comet.getEnabled() and true or false end
        if Addons.comet.getHitDelay then CFG.cometDelayMs = Addons.comet.getHitDelay() end
    end
    if Addons.boss then
        if Addons.boss.getEnabled then CFG.autoBoss = Addons.boss.getEnabled() and true or false end
        if Addons.boss.getTier then CFG.bossTier = Addons.boss.getTier() end
        if Addons.boss.getCooldownWait then CFG.bossCooldown = Addons.boss.getCooldownWait() end
    end
    if Addons.potion then
        if Addons.potion.getEnabled then CFG.autoPotion = Addons.potion.getEnabled() and true or false end
        if Addons.potion.getInterval then CFG.potionIntervalMin = Addons.potion.getInterval() end
        if Addons.potion.getBuyCount then CFG.potionBuyCount = Addons.potion.getBuyCount() end
    end
    if Addons.forge then
        if Addons.forge.getEnabled then CFG.autoForge = Addons.forge.getEnabled() and true or false end
        if Addons.forge.getItemType then CFG.forgeItemType = Addons.forge.getItemType() end
        if Addons.forge.getOresPerForge then CFG.forgeOresPerCraft = Addons.forge.getOresPerForge() end
        if Addons.forge.getPerfect then CFG.forgePerfect = Addons.forge.getPerfect() and true or false end
        if Addons.forge.getMelt then CFG.forgeMelt = Addons.forge.getMelt() and true or false end
        if Addons.forge.getPour then CFG.forgePour = Addons.forge.getPour() and true or false end
        if Addons.forge.getMold then CFG.forgeMold = Addons.forge.getMold() and true or false end
        if Addons.forge.getHammer then CFG.forgeHammer = Addons.forge.getHammer() and true or false end
        if Addons.forge.getAccept then CFG.forgeAccept = Addons.forge.getAccept() and true or false end
    end

    local mobMode = (CFG.mode == "mob")
    win:UpdateTitle(L("title"))
    win:UpdateSubtitle(mobMode and L("tabMonsterDesc") or L("tabRockDesc"))

    for _, e in ipairs(uiRefs.loc) do
        if e.kind == "Header" or e.kind == "Button" then
            e.obj:UpdateName(L(e.key))
        elseif e.kind == "Label" then
            e.obj:UpdateName(L(e.key))
        elseif e.kind == "Paragraph" then
            e.obj:UpdateHeader(L(e.key))
            if e.bodyKey then e.obj:UpdateBody(L(e.bodyKey)) end
        elseif e.kind == "Toggle" then
            e.obj:UpdateName(L(e.key))
        elseif e.kind == "Input" then
            e.obj:UpdateName(L(e.key))
        elseif e.kind == "Dropdown" then
            e.obj.Settings.Name = L(e.key)
        end
    end

    -- toggles and inputs
    syncToggle(uiRefs.autoSell, CFG.autoSell)
    syncToggle(uiRefs.sellEssence, CFG.sellEssence)
    syncToggle(uiRefs.sellRune, CFG.sellRune)
    syncToggle(uiRefs.hitCrit, CFG.hitCrit)
    syncToggle(uiRefs.autoParry, CFG.autoParry)
    syncToggle(uiRefs.autoComet, CFG.autoComet)
    syncToggle(uiRefs.autoBoss, CFG.autoBoss)
    syncToggle(uiRefs.autoPotion, CFG.autoPotion)
    syncInput(uiRefs.potionIntervalMin, tostring(CFG.potionIntervalMin))
    syncInput(uiRefs.potionBuyCount, tostring(CFG.potionBuyCount))
    syncToggle(uiRefs.autoForge, CFG.autoForge)
    syncToggle(uiRefs.forgePerfect, CFG.forgePerfect)
    syncToggle(uiRefs.forgeMelt, CFG.forgeMelt)
    syncToggle(uiRefs.forgePour, CFG.forgePour)
    syncToggle(uiRefs.forgeMold, CFG.forgeMold)
    syncToggle(uiRefs.forgeHammer, CFG.forgeHammer)
    syncToggle(uiRefs.forgeAccept, CFG.forgeAccept)
    syncInput(uiRefs.forgeOres, tostring(CFG.forgeOresPerCraft))
    -- forge ores dropdown
    if uiRefs.forgeOreDrop then
        local foOpts = buildForgeOreOptions()
        syncDropdownOptions(uiRefs.forgeOreDrop, foOpts)
        local selKeys = {}
        if Addons.forge and Addons.forge.getSelectedOres then
            local ok, sel = pcall(Addons.forge.getSelectedOres)
            if ok and type(sel) == "table" then
                for _, n in ipairs(sel) do selKeys[oreNameKey(n)] = true end
            end
        end
        uiRefs.forgeOreDrop:UpdateSelection(pickSelected(foOpts, function(n) return selKeys[oreNameKey(n)] == true end))
    end
    if uiRefs.forgeType then
        local fOpts = { "Weapon", "Armor" }
        syncDropdownOptions(uiRefs.forgeType, fOpts)
        uiRefs.forgeType:UpdateSelection(CFG.forgeItemType == "Armor" and "Armor" or "Weapon")
    end
    syncInput(uiRefs.keepOre, tostring(CFG.keepOre))
    if uiRefs.sellInterval then uiRefs.sellInterval:UpdateValue(math.clamp(math.floor(tonumber(CFG.sellInterval) or 60), 1, 180)) end
    syncInput(uiRefs.parryDelayMs, tostring(CFG.parryDelayMs))
    syncInput(uiRefs.cometDelayMs, tostring(CFG.cometDelayMs))
    syncInput(uiRefs.bossTier, tostring(CFG.bossTier))
    syncInput(uiRefs.bossCooldown, tostring(CFG.bossCooldown))
    if uiRefs.tweenSpeed then uiRefs.tweenSpeed:UpdateValue(CFG.tweenSpeed) end

    -- mode dropdowns
    local mOpts = modeOptions()
    local mSel = mobMode and L("valMob") or L("valMine")
    for _, drop in ipairs(uiRefs.modeDrops) do
        syncDropdownOptions(drop, mOpts)
        drop:UpdateSelection(mSel)
    end

    -- language dropdowns
    local lOpts = { "ไทย", "English" }
    local lSel = (CFG.lang == "EN") and "English" or "ไทย"
    for _, drop in ipairs(uiRefs.langDrops) do
        syncDropdownOptions(drop, lOpts)
        drop:UpdateSelection(lSel)
    end

    -- loadout dropdowns
    local loOpts = loadoutOptions()
    local mineSel = loadoutOptionFor(CFG.mineLoadout)
    for _, drop in ipairs(uiRefs.mineLoadoutDrops) do
        syncDropdownOptions(drop, loOpts)
        drop:UpdateSelection(mineSel)
    end
    local mobSel = loadoutOptionFor(CFG.mobLoadout)
    for _, drop in ipairs(uiRefs.mobLoadoutDrops) do
        syncDropdownOptions(drop, loOpts)
        drop:UpdateSelection(mobSel)
    end

    -- zone dropdown
    local zOpts = buildZoneOptions()
    syncDropdownOptions(uiRefs.zoneDrop, zOpts)
    uiRefs.zoneDrop:UpdateSelection(pickSelected(zOpts, function(n) return selectedAreas[n] == true end))

    -- ore dropdown
    local oOpts = buildOreOptions()
    syncDropdownOptions(uiRefs.oreDrop, oOpts)
    uiRefs.oreDrop:UpdateSelection(pickSelected(oOpts, function(n) return isOreSelected(n) end))

    -- skip rocks dropdown
    local sOpts = buildSkipOptions()
    syncDropdownOptions(uiRefs.skipDrop, sOpts)
    uiRefs.skipDrop:UpdateSelection(pickSelected(sOpts, function(n) return isSkipRockName(n) end))

    -- sell rarity dropdown
    local rOpts = buildRarityOptions()
    syncDropdownOptions(uiRefs.rarityDrop, rOpts)
    uiRefs.rarityDrop:UpdateSelection(pickSelected(rOpts, function(n) return selectedSellRarities[n] == true end))

    -- mob dropdown
    local mbOpts = buildMobOptions()
    syncDropdownOptions(uiRefs.mobDrop, mbOpts)
    uiRefs.mobDrop:UpdateSelection(pickSelected(mbOpts, function(n) return selectedMobs[n] == true end))

    -- mob zone dropdown
    local mzOpts = buildMobZoneOptions()
    syncDropdownOptions(uiRefs.mobZoneDrop, mzOpts)
    uiRefs.mobZoneDrop:UpdateSelection(pickSelected(mzOpts, function(n) return selectedMobAreas[n] == true end))

    -- start/stop labels
    local startText = CFG.mining and L("stop") or (mobMode and L("startMob") or L("start"))
    for _, btn in ipairs(uiRefs.startButtons) do
        btn:UpdateName(startText)
    end
    if not CFG.mining then setStatus(L("idle")) end

    saveConfig()
    uiSyncing = false
end

refreshUI()

hideConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or not alive then return end
    if input.KeyCode == Enum.KeyCode.LeftControl then
        uiHidden = not uiHidden
        if mainFrame and mainFrame.SetState then
            mainFrame.SetState(mainFrame, not uiHidden)
        end
    end
end)
end

buildGui()

------------------------------------------------------------
-- Auto sell loop (ขายของในกระเป๋าตามรอบเวลา)
------------------------------------------------------------
task.spawn(function()
    while alive do
        trySellOres() -- เช็คเงื่อนไขครบในฟังก์ชันเดียว (autoSell / Start Farm / interval / addonBusy)
        task.wait(1)
    end
end)

------------------------------------------------------------
-- 9) ปิดสคริปต์ / shutdown
------------------------------------------------------------
Addons.ms = {
    stop = function()
        alive = false
        CFG.mining = false
        if hoverConn then hoverConn:Disconnect() end
        if charConn then charConn:Disconnect() end
        if hideConn then hideConn:Disconnect() end
        if oreWatchConn then oreWatchConn:Disconnect() end
        if indexWatchConn then indexWatchConn:Disconnect() end
        releaseHover()
        if mainFrame and mainFrame.Unload then pcall(mainFrame.Unload) end
        if Addons.parry and Addons.parry.stop then pcall(Addons.parry.stop) end
        if Addons.boss and Addons.boss.stop then pcall(Addons.boss.stop) end
        if Addons.comet and Addons.comet.stop then pcall(Addons.comet.stop) end
        if Addons.potion and Addons.potion.stop then pcall(Addons.potion.stop) end
        if Addons.forge and Addons.forge.stop then pcall(Addons.forge.stop) end
    end,
    setStatus = function(text)
        setStatus(text)
    end,
    refreshUI = function()
        if refreshUI then pcall(refreshUI) end
    end,
    -- true เมื่อกด Start Farm อยู่ในเมนู (addon ทุกตัวจะทำงานเฉพาะตอนนี้เท่านั้น)
    isRunning = function()
        return alive and CFG.mining == true
    end,
    -- อ่านกระเป๋า Stash: คืนรายการ item ที่แสดงอยู่ใน grid และจำนวนต่อแท็บ
    scanStash = function()
        local counts = stash.counts()
        local items = stash.read()
        print("[ForgeMS][Stash] " .. stash.summary())
        for i, it in ipairs(items) do
            print(("[ForgeMS][Stash] #%d %s x%d fav=%s rarity=%s"):format(i, it.name, it.count, tostring(it.fav), tostring(it.rarity)))
        end
        return items, counts
    end,
    tweenTo = function(targetOrFn, stopDist, timeout, shouldContinue, direct)
        return addonTweenTo(targetOrFn, stopDist, timeout, shouldContinue, direct)
    end,
    faceTo = function(pos, force)
        return addonFaceTo(pos, force)
    end,
    -- ยกเลิก tween/hover ปัจจุบัน (ใช้ก่อนเกมวาร์ป จะได้ไม่ lock CFrame ตัวละคร)
    cancelTween = function()
        releaseHover()
    end,
    getHitDelay = function()
        return CFG.hitDelay
    end,
    setHitDelay = function(v)
        CFG.hitDelay = math.clamp(tonumber(v) or CFG.hitDelay, 0, 2)
    end,
}
-- เก็บไว้ที่ genv แค่ตัวเดียว ให้สำเนาใหม่สั่งปิดสำเนาเก่าได้ตอนรันซ้ำ
genv.__ForgeMS = Addons.ms
--[[
  The Forge | Auto Features (merged addon)
  รวม 3 ฟีเจอร์ไว้ในไฟล์เดียว: Auto Parry + Auto Boss + Auto Comet
  Merged addon: Auto Parry + Auto Boss + Auto Comet in one file

  ฟีเจอร์ทั้งหมดถูกเพิ่มเป็นการ์ดในเมนู ForgeMineSell เดิมของ TheForge
  ไม่มีหน้าต่าง UI แยก (ใช้ UI เดิมเท่านั้น)

  ปุ่มลัด / hotkeys:
    P = เปิด/ปิด Auto parry
    B = เปิด/ปิด Auto boss
    C = เปิด/ปิด Auto comet

  ลำดับความสำคัญ:
    Auto comet (CometRock) -> Auto boss (เมื่อไม่ติด cooldown) -> farm rock / farm monster ของ TheForge
    AutoBoss จะหยุดรอเมื่อมี Comet Rock
    AutoBoss จะเปิด Auto parry ให้เองระหว่างสู้บอส
    ถ้าบอสติด cooldown ฟีเจอร์จะกลับไป farm rock / farm monster ต่อ แล้วกลับมาตีบอสเมื่อ cooldown หมด
]]

-- ============================================================
-- 1) AUTO PARRY
-- ============================================================

;(function()
--[[
  The Forge | Auto Parry (addon)
  ใช้ร่วมกับ TheForge.lua / use together with TheForge.lua

  วิธีใช้ / how to use:
    1) รัน TheForge.lua ก่อน
    2) รันสคริปต์นี้ "หลัง" TheForge.lua
    3) การ์ด Auto parry จะโผล่ในเมนูของ TheForge
       ถ้าไม่เจอเมนู จะสร้างกล่องเล็กๆ ให้แทน

  ทำอะไร:
    - เฝ้ามอนใน workspace.Living ที่กำลังโจมตี (Status.Attacking)
    - เฝ้าอนิเมชันโจมตีของมอน (ชื่อมี attack/slash/swing/...)
    - แตะ F หลายจังหวะในหน้าต่างโจมตี เพื่อให้โดนจังหวะ parry
    - หันหน้าหามอนก่อน parry (บล็อกได้เฉพาะด้านหน้า)
    - ใช้ได้เมื่อถืออาวุธเท่านั้น (ไม่ใช่พิกแอกซ์)
    - เปิด/ปิดด้วยการ์ด หรือปุ่ม P

  หมายเหตุ:
    - ถ้าเกมต้องเปิด Shift-Lock ก่อนบล็อก ให้กด Ctrl เองก่อน
      (สคริปต์ไม่กด Ctrl ให้ เพราะ TheForge ใช้ Ctrl ซ่อนเมนู)
    - ถ้าแตะแล้วบล็อกก่อนจังหวะ ให้เพิ่มค่า Delay (ms)
    - ถ้าโดนตี ให้ลดค่า Delay (ms)
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local RS = game:GetService("ReplicatedStorage")
local lp = Players.LocalPlayer

local okVIM, VIM = pcall(function()
    return game:GetService("VirtualInputManager")
end)
if not okVIM then VIM = nil end

------------------------------------------------------------
-- 1) CONFIG
------------------------------------------------------------
local CFG = {
    enabled = true,      -- เปิด auto parry
    range = 16,          -- ระยะมอน (studs)
    delayMs = 120,       -- แตะครั้งแรกหลังมอนเริ่มโจมตี (ms)
    windowMs = 900,      -- แตะซ้ำในหน้าต่างนี้ (ms)
    retryMs = 100,       -- เว้นระหว่างการแตะ (ms)
    holdMs = 55,         -- กด F ค้างกี่ ms
    cooldown = 0.35,     -- กัน parry มอนตัวเดิมถี่เกิน (วินาที)
    face = true,         -- หันหน้าหามอนก่อน parry
    facingOnly = false,  -- parry เฉพาะมอนที่หันมาทางเรา
    equipWeapon = false, -- ถ้าถือพิกแอกซ์ ให้สลับอาวุธมา parry แล้วสลับกลับ
    debug = false,       -- พิมพ์ log ใน console
}

-- config รวมไฟล์เดียวกับตัวหลัก (ForgeMineSell_config.json หัวข้อ addons.parry)
Addons.cfg.parry = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("parry", "AutoParry_config.json")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()

------------------------------------------------------------
-- 2) state / helpers
------------------------------------------------------------
local alive = true
-- forcedOn = Boss เปิด parry ให้ชั่วคราวตอนสู้บอส (ไม่แตะ CFG.enabled จึงไม่ถูกเซฟลงไฟล์)
local forcedOn = false
local function parryActive() return CFG.enabled or forcedOn end
local parryCount = 0
local lastMobName = ""
local lastTap = 0
local updateStatus = function() end
-- ทำงานเฉพาะเมื่อกด Start Farm ใน TheForge แล้วเท่านั้น
local function farmRunning()
    local ms = Addons.ms
    return ms ~= nil and ms.isRunning ~= nil and ms.isRunning() == true
end

local function char()
    return lp.Character
end

local function hrp()
    local c = char()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function humanoid()
    local c = char()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function playerAlive()
    local hum = humanoid()
    return hum ~= nil and hum.Health > 0
end

local function heldTool()
    local c = char()
    return c and c:FindFirstChildOfClass("Tool")
end

local function isPickaxe(t)
    return t ~= nil and (t.Name == "Pickaxe" or t.Name:lower():find("pickaxe", 1, true) ~= nil)
end

local function heldWeapon()
    local t = heldTool()
    return t ~= nil and not isPickaxe(t)
end

local function allTools()
    local list = {}
    local c = char()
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

local function findTool(wantPickaxe)
    for _, t in ipairs(allTools()) do
        if isPickaxe(t) == wantPickaxe then return t end
    end
    return nil
end

local function equipTool(t)
    if not t then return false end
    local c = char()
    if t.Parent == c then return true end
    local hum = humanoid()
    if not hum then return false end
    pcall(function() hum:EquipTool(t) end)
    task.wait(0.12)
    return t.Parent == c
end

------------------------------------------------------------
-- 3) monster helpers
------------------------------------------------------------
local function monsterPart(m)
    if m:IsA("BasePart") then return m end
    local p = m:FindFirstChild("HumanoidRootPart")
    if p and p:IsA("BasePart") then return p end
    if m:IsA("Model") and m.PrimaryPart then return m.PrimaryPart end
    return m:FindFirstChildWhichIsA("BasePart", true)
end

local function monsterAlive(m)
    if not m:IsDescendantOf(workspace) then return false end
    local hum = m:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    return monsterPart(m) ~= nil
end

local function isMonster(m)
    if not (m:IsA("Model") or m:IsA("BasePart")) then return false end
    if m.Name == "DPS Dummy" then return false end
    if m:IsA("Model") and Players:GetPlayerFromCharacter(m) then return false end
    local living = workspace:FindFirstChild("Living")
    if living and not m:IsDescendantOf(living) then return false end
    return monsterAlive(m)
end

-- Status.Attacking อยู่ใต้โมเดลมอน หรือบางตัวอยู่ใต้ Humanoid.Status
local function findAttacking(m)
    local status = m:FindFirstChild("Status")
    local a = status and status:FindFirstChild("Attacking")
    if a and a:IsA("BoolValue") then return a end
    local hum = m:FindFirstChildOfClass("Humanoid")
    local hs = hum and hum:FindFirstChild("Status")
    a = hs and hs:FindFirstChild("Attacking")
    if a and a:IsA("BoolValue") then return a end
    return nil
end

local ATTACK_WORDS = {
    "attack", "slash", "swing", "punch", "kick", "smash", "stab",
    "bite", "cast", "shoot", "heavy", "combo", "strike", "cleave", "slam",
}
local IGNORE_WORDS = {
    "idle", "walk", "run", "death", "die", "stun", "hurt", "react",
    "spawn", "equip", "block", "parry", "dodge", "jump", "fall",
}

local function isAttackAnim(track)
    local name = tostring(track.Name or ""):lower()
    local id = ""
    if track.Animation then
        id = tostring(track.Animation.AnimationId or ""):lower()
    end
    local text = name .. " " .. id
    for _, w in ipairs(IGNORE_WORDS) do
        if text:find(w, 1, true) then return false end
    end
    for _, w in ipairs(ATTACK_WORDS) do
        if text:find(w, 1, true) then return true end
    end
    return false
end

------------------------------------------------------------
-- 4) parry input
------------------------------------------------------------
local parryButton = nil

local function findParryButton()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("GuiButton") then
            local n = (d.Name .. " " .. tostring(d.Text or "")):lower()
            if n:find("parry", 1, true) or n:find("block", 1, true) or n:find("shield", 1, true) then
                return d
            end
        end
    end
    return nil
end

local function clickParryButton()
    if not parryButton or not parryButton:IsDescendantOf(game) then
        parryButton = findParryButton()
    end
    if not parryButton then return false end
    if firesignal then
        pcall(function() firesignal(parryButton.MouseButton1Click) end)
        return true
    end
    if getconnections then
        pcall(function()
            for _, c in ipairs(getconnections(parryButton.MouseButton1Click)) do
                c:Fire()
            end
        end)
        return true
    end
    return false
end

local blockStartRemote = nil
local blockStopRemote = nil
local blockRemoteAt = 0

local function getBlockRemotes()
    local now = os.clock()
    if (blockStartRemote or blockStopRemote) and now - blockRemoteAt < 5 then
        return blockStartRemote, blockStopRemote
    end
    blockRemoteAt = now
    pcall(function()
        local base = RS.Shared.Packages.Knit.Services.ToolService.RF
        blockStartRemote = base:FindFirstChild("StartBlock")
        blockStopRemote = base:FindFirstChild("StopBlock")
    end)
    return blockStartRemote, blockStopRemote
end

local function invokeBlockRemote(remote)
    if not remote then return false end
    return pcall(function()
        if remote:IsA("RemoteEvent") then
            remote:FireServer()
        else
            remote:InvokeServer()
        end
    end)
end

local function tapParry()
    local now = os.clock()
    if now - lastTap < 0.06 then return end
    lastTap = now

    -- อย่าไปพิมพ์ F ใส่ช่องค้นหาของเมนู TheForge
    local okFocus, focused = pcall(function() return UserInputService:GetFocusedTextBox() end)
    if okFocus and focused then return end

    local sent = false

    -- วิธีหลัก: เรียก remote บล็อกของเกมตรงๆ (ToolService.RF.StartBlock / StopBlock)
    local startB, stopB = getBlockRemotes()
    if startB then
        sent = invokeBlockRemote(startB)
        if sent and stopB then
            task.delay(CFG.holdMs / 1000, function()
                if not alive then return end
                invokeBlockRemote(stopB)
            end)
        end
    end

    -- วิธีสำรอง: แตะปุ่ม F
    if not sent and VIM then
        sent = pcall(function()
            VIM:SendKeyEvent(true, Enum.KeyCode.F, false, game)
        end)
        if sent then
            task.delay(CFG.holdMs / 1000, function()
                pcall(function()
                    VIM:SendKeyEvent(false, Enum.KeyCode.F, false, game)
                end)
            end)
        end
    end

    if not sent and type(keypress) == "function" then
        local fKey = Enum.KeyCode.F.Value -- executor keypress/keyrelease ต้องใช้ตัวเลข
        sent = pcall(keypress, fKey)
        if sent and type(keyrelease) == "function" then
            task.delay(CFG.holdMs / 1000, function()
                pcall(keyrelease, fKey)
            end)
        end
    end

    if not sent then
        sent = clickParryButton()
    end

    if sent then
        parryCount = parryCount + 1
        updateStatus()
    end
end

------------------------------------------------------------
-- 5) face the attacker
------------------------------------------------------------
local faceTarget = nil
local faceUntil = 0

local function faceMonster(m)
    if not CFG.face then return end
    local part = monsterPart(m)
    if not part then return end
    faceTarget = part
    faceUntil = os.clock() + 1.2
end

local faceConn = RunService.Heartbeat:Connect(function()
    if os.clock() > faceUntil or not faceTarget then return end
    local root = hrp()
    if not root or not faceTarget.Parent then return end
    local ms = Addons.ms
    if ms and ms.faceTo then
        ms.faceTo(faceTarget.Position)
        return
    end
    local p = root.Position
    local t = faceTarget.Position
    local flat = Vector3.new(t.X, p.Y, t.Z)
    if (flat - p).Magnitude > 0.1 then
        root.CFrame = CFrame.lookAt(p, flat)
    end
end)

------------------------------------------------------------
-- 6) attack -> parry
------------------------------------------------------------
local lastByMob = setmetatable({}, { __mode = "k" })

local function onAttack(m, animName)
    if not alive or not parryActive() or not farmRunning() then return end
    if not playerAlive() or not monsterAlive(m) then return end

    local root = hrp()
    local part = monsterPart(m)
    if not root or not part then return end

    local dist = (part.Position - root.Position).Magnitude
    if dist > CFG.range then return end

    if CFG.facingOnly then
        local toUs = (root.Position - part.Position).Unit
        if part.CFrame.LookVector:Dot(toUs) < 0.1 then return end
    end

    if not heldWeapon() and not CFG.equipWeapon then
        if CFG.debug then print("[AutoParry] no weapon in hand -> skip") end
        return
    end

    local now = os.clock()
    if now - (lastByMob[m] or 0) < CFG.cooldown then return end
    lastByMob[m] = now
    lastMobName = m.Name

    if CFG.debug then
        print(string.format(
            "[AutoParry] attack mob=%s dist=%.1f anim=%s",
            tostring(m.Name), dist, tostring(animName or "")
        ))
    end

    task.spawn(function()
        local original = heldTool()
        local hadPickaxe = isPickaxe(original)

        if not heldWeapon() then
            local weapon = findTool(false)
            if not weapon or not equipTool(weapon) then
                if CFG.debug then print("[AutoParry] cannot equip weapon -> skip") end
                return
            end
        end

        -- สลับมือไปอาวุธแล้ว: บอก main ไม่ให้หยิบพิกแอกซ์กลับระหว่างนี้ (parry จะสลับกลับเอง)
        if hadPickaxe then Addons.toolSwapUntil = os.clock() + (CFG.windowMs + 350) / 1000 end
        faceMonster(m)

        local retry = math.max(40, CFG.retryMs)
        -- เริ่มแตะก่อน delay หนึ่งจังหวะ กันกรณีมอนตีเร็วกว่าที่ตั้งไว้
        local first = math.max(0, CFG.delayMs - retry)
        local taps = math.max(1, math.floor(math.max(0, CFG.windowMs - first) / retry) + 1)
        for i = 0, taps - 1 do
            local wait = (first + i * retry) / 1000
            task.delay(wait, function()
                if not alive or not parryActive() or not farmRunning() then return end
                if not playerAlive() or not monsterAlive(m) then return end
                if not heldWeapon() then return end

                local r = hrp()
                local p = monsterPart(m)
                if not r or not p then return end
                if (p.Position - r.Position).Magnitude > CFG.range + 4 then return end

                faceMonster(m)
                tapParry()
            end)
        end

        if hadPickaxe then
            task.delay((CFG.windowMs + 350) / 1000, function()
                if not alive then return end
                if heldWeapon() then
                    local pick = findTool(true)
                    if pick then equipTool(pick) end
                end
            end)
        end
    end)
end

------------------------------------------------------------
-- 7) watch monsters
------------------------------------------------------------
local watched = {}
local conns = {}
local attackState = setmetatable({}, { __mode = "k" })

local function watch(m)
    if watched[m] then return end
    watched[m] = true
    local list = {}
    conns[m] = list

    local a = findAttacking(m)
    if a then
        table.insert(list, a:GetPropertyChangedSignal("Value"):Connect(function()
            if a.Value then onAttack(m, "Attacking") end
        end))
    end

    local hum = m:FindFirstChildOfClass("Humanoid")
    local animator = hum and hum:FindFirstChildOfClass("Animator")
    if animator then
        table.insert(list, animator.AnimationPlayed:Connect(function(track)
            if isAttackAnim(track) then
                onAttack(m, track.Name)
            elseif CFG.debug then
                local id = track.Animation and track.Animation.AnimationId or ""
                print(string.format(
                    "[AutoParry] anim mob=%s name=%s id=%s",
                    tostring(m.Name), tostring(track.Name), tostring(id)
                ))
            end
        end))
    end
end

local function unwatch(m)
    local list = conns[m]
    if list then
        for _, c in ipairs(list) do
            pcall(function() c:Disconnect() end)
        end
    end
    conns[m] = nil
    watched[m] = nil
end

local function scan()
    local living = workspace:FindFirstChild("Living")
    if not living then return end

    for _, m in ipairs(living:GetChildren()) do
        if isMonster(m) then
            watch(m)
            local a = findAttacking(m)
            local isAttacking = a ~= nil and a.Value == true
            if isAttacking and not attackState[m] then
                if heldWeapon() or CFG.equipWeapon then
                    onAttack(m, "Attacking")
                    attackState[m] = true
                end
            elseif not isAttacking then
                attackState[m] = false
            end
        end
    end

    for m in pairs(watched) do
        if not m:IsDescendantOf(workspace) then
            unwatch(m)
            attackState[m] = nil
        end
    end
end

task.spawn(function()
    while alive do
        if parryActive() and farmRunning() then
            local ok, err = pcall(scan)
            if not ok and CFG.debug then
                print("[AutoParry] scan error: " .. tostring(err))
            end
        end
        task.wait(0.1)
    end
end)

-- เกมสร้าง Attachment ชื่อ ParryWindow ตอนที่การโจมตี parry ได้ (จาก ParryIndicator)
-- ถ้าเห็น ให้แตะ parry ทันที
local parryWindowConn = workspace.DescendantAdded:Connect(function(d)
    if not alive or not parryActive() or not farmRunning() then return end
    if d.Name ~= "ParryWindow" then return end
    task.delay(0.02, function()
        if not alive or not parryActive() or not farmRunning() then return end
        if not playerAlive() then return end
        if not heldWeapon() and not CFG.equipWeapon then return end
        tapParry()
    end)
end)

------------------------------------------------------------
-- 9) hotkey / shutdown
------------------------------------------------------------
local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local keyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or not alive then return end
    if input.KeyCode == Enum.KeyCode.P then
        CFG.enabled = not CFG.enabled
        saveConfig()
        syncUI()
    end
end)

Addons.parry = {
    stop = function()
        alive = false
        if faceConn then faceConn:Disconnect() end
        if parryWindowConn then parryWindowConn:Disconnect() end
        if keyConn then keyConn:Disconnect() end
        for m in pairs(watched) do
            unwatch(m)
        end
    end,
    -- ค่าที่ผู้ใช้ตั้งเอง (ไม่รวมที่ Boss บังคับเปิด)
    getEnabled = function()
        return CFG.enabled
    end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        saveConfig()
        syncUI()
    end,
    -- Boss เปิด/ปิด parry ชั่วคราวตอนสู้บอส ไม่เซฟ ไม่เปลี่ยนค่าที่ผู้ใช้ตั้ง
    setForced = function(v)
        forcedOn = v and true or false
    end,
    getDelay = function()
        return CFG.delayMs
    end,
    setDelay = function(v)
        CFG.delayMs = math.clamp(tonumber(v) or CFG.delayMs, 0, 2000)
        saveConfig()
        syncUI()
    end,
    getStatus = function()
        return parryActive() and ("Parry: " .. tostring(parryCount)) or "ปิด / off"
    end,
}
task.defer(syncUI)

end)()

-- ============================================================
-- 2) AUTO BOSS
-- ============================================================

;(function()
--[[
  The Forge | Auto Boss (addon)
  ใช้ร่วมกับ TheForge.lua และ AutoParry.lua
  Use together with TheForge.lua and AutoParry.lua

  วิธีใช้ / how to use:
    1) รัน TheForge.lua ก่อน
    2) รัน AutoParry.lua (ถ้าต้องการ parry)
    3) รันสคริปต์นี้ "หลัง" สุดท้าย
    4) การ์ด Auto boss / Boss tier / Cooldown wait จะโผล่ในเมนู TheForge
       ถ้าไม่เจอเมนู จะสร้างกล่องเล็กๆ ให้แทน

  ทำอะไร:
    - บินไปที่ workspace["Boss Gate"].Model.d2o2ore2
    - CreateParty("Skeleton King") -> SetTier(1-4) -> Activate
    - รอวาร์ปเข้าห้อง 1-2 วิ โดยไม่ lock ตัวละคร
    - ถ้ามีเสาโล่ (workspace.Rocks.BossShields) ให้ถือพิกแอกซ์ไปขุดก่อน
    - ขุดเสาหมดแล้ว ถืออาวุธไปตีบอสใน workspace.Living (เช่น Skeleton King62)
    - ถ้าเจอข้อความ "You already fought the boss." ใน Notifications ถือว่าติด cooldown
      ระหว่างรอ cooldown จะคืนการทำงานให้ farm rock / farm monster ของ TheForge ต่อ
      (ไม่บล็อก farm) แล้วกลับมาลองบอสใหม่เมื่อ cooldown หมด
    - ตอนตีบอสถืออาวุธ (ไม่ถือ potion) และกดสกิล Z ทุก 6 วิ
    - เปิด/ปิดด้วยการ์ด หรือปุ่ม B

  หมายเหตุ:
    - ระหว่าง Activate/รอวาร์ป สคริปต์จะไม่แตะ CFrame ของตัวละคร
    - เปิด auto parry ให้เองระหว่างสู้บอส (ถ้า AutoParry.lua รันอยู่) แล้วคืนค่าเดิมหลังจบรอบ
    - ค่า tier: 1 = normal, 2 = epic, 3 = legendary, 4 = mythic
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local lp = Players.LocalPlayer

local okVIM, VIM = pcall(function()
    return game:GetService("VirtualInputManager")
end)
if not okVIM then VIM = nil end

------------------------------------------------------------
-- 1) CONFIG
------------------------------------------------------------
local CFG = {
    enabled = false,       -- เปิด auto boss (ไม่บันทึกข้าม session)
    bossName = "Skeleton King",
    tier = 1,              -- 1 normal, 2 epic, 3 legendary, 4 mythic
    flySpeed = 90,         -- ความเร็วบินไป Boss Gate (studs/วิ)
    cooldownWaitSec = 600, -- รอบเกิดบอสตามเวลาจริง (600 = ทุก 10 นาที)
    cooldownUntil = 0,     -- เวลาจริง (os.time) ที่จะลองบอสอีกครั้ง เก็บข้าม session
    fightTimeout = 180,    -- สู้ต่อรอบได้ไม่เกินกี่วิ
    swingDelay = 0.28,     -- ระยะห่างระหว่างการขุด/ตี (วิ)
    forceParry = true,     -- เปิด AutoParry ให้เองตอนสู้บอส
    failLimit = 3,         -- รอบบอสล้มติดกันกี่ครั้ง แล้วพักบอสให้ farm ทำงานต่อ
    failPauseSec = 180,    -- พักบอสครั้งแรกกี่วิ (ล้มซ้ำจะพักนานขึ้นเท่าตัว สูงสุด 1800)
    testCooldown = true,   -- โหมดทดสอบ: ตอนติด cooldown ลอง CreateParty จากที่ไกลประตูแล้วพิมพ์ผล + Leave
    debug = false,         -- พิมพ์ log ใน console
}

-- config รวมไฟล์เดียวกับตัวหลัก (ForgeMineSell_config.json หัวข้อ addons.boss)
Addons.cfg.boss = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("boss", "AutoBoss_config.json")
    if not data then return end
    for k, v in pairs(data) do
        if k ~= "enabled" and CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()
CFG.tier = math.clamp(math.floor(tonumber(CFG.tier) or 1), 1, 4)
CFG.flySpeed = math.clamp(tonumber(CFG.flySpeed) or 90, 20, 300)
CFG.cooldownWaitSec = math.clamp(math.floor(tonumber(CFG.cooldownWaitSec) or 600), 600, 3600)
CFG.cooldownUntil = math.max(0, math.floor(tonumber(CFG.cooldownUntil) or 0))
CFG.fightTimeout = math.clamp(math.floor(tonumber(CFG.fightTimeout) or 180), 10, 1800)
CFG.swingDelay = math.clamp(tonumber(CFG.swingDelay) or 0.28, 0.1, 2)

------------------------------------------------------------
-- 2) state / helpers
------------------------------------------------------------
local alive = true
-- ทำงานเฉพาะเมื่อกด Start Farm ใน TheForge แล้วเท่านั้น
local function farmRunning()
    local ms = Addons.ms
    return ms ~= nil and ms.isRunning ~= nil and ms.isRunning() == true
end
local statusText = "พร้อม / ready"
local updateStatus = function() end

local function setStatus(s)
    statusText = s
    if CFG.debug then print("[AutoBoss] " .. tostring(s)) end
    local ms = Addons.ms
    if ms and ms.setStatus then pcall(ms.setStatus, s) end
    updateStatus()
end

local function char()
    return lp.Character
end

local function hrp()
    local c = char()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function humanoid()
    local c = char()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function playerAlive()
    local hum = humanoid()
    return hum ~= nil and hum.Health > 0
end

local function heldTool()
    local c = char()
    return c and c:FindFirstChildOfClass("Tool")
end

local function isPickaxe(t)
    return t ~= nil and (t.Name == "Pickaxe" or t.Name:lower():find("pickaxe", 1, true) ~= nil)
end

local function isPotion(t)
    if not t then return false end
    local n = t.Name:lower()
    if n:find("potion", 1, true) or n:find("elixir", 1, true)
        or n:find("heal", 1, true) or n:find("consumable", 1, true)
        or n:find("ยา", 1, true) then
        return true
    end
    for _, key in ipairs({ "Type", "Kind", "Category", "Class", "ToolType", "ItemType" }) do
        local ok, v = pcall(function() return t:GetAttribute(key) end)
        if ok and type(v) == "string" then
            local lv = v:lower()
            if lv:find("potion", 1, true) or lv:find("heal", 1, true)
                or lv:find("consumable", 1, true) then
                return true
            end
        end
    end
    return false
end

local function heldWeapon()
    local t = heldTool()
    return t ~= nil and not isPickaxe(t) and not isPotion(t)
end

local function allTools()
    local list = {}
    local c = char()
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

local function findTool(wantPickaxe)
    for _, t in ipairs(allTools()) do
        if isPickaxe(t) == wantPickaxe then
            if wantPickaxe or not isPotion(t) then return t end
        end
    end
    return nil
end

local function equipTool(t)
    if not t then return false end
    local c = char()
    if t.Parent == c then return true end
    local hum = humanoid()
    if not hum then return false end
    pcall(function() hum:EquipTool(t) end)
    task.wait(0.12)
    return t.Parent == c
end

local function equipKind(wantPickaxe)
    if wantPickaxe and isPickaxe(heldTool()) then return true end
    if not wantPickaxe and heldWeapon() then return true end
    local t = findTool(wantPickaxe)
    if not t then return false end
    return equipTool(t)
end

------------------------------------------------------------
-- 3) Knit remotes
------------------------------------------------------------
local function getKnitRF(serviceName, rfName)
    local node = game:GetService("ReplicatedStorage")
    for _, name in ipairs({ "Shared", "Packages", "Knit", "Services", serviceName, "RF" }) do
        if not node then return nil end
        node = node:FindFirstChild(name)
    end
    if not node then return nil end
    if rfName == nil then return node end
    return node:FindFirstChild(rfName)
end

local function getKnitRE(serviceName, eventName)
    local node = game:GetService("ReplicatedStorage")
    for _, name in ipairs({ "Shared", "Packages", "Knit", "Services", serviceName, "RE" }) do
        if not node then return nil end
        node = node:FindFirstChild(name)
    end
    if not node then return nil end
    return node:FindFirstChild(eventName)
end

local function callRemote(remote, ...)
    if not remote then return false, "no remote" end
    local args = { ... }
    local ok, err = pcall(function()
        if remote:IsA("RemoteEvent") then
            remote:FireServer(unpack(args))
        else
            remote:InvokeServer(unpack(args))
        end
    end)
    return ok, err
end

-- ใช้ delay ตีเดียวกับ TheForge (hitDelay = 0.01) เพื่อให้ตีบอสเร็วเท่า farm
local function hitDelay()
    local ms = Addons.ms
    if ms and ms.getHitDelay then
        local ok, v = pcall(ms.getHitDelay)
        if ok and type(v) == "number" then return math.max(0, v) end
    end
    return 0.01
end

local function activateTool(kind)
    local ok, err = callRemote(getKnitRF("ToolService", "ToolActivated"), kind)
    if not ok and CFG.debug then
        print("[AutoBoss] ToolActivated failed: " .. tostring(err))
    end
    local tool = heldTool()
    if tool then
        pcall(function() tool:Activate() end)
    end
end

------------------------------------------------------------
-- 4) boss / gate / shield helpers
------------------------------------------------------------
local function partOf(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") and obj.PrimaryPart then return obj.PrimaryPart end
    return obj:FindFirstChildWhichIsA("BasePart", true)
end

local function gatePart()
    local gate = workspace:FindFirstChild("Boss Gate")
    if not gate then return nil end

    local target = nil
    local model = gate:FindFirstChild("Model")
    if model then
        target = model:FindFirstChild("d2o2ore2", true)
    end
    if not target then
        target = gate:FindFirstChild("d2o2ore2", true)
    end
    if target then
        local p = partOf(target)
        if p then return p end
    end
    if gate:IsA("BasePart") then return gate end
    return partOf(gate)
end

local function isBossModel(m)
    if not (m:IsA("Model") or m:IsA("BasePart")) then return false end
    if not m:IsDescendantOf(workspace) then return false end
    local living = workspace:FindFirstChild("Living")
    if living and not m:IsDescendantOf(living) then return false end
    local want = CFG.bossName
    local name = m.Name
    if name ~= want and name:sub(1, #want) ~= want then return false end
    local hum = m:FindFirstChildOfClass("Humanoid")
    if hum and hum.Health <= 0 then return false end
    return partOf(m) ~= nil
end

local function findBoss()
    local living = workspace:FindFirstChild("Living")
    if not living then return nil end
    for _, m in ipairs(living:GetChildren()) do
        if isBossModel(m) then return m end
    end
    for _, m in ipairs(living:GetDescendants()) do
        if isBossModel(m) then return m end
    end
    return nil
end

local function bossPart(boss)
    if not boss or not boss.Parent then return nil end
    local lower = boss:FindFirstChild("LowerTorso", true)
    if lower and lower:IsA("BasePart") then return lower end
    local root = boss:FindFirstChild("HumanoidRootPart", true)
    if root and root:IsA("BasePart") then return root end
    return partOf(boss)
end

local function shieldFolder()
    local rocks = workspace:FindFirstChild("Rocks")
    return rocks and rocks:FindFirstChild("BossShields")
end

local function readHpValue(v)
    if type(v) == "number" then return v end
    if type(v) == "string" then
        local cleaned = v:gsub(",", "")
        local n = tonumber(cleaned:match("%-?%d+%.?%d*"))
        if n then return n end
    end
    return nil
end

local function healthFromObject(obj, take)
    if not obj then return end
    for _, key in ipairs({ "Health", "HP", "CurrentHealth", "health", "hp" }) do
        local ok, v = pcall(function() return obj:GetAttribute(key) end)
        if ok then take(readHpValue(v)) end
    end
    if obj:IsA("Humanoid") then take(obj.Health) end
    if obj:IsA("ValueBase") then
        local n = obj.Name
        if n == "Health" or n == "HP" or n == "CurrentHealth" or n == "rockHP" then
            take(readHpValue(obj.Value))
        end
    end
    if obj:IsA("TextLabel") or obj:IsA("TextBox") then
        local n = obj.Name
        if n == "rockHP" or n == "HP" or n == "Health" then
            local ok, t = pcall(function() return obj.Text end)
            if ok then take(readHpValue(t)) end
        end
    end
end

-- อ่านเลือด totem/เสาโล่จากทุกที่ที่เกมเก็บ (attribute, Humanoid, Value, ข้อความ rockHP)
local function readShieldHealth(part)
    local best = nil
    local function take(v)
        v = tonumber(v)
        if v and (best == nil or v < best) then best = v end
    end
    local folder = shieldFolder()
    local root = part
    local depth = 0
    while root and root.Parent and root.Parent ~= folder and root.Parent ~= workspace and depth < 4 do
        root = root.Parent
        depth = depth + 1
    end
    healthFromObject(part, take)
    if root and root ~= part then healthFromObject(root, take) end
    local seen = {}
    for _, anc in ipairs({ part, root }) do
        if anc and not seen[anc] then
            seen[anc] = true
            for _, d in ipairs(anc:GetDescendants()) do
                healthFromObject(d, take)
            end
        end
    end
    return best
end

local function looksBroken(part)
    if not part or not part.Parent then return true end
    if part.Transparency >= 0.9 then return true end
    local okB, isB = pcall(function() return part:GetAttribute("Broken") end)
    local okD, isD = pcall(function() return part:GetAttribute("Dead") end)
    if (okB and isB == true) or (okD and isD == true) then return true end
    local h = readShieldHealth(part)
    if type(h) == "number" and h <= 0 then return true end
    for _, d in ipairs(part:GetDescendants()) do
        if d:IsA("Humanoid") and d.Health <= 0 then return true end
        if d:IsA("BoolValue") and (d.Name == "Broken" or d.Name == "Dead") and d.Value then return true end
    end
    return false
end

local function isShieldPart(part, folder)
    local n = part.Name:lower()
    if n:find("shield", 1, true) then return true end
    local anc = part.Parent
    local depth = 0
    while anc and anc ~= folder and depth < 4 do
        if anc.Name:lower():find("shield", 1, true) then return true end
        anc = anc.Parent
        depth = depth + 1
    end
    return false
end

local function findShieldParts()
    local folder = shieldFolder()
    if not folder or not folder:IsDescendantOf(workspace) then return {} end

    local named = {}
    local anyNamed = false
    for _, d in ipairs(folder:GetDescendants()) do
        if d:IsA("BasePart") and isShieldPart(d, folder) then
            anyNamed = true
            if not looksBroken(d) then table.insert(named, d) end
        end
    end
    if anyNamed then return named end

    -- ไม่มีชื่อ Shield ให้ใช้ทุกส่วนที่ยังไม่แตกในโฟลเดอร์
    local list = {}
    for _, d in ipairs(folder:GetDescendants()) do
        if d:IsA("BasePart") and not looksBroken(d)
            and d.Name:lower() ~= "spawnlocation" then
            table.insert(list, d)
        end
    end
    return list
end

local function nearestShield(pos)
    local best, bestD = nil, math.huge
    for _, p in ipairs(findShieldParts()) do
        if p and p.Parent then
            local d = (p.Position - pos).Magnitude
            if d < bestD then
                best = p
                bestD = d
            end
        end
    end
    return best
end

------------------------------------------------------------
-- 5) movement / facing
------------------------------------------------------------
local function facePosition(pos)
    local ms = Addons.ms
    if ms and ms.faceTo then
        ms.faceTo(pos, true) -- AutoBoss เป็นเจ้าของการหัน (สิทธิ์สูงกว่า AutoParry)
        return
    end
    local root = hrp()
    if not root then return end
    local p = root.Position
    local flat = Vector3.new(pos.X, p.Y, pos.Z)
    if (flat - p).Magnitude > 0.1 then
        root.CFrame = CFrame.lookAt(p, flat)
    end
end

-- true ตั้งแต่ AutoBoss เริ่มสร้างห้อง/วาร์ป/สู้บอส จนจบรอบ (รวมรอวาร์ปกลับ)
-- ระหว่างนี้ AutoComet ต้องหยุดรอ ไม่แย่ง tween และไม่ทำให้ AutoBoss ยกเลิกการสู้
local bossCycleActive = false

local function cometActive()
    if bossCycleActive then return false end
    local ac = Addons.comet
    return ac ~= nil and ac.hasComet ~= nil and ac.hasComet()
end

-- ใช้ tween เดียวกับ TheForge (hoverCF + CFG.tweenSpeed) ผ่าน __ForgeMS.tweenTo
-- direct = true: บินตรงไม่ผ่าน Y=100 (ใช้ใน arena ปิด ไม่ให้พุ่งทะลุเพดาน)
local function flyTo(targetPos, stopDist, timeout, extraCheck, direct)
    local ms = Addons.ms
    if not (ms and ms.tweenTo) then return false end
    return ms.tweenTo(targetPos, stopDist or 3, timeout or 30, function()
        if cometActive() then return false end
        if extraCheck and not extraCheck() then return false end
        return alive and CFG.enabled and farmRunning() and playerAlive()
    end, direct)
end

-- ระหว่างสร้างห้อง/รอวาร์ป: ห้าม tween/hover เพื่อไม่ lock CFrame ทับการวาร์ป
local roomLock = false
local function setRoomLock(v)
    roomLock = v
    if not v then return end
    local ms = Addons.ms
    if ms and ms.cancelTween then pcall(ms.cancelTween) end
end

------------------------------------------------------------
-- 6) cooldown notification
------------------------------------------------------------
local function feedRoot()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    local notifications = pg:FindFirstChild("Notifications")
    if notifications then
        local screen = notifications:FindFirstChild("Screen")
        local feed = screen and screen:FindFirstChild("Feed")
        if feed then return feed end
        return notifications
    end
    return pg
end

local function cooldownLabels()
    local root = feedRoot()
    if not root then return {} end
    local out = {}
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("TextLabel") then
            local t = tostring(d.Text or ""):lower()
            if t:find("already fought the boss", 1, true)
                or t:find("already fought", 1, true) then
                table.insert(out, d)
            end
        end
    end
    return out
end

local function labelVisible(l)
    if not l or not l.Parent then return false end
    if l.Visible == false then return false end
    if l.TextTransparency and l.TextTransparency >= 0.99 then return false end
    local p = l.Parent
    local depth = 0
    while p and depth < 8 do
        if p:IsA("GuiObject") and p.Visible == false then return false end
        p = p.Parent
        depth = depth + 1
    end
    return true
end

local function notificationTexts()
    local out = {}
    local root = feedRoot()
    if not root then return out end
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("TextLabel") and labelVisible(d) then
            local t = tostring(d.Text or "")
            if t ~= "" then out[d] = t end
        end
    end
    return out
end

local function snapshotCooldown()
    local set = {}
    for _, l in ipairs(cooldownLabels()) do
        if labelVisible(l) then set[l] = true end
    end
    return set
end

local function hasNewCooldown(baseline)
    for _, l in ipairs(cooldownLabels()) do
        if labelVisible(l) and not baseline[l] then
            return true
        end
    end
    return false
end

local function onCooldown()
    -- บอสรีสpawn ตามเวลาจริงเป็นรอบ ๆ (ค่าเริ่มต้นทุก 10 นาที เช่น 00:00, 00:10, 00:20)
    -- โดน cooldown ระหว่าง 00:00-00:10 -> รอถึง 00:11 (รอบถัดไป + 1 นาที)
    local period = math.max(600, CFG.cooldownWaitSec or 600)
    local now = os.time()
    CFG.cooldownUntil = (math.floor(now / period) + 1) * period + 60
    saveConfig()
    local waitSec = math.max(0, CFG.cooldownUntil - now)
    local hhmm = os.date("%H:%M", CFG.cooldownUntil)
    setStatus(string.format("ติด cooldown รอถึง %s (%d วิ)", hhmm, math.floor(waitSec)))
end

------------------------------------------------------------
-- Debug: หา key/field cooldown บอสใน Player attributes / Replica / GC tables
------------------------------------------------------------
local bossScan = (function()
    local PATTERNS = { "boss", "cooldown", "cool_down", "cool", "lastfight", "last_fight", "fought", "spawn", "arena", "party", "respawn", "nextfight", "next_fight", "timer", "nextspawn", "next_spawn" }
    local function isRelated(k)
        local low = tostring(k):lower()
        for _, p in ipairs(PATTERNS) do
            if low:find(p, 1, true) then return true end
        end
        return false
    end
    local function fmt(v)
        local tv = type(v)
        if tv == "string" then
            if #v > 160 then return string.format("%q...(%d chars)", v:sub(1, 160), #v) end
            return string.format("%q", v)
        end
        if tv == "number" or tv == "boolean" or tv == "nil" then return tostring(v) end
        if tv == "table" then
            local ok, s = pcall(function() return HttpService:JSONEncode(v) end)
            if ok and s and #s <= 240 then return s end
            return "{table}"
        end
        return tostring(v)
    end

    local function scanTable(label, root, maxDepth)
        local seen, hits, scanned = {}, 0, 0
        local function walk(tbl, path, depth)
            if type(tbl) ~= "table" or seen[tbl] or depth > maxDepth then return end
            seen[tbl] = true
            for k, v in pairs(tbl) do
                if type(k) == "string" or type(k) == "number" then
                    scanned = scanned + 1
                    local p = path .. "." .. tostring(k)
                    if isRelated(k) then
                        hits = hits + 1
                        print(("[AutoBoss][Scan] %s = %s"):format(p, fmt(v)))
                    end
                    if type(v) == "table" and depth < maxDepth then walk(v, p, depth + 1) end
                end
            end
        end
        walk(root, label, 0)
        return hits, scanned
    end

    local function scanAttributes(label, inst)
        if not inst then return end
        local attrs = {}
        local ok = pcall(function()
            for k, v in pairs(inst:GetAttributes()) do attrs[k] = v end
        end)
        local names = {}
        for k in pairs(attrs) do table.insert(names, tostring(k)) end
        table.sort(names)
        print(("[AutoBoss][Scan] %s attributes (%d): %s"):format(label, #names, #names > 0 and table.concat(names, ", ") or "(none)"))
        local hits = scanTable(label .. ".Attributes", attrs, 2)
        if hits == 0 and #names > 0 then
            print(("[AutoBoss][Scan] %s: no boss/cooldown attribute"):format(label))
        end
    end

    local function scanReplicas()
        local rs = game:GetService("ReplicatedStorage")
        for _, name in ipairs({ "ReplicaClient", "ReplicaShared" }) do
            local mod = rs:FindFirstChild(name)
            if mod and mod:IsA("ModuleScript") then
                local ok, api = pcall(require, mod)
                if ok and type(api) == "table" then
                    local keys = {}
                    for k, v in pairs(api) do table.insert(keys, tostring(k) .. ":" .. type(v)) end
                    table.sort(keys)
                    print(("[AutoBoss][Scan] %s API keys: %s"):format(name, table.concat(keys, ", ")))
                    local hits = scanTable(name, api, 3)
                    if hits == 0 then print(("[AutoBoss][Scan] %s: no boss/cooldown field in module table"):format(name)) end
                else
                    print(("[AutoBoss][Scan] require %s failed: %s"):format(name, tostring(api)))
                end
            end
        end
        if type(getgc) ~= "function" then
            print("[AutoBoss][Scan] getgc not available, cannot scan Replica runtime tables")
            return
        end
        local okGC, gc = pcall(getgc)
        if not okGC or type(gc) ~= "table" then
            print("[AutoBoss][Scan] getgc failed")
            return
        end
        local seen, replicaCount, relatedCount, visited = {}, 0, 0, 0
        local function replicaClass(t)
            local cl = t.Class or t._Class or t.class
            if type(cl) == "string" and (t.Data ~= nil or t._Data ~= nil or t.data ~= nil or t.Tags ~= nil or t._Tags ~= nil) then
                return cl
            end
            return nil
        end
        local function walk(tbl, path, depth)
            if type(tbl) ~= "table" or seen[tbl] or depth > 4 or visited > 4000 then return end
            seen[tbl] = true
            visited = visited + 1
            for k, v in pairs(tbl) do
                if type(k) == "string" or type(k) == "number" then
                    local p = path .. "." .. tostring(k)
                    if isRelated(k) then
                        relatedCount = relatedCount + 1
                        print(("[AutoBoss][Scan] %s = %s"):format(p, fmt(v)))
                    end
                    if type(v) == "table" and depth < 4 then walk(v, p, depth + 1) end
                end
            end
        end
        for _, obj in ipairs(gc) do
            if type(obj) == "table" and not seen[obj] then
                local cl = nil
                pcall(function() cl = replicaClass(obj) end)
                if cl then
                    replicaCount = replicaCount + 1
                    local tags = nil
                    pcall(function() tags = obj.Tags or obj._Tags end)
                    print(("[AutoBoss][Scan] Replica-like table Class=%s Tags=%s"):format(tostring(cl), fmt(tags)))
                    walk(obj, "Replica[" .. tostring(cl) .. "]", 0)
                else
                    -- ตาราง GC ทั่วไป: ดูเฉพาะ key ที่เกี่ยวกับบอส/cooldown โดยตรง
                    local keysFound = {}
                    pcall(function()
                        for k, v in pairs(obj) do
                            if (type(k) == "string" or type(k) == "number") and isRelated(k) then
                                table.insert(keysFound, { k = k, v = v })
                            end
                        end
                    end)
                    for _, kv in ipairs(keysFound) do
                        relatedCount = relatedCount + 1
                        print(("[AutoBoss][Scan] GCtable.%s = %s (type=%s)"):format(tostring(kv.k), fmt(kv.v), type(kv.v)))
                    end
                end
            end
        end
        print(("[AutoBoss][Scan] getgc entries=%d replica-like=%d related-keys=%d visited-tables=%d"):format(#gc, replicaCount, relatedCount, visited))
        if relatedCount == 0 then
            print("[AutoBoss][Scan] no boss/cooldown field found in Replica/GC tables")
        end
    end

    local function run()
        print("[AutoBoss][Scan] ===== scan boss cooldown sources =====")
        pcall(scanAttributes, "Player", lp)
        if lp and lp.Character then pcall(scanAttributes, "Character", lp.Character) end
        pcall(scanReplicas)
        print("[AutoBoss][Scan] ===== scan done =====")
    end
    return { run = run }
end)()

-- โหมดทดสอบเล็ก ๆ: เช็คว่าติด cooldown บอสได้ผ่าน PartyService.CreateParty โดยไม่ต้องบินไปประตูไหม
local lastCooldownTestUntil = -1
local function fmtRet(v)
    if type(v) == "table" then
        local ok, s = pcall(function() return HttpService:JSONEncode(v) end)
        if ok and s then return s end
    end
    return tostring(v)
end
local function testCooldownRemote()
    if not CFG.testCooldown then return end
    if lastCooldownTestUntil == CFG.cooldownUntil then return end
    lastCooldownTestUntil = CFG.cooldownUntil
    local rf = getKnitRF("PartyService", "CreateParty")
    local leaveRf = getKnitRF("PartyService", "Leave")
    pcall(bossScan.run)
    local before = notificationTexts()
    print("[AutoBoss][TestCooldown] CreateParty from far (not at gate)...")
    local ok, ret = callRemote(rf, CFG.bossName)
    print(("[AutoBoss][TestCooldown] CreateParty ok=%s return=%s"):format(tostring(ok), fmtRet(ret)))
    -- รอข้อความแจ้งเตือนใหม่สูงสุด 2 วิ
    local newOnes, t0 = {}, os.clock()
    while os.clock() - t0 < 2 and alive do
        task.wait(0.1)
        for l, t in pairs(notificationTexts()) do
            if before[l] ~= t and not newOnes[t] then
                newOnes[t] = true
                print(("[AutoBoss][TestCooldown] notification=%q"):format(t))
            end
        end
        if next(newOnes) then break end
    end
    if not next(newOnes) then
        print("[AutoBoss][TestCooldown] no new notification text seen")
    end
    for _, l in ipairs(cooldownLabels()) do
        if labelVisible(l) then
            print(("[AutoBoss][TestCooldown] cooldown label=%q"):format(tostring(l.Text)))
        end
    end
    task.wait(0.2)
    local lok, lret = callRemote(leaveRf)
    print(("[AutoBoss][TestCooldown] Leave ok=%s return=%s"):format(tostring(lok), fmtRet(lret)))
end

------------------------------------------------------------
-- 7) parry integration
------------------------------------------------------------
local function parryApi()
    local ap = Addons.parry
    if ap and ap.setEnabled then return ap end
    return nil
end

-- เปิด parry ให้ชั่วคราวผ่าน setForced (ไม่แตะค่าที่ผู้ใช้ตั้ง ไม่เซฟลงไฟล์)
-- คืน true ถ้าเราเป็นคนบังคับเปิด (ต้องเรียก forceParryRestore ตอนจบ)
local function forceParryOn()
    if not CFG.forceParry then return false end
    local ap = parryApi()
    if not ap or not ap.setForced then return false end
    local userOn = false
    if ap.getEnabled then
        local ok, v = pcall(ap.getEnabled)
        if ok then userOn = v and true or false end
    end
    if userOn then return false end
    pcall(ap.setForced, true)
    return true
end

local function forceParryRestore(changed)
    if not changed then return end
    local ap = parryApi()
    if ap and ap.setForced then pcall(ap.setForced, false) end
end

------------------------------------------------------------
-- 8) fight
------------------------------------------------------------
-- กดสกิล Z ตอนตีบอส (cooldown 6 วิ)
-- ปุ่มสกิลในเกม: PlayerGui.SkillKeybinds.SkillA (TextButton) ลูกContainer.Z ชื่อสกิล Thousand Punch
local skillReadyAt = 0
local function skillButton()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    local keybinds = pg:FindFirstChild("SkillKeybinds", true)
    if keybinds then
        local btn = keybinds:FindFirstChild("SkillA", true)
        if btn and btn:IsA("GuiButton") then return btn end
    end
    local btn = pg:FindFirstChild("SkillA", true)
    if btn and btn:IsA("GuiButton") then return btn end
    return nil
end

local function clickSkillButton(btn)
    if not btn or not btn.Parent then return false end
    local sent = false
    -- วิธีหลัก: ยิงสัญญาณ Activated ของปุ่มตรงๆ
    if type(firesignal) == "function" then
        sent = pcall(firesignal, btn.Activated)
    end
    -- วิธีสำรอง: คลิกเมาส์ที่กลางปุ่มผ่าน VirtualInputManager
    if not sent and VIM then
        local pos = btn.AbsolutePosition
        local size = btn.AbsoluteSize
        local x = math.floor(pos.X + size.X / 2)
        local y = math.floor(pos.Y + size.Y / 2)
        sent = pcall(function()
            VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
            task.delay(0.08, function()
                pcall(function()
                    VIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
                end)
            end)
        end)
    end
    return sent
end

local function useSkillZ()
    if os.clock() < skillReadyAt then return false end
    skillReadyAt = os.clock() + 6
    local sent = clickSkillButton(skillButton())
    if not sent and VIM then
        sent = pcall(function()
            VIM:SendKeyEvent(true, Enum.KeyCode.Z, false, game)
        end)
        if sent then
            task.delay(0.08, function()
                pcall(function()
                    VIM:SendKeyEvent(false, Enum.KeyCode.Z, false, game)
                end)
            end)
        end
    end
    if not sent and type(keypress) == "function" then
        local zKey = Enum.KeyCode.Z.Value
        sent = pcall(keypress, zKey)
        if sent and type(keyrelease) == "function" then
            task.delay(0.08, function()
                pcall(keyrelease, zKey)
            end)
        end
    end
    return sent
end

local function fightBoss()
    local parryChanged = forceParryOn()
    skillReadyAt = 0
    local t0 = os.clock()

    while alive and CFG.enabled and farmRunning() do
        if cometActive() then break end
        if not playerAlive() then
            setStatus("ตัวละครตาย รอเกิด")
            task.wait(0.5)
        elseif os.clock() - t0 > CFG.fightTimeout then
            setStatus("ครบเวลาต่อสู้ จบรอบ")
            break
        else
            local boss = findBoss()
            if not boss then
                setStatus("บอสหายแล้ว จบรอบ")
                break
            end

            local root = hrp()
            if not root then
                task.wait(0.2)
            else
                local shield = nearestShield(root.Position)
                if shield then
                    -- ขุดเสาโล่ก่อน บอสจะหายอมตะ
                    setStatus("ขุดเสาโล่บอส")
                    if not isPickaxe(heldTool()) then
                        equipKind(true)
                    end
                    local sp = shield.Position
                    local dir = root.Position - sp
                    dir = Vector3.new(dir.X, 0, dir.Z)
                    if dir.Magnitude < 0.5 then dir = Vector3.new(1, 0, 0) end
                    local stand = sp + dir.Unit * 5 + Vector3.new(0, 1.5, 0)
                    if (root.Position - stand).Magnitude > 3 then
                        flyTo(stand, 2.5, 12, function()
                            return shield.Parent ~= nil and not looksBroken(shield)
                        end, true)
                    end
                    -- เลือด totem หมดแล้ว ให้ไปตีบอสต่อทันที
                    if not looksBroken(shield) then
                        local r2 = hrp()
                        if r2 then facePosition(sp) end
                        if isPickaxe(heldTool()) then
                            activateTool("Pickaxe")
                        end
                        task.wait(hitDelay())
                    end
                else
                    local bp = bossPart(boss)
                    if bp then
                        setStatus("ตีบอส")
                        if not heldWeapon() then
                            equipKind(false)
                        end
                        if not heldWeapon() then
                            setStatus("ไม่มีอาวุธในกระเป๋า")
                            task.wait(0.5)
                        else
                            local dir = root.Position - bp.Position
                            dir = Vector3.new(dir.X, 0, dir.Z)
                            if dir.Magnitude < 0.5 then dir = Vector3.new(1, 0, 0) end
                            local stand = bp.Position + dir.Unit * 5
                            stand = Vector3.new(stand.X, bp.Position.Y, stand.Z)
                            local dist = (root.Position - bp.Position).Magnitude
                            if dist > 10 then
                                flyTo(stand, 3, 12, nil, true)
                            end
                            local r2 = hrp()
                            if r2 then facePosition(bp.Position) end
                            activateTool("Weapon")
                            useSkillZ()
                            task.wait(hitDelay())
                        end
                    else
                        task.wait(0.2)
                    end
                end
            end
        end
    end

    forceParryRestore(parryChanged)
    -- ปล่อย hover/tween หลังจบการสู้ ไม่งั้น CFrame ค้างหน้า arena เกมดึงตัวกลับเกาะเริ่มต้นไม่ได้
    local ms = Addons.ms
    if ms and ms.cancelTween then pcall(ms.cancelTween) end
end

------------------------------------------------------------
-- 9) one boss cycle
------------------------------------------------------------
local function onCooldownNow()
    return os.time() < CFG.cooldownUntil
end

-- รอบบอสล้มติดกันหลายครั้ง (ไม่เจอ gate / บินไปไม่ถึง / ไม่เจอบอสในห้อง ฯลฯ) = พักบอสชั่วคราว
-- ระหว่างพัก shouldRun() เป็น false -> farm ของ TheForge กลับมาทำงาน ไม่ยืนนิ่งรอบอส
local failStreak, pauseCount, failPauseUntil = 0, 0, 0
local function onFailPause()
    return os.time() < failPauseUntil
end
local function resetFail()
    failStreak, pauseCount, failPauseUntil = 0, 0, 0
end
local function noteFail()
    failStreak = failStreak + 1
    if failStreak < math.max(1, CFG.failLimit) then return end
    pauseCount = pauseCount + 1
    -- พักนานขึ้นเท่าตัวทุกครั้งที่ล้มซ้ำ (สูงสุด 1800 วิ) กันเสียเวลาบินไปลองใหม่ถี่ๆ
    local sec = math.floor(math.min(1800, CFG.failPauseSec * (2 ^ (pauseCount - 1))))
    failPauseUntil = os.time() + sec
    failStreak = 0
    setStatus(string.format("Boss ล้มติดกัน พักบอส %d วิ แล้วกลับไป farm / boss failing, pausing %ds", sec, sec))
    print(string.format("[AutoBoss] cycle failed %d times in a row -> pause boss %ds, farm continues", CFG.failLimit, sec))
end

-- 2-4) สร้างห้อง + รอวาร์ป (คืน "ok" / "cooldown" / "none"/"off")
local function enterRoom(baseline)
    setStatus("สร้างปาร์ตี้ " .. CFG.bossName)
    local ok, err = callRemote(getKnitRF("PartyService", "CreateParty"), CFG.bossName)
    if not ok and CFG.debug then print("[AutoBoss] CreateParty: " .. tostring(err)) end
    task.wait(0.5)
    if hasNewCooldown(baseline) then return "cooldown" end
    if not (alive and CFG.enabled and farmRunning()) then return "off" end

    setStatus("เลือกระดับ " .. CFG.tier)
    callRemote(getKnitRF("PartyService", "SetTier"), CFG.tier)
    task.wait(0.4)
    if hasNewCooldown(baseline) then return "cooldown" end
    if not (alive and CFG.enabled and farmRunning()) then return "off" end

    -- ฟัง BossSpawnService.RE.ArenaLoading / ArenaReady เพื่อรู้ว่าเกมวาร์ปเข้า arena แล้ว
    local arenaSeen = false
    local arenaConns = {}
    local function listenArena(name)
        local ev = getKnitRE("BossSpawnService", name)
        if not ev then return end
        local ok2, conn = pcall(function()
            return ev.OnClientEvent:Connect(function()
                arenaSeen = true
                setStatus("เกมกำลังเข้า arena (" .. name .. ")")
            end)
        end)
        if ok2 and conn then table.insert(arenaConns, conn) end
    end
    listenArena("ArenaLoading")
    listenArena("ArenaReady")

    setStatus("ยืนยันสร้างห้อง รอวาร์ป")
    callRemote(getKnitRF("PartyService", "Activate"))

    local t0 = os.clock()
    local waitLimit = 7.5 -- รอเกมดึงตัวเข้าห้องบอส 7.5 วิ
    while os.clock() - t0 < waitLimit and alive and CFG.enabled and farmRunning() do
        if hasNewCooldown(baseline) then break end
        if findBoss() then break end
        task.wait(0.1)
    end
    for _, c in ipairs(arenaConns) do pcall(function() c:Disconnect() end) end
    if hasNewCooldown(baseline) then return "cooldown" end
    if not (alive and CFG.enabled and farmRunning()) then return "off" end
    if not findBoss() then
        setStatus("ไม่เจอบอสในห้อง รอรอบหน้า")
        task.wait(1)
        return "none"
    end
    return "ok"
end

local function cycle()
    if sellRunning then return end
    if cometActive() then return end
    if Addons.potion and Addons.potion.isBusy and Addons.potion.isBusy() then return end
    if Addons.forge and Addons.forge.isBusy and Addons.forge.isBusy() then return end
    if not playerAlive() then
        setStatus("รอตัวละครเกิด")
        return
    end

    -- ตรวจ remote ก่อน
    if not getKnitRF("PartyService", "CreateParty")
        or not getKnitRF("PartyService", "SetTier")
        or not getKnitRF("PartyService", "Activate") then
        setStatus("ไม่พบ PartyService remote")
        task.wait(1)
        return "fail"
    end

    local gate = gatePart()
    if not gate then
        setStatus("ไม่เจอ Boss Gate")
        task.wait(1)
        return "fail"
    end

    -- 1) บินไปที่ Boss Gate
    setStatus("บินไปที่ Boss Gate")
    if not flyTo(gate.Position, 6, 30) then
        if cometActive() then return end -- comet มาแทรก ไม่นับว่าล้ม
        if not (alive and CFG.enabled and farmRunning() and playerAlive()) then return end -- ปิด/ตาย ไม่นับ
        setStatus("บินไปไม่ถึง")
        return "fail"
    end
    if not (alive and CFG.enabled and farmRunning()) then return end
    task.wait(0.25)

    -- ถึงจุดนี้ถือว่าเริ่มรอบบอสแล้ว: AutoComet ต้องหยุดรอจนจบรอบ
    bossCycleActive = true
    local baseline = snapshotCooldown()

    -- ระหว่างสร้างห้อง/รอวาร์ป ห้าม tween/hover (กัน CFrame lock ทับการวาร์ป)
    setRoomLock(true)
    local ok, res = pcall(enterRoom, baseline)
    setRoomLock(false)
    if not ok then bossCycleActive = false; error(res) end
    if res == "cooldown" then bossCycleActive = false; onCooldown(); return "ok" end
    if res ~= "ok" then bossCycleActive = false; return (res == "none") and "fail" or nil end

    -- 5-6) ตีบอส / ขุดเสาโล่
    setStatus("เข้าห้องบอสแล้ว")
    fightBoss()
    -- รอเกมดึงตัวกลับเกาะเริ่มต้น 7.5 วิ ก่อนคืนการทำงานให้ฟาร์ม/รอบถัดไป
    -- (กัน tween ไป lock CFrame ทับการวาร์ป)
    local waitLeft = 7.5
    while waitLeft > 0 and alive and CFG.enabled and farmRunning() do
        local step = math.min(0.2, waitLeft)
        task.wait(step)
        waitLeft = waitLeft - step
    end
    bossCycleActive = false
    if hasNewCooldown(baseline) then onCooldown() end
    return "ok"
end

task.spawn(function()
    while alive do
        if not CFG.enabled or not farmRunning() then
            task.wait(0.2)
        elseif onCooldownNow() then
            -- ระหว่าง cooldown: ไม่ทำงานบอส เพื่อให้ farm ของ TheForge ทำงานต่อได้
            if CFG.testCooldown then
                local okTest, errTest = pcall(testCooldownRemote)
                if not okTest then print("[AutoBoss][TestCooldown] error: " .. tostring(errTest)) end
            end
            task.wait(1)
        elseif onFailPause() then
            -- พักเพราะล้มติดกัน: ปล่อยให้ farm ทำงาน ครบเวลาแล้วค่อยลองบอสใหม่
            task.wait(1)
        else
            local ok, res = pcall(cycle)
            if not ok then
                bossCycleActive = false
                roomLock = false
                forceParryRestore(true) -- error กลางสู้: ปิด parry ที่เราบังคับเปิดไว้
                setStatus("error: " .. tostring(res))
                if CFG.debug then print("[AutoBoss] error: " .. tostring(res)) end
                noteFail()
                task.wait(1.5)
            elseif res == "fail" then
                noteFail()
            elseif res == "ok" then
                failStreak, pauseCount = 0, 0
            end
            task.wait(2)
        end
    end
end)

------------------------------------------------------------
-- 11) hotkey / shutdown
------------------------------------------------------------
local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local keyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or not alive then return end
    if input.KeyCode == Enum.KeyCode.B then
        CFG.enabled = not CFG.enabled
        resetFail()
        updateStatus()
        syncUI()
    end
end)

Addons.boss = {
    stop = function()
        alive = false
        forceParryRestore(true)
        if keyConn then keyConn:Disconnect() end
    end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        resetFail() -- เปิด/ปิดเอง = เริ่มนับรอบล้มใหม่
        updateStatus()
        syncUI()
    end,
    getEnabled = function()
        return CFG.enabled
    end,
    -- true ระหว่างสร้างห้อง/รอวาร์ป (addon อื่นต้องไม่ tween/hover)
    isWarping = function()
        return roomLock
    end,
    -- true ตั้งแต่เข้าสู้บอสจนจบรอบ (AutoComet ต้องหยุดรอ ไม่แย่ง hover/tween)
    isBusy = function()
        return bossCycleActive
    end,
    -- true เมื่อเปิด AutoBoss และไม่ได้ติด cooldown (ถึงเวลาตีบอสแล้ว)
    shouldRun = function()
        return CFG.enabled and farmRunning() and not onCooldownNow() and not onFailPause()
    end,
    getTier = function()
        return CFG.tier
    end,
    setTier = function(v)
        local n = math.floor(tonumber(v) or CFG.tier)
        CFG.tier = math.clamp(n, 1, 4)
        saveConfig()
        syncUI()
    end,
    getCooldownWait = function()
        return CFG.cooldownWaitSec
    end,
    setCooldownWait = function(v)
        CFG.cooldownWaitSec = math.clamp(tonumber(v) or CFG.cooldownWaitSec, 600, 3600)
        saveConfig()
        syncUI()
    end,
    getStatus = function()
        return statusText
    end,
    -- เรียกเองได้จาก console: Addons.boss.scanBossCooldown()
    scanBossCooldown = function()
        pcall(bossScan.run)
    end,
}
task.defer(syncUI)
task.defer(function()
    task.wait(2)
    if alive then pcall(bossScan.run) end
end)

end)()

-- ============================================================
-- 3) AUTO COMET
-- ============================================================

;(function()
--[[
  The Forge | Auto Comet (addon)
  ใช้ร่วมกับ TheForge.lua, AutoParry.lua, AutoBoss.lua
  Use together with TheForge.lua, AutoParry.lua, AutoBoss.lua

  วิธีใช้ / how to use:
    1) รัน TheForge.lua ก่อน
    2) รัน AutoParry.lua / AutoBoss.lua (ถ้าใช้)
    3) รันสคริปต์นี้ "หลัง" สุดท้าย
    4) การ์ด Auto comet / Comet hit delay จะโผล่ในเมนู TheForge
       ถ้าไม่เจอเมนู จะสร้างกล่องเล็กๆ ให้แทน

  ทำอะไร:
    - เฝ้า workspace.CometRocks ถ้ามี CometRock (เช่น CometRock, CometRock2)
    - บินไปที่ Comet Rock แล้วถือพิกแอกซ์ตีจนแตก/หายไป
    - ทำก่อนงานอื่น: AutoBoss จะหยุดรอระหว่างมี Comet Rock
    - เปิด/ปิดด้วยการ์ด หรือปุ่ม C

  หมายเหตุ:
    - Comet Rock ตกจากฟ้า สคริปต์จะตามตำแหน่งล่าสุดทุกเฟรม
    - ถ้าตีแล้วไม่แตกภายใน 25 วิ จะข้ามก้อนนั้นกันค้าง
    - ถ้า TheForge กำลัง farm rock/monster อยู่แล้วแย่งกันเคลื่อนตัว
      ให้ปิด farm ชั่วคราวระหว่างตี comet หรือรวมสคริปต์เข้าด้วยกัน
]]

if not game:IsLoaded() then game.Loaded:Wait() end

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local lp = Players.LocalPlayer

------------------------------------------------------------
-- 1) CONFIG
------------------------------------------------------------
local CFG = {
    enabled = true,      -- เปิด auto comet
    flySpeed = 90,       -- ความเร็วบินไป comet (studs/วิ)
    standoff = 5,        -- ระยะยืนตี (studs)
    hitDelayMs = 250,    -- ระยะห่างระหว่างการตี (ms)
    cometTimeout = 25,   -- ตีไม่แตกภายในกี่วิ แล้วข้าม
    debug = false,       -- พิมพ์ log ใน console
}

-- config รวมไฟล์เดียวกับตัวหลัก (ForgeMineSell_config.json หัวข้อ addons.comet)
Addons.cfg.comet = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("comet", "AutoComet_config.json")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()
CFG.flySpeed = math.clamp(tonumber(CFG.flySpeed) or 90, 20, 300)
CFG.standoff = math.clamp(tonumber(CFG.standoff) or 5, 1, 30)
CFG.hitDelayMs = math.clamp(math.floor(tonumber(CFG.hitDelayMs) or 250), 80, 2000)
CFG.cometTimeout = math.clamp(tonumber(CFG.cometTimeout) or 25, 5, 120)

------------------------------------------------------------
-- 2) state / helpers
------------------------------------------------------------
local alive = true
local active = false
-- ทำงานเฉพาะเมื่อกด Start Farm ใน TheForge แล้วเท่านั้น
local function farmRunning()
    local ms = Addons.ms
    return ms ~= nil and ms.isRunning ~= nil and ms.isRunning() == true
end
local statusText = "รอ Comet Rock"
local updateStatus = function() end

local function setStatus(s)
    statusText = s
    if CFG.debug then print("[AutoComet] " .. tostring(s)) end
    local ms = Addons.ms
    if ms and ms.setStatus then pcall(ms.setStatus, s) end
    updateStatus()
end

local function char()
    return lp.Character
end

local function hrp()
    local c = char()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function humanoid()
    local c = char()
    return c and c:FindFirstChildOfClass("Humanoid")
end

local function playerAlive()
    local hum = humanoid()
    return hum ~= nil and hum.Health > 0
end

local function heldTool()
    local c = char()
    return c and c:FindFirstChildOfClass("Tool")
end

local function isPickaxe(t)
    return t ~= nil and (t.Name == "Pickaxe" or t.Name:lower():find("pickaxe", 1, true) ~= nil)
end

local function allTools()
    local list = {}
    local c = char()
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

local function findPickaxe()
    for _, t in ipairs(allTools()) do
        if isPickaxe(t) then return t end
    end
    return nil
end

local function equipTool(t)
    if not t then return false end
    local c = char()
    if t.Parent == c then return true end
    local hum = humanoid()
    if not hum then return false end
    pcall(function() hum:EquipTool(t) end)
    task.wait(0.12)
    return t.Parent == c
end

local function equipPickaxe()
    if isPickaxe(heldTool()) then return true end
    return equipTool(findPickaxe())
end

------------------------------------------------------------
-- 3) tool activation
------------------------------------------------------------
local function getToolRemote()
    local node = game:GetService("ReplicatedStorage")
    for _, name in ipairs({ "Shared", "Packages", "Knit", "Services", "ToolService", "RF" }) do
        if not node then return nil end
        node = node:FindFirstChild(name)
    end
    return node and node:FindFirstChild("ToolActivated")
end

local toolRemote = nil
local toolRemoteAt = 0

local function activatePickaxe()
    local now = os.clock()
    if not toolRemote or now - toolRemoteAt > 2 then
        toolRemote = getToolRemote()
        toolRemoteAt = now
    end
    if toolRemote then
        pcall(function()
            if toolRemote:IsA("RemoteEvent") then
                toolRemote:FireServer("Pickaxe")
            else
                toolRemote:InvokeServer("Pickaxe")
            end
        end)
    end
    local tool = heldTool()
    if tool then
        pcall(function() tool:Activate() end)
    end
end

------------------------------------------------------------
-- 4) comet helpers
------------------------------------------------------------
local ignored = setmetatable({}, { __mode = "k" })
local firstSeen = setmetatable({}, { __mode = "k" })

local function partOf(obj)
    if not obj then return nil end
    if obj:IsA("BasePart") then return obj end
    if obj:IsA("Model") and obj.PrimaryPart then return obj.PrimaryPart end
    return obj:FindFirstChildWhichIsA("BasePart", true)
end

local function isCometName(name)
    return name == "CometRock" or name:match("^CometRock%d+$") ~= nil
end

local function looksGone(obj)
    if not obj or not obj.Parent then return true end
    local mainPart = obj:IsA("BasePart") and obj or partOf(obj)
    if not mainPart or not mainPart.Parent then return true end
    if mainPart.Transparency >= 0.9 then return true end
    local h = mainPart:GetAttribute("Health") or mainPart:GetAttribute("HP")
        or obj:GetAttribute("Health") or obj:GetAttribute("HP")
    if type(h) == "number" and h <= 0 then return true end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("Humanoid") and d.Health <= 0 then return true end
        if d:IsA("BoolValue") and (d.Name == "Broken" or d.Name == "Dead") and d.Value then
            return true
        end
        if (d:IsA("NumberValue") or d:IsA("IntValue"))
            and (d.Name == "Health" or d.Name == "HP") and d.Value <= 0 then
            return true
        end
    end
    return false
end

local function findComets()
    local folder = workspace:FindFirstChild("CometRocks")
    if not folder then return {} end

    local list = {}
    local seen = {}

    local function add(obj)
        if seen[obj] or ignored[obj] then return end
        if looksGone(obj) then return end
        local part = partOf(obj)
        if not part or not part.Parent or looksGone(part) then return end
        seen[obj] = true
        table.insert(list, { model = obj, part = part })
    end

    for _, c in ipairs(folder:GetChildren()) do
        if isCometName(c.Name) then
            add(c)
        end
    end
    if #list == 0 then
        for _, d in ipairs(folder:GetDescendants()) do
            if (d:IsA("BasePart") or d:IsA("Model")) and isCometName(d.Name) then
                add(d)
            end
        end
    end
    return list
end

local function hasComet()
    return alive and CFG.enabled and farmRunning() and #findComets() > 0
end

local function checkTimeout(entry)
    local now = os.clock()
    local t = firstSeen[entry.model]
    if not t then
        firstSeen[entry.model] = now
        return false
    end
    if now - t > CFG.cometTimeout then
        ignored[entry.model] = true
        return true
    end
    return false
end

------------------------------------------------------------
-- 5) chase / mine comet
------------------------------------------------------------
local function facePosition(pos)
    local ms = Addons.ms
    if ms and ms.faceTo then
        ms.faceTo(pos, true) -- AutoComet เป็นเจ้าของการหัน (สิทธิ์สูงกว่า AutoParry)
        return
    end
    local root = hrp()
    if not root then return end
    local p = root.Position
    local flat = Vector3.new(pos.X, p.Y, pos.Z)
    if (flat - p).Magnitude > 0.1 then
        root.CFrame = CFrame.lookAt(p, flat)
    end
end

local function bossBusy()
    if sellRunning then return true end
    local ap = Addons.potion
    if ap and ap.isBusy and ap.isBusy() then return true end
    local af = Addons.forge
    if af and af.isBusy and af.isBusy() then return true end
    local ab = Addons.boss
    if not ab then return false end
    if ab.isBusy and ab.isBusy() then return true end
    return ab.isWarping ~= nil and ab.isWarping() == true
end

-- ใช้ tween เดียวกับ TheForge (hoverCF + CFG.tweenSpeed) ผ่าน __ForgeMS.tweenTo
-- บินตามตำแหน่งล่าสุดของ comet (comet ตกจากฟ้า ตำแหน่งเปลี่ยนได้)
local function flyToComet(entry)
    local ms = Addons.ms
    if not (ms and ms.tweenTo) then return false end
    return ms.tweenTo(function()
        local part = entry.part
        if not part or not part.Parent or looksGone(entry.model) or looksGone(part) then return nil end
        return part.Position
    end, CFG.standoff + 1.5, 15, function()
        local part = entry.part
        return alive and CFG.enabled and farmRunning() and playerAlive() and not bossBusy()
            and part ~= nil and part.Parent ~= nil
            and not looksGone(entry.model) and not looksGone(part)
    end)
end

local function huntComet()
    while alive and CFG.enabled and farmRunning() do
        -- AutoBoss กำลังสู้บอส/สร้างห้อง/วาร์ป: หยุดพักก่อน อย่าไป tween หรือตีทับ
        if bossBusy() then
            active = false
            return
        end
        local comets = findComets()
        if #comets == 0 then
            active = false
            setStatus("รอ Comet Rock")
            return
        end

        local root = hrp()
        if not root then
            task.wait(0.2)
        else
            local target, bestD = nil, math.huge
            for _, c in ipairs(comets) do
                local d = (c.part.Position - root.Position).Magnitude
                if d < bestD then
                    target = c
                    bestD = d
                end
            end

            if not target then
                task.wait(0.2)
            elseif checkTimeout(target) then
                setStatus("ข้าม Comet Rock ที่ค้าง")
            else
                active = true
                setStatus("เจอ Comet Rock — บินไปตีก่อน")
                if not playerAlive() then
                    task.wait(0.3)
                else
                    local tp = target.part.Position
                    local dist = (root.Position - tp).Magnitude
                    if dist > CFG.standoff + 3 then
                        flyToComet(target)
                    end

                    if not (alive and CFG.enabled and farmRunning()) then break end
                    if target.part.Parent and not looksGone(target.model) and not looksGone(target.part) then
                        if equipPickaxe() then
                            local r2 = hrp()
                            if r2 then facePosition(target.part.Position) end
                            activatePickaxe()
                        else
                            setStatus("ไม่มีพิกแอกซ์ในกระเป๋า")
                            task.wait(0.5)
                        end
                    end
                    task.wait(CFG.hitDelayMs / 1000)
                end
            end
        end
    end
end

task.spawn(function()
    while alive do
        if not CFG.enabled or not farmRunning() then
            active = false
            task.wait(0.2)
        elseif bossBusy() then
            active = false
            task.wait(0.2)
        else
            local ok, err = pcall(function()
                if #findComets() > 0 then
                    huntComet()
                else
                    active = false
                    if statusText ~= "รอ Comet Rock" then
                        setStatus("รอ Comet Rock")
                    end
                    task.wait(0.1)
                end
            end)
            if not ok then
                setStatus("error: " .. tostring(err))
                if CFG.debug then print("[AutoComet] error: " .. tostring(err)) end
                task.wait(1)
            end
        end
    end
end)

------------------------------------------------------------
-- 7) hotkey / shutdown
------------------------------------------------------------
local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local keyConn = UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed or not alive then return end
    if input.KeyCode == Enum.KeyCode.C then
        CFG.enabled = not CFG.enabled
        if not CFG.enabled then setStatus("ปิด / off") end
        saveConfig()
        updateStatus()
        syncUI()
    end
end)

Addons.comet = {
    stop = function()
        alive = false
        if keyConn then keyConn:Disconnect() end
    end,
    hasComet = function()
        return hasComet()
    end,
    isActive = function()
        return active
    end,
    getEnabled = function()
        return CFG.enabled
    end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        if not CFG.enabled then setStatus("ปิด / off") end
        saveConfig()
        updateStatus()
        syncUI()
    end,
    getHitDelay = function()
        return CFG.hitDelayMs
    end,
    setHitDelay = function(v)
        CFG.hitDelayMs = math.clamp(tonumber(v) or CFG.hitDelayMs, 0, 2000)
        saveConfig()
        syncUI()
    end,
    getStatus = function()
        return statusText
    end,
}
task.defer(syncUI)

end)()

-- ============================================================
-- 4) AUTO POTION
-- ============================================================

;(function()
local Players = game:GetService("Players")
local lp = Players.LocalPlayer

local CFG = {
    enabled = true,      -- เปิด auto potion
    intervalMin = 3,     -- กิน potion ทุกกี่นาที (1-5)
    buyCount = 3,        -- ซื้อ potion เพิ่มกี่ชิ้นเมื่อหมด (1-10)
    debug = false,
}

Addons.cfg.potion = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("potion", "AutoPotion_config.json")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()
CFG.intervalMin = math.clamp(math.floor(tonumber(CFG.intervalMin) or 3), 1, 5)
CFG.buyCount = math.clamp(math.floor(tonumber(CFG.buyCount) or 3), 1, 10)

local alive = true
local tripActive = false
local statusText = "Potion: พร้อม"
local POTIONS = {
    { id = "LuckPotion2", label = "Luck Potion II" },
    { id = "MinerPotion2", label = "Miner Potion II" },
}

local function farmRunning()
    local ms = Addons.ms
    return ms ~= nil and ms.isRunning ~= nil and ms.isRunning() == true
end

local function setStatus(s)
    statusText = s
    if CFG.debug then print("[AutoPotion] " .. tostring(s)) end
    local ms = Addons.ms
    if ms and ms.setStatus then pcall(ms.setStatus, s) end
end

local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local function hrp()
    local c = lp.Character
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function playerAlive()
    local c = lp.Character
    local hum = c and c:FindFirstChildOfClass("Humanoid")
    return hum ~= nil and hum.Health > 0
end

local function getToolRemote()
    local node = game:GetService("ReplicatedStorage")
    for _, name in ipairs({ "Shared", "Packages", "Knit", "Services", "ToolService", "RF" }) do
        if not node then return nil end
        node = node:FindFirstChild(name)
    end
    local rf = node and node:FindFirstChild("ToolActivated")
    return rf
end

local toolRemote = nil
local toolRemoteAt = 0
local function activatePotion(name)
    local now = os.clock()
    if not toolRemote or now - toolRemoteAt > 5 then
        toolRemote = getToolRemote()
        toolRemoteAt = now
    end
    if not toolRemote then return false end
    local ok = pcall(function()
        if toolRemote:IsA("RemoteEvent") then
            toolRemote:FireServer(name)
        else
            toolRemote:InvokeServer(name)
        end
    end)
    return ok
end

local function getPurchaseRemote()
    local node = game:GetService("ReplicatedStorage")
    for _, name in ipairs({ "Shared", "Packages", "Knit", "Services", "ProximityService", "RF" }) do
        if not node then return nil end
        node = node:FindFirstChild(name)
    end
    return node and node:FindFirstChild("Purchase")
end

local function parseDuration(text)
    local nums = {}
    for n in tostring(text or ""):gmatch("%d+") do
        nums[#nums + 1] = tonumber(n)
    end
    if #nums >= 3 then return nums[1] * 3600 + nums[2] * 60 + nums[3] end
    if #nums == 2 then return nums[1] * 60 + nums[2] end
    return nil
end

local function perkRemaining(name)
    local perks = workspace:FindFirstChild("Perks")
    if not perks then return nil end
    local frame = perks:FindFirstChild(name)
    if not frame then return nil end
    local lab = frame:FindFirstChild("Duration", true)
    if not lab then return nil end
    return parseDuration(lab.Text)
end

-- ลองกิน potion: ดูจาก Perks.Duration ว่าเวลารีเซ็ตขึ้นหรือมีผลขึ้นมาใหม่
-- ถ้าไม่มีผลโผล่มา = ของหมด
local function consumePotion(p)
    if not activatePotion(p.id) then return false end
    local before = perkRemaining(p.id)
    task.wait(1.1)
    local after = perkRemaining(p.id)
    if after == nil then return false end
    if before == nil then return true end
    return after >= before
end

local function higherPriorityBusy()
    local af = Addons.forge
    if af and af.isBusy and af.isBusy() then return true end
    local ac = Addons.comet
    if ac and ac.hasComet then
        local ok, v = pcall(ac.hasComet)
        if ok and v then return true end
    end
    local ab = Addons.boss
    if ab then
        local ok, v = pcall(function()
            if ab.isBusy and ab.isBusy() then return true end
            if ab.isWarping and ab.isWarping() then return true end
            if ab.shouldRun and ab.shouldRun() then return true end
            return false
        end)
        if ok and v then return true end
    end
    return false
end

local function findShop(potionName)
    local folder = workspace:FindFirstChild("Proximity")
    local model = folder and folder:FindFirstChild(potionName)
    if not model then
        local ok, found = pcall(function()
            for _, d in ipairs(workspace:GetDescendants()) do
                if d.Name == potionName and (d:IsA("Model") or d:IsA("BasePart")) then
                    return d
                end
            end
        end)
        if ok then model = found end
    end
    if not model then return nil, nil end
    local part = model:IsA("BasePart") and model or model.PrimaryPart
    if not part then part = model:FindFirstChildWhichIsA("BasePart", true) end
    local prompt = model:FindFirstChildOfClass("ProximityPrompt")
    if not prompt then prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true) end
    return part, prompt
end

local function firePrompt(prompt)
    if not prompt then return false end
    if type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        if ok then return true end
    end
    local ok = pcall(function()
        prompt:InputHoldBegin()
        task.wait(0.05)
        prompt:InputHoldEnd()
    end)
    return ok
end

local function shopAlive()
    return alive and CFG.enabled and farmRunning() and playerAlive() and tripActive
end

local function buyPotion(p)
    local part, prompt = findShop(p.id)
    if not part or not prompt then
        setStatus("Potion: ไม่เจอร้าน " .. p.label)
        return false
    end
    local ms = Addons.ms
    if not (ms and ms.tweenTo) then return false end
    setStatus("Potion หมด — บินไปซื้อ " .. p.label)
    local ok = ms.tweenTo(part.Position, 5, 25, shopAlive)
    if not ok then return false end
    setStatus(("Potion: ซื้อ %s x%d"):format(p.label, CFG.buyCount))
    -- วิธีหลัก: เรียก remote ซื้อของร้านโดยตรง (ProximityService.RF.Purchase)
    local purchase = getPurchaseRemote()
    if purchase then
        local ok, res = pcall(function()
            if purchase:IsA("RemoteEvent") then
                purchase:FireServer(p.id, CFG.buyCount)
                return true
            end
            return purchase:InvokeServer(p.id, CFG.buyCount)
        end)
        if ok and res ~= false then
            task.wait(0.6)
            return true
        end
        if CFG.debug then print("[AutoPotion] Purchase failed: " .. tostring(res)) end
    end
    -- สำรอง: ยิง ProximityPrompt ที่ร้านทีละชิ้น
    local fired = 0
    for _ = 1, CFG.buyCount do
        if not (alive and CFG.enabled and farmRunning()) then break end
        if firePrompt(prompt) then fired = fired + 1 end
        task.wait(0.45)
    end
    return fired > 0
end

local function returnToFarm(startPos)
    local ms = Addons.ms
    if not (startPos and ms and ms.tweenTo) then return end
    setStatus("Potion: กลับไป farm ต่อ")
    ms.tweenTo(startPos, 4, 25, shopAlive)
end

local function cycle()
    if sellRunning then return false end
    if higherPriorityBusy() then return false end
    local missing = {}
    for _, p in ipairs(POTIONS) do
        if not (alive and CFG.enabled and farmRunning()) then return false end
        if not consumePotion(p) then missing[#missing + 1] = p end
    end
    if #missing == 0 then
        setStatus("Potion: กินแล้ว")
        return true
    end
    if higherPriorityBusy() then return false end
    tripActive = true
    local root = hrp()
    local startPos = root and root.Position
    for _, p in ipairs(missing) do
        if not (alive and CFG.enabled and farmRunning()) then break end
        if buyPotion(p) then pcall(consumePotion, p) end
    end
    if startPos and alive and CFG.enabled and farmRunning() then
        returnToFarm(startPos)
    end
    tripActive = false
    return true
end

task.spawn(function()
    local nextAt = 0
    local wasRunning = false
    while alive do
        if not CFG.enabled or not farmRunning() then
            wasRunning = false
            tripActive = false
            nextAt = 0
            task.wait(0.2)
        else
            local now = os.clock()
            if not wasRunning then
                wasRunning = true
                nextAt = now -- เช็คทันทีตอนเริ่ม farm ครั้งแรก
            end
            if now >= nextAt then
                local ok, res = pcall(cycle)
                tripActive = false
                if not ok then
                    setStatus("Potion error: " .. tostring(res))
                    if CFG.debug then print("[AutoPotion] error: " .. tostring(res)) end
                    nextAt = os.clock() + 10
                elseif res then
                    nextAt = os.clock() + CFG.intervalMin * 60
                else
                    nextAt = os.clock() + 3 -- ถูกบล็อก/ยังซื้อไม่ได้ ลองใหม่ใน 3 วิ
                end
            else
                task.wait(0.25)
            end
        end
    end
end)

Addons.potion = {
    stop = function()
        alive = false
        tripActive = false
    end,
    getEnabled = function()
        return CFG.enabled
    end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        if not CFG.enabled then setStatus("Potion: ปิด / off") end
        saveConfig()
        syncUI()
    end,
    getInterval = function()
        return CFG.intervalMin
    end,
    setInterval = function(v)
        CFG.intervalMin = math.clamp(math.floor(tonumber(v) or CFG.intervalMin), 1, 5)
        saveConfig()
        syncUI()
    end,
    getBuyCount = function()
        return CFG.buyCount
    end,
    setBuyCount = function(v)
        CFG.buyCount = math.clamp(math.floor(tonumber(v) or CFG.buyCount), 1, 10)
        saveConfig()
        syncUI()
    end,
    isBusy = function()
        return tripActive
    end,
    getStatus = function()
        return statusText
    end,
}
task.defer(syncUI)

end)()

-- 5) AUTO FORGE (100% Masterwork)
-- ============================================================

;(function()
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local lp = Players.LocalPlayer

local okSellVIM, SellVIM = pcall(function() return game:GetService("VirtualInputManager") end)
if not okSellVIM then SellVIM = nil end

local function guiShown(obj)
    if not obj or not obj.Parent then return false end
    local cur = obj
    while cur do
        if cur:IsA("LayerCollector") then
            if cur.Enabled == false then return false end
            break
        end
        if cur:IsA("GuiObject") then
            if cur.Visible == false then return false end
            if cur.AbsoluteSize.X <= 0 or cur.AbsoluteSize.Y <= 0 then return false end
        end
        cur = cur.Parent
    end
    return true
end

local function findClickableButton(obj)
    if not obj then return nil end
    if obj:IsA("GuiButton") then return obj end
    local up = obj.Parent
    for _ = 1, 4 do
        if not up then break end
        if up:IsA("GuiButton") then return up end
        up = up.Parent
    end
    for _, d in ipairs(obj:GetDescendants()) do
        if d:IsA("GuiButton") then return d end
    end
    return nil
end

local function guiSignalClick(obj)
    local btn = findClickableButton(obj)
    if not btn or not btn.Parent then return false end
    if firesignal then
        if pcall(firesignal, btn.MouseButton1Click) then return true end
        if pcall(firesignal, btn.Activated) then return true end
    end
    if getconnections then
        return pcall(function()
            for _, c in ipairs(getconnections(btn.MouseButton1Click)) do c:Fire() end
        end)
    end
    return false
end

local function guiClick(obj, signalOnly)
    if not obj or not obj.Parent then return false end
    if not signalOnly and SellVIM and guiShown(obj) then
        local pos, size = obj.AbsolutePosition, obj.AbsoluteSize
        if size.X > 0 and size.Y > 0 then
            local x = math.floor(pos.X + size.X / 2)
            local y = math.floor(pos.Y + size.Y / 2)
            local ok = pcall(function()
                SellVIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
            end)
            if ok then
                task.wait(0.05)
                pcall(function()
                    SellVIM:SendMouseButtonEvent(x, y, 0, false, game, 0)
                end)
                return true
            end
        end
    end
    return guiSignalClick(obj)
end

local CFG = {
    enabled = true,      -- เปิด auto forge
    itemType = "Weapon", -- Weapon / Armor
    oresPerForge = 4,    -- จำนวนแร่ต่อครั้ง 3-10
    perfect = true,      -- เล่นมินิเกม Melt/Pour/Hammer เป๊ะ 100%
    doMelt = true,       -- เปิด/ปิด Auto Melt
    doPour = true,       -- เปิด/ปิด Auto Pour
    doMold = true,       -- เปิด/ปิด Auto ทุบ Mold
    doHammer = true,     -- เปิด/ปิด Auto Hammer (โน้ต + SwordGlow)
    doAccept = true,     -- เปิด/ปิด Auto กด Accept
    selectedOres = {},   -- แร่ที่เลือกใช้ forge (ว่าง = ใช้ทั้งหมดที่มี)
    debug = false,
}

Addons.cfg.forge = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("forge")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then CFG[k] = v end
    end
end

loadConfig()
CFG.itemType = (CFG.itemType == "Armor") and "Armor" or "Weapon"
CFG.oresPerForge = math.clamp(math.floor(tonumber(CFG.oresPerForge) or 4), 3, 10)

local alive = true
local busy = false
local statusText = "Forge: พร้อม"
local crafted = 0
local failed = 0
local hookedModules = {}
local clickedNotes = {}
local nextHookAt = 0
local moldClickAt = 0
local lastMold = nil
local lastSword = nil
local lastPhase = nil
local hammerClickAt = 0

local knownOres = {}
for _, n in ipairs(WIKI_ORES) do knownOres[oreNameKey(n)] = true end
local function isKnownOre(name)
    return oreRarity[name] ~= nil or knownOres[oreNameKey(name)] == true
end

local function farmRunning()
    local ms = Addons.ms
    return ms ~= nil and ms.isRunning ~= nil and ms.isRunning() == true
end

local function log(msg)
    print("[ForgeMS][AutoForge] " .. tostring(msg))
    logToFile("[Forge] " .. tostring(msg))
end

local lastOnceMsg = ""
local function logOnce(msg)
    if msg ~= lastOnceMsg then
        lastOnceMsg = msg
        log(msg)
    end
end

local function recipeText(recipe)
    local parts = {}
    for k, v in pairs(recipe or {}) do parts[#parts + 1] = tostring(k) .. " x" .. tostring(v) end
    table.sort(parts)
    return table.concat(parts, ", ")
end

local function setStatus(s)
    statusText = s
    if CFG.debug then log(s) end
    local ms = Addons.ms
    if ms and ms.setStatus then pcall(ms.setStatus, s) end
end

local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local function charParts()
    local c = lp.Character
    if not c then return nil, nil, nil end
    return c, c:FindFirstChild("HumanoidRootPart"), c:FindFirstChildOfClass("Humanoid")
end

local function playerAlive()
    local _, _, hum = charParts()
    return hum ~= nil and hum.Health > 0
end

local function active()
    return alive and CFG.enabled and playerAlive()
end

local function serviceRF(service, name)
    local node = RS
    for _, k in ipairs({ "Shared", "Packages", "Knit", "Services", service, "RF" }) do
        if not node then return nil end
        node = node:FindFirstChild(k)
    end
    return node and node:FindFirstChild(name)
end

local function forgeGui()
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    return pg and pg:FindFirstChild("Forge")
end

local function findIn(root, name, class, visibleOnly)
    if not root then return nil end
    for _, d in ipairs(root:GetDescendants()) do
        if d.Name == name and (not class or d:IsA(class)) and (not visibleOnly or guiShown(d)) then
            return d
        end
    end
    return nil
end

local function forgeMainButton(root)
    root = root or forgeGui()
    if not root then return nil end
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("GuiButton") and d.Name == "Forge" then
            local title = d:FindFirstChild("Title", true)
            local txt = title and tostring(title.Text or "") or (d:IsA("TextButton") and tostring(d.Text or "") or "")
            if txt == "" or txt:upper():find("FORGE", 1, true) then return d end
        end
    end
    for _, d in ipairs(root:GetDescendants()) do
        if d:IsA("GuiButton") and guiShown(d) then
            local title = d:FindFirstChild("Title", true)
            local txt = title and tostring(title.Text or "") or (d:IsA("TextButton") and tostring(d.Text or "") or "")
            if txt:upper():find("FORGE", 1, true) then return d end
        end
    end
    return nil
end

local function isForgeUiOpen(fg)
    fg = fg or forgeGui()
    if not fg then return false, nil end
    if fg:IsA("ScreenGui") and fg.Enabled == false then return false, nil end
    local btn = forgeMainButton(fg)
    if btn and guiShown(btn) then return true, "button" end
    for _, d in ipairs(fg:GetDescendants()) do
        if (d.Name == "Ores" or d.Name == "ItemTypes") and d:IsA("GuiObject") and guiShown(d) then
            return true, d.Name
        end
    end
    return false, nil
end

local function endScreen()
    local fg = forgeGui()
    if not fg then return nil end
    local es = fg:FindFirstChild("EndScreen") or findIn(fg, "EndScreen")
    if es and guiShown(es) then return es end
    return nil
end

local function minigameVisible()
    local fg = forgeGui()
    if not fg then return nil end
    for _, n in ipairs({ "MeltMinigame", "PourMinigame", "HammerMinigame" }) do
        local f = fg:FindFirstChild(n) or findIn(fg, n)
        if f and guiShown(f) then return n end
    end
    return nil
end

local function forgeStation()
    local prox = workspace:FindFirstChild("Proximity")
    local model = prox and prox:FindFirstChild("Forge")
    if not model and prox then
        for _, c in ipairs(prox:GetChildren()) do
            if tostring(c.Name):lower():find("forge", 1, true) then model = c; break end
        end
    end
    if not model then return nil end
    local part = model:IsA("BasePart") and model or model.PrimaryPart
    if not part then part = model:FindFirstChildWhichIsA("BasePart", true) end
    local prompt = model:FindFirstChildOfClass("ProximityPrompt")
    if not prompt then prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true) end
    return model, part, prompt
end

local function firePrompt(prompt)
    if not prompt then return false end
    if type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        if ok then return true end
    end
    return pcall(function()
        prompt:InputHoldBegin()
        task.wait(0.05)
        prompt:InputHoldEnd()
    end)
end

local function openForge(stopCheck)
    log("step 1: open forge UI")
    if minigameVisible() or endScreen() then
        log("forge already in minigame/EndScreen")
        return true, "in_progress"
    end
    local fg = forgeGui()
    local isOpen, openKind = isForgeUiOpen(fg)
    if isOpen then
        log("forge UI is already open (" .. tostring(openKind) .. ")")
        return true, "already_open"
    end
    local model, part, prompt = forgeStation()
    if not part or not model then
        log("forge station NOT found in workspace.Proximity")
        setStatus("Forge: ไม่เจอเตา forge")
        return false
    end
    log(("station found name=%s prompt=%s"):format(tostring(model.Name), prompt and prompt.ClassName or "none"))
    local ms = Addons.ms
    if not (ms and ms.tweenTo) then
        log("tweenTo API missing (Addons.ms)")
        return false
    end
    local _, root = charParts()
    if root and (root.Position - part.Position).Magnitude > 10 then
        log(("flying to station dist=%.1f"):format((root.Position - part.Position).Magnitude))
        setStatus("Forge: บินไปเตา forge")
        if not ms.tweenTo(part.Position, 4, 25, stopCheck) then
            log("tween to forge station failed/aborted")
            return false
        end
        log("arrived near forge station")
    end
    local promptOk = firePrompt(prompt)
    log("fireProximityPrompt -> " .. (promptOk and "sent" or "failed/none"))
    local t0 = os.clock()
    local remoteTried = false
    local via = "prompt"
    while os.clock() - t0 < 4 do
        if not stopCheck() then
            log("open forge aborted (feature off/dead)")
            return false
        end
        if minigameVisible() or endScreen() then
            log(("forge entered minigame/EndScreen via %s (%.2fs)"):format(via, os.clock() - t0))
            return true, "in_progress"
        end
        local g = forgeGui()
        local openedNow, openWhy = isForgeUiOpen(g)
        if openedNow then
            log(("forge UI opened via %s (%s, %.2fs)"):format(via, tostring(openWhy), os.clock() - t0))
            return true, via
        end
        if not remoteTried and os.clock() - t0 > 1.2 then
            remoteTried = true
            via = "remote"
            local proxRF = serviceRF("ProximityService", "Forge")
            if proxRF then
                log("trying ProximityService.RF.Forge fallback")
                local ok, res = pcall(function()
                    if proxRF:IsA("RemoteEvent") then proxRF:FireServer(model); return "fired"
                    else return proxRF:InvokeServer(model) end
                end)
                log(("ProximityService.RF.Forge -> ok=%s result=%s"):format(tostring(ok), tostring(res)))
            else
                log("ProximityService.RF.Forge remote NOT found")
            end
        end
        task.wait(0.1)
    end
    local gDump = forgeGui()
    local visList = {}
    if gDump then
        for _, c in ipairs(gDump:GetChildren()) do
            if c:IsA("GuiObject") and c.Visible then visList[#visList + 1] = c.Name end
        end
    end
    log(("forge UI did NOT open within 4s (ForgeGui=%s, Enabled=%s, visible=%s)"):format(
        gDump and "found" or "nil",
        tostring(gDump and gDump:IsA("ScreenGui") and gDump.Enabled),
        #visList > 0 and table.concat(visList, ",") or "none"
    ))
    return false
end

local function selectItemType(kind)
    local fg = forgeGui()
    if not fg then
        log("selectItemType: forge UI missing")
        return false
    end
    local btn
    local folder = findIn(fg, "ItemTypes")
    if folder then
        for _, c in ipairs(folder:GetChildren()) do
            if c.Name == kind then btn = c; break end
        end
    end
    if not btn then
        for _, d in ipairs(fg:GetDescendants()) do
            if d:IsA("GuiButton") and d.Name == kind and guiShown(d) then btn = d; break end
        end
    end
    if not btn then
        log("item type button NOT found: " .. tostring(kind))
        return false
    end
    local sig = guiSignalClick(btn)
    local okClick = sig or guiClick(btn)
    log(("item type %s clicked via %s"):format(tostring(kind), sig and "signal" or (okClick and "VIM" or "failed")))
    task.wait(0.1)
    return okClick and true or false
end

local function forgeOreCards(fg)
    fg = fg or forgeGui()
    if not fg then return {} end
    local list
    for _, d in ipairs(fg:GetDescendants()) do
        if d.Name == "Ores" and d:IsA("GuiObject") and guiShown(d) and (d:IsA("ScrollingFrame") or d:IsA("Frame") or d:FindFirstChild("ItemName", true)) then
            list = d; break
        end
    end
    if not list then return {} end
    local container = list:FindFirstChild("TemplateParent") or list
    local cards = {}
    for _, c in ipairs(container:GetChildren()) do
        if c:IsA("GuiObject") then
            local nameObj = c:FindFirstChild("ItemName", true)
            if nameObj then
                local nm = cleanOreName(nameObj.Text)
                local qObj = c:FindFirstChild("Quantity", true)
                local qty = tonumber(qObj and tostring(qObj.Text):match("(%d+)") or "") or 1
                if nm ~= "" and nm ~= "Empty" then
                    cards[#cards + 1] = { card = c, name = nm, count = math.max(1, qty) }
                end
            end
        end
    end
    return cards
end

local function readOrePool()
    local pool, seen = {}, {}
    local function add(nm, cnt)
        nm = cleanOreName(nm or "")
        cnt = math.floor(tonumber(cnt) or 0)
        if nm == "" or cnt < 1 or not isKnownOre(nm) then return end
        local e = seen[nm]
        if e then
            if cnt > e.count then e.count = cnt end
            return
        end
        e = { name = nm, count = cnt }
        seen[nm] = e
        pool[#pool + 1] = e
    end
    pcall(function()
        for _, it in ipairs(stash.read()) do
            if it.name then add(it.name, it.count) end
        end
    end)
    pcall(function()
        for _, c in ipairs(forgeOreCards()) do add(c.name, c.count) end
    end)
    return pool
end

local function buildRecipe()
    local pool = readOrePool()
    if #pool == 0 then return nil end
    local wantedKeys = {}
    local hasFilter = false
    if type(CFG.selectedOres) == "table" then
        for k, v in pairs(CFG.selectedOres) do
            local name = (type(k) == "number") and v or (v and k or nil)
            if type(name) == "string" and name ~= "" then
                wantedKeys[oreNameKey(name)] = true
                hasFilter = true
            end
        end
    end
    if hasFilter then
        local filtered = {}
        for _, p in ipairs(pool) do
            if wantedKeys[oreNameKey(p.name)] then
                filtered[#filtered + 1] = p
            end
        end
        pool = filtered
        if #pool == 0 then return nil end
    end
    table.sort(pool, function(a, b) return a.count > b.count end)
    local want = math.clamp(math.floor(tonumber(CFG.oresPerForge) or 4), 3, 10)
    local types = math.min(4, #pool)
    local recipe = {}
    local total = 0
    local guard = 0
    while total < want and guard < 200 do
        guard = guard + 1
        local picked = false
        for i = 1, types do
            if total >= want then break end
            local p = pool[i]
            local have = recipe[p.name] or 0
            if have < p.count then
                recipe[p.name] = have + 1
                total = total + 1
                picked = true
            end
        end
        if not picked then break end
    end
    if total < 3 then
        log(("not enough ores: pool=%d total=%d (need >=3)"):format(#pool, total))
        return nil
    end
    log(("recipe ready: type=%s | ores=%s | pool=%d"):format(CFG.itemType, recipeText(recipe), #pool))
    return recipe, total
end

local function waitForForgeStart(timeout)
    local t0 = os.clock()
    while os.clock() - t0 < (timeout or 1.5) do
        if not active() then return nil end
        local mg = minigameVisible()
        if mg then return mg end
        if endScreen() then return "EndScreen" end
        task.wait(0.06)
    end
    return nil
end

local function clickForgeByUi(recipe)
    log("fallback: start forge via UI clicks")
    local fg = forgeGui()
    if not fg then
        log("UI fallback: forge UI missing")
        return false
    end
    selectItemType(CFG.itemType)
    task.wait(0.1)
    local oreCards = forgeOreCards(fg)
    local cards = {}
    for _, c in ipairs(oreCards) do cards[c.name] = c end
    log(("UI ore cards visible: %d"):format(#oreCards))
    for name, cnt in pairs(recipe) do
        local c = cards[name]
        if c then
            local btn = findClickableButton(c.card)
            local clicks = 0
            for _ = 1, cnt do
                if btn then
                    if not guiSignalClick(btn) then guiClick(btn) end
                    clicks = clicks + 1
                end
                task.wait(0.05)
            end
            log(("UI ore %s clicked x%d (card count=%d, button=%s)"):format(tostring(name), clicks, c.count, btn and btn.ClassName or "none"))
        else
            log("UI ore card NOT found: " .. tostring(name))
        end
    end
    task.wait(0.15)
    local btn = forgeMainButton(fg)
    if not btn or not guiShown(btn) then
        log("UI fallback: FORGE! button not visible")
        return false
    end
    local sig = guiSignalClick(btn)
    local okClick = sig or guiClick(btn)
    log(("FORGE! button clicked via %s"):format(sig and "signal" or (okClick and "VIM" or "failed")))
    local seen = waitForForgeStart(2)
    if seen then
        log("UI start SUCCESS, detected phase: " .. tostring(seen))
        return true, "ui"
    end
    log("UI start produced no minigame/EndScreen within 2s")
    return false
end

local function tryRemoteStart(recipe)
    log(("step 3: start forge via remote | type=%s | ores=%s"):format(CFG.itemType, recipeText(recipe)))
    local seqRF = serviceRF("ForgeService", "ChangeSequence")
    local startRF = serviceRF("ForgeService", "StartForge")
    log(("remotes: ForgeService.RF.StartForge=%s ChangeSequence=%s"):format(startRF and "found" or "NOT FOUND", seqRF and "found" or "NOT FOUND"))
    if not seqRF then return false end
    local model = forgeStation()
    if startRF then
        local ok, res = pcall(function()
            if startRF:IsA("RemoteEvent") then startRF:FireServer(model); return "fired"
            else return startRF:InvokeServer(model) end
        end)
        log(("StartForge(%s) -> ok=%s result=%s"):format(tostring(model and model.Name or "nil"), tostring(ok), tostring(res)))
        task.wait(0.1)
    end
    if not active() then return false end
    local payload = { ItemType = CFG.itemType, Ores = recipe }
    local ok, res = pcall(function()
        if seqRF:IsA("RemoteEvent") then seqRF:FireServer("Melt", payload); return "fired"
        else return seqRF:InvokeServer("Melt", payload) end
    end)
    log(("ChangeSequence('Melt') -> ok=%s result=%s"):format(tostring(ok), tostring(res)))
    if not ok then return false end
    local seen = waitForForgeStart(1.5)
    if seen then
        log("remote start SUCCESS, detected phase: " .. tostring(seen))
        return true, "remote"
    end
    log("remote start produced no minigame/EndScreen within 1.5s")
    return false
end

local function findMinigameModules()
    local out = {}
    for _, d in ipairs(RS:GetDescendants()) do
        if d:IsA("ModuleScript") then
            local n = string.lower(d.Name)
            if n:find("meltminigame", 1, true) or n:find("pourminigame", 1, true) then
                out[#out + 1] = d
            end
        end
    end
    return out
end

local function installPerfectHooks()
    if not CFG.perfect then
        logOnce("perfect mode OFF (hooks skipped)")
        return
    end
    local mods = findMinigameModules()
    if #mods == 0 then
        logOnce("Melt/Pour minigame modules not found yet (hooks not installed)")
        return
    end
    for _, mod in ipairs(mods) do
        if not hookedModules[mod] then
            local ok, tbl = pcall(require, mod)
            if ok and type(tbl) == "table" then
                local keys = {}
                for k, v in pairs(tbl) do if type(v) == "function" then keys[#keys + 1] = k end end
                log(("minigame module %s keys: %s"):format(mod.Name, table.concat(keys, ", ")))
                local target = rawget(tbl, "Start")
                if type(target) ~= "function" then target = tbl.Start end
                local modLow = string.lower(mod.Name)
                local isMelt = modLow:find("melt", 1, true) ~= nil
                local isPour = modLow:find("pour", 1, true) ~= nil
                local modKey = mod:GetFullName() .. ".Start"
                if type(target) == "function" and not hookedModules[modKey] then
                    local original = nil
                    local hooked = false
                    if type(hookfunction) == "function" then
                        local okH, orig = pcall(function()
                            return hookfunction(target, function(...)
                                local args = {...}
                                local data = args[2]
                                if type(data) ~= "table" or type(data.RequiredTime) ~= "number" then
                                    data = args[1]
                                end
                                local stageOn = (isMelt and CFG.doMelt) or (isPour and CFG.doPour) or (not isMelt and not isPour)
                                if not (alive and CFG.perfect and stageOn) then
                                    if original then return original(...) end
                                    return target(...)
                                end
                                if type(data) ~= "table" or type(data.RequiredTime) ~= "number" then
                                    if original then return original(...) end
                                    return target(...)
                                end
                                log(("minigame %s.Start: perfect play started (RequiredTime=%.2f)"):format(mod.Name, data.RequiredTime))
                                local start = workspace:GetServerTimeNow() - (tonumber(data.StartTime) or workspace:GetServerTimeNow())
                                task.wait(data.RequiredTime)
                                local result = workspace:GetServerTimeNow() - start - task.wait()
                                log(("minigame %s.Start: perfect play done -> result=%.2f"):format(mod.Name, result))
                                return result
                            end)
                        end)
                        if okH then
                            original = orig
                            hooked = true
                            hookedModules[modKey] = true
                            hookedModules[mod] = true
                            hookedModules[mod] = true
                            log("hooked " .. mod.Name .. ".Start via hookfunction")
                        else
                            log("hookfunction failed for " .. mod.Name .. ": " .. tostring(orig))
                        end
                    end
                    if not hooked then
                        local old = target
                        tbl.Start = function(...)
                            local args = {...}
                            local data = args[2]
                            if type(data) ~= "table" or type(data.RequiredTime) ~= "number" then data = args[1] end
                            local stageOn = (isMelt and CFG.doMelt) or (isPour and CFG.doPour) or (not isMelt and not isPour)
                            if not (alive and CFG.perfect and stageOn) then return old(...) end
                            if type(data) ~= "table" or type(data.RequiredTime) ~= "number" then return old(...) end
                            log(("minigame %s.Start: perfect play started (RequiredTime=%.2f)"):format(mod.Name, data.RequiredTime))
                            local start = workspace:GetServerTimeNow() - (tonumber(data.StartTime) or workspace:GetServerTimeNow())
                            task.wait(data.RequiredTime)
                            local result = workspace:GetServerTimeNow() - start - task.wait()
                            log(("minigame %s.Start: perfect play done -> result=%.2f"):format(mod.Name, result))
                            return result
                        end
                        hookedModules[modKey] = true
                        log("hooked " .. mod.Name .. ".Start via table replacement")
                    end
                else
                    log("no Start function in " .. mod.Name)
                end
            else
                log("failed to load " .. tostring(mod.Name) .. ": " .. tostring(tbl))
            end
        end
    end
end

local function hammerPulse()
    if not (alive and CFG.perfect and CFG.doHammer) then return end
    local fg = forgeGui()
    if not fg then return end
    local layout = fg:FindFirstChild("HammerMinigame") or findIn(fg, "HammerMinigame")
    if not layout or not guiShown(layout) then return end
    for _, child in ipairs(layout:GetChildren()) do
        if child:IsA("TextButton") and not clickedNotes[child] then
            local frame = child:FindFirstChild("Frame")
            local circle = frame and frame:FindFirstChild("Circle")
            if frame and circle and circle:IsA("GuiObject") then
                local cs, fs = circle.Size, frame.Size
                if cs.X.Scale <= fs.X.Scale and cs.Y.Scale <= fs.Y.Scale then
                    clickedNotes[child] = true
                    local sig = guiSignalClick(child)
                    local okClick = sig or guiClick(child)
                    log(("hammer note clicked via %s (circle=%.2f,%.2f frame=%.2f,%.2f)"):format(sig and "signal" or (okClick and "VIM" or "failed"), cs.X.Scale, cs.Y.Scale, fs.X.Scale, fs.Y.Scale))
                end
            end
        end
    end
    for obj in pairs(clickedNotes) do
        if not obj.Parent then clickedNotes[obj] = nil end
    end
end

local function screenClickPart(part)
    if endScreen() then return false, "endscreen" end
    local cam = workspace.CurrentCamera
    if not (part and cam and SellVIM) then return false, "no cam/vim" end
    local sp, onScreen = cam:WorldToViewportPoint(part.Position)
    if not onScreen then return false, "offscreen" end
    local x, y = math.floor(sp.X), math.floor(sp.Y)
    pcall(function() game:GetService("VirtualUser"):MoveMouse(Vector2.new(x, y)) end)
    task.wait(0.01)
    local ok = pcall(function() SellVIM:SendMouseButtonEvent(x, y, 0, true, game, 0) end)
    task.wait(0.02)
    pcall(function() SellVIM:SendMouseButtonEvent(x, y, 0, false, game, 0) end)
    pcall(function() game:GetService("VirtualUser"):ClickButton1(Vector2.new(x, y)) end)
    return ok, ("x=%d,y=%d"):format(x, y)
end

local function pickPart(model)
    if model:IsA("BasePart") then return model end
    local best = model.PrimaryPart
    if not best then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("BasePart") then
                local n = string.lower(d.Name)
                if n:find("mold") or n:find("handle") or n:find("main") or n:find("glow") then best = d; break end
            end
        end
    end
    if not best then best = model:FindFirstChildWhichIsA("BasePart", true) end
    return best
end

local function clickDebrisModel(model, label)
    if not model then return false, "none" end
    if model:IsA("ClickDetector") then
        local cd = model
        pcall(function() cd.MaxActivationDistance = math.huge end)
        local ok = pcall(fireclickdetector, cd)
        if ok then return true, "clickdetector(self)" end
        ok = pcall(fireclickdetector, cd, 0)
        if ok then return true, "clickdetector(self,0)" end
        return false, "clickdetector(self) failed"
    end
    local cd = model:FindFirstChildOfClass("ClickDetector")
    if not cd then
        local up = model.Parent
        if up and up.Name ~= "Debris" then cd = up:FindFirstChildWhichIsA("ClickDetector", true) end
    end
    if not cd then
        for _, d in ipairs(model:GetDescendants()) do
            if d:IsA("ClickDetector") then cd = d; break end
        end
    end
    if cd and type(fireclickdetector) == "function" then
        pcall(function() cd.MaxActivationDistance = math.huge end)
        local ok = pcall(fireclickdetector, cd)
        if ok then return true, "clickdetector" end
        ok = pcall(fireclickdetector, cd, 0)
        if ok then return true, "clickdetector(0)" end
    end
    local part = pickPart(model)
    if not part then return false, "no BasePart" end
    local ok, info = screenClickPart(part)
    return ok, (ok and ("VIM " .. info) or info)
end

local function findHammerTarget(debris)
    if not debris then return nil, nil end
    for _, c in ipairs(debris:GetChildren()) do
        if c.Name ~= "Mold" then
            local glow = c:FindFirstChild("SwordGlow", true)
            if glow and glow:IsA("BasePart") then
                return c, glow
            end
        end
    end
    return nil, nil
end

local function debrisPulse()
    if not alive then return end
    local now = os.clock()
    local debris = workspace:FindFirstChild("Debris")
    if not debris then return end
    if CFG.doMold and (now - moldClickAt >= 0.06) then
        moldClickAt = now
        local mold = debris:FindFirstChild("Mold")
        if mold then
            local first = lastMold ~= mold
            if first then lastMold = mold end
            local ok, via = clickDebrisModel(mold, "Mold")
            if first then
                log(("mold click: workspace.Debris.Mold via=%s ok=%s"):format(tostring(via), tostring(ok)))
            end
        else
            lastMold = nil
        end
    end
    if CFG.doHammer and (now - hammerClickAt >= 0.12) then
        hammerClickAt = now
        local model, glow = findHammerTarget(debris)
        if glow then
            local first = lastSword ~= glow
            if first then lastSword = glow end
            local ok, via = clickDebrisModel(glow, "SwordGlow")
            if first then
                log(("hammer click: workspace.Debris.%s.SwordGlow via=%s ok=%s"):format(tostring(model and model.Name or "?"), tostring(via), tostring(ok)))
            end
        else
            lastSword = nil
        end
    end
end

local function craftOnce()
    local opened, openMode = openForge(active)
    if not opened then
        log("step 1 FAILED: could not open forge UI")
        setStatus("Forge: เปิดหน้า forge ไม่ได้")
        return false
    end
    pcall(installPerfectHooks)
    if openMode ~= "in_progress" then
    log("step 2: choose ores")
    local recipe = buildRecipe()
    if not recipe then
        log("step 2 FAILED: not enough ores in Stash/forge ore list (need >=3)")
        setStatus("Forge: ไม่มีแร่พอ (ต้องมีอย่างน้อย 3 ชิ้น)")
        return false
    end
    selectItemType(CFG.itemType)
    task.wait(0.15)
    if not active() then
        log("aborted: feature off or character dead")
        return false
    end
    setStatus("Forge: เริ่ม forge (" .. CFG.itemType .. ")")
    local started, startVia = tryRemoteStart(recipe)
    if not started then
        log("remote start did not work -> switching to UI fallback")
        started, startVia = clickForgeByUi(recipe)
    end
    if not started then
        log("step 3 FAILED: could not start forge (remote + UI both failed)")
        setStatus("Forge: เริ่ม forge ไม่ได้")
        return false
    end
    log(("step 3 OK: forge started via %s | type=%s | ores=%s"):format(tostring(startVia), CFG.itemType, recipeText(recipe)))
    end
    log("step 4: waiting for minigames / EndScreen (auto perfect ON)")
    local t0 = os.clock()
    lastPhase = nil
    while os.clock() - t0 < 45 and active() do
        local mg = minigameVisible()
        local es = endScreen()
        local phase = mg or (es and "EndScreen") or "waiting"
        local changed = phase ~= lastPhase
        if changed then
            lastPhase = phase
            if phase ~= "waiting" then log("phase -> " .. phase) end
        end
        if es then
            if not CFG.doAccept then
                if changed then
                    log("step 5: EndScreen visible (Auto Accept OFF -> waiting manual Accept)")
                    setStatus("Forge: รอกด Accept เอง")
                end
                local t1 = os.clock()
                while os.clock() - t1 < 30 and active() and endScreen() do task.wait(0.15) end
                if not endScreen() then
                    crafted = crafted + 1
                    return true
                end
                return false
            end
            local nameObj = es:FindFirstChild("ItemName", true)
            local itemName = nameObj and tostring(nameObj.Text or "") or ""
            local accept = es:FindFirstChild("AcceptButton", true)
            if not accept then
                for _, d in ipairs(es:GetDescendants()) do
                    if d:IsA("GuiButton") then
                        local t = d:FindFirstChild("Title", true)
                        if t and tostring(t.Text or ""):lower():find("accept", 1, true) then accept = d; break end
                    end
                end
            end
            if accept then
                local sig = guiSignalClick(accept)
                local okClick = sig or guiClick(accept)
                log(("step 5: EndScreen Accept clicked via %s | item=%s"):format(sig and "signal" or (okClick and "VIM" or "failed"), itemName ~= "" and itemName or "(unknown)"))
                crafted = crafted + 1
                setStatus(("Forge: สำเร็จ #%d %s"):format(crafted, itemName))
                local t1 = os.clock()
                while os.clock() - t1 < 3 and endScreen() do task.wait(0.1) end
                log("forge cycle complete (#" .. crafted .. ")")
                return true
            elseif changed then
                log("EndScreen visible but Accept button NOT found")
            end
        end
        task.wait(0.08)
    end
    log(("step 4 FAILED: timeout after 45s (last phase=%s)"):format(tostring(lastPhase)))
    setStatus("Forge: ไม่สำเร็จ (timeout)")
    return false
end

local function higherPriorityBusy()
    if not farmRunning() then return false end
    local ac = Addons.comet
    if ac and ac.hasComet then
        local ok, v = pcall(ac.hasComet)
        if ok and v then return true end
    end
    local ab = Addons.boss
    if ab then
        local ok, v = pcall(function()
            if ab.isBusy and ab.isBusy() then return true end
            if ab.isWarping and ab.isWarping() then return true end
            if ab.shouldRun and ab.shouldRun() then return true end
            return false
        end)
        if ok and v then return true end
    end
    local ap = Addons.potion
    if ap and ap.isBusy and ap.isBusy() then return true end
    return false
end

RunService.RenderStepped:Connect(function()
    if not alive then return end
    if not (busy or CFG.perfect) then return end
    if endScreen() then return end
    if CFG.perfect then
        pcall(hammerPulse)
    end
    if busy or CFG.perfect then
        pcall(debrisPulse)
    end
end)

task.spawn(function()
    local nextTryAt = 0
    while alive do
        local now = os.clock()
        if CFG.perfect and now >= nextHookAt then
            nextHookAt = now + 2
            pcall(installPerfectHooks)
        end
        if not (alive and CFG.enabled and farmRunning()) then
            busy = false
            nextTryAt = 0
            task.wait(0.25)
        else
            if now >= nextTryAt then
                if sellRunning or higherPriorityBusy() then
                    nextTryAt = now + 1
                else
                    local recipe = buildRecipe()
                    if not recipe then
                        logOnce("waiting for ores: not enough ore in Stash/forge list (need >=3)")
                        setStatus("Forge: รอแร่ใน Stash (ต้องมี ≥3 ชิ้น)")
                        nextTryAt = now + 2
                    else
                        logOnce("auto forge running")
                        busy = true
                        local ok, res = pcall(craftOnce)
                        busy = false
                        if not ok then
                            failed = failed + 1
                            log("error: " .. tostring(res))
                            setStatus("Forge error: " .. tostring(res))
                            nextTryAt = os.clock() + 2
                        elseif res then
                            nextTryAt = os.clock() + 0.4
                        else
                            failed = failed + 1
                            nextTryAt = os.clock() + 3
                        end
                    end
                end
            else
                task.wait(0.2)
            end
        end
    end
end)

Addons.forge = {
    stop = function()
        log("addon stopped")
        alive = false
        busy = false
    end,
    getEnabled = function()
        return CFG.enabled
    end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        log("toggle: " .. (CFG.enabled and "ON" or "OFF"))
        if not CFG.enabled then setStatus("Forge: ปิด / off") end
        saveConfig()
        syncUI()
    end,
    getItemType = function()
        return CFG.itemType
    end,
    setItemType = function(v)
        CFG.itemType = (v == "Armor") and "Armor" or "Weapon"
        log("item type set to " .. CFG.itemType)
        saveConfig()
        syncUI()
    end,
    getOresPerForge = function()
        return CFG.oresPerForge
    end,
    setOresPerForge = function(v)
        CFG.oresPerForge = math.clamp(math.floor(tonumber(v) or CFG.oresPerForge), 3, 10)
        log("ores per forge set to " .. tostring(CFG.oresPerForge))
        saveConfig()
        syncUI()
    end,
    getPerfect = function()
        return CFG.perfect
    end,
    setPerfect = function(v)
        CFG.perfect = v and true or false
        log("perfect mode: " .. (CFG.perfect and "ON" or "OFF"))
        if CFG.perfect then
            nextHookAt = 0
            pcall(installPerfectHooks)
        end
        saveConfig()
        syncUI()
    end,
    getMelt = function() return CFG.doMelt end,
    setMelt = function(v) CFG.doMelt = v and true or false; saveConfig(); syncUI() end,
    getPour = function() return CFG.doPour end,
    setPour = function(v) CFG.doPour = v and true or false; saveConfig(); syncUI() end,
    getMold = function() return CFG.doMold end,
    setMold = function(v) CFG.doMold = v and true or false; saveConfig(); syncUI() end,
    getHammer = function() return CFG.doHammer end,
    setHammer = function(v) CFG.doHammer = v and true or false; saveConfig(); syncUI() end,
    getAccept = function() return CFG.doAccept end,
    setAccept = function(v) CFG.doAccept = v and true or false; log("auto accept: " .. (CFG.doAccept and "ON" or "OFF")); saveConfig(); syncUI() end,
    getSelectedOres = function()
        local out = {}
        if type(CFG.selectedOres) == "table" then
            for k, v in pairs(CFG.selectedOres) do
                local name = (type(k) == "number") and v or (v and k or nil)
                if type(name) == "string" and name ~= "" then out[#out + 1] = name end
            end
        end
        table.sort(out)
        return out
    end,
    setSelectedOres = function(listOrSet)
        local arr, seen = {}, {}
        if type(listOrSet) == "table" then
            for k, v in pairs(listOrSet) do
                local name = (type(k) == "number") and v or (v and k or nil)
                if type(name) == "string" and name ~= "" then
                    local c = cleanOreName(name)
                    local key = oreNameKey(c)
                    if key ~= "" and not seen[key] then
                        seen[key] = true
                        arr[#arr + 1] = c
                    end
                end
            end
        end
        table.sort(arr)
        CFG.selectedOres = arr
        log("selected forge ores: " .. (#arr > 0 and table.concat(arr, ", ") or "ALL"))
        saveConfig()
    end,
    isBusy = function()
        return busy
    end,
    getStatus = function()
        return statusText
    end,
}
task.defer(syncUI)

end)()
