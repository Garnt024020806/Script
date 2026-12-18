--[[
  The Forge | Mine Rock + Sell Ore + Auto Parry/Boss/Comet/Potion/Forge   (v0.4.6)
  ขุดหิน + ขายแร่ / mine rocks + sell ore

  >>> แก้อะไรไปในเวอร์ชันนี้ (v0.4.5 -> v0.4.6) <<<
  1) Auto Mold: เอาเงื่อนไข Auto forge เปิด + Start Farm ออก เคาะ Mold เมื่อสวิตช์ Mold เปิดและตัวละครยังไม่ตายเท่านั้น

  >>> เวอร์ชันก่อนหน้า (v0.4.4 -> v0.4.5) <<<
  1) Auto Mold: ยิงหลายทางพร้อมกัน (fireclickdetector + firesignal MouseClick + getconnections) ไม่ใช้เมาส์จริง
     log 3 คลิกแรกบอกว่าทางไหนติด + ระยะถึง Mold + ลิสต์ remote ที่ชื่อมี mold/forge (ไว้ดูว่าเกมใช้อะไร)

  >>> เวอร์ชันก่อนหน้า (v0.4.3 -> v0.4.4) <<<
  1) Auto Mold: เลิกคลิกเมาส์จริงบนจอ เปลี่ยนเป็นยิง ClickDetector ของ Mold แบบ remote (fireclickdetector) อย่างเดียว

  >>> เวอร์ชันก่อนหน้า (v0.4.2 -> v0.4.3) <<<
  1) Auto Mold: ถ้า Mold อยู่ในจอผู้เล่น คลิกบนหน้าจอที่กลาง Cube ของ Mold (เหมือนผู้เล่นคลิกเอง)
     ไม่อยู่ในจอหรือคลิกจอไม่ได้ ใช้ ClickDetector ตรงๆ แบบเดิม และยิง ClickDetector ซ้ำทุกครั้งที่ 3

  >>> เวอร์ชันก่อนหน้า (v0.4.1 -> v0.4.2) <<<
  1) ขายผ่าน UI เช็ค addonBusy() อีกรอบก่อนตั้ง sellRunning (เดิมเริ่มซ้อนกับ forge/potion/comet/boss ได้)
  2) Auto Mold กับ Auto Hammer (SwordGlow) ทำงานเฉพาะตอนเปิด Auto forge + กด Start Farm
  3) Forge รอถ้า sell กำลังทำงาน (sellBusy)

  >>> เวอร์ชันก่อนหน้า (v0.3.1 -> v0.4.0) <<<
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
    autoSell     = false,
    sellEssence  = false, -- ขาย Essence ด้วยแท็บ Essence ในหน้า sell
    sellRune     = false, -- ขาย Rune ด้วยแท็บ Rune ในหน้า sell
    sellQuest    = false, -- ขายของในแท็บ Quest ของหน้า sell (ปิดไว้ก่อน กันขายของเควส)
    sellConsumables = false, -- ขายของในแท็บ Consumables ของหน้า sell (ปิดไว้ก่อน กันขายของใช้)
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
    sellTimeout  = 2,    -- รอ remote ขายสูงสุดกี่วิ / max seconds to wait for the sell remote
    hitTimeout   = 3,    -- รอ remote ตีสูงสุดกี่วิ กันเกมไม่ตอบแล้วยืนค้าง / max seconds to wait for a hit remote
    watchdogSeconds = 25, -- ไม่ขยับ/ไม่ตีโดนนานเกินนี้ = ข้ามหินก้อนนี้ / no progress this long = skip the rock
    areas = {},
    autoParry    = false,
    parryDelayMs = 120,
    autoComet    = false,
    cometDelayMs = 250,
    autoBoss     = false,
    bossTier     = 1,
    bossCooldown = 600,
    autoPotion   = false,
    potionIntervalMin = 3, -- กิน potion ทุกกี่นาที (1-5)
    potionBuyCount = 3,    -- ซื้อ potion เพิ่มกี่ชิ้นเมื่อหมด (1-10)
    autoForge    = false,
    forgeItemType = "Weapon", -- Weapon / Armor
    forgeOresPerCraft = 4,    -- จำนวนแร่ต่อการ forge 1 ครั้ง (3-10)
    forgePerfect = true,      -- เล่นมินิเกม Melt/Pour/Hammer เป๊ะ 100%
    forgeMelt    = true,
    forgePour    = true,
    forgeMold    = true,
    forgeHammer  = true,
    forgeAccept  = true,
    autoClaimCodex = false,
    autoClaimMail = false,
    autoClaimLevel = false,
    autoClaimMedal = false,
    autoClaimQuestBoard = false,
    claimInterval = 30,
    autoDungeon = false,
    dungeonIndex = 1,
    dungeonTier = 1,
    dungeonDelay = 10,
    dungeonStay = 45,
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
        cardSellQuest = "ขาย Quest", cardSellQuestDesc = "ขายของในแท็บ Quest ของหน้า sell ตาม rarity ที่เลือก (ปิดไว้ก่อน กันขายของเควส)",
        cardSellConsumables = "ขาย Consumables", cardSellConsumablesDesc = "ขายของในแท็บ Consumables ของหน้า sell ตาม rarity ที่เลือก (ปิดไว้ก่อน กันขายของใช้)",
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
        grpClaim = "Auto claim รางวัล",
        cardClaimCodex = "Auto claim Codex", cardClaimCodexDesc = "เรียก CodexService.RF.ClaimAll เพื่อรับรางวัลสมุดสะสมที่ยังไม่รับ ทำงานทันทีที่เปิด toggle",
        cardClaimMail = "Auto claim Mail", cardClaimMailDesc = "เรียก MailService.RF.ClaimAll เพื่อรับของในเมล",
        cardClaimLevel = "Auto claim Level Rewards", cardClaimLevelDesc = "เรียก LevelRewardsService.RF.ClaimAll เพื่อรับรางวัลเลเวล",
        cardClaimMedal = "Auto claim Medal Quest", cardClaimMedalDesc = "เรียก MedalQuestService.RF.Check แล้ว Claim เพื่อรับรางวัลเหรียญ",
        cardClaimQuestBoard = "Auto claim Quest Board", cardClaimQuestBoardDesc = "เรียก QuestBoardService.RF.ClaimQuest และ ClaimChest เพื่อรับรางวัลกระดานเควส",
        cardClaimInterval = "Claim interval (วินาที)", cardClaimIntervalDesc = "ตรวจรับรางวัลทุกกี่วินาที 5-600 (ค่าเริ่มต้น 30)",
        grpDungeon = "Auto Dungeon",
        cardDungeon = "Auto dungeon",
        cardDungeonDesc = "เข้า dungeon อัตโนมัติ: กดการ์ด EventPage.DungeonView, เรียก ChooseTier, จับคู่ด้วย MatchmakingService (Search/GetState/Respond), เรียก DungeonService.Enter และกด ProximityPrompt DungeonReturn/DungeonSealed พร้อม log [AutoDungeon]",
        cardDungeonIndex = "Dungeon number (1-2)", cardDungeonIndexDesc = "เลือกปุ่ม Dungeon_1 หรือ Dungeon_2 ใน EventPage.DungeonView",
        cardDungeonTier = "Dungeon tier (1-10)", cardDungeonTierDesc = "ค่า argument ที่ส่งให้ DungeonService.RF.ChooseTier",
        cardDungeonDelay = "Dungeon retry interval (วินาที)", cardDungeonDelayDesc = "ลองเข้า dungeon ใหม่ทุกกี่วินาที 3-120 (ค่าเริ่มต้น 10)",
        cardDungeonStay = "Dungeon stay time (วินาที)", cardDungeonStayDesc = "อยู่ข้างในกี่วินาทีก่อนกด ProximityPrompt DungeonReturn 5-600 (ค่าเริ่มต้น 45)",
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
        cardSellQuest = "Sell Quest", cardSellQuestDesc = "Sells items in the Quest tab of the sell UI using the selected rarities (off by default to protect quest items)",
        cardSellConsumables = "Sell Consumables", cardSellConsumablesDesc = "Sells items in the Consumables tab of the sell UI using the selected rarities (off by default to protect usable items)",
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
        grpClaim = "Auto Claim Rewards",
        cardClaimCodex = "Auto claim Codex", cardClaimCodexDesc = "Calls CodexService.RF.ClaimAll to claim Codex rewards. Runs at once when the toggle turns on",
        cardClaimMail = "Auto claim Mail", cardClaimMailDesc = "Calls MailService.RF.ClaimAll to claim mail rewards",
        cardClaimLevel = "Auto claim Level Rewards", cardClaimLevelDesc = "Calls LevelRewardsService.RF.ClaimAll to claim level rewards",
        cardClaimMedal = "Auto claim Medal Quest", cardClaimMedalDesc = "Calls MedalQuestService.RF.Check then Claim to claim medal rewards",
        cardClaimQuestBoard = "Auto claim Quest Board", cardClaimQuestBoardDesc = "Calls QuestBoardService.RF.ClaimQuest and ClaimChest to claim quest board rewards",
        cardClaimInterval = "Claim interval (s)", cardClaimIntervalDesc = "How often to check and claim rewards, 5-600 seconds (default 30)",
        grpDungeon = "Auto Dungeon",
        cardDungeon = "Auto dungeon",
        cardDungeonDesc = "Enter a dungeon automatically: click the EventPage.DungeonView card, call ChooseTier, matchmake with MatchmakingService (Search/GetState/Respond), call DungeonService.Enter, and press the DungeonReturn/DungeonSealed ProximityPrompt. Logs with [AutoDungeon]",
        cardDungeonIndex = "Dungeon number (1-2)", cardDungeonIndexDesc = "Selects the Dungeon_1 or Dungeon_2 button in EventPage.DungeonView",
        cardDungeonTier = "Dungeon tier (1-10)", cardDungeonTierDesc = "Argument sent to DungeonService.RF.ChooseTier",
        cardDungeonDelay = "Dungeon retry interval (s)", cardDungeonDelayDesc = "Try to enter the dungeon again every N seconds, 3-120 (default 10)",
        cardDungeonStay = "Dungeon stay time (s)", cardDungeonStayDesc = "Stay inside this long before pressing the DungeonReturn ProximityPrompt, 5-600 (default 45)",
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
local Addons = { ms = nil, parry = nil, boss = nil, comet = nil, potion = nil, forge = nil, dungeon = nil, cfg = {}, loaded = {}, toolSwapUntil = 0, firstRun = false }
-- true เมื่อ Auto Dungeon เปิดอยู่: addon ที่ขยับตัวอื่นต้องหยุดรอ
function Addons.dungeonBusy()
    local ad = Addons.dungeon
    if ad and ad.isActive then
        local ok, v = pcall(ad.isActive)
        return ok and v == true
    end
    return false
end"
-- Auto Comet (มี Comet Rock) หรือ Auto Boss ที่ถึงเวลาตี (ไม่ติด cooldown) = pause farm ของ TheForge
-- ติด cooldown บอสแล้ว shouldRun() เป็น false -> กลับไป farm rock / farm monster ต่อ
local sellRunning = false -- กำลังขายผ่าน UI: farm/addon ต้องหยุดรอ
local sellBusy = false     -- กำลังขายอยู่ (กันขายซ้อน) — remote ขายไม่ต้องหยุด farm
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
    local ad = Addons.dungeon
    if ad and ad.isActive and ad.isActive() then return true end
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
        -- path จริง: ReplicatedStorage.Packages.Knit.Services.<Service>.RF[name]
        -- (บางเซิร์ฟเวอร์อาจมี Shared ครอบอยู่) ลองทั้งสองแบบ
        local roots = {
            RS,
            RS:FindFirstChild("Packages"),
            RS:FindFirstChild("Shared"),
        }
        local shared = RS:FindFirstChild("Shared")
        if shared then roots[#roots + 1] = shared:FindFirstChild("Packages") end
        for _, root in ipairs(roots) do
            if root then
                local svc = root:FindFirstChild(service) or root:FindFirstChild(service, true)
                if svc then
                    local rf = svc:FindFirstChild("RF")
                    local r = (rf and rf:FindFirstChild(name)) or svc:FindFirstChild(name, true)
                    if r then return r end
                end
            end
        end
        local pkg = RS:FindFirstChild("Packages")
        return pkg and pkg:FindFirstChild(name, true) or nil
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
    [4] = {
        "I4_Bamboo_Outside_01", "Island4_Cave1_002", "I4_Bamboo_Inside_01", "I4_Bamboo_Inside_Secret",
        "I4_Bamboo_Inside_02", "I4_Bamboo_Inside_03", "I4_SpiritCave", "I4_HolyCave_01",
        "I4_HolyCave_02", "I4_HolyCave_03_1", "I4_HolyCave_03_2", "I4_HolyCave_Secret",
    },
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
    local n = tonumber(areaName:match("^Island(%d+)")) or tonumber(areaName:match("^I(%d)_"))
    if n then return n end
    for num, zones in pairs(ISLAND_ZONES) do
        for _, z in ipairs(zones) do
            if areaName == z or areaName:find(z, 1, true) then return num end
        end
    end
    return nil
end

-- โซนที่จะขุด/ตีมอน: ใช้ชื่อโซนจริงจาก children ของ workspace.Rocks โดยตรง
-- (scanRocks ใช้ area.Name เป็นชื่อโซน ลิสต์จึงต้องตรงกับชื่อจริงใน workspace.Rocks)
local function currentWorldAreas()
    local rocksRoot = workspace:FindFirstChild("Rocks")
    local names, seen = {}, {}
    local function add(n)
        if type(n) == "string" and n ~= "" and not seen[n] then
            seen[n] = true
            names[#names + 1] = n
        end
    end
    if rocksRoot then
        for _, area in ipairs(rocksRoot:GetChildren()) do add(area.Name) end
    end
    -- เฉพาะตอนยังไม่มีข้อมูลใน workspace.Rocks ค่อยใช้รายการสำรองตามเกาะ
    if #names == 0 then
        local _, islandNum = currentIsland()
        if islandNum and ISLAND_ZONES[islandNum] then
            for _, z in ipairs(ISLAND_ZONES[islandNum]) do add(z) end
        else
            for _, zs in pairs(ISLAND_ZONES) do
                for _, z in ipairs(zs) do add(z) end
            end
        end
    end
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

-- รายการ ore สำรองครบชุดจาก ReplicatedStorage.Data.Ore (ทุก Folder) + forgewiki.org/wiki/Ores
-- ใช้ตอนลิสต์ในเกมยังว่าง (Index/Data.Ore ยังโหลดไม่เสร็จ)
local WIKI_ORES = {
    "Aether Lotus", "Aetherit", "Aidaite", "Aite", "Amethyst", "Ancienite", "Anti Matter", "Aqujade",
    "Arcane Crystal", "Aurelia-no-Ki", "Azuryxite", "Bamboo", "Bananite", "Bismuth", "Bizzarite", "Blue Crystal",
    "Blue Gem Quill", "Boneite", "Candy Ore", "Cardboardite", "Ceyite", "Cobalt", "Coinite", "Copper",
    "Crimson Crystal", "Crimsonite", "Cryptex", "Cuprite", "Cursed Orb", "Cyanite Jade", "Dark Boneite", "Darkryte",
    "Demonite", "Desert Lapis", "Diamond", "Dorabell", "Dunewhirl Fossil", "Duquack", "Duranite", "Dustshard",
    "Earthite", "Echotite", "Emerald", "Etherealite", "Evil Eye", "Ewalkerite", "Eye Ore", "Fichillium",
    "Fichilliumorite", "Fierce Jade", "Fireatacckite", "Fireite", "Frogite", "Frost Core", "Frost Fossil",
    "Frost Star", "Fruite", "Galaxite", "Galestor", "Gargantuan", "Gold", "Golem Heart", "Graphite", "Grass",
    "Green Crystal", "Gulabite", "Heart Of The Island", "Heat Steel", "Heavenite", "Heavenly Orb", "Holy Iris",
    "Iceite", "Immortalite", "Invertite", "Iron", "Kitsunite", "Kokorite", "Kyomutite", "Kyubite", "Lapis Lazuli",
    "Larimar", "Lgarite", "Lightite", "Lucky Cat", "Magenta Crystal", "Magit", "Magmaite", "Malachite", "Marblite",
    "Matter", "Melonite", "Merfarukite", "Meteorite", "Mistvein", "Moltenfrost", "Moon Stone", "Mosasaursit",
    "Mushroomite", "Mythril", "Neurotite", "North Star", "Obsidian", "Oni Mask", "Onite", "Onyx", "Orange Crystal",
    "Platinum", "Poopite", "Prismatic Heart", "Pumice", "Pumpkinite", "Quartz", "Rainbow Crystal", "Rivalite",
    "Rock Seed", "Roosite", "Root Spire", "Royal Boneite", "Ruby", "Ruined Mask", "Ryuseki", "Sakuranite",
    "Sakurite", "Sanctis", "Sand Stone", "Sapphire", "Scheelite", "Sealed Curse", "Seedheart", "Sentira",
    "Shikanite", "Silver", "Singularity", "Slimite", "Snowite", "Star Dust", "Starite", "Stolen Heart", "Stone",
    "Sulfur", "Sun Stone", "Supermassive Black Hole", "Suryafal", "Takenokoishi", "Takiseki", "Tetrinite",
    "Tide Carve", "Tiger's Eye", "Tin", "Titanium", "Topaz", "Tungsten", "Umutite", "Uranium", "Vanegos", "Velchire",
    "Verdantite", "Viridite", "Voidfractal", "Voidstar", "Volcanic Rock", "Volcanic Rock Ore", "Vooite",
    "Water Stone", "Wolfarite", "Wraith", "Yang", "Yeti Heart", "Yin", "Yin-Yang", "Zenstone", "Zephyte",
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

-- รายการหินสำรองจาก forgewiki.org/wiki + ReplicatedStorage.Assets.Rocks แยกตามเกาะ
local WIKI_ROCKS = {
    [1] = { "Pebble", "Rock", "Boulder", "Lucky Block" },
    [2] = { "Basalt Rock", "Basalt Core", "Basalt Vein", "Volcanic Rock", "Earth Crystal", "Cyan Crystal",
        "Crimson Crystal", "Violet Crystal", "Light Crystal" },
    [3] = { "Icy Pebble", "Icy Rock", "Icy Boulder", "Small Ice Crystal", "Medium Ice Crystal", "Large Ice Crystal",
        "Iceberg", "Floating Crystal", "Small Red Crystal", "Medium Red Crystal", "Large Red Crystal",
        "Heart Of The Island Crystal" },
    [4] = { "Bamboo Pebble", "Bamboo Rock", "Bamboo Boulder", "Hana Pebble", "Glowy Rock", "Blossom Boulder",
        "Spirit Rock", "Soul Boulder", "Sakura Crystal", "Thunder Core", "Corruption Crystal" },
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
local listsDirty = false -- true เมื่อมีโซน/แร่/หินใหม่ ให้ UI อัปเดตลิสต์เอง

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
                if not seenOres[c] then seenOres[c] = true; listsDirty = true end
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
        if d.Name ~= "" and not seenRockNames[d.Name] then seenRockNames[d.Name] = true; listsDirty = true end
    elseif (d:IsA("Model") or d:IsA("BasePart")) and inComet then
        if d.Name ~= "" and not seenRockNames[d.Name] then seenRockNames[d.Name] = true; listsDirty = true end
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
    local obj = rock:FindFirstChild("RockCritical") or rock:FindFirstChild("RockCritical", true)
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
    Island4 = {
        "I4_Bamboo_Outside_01", "Island4_Cave1_002", "I4_Bamboo_Inside_01", "I4_Bamboo_Inside_Secret",
        "I4_Bamboo_Inside_02", "I4_Bamboo_Inside_03", "I4_SpiritCave", "I4_HolyCave_01",
        "I4_HolyCave_02", "I4_HolyCave_03_1", "I4_HolyCave_03_2", "I4_HolyCave_Secret",
    },
}

-- อ่านรายชื่อจาก Grid ในหน้า Index (prefix = "Ores:" หรือ "Rocks:")
-- เลือกเฉพาะ Grid ของเกาะที่อยู่ใน workspace.Rocks ตอนนี้ ถ้าเทียบชื่อไม่เจอสักอัน จะอ่านทุก Grid แทน
-- (เดิมถ้าชื่อโซนไม่ตรงตารางด้านบน ลิสต์จะว่างเปล่า)
local function loadWorldIndexItems(prefix, targetSet)
    local list = indexListFolder()
    if not list then return end
    local function acceptName(raw)
        local c = cleanOreName(raw)
        if c ~= "" and not IGNORE_ORE_NAMES[c] and not targetSet[c] then
            targetSet[c] = true
            listsDirty = true
        end
    end
    -- อ่านทุก Grid ของ prefix นั้น (ทุกเกาะ/ทุกโซน) ไม่ตัดเหลือแค่เกาะปัจจุบัน เพื่อให้รายการครบ
    for _, g in ipairs(list:GetChildren()) do
        local gname = g.Name
        if gname:sub(1, #prefix) == prefix then
            for _, b in ipairs(g:GetDescendants()) do
                if b:IsA("TextButton") then
                    local nm = cleanOreName(b.Name)
                    if nm == "" or nm == "Button" or nm == "TextButton" or nm == "Frame" or nm:match("^%d+$") then
                        local lbl = b:FindFirstChildWhichIsA("TextLabel", true)
                        if lbl then nm = cleanOreName(lbl.Text) end
                    end
                    acceptName(nm)
                end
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
    -- รายชื่อแร่ทั้งหมดจาก ReplicatedStorage.Shared.Data.Ore (สำรองถ้าอ่านหน้า Index ไม่ได้)
    local shared = RS:FindFirstChild("Shared")
    local dataFolder = (shared and shared:FindFirstChild("Data")) or RS:FindFirstChild("Data")
    local dataOre = dataFolder and dataFolder:FindFirstChild("Ore")
    if dataOre then
        for _, d in ipairs(dataOre:GetDescendants()) do
            if (d:IsA("ModuleScript") or d:IsA("StringValue")) and d.Name ~= "" and not IGNORE_ORE_NAMES[d.Name] then
                if not seenOres[d.Name] then seenOres[d.Name] = true; listsDirty = true end
            end
        end
    end
    loadWorldIndexItems("Ores:", seenOres)
    -- สแกนหินทุกโซน (ไม่กรองโซนที่เลือก) เพื่อเก็บชื่อแร่จากหินจริงให้ครบ
    local rocksRoot = workspace:FindFirstChild("Rocks")
    if rocksRoot then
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

-- กดสกิล Z / X ตอนตีมอน (ปุ่มใน PlayerGui.SkillKeybinds: SkillA = Z, SkillB = X)
local skillNextAt = {}
local function findSkillButton(key, skillName)
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end
    local kb = pg:FindFirstChild("SkillKeybinds", true)
    local btn = kb and kb:FindFirstChild(skillName, true)
    if not (btn and btn:IsA("GuiButton")) then
        btn = pg:FindFirstChild(skillName, true)
    end
    if btn and btn:IsA("GuiButton") then return btn end
    -- สำรอง: หาปุ่มที่มีตัวอักษรคีย์ Z/X อยู่ในปุ่ม
    for _, root in ipairs({ kb, pg }) do
        if root then
            for _, d in ipairs(root:GetDescendants()) do
                if d:IsA("GuiButton") then
                    if d:IsA("TextButton") and d.Text ~= "" and d.Text:upper() == key then return d end
                    for _, c in ipairs(d:GetDescendants()) do
                        if (c:IsA("TextLabel") or c:IsA("TextButton")) and c.Text ~= "" and c.Text:upper() == key then
                            return d
                        end
                    end
                end
            end
        end
    end
    return nil
end

local function clickSkillButton(btn)
    if not btn or not btn.Parent then return false end
    if type(firesignal) == "function" then
        if pcall(firesignal, btn.Activated) then return true end
    end
    local okV, VIM = pcall(function() return game:GetService("VirtualInputManager") end)
    if okV and VIM then
        local pos, size = btn.AbsolutePosition, btn.AbsoluteSize
        if size.X > 0 and size.Y > 0 then
            local x, y = math.floor(pos.X + size.X / 2), math.floor(pos.Y + size.Y / 2)
            local ok = pcall(function()
                VIM:SendMouseButtonEvent(x, y, 0, true, game, 0)
                task.delay(0.08, function()
                    pcall(function() VIM:SendMouseButtonEvent(x, y, 0, false, game, 0) end)
                end)
            end)
            if ok then return true end
        end
    end
    return false
end

local function sendSkillKey(key)
    local keyCode = Enum.KeyCode[key]
    if not keyCode then return false end
    local okV, VIM = pcall(function() return game:GetService("VirtualInputManager") end)
    if okV and VIM then
        local ok = pcall(function() VIM:SendKeyEvent(true, keyCode, false, game) end)
        if ok then
            task.delay(0.08, function()
                pcall(function() VIM:SendKeyEvent(false, keyCode, false, game) end)
            end)
            return true
        end
    end
    if type(keypress) == "function" then
        local ok = pcall(keypress, keyCode.Value)
        if ok then
            if type(keyrelease) == "function" then
                task.delay(0.08, function() pcall(keyrelease, keyCode.Value) end)
            end
            return true
        end
    end
    return false
end

local function skillUse(key, skillName, cd)
    cd = cd or 6
    local now = os.clock()
    if now < (skillNextAt[key] or 0) then return false end
    skillNextAt[key] = now + cd
    local sent = clickSkillButton(findSkillButton(key, skillName))
    if not sent then sent = sendSkillKey(key) end
    if not sent then skillNextAt[key] = 0 end
    return sent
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
                skillUse("Z", "SkillA")
                skillUse("X", "SkillB")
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

local function sellButtonText(d)
    local hay = string.lower(d.Name)
    if d:IsA("TextButton") then hay = hay .. " " .. string.lower(tostring(d.Text)) end
    for _, c in ipairs(d:GetDescendants()) do
        if c:IsA("TextLabel") or c:IsA("TextButton") then
            hay = hay .. " " .. string.lower(tostring(c.Text))
        end
    end
    return hay
end

-- เปิดเมนูเกม/แท็บ Stash ก่อนคลิก SellPick (ไม่บังคับเปิด ScreenGui เอง)
local function tryOpenStash(pg, keywords)
    local d0 = stashSellPick()
    if d0 and guiShown(d0) then return true end
    local ownGui = pg:FindFirstChild("ForgeMineSellUI")
    local tried = 0
    for _, d in ipairs(pg:GetDescendants()) do
        if d:IsA("GuiButton") and guiShown(d) and not (ownGui and d:IsDescendantOf(ownGui)) then
            local hay = sellButtonText(d)
            local match = false
            for _, kw in ipairs(keywords) do
                if hay:find(kw, 1, true) then match = true; break end
            end
            if match then
                tried = tried + 1
                guiSignalClick(d)
                for _ = 1, 6 do
                    task.wait(0.1)
                    local p = stashSellPick()
                    if p and guiShown(p) then return true end
                end
                if d.Parent and guiShown(d) then guiClick(d) end
                for _ = 1, 6 do
                    task.wait(0.1)
                    local p = stashSellPick()
                    if p and guiShown(p) then return true end
                end
            end
        end
    end
    local p = stashSellPick()
    print(("[ForgeMS][SellUI] stash open [%s]: tried=%d pick=%s shown=%s"):format(
        table.concat(keywords, ","), tried, p and p:GetFullName() or "nil", tostring(p and guiShown(p))))
    return false
end

local function openSellUi()
    local frame = sellUiFrame()
    if guiShown(frame) then return frame end
    local pg = lp:FindFirstChildOfClass("PlayerGui")
    if not pg then return nil end

    local function tryClickSellPick()
        local pick = stashSellPick()
        if not pick then
            for _, d in ipairs(pg:GetDescendants()) do
                if d.Name == "SellPick" then pick = d; break end
            end
        end
        if not pick then return false, "SellPick not found" end
        local cands, seen = {}, {}
        local function add(o)
            if o and o.Parent and #cands < 4 and not seen[o] then
                seen[o] = true
                cands[#cands + 1] = o
            end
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
        print(("[ForgeMS][SellUI] tryClickSellPick pick=%s cands=%d"):format(
            pick and pick:GetFullName() or "nil", #cands))
        for i, cand in ipairs(cands) do
            print(("[ForgeMS][SellUI] cand#%d name=%s class=%s shown=%s pos=%s"):format(
                i, tostring(cand.Name), cand.ClassName,
                tostring(cand:IsA("GuiObject") and guiShown(cand)),
                (cand:IsA("GuiObject") and cand.AbsolutePosition.X .. "," .. cand.AbsolutePosition.Y) or "n/a"))
            for _, signalOnly in ipairs({ true, false }) do
                print(("[ForgeMS][SellUI] click cand#%d signalOnly=%s"):format(i, tostring(signalOnly)))
                if signalOnly then
                    guiSignalClick(cand)
                else
                    guiClick(cand)
                end
                for _ = 1, 6 do
                    task.wait(0.1)
                    frame = sellUiFrame()
                    if guiShown(frame) then
                        print(("[ForgeMS][SellUI] opened after cand#%d signalOnly=%s"):format(i, tostring(signalOnly)))
                        return true, pick
                    end
                end
            end
        end
        print("[ForgeMS][SellUI] tryClickSellPick failed: no sell UI after all candidates")
        return false, pick
    end

    local pick = stashSellPick()
    print(("[ForgeMS][SellUI] open try: pick=%s shown=%s"):format(
        pick and pick:GetFullName() or "nil", tostring(pick and guiShown(pick))))
    -- ถ้าเมนูเกม/Stash ถูกซ่อนอยู่ ให้เปิดเมนูแล้วคลิกแท็บ Stash ก่อน
    if not pick or not guiShown(pick) then
        if tryOpenStash(pg, { "menu", "เมนู" }) then
            print("[ForgeMS][SellUI] game menu opened")
        end
        if tryOpenStash(pg, { "stash", "กระเป๋า", "inventory" }) then
            print("[ForgeMS][SellUI] stash tab opened")
        end
    end
    local ok, info = tryClickSellPick()
    if ok then return frame end
    -- รอบ 2: ถ้ายังไม่เปิด ให้เปิดเมนู/Stash อีกครั้งแล้วคลิก SellPick ซ้ำ
    tryOpenStash(pg, { "menu", "เมนู" })
    tryOpenStash(pg, { "stash", "กระเป๋า", "inventory" })
    local ok2 = tryClickSellPick()
    if ok2 then return frame end
    print("[ForgeMS][SellUI] sell UI did not open | info=" .. tostring(info))
    return nil
end

local function selectSellRarityChips(frame)
    local row = findVisibleNamed(frame, "ChipRow", false) or frame:FindFirstChild("ChipRow", true)
    if not row then
        print("[ForgeMS][SellUI] ChipRow not found")
        return false
    end
    local found = 0
    print("[ForgeMS][SellUI] ChipRow children=" .. tostring(#row:GetChildren()))
    for _, chip in ipairs(row:GetChildren()) do
        if chip:IsA("GuiObject") then
            local rarity = chipRarity(chip)
            -- รวมข้อความใน chip ไว้ลง log วินิจฉัย
            local labelParts = {}
            if chip:IsA("TextLabel") or chip:IsA("TextButton") then
                labelParts[#labelParts + 1] = tostring(chip.Text or "")
            end
            for _, d in ipairs(chip:GetDescendants()) do
                if d:IsA("TextLabel") or d:IsA("TextButton") then
                    local tx = tostring(d.Text or "")
                    if tx ~= "" then labelParts[#labelParts + 1] = tx end
                end
            end
            local labelText = table.concat(labelParts, "/")
            if rarity then
                found = found + 1
                local want = isRaritySelected(rarity)
                local state = widgetSelectedState(chip)
                local btn = findClickableButton(chip)
                if state == nil and btn and btn ~= chip then state = widgetSelectedState(btn) end
                print(("[ForgeMS][SellUI] chip name=%s label=%s rarity=%s state=%s want=%s"):format(
                    tostring(chip.Name), labelText, tostring(rarity), tostring(state), tostring(want)))
                if want and state ~= true then
                    guiClick(chip, false)
                    task.wait(0.15)
                    print(("[ForgeMS][SellUI] chip clicked name=%s -> stateNow=%s"):format(
                        tostring(chip.Name), tostring(widgetSelectedState(chip))))
                elseif not want and state == true then
                    guiClick(chip, false)
                    task.wait(0.15)
                    print(("[ForgeMS][SellUI] chip clicked name=%s -> stateNow=%s"):format(
                        tostring(chip.Name), tostring(widgetSelectedState(chip))))
                end
            else
                print(("[ForgeMS][SellUI] chip skip name=%s label=%s (no rarity match)"):format(
                    tostring(chip.Name), labelText))
            end
        end
    end
    if found == 0 then
        -- ไม่เจอปุ่ม rarity ใน ChipRow: ถ้ามี rarity ที่ตั้งเก็บไว้ ข้ามการขายกันขายผิด
        for _, r in ipairs(SELL_RARITIES) do
            if not isRaritySelected(r) then
                print("[ForgeMS][SellUI] rarity chips not found in ChipRow; keep-rarity set, skip sell")
                return false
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
    if sellRunning or sellBusy then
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
    sellBusy = true
    lastSellOres = os.clock()
    logToFile("Sell: start (force=" .. tostring(force) .. ")")
    local okRun, errRun = pcall(function()
    local items = collectSellItems()
    local sellMap, total = {}, 0
    local detail = {}
    local keep = math.max(0, math.floor(tonumber(CFG.keepOre) or 0))
    local sellEssence = CFG.sellEssence and true or false
    local sellRune = CFG.sellRune and true or false
    local sellQuest = CFG.sellQuest and true or false
    local sellConsumables = CFG.sellConsumables and true or false
    -- 0) เช็คกระเป๋า Stash ก่อนว่ามี item ประเภทไหนอยู่จริง
    local stashCounts = stash.counts()
    if stashCounts then print("[ForgeMS][Stash] " .. stash.summary()) end
    local stashOreCount = stashCounts and stashCounts.Ore or nil
    local stashEssenceCount = stashCounts and stashCounts.Essence or nil
    local stashRuneCount = stashCounts and stashCounts.Rune or nil
    local stashQuestCount = stashCounts and stashCounts.Quest or nil
    local stashConsumablesCount = stashCounts and stashCounts.Consumables or nil
    local wantEssence = sellEssence and (stashEssenceCount == nil or stashEssenceCount > 0)
    local wantRune = sellRune and (stashRuneCount == nil or stashRuneCount > 0)
    local wantQuest = sellQuest and (stashQuestCount == nil or stashQuestCount > 0)
    local wantConsumables = sellConsumables and (stashConsumablesCount == nil or stashConsumablesCount > 0)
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
    logToFile("Sell: total=" .. tostring(total) .. " keep=" .. tostring(keep) .. " hasForgeKeep=" .. tostring(hasForgeKeep) .. " wantEssence=" .. tostring(wantEssence) .. " wantRune=" .. tostring(wantRune) .. " wantQuest=" .. tostring(wantQuest) .. " wantConsumables=" .. tostring(wantConsumables))
    if total == 0 and not wantEssence and not wantRune and not wantQuest and not wantConsumables and not canUiOre then setStatus(L("noSellItems")); return end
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
            local remoteOk = ok and res ~= false and not (type(res) == "table" and res.success == false)
            if remoteOk then
                soldRemote = true
                print("[ForgeMS][SellAnywhere] result=" .. tostring(res))
                print(("[ForgeMS][SellAnywhere] sold %d items"):format(total))
            else
                print("[ForgeMS][SellAnywhere] failed: " .. tostring(res) .. " -> try Sell / SellMisc")
            end
        else
            print("[ForgeMS][SellAnywhere] remote not found -> try Sell / SellMisc")
        end
        -- ทางสำรอง: ลอง InventoryService.RF.Sell แล้ว SellMisc (ถ้ามี) ก่อนเปิด UI
        if not soldRemote and total > 0 then
            for _, rfName in ipairs({ "Sell", "SellMisc" }) do
                local okR, remoteR = pcall(getRemote, "InventoryService", rfName)
                if okR and remoteR then
                    local ok2, res2 = invokeWithTimeout(remoteR, CFG.sellTimeout, sellMap)
                    local ok2b = ok2 and res2 ~= false and not (type(res2) == "table" and res2.success == false)
                    print(("[ForgeMS][%s] result ok=%s res=%s"):format(rfName, tostring(ok2), tostring(res2)))
                    if ok2b then
                        soldRemote = true
                        print(("[ForgeMS][%s] sold %d items"):format(rfName, total))
                        break
                    end
                else
                    print(("[ForgeMS][%s] remote not found"):format(rfName))
                end
            end
        end
    end
    -- 2) ขายผ่านหน้า UI: Ore / Essence / Rune / Quest / Consumables ตามแท็บในหน้า sell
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
    if wantQuest then cats[#cats + 1] = "Quest" end
    if wantConsumables then cats[#cats + 1] = "Consumables" end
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
    -- ระหว่างอ่าน Stash/เรียก remote ด้านบน อาจมี addon (forge/potion/comet/boss) เริ่มทำงานไปแล้ว
    -- ห้ามเปิดหน้า sell ซ้อนกับมัน: ข้ามรอบนี้ แล้วลองใหม่ใน 5 วิ
    if addonBusy() then
        print("[ForgeMS][SellUI] addon became busy, skip UI sell this round")
        logToFile("Sell: UI skipped (addon busy)")
        lastSellOres = os.clock() - CFG.sellInterval + 5
        return
    end
    sellRunning = true -- ขายผ่าน UI ต้องหยุด farm ชั่วคราว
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
    sellBusy = false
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
            sellQuest = CFG.sellQuest,
            sellConsumables = CFG.sellConsumables,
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
    if not (isfile and readfile and isfile(CONFIG_FILE)) then
        Addons.firstRun = true
        return
    end
    pcall(function()
        local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
        if type(data) ~= "table" then return end
        if data.lang == "TH" or data.lang == "EN" then CFG.lang = data.lang end
        if type(data.tweenSpeed) == "number" then CFG.tweenSpeed = math.clamp(data.tweenSpeed, 1, 100) end
        if type(data.autoSell) == "boolean" then CFG.autoSell = data.autoSell end
        if type(data.sellEssence) == "boolean" then CFG.sellEssence = data.sellEssence end
        if type(data.sellRune) == "boolean" then CFG.sellRune = data.sellRune end
        if type(data.sellQuest) == "boolean" then CFG.sellQuest = data.sellQuest end
        if type(data.sellConsumables) == "boolean" then CFG.sellConsumables = data.sellConsumables end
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
    -- รันครั้งแรก: ไม่โหลดค่าเก่า ทุกฟีเจอร์เริ่มปิดทั้งหมด
    if Addons.firstRun then return nil end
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
local ForgeUI = (function()
    local ForgeUI = {}
    local TweenService = game:GetService("TweenService")
    local UIS = game:GetService("UserInputService")
    local RunService = game:GetService("RunService")
    local Players = game:GetService("Players")
    local GuiService = game:GetService("GuiService")
    local LocalPlayer = Players.LocalPlayer

    local TOUCH = UIS.TouchEnabled
    local F_BODY = Enum.Font.Gotham
    local F_MED = Enum.Font.GothamMedium
    local F_BOLD = Enum.Font.GothamBold

    -- ธีม light แบบ Field Notes: พื้น #EEF1F7 / การ์ด #FCFDFF / ขอบ #D9E0EC / accent #426FE3
    local THEME = {
        bg = Color3.fromRGB(238, 241, 247),
        bgT = 0.02,
        card = Color3.fromRGB(252, 253, 255),
        cardT = 0,
        field = Color3.fromRGB(242, 244, 249),
        fieldT = 0,
        fieldHover = Color3.fromRGB(230, 236, 252),
        border = Color3.fromRGB(217, 224, 236),
        borderT = 0,
        text = Color3.fromRGB(31, 42, 68),
        muted = Color3.fromRGB(107, 119, 140),
        accent = Color3.fromRGB(66, 111, 227),
        accentBg = Color3.fromRGB(66, 111, 227),
        accentT = 0,
        accentText = Color3.fromRGB(255, 255, 255),
        knobOff = Color3.fromRGB(255, 255, 255),
        tabBar = Color3.fromRGB(228, 234, 249),
        tabSel = Color3.fromRGB(255, 255, 255),
        divider = Color3.fromRGB(217, 224, 236),
    }

    local function new(cls, props, parent)
        local inst = Instance.new(cls)
        for k, v in pairs(props or {}) do
            inst[k] = v
        end
        if parent then inst.Parent = parent end
        return inst
    end

    local function addCorner(inst, r)
        return new("UICorner", { CornerRadius = UDim.new(0, r) }, inst)
    end

    local function addBorder(inst, transparency, thickness, color)
        return new("UIStroke", {
            Color = color or THEME.border,
            Thickness = thickness or 1,
            Transparency = transparency or 0.35,
        }, inst)
    end

    local function addPadding(inst, top, bottom, left, right)
        return new("UIPadding", {
            PaddingTop = UDim.new(0, top),
            PaddingBottom = UDim.new(0, bottom),
            PaddingLeft = UDim.new(0, left),
            PaddingRight = UDim.new(0, right),
        }, inst)
    end

    local function controlH()
        return TOUCH and 52 or 40
    end

    local function bodySize()
        return TOUCH and 16 or 14
    end

    local function descSize()
        return TOUCH and 14 or 12
    end

    local function noneText()
        return (CFG.lang == "EN") and "Not selected" or "ยังไม่ได้เลือก"
    end

    local function tr(en, th)
        return (CFG.lang == "EN") and en or th
    end

    ------------------------------------------------------------------
    -- Card builder: 1 การตั้งค่า = 1 การ์ด (หัวข้อ + คำอธิบาย + ตัวควบคุม)
    ------------------------------------------------------------------
    local function buildCard(sec, o, mode)
        local p = sec.pending
        sec.pending = nil
        local title = (p and p._getHeader()) or (o and o.Name) or ""
        local desc = (p and p._getBody()) or ""

        local card = new("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = THEME.card,
            BackgroundTransparency = THEME.cardT,
            BorderSizePixel = 0,
            ZIndex = 1,
            ClipsDescendants = false,
        })
        addCorner(card, 12)
        addBorder(card, THEME.borderT)
        if TOUCH then
            addPadding(card, 14, 14, 16, 16)
        else
            addPadding(card, 12, 12, 14, 14)
        end
        if mode ~= "toggle" then
            new("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Padding = UDim.new(0, 8),
                HorizontalAlignment = Enum.HorizontalAlignment.Left,
            }, card)
        end

        local textBox = new("Frame", {
            Size = (mode == "toggle") and UDim2.new(1, -(TOUCH and 68 or 58), 0, 0) or UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
        }, card)
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 3),
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
        }, textBox)

        local titleLabel = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = F_MED,
            Text = title,
            TextColor3 = THEME.text,
            TextSize = bodySize(),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 1,
        }, textBox)

        local descLabel = new("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Font = F_BODY,
            Text = desc,
            TextColor3 = THEME.muted,
            TextSize = descSize(),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            LayoutOrder = 2,
            Visible = desc ~= "",
        }, textBox)

        local function setTitle(s)
            titleLabel.Text = tostring(s or "")
        end
        local function setDesc(s)
            s = tostring(s or "")
            descLabel.Text = s
            descLabel.Visible = s ~= ""
        end
        if p then p._bind(setTitle, setDesc) end
        return card, setTitle, setDesc
    end

    ------------------------------------------------------------------
    -- Section: กลุ่มของการ์ด (Left / Right)
    ------------------------------------------------------------------
    local function newSection(ctx, side)
        local sec = { items = {}, side = side or "Left", pending = nil, ctx = ctx }

        function sec:Header(o)
            local frame = new("Frame", {
                Size = UDim2.new(1, 0, 0, 26),
                BackgroundTransparency = 1,
            })
            local lbl = new("TextLabel", {
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 2, 0, 0),
                BackgroundTransparency = 1,
                Font = F_BOLD,
                Text = (o and o.Name) or "",
                TextColor3 = THEME.muted,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, frame)
            sec.items[#sec.items + 1] = frame
            return {
                UpdateName = function(_, s) lbl.Text = tostring(s or "") end,
            }
        end

        function sec:Label(o)
            local frame = new("Frame", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                            BackgroundColor3 = THEME.card,
            BackgroundTransparency = THEME.cardT,
            BorderSizePixel = 0,
        })
            addCorner(frame, 10)
            addBorder(frame, THEME.borderT)
            addPadding(frame, 9, 9, 12, 12)
            local lbl = new("TextLabel", {
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Font = F_BODY,
                Text = (o and o.Text) or "",
                TextColor3 = THEME.text,
                TextSize = descSize() + 1,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextWrapped = true,
            }, frame)
            sec.items[#sec.items + 1] = frame
            return {
                UpdateName = function(_, s) lbl.Text = tostring(s or "") end,
            }
        end

        function sec:Paragraph(o)
            local header = (o and o.Header) or ""
            local body = (o and o.Body) or ""
            local setTitleFn, setDescFn = nil, nil
            local p = {}
            function p._bind(st, sd)
                setTitleFn, setDescFn = st, sd
            end
            function p._getHeader()
                return header
            end
            function p._getBody()
                return body
            end
            function p:UpdateHeader(s)
                header = tostring(s or "")
                if setTitleFn then setTitleFn(header) end
            end
            function p:UpdateBody(s)
                body = tostring(s or "")
                if setDescFn then setDescFn(body) end
            end
            sec.pending = p
            return p
        end

        function sec:Divider()
            local frame = new("Frame", {
                Size = UDim2.new(1, 0, 0, 1),
                BackgroundColor3 = THEME.border,
                BackgroundTransparency = 0.4,
                BorderSizePixel = 0,
            })
            sec.items[#sec.items + 1] = frame
        end

        function sec:Button(o)
            local btn = new("TextButton", {
                Size = UDim2.new(1, 0, 0, TOUCH and 48 or 44),
                BackgroundColor3 = THEME.accentBg,
                BackgroundTransparency = THEME.accentT,
                BorderSizePixel = 0,
                AutoButtonColor = true,
                Font = F_MED,
                Text = (o and o.Name) or "",
                TextColor3 = THEME.accentText,
                TextSize = bodySize(),
                TextTruncate = Enum.TextTruncate.AtEnd,
            })
            addCorner(btn, 10)
            addBorder(btn, 0.72, 1, THEME.accent)
            btn.Activated:Connect(function()
                if o and o.Callback then pcall(o.Callback) end
            end)
            sec.items[#sec.items + 1] = btn
            return {
                UpdateName = function(_, s) btn.Text = tostring(s or "") end,
            }
        end

        function sec:Toggle(o)
            local card, setTitle = buildCard(sec, o, "toggle")
            local state = (o and o.Default) and true or false
            local TW, TH, KW = TOUCH and 48 or 42, TOUCH and 28 or 24, TOUCH and 22 or 18
            local btn = new("TextButton", {
                Size = UDim2.new(0, TOUCH and 58 or 48, 0, TOUCH and 44 or 36),
                Position = UDim2.new(1, 0, 0.5, 0),
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
                ZIndex = 3,
            }, card)
            local track = new("Frame", {
                Size = UDim2.new(0, TW, 0, TH),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = THEME.fieldHover,
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
            }, btn)
            addCorner(track, TH / 2)
            local knob = new("Frame", {
                Size = UDim2.new(0, KW, 0, KW),
                Position = UDim2.new(0, 3, 0.5, 0),
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = THEME.knobOff,
                BorderSizePixel = 0,
            }, track)
            addCorner(knob, KW / 2)

            local function apply(animate)
                local pos = state and UDim2.new(0, TW - KW - 3, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
                local tcol = state and THEME.accent or THEME.fieldHover
                local kcol = THEME.knobOff
                if animate then
                    TweenService:Create(knob, TweenInfo.new(0.12), { Position = pos, BackgroundColor3 = kcol }):Play()
                    TweenService:Create(track, TweenInfo.new(0.12), { BackgroundColor3 = tcol }):Play()
                else
                    knob.Position = pos
                    knob.BackgroundColor3 = kcol
                    track.BackgroundColor3 = tcol
                end
            end
            apply(false)

            local obj = {}
            local function flip()
                state = not state
                apply(true)
                if o and o.Callback then pcall(o.Callback, state) end
            end
            btn.Activated:Connect(flip)
            function obj:GetState()
                return state
            end
            function obj:UpdateState(v)
                state = v and true or false
                apply(false)
            end
            function obj:UpdateName(s)
                setTitle(s)
            end
            sec.items[#sec.items + 1] = card
            return obj
        end

        function sec:Slider(o)
            local card, setTitle = buildCard(sec, o, "block")
            local minV = tonumber(o and o.Minimum) or 0
            local maxV = tonumber(o and o.Maximum) or 100
            if maxV <= minV then maxV = minV + 1 end
            local precision = tonumber(o and o.Precision) or 0
            local value = tonumber(o and o.Default) or minV

            local function roundVal(v)
                v = math.clamp(v, minV, maxV)
                if precision <= 0 then return math.floor(v + 0.5) end
                local m = 10 ^ precision
                return math.floor(v * m + 0.5) / m
            end
            value = roundVal(value)

            local row = new("Frame", {
                Size = UDim2.new(1, 0, 0, 36),
                BackgroundTransparency = 1,
                LayoutOrder = 2,
            }, card)
            local hit = new("TextButton", {
                Size = UDim2.new(1, -58, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                BackgroundTransparency = 1,
                Text = "",
                AutoButtonColor = false,
            }, row)
            local track = new("Frame", {
                Size = UDim2.new(1, -14, 0, 6),
                Position = UDim2.new(0.5, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = THEME.field,
                BackgroundTransparency = THEME.fieldT,
                BorderSizePixel = 0,
            }, hit)
            addCorner(track, 3)
            local fill = new("Frame", {
                Size = UDim2.new(0, 0, 1, 0),
                BackgroundColor3 = THEME.accent,
                BorderSizePixel = 0,
            }, track)
            addCorner(fill, 3)
            local knob = new("Frame", {
                Size = UDim2.new(0, 16, 0, 16),
                Position = UDim2.new(0, 0, 0.5, 0),
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = THEME.accentText,
                BorderSizePixel = 0,
            }, track)
            addCorner(knob, 8)
            new("UIStroke", { Color = THEME.accent, Thickness = 2 }, knob)
            local valueLabel = new("TextLabel", {
                Size = UDim2.new(0, 50, 0, 28),
                Position = UDim2.new(1, 0, 0.5, 0),
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = THEME.field,
                BackgroundTransparency = THEME.fieldT,
                BorderSizePixel = 0,
                Font = F_MED,
                Text = "",
                TextColor3 = THEME.text,
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
            }, row)
            addCorner(valueLabel, 6)

            local function fmt(v)
                if precision <= 0 then return tostring(math.floor(v + 0.5)) end
                return string.format("%." .. tostring(precision) .. "f", v)
            end
            local function applyVisual()
                local rel = (maxV > minV) and ((value - minV) / (maxV - minV)) or 0
                rel = math.clamp(rel, 0, 1)
                fill.Size = UDim2.new(rel, 0, 1, 0)
                knob.Position = UDim2.new(rel, 0, 0.5, 0)
                valueLabel.Text = fmt(value)
            end
            applyVisual()

            local dragging = false
            local function setFromX(px)
                local rel = math.clamp((px - hit.AbsolutePosition.X) / math.max(hit.AbsoluteSize.X, 1), 0, 1)
                local nv = roundVal(minV + rel * (maxV - minV))
                if nv ~= value then
                    value = nv
                    applyVisual()
                    if o and o.Callback then pcall(o.Callback, value) end
                end
            end
            hit.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = true
                    setFromX(input.Position.X)
                end
            end)
            sec.ctx.track(UIS.InputChanged:Connect(function(input)
                if not dragging then return end
                if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                    setFromX(input.Position.X)
                end
            end))
            sec.ctx.track(UIS.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    dragging = false
                end
            end))

            local obj = {}
            function obj:UpdateValue(v)
                value = roundVal(tonumber(v) or value)
                applyVisual()
            end
            function obj:GetValue()
                return value
            end
            function obj:UpdateName(s)
                setTitle(s)
            end
            sec.items[#sec.items + 1] = card
            return obj
        end

        function sec:Input(o)
            local card, setTitle = buildCard(sec, o, "block")
            local row = new("Frame", {
                Size = UDim2.new(1, 0, 0, controlH()),
                BackgroundColor3 = THEME.field,
                BackgroundTransparency = THEME.fieldT,
                BorderSizePixel = 0,
                LayoutOrder = 2,
            }, card)
            addCorner(row, 10)
            addBorder(row, THEME.borderT)
            addPadding(row, 0, 0, 12, 12)
            local tb = new("TextBox", {
                Size = UDim2.new(1, 0, 1, 0),
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                ClearTextOnFocus = false,
                Font = F_BODY,
                PlaceholderColor3 = THEME.muted,
                PlaceholderText = (o and o.Placeholder) or "",
                Text = (o and o.Default ~= nil) and tostring(o.Default) or "",
                TextColor3 = THEME.text,
                TextSize = bodySize(),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
            }, row)

            local filtering = false
            if o and o.AcceptedCharacters then
                tb:GetPropertyChangedSignal("Text"):Connect(function()
                    if filtering then return end
                    local ok, res = pcall(o.AcceptedCharacters, tb.Text)
                    if ok and type(res) == "string" and res ~= tb.Text then
                        filtering = true
                        tb.Text = res
                        filtering = false
                    end
                end)
            end

            local committing = false
            tb.FocusLost:Connect(function()
                if committing then return end
                committing = true
                if o and o.Callback then pcall(o.Callback, tb.Text) end
                committing = false
            end)

            local obj = {}
            function obj:GetInput()
                return tb.Text
            end
            function obj:UpdateText(text)
                tb.Text = tostring(text or "")
            end
            function obj:UpdateName(s)
                setTitle(s)
            end
            function obj:Focus()
                pcall(function() tb:CaptureFocus() end)
            end
            sec.items[#sec.items + 1] = card
            return obj
        end

        function sec:Dropdown(o)
            local card, setTitle = buildCard(sec, o, "block")
            local multi = (o and o.Multi) and true or false
            local search = (o and o.Search) and true or false
            local options = {}
            local optSet = {}
            local selectedValue = ""
            local selectedSet = {}
            local obj = { Settings = { Name = (o and o.Name) or "" } }

            local selector = new("TextButton", {
                Size = UDim2.new(1, 0, 0, controlH()),
                BackgroundColor3 = THEME.field,
                BackgroundTransparency = THEME.fieldT,
                BorderSizePixel = 0,
                AutoButtonColor = true,
                Text = "",
                LayoutOrder = 2,
            }, card)
            addCorner(selector, 10)
            addBorder(selector, THEME.borderT)
            local valueLabel = new("TextLabel", {
                Size = UDim2.new(1, -40, 1, 0),
                Position = UDim2.new(0, 12, 0, 0),
                BackgroundTransparency = 1,
                Font = F_BODY,
                Text = "-",
                TextColor3 = THEME.muted,
                TextSize = bodySize(),
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Center,
                TextTruncate = Enum.TextTruncate.AtEnd,
            }, selector)
            new("TextLabel", {
                Size = UDim2.new(0, 26, 1, 0),
                Position = UDim2.new(1, -26, 0, 0),
                BackgroundTransparency = 1,
                Font = F_MED,
                Text = "▼",
                TextColor3 = THEME.muted,
                TextSize = 10,
                TextXAlignment = Enum.TextXAlignment.Center,
                TextYAlignment = Enum.TextYAlignment.Center,
            }, selector)

            local function refreshPreview()
                if multi then
                    local names = {}
                    for _, name in ipairs(options) do
                        if selectedSet[name] then names[#names + 1] = name end
                    end
                    for name in pairs(selectedSet) do
                        if not optSet[name] then names[#names + 1] = name end
                    end
                    if #names == 0 then
                        valueLabel.Text = noneText()
                        valueLabel.TextColor3 = THEME.muted
                    else
                        if #names <= 2 then
                            valueLabel.Text = table.concat(names, ", ")
                        else
                            valueLabel.Text = names[1] .. ", " .. names[2] .. "  +" .. tostring(#names - 2)
                        end
                        valueLabel.TextColor3 = THEME.text
                    end
                else
                    if selectedValue == "" then
                        valueLabel.Text = noneText()
                        valueLabel.TextColor3 = THEME.muted
                    else
                        valueLabel.Text = selectedValue
                        valueLabel.TextColor3 = THEME.text
                    end
                end
            end
            refreshPreview()

            function obj:ClearOptions()
                options = {}
                optSet = {}
                refreshPreview()
            end
            function obj:InsertOptions(list)
                if type(list) ~= "table" then return end
                for _, v in ipairs(list) do
                    if type(v) == "string" and v ~= "" and not optSet[v] then
                        optSet[v] = true
                        options[#options + 1] = v
                    end
                end
                refreshPreview()
            end
            function obj:UpdateSelection(sel)
                if multi then
                    selectedSet = {}
                    if type(sel) == "table" then
                        for k, v in pairs(sel) do
                            if type(v) == "string" then
                                selectedSet[v] = true
                            elseif v == true and type(k) == "string" then
                                selectedSet[k] = true
                            end
                        end
                    elseif type(sel) == "string" and sel ~= "" then
                        selectedSet[sel] = true
                    end
                else
                    if type(sel) == "string" then
                        selectedValue = sel
                    elseif type(sel) == "table" and type(sel[1]) == "string" then
                        selectedValue = sel[1]
                    else
                        selectedValue = ""
                    end
                end
                refreshPreview()
            end
            function obj:UpdateName(s)
                obj.Settings.Name = tostring(s or "")
                setTitle(obj.Settings.Name)
            end
            obj._options = function()
                return options
            end
            obj._multi = multi
            obj._search = search
            obj._isSelected = function(name)
                if multi then return selectedSet[name] == true end
                return selectedValue == name
            end
            obj._applyOption = function(name)
                if multi then
                    if selectedSet[name] then
                        selectedSet[name] = nil
                    else
                        selectedSet[name] = true
                    end
                    refreshPreview()
                else
                    selectedValue = name
                    refreshPreview()
                end
            end
            obj._commit = function()
                if multi then
                    local out = {}
                    for name, v in pairs(selectedSet) do
                        if v then out[name] = true end
                    end
                    if o and o.Callback then pcall(o.Callback, out) end
                else
                    if o and o.Callback then pcall(o.Callback, selectedValue) end
                end
            end
            obj._snapshot = function()
                if multi then
                    local copy = {}
                    for name, v in pairs(selectedSet) do
                        if v then copy[name] = true end
                    end
                    return copy
                end
                return selectedValue
            end
            obj._restore = function(snap)
                if multi then
                    selectedSet = {}
                    if type(snap) == "table" then
                        for name, v in pairs(snap) do
                            if v then selectedSet[name] = true end
                        end
                    end
                else
                    selectedValue = type(snap) == "string" and snap or ""
                end
                refreshPreview()
            end

            selector.Activated:Connect(function()
                if sec.ctx.openPicker then sec.ctx.openPicker(obj) end
            end)
            obj.Settings.Name = (o and o.Name) or ""
            sec.items[#sec.items + 1] = card
            return obj
        end

        return sec
    end

    ------------------------------------------------------------------
    -- Window
    ------------------------------------------------------------------
    function ForgeUI:Window(Settings)
        Settings = Settings or {}
        local Win = {}
        local unloaded = false
        local visible = true
        local unloadedCbs = {}
        local tabs = {}
        local currentTab = nil
        local narrow = false
        local mobile = false
        local topInset = 0
        local ctx = {}
        local conns = {}

        local function track(c)
            conns[#conns + 1] = c
            return c
        end
        ctx.track = track

        local gui = Instance.new("ScreenGui")
        gui.Name = "ForgeMineSellUI"
        gui.ResetOnSpawn = false
        gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
        gui.DisplayOrder = 999999
        gui.IgnoreGuiInset = true
        pcall(function() gui.ScreenInsets = Enum.ScreenInsets.None end)
        local parent = nil
        pcall(function()
            if gethui then parent = gethui() end
        end)
        if not parent then
            pcall(function()
                parent = (cloneref and cloneref(game:GetService("CoreGui"))) or game:GetService("CoreGui")
            end)
        end
        if not parent then parent = LocalPlayer:FindFirstChild("PlayerGui") end
        if parent then
            gui.Parent = parent
        else
            pcall(function() gui.Parent = LocalPlayer:WaitForChild("PlayerGui", 5) end)
        end

        local root = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            ClipsDescendants = false,
            ZIndex = 1,
        }, gui)

        local base = new("Frame", {
            Name = "Base",
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(820, 520),
            BackgroundColor3 = THEME.bg,
            BackgroundTransparency = THEME.bgT,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            ZIndex = 1,
        }, root)
        addCorner(base, 16)
        addBorder(base, THEME.borderT)

        -- Header
        local header = new("Frame", {
            Size = UDim2.new(1, 0, 0, 52),
            BackgroundTransparency = 1,
            Active = true,
            ZIndex = 2,
        }, base)
        local titleLabel = new("TextLabel", {
            Size = UDim2.new(1, TOUCH and -100 or -78, 0, 22),
            Position = UDim2.new(0, 16, 0, 8),
            BackgroundTransparency = 1,
            Font = F_BOLD,
            Text = Settings.Title or "",
            TextColor3 = THEME.text,
            TextSize = TOUCH and 18 or 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, header)
        local subtitleLabel = new("TextLabel", {
            Size = UDim2.new(1, TOUCH and -100 or -78, 0, 16),
            Position = UDim2.new(0, 16, 0, 30),
            BackgroundTransparency = 1,
            Font = F_BODY,
            Text = Settings.Subtitle or "",
            TextColor3 = THEME.muted,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Visible = (Settings.Subtitle or "") ~= "",
        }, header)
        local minBtn = new("TextButton", {
            Size = UDim2.new(0, TOUCH and 44 or 36, 0, TOUCH and 38 or 30),
            Position = UDim2.new(1, -10, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundColor3 = THEME.card,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            AutoButtonColor = true,
            Font = F_MED,
            Text = "-",
            TextColor3 = THEME.muted,
            TextSize = 18,
            ZIndex = 3,
        }, header)
        addCorner(minBtn, 8)
        addBorder(minBtn, 0)
        local closeBtn = new("TextButton", {
            Size = UDim2.new(0, TOUCH and 44 or 36, 0, TOUCH and 38 or 30),
            Position = UDim2.new(1, -50, 0.5, 0),
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundColor3 = THEME.card,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            AutoButtonColor = true,
            Font = F_MED,
            Text = "×",
            TextColor3 = THEME.text,
            TextSize = 18,
            ZIndex = 3,
        }, header)
        addCorner(closeBtn, 8)
        addBorder(closeBtn, 0)
        minBtn.Position = UDim2.new(1, -10, 0.5, 0)

        -- Tab bar + content
        local TAB_H = TOUCH and 48 or 42
        local tabBar = new("ScrollingFrame", {
            Position = UDim2.new(0, 12, 0, 52),
            Size = UDim2.new(1, -24, 0, TAB_H),
            BackgroundColor3 = THEME.tabBar,
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.X,
            ScrollingDirection = Enum.ScrollingDirection.X,
            ScrollBarThickness = 0,
            ZIndex = 2,
        }, base)
        addCorner(tabBar, 12)
        addPadding(tabBar, 0, 0, 6, 6)
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            VerticalAlignment = Enum.VerticalAlignment.Center,
        }, tabBar)

        local contentTop = 52 + TAB_H + 8
        local contentHost = new("Frame", {
            Position = UDim2.new(0, 10, 0, contentTop),
            Size = UDim2.new(1, -20, 1, -(contentTop + 10)),
            BackgroundTransparency = 1,
            ClipsDescendants = false,
        }, base)

        -- Floating hide/show icon (always shown on mobile, shown on PC when hidden)
        local FLOAT_SIZE = TOUCH and 52 or 46
        local floating = new("Frame", {
            Size = UDim2.fromOffset(FLOAT_SIZE, FLOAT_SIZE),
            BackgroundColor3 = THEME.accentBg,
            BackgroundTransparency = THEME.accentT,
            BorderSizePixel = 0,
            Active = true,
            Visible = false,
            ZIndex = 10,
        }, root)
        addCorner(floating, 999)
        addBorder(floating, 0.72, 1, THEME.accent)
        local floatBtn = new("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 10,
        }, floating)
        for i = 0, 2 do
            new("Frame", {
                Size = UDim2.fromOffset(18, 2),
                Position = UDim2.new(0.5, -9, 0.5, -6 + i * 6),
                BackgroundColor3 = THEME.accentText,
                BorderSizePixel = 0,
                ZIndex = 11,
            }, floating)
        end
        local floatDragging, floatMoved, floatDragStart, floatBasePos = false, false, nil, nil
        local floatDraggedOnce = false
        floatBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                floatDragging = true
                floatMoved = false
                floatDragStart = input.Position
                floatBasePos = floating.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End and floatDragging then
                        floatDragging = false
                        if floatMoved then
                            task.delay(0.2, function() floatMoved = false end)
                        end
                    end
                end)
            end
        end)
        track(UIS.InputChanged:Connect(function(input)
            if not floatDragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local d = input.Position - floatDragStart
                if math.abs(d.X) + math.abs(d.Y) > 8 then
                    floatMoved = true
                    floatDraggedOnce = true
                end
                local cam = workspace.CurrentCamera
                local vp = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
                local x = math.clamp(floatBasePos.X.Offset + d.X, 4, math.max(4, vp.X - FLOAT_SIZE - 4))
                local y = math.clamp(floatBasePos.Y.Offset + d.Y, topInset + 4, math.max(topInset + 4, vp.Y - FLOAT_SIZE - 4))
                floating.Position = UDim2.fromOffset(x, y)
            end
        end))
        floatBtn.Activated:Connect(function()
            if floatMoved then return end
            Win:SetState(not visible)
        end)

        -- Modal picker (dropdown)
        local modal = new("Frame", {
            Size = UDim2.fromScale(1, 1),
            BackgroundTransparency = 1,
            Visible = false,
            ZIndex = 20,
        }, root)
        local dim = new("TextButton", {
            Size = UDim2.fromScale(1, 1),
            BackgroundColor3 = Color3.fromRGB(0, 0, 0),
            BackgroundTransparency = 0.45,
            BorderSizePixel = 0,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 20,
        }, modal)
        local panel = new("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(400, 420),
            BackgroundColor3 = THEME.bg,
            BackgroundTransparency = THEME.bgT,
            BorderSizePixel = 0,
            ZIndex = 21,
        }, modal)
        addCorner(panel, 16)
        addBorder(panel, THEME.borderT)
        local mTitle = new("TextLabel", {
            Size = UDim2.new(1, -70, 0, 22),
            Position = UDim2.new(0, 16, 0, 12),
            BackgroundTransparency = 1,
            Font = F_BOLD,
            Text = "",
            TextColor3 = THEME.text,
            TextSize = 16,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, panel)
        local mClose = new("TextButton", {
            Size = UDim2.fromOffset(32, 32),
            Position = UDim2.new(1, -12, 0, 8),
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = THEME.field,
            BackgroundTransparency = THEME.fieldT,
            BorderSizePixel = 0,
            AutoButtonColor = true,
            Font = F_MED,
            Text = "×",
            TextColor3 = THEME.muted,
            TextSize = 18,
        }, panel)
        addCorner(mClose, 10)

        local searchBox = new("Frame", {
            Position = UDim2.new(0, 12, 0, 44),
            Size = UDim2.new(1, -24, 0, TOUCH and 46 or 38),
            BackgroundColor3 = THEME.field,
            BackgroundTransparency = THEME.fieldT,
            BorderSizePixel = 0,
        }, panel)
        addCorner(searchBox, 10)
        addBorder(searchBox, THEME.borderT)
        addPadding(searchBox, 0, 0, 12, 12)
        local mSearch = new("TextBox", {
            Size = UDim2.new(1, 0, 1, 0),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            ClearTextOnFocus = false,
            Font = F_BODY,
            PlaceholderColor3 = THEME.muted,
            PlaceholderText = tr("Search...", "ค้นหา..."),
            Text = "",
            TextColor3 = THEME.text,
            TextSize = bodySize(),
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
        }, searchBox)

        local mList = new("ScrollingFrame", {
            Position = UDim2.new(0, 12, 0, 90),
            Size = UDim2.new(1, -24, 1, -150),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollingDirection = Enum.ScrollingDirection.Y,
            ScrollBarThickness = TOUCH and 7 or 4,
            ScrollBarImageColor3 = THEME.muted,
            ScrollBarImageTransparency = 0.45,
            VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
        }, panel)
        new("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 6),
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
        }, mList)

        local mDone = new("TextButton", {
            AnchorPoint = Vector2.new(0.5, 1),
            Position = UDim2.new(0.5, 0, 1, -12),
            Size = UDim2.new(1, -24, 0, TOUCH and 48 or 40),
            BackgroundColor3 = THEME.accentBg,
            BackgroundTransparency = THEME.accentT,
            BorderSizePixel = 0,
            AutoButtonColor = true,
            Font = F_MED,
            Text = tr("Done", "ตกลง"),
            TextColor3 = THEME.accentText,
            TextSize = bodySize(),
            Visible = false,
        }, panel)
        addCorner(mDone, 10)
        addBorder(mDone, 0.72, 1, THEME.accent)

        local pickerDrop = nil
        local pickerFilter = ""
        local pickerBackup = nil

        local pickerRebuild -- forward

        local function pickerClose(cancel)
            local d = pickerDrop
            if cancel and d and d._restore and pickerBackup ~= nil then
                pcall(d._restore, pickerBackup)
            end
            pickerDrop = nil
            pickerBackup = nil
            modal.Visible = false
        end

        pickerRebuild = function()
            local drop = pickerDrop
            if not drop then return end
            for _, ch in ipairs(mList:GetChildren()) do
                if ch:IsA("GuiObject") then ch:Destroy() end
            end
            local opts = drop._options()
            local q = pickerFilter
            local rowH = TOUCH and 54 or 42
            local count = 0
            for _, name in ipairs(opts) do
                local match = (q == "") or (string.find(string.lower(name), q, 1, true) ~= nil)
                if match then
                    count = count + 1
                    local selected = drop._isSelected(name)
                    local row = new("TextButton", {
                        Size = UDim2.new(1, -6, 0, rowH),
                        BackgroundColor3 = selected and THEME.fieldHover or THEME.card,
                        BackgroundTransparency = selected and THEME.accentT or THEME.cardT,
                        BorderSizePixel = 0,
                        AutoButtonColor = true,
                        Text = "",
                        LayoutOrder = count,
                    }, mList)
                    addCorner(row, 10)
                    local box = new("Frame", {
                        Size = UDim2.fromOffset(20, 20),
                        Position = UDim2.new(0, 10, 0.5, 0),
                        AnchorPoint = Vector2.new(0, 0.5),
                        BackgroundColor3 = selected and THEME.accent or THEME.field,
                        BackgroundTransparency = selected and 0 or THEME.fieldT,
                        BorderSizePixel = 0,
                    }, row)
                    addCorner(box, 6)
                    if selected then
                        new("Frame", {
                            Size = UDim2.fromOffset(10, 10),
                            Position = UDim2.new(0.5, 0, 0.5, 0),
                            AnchorPoint = Vector2.new(0.5, 0.5),
                            BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                            BorderSizePixel = 0,
                        }, box)
                    else
                        addBorder(box, 0.3)
                    end
                    new("TextLabel", {
                        Size = UDim2.new(1, -48, 1, 0),
                        Position = UDim2.new(0, 38, 0, 0),
                        BackgroundTransparency = 1,
                        Font = F_BODY,
                        Text = name,
                        TextColor3 = THEME.text,
                        TextSize = bodySize(),
                        TextXAlignment = Enum.TextXAlignment.Left,
                        TextYAlignment = Enum.TextYAlignment.Center,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                    }, row)
                    row.Activated:Connect(function()
                        if not pickerDrop then return end
                        local d = pickerDrop
                        if d._multi then
                            d._applyOption(name)
                            pickerRebuild()
                        else
                            d._applyOption(name)
                            pickerClose(false)
                            d._commit()
                        end
                    end)
                end
            end
            if count == 0 then
                new("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 44),
                    BackgroundTransparency = 1,
                    Font = F_BODY,
                    Text = tr("No options yet", "ยังไม่มีตัวเลือก"),
                    TextColor3 = THEME.muted,
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    TextYAlignment = Enum.TextYAlignment.Center,
                }, mList)
            end
        end

        mSearch:GetPropertyChangedSignal("Text"):Connect(function()
            pickerFilter = string.lower(mSearch.Text or "")
            if pickerDrop then pickerRebuild() end
        end)
        dim.Activated:Connect(function() pickerClose(true) end)
        mClose.Activated:Connect(function() pickerClose(true) end)
        mDone.Activated:Connect(function()
            local d = pickerDrop
            pickerClose(false)
            if d then d._commit() end
        end)

        function ctx.openPicker(drop)
            if drop._onOpen then pcall(drop._onOpen) end
            local cam = workspace.CurrentCamera
            local vp = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
            pickerDrop = nil
            pickerBackup = drop._snapshot and drop._snapshot() or nil
            pickerFilter = ""
            mSearch.Text = ""
            pickerDrop = drop
            mTitle.Text = drop.Settings.Name or ""
            local useSearch = drop._search or (#drop._options() > 10)
            searchBox.Visible = useSearch
            mDone.Visible = drop._multi
            local searchH = TOUCH and 46 or 38
            local listTop = useSearch and (TOUCH and 100 or 90) or 48
            local listBottom = drop._multi and (TOUCH and 72 or 64) or 12
            mList.Position = UDim2.new(0, 12, 0, listTop)
            mList.Size = UDim2.new(1, -24, 1, -(listTop + listBottom))
            local w = math.min(TOUCH and 520 or 430, math.max(240, vp.X - (TOUCH and 16 or 24)))
            local h = TOUCH and math.min(math.floor(vp.Y * 0.88), vp.Y - topInset - 16) or math.min(540, math.max(220, math.min(math.floor(vp.Y * 0.62), vp.Y - topInset - 24)))
            panel.Size = UDim2.fromOffset(w, h)
            modal.Visible = true
            pickerRebuild()
        end

        -- Drag window (PC + mobile), clamped inside screen
        local dragging, dragStart, dragCenter = false, nil, nil
        header.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                dragCenter = Vector2.new(
                    base.AbsolutePosition.X + base.AbsoluteSize.X / 2,
                    base.AbsolutePosition.Y + base.AbsoluteSize.Y / 2
                )
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            end
        end)
        track(UIS.InputChanged:Connect(function(input)
            if not dragging then return end
            if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
                local cam = workspace.CurrentCamera
                local vp = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
                local w, h = base.AbsoluteSize.X, base.AbsoluteSize.Y
                local d = input.Position - dragStart
                local minX, maxX = w / 2, math.max(w / 2, vp.X - w / 2)
                local minY, maxY = topInset + h / 2, math.max(topInset + h / 2, vp.Y - h / 2)
                local cx = math.clamp(dragCenter.X + d.X, minX, maxX)
                local cy = math.clamp(dragCenter.Y + d.Y, minY, maxY)
                base.Position = UDim2.fromOffset(math.floor(cx), math.floor(cy))
            end
        end))

        minBtn.Activated:Connect(function()
            Win:SetState(false)
        end)
        closeBtn.Activated:Connect(function()
            if Win.OnClose then pcall(Win.OnClose) end
        end)
        track(UIS.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed then return end
            if input.KeyCode == Enum.KeyCode.RightControl then
                Win:SetState(not visible)
            end
        end))

        function Win:UpdateTitle(s)
            titleLabel.Text = tostring(s or "")
        end
        function Win:UpdateSubtitle(s)
            subtitleLabel.Text = tostring(s or "")
            subtitleLabel.Visible = subtitleLabel.Text ~= ""
        end
        function Win:SetState(v)
            visible = v and true or false
            base.Visible = visible
            floating.Visible = (not visible) or mobile
            if not visible then pickerClose(true) end
        end
        function Win:GetState()
            return visible
        end
        function Win:GetSize()
            return base.Size
        end
        function Win:SetScale() end
        function Win:onUnloaded(cb)
            if type(cb) == "function" then unloadedCbs[#unloadedCbs + 1] = cb end
        end
        function Win:Unload()
            if unloaded then return end
            unloaded = true
            for _, cb in ipairs(unloadedCbs) do pcall(cb) end
            for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
            pcall(function() gui:Destroy() end)
        end

        local function applySizes()
            local cam = workspace.CurrentCamera
            local vp = (cam and cam.ViewportSize) or Vector2.new(1920, 1080)
            if not vp or vp.X <= 0 or vp.Y <= 0 then vp = Vector2.new(1920, 1080) end
            topInset = 0
            pcall(function()
                local ins = GuiService:GetGuiInset()
                if ins and ins.Y then topInset = ins.Y end
            end)
            local isMobile = TOUCH and (vp.X < 1100 or vp.Y < 700)
            mobile = isMobile
            narrow = (vp.X < 800) or isMobile
            if mobile then
                -- มือถือ: กินเกือบเต็มจอ (เว้นขอบ 8 ด้านละ) อยู่กลางจอ ลากย้ายได้
                base.AnchorPoint = Vector2.new(0.5, 0.5)
                local maxW = math.max(220, vp.X - 16)
                local maxH = math.max(240, vp.Y - topInset - 16)
                local w = math.min(maxW, math.max(260, math.floor(vp.X - 16)))
                local h = math.min(maxH, math.max(260, math.floor((vp.Y - topInset) * 0.9)))
                base.Size = UDim2.fromOffset(w, h)
                base.Position = UDim2.fromOffset(math.floor(vp.X / 2), math.floor(topInset + (vp.Y - topInset) / 2))
            else
                base.AnchorPoint = Vector2.new(0.5, 0.5)
                base.Position = UDim2.fromScale(0.5, 0.5)
                local w = math.clamp(math.floor(vp.X * 0.425), 700, 920)
                local h = math.clamp(math.floor(vp.Y * 0.425), 480, 660)
                base.Size = UDim2.fromOffset(w, h)
            end
            local cw = math.max(100, base.Size.X.Offset - 20)
            local ch = math.max(100, base.Size.Y.Offset - contentHost.Position.Y.Offset - 10)
            contentHost.Size = UDim2.fromOffset(cw, ch)
            floating.Visible = (not visible) or mobile
            if not floatDraggedOnce then
                floating.Position = UDim2.fromOffset(12, math.floor(topInset + math.max(12, vp.Y * 0.38)))
            end
            for _, tab in ipairs(tabs) do
                tab:_layout(narrow)
            end
        end

        function Win:TabGroup()
            local tg = {}
            function tg:Tab(o)
                o = o or {}
                local tab = { name = o.Name or "Tab", items = {}, sectionList = {} }

                local btn = new("TextButton", {
                    Size = UDim2.fromOffset(0, TOUCH and 40 or 30),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundColor3 = THEME.tabSel,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    AutoButtonColor = false,
                    Text = "",
                    LayoutOrder = #tabs + 1,
                }, tabBar)
                addCorner(btn, 9)
                new("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    Padding = UDim.new(0, 6),
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                }, btn)
                addPadding(btn, 0, 0, 10, 12)
                local icon = nil
                if o.Image then
                    icon = new("ImageLabel", {
                        Size = UDim2.fromOffset(TOUCH and 20 or 18, TOUCH and 20 or 18),
                        BackgroundTransparency = 1,
                        Image = o.Image,
                        ImageColor3 = THEME.muted,
                        LayoutOrder = 1,
                    }, btn)
                end
                local lbl = new("TextLabel", {
                    Size = UDim2.fromOffset(0, 0),
                    AutomaticSize = Enum.AutomaticSize.XY,
                    BackgroundTransparency = 1,
                    Font = F_MED,
                    Text = tab.name,
                    TextColor3 = THEME.muted,
                    TextSize = TOUCH and 15 or 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    LayoutOrder = 2,
                }, btn)
                tab.button = btn
                tab.label = lbl
                tab.icon = icon
                btn.Activated:Connect(function()
                    if tab and tab.Select then tab:Select() end
                end)

                local view = new("Frame", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                    Visible = false,
                }, contentHost)
                tab.view = view
                local wide = new("Frame", {
                    Size = UDim2.fromScale(1, 1),
                    BackgroundTransparency = 1,
                }, view)
                local function newScroll(parent, order)
                    local sf = new("ScrollingFrame", {
                        BackgroundTransparency = 1,
                        BorderSizePixel = 0,
                        CanvasSize = UDim2.new(0, 0, 0, 0),
                        AutomaticCanvasSize = Enum.AutomaticSize.Y,
                        ScrollingDirection = Enum.ScrollingDirection.Y,
                        ScrollBarThickness = TOUCH and 7 or 4,
                        ScrollBarImageColor3 = THEME.muted,
                        ScrollBarImageTransparency = 0.45,
                        VerticalScrollBarInset = Enum.ScrollBarInset.ScrollBar,
                        Size = UDim2.fromScale(1, 1),
                        LayoutOrder = order,
                    }, parent)
                    new("UIListLayout", {
                        FillDirection = Enum.FillDirection.Vertical,
                        SortOrder = Enum.SortOrder.LayoutOrder,
                        Padding = UDim.new(0, 8),
                        HorizontalAlignment = Enum.HorizontalAlignment.Left,
                    }, sf)
                    addPadding(sf, 4, 12, 2, 8)
                    return sf
                end
                tab.wide = wide
                tab.leftScroll = newScroll(wide, 1)
                tab.rightScroll = newScroll(wide, 2)
                tab.singleScroll = newScroll(view, 1)
                tab.singleScroll.Visible = false

                function tab:_layout(isNarrow)
                    local cw = math.max(100, base.Size.X.Offset - 20)
                    local ch = math.max(100, base.Size.Y.Offset - contentHost.Position.Y.Offset - 10)
                    wide.Size = UDim2.fromOffset(cw, ch)
                    if isNarrow then
                        wide.Visible = false
                        tab.wide.Parent = tab.view
                        tab.singleScroll.Visible = true
                        tab.singleScroll.Size = UDim2.fromOffset(cw, ch)
                        tab.singleScroll.Position = UDim2.fromOffset(0, 0)
                        local order = 0
                        for _, sec in ipairs(tab.sectionList) do
                            if sec.side == "Right" then
                                for _, frame in ipairs(sec.items) do
                                    order = order + 1
                                    frame.LayoutOrder = order
                                    frame.Parent = tab.singleScroll
                                end
                            end
                        end
                        for _, sec in ipairs(tab.sectionList) do
                            if sec.side ~= "Right" then
                                for _, frame in ipairs(sec.items) do
                                    order = order + 1
                                    frame.LayoutOrder = order
                                    frame.Parent = tab.singleScroll
                                end
                            end
                        end
                    else
                        tab.wide.Visible = true
                        tab.wide.Parent = tab.view
                        tab.singleScroll.Visible = false
                        local gap = 10
                        local rightW = math.floor(math.max(230, math.min(320, cw * 0.34)))
                        local leftW = math.max(100, cw - rightW - gap)
                        tab.leftScroll.Size = UDim2.fromOffset(leftW, ch)
                        tab.leftScroll.Position = UDim2.fromOffset(0, 0)
                        tab.rightScroll.Size = UDim2.fromOffset(rightW, ch)
                        tab.rightScroll.Position = UDim2.fromOffset(leftW + gap, 0)
                        local orderL, orderR = 0, 0
                        for _, sec in ipairs(tab.sectionList) do
                            if sec.side == "Right" then
                                for _, frame in ipairs(sec.items) do
                                    orderR = orderR + 1
                                    frame.LayoutOrder = orderR
                                    frame.Parent = tab.rightScroll
                                end
                            else
                                for _, frame in ipairs(sec.items) do
                                    orderL = orderL + 1
                                    frame.LayoutOrder = orderL
                                    frame.Parent = tab.leftScroll
                                end
                            end
                        end
                    end
                end

                function tab:Select()
                    currentTab = tab
                    for _, t in ipairs(tabs) do
                        local sel = (t == tab)
                        t.view.Visible = sel
                        t.button.BackgroundTransparency = sel and 0 or 1
                        t.label.TextColor3 = sel and THEME.accent or THEME.muted
                        if t.icon then t.icon.ImageColor3 = sel and THEME.accent or THEME.muted end
                    end
                    tab:_layout(narrow)
                end

                function tab:Section(so)
                    local sec = newSection(ctx, (so and so.Side) or "Left")
                    tab.sectionList[#tab.sectionList + 1] = sec
                    return sec
                end

                tabs[#tabs + 1] = tab
                tab:_layout(narrow)
                if currentTab == nil then tab:Select() end
                return tab
            end
            return tg
        end

        applySizes()

        local lastVp = Vector2.new(0, 0)
        task.spawn(function()
            while not unloaded do
                local cam = workspace.CurrentCamera
                local vp = cam and cam.ViewportSize
                if vp and (vp.X ~= lastVp.X or vp.Y ~= lastVp.Y) then
                    lastVp = Vector2.new(vp.X, vp.Y)
                    applySizes()
                end
                task.wait(0.25)
            end
        end)

        return Win
    end

    return ForgeUI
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
    for _, name in ipairs(WIKI_ORES) do regName(name) end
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
    drop._onOpen = function()
        if refreshUI then refreshUI() end
    end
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
win = ForgeUI:Window({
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
-- ปุ่ม X ปิดสคริปต์ทั้งหมด (หยุดขุด/แอดออน + ลบ UI)
local function closeScript()
    if unloading then return end
    unloading = true
    if Addons and Addons.ms and Addons.ms.stop then pcall(Addons.ms.stop) end
    pcall(function() win:Unload() end)
end
win.OnClose = closeScript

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

addDesc(rockL, "cardSellQuest", "cardSellQuestDesc")
local questToggle = makeToggle(rockL, "cardSellQuest", CFG.sellQuest, function(value)
    CFG.sellQuest = value
    saveConfig()
end)
uiRefs.sellQuest = questToggle

addDesc(rockL, "cardSellConsumables", "cardSellConsumablesDesc")
local consumablesToggle = makeToggle(rockL, "cardSellConsumables", CFG.sellConsumables, function(value)
    CFG.sellConsumables = value
    saveConfig()
end)
uiRefs.sellConsumables = consumablesToggle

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

local hdrClaim = addR:Header({ Name = L("grpClaim") })
addLoc(hdrClaim, "Header", "grpClaim")

addDesc(addR, "cardClaimCodex", "cardClaimCodexDesc")
local claimCodexToggle = makeToggle(addR, "cardClaimCodex", CFG.autoClaimCodex, function(value)
    CFG.autoClaimCodex = value
    if Addons.claim and Addons.claim.setCodex then pcall(Addons.claim.setCodex, value) end
    saveConfig()
end)
uiRefs.autoClaimCodex = claimCodexToggle

addDesc(addR, "cardClaimMail", "cardClaimMailDesc")
local claimMailToggle = makeToggle(addR, "cardClaimMail", CFG.autoClaimMail, function(value)
    CFG.autoClaimMail = value
    if Addons.claim and Addons.claim.setMail then pcall(Addons.claim.setMail, value) end
    saveConfig()
end)
uiRefs.autoClaimMail = claimMailToggle

addDesc(addR, "cardClaimLevel", "cardClaimLevelDesc")
local claimLevelToggle = makeToggle(addR, "cardClaimLevel", CFG.autoClaimLevel, function(value)
    CFG.autoClaimLevel = value
    if Addons.claim and Addons.claim.setLevel then pcall(Addons.claim.setLevel, value) end
    saveConfig()
end)
uiRefs.autoClaimLevel = claimLevelToggle

addDesc(addR, "cardClaimMedal", "cardClaimMedalDesc")
local claimMedalToggle = makeToggle(addR, "cardClaimMedal", CFG.autoClaimMedal, function(value)
    CFG.autoClaimMedal = value
    if Addons.claim and Addons.claim.setMedal then pcall(Addons.claim.setMedal, value) end
    saveConfig()
end)
uiRefs.autoClaimMedal = claimMedalToggle

addDesc(addR, "cardClaimQuestBoard", "cardClaimQuestBoardDesc")
local claimQuestBoardToggle = makeToggle(addR, "cardClaimQuestBoard", CFG.autoClaimQuestBoard, function(value)
    CFG.autoClaimQuestBoard = value
    if Addons.claim and Addons.claim.setQuestBoard then pcall(Addons.claim.setQuestBoard, value) end
    saveConfig()
end)
uiRefs.autoClaimQuestBoard = claimQuestBoardToggle

addDesc(addR, "cardClaimInterval", "cardClaimIntervalDesc")
local claimIntervalInput = makeNumberInput(addR, "cardClaimInterval", CFG.claimInterval, 5, 600, function(v)
    CFG.claimInterval = v
    if Addons.claim and Addons.claim.setInterval then pcall(Addons.claim.setInterval, v) end
end)
uiRefs.claimInterval = claimIntervalInput

local hdrDungeon = addR:Header({ Name = L("grpDungeon") })
addLoc(hdrDungeon, "Header", "grpDungeon")

addDesc(addR, "cardDungeon", "cardDungeonDesc")
local dungeonToggle = makeToggle(addR, "cardDungeon", CFG.autoDungeon, function(value)
    CFG.autoDungeon = value
    if Addons.dungeon and Addons.dungeon.setEnabled then pcall(Addons.dungeon.setEnabled, value) end
    saveConfig()
end)
uiRefs.autoDungeon = dungeonToggle

addDesc(addR, "cardDungeonIndex", "cardDungeonIndexDesc")
local dungeonIndexInput = makeNumberInput(addR, "cardDungeonIndex", CFG.dungeonIndex, 1, 2, function(v)
    CFG.dungeonIndex = v
    if Addons.dungeon and Addons.dungeon.setIndex then pcall(Addons.dungeon.setIndex, v) end
end)
uiRefs.dungeonIndex = dungeonIndexInput

addDesc(addR, "cardDungeonTier", "cardDungeonTierDesc")
local dungeonTierInput = makeNumberInput(addR, "cardDungeonTier", CFG.dungeonTier, 1, 10, function(v)
    CFG.dungeonTier = v
    if Addons.dungeon and Addons.dungeon.setTier then pcall(Addons.dungeon.setTier, v) end
end)
uiRefs.dungeonTier = dungeonTierInput

addDesc(addR, "cardDungeonDelay", "cardDungeonDelayDesc")
local dungeonDelayInput = makeNumberInput(addR, "cardDungeonDelay", CFG.dungeonDelay, 3, 120, function(v)
    CFG.dungeonDelay = v
    if Addons.dungeon and Addons.dungeon.setDelay then pcall(Addons.dungeon.setDelay, v) end
end)
uiRefs.dungeonDelay = dungeonDelayInput

addDesc(addR, "cardDungeonStay", "cardDungeonStayDesc")
local dungeonStayInput = makeNumberInput(addR, "cardDungeonStay", CFG.dungeonStay, 5, 600, function(v)
    CFG.dungeonStay = v
    if Addons.dungeon and Addons.dungeon.setStay then pcall(Addons.dungeon.setStay, v) end
end)
uiRefs.dungeonStay = dungeonStayInput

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
    if Addons.claim then
        if Addons.claim.getCodex then CFG.autoClaimCodex = Addons.claim.getCodex() and true or false end
        if Addons.claim.getMail then CFG.autoClaimMail = Addons.claim.getMail() and true or false end
        if Addons.claim.getLevel then CFG.autoClaimLevel = Addons.claim.getLevel() and true or false end
        if Addons.claim.getMedal then CFG.autoClaimMedal = Addons.claim.getMedal() and true or false end
        if Addons.claim.getQuestBoard then CFG.autoClaimQuestBoard = Addons.claim.getQuestBoard() and true or false end
        if Addons.claim.getInterval then CFG.claimInterval = Addons.claim.getInterval() end
    end
    if Addons.dungeon then
        if Addons.dungeon.getEnabled then CFG.autoDungeon = Addons.dungeon.getEnabled() and true or false end
        if Addons.dungeon.getIndex then CFG.dungeonIndex = Addons.dungeon.getIndex() end
        if Addons.dungeon.getTier then CFG.dungeonTier = Addons.dungeon.getTier() end
        if Addons.dungeon.getDelay then CFG.dungeonDelay = Addons.dungeon.getDelay() end
        if Addons.dungeon.getStay then CFG.dungeonStay = Addons.dungeon.getStay() end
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
            e.obj:UpdateName(L(e.key))
        end
    end

    -- toggles and inputs
    syncToggle(uiRefs.autoSell, CFG.autoSell)
    syncToggle(uiRefs.sellEssence, CFG.sellEssence)
    syncToggle(uiRefs.sellRune, CFG.sellRune)
    syncToggle(uiRefs.sellQuest, CFG.sellQuest)
    syncToggle(uiRefs.sellConsumables, CFG.sellConsumables)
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
    syncToggle(uiRefs.autoClaimCodex, CFG.autoClaimCodex)
    syncToggle(uiRefs.autoClaimMail, CFG.autoClaimMail)
    syncToggle(uiRefs.autoClaimLevel, CFG.autoClaimLevel)
    syncToggle(uiRefs.autoClaimMedal, CFG.autoClaimMedal)
    syncToggle(uiRefs.autoClaimQuestBoard, CFG.autoClaimQuestBoard)
    syncInput(uiRefs.claimInterval, tostring(CFG.claimInterval))
    syncToggle(uiRefs.autoDungeon, CFG.autoDungeon)
    syncInput(uiRefs.dungeonIndex, tostring(CFG.dungeonIndex))
    syncInput(uiRefs.dungeonTier, tostring(CFG.dungeonTier))
    syncInput(uiRefs.dungeonDelay, tostring(CFG.dungeonDelay))
    syncInput(uiRefs.dungeonStay, tostring(CFG.dungeonStay))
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

-- อัปเดตรายชื่อโซน/แร่อัตโนมัติเมื่อเข้าอ่าว (ย้ายเกาะ/มีโซนใหม่) หรือ Index โหลดเสร็จ
-- ไม่ต้องเปิดลิสต์ก่อน ทำงานทุก 1 วิ และรีเฟรชเฉพาะตอนข้อมูลเปลี่ยน
local lastListSig = nil
task.spawn(function()
    while alive do
        task.wait(1)
        if alive then
            local sig, okSig
            okSig, sig = pcall(function()
                local islandKey = currentIsland()
                return tostring(islandKey) .. "#" .. table.concat(buildZoneOptions(), "|")
            end)
            local dirty = listsDirty
            listsDirty = false
            if okSig and (dirty or sig ~= lastListSig) then
                lastListSig = sig
                pcall(refreshUI)
            elseif not okSig then
                listsDirty = dirty
            end
        end
    end
end)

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
        if Addons.claim and Addons.claim.stop then pcall(Addons.claim.stop) end
        if Addons.dungeon and Addons.dungeon.stop then pcall(Addons.dungeon.stop) end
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
    getMode = function()
        return CFG.mode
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
    enabled = false,     -- เริ่มปิดก่อน (รันครั้งแรกทุกอย่างปิด)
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
                            skillUse("X", "SkillB")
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
        elseif sellRunning or sellBusy or (Addons.dungeonBusy and Addons.dungeonBusy()) then
            -- กำลังขายของ/อยู่ dungeon: ไม่แย่งเวลา
            task.wait(0.3)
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
    enabled = false,     -- เริ่มปิดก่อน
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
            and not sellRunning and not sellBusy and not (Addons.dungeonBusy and Addons.dungeonBusy())
            and part ~= nil and part.Parent ~= nil
            and not looksGone(entry.model) and not looksGone(part)
    end)
end

local function huntComet()
    while alive and CFG.enabled and farmRunning() and not sellRunning and not sellBusy
        and not (Addons.dungeonBusy and Addons.dungeonBusy()) do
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
        elseif sellRunning or sellBusy or (Addons.dungeonBusy and Addons.dungeonBusy()) then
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
    enabled = false,     -- เริ่มปิดก่อน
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
    { id = "MinerPotion1", label = "Miner Potion I", ids = { "MinerPotion1", "Miner Potion I", "MinerPotion" } },
    { id = "Fungi's Potion", label = "Fungi's Potion", ids = { "Fungi's Potion", "FungiPotion", "FungisPotion" } },
}

local function potionIds(p)
    if type(p.ids) == "table" then return p.ids end
    return { p.id }
end

local function normName(s)
    return tostring(s or ""):lower():gsub("[^%w]", "")
end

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

-- หา service ใน ReplicatedStorage: รองรับทั้ง RS.Packages.Knit.Services... และ RS.Shared.Packages...
local function findServiceNode(serviceName)
    local RS = game:GetService("ReplicatedStorage")
    local direct = RS:FindFirstChild(serviceName)
    if direct then return direct end
    for _, rootName in ipairs({ "Packages", "Shared", "Knit", "Services" }) do
        local root = RS:FindFirstChild(rootName)
        if root then
            local found = root:FindFirstChild(serviceName, true)
            if found then return found end
        end
    end
    return RS:FindFirstChild(serviceName, true)
end

local function getToolRemote()
    local node = findServiceNode("ToolService")
    local rf = node and node:FindFirstChild("RF")
    rf = rf and rf:FindFirstChild("ToolActivated")
    if rf then return rf end
    local RS = game:GetService("ReplicatedStorage")
    for _, rootName in ipairs({ "Packages", "Shared" }) do
        local root = RS:FindFirstChild(rootName)
        local found = root and root:FindFirstChild("ToolActivated", true)
        if found then return found end
    end
    return nil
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
    local node = findServiceNode("ProximityService")
    local rf = node and node:FindFirstChild("RF")
    rf = rf and rf:FindFirstChild("Purchase")
    if rf then return rf end
    local RS = game:GetService("ReplicatedStorage")
    for _, rootName in ipairs({ "Packages", "Shared" }) do
        local root = RS:FindFirstChild(rootName)
        local found = root and root:FindFirstChild("Purchase", true)
        if found then return found end
    end
    return nil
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
    for _, id in ipairs(potionIds(p)) do
        if activatePotion(id) then
            local before = perkRemaining(id)
            task.wait(1.1)
            local after = perkRemaining(id)
            if after ~= nil and (before == nil or after >= before) then
                return true
            end
        end
    end
    return false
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
    if Addons.dungeonBusy and Addons.dungeonBusy() then return true end
    return false
end

-- นับ potion ที่มีในตัว (Backpack + Character) ก่อนตัดสินใจไปซื้อ
local function countPotionInBag(p)
    local ids = {}
    for _, id in ipairs(potionIds(p)) do ids[normName(id)] = true end
    local count = 0
    local roots = {}
    local bp = lp:FindFirstChild("Backpack")
    if bp then roots[#roots + 1] = bp end
    if lp.Character then roots[#roots + 1] = lp.Character end
    for _, root in ipairs(roots) do
        local ok, list = pcall(function() return root:GetDescendants() end)
        if ok and type(list) == "table" then
            for _, d in ipairs(list) do
                if d:IsA("Tool") then
                    local key = normName(d.Name)
                    local match = false
                    for id in pairs(ids) do
                        if key == id or key:sub(1, #id) == id then match = true; break end
                    end
                    if match then
                        local n = tonumber(d:GetAttribute("Amount") or d:GetAttribute("Count") or d:GetAttribute("Quantity"))
                        if not n or n < 1 then
                            n = 1
                            local okTxt, txt = pcall(function() return d:FindFirstChild("Amount", true) end)
                            if okTxt and txt and txt:IsA("TextLabel") then
                                local tn = tonumber(tostring(txt.Text):match("(%d+)"))
                                if tn and tn > 0 then n = tn end
                            end
                        end
                        count = count + n
                    end
                end
            end
        end
    end
    return count
end

local function findShop(p)
    local names = potionIds(p)
    local keySet = {}
    for _, n in ipairs(names) do keySet[normName(n)] = true end
    local folder = workspace:FindFirstChild("Proximity")
    local model = nil
    if folder then
        for _, n in ipairs(names) do
            model = folder:FindFirstChild(n)
            if model then break end
        end
        if not model then
            for _, c in ipairs(folder:GetChildren()) do
                if keySet[normName(c.Name)] then model = c; break end
            end
        end
    end
    if not model then
        local ok, found = pcall(function()
            for _, d in ipairs(workspace:GetDescendants()) do
                if d:IsA("Model") or d:IsA("BasePart") then
                    for _, n in ipairs(names) do
                        if d.Name == n or normName(d.Name) == normName(n) then return d end
                    end
                end
            end
        end)
        if ok then model = found end
    end
    if not model then return nil, nil, nil end
    local part = model:IsA("BasePart") and model or model.PrimaryPart
    if not part then part = model:FindFirstChildWhichIsA("BasePart", true) end
    local prompt = model:FindFirstChildOfClass("ProximityPrompt")
    if not prompt then prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true) end
    return part, prompt, model.Name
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
    local part, prompt, shopName = findShop(p)
    if not part then
        setStatus("Potion: ไม่เจอร้าน " .. p.label)
        return false
    end
    local ms = Addons.ms
    if not (ms and ms.tweenTo) then return false end
    setStatus("Potion หมด — บินไปซื้อ " .. p.label)
    local ok = ms.tweenTo(part.Position, 5, 25, shopAlive)
    if not ok then return false end
    setStatus(("Potion: ซื้อ %s x%d"):format(p.label, CFG.buyCount))
    -- ชื่อ id ที่จะลอง: ชื่อ model ร้านจริงก่อน แล้วตามด้วยชื่อในรายการ
    local tryIds, seenId = {}, {}
    local function addId(id)
        if type(id) == "string" and id ~= "" and not seenId[id] then
            seenId[id] = true
            tryIds[#tryIds + 1] = id
        end
    end
    addId(shopName)
    for _, id in ipairs(potionIds(p)) do addId(id) end
    -- วิธีหลัก: เรียก remote ซื้อของร้านโดยตรง (ProximityService.RF.Purchase)
    local purchase = getPurchaseRemote()
    if CFG.debug then print("[AutoPotion] purchase remote=" .. tostring(purchase) .. " shop=" .. tostring(shopName)) end
    if purchase then
        for _, id in ipairs(tryIds) do
            local ok2, res = pcall(function()
                if purchase:IsA("RemoteEvent") then
                    purchase:FireServer(id, CFG.buyCount)
                    return true
                end
                return purchase:InvokeServer(id, CFG.buyCount)
            end)
            if ok2 and res ~= false then
                task.wait(0.6)
                return true
            end
            if CFG.debug then print("[AutoPotion] Purchase failed: " .. tostring(id) .. " -> " .. tostring(res)) end
        end
    end
    -- สำรอง: ยิง ProximityPrompt ที่ร้านทีละชิ้น
    if not prompt then
        setStatus("Potion: ไม่เจอปุ่มร้าน " .. p.label)
        return false
    end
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
        if not consumePotion(p) then
            -- เช็คในตัวก่อน: ยังมี potion อยู่ในกระเป๋า = ไม่ต้องไปซื้อ
            local bag = countPotionInBag(p)
            if bag > 0 then
                setStatus(("Potion: ในตัวมี %s x%d (ยังกินไม่ได้)"):format(p.label, bag))
                if CFG.debug then print(("[AutoPotion] %s in bag x%d -> skip buying"):format(p.label, bag)) end
            else
                missing[#missing + 1] = p
            end
        end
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
        -- เช็คในตัวอีกครั้งก่อนซื้อ (อาจมีเพื่อนเติม/ของเข้าช่องระหว่างทาง)
        if countPotionInBag(p) > 0 then
            pcall(consumePotion, p)
        elseif buyPotion(p) then
            pcall(consumePotion, p)
        end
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
                    nextAt = os.clock() + 15 -- ถูกบล็อก/ยังซื้อไม่ได้ ลองใหม่ใน 15 วิ (กันหยุด farm ถี่)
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
    enabled = false,     -- เริ่มปิดก่อน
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
    -- path จริง: ReplicatedStorage.Packages.Knit.Services.<service>.RF[name]
    -- รองรับ Shared ครอบด้วย และค้นซ้อนเป็น fallback
    local roots = { RS, RS:FindFirstChild("Packages"), RS:FindFirstChild("Shared") }
    local shared = RS:FindFirstChild("Shared")
    if shared then roots[#roots + 1] = shared:FindFirstChild("Packages") end
    for _, root in ipairs(roots) do
        if root then
            local svc = root:FindFirstChild(service) or root:FindFirstChild(service, true)
            local rf = svc and svc:FindFirstChild("RF")
            local r = rf and rf:FindFirstChild(name)
            if r then return r end
        end
    end
    local pkg = RS:FindFirstChild("Packages")
    return pkg and pkg:FindFirstChild(name, true) or nil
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
            local low = tostring(c.Name):lower()
            if low:find("forge", 1, true) and not low:find("abyss", 1, true) then model = c; break end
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

local function minigamePerfectResult(modName, data, phase)
    -- แบบชัวร์ (ตรงกับสคริปต์อ้างอิงที่ได้ 100%): รอจนครบ RequiredTime แล้วคืน server time ตอนจบ
    local startTime = tonumber(data and data.StartTime) or workspace:GetServerTimeNow()
    local req = tonumber(data and data.RequiredTime) or 0
    local t0 = os.clock()
    log(("minigame %s.Start [%s]: StartTime=%.3f RequiredTime=%.3f -> waiting"):format(tostring(modName), tostring(phase), startTime, req))
    local start = workspace:GetServerTimeNow() - startTime
    task.wait(req)
    local ret = workspace:GetServerTimeNow() - start - task.wait()
    log(("minigame %s.Start [%s]: return=%.3f elapsed=%.3f target=%.3f wall=%.2fs"):format(
        tostring(modName), tostring(phase), ret, ret - startTime, req, os.clock() - t0))
    return ret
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
                                return minigamePerfectResult(mod.Name, data, isMelt and "melt" or "pour")
                            end)
                        end)
                        if okH then
                            original = orig
                            hooked = true
                            hookedModules[modKey] = true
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
                            return minigamePerfectResult(mod.Name, data, isMelt and "melt" or "pour")
                        end
                        hookedModules[modKey] = true
                        hookedModules[mod] = true
                        log("hooked " .. mod.Name .. ".Start via table replacement")
                    end
                else
                    hookedModules[modKey] = true
                    hookedModules[mod] = true
                    logOnce("no Start function in " .. mod.Name)
                end
            else
                log("failed to load " .. tostring(mod.Name) .. ": " .. tostring(tbl))
            end
        end
    end
end

local PERFECT_MIN_RATIO = 0.95 -- Perfect zone: วงในใกล้/เท่าวงนอก (ratio >= 0.95)
local lastHammerGrade = nil

local function hammerFire(btn)
    if not alive or not btn or not btn.Parent then return false end
    local ok = false
    pcall(function() ok = guiSignalClick(btn) end)
    if not ok then
        -- ยิงทุกวิธีก่อน (firesignal/getconnections/VIM) ให้แน่ใจว่าติด
        pcall(function()
            if firesignal then pcall(firesignal, btn.MouseButton1Click) end
        end)
        if getconnections then
            pcall(function()
                for _, c in ipairs(getconnections(btn.MouseButton1Click)) do c:Fire() end
            end)
        end
        pcall(function() ok = guiClick(btn, false) end)
    end
    return ok
end

local function hammerClickNote(btn)
    clickedNotes[btn] = true
    local ok = hammerFire(btn)
    -- กันคลิกไม่ติด: ถ้าปุ่มยังอยู่ ให้ยิงซ้ำอีกหลายครั้งจนกว่าจะหาย (สูงสุด 4 ครั้ง)
    task.spawn(function()
        for i = 1, 4 do
            task.wait(0.03)
            if not alive or not btn.Parent then return end
            hammerFire(btn)
            log(("hammer retry click #%d (note still alive)"):format(i))
        end
    end)
    return ok and 1 or 0
end

local function logHammerGrade(layout)
    task.defer(function()
        task.wait(0.06)
        if not layout or not layout.Parent then return end
        for _, d in ipairs(layout:GetDescendants()) do
            if d:IsA("TextLabel") and guiShown(d) then
                local t = tostring(d.Text or "")
                local tl = string.lower(t)
                if tl == "perfect" or tl == "great" or tl == "good" or tl == "ok" or tl == "bad" then
                    if lastHammerGrade ~= t then
                        lastHammerGrade = t
                        log("hammer grade: " .. t)
                    end
                    return
                end
            end
        end
    end)
end

local function hammerPulse()
    if not (alive and CFG.perfect and CFG.doHammer) then return end
    local fg = forgeGui()
    if not fg then return end
    local layout = fg:FindFirstChild("HammerMinigame") or findIn(fg, "HammerMinigame")
    if not layout or not guiShown(layout) then
        lastHammerGrade = nil
        return
    end
    for _, child in ipairs(layout:GetDescendants()) do
        if child:IsA("GuiButton") and not clickedNotes[child] then
            local frame = child:FindFirstChild("Frame")
            if not frame then
                for _, d in ipairs(child:GetDescendants()) do
                    if d.Name == "Frame" and d:FindFirstChild("Circle") then frame = d; break end
                end
            end
            local circle = frame and frame:FindFirstChild("Circle")
            if frame and circle and circle:IsA("GuiObject") then
                local cs, fs = circle.Size, frame.Size
                local sx, sy = cs.X.Scale, cs.Y.Scale
                local fx, fy = fs.X.Scale, fs.Y.Scale
                -- Perfect: วงในต้องไม่เป็น 0, ไม่ใหญ่กว่าวงนอก, และใกล้/เท่าวงนอกทั้งสองแกน
                if sx > 0 and sy > 0 and fx > 0 and fy > 0
                    and sx <= fx and sy <= fy
                    and (sx / fx) >= PERFECT_MIN_RATIO and (sy / fy) >= PERFECT_MIN_RATIO then
                    local fired = hammerClickNote(child)
                    local ratio = math.min(sx / fx, sy / fy)
                    if lastHammerGrade == nil then
                        log(("hammer click ratio=%.3f (circle=%.2f/%.2f frame=%.2f/%.2f) fired=%d"):format(ratio, sx, sy, fx, fy, fired))
                    end
                    logHammerGrade(layout)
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
    if not model.Parent then return false, "gone" end
    if model:IsA("ClickDetector") then
        local cd = model
        if type(fireclickdetector) ~= "function" then return false, "no fireclickdetector" end
        local ok = pcall(fireclickdetector, cd)
        if ok then return true, "clickdetector(self)" end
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
        if not cd.Parent then return false, "cd gone" end
        local ok = pcall(fireclickdetector, cd)
        if ok then return true, "clickdetector" end
        return false, "clickdetector failed"
    end
    local prompt = model:FindFirstChildWhichIsA("ProximityPrompt", true)
    if prompt and type(fireproximityprompt) == "function" then
        local ok = pcall(fireproximityprompt, prompt)
        if ok then return true, "proximityprompt" end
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

local function findMold()
    local debris = workspace:FindFirstChild("Debris")
    if not debris then return nil end
    local m = debris:FindFirstChild("Mold")
    if m then return m end
    for _, c in ipairs(debris:GetChildren()) do
        if string.lower(c.Name):find("mold", 1, true) then return c end
    end
    return nil
end

-- คลิก Mold แบบ remote (ไม่ใช้เมาส์จริง) ยิงหลายทางพร้อมกัน เพราะไม่รู้ว่าเกมฟัง ClickDetector ฝั่งไหน:
--   1) fireclickdetector     : ยิงเข้า engine (ฝั่ง server ได้รับ MouseClick)
--   2) firesignal MouseClick : ยิง signal ฝั่ง client (ถ้า LocalScript ของเกมฟัง MouseClick เอง)
--   3) getconnections ...:Fire: เรียก handler ที่ต่ออยู่กับ MouseClick ตรงๆ
-- คืน (ok, ข้อความบอกว่าแต่ละทางติดไหม) ไว้ลง log
local moldRemotesLogged = false
local function moldClick(mold, n)
    if not (mold and mold.Parent) then return false, "gone" end
    local cd = mold:FindFirstChildOfClass("ClickDetector") or mold:FindFirstChildWhichIsA("ClickDetector", true)
    if not cd then return false, "no ClickDetector" end
    local anyOk = false
    local parts = {}
    if type(fireclickdetector) == "function" then
        local ok = pcall(fireclickdetector, cd)
        if not ok then ok = pcall(fireclickdetector, cd, 0) end -- บาง executor ต้องใส่ระยะ
        parts[#parts + 1] = "fcd=" .. tostring(ok)
        anyOk = anyOk or ok
    else
        parts[#parts + 1] = "fcd=missing"
    end
    if type(firesignal) == "function" then
        local ok = pcall(firesignal, cd.MouseClick, lp)
        parts[#parts + 1] = "sig=" .. tostring(ok)
        anyOk = anyOk or ok
    else
        parts[#parts + 1] = "sig=missing"
    end
    if type(getconnections) == "function" then
        local fired = 0
        pcall(function()
            for _, c in ipairs(getconnections(cd.MouseClick)) do
                if pcall(function() c:Fire(lp) end) then fired = fired + 1 end
            end
        end)
        parts[#parts + 1] = "conn=" .. tostring(fired)
        anyOk = anyOk or fired > 0
    else
        parts[#parts + 1] = "conn=missing"
    end
    -- ข้อมูลช่วยวิเคราะห์ตอนยังไม่ติด: ระยะจากตัวละครถึง Mold
    local r, mp = hrp(), mold.PrimaryPart or mold:FindFirstChild("Cube", true)
    if r and mp then parts[#parts + 1] = ("dist=%.0f"):format((r.Position - mp.Position).Magnitude) end
    -- ครั้งแรก: ลิสต์ remote ในเกมที่ชื่อมี mold/forge ลง log (แค่ลิสต์ ไม่ได้เรียก) ไว้ดูว่าเกมใช้ remote อะไร
    if not moldRemotesLogged then
        moldRemotesLogged = true
        pcall(function()
            local found = {}
            for _, d in ipairs(game:GetService("ReplicatedStorage"):GetDescendants()) do
                if (d:IsA("RemoteFunction") or d:IsA("RemoteEvent")) then
                    local nm = d.Name:lower()
                    local par = d.Parent and d.Parent.Parent and d.Parent.Parent.Name:lower() or ""
                    if nm:find("mold") or nm:find("forge") or par:find("forge") or par:find("mold") then
                        found[#found + 1] = d:GetFullName()
                    end
                end
            end
            log("mold/forge remotes: " .. (#found > 0 and table.concat(found, " | ") or "none"))
        end)
    end
    return anyOk, table.concat(parts, " ")
end

-- Auto Mold แยกทำงานเอง ไม่ขึ้นกับ busy ของ Auto Forge
-- คลิกทีละครั้งห่างกัน 0.35 วิ (ไม่สแปมทุก 0.04 วิ) สูงสุด 20 ครั้งต่อ Mold 1 อัน
local MOLD_CLICK_INTERVAL = 0.4
local MOLD_MAX_CLICKS = 20
local moldObj = nil
local moldClicks = 0
local moldDone = false
local moldLastClick = 0

task.spawn(function()
    while alive do
        task.wait(0.2)
        if not (alive and CFG.doMold and playerAlive()) then
            moldObj, moldClicks, moldDone = nil, 0, false
        else
            local mold = findMold()
            if not mold then
                if moldObj then log("mold gone: " .. tostring(moldObj.Name) .. " after " .. tostring(moldClicks) .. " clicks") end
                moldObj, moldClicks, moldDone = nil, 0, false
            else
                if mold ~= moldObj then
                    moldObj, moldClicks, moldDone = mold, 0, false
                    local cd = mold:FindFirstChildOfClass("ClickDetector") or mold:FindFirstChildWhichIsA("ClickDetector", true)
                    log(("mold found: %s (%s) clickdetector=%s"):format(mold:GetFullName(), mold.ClassName, cd and "yes" or "no"))
                end
                if not moldDone and mold.Parent and (os.clock() - moldLastClick >= MOLD_CLICK_INTERVAL) then
                    moldLastClick = os.clock()
                    local ok, how = false, "error"
                    pcall(function() ok, how = moldClick(mold, moldClicks + 1) end)
                    moldClicks = moldClicks + 1
                    if moldClicks <= 3 then
                        log(("mold click #%d -> ok=%s how=%s"):format(moldClicks, tostring(ok), tostring(how)))
                    end
                    if moldClicks >= MOLD_MAX_CLICKS then
                        moldDone = true
                        log("mold stop: reached max clicks (" .. MOLD_MAX_CLICKS .. ") but mold still present")
                    end
                end
            end
        end
    end
end)

local function debrisPulse()
    if not alive then return end
    local now = os.clock()
    local debris = workspace:FindFirstChild("Debris")
    if not debris then return end
    if CFG.doHammer and (now - hammerClickAt >= 0.035) then
        hammerClickAt = now
        local model, glow = findHammerTarget(debris)
        if glow then
            local first = lastSword ~= glow
            if first then lastSword = glow end
            for _ = 1, 3 do
                if not glow.Parent then break end
                clickDebrisModel(glow, "SwordGlow")
            end
            if first then
                log(("hammer spam click: workspace.Debris.%s.SwordGlow"):format(tostring(model and model.Name or "?")))
            end
        else
            lastSword = nil
        end
    end
end

local function craftOnce()
    local cycleStart = os.clock()
    log(("craft cycle start at %.3f"):format(cycleStart))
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
            local qStat = es:FindFirstChild("Quality", true)
            if qStat then
                local texts = {}
                for _, d in ipairs(qStat:GetDescendants()) do
                    if d:IsA("TextLabel") and tostring(d.Text or "") ~= "" then
                        texts[#texts + 1] = tostring(d.Text)
                    end
                end
                local qTxt = qStat:FindFirstChild("Stat", true)
                log(("result craft quality: %s | all=%s | cycle=%.2fs"):format(
                    tostring(qTxt and qTxt.Text or "?"),
                    #texts > 0 and table.concat(texts, " / ") or "none",
                    os.clock() - cycleStart))
            else
                log(("result craft quality: Quality frame not found | cycle=%.2fs"):format(os.clock() - cycleStart))
            end
            if accept then
                local sig = guiSignalClick(accept)
                local okClick = sig or guiClick(accept)
                log(("step 5: EndScreen Accept clicked via %s | item=%s"):format(sig and "signal" or (okClick and "VIM" or "failed"), itemName ~= "" and itemName or "(unknown)"))
                crafted = crafted + 1
                setStatus(("Forge: สำเร็จ #%d %s"):format(crafted, itemName))
                local t1 = os.clock()
                while os.clock() - t1 < 3 and endScreen() do task.wait(0.1) end
                log(("forge cycle complete (#%d) total=%.2fs"):format(crafted, os.clock() - cycleStart))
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
    if Addons.dungeonBusy and Addons.dungeonBusy() then return true end
    return false
end

RunService.RenderStepped:Connect(function()
    if not alive then return end
    if CFG.doHammer and CFG.enabled and farmRunning() and not endScreen() then
        pcall(debrisPulse)
    end
    if not (busy or CFG.perfect) then return end
    if endScreen() then return end
    if CFG.perfect then
        pcall(hammerPulse)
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
        elseif sellRunning or sellBusy or (Addons.dungeonBusy and Addons.dungeonBusy()) then
            busy = false
            nextTryAt = now + 1
            task.wait(0.25)
        elseif Addons.ms and Addons.ms.getMode and Addons.ms.getMode() == "mob" then
            -- โหมดตีมอน: ไม่แย่งเวลาไป forge
            busy = false
            nextTryAt = now + 1
            task.wait(0.25)
        else
            if now >= nextTryAt then
                if sellRunning or sellBusy or higherPriorityBusy() then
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
                            nextTryAt = os.clock() + 12 -- ล้มเหลว พัก 12 วิ กันหยุด farm ถี่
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

-- ============================================================
-- 6) AUTO CLAIM REWARDS (Codex / Mail / LevelRewards / MedalQuest / QuestBoard)
-- ============================================================

;(function()
local CFG = {
    codex = false,
    mail = false,
    level = false,
    medal = false,
    questBoard = false,
    intervalSec = 30,
    debug = false,
}

Addons.cfg.claim = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("claim")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()
CFG.intervalSec = math.clamp(math.floor(tonumber(CFG.intervalSec) or 30), 5, 600)

local alive = true

local function log(s)
    print("[AutoClaim] " .. tostring(s))
end

local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

-- เรียก RemoteFunction พร้อมเวลาหมด กันลูปค้างถ้าเซิร์ฟเวอร์ไม่ตอบ
local function invoke(service, name, ...)
    local rf = getRemote(service, name)
    if not rf then return false, "remote not found" end
    local ok, res = invokeWithTimeout(rf, 8, ...)
    if ok then return true, res end
    return false, res
end

-- อ่านรายการที่รับได้จากผลของ MedalQuestService.RF.Check
local function medalEntries(res)
    local out, seen = {}, {}
    local function add(v)
        if type(v) == "string" or type(v) == "number" then
            local key = tostring(v)
            if key ~= "" and not seen[key] then
                seen[key] = true
                out[#out + 1] = v
            end
        elseif type(v) == "table" then
            local id = v.id or v.medalId or v.Id or v.MedalId or v.name or v.Name
            if id ~= nil then add(id) end
        end
    end
    if type(res) == "table" then
        for k, v in pairs(res) do
            if type(k) == "number" then add(v)
            elseif type(k) == "string" and v == true then add(k)
            elseif type(k) == "string" and type(v) == "table" then add(v)
            end
        end
    end
    return out
end

local function runCodex()
    local ok, res = invoke("CodexService", "ClaimAll")
    return ok, ("Codex ClaimAll ok=%s res=%s"):format(tostring(ok), tostring(res))
end

local function runMail()
    local ok, res = invoke("MailService", "ClaimAll")
    return ok, ("Mail ClaimAll ok=%s res=%s"):format(tostring(ok), tostring(res))
end

local function runLevel()
    local ok, res = invoke("LevelRewardsService", "ClaimAll")
    return ok, ("LevelRewards ClaimAll ok=%s res=%s"):format(tostring(ok), tostring(res))
end

local function runMedal()
    local okCheck, resCheck = invoke("MedalQuestService", "Check")
    if not okCheck then
        return false, ("MedalQuest Check failed res=%s"):format(tostring(resCheck))
    end
    local entries = medalEntries(resCheck)
    if #entries > 0 then
        local claimed, last = 0, nil
        for _, entry in ipairs(entries) do
            if not alive then break end
            local okClaim, resClaim = invoke("MedalQuestService", "Claim", entry)
            if okClaim then claimed = claimed + 1 end
            last = resClaim
            task.wait(0.2)
        end
        return claimed > 0, ("MedalQuest Claim %d/%d last=%s"):format(claimed, #entries, tostring(last))
    end
    local okClaim, resClaim = invoke("MedalQuestService", "Claim")
    return okClaim, ("MedalQuest Claim(no arg) ok=%s res=%s"):format(tostring(okClaim), tostring(resClaim))
end

local function runQuestBoard()
    local okQuest, resQuest = invoke("QuestBoardService", "ClaimQuest")
    task.wait(0.2)
    local okChest, resChest = invoke("QuestBoardService", "ClaimChest")
    return (okQuest or okChest), ("QuestBoard ClaimQuest ok=%s ClaimChest ok=%s res=%s"):format(tostring(okQuest), tostring(okChest), tostring(resQuest or resChest))
end

local TASKS = {
    { key = "codex", label = "Codex", enabled = function() return CFG.codex end, run = runCodex },
    { key = "mail", label = "Mail", enabled = function() return CFG.mail end, run = runMail },
    { key = "level", label = "LevelRewards", enabled = function() return CFG.level end, run = runLevel },
    { key = "medal", label = "MedalQuest", enabled = function() return CFG.medal end, run = runMedal },
    { key = "questBoard", label = "QuestBoard", enabled = function() return CFG.questBoard end, run = runQuestBoard },
}

task.spawn(function()
    local nextAt, wasOn = {}, {}
    while alive do
        local now = os.clock()
        for _, taskDef in ipairs(TASKS) do
            if not alive then break end
            if not taskDef.enabled() then
                wasOn[taskDef.key] = false
                nextAt[taskDef.key] = nil
            else
                if not wasOn[taskDef.key] then
                    wasOn[taskDef.key] = true
                    nextAt[taskDef.key] = now -- ทำงานทันทีเมื่อเพิ่งเปิด toggle
                end
                if now >= (nextAt[taskDef.key] or 0) then
                    nextAt[taskDef.key] = now + CFG.intervalSec
                    local ok, success, msg = pcall(taskDef.run)
                    if CFG.debug then
                        if ok then
                            log(("%s -> %s"):format(taskDef.label, tostring(msg)))
                        else
                            log(("%s error: %s"):format(taskDef.label, tostring(success)))
                        end
                    end
                end
            end
        end
        task.wait(0.5)
    end
end)

Addons.claim = {
    stop = function()
        alive = false
    end,
    getCodex = function() return CFG.codex end,
    setCodex = function(v) CFG.codex = v and true or false; saveConfig(); syncUI() end,
    getMail = function() return CFG.mail end,
    setMail = function(v) CFG.mail = v and true or false; saveConfig(); syncUI() end,
    getLevel = function() return CFG.level end,
    setLevel = function(v) CFG.level = v and true or false; saveConfig(); syncUI() end,
    getMedal = function() return CFG.medal end,
    setMedal = function(v) CFG.medal = v and true or false; saveConfig(); syncUI() end,
    getQuestBoard = function() return CFG.questBoard end,
    setQuestBoard = function(v) CFG.questBoard = v and true or false; saveConfig(); syncUI() end,
    getInterval = function() return CFG.intervalSec end,
    setInterval = function(v)
        CFG.intervalSec = math.clamp(math.floor(tonumber(v) or CFG.intervalSec), 5, 600)
        saveConfig()
        syncUI()
    end,
    getStatus = function()
        local parts = {}
        if CFG.codex then parts[#parts + 1] = "Codex" end
        if CFG.mail then parts[#parts + 1] = "Mail" end
        if CFG.level then parts[#parts + 1] = "LevelRewards" end
        if CFG.medal then parts[#parts + 1] = "MedalQuest" end
        if CFG.questBoard then parts[#parts + 1] = "QuestBoard" end
        return "AutoClaim: " .. (#parts > 0 and table.concat(parts, ", ") or "off")
    end,
}
task.defer(syncUI)

end)()

-- ============================================================
-- 7) AUTO DUNGEON (DungeonService / MatchmakingService / UI / ProximityPrompt)
-- ============================================================

;(function()
local CFG = {
    enabled = false,
    index = 1,
    tier = 1,
    delaySec = 10,
    staySec = 45,
    debug = true,
}

Addons.cfg.dungeon = CFG

local function saveConfig()
    if Addons.save then Addons.save() end
end

local function loadConfig()
    local data = Addons.readSection("dungeon")
    if not data then return end
    for k, v in pairs(data) do
        if CFG[k] ~= nil and type(v) == type(CFG[k]) then
            CFG[k] = v
        end
    end
end

loadConfig()
CFG.index = math.clamp(math.floor(tonumber(CFG.index) or 1), 1, 2)
CFG.tier = math.clamp(math.floor(tonumber(CFG.tier) or 1), 1, 10)
CFG.delaySec = math.clamp(math.floor(tonumber(CFG.delaySec) or 10), 3, 120)
CFG.staySec = math.clamp(math.floor(tonumber(CFG.staySec) or 45), 5, 600)

local alive = true

local function log(s)
    print("[AutoDungeon] " .. tostring(s))
end

local function dlog(s)
    if CFG.debug then log(s) end
end

local function syncUI()
    local ms = Addons.ms
    if ms and ms.refreshUI then pcall(ms.refreshUI) end
end

local function fmt(v)
    if type(v) == "table" then
        local parts = {}
        for k, x in pairs(v) do
            if #parts >= 8 then parts[#parts + 1] = "..." break end
            parts[#parts + 1] = tostring(k) .. "=" .. tostring(x)
        end
        return "{" .. table.concat(parts, ",") .. "}"
    end
    return tostring(v)
end

local function invoke(service, name, ...)
    local rf = getRemote(service, name)
    if not rf then return false, "remote not found" end
    local ok, res = invokeWithTimeout(rf, 8, ...)
    return ok, res
end

-- หา ProximityPrompt ของ DungeonReturn / DungeonSealed ใน Workspace
local function promptKind(d)
    local anc = d.Parent
    local depth = 0
    while anc and depth < 5 do
        if anc.Name == "DungeonReturn" then return "DungeonReturn" end
        if anc.Name == "DungeonSealed" then return "DungeonSealed" end
        anc = anc.Parent
        depth = depth + 1
    end
    local ok, full = pcall(function() return d:GetFullName() end)
    if ok and type(full) == "string" then
        local low = full:lower()
        if low:find("dungeonreturn", 1, true) then return "DungeonReturn" end
        if low:find("dungeonsealed", 1, true) then return "DungeonSealed" end
    end
    return nil
end

local function promptPath(d)
    local ok, full = pcall(function() return d:GetFullName() end)
    return ok and tostring(full) or "?"
end

local function scanPrompts()
    local found = { DungeonReturn = nil, DungeonSealed = nil, total = 0 }
    local ok, list = pcall(function() return workspace:GetDescendants() end)
    if ok and type(list) == "table" then
        for _, d in ipairs(list) do
            if d:IsA("ProximityPrompt") then
                found.total = found.total + 1
                local kind = promptKind(d)
                if kind and not found[kind] then found[kind] = d end
            end
        end
    end
    return found
end

local function firePrompt(p, label)
    if not p then return false, "no prompt" end
    local method = "fireproximityprompt"
    local ok, err
    if type(fireproximityprompt) == "function" then
        ok, err = pcall(fireproximityprompt, p)
    else
        method = "InputHoldBegin/End"
        ok, err = pcall(function()
            local old = p.HoldDuration
            p.HoldDuration = 0
            p:InputHoldBegin()
            task.wait(0.05)
            p:InputHoldEnd()
            p.HoldDuration = old
        end)
    end
    log(("prompt %s enabled=%s method=%s ok=%s err=%s path=%s"):format(
        tostring(label), tostring(p.Enabled), method, tostring(ok), tostring(err), promptPath(p)))
    return ok, err
end

local function findDeep(root, name)
    if not root then return nil end
    local ok, d = pcall(function() return root:FindFirstChild(name, true) end)
    return ok and d or nil
end

local function scanUI()
    local pg = lp:FindFirstChild("PlayerGui")
    local view = findDeep(pg, "DungeonView")
    local cardName = "Dungeon_" .. tostring(CFG.index)
    local card = (view and findDeep(view, cardName)) or (pg and findDeep(pg, cardName)) or nil
    local hit = card and (findDeep(card, "Hit") or findDeep(card, "TextButton")) or nil
    if not hit and view then hit = findDeep(view, "Hit") end
    return { pg = pg, view = view, card = card, hit = hit }
end

local function clickButton(btn, label)
    if not btn then
        log(("click %s skipped: button not found"):format(tostring(label)))
        return false, "no button"
    end
    local ok, err = false, "firesignal missing"
    if type(firesignal) == "function" then
        ok, err = pcall(firesignal, btn.MouseButton1Click)
    end
    log(("click %s class=%s visible=%s ok=%s err=%s"):format(
        tostring(label), tostring(btn.ClassName), tostring(btn.Visible), tostring(ok), tostring(err)))
    return ok, err
end

local function diagLine(prompts, ui)
    local rem = {}
    local pairsToCheck = {
        { "DungeonService", "Enter" },
        { "DungeonService", "ChooseTier" },
        { "MatchmakingService", "Search" },
        { "MatchmakingService", "Respond" },
        { "MatchmakingService", "GetState" },
    }
    for _, def in ipairs(pairsToCheck) do
        local r = getRemote(def[1], def[2])
        rem[#rem + 1] = def[2] .. "=" .. (r and "yes" or "no")
    end
    local proxDefs = RS:FindFirstChild("Proximities")
    local defReturn = proxDefs and proxDefs:FindFirstChild("DungeonReturn") ~= nil
    local defSealed = proxDefs and proxDefs:FindFirstChild("DungeonSealed") ~= nil
    log(("diag remotes[%s] UI[DungeonView=%s card%s=%s hit=%s] proxDefs[return=%s sealed=%s] prompts[total=%s return=%s sealed=%s]"):format(
        table.concat(rem, ","),
        tostring(ui.view ~= nil), tostring(CFG.index), tostring(ui.card ~= nil), tostring(ui.hit ~= nil),
        tostring(defReturn), tostring(defSealed),
        tostring(prompts.total),
        tostring(prompts.DungeonReturn ~= nil), tostring(prompts.DungeonSealed ~= nil)))
end

local function attemptEnter(prompts)
    local ui = scanUI()
    diagLine(prompts, ui)

    if prompts.DungeonSealed then
        firePrompt(prompts.DungeonSealed, "DungeonSealed(outside)")
        task.wait(0.2)
    end

    local cardName = "Dungeon_" .. tostring(CFG.index)
    if ui.hit then
        clickButton(ui.hit, cardName .. ".Hit")
    elseif ui.card then
        clickButton(ui.card, cardName)
    else
        log(("UI: %s not found in PlayerGui; continue with remotes"):format(cardName))
    end
    task.wait(0.3)

    local okTier, resTier = invoke("DungeonService", "ChooseTier", CFG.tier)
    log(("ChooseTier(%s) ok=%s res=%s"):format(tostring(CFG.tier), tostring(okTier), fmt(resTier)))
    task.wait(0.3)

    local okState, resState = invoke("MatchmakingService", "GetState")
    log(("Matchmaking GetState ok=%s res=%s"):format(tostring(okState), fmt(resState)))

    local okSearch, resSearch = invoke("MatchmakingService", "Search")
    log(("Matchmaking Search ok=%s res=%s"):format(tostring(okSearch), fmt(resSearch)))
    task.wait(0.3)

    local okRespond, resRespond = invoke("MatchmakingService", "Respond", true)
    log(("Matchmaking Respond(true) ok=%s res=%s"):format(tostring(okRespond), fmt(resRespond)))
    task.wait(0.3)

    local okEnter, resEnter = invoke("DungeonService", "Enter", CFG.index)
    log(("Dungeon Enter(%s) ok=%s res=%s"):format(tostring(CFG.index), tostring(okEnter), fmt(resEnter)))
    task.wait(1.5)

    local after = scanPrompts()
    if after.DungeonReturn or after.DungeonSealed then
        log(("enter verify: inside dungeon (return=%s sealed=%s)"):format(
            tostring(after.DungeonReturn ~= nil), tostring(after.DungeonSealed ~= nil)))
        return true
    end
    log("enter verify: still outside (no DungeonReturn/DungeonSealed prompt found)")
    return false
end

-- true เมื่อ addon อื่นกำลังใช้ตัวละคร/หน้าจออยู่ (dungeon ต้องรอ ไม่แย่ง)
local function otherAddonBusy()
    if sellRunning or sellBusy then return true end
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
    local af = Addons.forge
    if af and af.isBusy and af.isBusy() then return true end
    local ap = Addons.potion
    if ap and ap.isBusy and ap.isBusy() then return true end
    return false
end

task.spawn(function()
    local wasOn = false
    local nextAt = 0
    local insideAt = nil
    while alive do
        if not CFG.enabled then
            if wasOn then log("disabled") end
            wasOn = false
            insideAt = nil
        else
            local now = os.clock()
            if not wasOn then
                wasOn = true
                nextAt = 0
                insideAt = nil
                log(("enabled index=%s tier=%s delay=%ss stay=%ss"):format(
                    tostring(CFG.index), tostring(CFG.tier), tostring(CFG.delaySec), tostring(CFG.staySec)))
            end

            local prompts = scanPrompts()
            local inDungeon = prompts.DungeonReturn ~= nil
            if inDungeon then
                if not insideAt then
                    insideAt = now
                    log(("in dungeon detected prompt=%s; wait %ss then press DungeonReturn"):format(
                        promptPath(prompts.DungeonReturn), tostring(CFG.staySec)))
                end
                if now >= nextAt and now - insideAt >= CFG.staySec then
                    firePrompt(prompts.DungeonReturn, "DungeonReturn")
                    nextAt = now + CFG.delaySec
                    insideAt = nil
                end
            else
                insideAt = nil
                if now >= nextAt then
                    if otherAddonBusy() then
                        nextAt = now + 1 -- addon อื่นกำลังทำงาน รอคิว
                    else
                        nextAt = now + CFG.delaySec
                        local ok, err = pcall(attemptEnter, prompts)
                        if not ok then log("attempt error: " .. tostring(err)) end
                    end
                end
            end
        end
        task.wait(0.5)
    end
end)

Addons.dungeon = {
    stop = function()
        alive = false
    end,
    isActive = function()
        return alive and CFG.enabled == true
    end,
    isBusy = function()
        return alive and CFG.enabled == true
    end,
    getEnabled = function() return CFG.enabled end,
    setEnabled = function(v)
        CFG.enabled = v and true or false
        saveConfig()
        syncUI()
    end,
    getIndex = function() return CFG.index end,
    setIndex = function(v)
        CFG.index = math.clamp(math.floor(tonumber(v) or CFG.index), 1, 2)
        saveConfig()
        syncUI()
    end,
    getTier = function() return CFG.tier end,
    setTier = function(v)
        CFG.tier = math.clamp(math.floor(tonumber(v) or CFG.tier), 1, 10)
        saveConfig()
        syncUI()
    end,
    getDelay = function() return CFG.delaySec end,
    setDelay = function(v)
        CFG.delaySec = math.clamp(math.floor(tonumber(v) or CFG.delaySec), 3, 120)
        saveConfig()
        syncUI()
    end,
    getStay = function() return CFG.staySec end,
    setStay = function(v)
        CFG.staySec = math.clamp(math.floor(tonumber(v) or CFG.staySec), 5, 600)
        saveConfig()
        syncUI()
    end,
    -- กดปุ่มออกจาก dungeon ทันที (DungeonReturn / DungeonSealed)
    leave = function()
        local prompts = scanPrompts()
        local p = prompts.DungeonReturn or prompts.DungeonSealed
        if p then
            return firePrompt(p, promptKind(p) or "dungeon prompt")
        end
        log("leave: no DungeonReturn/DungeonSealed prompt found")
        return false, "no prompt"
    end,
    -- สั่งพิมพ์ log วินิจฉัยทันที (ใช้เช็ค remote/UI/prompt)
    diag = function()
        local prompts = scanPrompts()
        local ui = scanUI()
        diagLine(prompts, ui)
    end,
    getStatus = function()
        return ("AutoDungeon: %s index=%s tier=%s delay=%ss stay=%ss"):format(
            CFG.enabled and "on" or "off", tostring(CFG.index), tostring(CFG.tier), tostring(CFG.delaySec), tostring(CFG.staySec))
    end,
}
task.defer(syncUI)

end)()
