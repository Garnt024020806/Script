--[[
  Dex Lite (TH/EN) - UI สไตล์ Dark Dex เขียนเอง ไม่พึ่ง UI library ภายนอก
  - แผง Explorer (ต้นไม้ + ค้นหา) และ Properties ครบตาม API จริงของ Roblox
  - แตะ/คลิกของในเกม -> กรอบสีฟ้า + เปิดต้นไม้ไปที่ชิ้นนั้นให้เอง
  - ปุ่ม: วาร์ปไปหา / Clone / คัดลอก Path / ลบ / ล้างการเลือก / รีเฟรช
  - Export ต้นไม้ 2 แบบ: ชื่ออย่างเดียว / ชื่อ + property (เขียนไฟล์ลงโฟลเดอร์ MiniDex)
  - ค้นหา: ชื่อ | class:Part | isa:BasePart | regex:^Ore | prop:Material=Slate | prop:Transparency>0.5 | attr:Ore=Iron | attr:Ore  (คั่นหลายคำด้วย |)
  - Tools: Compare 2 ชิ้น / Snapshot+Diff / Watch children / Highlight ผลค้นหา / Bookmark (เก็บไฟล์แยก PlaceId)
  - ดูค่า (Watch): กดปุ่ม Watch ที่หัว Properties เลือก property แล้วดูล็อกว่าเปลี่ยนจาก->เป็นอะไรตอนไหน / ปุ่ม Code = ก๊อปเป็น local x = game...
  - มือถือ: จอเตี้ยจะเปลี่ยนเป็นโหมดแท็บ (Explorer / Properties) ปัดสลับได้
  - ปุ่ม DEX ลอยข้างแผง กดเพื่อซ่อน/แสดง
  - Properties โหลดรายชื่อจาก Roblox API dump ครั้งแรกครั้งเดียวแล้วเก็บแคชใน workspace
  - v1.1 (Tools > เกม/ตัวละคร): Remote Spy / รายชื่อ remote / Click TP / Waypoint / แก้ค่าตัวละคร + noclip + fly / ผู้เล่น / แก้ค่าทีละชุด / preview asset / แก้ settings
  หมายเหตุ: ลบ / แก้ค่า / Clone มีผลเฉพาะฝั่ง client (เซิร์ฟเวอร์ไม่รู้)
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local HttpService = game:GetService("HttpService")
local LP = Players.LocalPlayer
local genv = (getgenv and getgenv()) or _G
-- ชิ้นที่ถูกเกมลบตอนเรากำลังเลือกอยู่: dead[inst] = {t = เวลา, path = path เดิม}  (key เป็น weak ไม่กัน GC)
-- instances the game deleted while we had them selected: dead[inst] = {t = time, path = old full name} (weak keys, no leaks)
genv.X2ZU_DEAD = setmetatable({}, {__mode = "k"})

-- โฟลเดอร์ของ place = <base>/<PlaceId>_<ชื่อเกม> เช่น MiniDex/1234_Script_The_Forge (ชื่อดึงจาก MarketplaceService ครั้งเดียวแล้วจำไว้)
-- ชื่อเอาเฉพาะ a-z 0-9 - (ภาษาอื่นกลายเป็น _ กัน executor บางตัวเขียนไฟล์ชื่อแปลกไม่ได้) ถ้าดึงชื่อไม่ได้ใช้ PlaceId อย่างเดียว
-- legacy = true คืนโฟลเดอร์แบบเก่า (PlaceId อย่างเดียว) ไว้อ่านไฟล์เก่าต่อ
-- place folder = <base>/<PlaceId>_<game name>, e.g. MiniDex/1234_Script_The_Forge (name fetched once from MarketplaceService, cached)
-- the name keeps only a-z 0-9 - (other scripts become _ so odd filenames cannot break writefile); falls back to the bare PlaceId
-- legacy = true returns the old PlaceId-only folder so old files can still be read
-- ตั้งค่าที่จำข้ามรอบ: MiniDex/settings.txt (บรรทัดละ key=value) เช่น lang, pick, model, tapui
-- settings kept between runs: MiniDex/settings.txt (one key=value per line), e.g. lang, pick, model, tapui
genv.X2ZU_SET = {}
pcall(function()
	if type(isfile) == "function" and type(readfile) == "function" and isfile("MiniDex/settings.txt") then
		for line in (readfile("MiniDex/settings.txt") .. "\n"):gmatch("(.-)\n") do
			local k, v = line:match("^(%w+)=(.*)$")
			if k then genv.X2ZU_SET[k] = v end
		end
	end
end)
genv.X2ZU_SET_SAVE = function(k, v)
	genv.X2ZU_SET[k] = tostring(v)
	if type(writefile) ~= "function" then return end
	local rows = {}
	for key, val in pairs(genv.X2ZU_SET) do rows[#rows + 1] = key .. "=" .. val end
	table.sort(rows)
	if type(makefolder) == "function" then pcall(makefolder, "MiniDex") end
	pcall(writefile, "MiniDex/settings.txt", table.concat(rows, "\n"))
end

genv.X2ZU_PLACE_NAME = nil
genv.X2ZU_PLACE_DIR = function(base, legacy)
	local id = tostring(game.PlaceId)
	if legacy then return base .. "/" .. id end
	if genv.X2ZU_PLACE_NAME == nil then
		local name = false
		pcall(function()
			local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
			if info and type(info.Name) == "string" then name = info.Name end
		end)
		genv.X2ZU_PLACE_NAME = name
	end
	local n = genv.X2ZU_PLACE_NAME
	if type(n) == "string" then
		n = n:gsub("[^%w%-]+", "_")
		n = n:gsub("^_+", "")
		n = n:gsub("_+$", "")
		n = n:sub(1, 40)
		if n ~= "" then return base .. "/" .. id .. "_" .. n end
	end
	return base .. "/" .. id
end
task.spawn(function() pcall(genv.X2ZU_PLACE_DIR, "x") end) -- โหลดชื่อล่วงหน้า / prefetch the name

-- ถ้ารันซ้ำ เก็บกวาดของรอบก่อน (รวมสคริปต์รุ่นเก่าด้วย) กันซ้อนกัน
if genv.X2ZU_PICKER_CLEANUP then pcall(genv.X2ZU_PICKER_CLEANUP) end
if genv.X2ZU_DEX_CLEANUP then pcall(genv.X2ZU_DEX_CLEANUP) end

---------------- ค่าคงที่ ----------------
local VERSION = "1.6.6"
local MINI_URL = "https://raw.githubusercontent.com/MaximumADHD/Roblox-Client-Tracker/roblox/Mini-API-Dump.json"
local CACHE_DIR = "X2ZU_Dex"
local CACHE_FILE = "X2ZU_Dex/props_v1.json"
local TREE_ROW = 30      -- ความสูงแถวในต้นไม้
local PROP_ROW = 32      -- ความสูงแถว property
local HEADER, ACT, SPLIT, TAB = 38, 46, 14, 32

---------------- ภาษา / Language ----------------
local LANG = genv.X2ZU_LANG or (genv.X2ZU_SET.lang == "EN" and "EN") or "TH" -- "TH" หรือ "EN" (จำค่าล่าสุดไว้ / remembers the last choice)

local TXT = {
	TH = {
		pick = "แตะเลือก", model = "ทั้งก้อน",
		tabExp = "Explorer", tabProps = "Properties",
		expTitle = "EXPLORER", search = "ค้นหา  (ชื่อ | class:Part | prop:Material=Slate)",
		nosel = "ยังไม่ได้เลือกอะไร", propsEmpty = "แตะของในเกม หรือเลือกใน Explorer\nเพื่อดู Properties",
		tp = "วาร์ป", clone = "โคลน", path = "Path", del = "ลบ", clear = "ล้าง", refresh = "รีเฟรช",
		confirmDel = "ลบ \"%s\" ออกจากเกม?\n(ลบเฉพาะฝั่งเรา เซิร์ฟเวอร์ไม่รู้)",
		yes = "ลบเลย", no = "ยกเลิก", pickValue = "เลือกค่า",
		needSel = "ยังไม่ได้เลือกอะไร", noChar = "ไม่เจอตัวละคร", noClip = "ไม่รองรับ setclipboard",
		copied = "คัดลอก Path แล้ว", cloned = "Clone แล้ว", cloneFail = "Clone ไม่ได้",
		deleted = "ลบแล้ว", tpDone = "วาร์ปแล้ว", noPV = "ชิ้นนี้ไม่มีตำแหน่งให้วาร์ป",
		terrain = "เลือก Terrain ไม่ได้", editFail = "แก้ค่าไม่ได้ / รูปแบบผิด",
		searching = "กำลังค้นหา...", noResult = "ไม่พบรายการ",
		apiLoading = "API: กำลังโหลด", apiReady = "API: พร้อม", apiLimited = "API: แบบย่อ",
		loadedFresh = "โหลด API สำเร็จ (เก็บแคชแล้ว)",
		export = "ส่งออก", expNames = "ต้นไม้ (ชื่อ)", expProps = "ต้นไม้ + Properties",
		expDone = "คัดลอกต้นไม้แล้ว", expCopy = "คัดลอก", expClose = "ปิด",
		expSaved = "บันทึกไฟล์แล้ว: %s", expNoFs = "เขียนไฟล์ไม่ได้ ใช้คลิปบอร์ดแทน",
		expLua = "สคริปต์ Lua", expAllFlat = "ทุกอย่าง (รวมเป็นไฟล์ตรงๆ 3 ไฟล์)", expAll = "ทุกอย่าง (โฟลเดอร์ตามต้นไม้ในเกม)", expAllDone = "ส่งออกแล้ว %d/%d ไฟล์ ใน %d โฟลเดอร์ (แยกตาม service)", expFoldersDone = "สร้างโฟลเดอร์แล้ว %d อัน", expTruncated = "(บาง service เกินลิมิต ตัดไปบางส่วน)", expBusy = "กำลังส่งออก %d (แตะเพื่อยกเลิก)", expFail = "ส่งออกไม่ได้",
		expAllProps = "ทุกอย่าง (Folder + Properties)",
		expAllPropsDone = "ส่งออกแล้ว %d โฟลเดอร์ และ %d ไฟล์ Properties",
		expFoldersNoFs = "executor นี้ต้องรองรับ makefolder และ writefile เพื่อส่งออก Folder + Properties",
		expFilesNoFs = "executor นี้ไม่รองรับ writefile",
		expPropertiesNoFs = "(สร้างได้เฉพาะโฟลเดอร์ ไม่มี writefile)",
		expFsFail = "ส่งออกหยุดที่ %s: %s",
		expLimited = "(ข้อมูล Properties บางส่วนไม่ครบ)",
		expRound = "บันทึกรอบนี้: %s",
		undo = "คืน", undone = "กู้คืนแล้ว", nothingUndo = "ไม่มีอะไรให้กู้",
		selectedN = "%d ชิ้น", confirmDelN = "ลบ %d ชิ้นที่เลือก?",
		attrs = "แอตทริบิวต์", addAttr = "เพิ่ม Attr", attrName = "ชื่อ", attrValue = "ค่า", save = "บันทึก",
		anchor = "Anchor", trp = "โปร่ง", freeze = "Freeze", focus = "โฟกัส", focused = "โฟกัสกล้องแล้ว", tween = "บินไป",
		watch = "ดูค่า", codeCopy = "Code", watchTitle = "ดูค่าที่เปลี่ยน (เลือก property ที่จะจับตา)", watchLog = "📋 ดูล็อก (%d)",
		watchStop = "✖ เลิกดูทั้งหมด", watchOn = "กำลังดู %s", watchOff = "เลิกดู %s", watchEmpty = "ยังไม่มีค่าที่เปลี่ยน", watchCopy = "ก๊อปล็อก", watchSave = "บันทึก .txt",
		gone = "🗑 ถูกลบแล้ว", goneToast = "เกมลบชิ้นที่เลือกแล้ว (ยังดูค่าล่าสุดต่อได้)", goneLog = "ลบ: %s [%s]",
		tools = "Tools", toolsTitle = "เครื่องมือ (เลือกอย่างที่ต้องการ)", tCompare = "⚖ เทียบ 2 ชิ้น (เลือก 2 ชิ้นก่อน)", tSnap = "📸 ถ่าย Snapshot ชิ้นที่เลือก",
		tDiff = "🔍 เทียบกับ Snapshot (%s)", tDiffNone = "ยังไม่ได้ถ่าย", tKids = "👀 Watch children ของชิ้นที่เลือก", tHl = "💡 Highlight ผลค้นหา (%d)",
		tBmAdd = "★ Bookmark ชิ้นที่เลือก", tBmOpen = "📂 เปิด Bookmark (%d)", tBmClear = "🗑 ล้าง Bookmark ทั้งหมด",
		tScript = "📜 ดู Source + ค่าใน script ที่เลือก", tScriptAll = "📜 ดึง Source ทุก script ในเกม (ลงไฟล์)",
		scriptNeed = "เลือก Script / LocalScript / ModuleScript ก่อน", scriptWorking = "กำลังดึงโค้ด...", scriptTitle = "Script: %s",
		scriptNoApi = "executor นี้ไม่มี decompile / getscriptbytecode อ่านโค้ดไม่ได้",
		tGrep = "🔎 ค้นหาคำใน source ทุก script (ใช้คำจากช่องค้นหา)", tRefs = "📡 script ไหนเรียก remote ตัวไหน", tSSnap = "📸 Snapshot source ทุก script (ลงไฟล์)",
		tSDiff = "🔍 เทียบ source กับ snapshot ล่าสุด", tAssets = "🎨 รวบรวม asset ID ทั้งเกม",
		grepNeed = "พิมพ์คำในช่องค้นหาด้านบนก่อน", grepTitle = "ผลค้นหาใน script", refTitle = "script ↔ remote", sdiffTitle = "script ที่เปลี่ยน",
		snapSaved = "เก็บ snapshot %d script แล้ว: %s", diffNoSnap = "ยังไม่มี snapshot ให้กด Snapshot ก่อน", assetTitle = "Asset ID ในเกม",
		tAttr = "🏷 Attribute + Tag ทั้งเกม", tConn = "🔌 Connections ของ event/remote ที่เลือก", tGc = "🧠 ค้นค่าใน memory (getgc ใช้คำจากช่องค้นหา)",
		tHidden = "👁 Hidden property ของชิ้นที่เลือก", tReq = "🧩 require map (module ใครใช้)", tExpUI = "📤 Export เฉพาะ UI (PlayerGui+StarterGui)",
		tExpHtml = "🌐 Export HTML ค้นหาได้ (ทั้งเกม)", tPresetSave = "💾 เซฟคำค้นหานี้เป็น preset", tPresetOpen = "📂 เปิด preset คำค้นหา",
		tAuto = "🔔 เช็คอัปเดต script ตอนเข้าเกม (เปิด/ปิด)",
		attrTitle = "Attribute + Tag", connTitle = "Connections", gcTitle = "ผลค้นใน memory", hiddenTitle = "Hidden property", reqTitle = "require map",
		noGetconn = "executor นี้ไม่มี getconnections", noGetgc = "executor นี้ไม่มี getgc", needOne = "เลือกชิ้นหนึ่งก่อน", noSignals = "ชนิดนี้ยังไม่มี event ที่ดูได้",
		uiDone = "Export UI แล้ว %d ไฟล์", presetSaved = "เซฟ preset แล้ว", presetHave = "มี preset นี้อยู่แล้ว", presetNone = "ยังไม่มี preset", presetTitle = "Preset คำค้นหา",
		autoOn = "เปิดเช็คอัปเดตตอนเข้าเกมแล้ว (ต้องมี snapshot)", autoOff = "ปิดเช็คอัปเดตตอนเข้าเกมแล้ว",
		autoResult = "อัปเดต script: เปลี่ยน %d / ใหม่ %d / หาย %d (ดูละเอียดที่ Tools > เทียบ source)",
		tInspEnv = "🔬 Inspect ค่าใน script ที่เลือก (env / module)", tInspConn = "🔬 Inspect function ที่ผูกกับ event ที่เลือก", tInspMeta = "🧬 Inspect metatable ของชิ้นที่เลือก",
		tSpawn = "🛰 Spawn log (เกมสร้าง/ลบอะไร) เปิด/ปิด", tStats = "📊 สถิติเกม (instance ต่อ class + memory)", tHooks = "🪝 Hook ที่เปิดอยู่ (%d) / ปิดทั้งหมด", tTimeline = "📈 Timeline ของ Watch",
		back = "ย้อน", hookBtn = "Hook log", hookOffBtn = "ปิด hook ทั้งหมด", hookAsk = "ปิด hook %d ตัว?\n%s", hookNone = "ยังไม่มี hook", hookHave = "function นี้ hook อยู่แล้ว",
		hookOn = "hook แล้ว: %s (ดูผลใน Watch log)", hookOff = "ปิด hook %d ตัวแล้ว", hookFail = "hook ไม่ได้ (executor ไม่รองรับ หรือ function นี้ถูกป้องกัน)", noHook = "executor นี้ไม่มี hookfunction",
		inspSel = "เลือกใน Explorer แล้ว", inspEmpty = "(ว่าง)", modNotLoaded = "ModuleScript นี้ยังไม่ถูกโหลด จะไม่ require ให้", noGetsenv = "executor นี้ไม่มี getsenv", noEnv = "อ่าน env ไม่ได้ (script ไม่ได้รันอยู่?)",
		noMeta = "อ่าน metatable ไม่ได้", spawnOn = "เปิด Spawn log แล้ว (ดูที่ Watch log, ใช้คำในช่องค้นหากรองได้)", spawnOff = "ปิด Spawn log แล้ว", statsTitle = "สถิติเกม",
		tlNone = "ยังไม่มี Watch ให้ดู", tlTitle = "Timeline ของ Watch",
		catScript = "📜 Script", catRemote = "📡 Remote / Event / Hook", catMemory = "🧠 ค่าใน memory / ของที่ซ่อน", catWatch = "👁 Watch / Log", catCompare = "⚖ เทียบ / Snapshot", catExport = "📤 Export", catGeneral = "⚙ ทั่วไป",
		menuSearch = "🔎 ค้นเมนู (ใช้คำจากช่องค้นหา)", menuNone = "ไม่เจอเมนูที่ตรงกับคำนี้",
		tNil = "🕳 Nil instances (ของที่ซ่อนนอก DataModel)", tCb = "📞 Callback ของ Remote/BindableFunction ที่เลือก", tScanNew = "🎯 Scan ใหม่ (ค่าจากช่องค้นหา)", tScanNext = "🎯 Scan ต่อ (เปลี่ยน/เพิ่ม/ลด/เท่ากับ)", tScanShow = "🎯 ดูผล Scan (%d)",
		tHookCalls = "🪝 call ที่ hook ไว้ (เจาะดูได้)", tErrLog = "🐞 Error log ของ MiNiDex (%d)", tHistBack = "⏪ ย้อนกลับ (ชิ้นที่เลือกก่อนหน้า)", tHistFwd = "⏩ ไปข้างหน้า", tHistList = "🕘 ประวัติการเลือก",
		tCopyFmt = "📋 Copy path หลายรูปแบบ", tFilter = "🧰 Filter ด่วน (Scripts/Remotes/UI...)", tFreeze = "🧊 Freeze property ที่ Watch อยู่",
		noNil = "executor นี้ไม่มี getnilinstances", nilNone = "ไม่มี nil instance", nilTitle = "Nil instances (%d)", noCb = "executor นี้ไม่มี getcallbackvalue", cbNone = "ไม่มี callback (เลือก RemoteFunction/BindableFunction ที่ตั้ง callback ไว้)",
		scanDone = "Scan: เหลือ %d ตำแหน่ง", scanNeedFirst = "ยังไม่ได้ Scan ใหม่", scanNone = "ไม่มีผล Scan", scanTitle = "ผล Scan (%d)", scanPick = "Scan ต่อด้วย...",
		scanEq = "ค่าเท่ากับในช่องค้นหา", scanChanged = "ค่าเปลี่ยนไปแล้ว", scanSame = "ค่ายังเหมือนเดิม", scanInc = "ค่าเพิ่มขึ้น", scanDec = "ค่าลดลง",
		hookCallsTitle = "call ที่ hook ไว้", errNone = "ยังไม่มี error จาก MiNiDex", errTitle = "Error log (%d)", histEnd = "ไม่มีให้ไปต่อ", histTitle = "ประวัติการเลือก", fmtTitle = "Copy path แบบ...",
		filterTitle = "Filter ด่วน", filterClear = "ล้าง filter", freezeNone = "ยังไม่มีอะไร Watch อยู่ (กด Watch ที่ property ก่อน)", freezeTitle = "Freeze ตัวไหน", freezeOn = "Freeze แล้ว (เกมเปลี่ยนจะถูกตั้งกลับ)", freezeOff = "เลิก Freeze แล้ว",
		tFuncSearch = "🔍 หา function จากค่าที่มันใช้ (ใช้คำในช่องค้นหา)", tScriptFuncs = "🧩 ทุก function ของ script ที่เลือก", tThreads = "🧵 Thread ที่ script รันค้างอยู่ (getreg)", tGlobals = "🌐 _G / shared", tMods = "📚 ModuleScript ที่โหลดแล้ว (เจาะดูค่า)", tGConn = "⏱ Function ที่รันทุกเฟรม/ทุกอินพุต (Heartbeat ฯลฯ)",
		noConsts = "executor นี้ไม่มี getconstants", funcNone = "ไม่เจอ function ที่ตรง", funcTitle = "function ที่ใช้ \"%s\" (%d)", sfTitle = "function ของ %s (%d)", noReg = "executor นี้ไม่มี getreg", thrTitle = "Thread ที่รันค้างอยู่",
		gconnTitle = "Function ที่ผูกกับ event หลัก (%d)", noMods = "executor นี้ไม่มี getloadedmodules หรือไม่มี module ที่โหลดแล้ว", modsTitle = "ModuleScript ที่โหลดแล้ว (%d)",
		diffBtn = "Diff", snapTaken = "ถ่ายสถานะ table แล้ว กด Diff อีกครั้งเพื่อเทียบ", noDiffChange = "ไม่มีอะไรเปลี่ยน", batchDone = "ใส่ค่าให้ %d ชิ้น", expEst = "ประมาณ %d instance", expCancelled = "ยกเลิกแล้ว (สร้างไปแล้ว %d รายการ)", scriptBusy = "กำลังดึง script %d/%d", scriptDone = "ดึงเสร็จ: สำเร็จ %d / ล้มเหลว %d (ดู scripts/_report.txt)",
		needTwo = "เลือก 2 ชิ้นก่อน (กดค้าง หรือ Ctrl+คลิก)", cmpTitle = "เทียบ 2 ชิ้น", diffTitle = "ต่างจาก Snapshot", snapDone = "ถ่าย Snapshot แล้ว %d ชิ้น",
		snapBusy = "กำลังถ่าย Snapshot...", noSnap = "ยังไม่มี Snapshot (ถ่ายก่อน)", kidsOn = "เริ่มดู children ของ %s", kidsOff = "เลิกดู children ของ %s",
		hlOn = "Highlight %d ชิ้น", hlOff = "เลิก Highlight แล้ว", noResults = "ยังไม่มีผลค้นหา (ค้นหาใน Explorer ก่อน)", bmAdded = "เพิ่ม Bookmark แล้ว",
		bmExists = "มี Bookmark นี้อยู่แล้ว", bmMissing = "หาชิ้นนี้ไม่เจอ (เกมอาจสร้างใหม่หรือลบไปแล้ว)", bmCleared = "ล้าง Bookmark แล้ว", close = "ปิด", tapUi = "UI", noUi = "ไม่เจอ UI ตรงนี้", tweening = "กำลังบินไปหา...", tweenDone = "ถึงแล้ว",
		propsSearch = "ค้นหา property", multiHint = "กดค้างเพื่อเลือกหลายชิ้น",
		spyOn = "เปิด Spy แล้ว (ดัก FireServer/InvokeServer ดูที่ Watch log)", spyNone = "เกมนี้ไม่มี remote ให้ spy",
		remoteTitle = "Remote ทั้งหมด (%d)",
		clickTpOn = "เปิด Click TP แล้ว (แตะจอ = วาร์ปไปตรงนั้น)", clickTpOff = "ปิด Click TP แล้ว",
		wpTitle = "Waypoint", wpAdd = "📍 เซฟตำแหน่งตรงนี้", wpClear = "🗑 ล้าง Waypoint ทั้งหมด", wpAdded = "เซฟ Waypoint แล้ว", wpCleared = "ล้าง Waypoint แล้ว",
		charTitle = "ตัวละคร", noclip = "🧱 Noclip (ทะลุ)", noclipOn = "เปิด Noclip แล้ว", noclipOff = "ปิด Noclip แล้ว",
		fly = "🕊 บิน", flyOn = "เปิดบินแล้ว (Space/E = ขึ้น)", flyOff = "ปิดบินแล้ว",
		playersTitle = "ผู้เล่น", noPlayers = "ไม่มีผู้เล่นอื่น",
		batchTitle = "แก้ %d ชิ้น: %s", batchNeedProp = "ช่องค้นหาต้องเป็น prop:ชื่อ=ค่า ก่อน",
		configTitle = "Settings (แก้ไฟล์เอง)", configSaved = "เซฟ settings แล้ว (มีผลเมื่อรันใหม่)", configReset = "ล้าง settings แล้ว", reset = "ล้าง",
		assetPrevTitle = "Preview asset", assetNone = "ไม่มี asset ให้ preview",
		catGame = "🎮 เกม / ตัวละคร",
		tSpeed = "⚡ ความเร็ว Export", speedTitle = "ความเร็ว Export",
		speedFast = "เร็ว (งานต่อเฟรมเยอะ FPS ตกบ้าง)", speedMed = "ปานกลาง (สมดุล)", speedSlow = "ช้า (FPS ลื่นสุด)",
		speedTurbo = "เทอร์โบ (เร็วสุด FPS ตกมาก จออาจกระตุก)",
		speedSet = "ความเร็ว Export: %s",
	},
	EN = {
		pick = "Tap pick", model = "Model",
		tabExp = "Explorer", tabProps = "Properties",
		expTitle = "EXPLORER", search = "Search  (name | class:Part | prop:Material=Slate)",
		nosel = "Nothing selected", propsEmpty = "Tap something in the game or pick one\nin Explorer to see its Properties",
		tp = "TP", clone = "Clone", path = "Path", del = "Delete", clear = "Clear", refresh = "Refresh",
		confirmDel = "Delete \"%s\" from the game?\n(Client-side only, the server won't know)",
		yes = "Delete", no = "Cancel", pickValue = "Choose value",
		needSel = "Nothing selected", noChar = "Character not found", noClip = "setclipboard not supported",
		copied = "Path copied", cloned = "Cloned", cloneFail = "Can't clone this",
		deleted = "Deleted", tpDone = "Teleported", noPV = "This item has no position to teleport to",
		terrain = "Can't select Terrain", editFail = "Can't set value / bad format",
		searching = "Searching...", noResult = "No results",
		apiLoading = "API: loading", apiReady = "API: ready", apiLimited = "API: basic",
		loadedFresh = "API loaded (cached)",
		export = "Export", expNames = "Tree (names)", expProps = "Tree + properties",
		expDone = "Tree copied", expCopy = "Copy", expClose = "Close",
		expSaved = "Saved file: %s", expNoFs = "Can't write file, used clipboard",
		expLua = "Lua script", expAllFlat = "Everything (3 plain files)", expAll = "Everything (folders mirroring the game)", expAllDone = "Exported %d/%d files in %d folders (one per service)", expFoldersDone = "Created %d folders", expTruncated = "(some services hit the limit, truncated)", expBusy = "Exporting %d (tap to cancel)", expFail = "Export failed",
		expAllProps = "Everything (folders + properties)",
		expAllPropsDone = "Exported %d folders and %d property files",
		expFoldersNoFs = "This executor needs makefolder and writefile to export folders + properties",
		expFilesNoFs = "This executor does not support writefile",
		expPropertiesNoFs = "(folders only; writefile unavailable)",
		expFsFail = "Export stopped at %s: %s",
		expLimited = "(some property data is incomplete)",
		expRound = "Saved this export to: %s",
		undo = "Undo", undone = "Restored", nothingUndo = "Nothing to undo",
		selectedN = "%d items", confirmDelN = "Delete %d selected items?",
		attrs = "Attributes", addAttr = "Add Attr", attrName = "Name", attrValue = "Value", save = "Save",
		anchor = "Anchor", trp = "Transp", freeze = "Freeze", focus = "Focus", focused = "Camera focused", tween = "Tween",
		watch = "Watch", codeCopy = "Code", watchTitle = "Watch changes (pick a property to track)", watchLog = "📋 View log (%d)",
		watchStop = "✖ Stop all watches", watchOn = "Watching %s", watchOff = "Stopped %s", watchEmpty = "No changes yet", watchCopy = "Copy log", watchSave = "Save .txt",
		gone = "🗑 Deleted", goneToast = "The game deleted the selected item (last values still readable)", goneLog = "Deleted: %s [%s]",
		tools = "Tools", toolsTitle = "Tools (pick one)", tCompare = "⚖ Compare 2 items (select 2 first)", tSnap = "📸 Snapshot the selected item",
		tDiff = "🔍 Diff against Snapshot (%s)", tDiffNone = "none yet", tKids = "👀 Watch children of the selected item", tHl = "💡 Highlight search results (%d)",
		tBmAdd = "★ Bookmark the selected item", tBmOpen = "📂 Open bookmarks (%d)", tBmClear = "🗑 Clear all bookmarks",
		tScript = "📜 View source + live values of selected script", tScriptAll = "📜 Dump source of every script in the game (to files)",
		scriptNeed = "Select a Script / LocalScript / ModuleScript first", scriptWorking = "Fetching code...", scriptTitle = "Script: %s",
		scriptNoApi = "This executor has no decompile / getscriptbytecode, cannot read code",
		tGrep = "🔎 Search text in every script source (uses the search box)", tRefs = "📡 Which script uses which remote", tSSnap = "📸 Snapshot every script source (to file)",
		tSDiff = "🔍 Diff sources against the last snapshot", tAssets = "🎨 Collect every asset ID in the game",
		grepNeed = "Type something in the search box above first", grepTitle = "Script search results", refTitle = "Scripts <-> remotes", sdiffTitle = "Changed scripts",
		snapSaved = "Snapshot of %d scripts saved: %s", diffNoSnap = "No snapshot yet, take one first", assetTitle = "Asset IDs in the game",
		tAttr = "🏷 All Attributes + Tags in the game", tConn = "🔌 Connections of the selected event/remote", tGc = "🧠 Search memory values (getgc, uses the search box)",
		tHidden = "👁 Hidden properties of the selected item", tReq = "🧩 require map (who uses which module)", tExpUI = "📤 Export UI only (PlayerGui+StarterGui)",
		tExpHtml = "🌐 Export searchable HTML (whole game)", tPresetSave = "💾 Save this search as a preset", tPresetOpen = "📂 Open search presets",
		tAuto = "🔔 Check script updates on join (toggle)",
		attrTitle = "Attributes + Tags", connTitle = "Connections", gcTitle = "Memory search results", hiddenTitle = "Hidden properties", reqTitle = "require map",
		noGetconn = "This executor has no getconnections", noGetgc = "This executor has no getgc", needOne = "Select an item first", noSignals = "No viewable events for this class yet",
		uiDone = "UI export done, %d files", presetSaved = "Preset saved", presetHave = "Preset already exists", presetNone = "No presets yet", presetTitle = "Search presets",
		autoOn = "Update check on join is ON (needs a snapshot)", autoOff = "Update check on join is OFF",
		autoResult = "Script updates: %d changed / %d new / %d gone (details: Tools > Diff sources)",
		tInspEnv = "🔬 Inspect live values of the selected script (env / module)", tInspConn = "🔬 Inspect functions connected to the selected event", tInspMeta = "🧬 Inspect metatable of the selected item",
		tSpawn = "🛰 Spawn log (what the game creates/removes) toggle", tStats = "📊 Game stats (instances per class + memory)", tHooks = "🪝 Active hooks (%d) / remove all", tTimeline = "📈 Watch timeline",
		back = "Back", hookBtn = "Hook log", hookOffBtn = "Remove all hooks", hookAsk = "Remove %d hooks?\n%s", hookNone = "No hooks yet", hookHave = "This function is already hooked",
		hookOn = "Hooked: %s (see Watch log)", hookOff = "Removed %d hooks", hookFail = "Cannot hook (executor unsupported or the function is protected)", noHook = "This executor has no hookfunction",
		inspSel = "Selected in Explorer", inspEmpty = "(empty)", modNotLoaded = "This ModuleScript is not loaded, will not require it", noGetsenv = "This executor has no getsenv", noEnv = "Cannot read env (script not running?)",
		noMeta = "Cannot read the metatable", spawnOn = "Spawn log ON (see the Watch log; the search box text filters it)", spawnOff = "Spawn log OFF", statsTitle = "Game stats",
		tlNone = "No watches to show", tlTitle = "Watch timeline",
		catScript = "📜 Script", catRemote = "📡 Remote / Event / Hook", catMemory = "🧠 Memory values / hidden stuff", catWatch = "👁 Watch / Log", catCompare = "⚖ Compare / Snapshot", catExport = "📤 Export", catGeneral = "⚙ General",
		menuSearch = "🔎 Search menu (uses the search box text)", menuNone = "No menu item matches that text",
		tNil = "🕳 Nil instances (hidden outside the DataModel)", tCb = "📞 Callback of the selected Remote/BindableFunction", tScanNew = "🎯 New scan (value from the search box)", tScanNext = "🎯 Next scan (changed/up/down/equals)", tScanShow = "🎯 Scan results (%d)",
		tHookCalls = "🪝 Hooked calls (drill-down)", tErrLog = "🐞 MiNiDex error log (%d)", tHistBack = "⏪ Back (previous selection)", tHistFwd = "⏩ Forward", tHistList = "🕘 Selection history",
		tCopyFmt = "📋 Copy path in other formats", tFilter = "🧰 Quick filter (Scripts/Remotes/UI...)", tFreeze = "🧊 Freeze a watched property",
		noNil = "This executor has no getnilinstances", nilNone = "No nil instances", nilTitle = "Nil instances (%d)", noCb = "This executor has no getcallbackvalue", cbNone = "No callback (select a RemoteFunction/BindableFunction that has one)",
		scanDone = "Scan: %d locations left", scanNeedFirst = "Run a new scan first", scanNone = "No scan results", scanTitle = "Scan results (%d)", scanPick = "Next scan with...",
		scanEq = "Value equals the search box", scanChanged = "Value changed", scanSame = "Value unchanged", scanInc = "Value went up", scanDec = "Value went down",
		hookCallsTitle = "Hooked calls", errNone = "No MiNiDex errors yet", errTitle = "Error log (%d)", histEnd = "Nothing further", histTitle = "Selection history", fmtTitle = "Copy path as...",
		filterTitle = "Quick filter", filterClear = "Clear filter", freezeNone = "Nothing is being watched (Watch a property first)", freezeTitle = "Freeze which one", freezeOn = "Frozen (game changes will be reverted)", freezeOff = "Unfrozen",
		tFuncSearch = "🔍 Find functions by the values they use (search box text)", tScriptFuncs = "🧩 Every function of the selected script", tThreads = "🧵 Threads scripts have parked (getreg)", tGlobals = "🌐 _G / shared", tMods = "📚 Loaded ModuleScripts (drill-down)", tGConn = "⏱ Per-frame / per-input functions (Heartbeat etc.)",
		noConsts = "This executor has no getconstants", funcNone = "No matching function found", funcTitle = "functions using \"%s\" (%d)", sfTitle = "functions of %s (%d)", noReg = "This executor has no getreg", thrTitle = "Parked threads",
		gconnTitle = "Functions connected to main events (%d)", noMods = "No getloadedmodules in this executor, or no loaded modules", modsTitle = "Loaded ModuleScripts (%d)",
		diffBtn = "Diff", snapTaken = "Table snapshot taken, press Diff again to compare", noDiffChange = "Nothing changed", batchDone = "Applied to %d items", expEst = "About %d instances", expCancelled = "Cancelled (%d created)", scriptBusy = "Dumping script %d/%d", scriptDone = "Done: %d ok / %d failed (see scripts/_report.txt)",
		needTwo = "Select 2 items first (long-press or Ctrl+click)", cmpTitle = "Compare 2 items", diffTitle = "Changes since Snapshot", snapDone = "Snapshot taken: %d items",
		snapBusy = "Taking snapshot...", noSnap = "No snapshot yet (take one first)", kidsOn = "Watching children of %s", kidsOff = "Stopped watching children of %s",
		hlOn = "Highlighting %d items", hlOff = "Highlight off", noResults = "No search results yet (search in Explorer first)", bmAdded = "Bookmark added",
		bmExists = "Already bookmarked", bmMissing = "Could not find it (the game may have recreated or removed it)", bmCleared = "Bookmarks cleared", close = "Close", tapUi = "UI", noUi = "No UI there", tweening = "Flying to it...", tweenDone = "Arrived",
		propsSearch = "Search property", multiHint = "Long-press to select many",
		spyOn = "Spy ON (logging FireServer/InvokeServer to Watch log)", spyNone = "This game has no remotes to spy on",
		remoteTitle = "All remotes (%d)",
		clickTpOn = "Click TP ON (tap the world to warp there)", clickTpOff = "Click TP OFF",
		wpTitle = "Waypoints", wpAdd = "📍 Save this spot", wpClear = "🗑 Clear all waypoints", wpAdded = "Waypoint saved", wpCleared = "Waypoints cleared",
		charTitle = "Character", noclip = "🧱 Noclip", noclipOn = "Noclip ON", noclipOff = "Noclip OFF",
		fly = "🕊 Fly", flyOn = "Fly ON (Space/E = up)", flyOff = "Fly OFF",
		playersTitle = "Players", noPlayers = "No other players",
		batchTitle = "Edit %d items: %s", batchNeedProp = "Type prop:Name=Value in search first",
		configTitle = "Settings (edit the raw file)", configSaved = "Settings saved (next run)", configReset = "Settings cleared", reset = "Reset",
		assetPrevTitle = "Preview asset", assetNone = "No assets to preview",
		catGame = "🎮 Game / Player",
		tSpeed = "⚡ Export speed", speedTitle = "Export speed",
		speedFast = "Fast (more work per frame)", speedMed = "Medium (balanced)", speedSlow = "Slow (smoothest FPS)",
		speedTurbo = "Turbo (fastest, heavy FPS drop, may stutter)",
		speedSet = "Export speed: %s",
	},
}
local function T(k) return TXT[LANG][k] or k end

---------------- สี / ฟอนต์ ----------------
local C = {
	bg = Color3.fromRGB(37, 37, 40),
	panel = Color3.fromRGB(48, 48, 53),
	header = Color3.fromRGB(29, 29, 32),
	hover = Color3.fromRGB(66, 66, 73),
	border = Color3.fromRGB(70, 70, 78),
	text = Color3.fromRGB(228, 228, 232),
	sub = Color3.fromRGB(150, 150, 162),
	accent = Color3.fromRGB(34, 167, 240),   -- สีฟ้าแบบ Dex
	danger = Color3.fromRGB(150, 52, 58),
	tpBtn = Color3.fromRGB(34, 96, 146),
}
local FONT, FONT_B = Enum.Font.GothamMedium, Enum.Font.GothamBold

---------------- ตัวช่วย UI ----------------
local function mk(class, props, parent)
	local o = Instance.new(class)
	for k, v in pairs(props) do o[k] = v end
	o.Parent = parent
	return o
end
local function corner(o, r)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, r)
	c.Parent = o
	return c
end
local function stroke(o, col, th, tr)
	local s = Instance.new("UIStroke")
	s.Color = col
	s.Thickness = th or 1
	s.Transparency = tr or 0
	s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
	s.Parent = o
	return s
end
local function pad(o, l, r)
	local p = Instance.new("UIPadding")
	p.PaddingLeft = UDim.new(0, l)
	p.PaddingRight = UDim.new(0, r or l)
	p.Parent = o
	return p
end
local function tween(o, t, props, style, dir)
	local tw = TweenService:Create(o, TweenInfo.new(t, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out), props)
	tw:Play()
	return tw
end
-- ใส่ GUI ไว้ที่ gethui (ซ่อนจากเกม) ไม่ได้ก็ CoreGui ไม่ได้ก็ PlayerGui
local function safeParent(inst)
	pcall(function() inst.Parent = (gethui and gethui()) or CoreGui end)
	if not inst.Parent then inst.Parent = LP:WaitForChild("PlayerGui") end
end

---------------- ข้อความที่สลับภาษาได้ ----------------
local langBinds = {}
local function bind(inst, prop, key)
	inst[prop] = T(key)
	langBinds[#langBinds + 1] = {inst, prop, key}
end

---------------- สถานะหลัก ----------------
local selected = nil           -- ชิ้นหลักที่เลือกอยู่ (ตัวสุดท้ายที่แตะ)
local selSet, selOrder = {}, {} -- ชิ้นที่เลือกทั้งหมด (เลือกหลายชิ้นได้)
local function selHas(inst) return selSet[inst] == true end
local function selAdd(inst)
	if not selSet[inst] then selSet[inst] = true selOrder[#selOrder + 1] = inst end
end
local function selRemove(inst)
	if selSet[inst] then
		selSet[inst] = nil
		for i = #selOrder, 1, -1 do
			if selOrder[i] == inst then table.remove(selOrder, i) break end
		end
	end
end
local function selClear() selSet, selOrder = {}, {} end
local pickEnabled = genv.X2ZU_SET.pick ~= "0"       -- โหมดแตะเลือกในเกม
local wholeModel = genv.X2ZU_SET.model == "1"       -- เลือกทั้ง Model
local expanded = {}            -- instance ที่กางอยู่ในต้นไม้
local sortCache = setmetatable({}, {__mode = "k"}) -- cache ลูกที่เรียงแล้ว
local flat, flatIndex = {}, {} -- รายการแถวของต้นไม้ (แบนแล้ว)
local searchResults = nil      -- nil = ไม่ได้ค้นหาอยู่
local dirty = false            -- เกมมีของเพิ่ม/ลด ต้องสร้างต้นไม้ใหม่
local conns = {}               -- เก็บ event ไว้ตัดตอน cleanup
local ancestryConn
local API = nil                -- ข้อมูล property ของแต่ละ class
local apiKey = "apiLoading"
local dockShown = true
local mode, tab, ratio = "split", "explorer", 0.5
local collapsedCat = {
	Permissions = true, ["Derived Data"] = true, ["Surface Inputs"] = true, Surface = true,
	Localization = true, Attributes = true, Performance = true, Camera = true,
}
collapsedCat[T("attrs")] = true -- หมวด Attribute ใช้ label แปลภาษา พับ default ต้องตรงทั้งสองภาษา / the Attributes label is localized, so default-collapse must match both languages

---------------- GUI หลัก ----------------
local gui = Instance.new("ScreenGui")
gui.Name = "X2ZU_Dex"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 50
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
safeParent(gui)

-- กรอบสีฟ้าครอบชิ้นที่เลือก
local box = Instance.new("SelectionBox")
box.Name = "X2ZU_SelectBox"
box.Color3 = C.accent
box.SurfaceColor3 = C.accent
box.LineThickness = 0.06
box.SurfaceTransparency = 0.85
box.Parent = gui

local function dockWidth()
	local cam = workspace.CurrentCamera
	local vpx = cam and cam.ViewportSize.X or 800
	return math.clamp(math.floor(vpx * 0.46), 300, 440)
end
local dockW = dockWidth()

-- forward declare (ฟังก์ชันที่เรียกข้ามกัน)
local treeList, propList
local setSelected, rebuildFlat, buildPropItems, updateHeader, refreshRowValue
local toast, openPicker, openConfirm, layout, setTab, setDock, copyPath, toggleSelect, copyText, parseAttr

---------------- Dock (แผงขวาแบบ Dex) ----------------
local dock = mk("Frame", {
	Name = "Dock", AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(1, 0, 0, 0),
	Size = UDim2.new(0, dockW, 1, 0), BackgroundColor3 = C.bg, BorderSizePixel = 0,
	Active = true, ClipsDescendants = true,   -- Active = กินอินพุต เวลาแตะแผงจะไม่ไปเลือกของในเกม
}, gui)
mk("Frame", {Size = UDim2.new(0, 1, 1, 0), BackgroundColor3 = C.border, BorderSizePixel = 0}, dock)

-- ปุ่มลอย DEX (ซ่อน/แสดงแผง)
local toggleBtn = mk("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -(dockW + 10), 0.5, 0),
	Size = UDim2.fromOffset(46, 46), BackgroundColor3 = C.header, AutoButtonColor = false,
	Text = "DEX", Font = FONT_B, TextSize = 13, TextColor3 = C.accent, BorderSizePixel = 0,
}, gui)
corner(toggleBtn, 12)
stroke(toggleBtn, C.accent, 1, 0.4)

---- ส่วนหัว ----
local header = mk("Frame", {Size = UDim2.new(1, 0, 0, HEADER), BackgroundColor3 = C.header, BorderSizePixel = 0}, dock)
mk("TextLabel", {
	Position = UDim2.new(0, 28, 0, 0), Size = UDim2.new(0, 32, 1, 0), BackgroundTransparency = 1,
	Text = "DEX", Font = FONT_B, TextSize = 16, TextColor3 = C.accent, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
}, header)
mk("TextLabel", {
	Position = UDim2.new(0, 59, 0, 0), Size = UDim2.new(0, 26, 1, 0), BackgroundTransparency = 1,
	Text = "v" .. VERSION, Font = FONT, TextSize = 10, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2,
}, header)
-- ที่ลากย้ายแผง (มือถือ) : กดค้างแล้วลากได้ทั้งแถบหัว (ปุ่มขวาแตะได้ตามปกติ) / the whole header bar drags the panel (right-side buttons still work)
local dragGrip = mk("TextButton", {
	Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1,
	Text = "", AutoButtonColor = false, ZIndex = 1,
}, header)
local dragIcon = mk("TextLabel", {
	Position = UDim2.new(0, 0, 0, 0), Size = UDim2.fromOffset(28, HEADER), BackgroundTransparency = 1,
	Text = "::", Font = FONT_B, TextSize = 15, TextColor3 = C.sub, ZIndex = 2,
}, header)
local headRight = mk("Frame", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -6, 0.5, 0), Size = UDim2.new(0, 216, 0, 26), BackgroundTransparency = 1,
}, header)
do
	local l = Instance.new("UIListLayout")
	l.FillDirection = Enum.FillDirection.Horizontal
	l.HorizontalAlignment = Enum.HorizontalAlignment.Right
	l.VerticalAlignment = Enum.VerticalAlignment.Center
	l.Padding = UDim.new(0, 4)
	l.SortOrder = Enum.SortOrder.LayoutOrder
	l.Parent = headRight
end

-- ปุ่มสลับแบบ pill (เปิด = สีฟ้า)
local function pill(parent, w, order, key, init, onChange)
	local b = mk("TextButton", {
		Size = UDim2.new(0, w, 0, 26), LayoutOrder = order, AutoButtonColor = false, Font = FONT, TextSize = 10,
		Text = "", BorderSizePixel = 0, BackgroundColor3 = C.hover, TextColor3 = C.sub,
	}, parent)
	corner(b, 13)
	if key then bind(b, "Text", key) end
	local on = init
	local function paint(animate)
		local col = on and C.accent or C.hover
		local tcol = on and Color3.new(1, 1, 1) or C.sub
		if animate then
			tween(b, 0.15, {BackgroundColor3 = col, TextColor3 = tcol})
		else
			b.BackgroundColor3, b.TextColor3 = col, tcol
		end
	end
	paint(false)
	b.Activated:Connect(function()
		if not onChange then return end -- ปุ่ม momentary (ไม่มี onChange) ไม่สลับสีค้าง / momentary buttons stay a fixed color
		on = not on
		paint(true)
		onChange(on)
	end)
	return b
end
pill(headRight, 50, 1, "pick", pickEnabled, function(v) pickEnabled = v genv.X2ZU_SET_SAVE("pick", v and "1" or "0") end)
pill(headRight, 46, 2, "model", wholeModel, function(v) wholeModel = v genv.X2ZU_SET_SAVE("model", v and "1" or "0") end)
-- โหมดแตะเลือก UI: เปิด = แตะจอแล้วเลือก GuiObject ที่อยู่ตรงนั้น (ปิดการเลือกของ 3D ชั่วคราว) / UI tap-pick mode: taps select the GuiObject under the finger (3D pick is paused)
genv.X2ZU_UIPICK = genv.X2ZU_SET.tapui == "1"
pill(headRight, 30, 3, "tapUi", genv.X2ZU_UIPICK, function(v) genv.X2ZU_UIPICK = v genv.X2ZU_SET_SAVE("tapui", v and "1" or "0") end)
local langBtn = pill(headRight, 26, 4, nil, true, nil)
langBtn.Text = LANG
local hideBtn = pill(headRight, 22, 5, nil, false, nil)
hideBtn.Text = "-"
hideBtn.TextSize = 16
-- ปุ่มปิดสคริปต์ (ปิด UI และหยุดทำงานทั้งหมด)
local closeBtn = pill(headRight, 22, 6, nil, false, nil)
closeBtn.Text = "X"
closeBtn.TextSize = 13
closeBtn.TextColor3 = C.danger

---- แท็บ (ใช้เฉพาะโหมดจอเตี้ย) ----
local tabBar = mk("Frame", {Position = UDim2.new(0, 0, 0, HEADER), Size = UDim2.new(1, 0, 0, TAB), BackgroundColor3 = C.header, BorderSizePixel = 0, Visible = false}, dock)
local tabExpBtn = mk("TextButton", {Size = UDim2.new(0.5, 0, 1, -2), BackgroundTransparency = 1, Text = "", Font = FONT_B, TextSize = 13, TextColor3 = C.text, AutoButtonColor = false}, tabBar)
local tabPropBtn = mk("TextButton", {Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.5, 0, 1, -2), BackgroundTransparency = 1, Text = "", Font = FONT_B, TextSize = 13, TextColor3 = C.sub, AutoButtonColor = false}, tabBar)
bind(tabExpBtn, "Text", "tabExp")
bind(tabPropBtn, "Text", "tabProps")
local tabLine = mk("Frame", {Position = UDim2.new(0, 0, 1, -2), Size = UDim2.new(0.5, 0, 0, 2), BackgroundColor3 = C.accent, BorderSizePixel = 0}, tabBar)

---------------- Virtual list (แสดงเฉพาะแถวที่เห็น เลื่อนลื่นแม้มีหลายพันชิ้น) ----------------
local function VList(parent, rowH, makeRow, bindRow)
	local self = {items = {}, pool = {}, stamp = 0}
	local sf = mk("ScrollingFrame", {
		BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 4,
		ScrollBarImageColor3 = C.sub, ScrollBarImageTransparency = 0.35,
		CanvasSize = UDim2.new(0, 0, 0, 0), ScrollingDirection = Enum.ScrollingDirection.Y,
		Active = true, ClipsDescendants = true,
	}, parent)
	self.frame = sf

	function self:Update()
		local ps = #self.pool
		local need = math.ceil(sf.AbsoluteSize.Y / rowH) + 3
		if need > ps then
			for _ = ps + 1, need do
				local r = makeRow(sf)
				r.idx, r.stamp = 0, -1
				r.root.Visible = false
				self.pool[#self.pool + 1] = r
			end
			self.stamp = self.stamp + 1 -- จำนวนแถวเปลี่ยน ต้อง bind ใหม่ทั้งหมด
			ps = #self.pool
		end
		if ps == 0 then return end
		local n = #self.items
		local first = math.max(1, math.floor(sf.CanvasPosition.Y / rowH) + 1)
		for i = first, first + ps - 1 do
			local r = self.pool[(i - 1) % ps + 1]
			if i <= n then
				if r.idx ~= i or r.stamp ~= self.stamp then
					r.idx, r.stamp = i, self.stamp
					r.root.Position = UDim2.new(0, 0, 0, (i - 1) * rowH)
					r.root.Visible = true
					-- กันแถวเดียวพังแล้วลากทั้งลิสต์พังตาม / one failing row must not break the whole list
					local okB, errB = pcall(bindRow, r, self.items[i], i)
					if not okB then warn("[MiniDex] bindRow: " .. tostring(errB)) end
				end
			elseif r.idx ~= 0 then
				r.idx = 0
				r.root.Visible = false
			end
		end
	end
	function self:SetItems(items)
		self.items = items
		sf.CanvasSize = UDim2.new(0, 0, 0, #items * rowH + 6)
		self.stamp = self.stamp + 1
		self:Update()
	end
	function self:Invalidate()
		self.stamp = self.stamp + 1
		self:Update()
	end
	function self:ScrollTo(i, animate)
		local viewH = sf.AbsoluteSize.Y
		local y = (i - 1) * rowH - (viewH - rowH) / 2
		local maxY = math.max(0, #self.items * rowH + 6 - viewH)
		y = math.clamp(y, 0, maxY)
		if animate then
			tween(sf, 0.3, {CanvasPosition = Vector2.new(0, y)}, Enum.EasingStyle.Quint)
		else
			sf.CanvasPosition = Vector2.new(0, y)
		end
	end
	sf:GetPropertyChangedSignal("CanvasPosition"):Connect(function() self:Update() end)
	sf:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() self:Update() end)
	return self
end

---------------- ไอคอนตาม class (ตัวอักษร + สี) ----------------
local styleCache = {}
local function classStyle(inst)
	if inst.Parent == game then return Color3.fromRGB(150, 100, 210), "•" end -- service
	local cn = inst.ClassName
	local s = styleCache[cn]
	if s then return s[1], s[2] end
	local col, ch
	if inst:IsA("BasePart") then col, ch = Color3.fromRGB(66, 128, 228), "P"
	elseif inst:IsA("Model") then col, ch = Color3.fromRGB(76, 168, 98), "M"
	elseif inst:IsA("LuaSourceContainer") then col, ch = Color3.fromRGB(214, 176, 56), "S"
	elseif inst:IsA("Folder") then col, ch = Color3.fromRGB(128, 128, 140), "F"
	elseif inst:IsA("GuiBase2d") then col, ch = Color3.fromRGB(56, 186, 198), "G"
	elseif inst:IsA("ValueBase") then col, ch = Color3.fromRGB(228, 138, 58), "V"
	elseif inst:IsA("Humanoid") then col, ch = Color3.fromRGB(226, 98, 148), "H"
	elseif inst:IsA("Sound") or inst:IsA("SoundGroup") then col, ch = Color3.fromRGB(156, 108, 218), "A"
	elseif inst:IsA("Light") or inst:IsA("PostEffect") then col, ch = Color3.fromRGB(235, 200, 80), "L"
	elseif inst:IsA("Attachment") or inst:IsA("Constraint") then col, ch = Color3.fromRGB(110, 190, 150), "C"
	else
		local h = 0
		for i = 1, #cn do h = (h * 31 + cn:byte(i)) % 360 end
		col, ch = Color3.fromHSV(h / 360, 0.42, 0.74), cn:sub(1, 1)
	end
	styleCache[cn] = {col, ch}
	return col, ch
end

---------------- Explorer ----------------
local explorer = mk("Frame", {Name = "Explorer", BackgroundTransparency = 1, ClipsDescendants = true}, dock)

local expTitle = mk("TextLabel", {
	Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(0.5, -12, 0, 26), BackgroundTransparency = 1,
	Font = FONT_B, TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
}, explorer)
bind(expTitle, "Text", "expTitle")
local apiLabel = mk("TextLabel", {
	Position = UDim2.new(0.5, 0, 0, 0), Size = UDim2.new(0.5, -68, 0, 26), BackgroundTransparency = 1,
	Font = FONT, TextSize = 11, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right, Text = "",
}, explorer)
-- ปุ่ม Export ต้นไม้ (อยู่ขวาบนของ Explorer)
local expBtn = mk("TextButton", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 3), Size = UDim2.fromOffset(54, 20),
	BackgroundColor3 = C.hover, BackgroundTransparency = 0.35, AutoButtonColor = false, Font = FONT_B, TextSize = 11,
	TextColor3 = C.accent, Text = "", BorderSizePixel = 0,
}, explorer)
corner(expBtn, 6)
bind(expBtn, "Text", "export")
expBtn.MouseEnter:Connect(function() tween(expBtn, 0.12, {BackgroundColor3 = C.accent, TextColor3 = Color3.new(1, 1, 1)}) end)
expBtn.MouseLeave:Connect(function() tween(expBtn, 0.15, {BackgroundColor3 = C.hover, TextColor3 = C.accent}) end)

local searchRow = mk("Frame", {Position = UDim2.new(0, 8, 0, 26), Size = UDim2.new(1, -16, 0, 32), BackgroundColor3 = C.panel, BorderSizePixel = 0}, explorer)
corner(searchRow, 8)
local searchStroke = stroke(searchRow, C.border, 1, 0.3)
local searchBox = mk("TextBox", {
	Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, -30, 1, 0), BackgroundTransparency = 1, Text = "", ClearTextOnFocus = false,
	Font = FONT, TextSize = 13, TextColor3 = C.text, PlaceholderColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left,
	TextTruncate = Enum.TextTruncate.AtEnd, PlaceholderText = "",
}, searchRow)
pad(searchBox, 10, 4)
bind(searchBox, "PlaceholderText", "search")
local clearSearch = mk("TextButton", {
	AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(24, 24),
	BackgroundTransparency = 1, Text = "x", Font = FONT_B, TextSize = 14, TextColor3 = C.sub, Visible = false, AutoButtonColor = false,
}, searchRow)
searchBox.Focused:Connect(function() tween(searchStroke, 0.15, {Color = C.accent, Transparency = 0}) end)
searchBox.FocusLost:Connect(function() tween(searchStroke, 0.15, {Color = C.border, Transparency = 0.3}) end)

-- แถวในต้นไม้
local function makeTreeRow(parent)
	local root = mk("TextButton", {
		Size = UDim2.new(1, -6, 0, TREE_ROW), BackgroundColor3 = C.hover, BackgroundTransparency = 1,
		AutoButtonColor = false, Text = "", BorderSizePixel = 0,
	}, parent)
	local bar = mk("Frame", {Position = UDim2.new(0, 0, 0, 5), Size = UDim2.new(0, 3, 1, -10), BackgroundColor3 = C.accent, BorderSizePixel = 0, Visible = false}, root)
	corner(bar, 2)
	local arrow = mk("TextButton", {
		Size = UDim2.new(0, 28, 1, 0), BackgroundTransparency = 1, Text = ">", Font = FONT_B, TextSize = 13,
		TextColor3 = C.sub, AutoButtonColor = false,
	}, root)
	local icon = mk("Frame", {Size = UDim2.fromOffset(18, 18), AnchorPoint = Vector2.new(0, 0.5), BorderSizePixel = 0}, root)
	corner(icon, 5)
	local iconTxt = mk("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = FONT_B, TextSize = 11, TextColor3 = Color3.new(1, 1, 1), Text = ""}, icon)
	local nameL = mk("TextLabel", {
		BackgroundTransparency = 1, Font = FONT, TextSize = 14, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd, Text = "",
	}, root)
	local subL = mk("TextLabel", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -6, 0, 0), BackgroundTransparency = 1, Font = FONT, TextSize = 11,
		TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd, Text = "",
	}, root)
	local row = {root = root, bar = bar, arrow = arrow, icon = icon, iconTxt = iconTxt, nameL = nameL, subL = subL, sel = false}
	root.MouseEnter:Connect(function()
		if not row.sel then tween(root, 0.1, {BackgroundTransparency = 0.6}) end
	end)
	root.MouseLeave:Connect(function()
		if not row.sel then tween(root, 0.15, {BackgroundTransparency = 1}) end
	end)
	return row
end

local onTreeTap, toggleExpand -- ประกาศก่อน ใช้ใน bindTreeRow

local function bindTreeRow(row, node)
	local inst = node.inst
	row.node = node
	local searching = searchResults ~= nil
	local indent = searching and 4 or node.depth * 14 + 2
	local hasKids = (not searching) and inst:FindFirstChildWhichIsA("Instance") ~= nil
	row.arrow.Visible = hasKids
	row.arrow.Position = UDim2.new(0, indent, 0, 0)
	row.arrow.Rotation = (hasKids and expanded[inst]) and 90 or 0
	local ix = indent + (searching and 0 or 26)
	local col, ch = classStyle(inst)
	row.icon.Position = UDim2.new(0, ix, 0.5, 0)
	row.icon.BackgroundColor3 = col
	row.iconTxt.Text = ch
	local subW = searching and 130 or 84
	row.nameL.Position = UDim2.new(0, ix + 24, 0, 0)
	row.nameL.Size = UDim2.new(1, -(ix + 24 + subW + 8), 1, 0)
	row.nameL.Text = inst.Name
	row.subL.Size = UDim2.new(0, subW, 1, 0)
	if searching then
		local p = inst.Parent
		row.subL.Text = p and p.Name or ""
	else
		row.subL.Text = inst.ClassName
	end
	local sel = selHas(inst)
	row.sel = sel
	row.bar.Visible = sel
	if sel then
		row.root.BackgroundColor3 = C.accent
		row.root.BackgroundTransparency = 0.78
	else
		row.root.BackgroundColor3 = C.hover
		row.root.BackgroundTransparency = 1
	end
	row.nameL.TextColor3 = sel and Color3.new(1, 1, 1) or C.text
end

local function isTapIn(i)
	return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
end

local function bindTreeRowEvents(row)
	local pressId = 0
	-- กดค้าง = เพิ่ม/ลดชิ้นออกจากการเลือกหลายชิ้น
	row.root.InputBegan:Connect(function(input)
		if not isTapIn(input) then return end
		pressId = pressId + 1
		local my = pressId
		task.delay(0.5, function()
			if my == pressId and row.node then
				row.suppress = true
				toggleSelect(row.node.inst)
			end
		end)
	end)
	row.root.InputEnded:Connect(function(input)
		if isTapIn(input) then pressId = pressId + 1 end
	end)
	row.root.Activated:Connect(function()
		if row.suppress then row.suppress = false return end
		if not row.node then return end
		if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then
			toggleSelect(row.node.inst)
		else
			onTreeTap(row.node)
		end
	end)
	-- คลิกขวา = คัดลอก Path ของแถวนั้นทันที
	row.root.MouseButton2Click:Connect(function()
		if row.node then copyPath(row.node.inst) end
	end)
	row.arrow.Activated:Connect(function()
		if row.node then toggleExpand(row.node.inst) end
	end)
end

treeList = VList(explorer, TREE_ROW, function(parent)
	local r = makeTreeRow(parent)
	bindTreeRowEvents(r)
	return r
end, bindTreeRow)
treeList.frame.Position = UDim2.new(0, 0, 0, 62)
treeList.frame.Size = UDim2.new(1, 0, 1, -62)

local emptyExp = mk("TextLabel", {
	Position = UDim2.new(0, 0, 0, 62), Size = UDim2.new(1, 0, 0, 60), BackgroundTransparency = 1,
	Font = FONT, TextSize = 13, TextColor3 = C.sub, Text = "", Visible = false,
}, explorer)
local emptyKey = "searching"

---------------- Properties panel ----------------
local props = mk("Frame", {Name = "Props", BackgroundTransparency = 1, ClipsDescendants = true}, dock)
local propsHead = mk("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = C.panel, BorderSizePixel = 0}, props)
local propsName = mk("TextLabel", {
	Position = UDim2.new(0, 12, 0, 4), Size = UDim2.new(1, -24, 0, 22), BackgroundTransparency = 1, Font = FONT_B, TextSize = 15,
	TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "",
}, propsHead)
local propsSub = mk("TextLabel", {
	Position = UDim2.new(0, 12, 0, 25), Size = UDim2.new(1, -130, 0, 16), BackgroundTransparency = 1, Font = FONT, TextSize = 11,
	TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "",
}, propsHead)
-- ปุ่มคัดลอก Path ของชิ้นที่เลือก (อยู่ข้างชื่อในหัว Properties)
local propsPathBtn = mk("TextButton", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 24), Size = UDim2.fromOffset(50, 18),
	BackgroundColor3 = C.hover, BackgroundTransparency = 0.35, AutoButtonColor = false, Font = FONT_B, TextSize = 11,
	TextColor3 = C.accent, Text = "", BorderSizePixel = 0, Visible = false,
}, propsHead)
corner(propsPathBtn, 6)
bind(propsPathBtn, "Text", "path")
propsPathBtn.MouseEnter:Connect(function() tween(propsPathBtn, 0.12, {BackgroundColor3 = C.accent, TextColor3 = Color3.new(1, 1, 1)}) end)
propsPathBtn.MouseLeave:Connect(function() tween(propsPathBtn, 0.15, {BackgroundColor3 = C.hover, TextColor3 = C.accent}) end)
-- ปุ่มเพิ่ม Attribute
local propsAttrBtn = mk("TextButton", {
	AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -66, 0, 24), Size = UDim2.fromOffset(50, 18),
	BackgroundColor3 = C.hover, BackgroundTransparency = 0.35, AutoButtonColor = false, Font = FONT_B, TextSize = 11,
	TextColor3 = C.accent, Text = "", BorderSizePixel = 0, Visible = false,
}, propsHead)
corner(propsAttrBtn, 6)
bind(propsAttrBtn, "Text", "addAttr")
propsAttrBtn.MouseEnter:Connect(function() tween(propsAttrBtn, 0.12, {BackgroundColor3 = C.accent, TextColor3 = Color3.new(1, 1, 1)}) end)
propsAttrBtn.MouseLeave:Connect(function() tween(propsAttrBtn, 0.15, {BackgroundColor3 = C.hover, TextColor3 = C.accent}) end)

-- ช่องค้นหา property
local propsFilter = mk("TextBox", {
	Position = UDim2.new(0, 8, 0, 50), Size = UDim2.new(1, -16, 0, 30), BackgroundColor3 = C.panel, BorderSizePixel = 0,
	Font = FONT, TextSize = 12, TextColor3 = C.text, PlaceholderColor3 = C.sub, Text = "", PlaceholderText = "",
	ClearTextOnFocus = false, TextXAlignment = Enum.TextXAlignment.Left,
}, props)
corner(propsFilter, 8)
pad(propsFilter, 10, 4)
bind(propsFilter, "PlaceholderText", "propsSearch")
local filterStroke = stroke(propsFilter, C.border, 1, 0.3)
propsFilter.Focused:Connect(function() tween(filterStroke, 0.15, {Color = C.accent, Transparency = 0}) end)
propsFilter.FocusLost:Connect(function() tween(filterStroke, 0.15, {Color = C.border, Transparency = 0.3}) end)
local propsFilterTick = 0
propsFilter:GetPropertyChangedSignal("Text"):Connect(function()
	propsFilterTick = propsFilterTick + 1
	local my = propsFilterTick
	task.delay(0.25, function()
		if my == propsFilterTick then buildPropItems(true) end
	end)
end)

-- ปุ่มลัดของชิ้นที่เลือก
local quickBar = mk("Frame", {Position = UDim2.new(0, 0, 0, 84), Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.panel, BorderSizePixel = 0}, props)
local function quickBtn(i, key, color)
	local b = mk("TextButton", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new((i - 1) / 5, 6, 0.5, 0), Size = UDim2.new(1 / 5, -10, 0, 24),
		BackgroundColor3 = color, AutoButtonColor = false, Text = "", Font = FONT_B, TextSize = 11,
		TextColor3 = C.text, TextScaled = true, BorderSizePixel = 0,
	}, quickBar)
	corner(b, 6)
	local tc = Instance.new("UITextSizeConstraint")
	if tc then tc.MaxTextSize = 11 tc.Parent = b end
	bind(b, "Text", key)
	return b
end
local quickAnchor = quickBtn(1, "anchor", C.hover)
local quickTrp = quickBtn(2, "trp", C.hover)
local quickFreeze = quickBtn(3, "freeze", C.hover)
local quickFocus = quickBtn(4, "focus", C.tpBtn)

-- ตัวช่วยฟอร์แมต / แปลงค่า property
local function fmtNum(n)
	if n ~= n then return "nan" end
	if n == math.huge then return "inf" elseif n == -math.huge then return "-inf" end
	if math.abs(n) >= 1e15 then return tostring(n) end
	if n == math.floor(n) then return tostring(math.floor(n)) end
	local s = string.format("%.3f", n)
	s = s:gsub("0+$", "")
	s = s:gsub("%.$", "")
	return s
end
local function fmt(v)
	local t = typeof(v)
	if v == nil then return "nil" end
	if t == "number" then return fmtNum(v)
	elseif t == "boolean" then return tostring(v)
	elseif t == "string" then return v
	elseif t == "Vector3" then return fmtNum(v.X) .. ", " .. fmtNum(v.Y) .. ", " .. fmtNum(v.Z)
	elseif t == "Vector2" then return fmtNum(v.X) .. ", " .. fmtNum(v.Y)
	elseif t == "Color3" then
		return math.floor(v.R * 255 + 0.5) .. ", " .. math.floor(v.G * 255 + 0.5) .. ", " .. math.floor(v.B * 255 + 0.5)
	elseif t == "CFrame" then
		local rx, ry, rz = v:ToOrientation()
		return fmtNum(v.X) .. ", " .. fmtNum(v.Y) .. ", " .. fmtNum(v.Z) .. "  |  "
			.. fmtNum(math.deg(rx)) .. ", " .. fmtNum(math.deg(ry)) .. ", " .. fmtNum(math.deg(rz))
	elseif t == "UDim2" then
		return fmtNum(v.X.Scale) .. ", " .. fmtNum(v.X.Offset) .. ", " .. fmtNum(v.Y.Scale) .. ", " .. fmtNum(v.Y.Offset)
	elseif t == "UDim" then return fmtNum(v.Scale) .. ", " .. fmtNum(v.Offset)
	elseif t == "Rect" then return fmtNum(v.Min.X) .. ", " .. fmtNum(v.Min.Y) .. ", " .. fmtNum(v.Max.X) .. ", " .. fmtNum(v.Max.Y)
	elseif t == "NumberRange" then return fmtNum(v.Min) .. ", " .. fmtNum(v.Max)
	elseif t == "EnumItem" then return v.Name
	elseif t == "BrickColor" then return v.Name
	elseif t == "Instance" then return v.Name .. "  [" .. v.ClassName .. "]"
	end
	return tostring(v)
end

local EDITABLE = {
	bool = true, int = true, int64 = true, float = true, double = true, string = true, Content = true, ContentId = true,
	Vector3 = true, Vector2 = true, Color3 = true, BrickColor = true, CFrame = true, UDim2 = true, UDim = true, Rect = true, NumberRange = true,
}
-- p = {ชื่อ, หมวด, ชนิด, ประเภทชนิด(P/D/E/C), readonly(0/1)}
local function isEditable(p)
	if p[5] ~= 0 then return false end
	if p[4] == "E" then return true end
	return EDITABLE[p[3]] == true
end

local function parseValue(text, ty, cur)
	local function nums(n)
		local t = {}
		for s in text:gmatch("[-+]?%d*%.?%d+") do t[#t + 1] = tonumber(s) end
		if #t >= n then return t end
		return nil
	end
	if ty == "string" or ty == "Content" or ty == "ContentId" then return text
	elseif ty == "int" or ty == "int64" then
		local n = tonumber(text)
		if n then return math.floor(n) end
	elseif ty == "float" or ty == "double" then return tonumber(text)
	elseif ty == "Vector3" then
		local t = nums(3)
		if t then return Vector3.new(t[1], t[2], t[3]) end
	elseif ty == "Vector2" then
		local t = nums(2)
		if t then return Vector2.new(t[1], t[2]) end
	elseif ty == "Color3" then
		if text:sub(1, 1) == "#" then
			local ok, c = pcall(Color3.fromHex, text)
			if ok then return c end
			return nil
		end
		local t = nums(3)
		if t then
			if math.max(t[1], t[2], t[3]) <= 1 then return Color3.new(t[1], t[2], t[3]) end
			return Color3.fromRGB(math.clamp(t[1], 0, 255), math.clamp(t[2], 0, 255), math.clamp(t[3], 0, 255))
		end
	elseif ty == "BrickColor" then
		local ok, b = pcall(BrickColor.new, text)
		if ok and b then return b end
	elseif ty == "CFrame" then
		local t6 = nums(6)
		if t6 then
			return CFrame.new(t6[1], t6[2], t6[3]) * CFrame.fromOrientation(math.rad(t6[4]), math.rad(t6[5]), math.rad(t6[6]))
		end
		local t = nums(3)
		if t then
			if typeof(cur) == "CFrame" then return CFrame.new(t[1], t[2], t[3]) * (cur - cur.Position) end
			return CFrame.new(t[1], t[2], t[3])
		end
	elseif ty == "UDim2" then
		local t = nums(4)
		if t then return UDim2.new(t[1], t[2], t[3], t[4]) end
	elseif ty == "UDim" then
		local t = nums(2)
		if t then return UDim.new(t[1], t[2]) end
	elseif ty == "Rect" then
		local t = nums(4)
		if t then return Rect.new(t[1], t[2], t[3], t[4]) end
	elseif ty == "NumberRange" then
		local t = nums(2)
		if t then return NumberRange.new(t[1], t[2]) end
	end
	return nil
end

-- เขียนค่ากลับเข้า instance
local function applyEdit(item, v)
	local ok = pcall(function() item.inst[item.def[1]] = v end)
	if not ok then toast(T("editFail")) end
	-- เลือกหลายชิ้นอยู่ = ใส่ค่าเดียวกันให้ทุกชิ้นที่เลือก (ชิ้นที่ไม่มี property นี้ข้ามเอง)
	-- several items selected = write the same value to all of them (items without this property are skipped)
	if ok and #selOrder > 1 and selSet[item.inst] then
		local n = 1
		for _, other in ipairs(selOrder) do
			if other ~= item.inst and pcall(function() other[item.def[1]] = v end) then n = n + 1 end
		end
		if n > 1 then toast(string.format(T("batchDone"), n)) end
	end
	if item.def[1] == "Name" then
		treeList:Invalidate()
		updateHeader()
	end
	return ok
end

-- ข้อความค่าของแถว (ใช้คัดลอกด้วยคลิกขวา)
local function rowValueText(item)
	if not item then return "" end
	if item.kind == "attr" then
		local ok, v = pcall(function() return item.inst:GetAttribute(item.name) end)
		return ok and tostring(v) or ""
	elseif item.def then
		local ok, v = pcall(function() return item.inst[item.def[1]] end)
		return ok and fmt(v) or ""
	end
	return ""
end

-- แถว property
local function makePropRow(parent)
	-- ต้องเป็น TextButton: Frame ไม่มี event MouseButton2Click ถ้าเป็น Frame สคริปต์จะ error ตอนสร้างแถว แล้วลิสต์ property ว่างทั้งหมด
-- Must be a TextButton: Frame has no MouseButton2Click event, so a Frame threw while building rows and left the whole property list empty
local root = mk("TextButton", {Size = UDim2.new(1, -6, 0, PROP_ROW), BackgroundColor3 = C.header, BackgroundTransparency = 1, BorderSizePixel = 0, Text = "", AutoButtonColor = false}, parent)
	mk("Frame", {Position = UDim2.new(0, 0, 1, -1), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.border, BackgroundTransparency = 0.6, BorderSizePixel = 0}, root)

	-- แบบหัวข้อหมวด
	local catBtn = mk("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Visible = false}, root)
	local catArrow = mk("TextLabel", {Position = UDim2.new(0, 6, 0, 0), Size = UDim2.new(0, 24, 1, 0), BackgroundTransparency = 1, Text = ">", Font = FONT_B, TextSize = 13, TextColor3 = C.sub}, catBtn)
	local catLabel = mk("TextLabel", {
		Position = UDim2.new(0, 30, 0, 0), Size = UDim2.new(1, -36, 1, 0), BackgroundTransparency = 1, Font = FONT_B, TextSize = 13,
		TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, Text = "",
	}, catBtn)

	-- แบบ property
	local nameL = mk("TextLabel", {
		Position = UDim2.new(0, 12, 0, 0), Size = UDim2.new(0.42, -14, 1, 0), BackgroundTransparency = 1, Font = FONT, TextSize = 13,
		TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Text = "",
	}, root)
	local holder = mk("Frame", {Position = UDim2.new(0.42, 0, 0, 4), Size = UDim2.new(0.58, -10, 1, -8), BackgroundTransparency = 1}, root)
	local function styleBox(o)
		o.BackgroundColor3 = C.panel
		o.BorderSizePixel = 0
		o.Font = FONT
		o.TextSize = 13
		o.TextColor3 = C.text
		o.TextXAlignment = Enum.TextXAlignment.Left
		o.TextTruncate = Enum.TextTruncate.AtEnd
		corner(o, 6)
		pad(o, 8, 6)
	end
	local valBox = mk("TextBox", {Size = UDim2.new(1, 0, 1, 0), ClearTextOnFocus = false, Text = "", PlaceholderText = ""}, holder)
	styleBox(valBox)
	local valBtn = mk("TextButton", {Size = UDim2.new(1, 0, 1, 0), Text = "", AutoButtonColor = false, Visible = false}, holder)
	styleBox(valBtn)
	local track = mk("TextButton", {Size = UDim2.fromOffset(42, 22), AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Text = "", AutoButtonColor = false, BackgroundColor3 = C.hover, BorderSizePixel = 0, Visible = false}, holder)
	corner(track, 11)
	local knob = mk("Frame", {Size = UDim2.fromOffset(16, 16), Position = UDim2.new(0, 3, 0, 3), BackgroundColor3 = Color3.new(1, 1, 1), BorderSizePixel = 0}, track)
	corner(knob, 8)
	local swatch = mk("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 0, 0.5, 0), Size = UDim2.fromOffset(20, 20), BorderSizePixel = 0, Visible = false}, holder)
	corner(swatch, 5)
	stroke(swatch, C.border, 1, 0)

	local row = {root = root, catBtn = catBtn, catArrow = catArrow, catLabel = catLabel, nameL = nameL, holder = holder,
		valBox = valBox, valBtn = valBtn, track = track, knob = knob, swatch = swatch, item = false}

	-- คลิกขวาที่แถว = คัดลอกค่า
	root.MouseButton2Click:Connect(function()
		local txt = rowValueText(row.item)
		if txt == "" then return end
		if copyText(txt) then toast(T("copied")) else toast(T("noClip")) end
	end)
	-- แตะหัวข้อหมวด = พับ/กาง
	catBtn.Activated:Connect(function()
		local item = row.item
		if item and item.kind == "cat" then
			collapsedCat[item.name] = not collapsedCat[item.name] or nil
			tween(catArrow, 0.15, {Rotation = collapsedCat[item.name] and 0 or 90})
			buildPropItems(true)
		end
	end)
	-- แก้ค่าด้วยการพิมพ์
	valBox.Focused:Connect(function() tween(valBox, 0.12, {BackgroundColor3 = C.hover}) end)
	valBox.FocusLost:Connect(function()
		tween(valBox, 0.12, {BackgroundColor3 = C.panel})
		local item = row.item
		if not item then return end
		if item.kind == "attr" then
			local okA = pcall(function() item.inst:SetAttribute(item.name, parseAttr(valBox.Text)) end)
			if not okA then toast(T("editFail")) end
			if okA and #selOrder > 1 and selSet[item.inst] then -- attribute ก็ใส่ให้ทุกชิ้นที่เลือก / attributes too
				local n = 1
				for _, other in ipairs(selOrder) do
					if other ~= item.inst and pcall(function() other:SetAttribute(item.name, parseAttr(valBox.Text)) end) then n = n + 1 end
				end
				if n > 1 then toast(string.format(T("batchDone"), n)) end
			end
			refreshRowValue(row)
			return
		end
		if item.kind ~= "prop" then return end
		local p = item.def
		if not isEditable(p) then refreshRowValue(row) return end
		local _, cur = pcall(function() return item.inst[p[1]] end)
		local nv = parseValue(valBox.Text, p[3], cur)
		if nv == nil then
			toast(T("editFail"))
		else
			applyEdit(item, nv)
		end
		refreshRowValue(row)
	end)
	-- สวิตช์ bool
	track.Activated:Connect(function()
		local item = row.item
		if not item or item.kind ~= "prop" then return end
		local ok, cur = pcall(function() return item.inst[item.def[1]] end)
		if ok and type(cur) == "boolean" then
			applyEdit(item, not cur)
			refreshRowValue(row)
		end
	end)
	-- Enum (เปิดรายการ) / Instance (กระโดดไปเลือก)
	valBtn.Activated:Connect(function()
		local item = row.item
		if not item or item.kind ~= "prop" then return end
		local p = item.def
		local ok, cur = pcall(function() return item.inst[p[1]] end)
		if not ok then return end
		if p[4] == "C" then
			if typeof(cur) == "Instance" then setSelected(cur, true, false) end
		elseif p[4] == "E" and isEditable(p) then
			local okE, enumType = pcall(function() return Enum[p[3]] end)
			if okE and enumType then
				local opts = {}
				for _, it in ipairs(enumType:GetEnumItems()) do opts[#opts + 1] = {label = it.Name, value = it} end
				openPicker(p[1], opts, cur, function(opt)
					applyEdit(item, opt.value)
					refreshRowValue(row)
				end)
			end
		end
	end)
	return row
end

local function bindPropRow(row, item)
	row.item = item
	row.lastBool = nil
	if item.kind == "cat" then
		row.catBtn.Visible = true
		row.nameL.Visible, row.holder.Visible = false, false
		row.catLabel.Text = item.name .. "   " .. item.count
		row.catArrow.Rotation = collapsedCat[item.name] and 0 or 90
		row.root.BackgroundColor3 = C.panel
		row.root.BackgroundTransparency = 0.35
		return
	end
	row.catBtn.Visible = false
	row.nameL.Visible, row.holder.Visible = true, true
	row.root.BackgroundTransparency = 1
	if item.kind == "attr" then
		row.nameL.Text = item.name
		row.nameL.TextColor3 = C.accent
		row.valBtn.Visible, row.track.Visible, row.swatch.Visible = false, false, false
		row.valBox.Visible = true
		row.valBox.Size = UDim2.new(1, 0, 1, 0)
		row.valBox.TextEditable = true
		row.valBox.TextColor3 = C.text
		refreshRowValue(row, true)
		return
	end
	row.nameL.TextColor3 = C.sub
	local p = item.def
	row.nameL.Text = p[1]
	local editable = isEditable(p)
	local useBtn = (p[4] == "C") or (p[4] == "E" and editable)
	local useSwitch = (p[3] == "bool") and editable
	row.valBtn.Visible = useBtn
	row.valBox.Visible = (not useBtn) and (not useSwitch)
	row.track.Visible = useSwitch
	local colorish = (p[3] == "Color3" or p[3] == "BrickColor")
	row.swatch.Visible = colorish
	local w = colorish and UDim2.new(1, -26, 1, 0) or UDim2.new(1, 0, 1, 0)
	row.valBox.Size, row.valBtn.Size = w, w
	row.valBox.TextEditable = editable
	row.valBox.TextColor3 = editable and C.text or C.sub
	row.valBtn.TextColor3 = (p[4] == "C") and C.accent or C.text
	refreshRowValue(row, true)
end

function refreshRowValue(row, force)
	local item = row.item
	if not item then return end
	if item.kind == "attr" then
		local okA, av = pcall(function() return item.inst:GetAttribute(item.name) end)
		if not okA then return end
		if not row.valBox:IsFocused() then row.valBox.Text = tostring(av) end
		return
	end
	if item.kind ~= "prop" then return end
	local p, inst = item.def, item.inst
	local ok, v = pcall(function() return inst[p[1]] end)
	if not ok then return end
	local text = fmt(v)
	if row.valBox.Visible then
		if not row.valBox:IsFocused() then row.valBox.Text = text end
	end
	if row.valBtn.Visible then row.valBtn.Text = text end
	if row.track.Visible and type(v) == "boolean" then
		if row.lastBool ~= v then
			local goal = {Position = v and UDim2.new(0, 23, 0, 3) or UDim2.new(0, 3, 0, 3)}
			local col = v and C.accent or C.hover
			if force or row.lastBool == nil then
				row.knob.Position = goal.Position
				row.track.BackgroundColor3 = col
			else
				tween(row.knob, 0.15, goal)
				tween(row.track, 0.15, {BackgroundColor3 = col})
			end
			row.lastBool = v
		end
	end
	if row.swatch.Visible then
		if typeof(v) == "Color3" then row.swatch.BackgroundColor3 = v
		elseif typeof(v) == "BrickColor" then row.swatch.BackgroundColor3 = v.Color end
	end
end

propList = VList(props, PROP_ROW, makePropRow, bindPropRow)
propList.frame.Position = UDim2.new(0, 0, 0, 118)
propList.frame.Size = UDim2.new(1, 0, 1, -118)
local propsEmpty = mk("TextLabel", {
	Position = UDim2.new(0, 16, 0, 130), Size = UDim2.new(1, -32, 0, 60), BackgroundTransparency = 1,
	Font = FONT, TextSize = 13, TextColor3 = C.sub, TextWrapped = true, Text = "",
}, props)
bind(propsEmpty, "Text", "propsEmpty")

---------------- โหลดรายชื่อ property (API) ----------------
-- สำรองแบบย่อ ใช้ตอนโหลด API ไม่ได้ / ระหว่างรอโหลดครั้งแรก
local FALLBACK_ORDER = {"Instance", "PVInstance", "BasePart", "Model", "Humanoid", "GuiObject", "TextLabel", "Sound", "Light"}
local FALLBACK = {
	Instance = {s = "Object", p = {
		{"Name", "Data", "string", "P", 0}, {"ClassName", "Data", "string", "P", 1}, {"Parent", "Data", "Instance", "C", 1}, {"Archivable", "Behavior", "bool", "P", 0},
	}},
	PVInstance = {s = "Instance", p = {}},
	BasePart = {s = "PVInstance", p = {
		{"Anchored", "Behavior", "bool", "P", 0}, {"CanCollide", "Behavior", "bool", "P", 0}, {"CanTouch", "Behavior", "bool", "P", 0},
		{"CanQuery", "Behavior", "bool", "P", 0}, {"Massless", "Part", "bool", "P", 0}, {"Locked", "Behavior", "bool", "P", 0},
		{"CastShadow", "Appearance", "bool", "P", 0}, {"Color", "Appearance", "Color3", "D", 0}, {"Material", "Appearance", "Material", "E", 0},
		{"Reflectance", "Appearance", "float", "P", 0}, {"Transparency", "Appearance", "float", "P", 0}, {"Size", "Part", "Vector3", "D", 0},
		{"Position", "Data", "Vector3", "D", 0}, {"Orientation", "Data", "Vector3", "D", 0}, {"CFrame", "Data", "CFrame", "D", 0},
	}},
	Model = {s = "PVInstance", p = {{"PrimaryPart", "Data", "BasePart", "C", 0}}},
	Humanoid = {s = "Instance", p = {
		{"Health", "Data", "float", "P", 0}, {"MaxHealth", "Data", "float", "P", 0}, {"WalkSpeed", "Data", "float", "P", 0},
		{"JumpPower", "Data", "float", "P", 0}, {"JumpHeight", "Data", "float", "P", 0}, {"HipHeight", "Data", "float", "P", 0},
	}},
	GuiObject = {s = "Instance", p = {
		{"Visible", "Appearance", "bool", "P", 0}, {"Active", "Behavior", "bool", "P", 0}, {"BackgroundColor3", "Appearance", "Color3", "D", 0},
		{"BackgroundTransparency", "Appearance", "float", "P", 0}, {"Position", "Layout", "UDim2", "D", 0}, {"Size", "Layout", "UDim2", "D", 0}, {"ZIndex", "Layout", "int", "P", 0},
	}},
	TextLabel = {s = "GuiObject", p = {{"Text", "Data", "string", "P", 0}, {"TextColor3", "Appearance", "Color3", "D", 0}, {"TextSize", "Appearance", "int", "P", 0}}},
	Sound = {s = "Instance", p = {{"Volume", "Data", "float", "P", 0}, {"Playing", "Data", "bool", "P", 0}, {"Looped", "Data", "bool", "P", 0}, {"SoundId", "Data", "Content", "D", 0}}},
	Light = {s = "Instance", p = {{"Brightness", "Data", "float", "P", 0}, {"Color", "Data", "Color3", "D", 0}, {"Enabled", "Data", "bool", "P", 0}}},
}

-- ดึง property ทั้งสายตระกูล class ของ inst (ใช้ API จริงถ้ามี)
local function collectProps(inst)
	local out, seen = {}, {}
	if API then
		local cn = inst.ClassName
		while cn and API[cn] do
			for _, p in ipairs(API[cn].p) do
				if not seen[p[1]] then
					seen[p[1]] = true
					out[#out + 1] = p
				end
			end
			cn = API[cn].s
		end
	else
		for _, key in ipairs(FALLBACK_ORDER) do
			local ok, isa = pcall(inst.IsA, inst, key)
			if ok and isa then
				for _, p in ipairs(FALLBACK[key].p) do
					if not seen[p[1]] then
						seen[p[1]] = true
						out[#out + 1] = p
					end
				end
			end
		end
	end
	return out
end

local CAT_FIRST = {Data = 1, Appearance = 2, Behavior = 3}
function buildPropItems(keepScroll)
	local inst = selected
	local items = {}
	local q = propsFilter.Text:lower()
	if inst then
		local groups, order = {}, {}
		for _, p in ipairs(collectProps(inst)) do
			local ok = pcall(function() return inst[p[1]] end) -- อ่านไม่ได้ในชิ้นนี้ = ข้าม
			if ok and (q == "" or p[1]:lower():find(q, 1, true)) then
				local g = groups[p[2]]
				if not g then
					g = {}
					groups[p[2]] = g
					order[#order + 1] = p[2]
				end
				g[#g + 1] = p
			end
		end
		table.sort(order, function(a, b)
			local oa, ob = CAT_FIRST[a] or 50, CAT_FIRST[b] or 50
			if oa ~= ob then return oa < ob end
			return a < b
		end)
		for _, cat in ipairs(order) do
			local g = groups[cat]
			table.sort(g, function(a, b)
				if a[1] == "Name" then return b[1] ~= "Name" end
				if b[1] == "Name" then return false end
				return a[1] < b[1]
			end)
			items[#items + 1] = {kind = "cat", name = cat, count = #g}
			if not collapsedCat[cat] then
				for _, p in ipairs(g) do items[#items + 1] = {kind = "prop", def = p, inst = inst} end
			end
		end
		-- Attributes (ดูและแก้ค่าได้)
		local names = {}
		local okA, attrs = pcall(function() return inst:GetAttributes() end)
		if okA and type(attrs) == "table" then
			for name in pairs(attrs) do
				if q == "" or tostring(name):lower():find(q, 1, true) then names[#names + 1] = name end
			end
			table.sort(names)
		end
		local acat = T("attrs")
		if #names > 0 then
			items[#items + 1] = {kind = "cat", name = acat, count = #names}
			if not collapsedCat[acat] then
				for _, name in ipairs(names) do items[#items + 1] = {kind = "attr", name = name, inst = inst} end
			end
		end
	end
	propsEmpty.Visible = (inst == nil or #items == 0)
	local keepY = propList.frame.CanvasPosition
	propList:SetItems(items)
	if keepScroll then propList.frame.CanvasPosition = keepY end
end

local function loadAPI()
	-- 1) แคชในเครื่อง (เร็ว)
	local hasFs = (type(isfile) == "function") and (type(readfile) == "function") and (type(writefile) == "function")
	if hasFs then
		local okF, exists = pcall(isfile, CACHE_FILE)
		if okF and exists then
			local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CACHE_FILE)) end)
			if ok and type(data) == "table" and data.Instance then return data, false end
		end
	end
	-- 2) โหลดจากเน็ตครั้งแรก แล้วย่อให้เหลือเฉพาะ property ที่อ่านได้
	local ok, raw = pcall(function() return game:HttpGet(MINI_URL) end)
	if not ok or type(raw) ~= "string" then return nil end
	local ok2, dump = pcall(function() return HttpService:JSONDecode(raw) end)
	raw = nil
	if not ok2 or type(dump) ~= "table" or not dump.Classes then return nil end
	local comp = {}
	-- ห่อ pcall: ถ้า dump เปลี่ยน format (member ไม่มี ValueType ฯลฯ) จะไม่ตายเงียบ / pcall so a format change can't silently kill the loader
	local okProc = pcall(function()
		for _, cls in ipairs(dump.Classes) do
			local list = {}
			for _, m in ipairs(cls.Members) do
				if m.MemberType == "Property" then
					local tags, bad = {}, false
					for _, t in ipairs(m.Tags or {}) do
						if type(t) == "string" then
							tags[t] = true
							if t == "Deprecated" or t == "Hidden" or t == "NotScriptable" then bad = true end
						end
					end
					local sec = m.Security
					local rd = (type(sec) == "table") and sec.Read or sec
					local wr = (type(sec) == "table") and sec.Write or sec
					if (not bad) and rd == "None" then
						local ro = (tags.ReadOnly or wr ~= "None") and 1 or 0
						list[#list + 1] = {m.Name, m.Category or "Other", m.ValueType.Name, m.ValueType.Category:sub(1, 1), ro}
					end
				end
			end
			comp[cls.Name] = {s = cls.Superclass, p = list}
		end
	end)
	dump = nil
	if not okProc or comp.Instance == nil then return nil end
	if hasFs then
		pcall(function()
			if makefolder and not (isfolder and isfolder(CACHE_DIR)) then makefolder(CACHE_DIR) end
			writefile(CACHE_FILE, HttpService:JSONEncode(comp))
		end)
	end
	return comp, true
end

---------------- Explorer: สร้างต้นไม้ / ค้นหา ----------------
-- ตัวแปร local เกิน 200 ในไฟล์เดียวไม่ได้ (Luau) เลยห่อส่วนกลางไว้ในฟังก์ชัน แล้วประกาศตัวที่ใช้ข้างนอกไว้ก่อนตรงนี้
-- Luau allows max 200 locals per function, so the middle part is wrapped in a function; names used outside are forward-declared here.
local pathOf, modal, closeModal, openModal, EXPORT_DIR, actions, placeDockNow, isTap
-- ความเร็ว Export (ตั้งค่าได้): ใช้ทั้งจากปุ่ม Export และเมนู Tools / export speed setting, shared by the Export button and the Tools menu
local function speedLabel()
	local s = genv.X2ZU_SET.speed
	if s == "turbo" then return T("speedTurbo") end
	return s == "fast" and T("speedFast") or (s == "slow" and T("speedSlow") or T("speedMed"))
end
local function doSpeedPick()
	local cur = genv.X2ZU_SET.speed or "med"
	openPicker(T("speedTitle"), {
		{label = T("speedTurbo"), value = "turbo"},
		{label = T("speedFast"), value = "fast"},
		{label = T("speedMed"), value = "med"},
		{label = T("speedSlow"), value = "slow"},
	}, cur, function(opt)
		genv.X2ZU_SET_SAVE("speed", opt.value)
		toast(string.format(T("speedSet"), speedLabel()))
	end)
end
;(function()
local SERVICE_ORDER = {Workspace = 1, Players = 2, Lighting = 3, ReplicatedFirst = 4, ReplicatedStorage = 5, StarterGui = 6, StarterPack = 7, StarterPlayer = 8}
local function sortedChildren(inst)
	local c = sortCache[inst]
	if c then return c end
	c = inst:GetChildren()
	if inst == game then
		table.sort(c, function(a, b)
			local oa, ob = SERVICE_ORDER[a.ClassName] or 50, SERVICE_ORDER[b.ClassName] or 50
			if oa ~= ob then return oa < ob end
			return a.Name:lower() < b.Name:lower()
		end)
	else
		table.sort(c, function(a, b)
			local na, nb = a.Name:lower(), b.Name:lower()
			if na ~= nb then return na < nb end
			return a.ClassName < b.ClassName
		end)
	end
	sortCache[inst] = c
	return c
end

function rebuildFlat()
	local list, index = {}, {}
	local function add(inst, depth)
		local n = #list + 1
		list[n] = {inst = inst, depth = depth}
		index[inst] = n
		if expanded[inst] then
			local kids = sortedChildren(inst)
			for i = 1, #kids do add(kids[i], depth + 1) end
		end
	end
	local roots = sortedChildren(game)
	for i = 1, #roots do add(roots[i], 0) end
	flat, flatIndex = list, index
	if not searchResults then treeList:SetItems(flat) end
end

local function parseSearch(text)
	local checks = {}
	for token in text:gmatch("[^|]+") do
		token = token:match("^%s*(.-)%s*$")
		if token ~= "" then
			local key, val = token:match("^(%a+):%s*(.+)$")
			key = key and key:lower()
			if key == "class" then
				local v = val:lower()
				checks[#checks + 1] = function(o) return o.ClassName:lower() == v end
			elseif key == "isa" then
				checks[#checks + 1] = function(o)
					local ok, r = pcall(o.IsA, o, val)
					return ok and r
				end
			elseif key == "prop" or key == "attr" then
				-- prop:Material=Slate | prop:Transparency>0.5 | attr:Ore=Iron | attr:Ore (แค่มีค่านี้) / attr:Ore alone = just exists
				-- เทียบตัวเลขด้วย = > < ส่วนค่าอื่นเทียบเป็นข้อความ (ไม่สนตัวพิมพ์ใหญ่เล็ก, Enum เทียบชื่อท้ายได้)
				-- numbers compare with = > <, everything else compares as text (case-insensitive, Enum matches its last name)
				local name, op, rhs = val:match("^([%w_]+)%s*([=<>])%s*(.+)$")
				if not name then name = val:match("^([%w_]+)$") end
				if name then
					local isAttr = (key == "attr")
					local want = rhs and rhs:lower()
					local wantNum = rhs and tonumber(rhs)
					checks[#checks + 1] = function(o)
						local ok, v
						if isAttr then ok, v = pcall(o.GetAttribute, o, name) else ok, v = pcall(function() return o[name] end) end
						if not ok or v == nil then return false end
						if not op then return true end
						if type(v) == "number" and wantNum then
							if op == "=" then return math.abs(v - wantNum) < 1e-6 end
							if op == ">" then return v > wantNum end
							return v < wantNum
						end
						if op ~= "=" then return false end
						local okF, txt = pcall(fmt, v)
						if okF and tostring(txt):lower() == want then return true end
						local s2 = tostring(v):lower()
						return s2 == want or s2:match("([^%.]+)$") == want
					end
				end
			elseif key == "regex" or key == "re" then
				checks[#checks + 1] = function(o)
					local ok, r = pcall(string.find, o.Name, val)
					return ok and r ~= nil
				end
			else
				local v = token:lower()
				checks[#checks + 1] = function(o) return o.Name:lower():find(v, 1, true) ~= nil end
			end
		end
	end
	return checks
end

local searchToken = 0
local function setEmpty(key)
	emptyKey = key
	emptyExp.Text = key and T(key) or ""
	emptyExp.Visible = key ~= nil
end
local function runSearch(text)
	searchToken = searchToken + 1
	local my = searchToken
	if text == "" then
		searchResults = nil
		setEmpty(nil)
		treeList:SetItems(flat)
		return
	end
	local checks = parseSearch(text)
	setEmpty("searching")
	task.spawn(function()
		local results = {}
		local ok, desc = pcall(function() return game:GetDescendants() end)
		if not ok then return end
		for i = 1, #desc do
			if my ~= searchToken then return end
			local d = desc[i]
			for c = 1, #checks do
				if checks[c](d) then
					if not d:IsDescendantOf(gui) then results[#results + 1] = {inst = d, depth = 0} end
					break
				end
			end
			if #results >= 600 then break end
			if i % 2500 == 0 then task.wait() end
		end
		if my ~= searchToken then return end
		searchResults = results
		treeList:SetItems(results)
		setEmpty(#results == 0 and "noResult" or nil)
	end)
end

local searchTick = 0
searchBox:GetPropertyChangedSignal("Text"):Connect(function()
	clearSearch.Visible = searchBox.Text ~= ""
	searchTick = searchTick + 1
	local my = searchTick
	task.delay(0.35, function()
		if my == searchTick then runSearch(searchBox.Text) end
	end)
end)
clearSearch.Activated:Connect(function() searchBox.Text = "" end)

-- กางต้นไม้ไปหาชิ้นนั้น แล้วเลื่อนมาให้เห็น
local function reveal(inst)
	if searchBox.Text ~= "" then
		searchBox.Text = ""
		searchTick = searchTick + 1
		runSearch("")
	end
	local par = inst.Parent
	while par and par ~= game do
		expanded[par] = true
		par = par.Parent
	end
	rebuildFlat()
	local idx = flatIndex[inst]
	if idx then treeList:ScrollTo(idx, true) end
end

function toggleExpand(inst)
	if searchResults then return end
	expanded[inst] = not expanded[inst] or nil
	for _, r in ipairs(treeList.pool) do
		if r.node and r.node.inst == inst then
			tween(r.arrow, 0.15, {Rotation = expanded[inst] and 90 or 0})
		end
	end
	rebuildFlat()
end

function onTreeTap(node)
	local inst = node.inst
	if inst == selected then
		-- แตะชิ้นที่เลือกอยู่อีกครั้ง = กาง/พับ
		if (not searchResults) and inst:FindFirstChildWhichIsA("Instance") then toggleExpand(inst) end
	else
		setSelected(inst, false, false)
	end
end

---------------- เลือกชิ้นงาน ----------------
function pathOf(inst)
	local dead = genv.X2ZU_DEAD[inst]
	if dead then return "nil --[==[deleted: " .. dead.path .. "]==]" end -- ถูกลบแล้ว เดินขึ้น game ไม่ได้ / deleted, cannot walk up to game
	local chain = {}
	local cur = inst
	while cur and cur ~= game do
		table.insert(chain, 1, cur)
		cur = cur.Parent
	end
	if #chain == 0 then return "game" end
	local reserved = {["and"] = 1, ["break"] = 1, ["do"] = 1, ["else"] = 1, ["elseif"] = 1, ["end"] = 1, ["false"] = 1, ["for"] = 1,
		["function"] = 1, ["if"] = 1, ["in"] = 1, ["local"] = 1, ["nil"] = 1, ["not"] = 1, ["or"] = 1, ["repeat"] = 1,
		["return"] = 1, ["then"] = 1, ["true"] = 1, ["until"] = 1, ["while"] = 1}
	local s
	local okSvc = pcall(function() return game:GetService(chain[1].ClassName) end)
	if okSvc then
		s = 'game:GetService("' .. chain[1].ClassName .. '")'
	else
		s = "game[" .. string.format("%q", chain[1].Name) .. "]"
	end
	for i = 2, #chain do
		local n = chain[i].Name
		local parent = chain[i].Parent
		local count, idx = 0, 0
		if parent then
			local kids = parent:GetChildren()
			for j = 1, #kids do
				if kids[j].Name == n then count = count + 1 end
				if kids[j] == chain[i] then idx = j end
			end
		end
		if count > 1 then
			-- ชื่อซ้ำในแม่เดียวกัน: ระบุตำแหน่งให้ชัด
			s = s .. ":GetChildren()[" .. idx .. "]"
		elseif n:match("^[%a_][%w_]*$") and not reserved[n] then
			s = s .. "." .. n
		else
			s = s .. "[" .. string.format("%q", n) .. "]"
		end
	end
	return s
end

function updateHeader()
	propsPathBtn.Visible = selected ~= nil
	propsAttrBtn.Visible = selected ~= nil
	if not selected then
		propsName.Text = T("nosel")
		propsSub.Text = ""
	elseif #selOrder > 1 then
		propsName.Text = selected.Name
		propsSub.Text = string.format(T("selectedN"), #selOrder) .. "  -  " .. selected.ClassName
	else
		propsName.Text = selected.Name
		local dead = genv.X2ZU_DEAD[selected]
		if dead then
			propsSub.Text = T("gone") .. " " .. dead.t .. "  -  " .. dead.path
		else
			propsSub.Text = selected.ClassName .. "  -  " .. selected:GetFullName()
		end
	end
	local d2 = selected and genv.X2ZU_DEAD[selected]
	propsSub.TextColor3 = d2 and Color3.fromRGB(235, 110, 110) or C.sub -- แดง = ถูกลบแล้ว / red = deleted
end

-- tween ตอนเลือก: กรอบวิ่งเข้าหาชิ้นงาน + หัว Properties กะพริบเบาๆ
local function playSelectFx()
	if not selected then return end
	box.LineThickness = 0.12
	box.SurfaceTransparency = 1
	box.Color3 = Color3.fromRGB(130, 210, 255)
	tween(box, 0.35, {LineThickness = 0.06, SurfaceTransparency = 0.85, Color3 = C.accent}, Enum.EasingStyle.Quint)
	tween(propsHead, 0.25, {BackgroundColor3 = C.hover})
	task.delay(0.25, function() tween(propsHead, 0.45, {BackgroundColor3 = C.panel}) end)
end

-- inst = ชิ้นที่เลือก, doReveal = กางต้นไม้ไปหา, toProps = (โหมดแท็บ) สลับไปแท็บ Properties
function setSelected(inst, doReveal, toProps)
	if ancestryConn then ancestryConn:Disconnect() ancestryConn = nil end
	selClear()
	if inst then selAdd(inst) end
	selected = inst
	if inst and genv.X2ZU_HIST_PUSH then genv.X2ZU_HIST_PUSH(inst) end -- ประวัติการเลือก (ย้อน/ไปข้างหน้า) / selection history
	box.Adornee = nil -- ล้างของเก่าก่อน (ถ้าตั้งใหม่ไม่ได้ เช่น GuiObject กรอบ 3D จะได้ไม่ค้างที่ชิ้นเดิม) / clear first so a stale box does not stay on the old item
	pcall(function() box.Adornee = inst end) -- ชิ้นที่ไม่มีตำแหน่ง (เช่น Folder) จะไม่มีกรอบ
	if inst then
		-- เดิม: เกมลบชิ้นที่เลือก = ล้างการเลือกทันที แผง Properties ว่างกลางคัน
		-- ตอนนี้: ค้างชิ้นนั้นไว้ (instance ที่ Destroy แล้วยังอ่านค่าล่าสุดได้) ใส่ป้าย "ถูกลบแล้ว" + จดลงล็อก
		-- Before: the game deleting the selected item cleared the selection and emptied Properties mid-look.
		-- Now: keep it (a destroyed instance still holds its last values), show a "Deleted" tag, and write it to the log.
		local lastPath = inst:GetFullName()
		ancestryConn = inst.AncestryChanged:Connect(function()
			if inst:IsDescendantOf(game) then
				genv.X2ZU_DEAD[inst] = nil -- ถูกย้ายที่/ใส่กลับมา / moved or put back
				lastPath = inst:GetFullName()
				if selected == inst then updateHeader() end
			elseif not genv.X2ZU_DEAD[inst] then
				genv.X2ZU_DEAD[inst] = {t = os.date("%H:%M:%S"), path = lastPath}
				if genv.X2ZU_DEX_LOG then pcall(genv.X2ZU_DEX_LOG, string.format(T("goneLog"), lastPath, inst.ClassName)) end
				if selected == inst then
					box.Adornee = nil
					updateHeader()
					toast(T("goneToast"))
				end
			end
		end)
	end
	updateHeader()
	buildPropItems(false)
	tween(propList.frame, 0.2, {CanvasPosition = Vector2.new(0, 0)}, Enum.EasingStyle.Quad)
	treeList:Invalidate()
	if inst then playSelectFx() end
	if inst and doReveal then reveal(inst) end
	if inst and toProps and mode == "tabs" then setTab("props", true) end
	-- ปุ่มคำสั่งจางลงเมื่อไม่ได้เลือกอะไร
	genv.X2ZU_DEX_SEL = inst ~= nil
end

-- เพิ่ม/ลดชิ้นออกจากการเลือกหลายชิ้น (กดค้าง หรือ Ctrl+คลิก)
toggleSelect = function(inst)
	if selHas(inst) then
		if #selOrder <= 1 then setSelected(nil, false, false) return end
		selRemove(inst)
		if selected == inst then selected = selOrder[#selOrder] end
	else
		selAdd(inst)
		selected = inst
	end
	updateHeader()
	buildPropItems(false)
	treeList:Invalidate()
	if selected then playSelectFx() end
end

---------------- Modal (เลือกค่า / ยืนยัน) ----------------
modal = mk("Frame", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Visible = false, Active = true, ZIndex = 40}, dock)
local modalBg = mk("TextButton", {Size = UDim2.new(1, 0, 1, 0), BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, Text = "", AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 40}, modal)
local card = mk("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.new(0, 260, 0, 160), BackgroundColor3 = C.bg, BorderSizePixel = 0, Active = true, ZIndex = 41}, modal)
corner(card, 12)
stroke(card, C.border, 1, 0)
local cardScale = Instance.new("UIScale")
cardScale.Parent = card
local modalToken = 0
function closeModal()
	modalToken = modalToken + 1
	local my = modalToken
	tween(modalBg, 0.15, {BackgroundTransparency = 1})
	tween(cardScale, 0.15, {Scale = 0.92})
	task.delay(0.16, function()
		if my == modalToken then modal.Visible = false end
	end)
end
function openModal(w, h, builder)
	modalToken = modalToken + 1
	for _, ch in ipairs(card:GetChildren()) do
		if not (ch:IsA("UICorner") or ch:IsA("UIStroke") or ch:IsA("UIScale")) then ch:Destroy() end
	end
	card.Size = UDim2.new(0, w, 0, h)
	builder(card)
	modal.Visible = true
	modalBg.BackgroundTransparency = 1
	cardScale.Scale = 0.92
	tween(modalBg, 0.18, {BackgroundTransparency = 0.45})
	tween(cardScale, 0.22, {Scale = 1}, Enum.EasingStyle.Back)
end
modalBg.Activated:Connect(closeModal)

function openPicker(title, opts, current, onPick)
	local h = math.min(320, dock.AbsoluteSize.Y - 60)
	openModal(math.min(280, dockW - 30), math.max(160, h), function(c)
		mk("TextLabel", {Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -28, 0, 28), BackgroundTransparency = 1, Text = title, Font = FONT_B, TextSize = 14,
			TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42}, c)
		local sf = mk("ScrollingFrame", {Position = UDim2.new(0, 6, 0, 40), Size = UDim2.new(1, -12, 1, -48), BackgroundTransparency = 1, BorderSizePixel = 0,
			ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, #opts * 34), ZIndex = 42}, c)
		for i, opt in ipairs(opts) do
			local isCur = (opt.value == current)
			local b = mk("TextButton", {Position = UDim2.new(0, 0, 0, (i - 1) * 34), Size = UDim2.new(1, -4, 0, 32), BackgroundColor3 = isCur and C.accent or C.panel,
				BackgroundTransparency = isCur and 0.6 or 0.4, Text = opt.label, Font = FONT, TextSize = 13, TextColor3 = C.text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 43}, sf)
			corner(b, 8)
			b.Activated:Connect(function()
				closeModal()
				onPick(opt)
			end)
		end
	end)
end

function openConfirm(message, yesKey, onYes)
	openModal(math.min(270, dockW - 30), 170, function(c)
		mk("TextLabel", {Position = UDim2.new(0, 16, 0, 14), Size = UDim2.new(1, -32, 1, -74), BackgroundTransparency = 1, Text = message, Font = FONT, TextSize = 14,
			TextColor3 = C.text, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 42}, c)
		local no = mk("TextButton", {Position = UDim2.new(0, 14, 1, -52), Size = UDim2.new(0.5, -20, 0, 38), BackgroundColor3 = C.hover, Text = T("no"), Font = FONT_B,
			TextSize = 13, TextColor3 = C.text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 42}, c)
		corner(no, 10)
		local yes = mk("TextButton", {Position = UDim2.new(0.5, 6, 1, -52), Size = UDim2.new(0.5, -20, 0, 38), BackgroundColor3 = C.danger, Text = T(yesKey), Font = FONT_B,
			TextSize = 13, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 42}, c)
		corner(yes, 10)
		no.Activated:Connect(closeModal)
		yes.Activated:Connect(function()
			closeModal()
			onYes()
		end)
	end)
end

---------------- Toast (แจ้งเตือนสั้นๆ) ----------------
local toastL = mk("TextLabel", {
	AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, HEADER + 8), Size = UDim2.new(0, 0, 0, 30),
	AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.header, BackgroundTransparency = 1, TextTransparency = 1,
	Font = FONT, TextSize = 13, TextColor3 = C.text, Text = "", BorderSizePixel = 0, ZIndex = 60,
}, dock)
corner(toastL, 15)
pad(toastL, 16)
local toastStroke = stroke(toastL, C.accent, 1, 1)
local toastToken = 0
function toast(msg)
	toastToken = toastToken + 1
	local my = toastToken
	toastL.Text = msg
	tween(toastL, 0.18, {BackgroundTransparency = 0.05, TextTransparency = 0})
	tween(toastStroke, 0.18, {Transparency = 0.3})
	task.delay(1.8, function()
		if my == toastToken then
			tween(toastL, 0.3, {BackgroundTransparency = 1, TextTransparency = 1})
			tween(toastStroke, 0.3, {Transparency = 1})
		end
	end)
end

---------------- คำสั่ง (ปุ่มด้านล่าง) ----------------
local function needSel()
	if not selected then toast(T("needSel")) return nil end
	return selected
end

local function sizeOf(t)
	if t:IsA("Model") then return t:GetExtentsSize() end
	return t.Size
end

local function tpToSelected()
	local t = needSel()
	if not t then return end
	if not t:IsA("PVInstance") then toast(T("noPV")) return end
	local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if not root then toast(T("noChar")) return end
	local top = t:GetPivot().Position + Vector3.new(0, sizeOf(t).Y / 2 + 3, 0) -- ยืนเหนือชิ้นที่เลือก 3 studs
	root.CFrame = CFrame.new(top)
	root.AssemblyLinearVelocity = Vector3.zero
	toast(T("tpDone"))
end

-- บินไปหาชิ้นที่เลือกแบบนุ่มๆ (แทนวาร์ปทันที): เลื่อน CFrame ทุกเฟรม + easing + ล็อกความเร็วเป็น 0
-- ไม่ใช้ TweenService กับตัวละครตรงๆ เพราะฟิสิกส์ (แรงโน้มถ่วง) จะสู้จนภาพกระตุก
-- Smooth fly to the selected item (instead of an instant TP): move CFrame every frame with easing, velocity zeroed.
-- TweenService on the character itself is avoided because physics (gravity) fights it and jitters.
-- ห่อด้วย function ที่เรียกทันที: local ข้างในอยู่ในโควต้าของ function นี้ ไม่นับรวมกับ local ระดับบนสุด (จำกัด 200)
-- (do...end ธรรมดายังนับรวมอยู่ เพราะ local ด้านนอกยังไม่หมดอายุ เลยเคยทำให้คอมไพล์ไม่ผ่าน)
-- wrapped in an immediately-called function: its locals use their own 200 quota, not the main chunk's.
-- (a plain do...end still counts toward the main chunk because the outer locals are still alive, which broke compilation)
;(function()
local TWEEN_SPEED = 80 -- studs/วินาที แก้ได้ / studs per second, edit here
local tweenConn = nil
local function cancelTween()
	if tweenConn then tweenConn:Disconnect() tweenConn = nil end
	local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = false end
end
local function tweenToSelected()
	local t = needSel()
	if not t then return end
	if not t:IsA("PVInstance") then toast(T("noPV")) return end
	local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
	if not root then toast(T("noChar")) return end
	cancelTween() -- กดใหม่ = ยกเลิกเที่ยวเก่า / pressing again cancels the previous flight
	local startPos = root.Position
	local goal = t:GetPivot().Position + Vector3.new(0, sizeOf(t).Y / 2 + 3, 0) -- ยืนเหนือชิ้นที่เลือก 3 studs (เหมือนปุ่มวาร์ป)
	local duration = math.clamp((goal - startPos).Magnitude / TWEEN_SPEED, 0.4, 10)
	local hum = LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	if hum then hum.PlatformStand = true end
	toast(T("tweening"))
	local elapsed = 0
	tweenConn = RunService.Heartbeat:Connect(function(dt)
		local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if not r then cancelTween() return end
		elapsed = elapsed + dt
		local a = math.clamp(elapsed / duration, 0, 1)
		local e = TweenService:GetValue(a, Enum.EasingStyle.Quad, Enum.EasingDirection.InOut)
		r.CFrame = CFrame.new(startPos:Lerp(goal, e)) * r.CFrame.Rotation
		r.AssemblyLinearVelocity = Vector3.zero
		r.AssemblyAngularVelocity = Vector3.zero
		if a >= 1 then
			cancelTween()
			toast(T("tweenDone"))
		end
	end)
end
quickBtn(5, "tween", C.tpBtn).Activated:Connect(tweenToSelected)
conns[#conns + 1] = {Disconnect = cancelTween} -- ให้ cleanup ตอนปิด/รันซ้ำ เรียก cancelTween ให้เอง / cleanup calls cancelTween on close or re-run
end)()

local function cloneSelected()
	if #selOrder == 0 then toast(T("needSel")) return end
	local first
	for _, t in ipairs(selOrder) do
		local ok, c = pcall(function() return t:Clone() end)
		if ok and c then
			if t:IsA("PVInstance") then
				pcall(function() c:PivotTo(t:GetPivot() + Vector3.new(sizeOf(t).X + 1, 0, 0)) end)
			end
			c.Parent = t.Parent
			sortCache[t.Parent] = nil
			first = c
		end
	end
	if first then
		setSelected(first, true, false)
		toast(T("cloned"))
	else
		toast(T("cloneFail"))
	end
end

-- คัดลอกข้อความ: ลองทุกฟังก์ชันคลิปบอร์ดที่ executor มี
copyText = function(text)
	if type(setclipboard) == "function" then pcall(setclipboard, text) return true end
	if type(writeclipboard) == "function" then pcall(writeclipboard, text) return true end
	if type(toclipboard) == "function" then pcall(toclipboard, text) return true end
	return false
end

copyPath = function(target)
	local list = target and {target} or selOrder
	if #list == 0 then toast(T("needSel")) return end
	local parts = {}
	for _, t in ipairs(list) do parts[#parts + 1] = pathOf(t) end
	if copyText(table.concat(parts, "\n")) then
		toast(T("copied"))
	else
		toast(T("noClip"))
	end
end
propsPathBtn.Activated:Connect(function() copyPath() end)

-- Attribute: เดาชนิดค่าจากข้อความ (bool / number / string)
parseAttr = function(text)
	local low = text:lower()
	if low == "true" then return true end
	if low == "false" then return false end
	local n = tonumber(text)
	if n then return n end
	return text
end

local function addAttr()
	local inst = needSel()
	if not inst then return end
	openModal(math.min(280, dockW - 30), 210, function(c)
		mk("TextLabel", {Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(1, -28, 0, 22), BackgroundTransparency = 1, Text = T("addAttr"),
			Font = FONT_B, TextSize = 14, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42}, c)
		local nameBox = mk("TextBox", {Position = UDim2.new(0, 14, 0, 38), Size = UDim2.new(1, -28, 0, 34), BackgroundColor3 = C.panel,
			BorderSizePixel = 0, Font = FONT, TextSize = 13, TextColor3 = C.text, Text = "", PlaceholderText = T("attrName"),
			PlaceholderColor3 = C.sub, ClearTextOnFocus = false, ZIndex = 42}, c)
		corner(nameBox, 8)
		pad(nameBox, 8, 8)
		local valBox = mk("TextBox", {Position = UDim2.new(0, 14, 0, 80), Size = UDim2.new(1, -28, 0, 34), BackgroundColor3 = C.panel,
			BorderSizePixel = 0, Font = FONT, TextSize = 13, TextColor3 = C.text, Text = "", PlaceholderText = T("attrValue"),
			PlaceholderColor3 = C.sub, ClearTextOnFocus = false, ZIndex = 42}, c)
		corner(valBox, 8)
		pad(valBox, 8, 8)
		local saveB = mk("TextButton", {Position = UDim2.new(0, 14, 1, -52), Size = UDim2.new(1, -28, 0, 38), BackgroundColor3 = C.accent,
			Text = T("save"), Font = FONT_B, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 42}, c)
		corner(saveB, 10)
		saveB.Activated:Connect(function()
			local n = nameBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
			if n == "" then return end
			pcall(function() inst:SetAttribute(n, parseAttr(valBox.Text)) end)
			closeModal()
			buildPropItems(false)
		end)
	end)
end

-- ปุ่มลัดของชิ้นที่เลือก
local function eachSel(fn)
	for _, t in ipairs(selOrder) do pcall(fn, t) end
end
local function anchorSelected()
	if #selOrder == 0 then toast(T("needSel")) return end
	eachSel(function(t)
		if t:IsA("BasePart") then
			t.Anchored = not t.Anchored
		elseif t:IsA("Model") then
			for _, d in ipairs(t:GetDescendants()) do if d:IsA("BasePart") then d.Anchored = not d.Anchored end end
		end
	end)
	buildPropItems(true)
end
local function freezeSelected()
	if #selOrder == 0 then toast(T("needSel")) return end
	eachSel(function(t)
		if t:IsA("BasePart") then
			t.Anchored = true
			pcall(function() t.AssemblyLinearVelocity = Vector3.zero t.AssemblyAngularVelocity = Vector3.zero end)
		elseif t:IsA("Model") then
			for _, d in ipairs(t:GetDescendants()) do
				if d:IsA("BasePart") then
					d.Anchored = true
					pcall(function() d.AssemblyLinearVelocity = Vector3.zero end)
				end
			end
		end
	end)
	buildPropItems(true)
end
local function transSelected()
	if #selOrder == 0 then toast(T("needSel")) return end
	eachSel(function(t)
		if t:IsA("BasePart") then
			local v = t.Transparency
			t.Transparency = (v < 0.05) and 0.5 or ((v < 0.55) and 1 or 0)
		elseif t:IsA("Model") then
			for _, d in ipairs(t:GetDescendants()) do if d:IsA("BasePart") then d.Transparency = 0.5 end end
		end
	end)
	buildPropItems(true)
end
local function focusSelected()
	local t = needSel()
	if not t then return end
	local cam = workspace.CurrentCamera
	if not cam then return end
	local pos, size
	if t:IsA("Model") then
		pos, size = t:GetPivot().Position, t:GetExtentsSize()
	elseif t:IsA("BasePart") then
		pos, size = t.Position, t.Size
	else
		toast(T("noPV")) return
	end
	local dist = math.max(size.Magnitude, 6) * 1.6
	cam.CFrame = CFrame.lookAt(pos + Vector3.new(1, 0.7, 1).Unit * dist, pos)
	toast(T("focused"))
end

quickAnchor.Activated:Connect(anchorSelected)
quickTrp.Activated:Connect(transSelected)
quickFreeze.Activated:Connect(freezeSelected)
quickFocus.Activated:Connect(focusSelected)
propsAttrBtn.Activated:Connect(addAttr)

---------------- Export ต้นไม้ (2 แบบ) ----------------
-- แบบ 1: ชื่ออย่างเดียว   แบบ 2: ชื่อ + [ClassName] + property ของแต่ละชิ้น
-- เริ่มจากชิ้นที่เลือก ถ้าไม่ได้เลือกจะเริ่มจาก game
---------------- Export ต้นไม้ / สคริปต์ (เขียนไฟล์ลงโฟลเดอร์ MiniDex) ----------------
-- วนทีละนิดแล้ว task.wait() เพื่อไม่ให้จอค้าง
-- ความเร็ว export (ตั้งค่าได้จาก Tools > ความเร็ว Export): งบเวลา (ms) ที่ทำงานต่อเนื่องก่อน yield หนึ่งเฟรม
-- export speed setting: how many ms of work to do before yielding one frame (fast = more work per frame, lower FPS; slow = smoother)
local SPEED_BUDGET = {turbo = 40, fast = 12, med = 6, slow = 3}
local function speedBudget()
	local s = genv.X2ZU_SET.speed
	return SPEED_BUDGET[s] or SPEED_BUDGET.med
end
-- จับ os.clock/task.wait ไว้เป็น upvalue: call ผ่าน local ถูกกว่า indexed lookup หลายแสนครั้งต่อ export
-- hoist hot globals: a local call is cheaper than repeated global/index lookup across hundreds of thousands of reads
local clockFn = os.clock
local EXPORT_CANCELLED = {}
local function makeYielder(cancelable)
	local last = clockFn()
	local budget = speedBudget() / 1000
	return function(force)
		if cancelable and genv.X2ZU_CANCEL then error(EXPORT_CANCELLED, 0) end
		local now = clockFn()
		if force or now - last >= budget then
			task.wait()
			last = clockFn()
		end
		if cancelable and genv.X2ZU_CANCEL then error(EXPORT_CANCELLED, 0) end
	end
end
-- อ่าน property ทีละชื่อโดยไม่สร้าง closure ต่อชื่อ (script ใหญ่ = นับแสน closure ที่ทิ้งเปล่า)
-- reads a property without allocating a closure per property (a big game means hundreds of thousands of throwaway closures)
local function readProp(inst, name)
	return inst[name]
end
local function exportNumber(n)
	-- จำนวนเต็มในกรอบ double เขียนสั้นและเป๊ะกว่า %.17g (เร็วกว่า + ไฟล์เล็กลง) / integers round-trip exactly and format cheaper than %.17g
	if n % 1 == 0 and n < 9007199254740992 and n > -9007199254740992 then return string.format("%.1f", n) end
	return string.format("%.17g", n)
end
local function makeExportFormatter()
	local ids, labels, nextId, limited = {}, {}, 0, false
	local function id(inst)
		if not ids[inst] then nextId = nextId + 1 ids[inst] = nextId end
		return ids[inst]
	end
	local function constructor(name, values)
		for i, value in ipairs(values) do values[i] = exportNumber(value) end
		return name .. "(" .. table.concat(values, ", ") .. ")"
	end
	local function format(v)
		local t = typeof(v)
		if v == nil then return "nil"
		elseif t == "number" then return exportNumber(v)
		elseif t == "boolean" then return tostring(v)
		elseif t == "string" then return string.format("%q", v)
		elseif t == "Instance" then
			if not labels[v] then
				local ok, path = pcall(v.GetFullName, v)
				if not ok then limited = true path = v.Name end
				labels[v] = string.format("%q, %q", v.ClassName, path)
			end
			return "InstanceRef(" .. id(v) .. ", " .. labels[v] .. ")"
		elseif t == "Vector3" then return constructor("Vector3.new", {v.X, v.Y, v.Z})
		elseif t == "Vector2" then return constructor("Vector2.new", {v.X, v.Y})
		elseif t == "Color3" then return constructor("Color3.new", {v.R, v.G, v.B})
		elseif t == "CFrame" then return constructor("CFrame.new", {v:GetComponents()})
		elseif t == "UDim2" then return constructor("UDim2.new", {v.X.Scale, v.X.Offset, v.Y.Scale, v.Y.Offset})
		elseif t == "UDim" then return constructor("UDim.new", {v.Scale, v.Offset})
		elseif t == "Rect" then return constructor("Rect.new", {v.Min.X, v.Min.Y, v.Max.X, v.Max.Y})
		elseif t == "NumberRange" then return constructor("NumberRange.new", {v.Min, v.Max})
		elseif t == "BrickColor" then return "BrickColor.new(" .. v.Number .. ")"
		elseif t == "EnumItem" then return tostring(v)
		elseif t == "Ray" then return "Ray.new(" .. format(v.Origin) .. ", " .. format(v.Direction) .. ")"
		elseif t == "NumberSequenceKeypoint" then return constructor("NumberSequenceKeypoint.new", {v.Time, v.Value, v.Envelope})
		elseif t == "ColorSequenceKeypoint" then return "ColorSequenceKeypoint.new(" .. exportNumber(v.Time) .. ", " .. format(v.Value) .. ")"
		elseif t == "NumberSequence" or t == "ColorSequence" then
			local points = {}
			for _, point in ipairs(v.Keypoints) do points[#points + 1] = format(point) end
			return t .. ".new({" .. table.concat(points, ", ") .. "})"
		elseif t == "PhysicalProperties" then
			return constructor("PhysicalProperties.new", {v.Density, v.Friction, v.Elasticity, v.FrictionWeight, v.ElasticityWeight})
		elseif t == "Font" then return "Font.new(" .. string.format("%q", v.Family) .. ", " .. tostring(v.Weight) .. ", " .. tostring(v.Style) .. ")"
		elseif t == "DateTime" then return "DateTime.fromUnixTimestampMillis(" .. exportNumber(v.UnixTimestampMillis) .. ")"
		elseif t == "Axes" or t == "Faces" then
			local values = {}
			local names = t == "Axes" and {"X", "Y", "Z"} or {"Top", "Bottom", "Left", "Right", "Front", "Back"}
			for _, name in ipairs(names) do
				if v[name] then values[#values + 1] = (t == "Axes" and "Enum.Axis." or "Enum.NormalId.") .. name end
			end
			return t .. ".new(" .. table.concat(values, ", ") .. ")"
		end
		limited = true
		return "Unsupported(" .. string.format("%q, %q", t, tostring(v)) .. ")"
	end
	return format, id, function() return limited end
end
local function buildTextTree(mode, progress, roots)
	local withProps = mode == "props"
	local out, nodes, stack = {}, 0, {}
	local maxNodes, maxLines = 200000, 1000000
	local truncated, limited = false, false
	local yield = makeYielder(true)
	local format, id, formatLimited = makeExportFormatter()
	local indents = {}
	for i = #roots, 1, -1 do stack[#stack + 1] = {inst = roots[i], depth = 0} end
	while #stack > 0 do
		yield()
		if nodes >= maxNodes or #out >= maxLines then truncated = true break end
		local node = table.remove(stack)
		local inst, depth = node.inst, node.depth
		if inst ~= gui and not inst:IsDescendantOf(gui) then
			nodes = nodes + 1
			if nodes % 200 == 0 and progress then progress(nodes) end
			local indent = indents[depth]
			if not indent then indent = string.rep("  ", depth) indents[depth] = indent end
			local name = inst == game and "game" or inst.Name
			out[#out + 1] = indent .. string.format("%q", name) .. (withProps and (" [" .. inst.ClassName .. "]") or "")
			if withProps then
				if not API or not API[inst.ClassName] then limited = true end
				out[#out + 1] = indent .. "  ExportId = " .. id(inst)
				for _, p in ipairs(collectProps(inst)) do
					yield()
					if #out >= maxLines then truncated = true break end
					local ok, v = pcall(readProp, inst, p[1])
					local okF, txt = false, "<unreadable>"
					if ok then okF, txt = pcall(format, v) end
					if not okF then limited = true txt = "<unreadable>" end
					out[#out + 1] = indent .. "  ." .. p[1] .. " = " .. txt
				end
				local okA, attrs = pcall(inst.GetAttributes, inst)
				if okA then
					local names = {}
					for key in pairs(attrs) do names[#names + 1] = key end
					table.sort(names)
					for _, key in ipairs(names) do
						yield()
						if #out >= maxLines then truncated = true break end
						out[#out + 1] = indent .. "  @" .. key .. " = " .. format(attrs[key])
					end
				else limited = true end
			end
			if #out >= maxLines then truncated = true break end
			local okK, kids = pcall(inst.GetChildren, inst)
			if not okK then error(tostring(kids), 0) end
			local count = math.max(0, math.min(#kids, maxNodes - nodes - #stack))
			if count < #kids then truncated = true end
			for i = count, 1, -1 do
				yield()
				stack[#stack + 1] = {inst = kids[i], depth = depth + 1}
			end
		end
	end
	if truncated then out[#out + 1] = "... (" .. nodes .. ")" end
	return table.concat(out, "\n"), truncated, limited or formatLimited()
end

-- แปลงค่าเป็นโค้ด Lua ที่เขียนกลับได้
local scriptFormat = makeExportFormatter()
local function lit(v)
	local t = typeof(v)
	if t == "number" and (v ~= v or v == math.huge or v == -math.huge) then return "0" end
	if t == "number" or t == "boolean" or t == "string" or t == "Vector3" or t == "Vector2" or t == "Color3"
		or t == "UDim2" or t == "UDim" or t == "NumberRange" or t == "Rect" or t == "EnumItem" or t == "BrickColor" or t == "CFrame" then
		return scriptFormat(v)
	end
	return nil
end

local SKIP_PROPS = {Orientation = true, Parent = true, ClassName = true}

-- ไฟล์สคริปต์ให้เล็ก: เอาเฉพาะ property ที่จำเป็น + จำกัดต่อชิ้น + ข้ามค่าที่เท่า default
local SCRIPT_MAX_NODES = 20000
local SCRIPT_MAX_PROPS = 12
local SCRIPT_KEEP = {
	-- ชิ้นส่วน 3D
	"CFrame", "Size", "Color", "Material", "Transparency", "Reflectance", "Anchored", "CanCollide", "CanTouch", "CastShadow",
	"Shape", "TextureID", "MeshId", "MeshType", "Scale", "NormalId", "Face",
	-- GUI
	"Visible", "BackgroundColor3", "BackgroundTransparency", "BorderSizePixel", "Position", "AnchorPoint", "ZIndex", "Rotation",
	"ClipsDescendants", "Text", "TextColor3", "TextSize", "Font", "TextScaled", "TextWrapped", "TextXAlignment", "TextYAlignment",
	"RichText", "Image", "ImageColor3", "ImageTransparency", "AutomaticSize",
	-- อื่น ๆ
	"Value", "SoundId", "Volume", "Looped", "Playing", "Brightness", "Range", "Enabled", "Angle",
	"Health", "MaxHealth", "WalkSpeed", "JumpPower", "JumpHeight", "HipHeight",
}

-- ค่า default ของแต่ละ class (ไว้ข้าม property ที่ไม่ได้แก้อะไร)
local DEF_CACHE = {}
local function isDefault(class, pname, v)
	local d = DEF_CACHE[class]
	if d == nil then
		-- อ่านค่า default เข้า map แล้ว Destroy ทิ้ง (เดิมเก็บ instance ค้างไว้ = รั่ว) / cache default values, then destroy the temp instance (old code leaked it)
		local ok, o = pcall(Instance.new, class)
		d = false
		if ok and o then
			d = {}
			for _, p in ipairs(collectProps(o)) do
				if isEditable(p) then
					local okV, dv = pcall(function() return o[p[1]] end)
					if okV then d[p[1]] = dv end
				end
			end
			pcall(function() o:Destroy() end)
		end
		DEF_CACHE[class] = d
	end
	if not d then return false end
	local dv = d[pname]
	if dv == nil then return false end
	local okE, eq = pcall(function() return v == dv end)
	return okE and eq == true
end

-- สคริปต์ Lua ที่สร้างชิ้นงานกลับได้ (โหมดประหยัด)
local function safeDate()
	local ok, d = pcall(function() return os.date("%Y-%m-%d %H:%M:%S") end)
	return (ok and d) or ""
end
local function buildScript(progress, roots)
	local out, nodes, skipped, limited = {}, 0, false, false
	local yield = makeYielder(true)
	local propCache, propAPI = {}, API
	out[1] = "-- MiNiDex export " .. safeDate() .. "\nlocal dest = game:GetService(\"Workspace\")\n"
	out[2] = "local function build(t,p)\n\tlocal o=Instance.new(t.c)\n\to.Name=t.n\n\tfor k,v in pairs(t.p)do pcall(function() o[k]=v end)end\n\to.Parent=p\n\treturn o\nend\nlocal objects = {}\n"
	for _, root in ipairs(roots) do
		yield()
		if nodes >= SCRIPT_MAX_NODES then skipped = true break end
		if root ~= gui and not root:IsDescendantOf(gui) then
			local stack = {{inst = root, parent = "dest"}}
			while #stack > 0 do
				yield()
				local frame = stack[#stack]
				local inst = frame.inst
				if not frame.kids then
					nodes = nodes + 1
					if nodes % 200 == 0 and progress then progress(nodes) end
					if not API or not API[inst.ClassName] then limited = true end
					if propAPI ~= API then propCache, propAPI = {}, API end
					local have = propCache[inst.ClassName]
					if not have then
						have = {}
						for _, p in ipairs(collectProps(inst)) do have[p[1]] = p end
						propCache[inst.ClassName] = have
					end
					local pp, nProps = {}, 0
					for _, pname in ipairs(SCRIPT_KEEP) do
						yield()
						if nProps >= SCRIPT_MAX_PROPS then break end
						local p = have[pname]
						if p and isEditable(p) and not SKIP_PROPS[pname] and not (pname == "Position" and have.CFrame) then
							local ok, v = pcall(readProp, inst, pname)
							if not ok then limited = true
							elseif typeof(v) ~= "Instance" and not isDefault(inst.ClassName, pname, v) then
								local okL, code = pcall(lit, v)
								if okL and code then
									nProps = nProps + 1
									local key = pname:match("^[%a_][%w_]*$") and pname or ("[" .. string.format("%q", pname) .. "]")
									pp[#pp + 1] = key .. "=" .. code
								else limited = true end
							end
						end
					end
					frame.id = nodes
					out[#out + 1] = "objects[" .. nodes .. "] = build({c=" .. string.format("%q", inst.ClassName) .. ",n=" .. string.format("%q", inst.Name) .. ",p={" .. table.concat(pp, ",") .. "}}, " .. frame.parent .. ")\n"
					local okK, kids = pcall(inst.GetChildren, inst)
					if not okK then error(tostring(kids), 0) end
					frame.kids, frame.next = kids, 1
				end
				local child = frame.kids[frame.next]
				if child and nodes < SCRIPT_MAX_NODES then
					frame.next = frame.next + 1
					if child ~= gui and not child:IsDescendantOf(gui) then
						stack[#stack + 1] = {inst = child, parent = "objects[" .. frame.id .. "]"}
					end
				else
					if child then skipped = true end
					table.remove(stack)
				end
			end
		end
	end
	if skipped then out[#out + 1] = "-- truncated at " .. nodes .. " nodes\n" end
	return table.concat(out), skipped, limited
end

EXPORT_DIR = "MiniDex"
local FOLDER_MAX_NODES = 100000
local EXPORT_DEVICE_NAMES = {con = true, prn = true, aux = true, nul = true}
local function sanitizeName(n)
	n = tostring(n):gsub("[^%w_%-%.]", "_"):sub(1, 40):gsub("%.+$", "")
	if n == "" then n = "_" end
	local key = n:lower()
	local stem = key:match("^[^%.]+") or ""
	if EXPORT_DEVICE_NAMES[stem] or stem:match("^com[1-9]$") or stem:match("^lpt[1-9]$")
		or key == "props.txt" or key:match("^props_%d+%.txt$") or key:match("^_props_%d+%.txt$") or key == "_export_status.txt" then
		n = "_" .. n:sub(1, 39)
	end
	return n
end
local function newExportDir()
	return genv.X2ZU_PLACE_DIR(EXPORT_DIR) .. "/Export_" .. HttpService:GenerateGUID(false)
end
local function saveExport(mode, text, roots, sub, roundDir)
	if type(writefile) ~= "function" then return nil end
	local placeBase = roundDir or genv.X2ZU_PLACE_DIR(EXPORT_DIR)
	local placeDir = sub and (placeBase .. "/" .. sanitizeName(sub)) or placeBase
	local yield = makeYielder()
	local current = ""
	for part in placeDir:gmatch("[^/]+") do
		yield()
		if genv.X2ZU_CANCEL then return nil, EXPORT_CANCELLED end
		current = current == "" and part or (current .. "/" .. part)
		local exists = false
		if type(isfolder) == "function" then
			local ok, result = pcall(isfolder, current)
			exists = ok and result == true
			yield()
			if genv.X2ZU_CANCEL then return nil, EXPORT_CANCELLED end
		end
		if not exists then
			if type(makefolder) ~= "function" then return nil, {path = current, message = "makefolder unavailable", text = text} end
			local ok, result = pcall(makefolder, current)
			if not ok or result == false then return nil, {path = current, message = tostring(result), text = text} end
			yield()
			if genv.X2ZU_CANCEL then return nil, EXPORT_CANCELLED end
		end
	end
	local root = roots[1]
	local base = sanitizeName(root == game and "game" or root.Name)
	if #roots > 1 then base = base .. "_and" .. (#roots - 1) .. "more" end
	local suffix = mode == "script" and "_script.lua" or (mode == "props" and "_props.txt" or "_tree.txt")
	local path = placeDir .. "/" .. (mode == "status" and "_export_status.txt" or (base .. suffix))
	yield(#text >= 256 * 1024)
	if genv.X2ZU_CANCEL then return nil, EXPORT_CANCELLED end
	local ok, result = pcall(writefile, path, text)
	if not ok or result == false then return nil, {path = path, message = tostring(result), text = text} end
	yield()
	return path
end
-- ส่งต่อให้ IIFE ภายนอก (ปุ่ม Export UI / Export HTML) เพราะ local ข้าม function อื่นไม่ได้ + หลีกเลี่ยงชนลิมิต 200 local
-- bridges the tree builders to the later IIFE that owns the Export UI / Export HTML buttons (a local cannot cross function scopes)
genv.X2ZU_BUILD_TEXT_TREE = buildTextTree
genv.X2ZU_SAVE_EXPORT = saveExport
local function exportFolders(roots, progress, perInstanceProps, roundDir)
	local stats = {limited = false, nodes = 0}
	if type(makefolder) ~= "function" then
		stats.failure = {path = EXPORT_DIR, message = "makefolder unavailable"}
		return 0, false, 0, stats
	end
	local placeBase = roundDir or newExportDir()
	stats.path = placeBase
	local canWrite = type(writefile) == "function"
	stats.propertiesUnavailable = not canWrite
	local madeDirs, rootNames = {}, {}
	local autoMkdir = false
	local saved, savedProps, nodes, truncated = 0, 0, 0, false
	local yield = makeYielder()
	local propsCache, propsAPI = {}, API
	local format, id, formatLimited = makeExportFormatter()
	local PROPS_CHUNK, PROPS_BYTES = 100, 256 * 1024
	local svcDir, propsBuf, propsPart, propsBytes = placeBase, {}, 1, 0
	local function fail(path, message, text)
		if not stats.failure then stats.failure = {path = path, message = tostring(message), text = text} end
		return false
	end
	local function ensureDir(path)
		if madeDirs[path] then return true end
		local parent = path:match("^(.*)/[^/]+$")
		if parent and not madeDirs[parent] and not ensureDir(parent) then return false end
		yield()
		if genv.X2ZU_CANCEL then return false end
		local exists, checked = false, false
		if type(isfolder) == "function" and not (parent and madeDirs[parent] == "new") then
			local ok, result = pcall(isfolder, path)
			exists, checked = ok and result == true, ok and result == false
			yield()
			if genv.X2ZU_CANCEL then return false end
		end
		if exists then madeDirs[path] = "existing"
		else
			local ok, result = pcall(makefolder, path)
			if not ok or result == false then return fail(path, result) end
			madeDirs[path] = (checked or (parent and madeDirs[parent] == "new")) and "new" or "existing"
		end
		saved = saved + 1
		yield()
		return not genv.X2ZU_CANCEL
	end
	local function write(path, text, isolate)
		if path:sub(1, #placeBase + 1) ~= placeBase .. "/" then return fail(path, "path outside snapshot", text) end
		yield(isolate)
		if genv.X2ZU_CANCEL then return false end
		local ok, result = pcall(writefile, path, text)
		if not ok or result == false then return fail(path, result, text) end
		yield()
		return not genv.X2ZU_CANCEL
	end
	local function writeText(dir, text, aggregate)
		local part = 1
		for offset = 1, #text, PROPS_BYTES do
			local name = aggregate and ("_props_" .. string.format("%04d", propsPart) .. ".txt")
				or (part == 1 and "props.txt" or ("props_" .. string.format("%04d", part) .. ".txt"))
			local path = dir .. "/" .. name
			if not write(path, text:sub(offset, offset + PROPS_BYTES - 1), aggregate or #text > PROPS_BYTES) then
				if stats.failure then stats.failure.text = text:sub(offset) end
				return false
			end
			savedProps = savedProps + 1
			if aggregate then propsPart = propsPart + 1 end
			part = part + 1
		end
		return true
	end
	local function flushProps()
		if #propsBuf == 0 then return true end
		if not writeText(svcDir, table.concat(propsBuf, "\n"), true) then return false end
		propsBuf, propsBytes = {}, 0
		return true
	end
	local function visit(frame)
		local inst, usedNames = frame.inst, frame.names
		local base = sanitizeName(inst.Name)
		local key = base:lower()
		local fname, i = base, usedNames[key] or 2
		while usedNames[fname:lower()] do
			fname = base .. "_" .. i
			i = i + 1
			yield()
			if genv.X2ZU_CANCEL then return false end
		end
		usedNames[key], usedNames[fname:lower()] = i, 2
		local folder = frame.dir .. "/" .. fname
		-- เมื่อ writefile สร้างโฟลเดอร์เองได้ การเขียน props.txt ข้างล่างจะสร้างโฟลเดอร์ไปด้วย = ไม่ต้องเสีย makefolder + isfolder ต่อชิ้นงาน
		-- with implicit mkdir the properties write below creates this directory, so the per-instance makefolder/isfolder crossings are skipped
		local lazyDir = autoMkdir and perInstanceProps
		if not lazyDir and not ensureDir(folder) then return false end
		if frame.root then svcDir = folder end
		if canWrite then
			if not API or not API[inst.ClassName] then stats.limited = true end
			local lines = {"[" .. inst.ClassName .. "] " .. string.format("%q", inst.Name), "ExportId = " .. id(inst), "Properties API = " .. (API and (API[inst.ClassName] and "FULL" or "UNKNOWN_CLASS") or "FALLBACK")}
			if propsAPI ~= API then propsCache, propsAPI = {}, API end
			local props = propsCache[inst.ClassName]
			if not props then props = collectProps(inst) propsCache[inst.ClassName] = props end
			for _, p in ipairs(props) do
				yield()
				if genv.X2ZU_CANCEL then return false end
				local ok, v = pcall(readProp, inst, p[1])
				local okF, text = false, "<unreadable>"
				if ok then okF, text = pcall(format, v) end
				if not okF then stats.limited = true text = "<unreadable>" end
				lines[#lines + 1] = p[1] .. " = " .. text
			end
			local okA, attrs = pcall(inst.GetAttributes, inst)
			if okA then
				local names = {}
				for name in pairs(attrs) do names[#names + 1] = name end
				table.sort(names)
				for _, name in ipairs(names) do
					yield()
					if genv.X2ZU_CANCEL then return false end
					local okF, text = pcall(format, attrs[name])
					if not okF then stats.limited = true text = "<unreadable>" end
					lines[#lines + 1] = "@" .. name .. " = " .. text
				end
			else stats.limited = true lines[#lines + 1] = "Attributes = <unreadable>" end
			local text = table.concat(lines, "\n")
			if perInstanceProps then
				if not writeText(folder, text, false) then
					if not (lazyDir and not genv.X2ZU_CANCEL and not stats.failure) then return false end
					-- executor ไม่สร้างโฟลเดอร์ให้ path นี้จริง: กลับไปใช้ makefolder แล้วเขียนซ้ำก่อนยอมแพ้ / implicit mkdir lied about this path, fall back and retry once
					stats.failure, madeDirs[folder], autoMkdir = nil, nil, false
					if not ensureDir(folder) then return false end
					if not writeText(folder, text, false) then return false end
				end
				if lazyDir then saved = saved + 1 end
			else
				if propsBytes + #text + 2 > PROPS_BYTES and not flushProps() then return false end
				propsBuf[#propsBuf + 1], propsBuf[#propsBuf + 2] = text, ""
				propsBytes = propsBytes + #text + 2
				if (#propsBuf >= PROPS_CHUNK * 2 or propsBytes >= PROPS_BYTES) and not flushProps() then return false end
			end
		end
		local okK, kids = pcall(inst.GetChildren, inst)
		if not okK then return fail(folder, kids) end
		frame.folder, frame.kids, frame.next, frame.childNames = folder, kids, 1, {}
		return true
	end
	if canWrite and not genv.X2ZU_CANCEL then
		-- ทดสอบครั้งเดียวต่อรอบ: ถ้า writefile สร้างโฟลเดอร์ให้เองได้ ก็ไม่ต้องเรียก makefolder ต่อชิ้นงาน (ลด syscall ครึ่งหนึ่งของโหมด folder+props)
		-- probe once per round: when writefile creates missing parents, the per-instance makefolder crossing is pure overhead
		yield(true)
		if genv.X2ZU_CANCEL then return saved, false, savedProps, stats end
		local ok, result = pcall(writefile, placeBase .. "/_export_status.txt", "Status = IN_PROGRESS\n")
		autoMkdir = ok and result ~= false
		if autoMkdir and type(isfolder) == "function" then
			local okD, exists = pcall(isfolder, placeBase)
			if okD and exists == false then autoMkdir = false end -- เขียนสำเร็จแต่โฟลเดอร์ไม่มีจริง = เชื่อไม่ได้ / a silent no-op write must not disable makefolder
		end
		if autoMkdir then madeDirs[placeBase], saved = "new", saved + 1 end
		yield()
	end
	if not autoMkdir and not genv.X2ZU_CANCEL then
		if not ensureDir(placeBase) then return saved, false, savedProps, stats end
		if canWrite and not write(placeBase .. "/_export_status.txt", "Status = IN_PROGRESS\n") then return saved, false, savedProps, stats end
	end
	for _, root in ipairs(roots) do
		if genv.X2ZU_CANCEL or stats.failure then break end
		nodes, propsBuf, propsPart, propsBytes = 0, {}, 1, 0
		local stack = {{inst = root, dir = placeBase, names = rootNames, root = true}}
		while #stack > 0 do
			yield()
			if genv.X2ZU_CANCEL or stats.failure then break end
			local frame = stack[#stack]
			if not frame.kids then
				if frame.inst == gui or frame.inst:IsDescendantOf(gui) then table.remove(stack)
				else
					nodes, stats.nodes = nodes + 1, stats.nodes + 1
					if nodes % 100 == 0 and progress then progress(nodes) end
					if not visit(frame) then break end
				end
			else
				local child = frame.kids[frame.next]
				if child and nodes < FOLDER_MAX_NODES then
					frame.next = frame.next + 1
					stack[#stack + 1] = {inst = child, dir = frame.folder, names = frame.childNames}
				else
					if child then truncated = true end
					table.remove(stack)
				end
			end
		end
		if not genv.X2ZU_CANCEL and not stats.failure and not flushProps() then break end
	end
	stats.limited = stats.limited or formatLimited()
	if canWrite and not genv.X2ZU_CANCEL and not stats.failure then
		local status = truncated and "TRUNCATED" or (stats.limited and "LIMITED" or "COMPLETE")
		write(placeBase .. "/_export_status.txt", "Status = " .. status .. "\nNodes = " .. stats.nodes .. "\nProperty files = " .. savedProps .. "\n")
	end
	return saved, truncated, savedProps, stats
end
local function exportNotice(truncated, limited)
	return (truncated and (" " .. T("expTruncated")) or "") .. (limited and (" " .. T("expLimited")) or "")
end
local function reportExportFailure(failure)
	genv.X2ZU_EXPORT_FAILURE = failure
	warn("MiNiDex export: " .. failure.path .. ": " .. failure.message)
	toast(string.format(T("expFsFail"), failure.path, failure.message))
end

-- แถบความคืบหน้า
local progFrame = mk("Frame", {Position = UDim2.new(0, 8, 1, -ACT - 34), Size = UDim2.new(1, -16, 0, 26), BackgroundColor3 = C.panel,
	BorderSizePixel = 0, Visible = false, ZIndex = 30}, dock)
corner(progFrame, 8)
local progFill = mk("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.accent, BorderSizePixel = 0, ZIndex = 30}, progFrame)
corner(progFill, 8)
local progLabel = mk("TextLabel", {Size = UDim2.new(1, 0, 1, 0), BackgroundTransparency = 1, Font = FONT_B, TextSize = 11,
	TextColor3 = Color3.new(1, 1, 1), Text = "", ZIndex = 31}, progFrame)
-- แตะแถบความคืบหน้า = ยกเลิก export / tap the progress bar to cancel the export
genv.X2ZU_CANCEL = false
progFrame.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then genv.X2ZU_CANCEL = true end
end)

local showExport
local showExportAll
local exporting = false
local function exportPicker()
	openPicker(T("export"), {
		{label = T("expNames"), value = "names"},
		{label = T("expProps"), value = "props"},
		{label = T("expLua"), value = "script"},
		{label = T("expAllFlat"), value = "allflat"},
		{label = T("expAll"), value = "all"},
		{label = T("expAllProps"), value = "allprops"},
		{label = T("tSpeed") .. ": " .. speedLabel(), value = "speed"},
	}, nil, function(opt)
		if opt.value == "speed" then doSpeedPick()
		elseif opt.value == "all" then showExportAll(false)
		elseif opt.value == "allprops" then showExportAll(false, true)
		elseif opt.value == "allflat" then showExportAll(true)
		else showExport(opt.value) end
	end)
end

-- Export ทุกอย่าง: ทั้ง game (ไม่สนว่าเลือกอะไรอยู่) ครบ names + props + script ทีเดียว เก็บลง MiniDex/<PlaceId>/
-- Export everything: whole game (ignores selection), all 3 formats in one go, saved to MiniDex/<PlaceId>/
showExportAll = function(flat, perInstanceProps)
	if exporting then return end
	if perInstanceProps and (type(makefolder) ~= "function" or type(writefile) ~= "function") then toast(T("expFoldersNoFs")) return end
	if flat and type(writefile) ~= "function" then toast(T("expFilesNoFs")) return end
	exporting = true
	genv.X2ZU_CANCEL = false
	progFrame.Visible = true
	progFill.Size = UDim2.new(0, 0, 1, 0)
	progLabel.Text = string.format(T("expBusy"), 0)
	tween(progFill, 0.6, {Size = UDim2.new(0.9, 0, 1, 0)})
	local roundDir = newExportDir()
	local function progress(n) progLabel.Text = string.format(T("expBusy"), n) end
	task.spawn(function()
		local function finish() exporting = false progFrame.Visible = false end
		if not flat then
			local services = {}
			local okRoots, children = pcall(game.GetChildren, game)
			if not okRoots then finish() reportExportFailure({path = roundDir, message = tostring(children)}) return end
			local yield = makeYielder()
			for _, svc in ipairs(children) do
				yield()
				if genv.X2ZU_CANCEL then finish() toast(string.format(T("expCancelled"), 0)) return end
				if perInstanceProps then services[#services + 1] = svc
				else
					local okK, kids = pcall(svc.GetChildren, svc)
					if not okK then finish() reportExportFailure({path = roundDir .. "/" .. sanitizeName(svc.Name), message = tostring(kids)}) return end
					if #kids > 0 then services[#services + 1] = svc end
				end
			end
			local ok, saved, truncated, savedProps, stats = pcall(exportFolders, services, progress, perInstanceProps, roundDir)
			finish()
			if not ok then reportExportFailure({path = roundDir, message = tostring(saved)})
			elseif stats.failure then reportExportFailure(stats.failure)
			elseif genv.X2ZU_CANCEL then toast(string.format(T("expCancelled"), saved))
			else
				local message = perInstanceProps and string.format(T("expAllPropsDone"), saved, savedProps) or string.format(T("expFoldersDone"), saved)
				toast(message .. exportNotice(truncated, stats.limited) .. (stats.propertiesUnavailable and (" " .. T("expPropertiesNoFs")) or ""))
				print(string.format(T("expRound"), stats.path))
			end
			return
		end
		local saved, total, truncated, limited, failure = 0, 0, false, false, nil
		local roots = {game}
		local statusPath, statusError = saveExport("status", "Status = IN_PROGRESS\n", roots, nil, roundDir)
		if not statusPath then
			finish()
			if genv.X2ZU_CANCEL then toast(string.format(T("expCancelled"), 0)) else reportExportFailure(statusError) end
			return
		end
		for _, mode in ipairs({"names", "props", "script"}) do
			if genv.X2ZU_CANCEL then break end
			total = total + 1
			local ok, text, wasTruncated, wasLimited = pcall(function()
				if mode == "script" then return buildScript(progress, roots) end
				return buildTextTree(mode, progress, roots)
			end)
			if not ok then
				if text == EXPORT_CANCELLED then genv.X2ZU_CANCEL = true
				else failure = {path = roundDir .. "/" .. mode, message = tostring(text)} end
				break
			end
			if genv.X2ZU_CANCEL then break end
			truncated, limited = truncated or wasTruncated, limited or wasLimited
			local path, err = saveExport(mode, text, roots, nil, roundDir)
			if not path then if not genv.X2ZU_CANCEL then failure = err end break end
			saved = saved + 1
		end
		if not genv.X2ZU_CANCEL and not failure then
			local status = truncated and "TRUNCATED" or (limited and "LIMITED" or "COMPLETE")
			local path, err = saveExport("status", "Status = " .. status .. "\nFiles = " .. saved .. "\n", roots, nil, roundDir)
			if not path and not genv.X2ZU_CANCEL then failure = err end
		end
		finish()
		if failure then reportExportFailure(failure)
		elseif genv.X2ZU_CANCEL then toast(string.format(T("expCancelled"), saved))
		else
			toast(string.format(T("expAllDone"), saved, total, saved > 0 and 1 or 0) .. exportNotice(truncated, limited))
			print(string.format(T("expRound"), roundDir))
		end
	end)
end

showExport = function(mode)
	if exporting then return end
	-- รายการที่จะ export = ทุกชิ้นที่เลือกไว้ (เรียงตามที่เลือก) ไม่ได้เลือกอะไรเลย = game ทั้งหมด
	-- ชิ้นที่อยู่ใต้ชิ้นอื่นที่เลือกไว้แล้วจะข้าม เพราะถูก export รวมอยู่ในชิ้นแม่อยู่แล้ว (กันซ้ำ)
	-- Export roots = every selected item (in pick order); nothing selected = the whole game.
	-- Items already inside another selected item are skipped, they are exported with their parent (no duplicates).
	local function exportRoots()
		if #selOrder == 0 then return {game} end
		local roots = {}
		for _, inst in ipairs(selOrder) do
			local covered = false
			local par = inst.Parent
			while par do
				if selSet[par] then covered = true break end
				par = par.Parent
			end
			if not covered then roots[#roots + 1] = inst end
		end
		return roots
	end

	exporting = true
	genv.X2ZU_CANCEL = false
	progFrame.Visible = true
	progFill.Size = UDim2.new(0, 0, 1, 0)
	progLabel.Text = string.format(T("expBusy"), 0)
	tween(progFill, 0.6, {Size = UDim2.new(0.9, 0, 1, 0)})
	local function progress(n) progLabel.Text = string.format(T("expBusy"), n) end
	local roots = exportRoots()
	local roundDir = newExportDir()
	task.spawn(function()
		local function finish() exporting = false progFrame.Visible = false end
		if type(writefile) == "function" then
			local path, err = saveExport("status", "Status = IN_PROGRESS\n", roots, nil, roundDir)
			if not path then
				finish()
				if genv.X2ZU_CANCEL then toast(string.format(T("expCancelled"), 0)) else reportExportFailure(err) end
				return
			end
		end
		local ok, text, truncated, limited = pcall(function()
			if mode == "script" then return buildScript(progress, roots) end
			return buildTextTree(mode, progress, roots)
		end)
		if genv.X2ZU_CANCEL or (not ok and text == EXPORT_CANCELLED) then finish() toast(string.format(T("expCancelled"), 0)) return end
		if not ok then finish() reportExportFailure({path = roundDir .. "/" .. mode, message = tostring(text)}) return end
		local path, err = saveExport(mode, text, roots, nil, roundDir)
		if genv.X2ZU_CANCEL then finish() toast(string.format(T("expCancelled"), 0)) return end
		if err then finish() reportExportFailure(err) return end
		if path then
			local status = truncated and "TRUNCATED" or (limited and "LIMITED" or "COMPLETE")
			local statusPath, statusError = saveExport("status", "Status = " .. status .. "\n", roots, nil, roundDir)
			if not statusPath then
				finish()
				if genv.X2ZU_CANCEL then toast(string.format(T("expCancelled"), 1)) else reportExportFailure(statusError) end
				return
			end
		end
		finish()
		if path then toast(string.format(T("expSaved"), path) .. exportNotice(truncated, limited))
		elseif copyText(text) then toast(T("expNoFs") .. exportNotice(truncated, limited))
		else toast(T("noClip")) end
		local preview = (#text > 20000) and (text:sub(1, 20000) .. "\n...") or text
		local w = math.min(340, dockW - 24)
		local h = math.max(220, math.min(430, dock.AbsoluteSize.Y - 70))
		openModal(w, h, function(c)
			mk("TextLabel", {
				Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -28, 0, 24), BackgroundTransparency = 1,
				Text = T(mode == "script" and "expLua" or (mode == "props" and "expProps" or "expNames")),
				Font = FONT_B, TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42,
			}, c)
			local box = mk("TextBox", {
				Position = UDim2.new(0, 12, 0, 36), Size = UDim2.new(1, -24, 1, -88), BackgroundColor3 = C.panel,
				BorderSizePixel = 0, ClearTextOnFocus = false, Font = Enum.Font.Code, TextSize = 11, TextColor3 = C.text,
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = false,
				MultiLine = true, Text = preview, ZIndex = 42,
			}, c)
			corner(box, 8)
			pad(box, 6, 6)
			local copyB = mk("TextButton", {
				Position = UDim2.new(0, 12, 1, -46), Size = UDim2.new(0.5, -18, 0, 34), BackgroundColor3 = C.accent,
				Text = T("expCopy"), Font = FONT_B, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false,
				BorderSizePixel = 0, ZIndex = 42,
			}, c)
			corner(copyB, 9)
			local closeB = mk("TextButton", {
				Position = UDim2.new(0.5, 6, 1, -46), Size = UDim2.new(0.5, -18, 0, 34), BackgroundColor3 = C.hover,
				Text = T("expClose"), Font = FONT_B, TextSize = 13, TextColor3 = C.text, AutoButtonColor = false,
				BorderSizePixel = 0, ZIndex = 42,
			}, c)
			corner(closeB, 9)
			copyB.Activated:Connect(function()
				if copyText(text) then toast(T("expDone")) else toast(T("noClip")) end
			end)
			closeB.Activated:Connect(closeModal)
		end)
	end)
end

expBtn.Activated:Connect(exportPicker)

local trash = {}
local function deleteSelected()
	if #selOrder == 0 then toast(T("needSel")) return end
	local list = {}
	for _, t in ipairs(selOrder) do list[#list + 1] = t end
	local function doDelete()
		for _, t in ipairs(list) do
			local par = t.Parent
			if par then
				trash[#trash + 1] = {inst = t, parent = par}
				if #trash > 40 then table.remove(trash, 1) end
				pcall(function() t.Parent = nil end)
				sortCache[par] = nil
			end
		end
		setSelected(nil, false, false)
		rebuildFlat()
		toast(T("deleted"))
	end
	if #list == 1 then
		openConfirm(string.format(T("confirmDel"), list[1].Name), "yes", doDelete)
	else
		openConfirm(string.format(T("confirmDelN"), #list), "yes", doDelete)
	end
end

-- ลบแบบกู้คืนได้: เก็บ reference ไว้ ไม่ Destroy
local function undoDelete()
	if #trash == 0 then toast(T("nothingUndo")) return end
	local last = trash[#trash]
	trash[#trash] = nil
	local par = last.parent
	if par and (par == game or par.Parent ~= nil) then
		local ok = pcall(function() last.inst.Parent = par end)
		if ok then
			sortCache[par] = nil
			rebuildFlat()
			setSelected(last.inst, true, false)
			toast(T("undone"))
			return
		end
	end
	toast(T("nothingUndo"))
end

local function refreshAll()
	for k in pairs(sortCache) do sortCache[k] = nil end
	rebuildFlat()
	buildPropItems(true)
end

---------------- แถบปุ่มด้านล่าง ----------------
actions = mk("Frame", {Position = UDim2.new(0, 0, 1, -ACT), Size = UDim2.new(1, 0, 0, ACT), BackgroundColor3 = C.header, BorderSizePixel = 0}, dock)
local actBtns = {}
local function actButton(i, n, key, color, cb)
	local b = mk("TextButton", {
		AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new((i - 1) / n, 4, 0.5, 0), Size = UDim2.new(1 / n, -6, 0, 34),
		BackgroundColor3 = color, AutoButtonColor = false, Text = "", Font = FONT_B, TextSize = 12, TextColor3 = C.text,
		TextScaled = true, BorderSizePixel = 0,
	}, actions)
	corner(b, 9)
	local tc = Instance.new("UITextSizeConstraint")
	tc.MaxTextSize = 12
	tc.MinTextSize = 8
	tc.Parent = b
	bind(b, "Text", key)
	b.MouseButton1Down:Connect(function() tween(b, 0.08, {BackgroundTransparency = 0.4}) end)
	local function up() tween(b, 0.18, {BackgroundTransparency = 0}) end
	b.MouseButton1Up:Connect(up)
	b.MouseLeave:Connect(up)
	b.Activated:Connect(cb)
	actBtns[#actBtns + 1] = b
	return b
end
actButton(1, 7, "tp", C.tpBtn, tpToSelected)
actButton(2, 7, "clone", C.hover, cloneSelected)
actButton(3, 7, "path", C.hover, copyPath)
actButton(4, 7, "del", C.danger, deleteSelected)
actButton(5, 7, "clear", C.hover, function() setSelected(nil, false, false) end)
actButton(6, 7, "undo", C.hover, undoDelete)
actButton(7, 7, "refresh", C.hover, refreshAll)

---------------- Splitter (ลากปรับสัดส่วนในโหมดแบ่งจอ) ----------------
local split = mk("TextButton", {Size = UDim2.new(1, 0, 0, SPLIT), BackgroundColor3 = C.header, Text = "", AutoButtonColor = false, BorderSizePixel = 0}, dock)
local grip = mk("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(44, 4), BackgroundColor3 = C.border, BorderSizePixel = 0}, split)
corner(grip, 2)
local dragging, dragStartY, dragStartRatio = false, 0, 0.5
split.InputBegan:Connect(function(i)
	if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
		dragging, dragStartY, dragStartRatio = true, i.Position.Y, ratio
		tween(grip, 0.12, {BackgroundColor3 = C.accent})
	end
end)
conns[#conns + 1] = UIS.InputChanged:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
		local body = dock.AbsoluteSize.Y - HEADER - ACT - SPLIT
		if body > 0 then
			ratio = math.clamp(dragStartRatio + (i.Position.Y - dragStartY) / body, 0.2, 0.8)
			layout()
		end
	end
end)
conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
	if dragging and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
		dragging = false
		tween(grip, 0.15, {BackgroundColor3 = C.border})
	end
end)

---------------- จัดวางแผง (แบ่งจอ / แท็บ) ----------------
function layout()
	local W, H = dock.AbsoluteSize.X, dock.AbsoluteSize.Y
	if W == 0 or H == 0 then return end
	local region = H - HEADER - ACT
	mode = (H >= 540) and "split" or "tabs"
	tabBar.Visible = (mode == "tabs")
	split.Visible = (mode == "split")
	if mode == "tabs" then
		local top, h = HEADER + TAB, region - TAB
		explorer.Position = UDim2.new(0, tab == "explorer" and 0 or -W, 0, top)
		explorer.Size = UDim2.new(1, 0, 0, h)
		props.Position = UDim2.new(0, tab == "props" and 0 or W, 0, top)
		props.Size = UDim2.new(1, 0, 0, h)
	else
		local body = region - SPLIT
		local eh = math.floor(body * ratio)
		explorer.Position = UDim2.new(0, 0, 0, HEADER)
		explorer.Size = UDim2.new(1, 0, 0, eh)
		split.Position = UDim2.new(0, 0, 0, HEADER + eh)
		props.Position = UDim2.new(0, 0, 0, HEADER + eh + SPLIT)
		props.Size = UDim2.new(1, 0, 0, body - eh)
	end
end
dock:GetPropertyChangedSignal("AbsoluteSize"):Connect(layout)

function setTab(name, animate)
	tab = name
	tween(tabLine, animate and 0.25 or 0, {Position = UDim2.new(name == "props" and 0.5 or 0, 0, 1, -2)}, Enum.EasingStyle.Quint)
	tween(tabExpBtn, 0.2, {TextColor3 = name == "explorer" and C.text or C.sub})
	tween(tabPropBtn, 0.2, {TextColor3 = name == "props" and C.text or C.sub})
	if mode == "tabs" then
		local W = dock.AbsoluteSize.X
		local t = animate and 0.28 or 0
		tween(explorer, t, {Position = UDim2.new(0, name == "explorer" and 0 or -W, 0, explorer.Position.Y.Offset)}, Enum.EasingStyle.Quint)
		tween(props, t, {Position = UDim2.new(0, name == "props" and 0 or W, 0, props.Position.Y.Offset)}, Enum.EasingStyle.Quint)
	end
end
tabExpBtn.Activated:Connect(function() setTab("explorer", true) end)
tabPropBtn.Activated:Connect(function() setTab("props", true) end)

---------------- ซ่อน / แสดงแผง ----------------
---------------- ซ่อน / แสดงแผง + ลากย้ายแผง (มือถือ) ----------------
local function vpSize()
	local cam = workspace.CurrentCamera
	return cam and cam.ViewportSize or Vector2.new(800, 600)
end
local dockX, dockY = nil, 0
local function defaultX()
	local w = dock.AbsoluteSize.X
	if w == 0 then w = dockW end
	return math.max(0, vpSize().X - w)
end
local function clampDock(x, y)
	local vp = vpSize()
	local w = dock.AbsoluteSize.X
	if w == 0 then w = dockW end
	local maxX = math.max(0, vp.X - w)
	local maxY = math.max(0, vp.Y - HEADER)
	return math.clamp(x, 0, maxX), math.clamp(y, 0, maxY)
end
function placeDockNow()
	dockX, dockY = clampDock(dockX or defaultX(), dockY or 0)
	dock.Position = UDim2.fromOffset(dockX, dockY)
	toggleBtn.Position = UDim2.fromOffset(dockX - 10, dockY + dock.AbsoluteSize.Y / 2)
end
function setDock(show)
	dockShown = show
	local vp = vpSize()
	local x, y = dockX or defaultX(), dockY or 0
	if show then
		x, y = clampDock(x, y)
		dockX, dockY = x, y
		tween(dock, 0.28, {Position = UDim2.fromOffset(x, y)}, Enum.EasingStyle.Quint)
		tween(toggleBtn, 0.28, {Position = UDim2.fromOffset(x - 10, y + dock.AbsoluteSize.Y / 2)}, Enum.EasingStyle.Quint)
		dirty = true
	else
		-- เลื่อนออกไปทางขวาให้พ้นจอ
		tween(dock, 0.28, {Position = UDim2.fromOffset(vp.X + 12, y)}, Enum.EasingStyle.Quint)
		tween(toggleBtn, 0.28, {Position = UDim2.fromOffset(vp.X - 10, vp.Y / 2)}, Enum.EasingStyle.Quint)
	end
end

-- ลากหัวแผงเพื่อย้ายตำแหน่ง
local draggingDock, dragStartPos, dragStartDock = false, nil, nil
local function startDrag(i)
	if i.UserInputType ~= Enum.UserInputType.MouseButton1 and i.UserInputType ~= Enum.UserInputType.Touch then return end
	draggingDock = true
	dragStartPos = Vector2.new(i.Position.X, i.Position.Y)
	dragStartDock = Vector2.new(dock.AbsolutePosition.X, dock.AbsolutePosition.Y)
	tween(dragIcon, 0.12, {TextColor3 = C.accent})
end
local function moveDrag(i)
	if not draggingDock then return end
	if i.UserInputType ~= Enum.UserInputType.MouseMovement and i.UserInputType ~= Enum.UserInputType.Touch then return end
	dragIcon.TextColor3 = C.accent
	local now = Vector2.new(i.Position.X, i.Position.Y)
	local d = now - dragStartPos
	local x, y = clampDock(dragStartDock.X + d.X, dragStartDock.Y + d.Y)
	dock.Position = UDim2.fromOffset(x, y)
	toggleBtn.Position = UDim2.fromOffset(x - 10, y + dock.AbsoluteSize.Y / 2)
	dockX, dockY = x, y
end
local function endDrag(i)
	if draggingDock and (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then
		draggingDock = false
		tween(dragIcon, 0.15, {TextColor3 = C.sub})
	end
end
dragGrip.InputBegan:Connect(startDrag)
conns[#conns + 1] = UIS.InputChanged:Connect(moveDrag)
conns[#conns + 1] = UIS.InputEnded:Connect(endDrag)
toggleBtn.Activated:Connect(function() setDock(not dockShown) end)
hideBtn.Activated:Connect(function() setDock(false) end)
closeBtn.Activated:Connect(function()
	local fn = genv.X2ZU_DEX_CLEANUP
	if type(fn) == "function" then
		local ok = pcall(fn)
		if ok then return end
	end
	pcall(function() gui:Destroy() end)
end)

-- จอหมุน/ขนาดเปลี่ยน -> ปรับความกว้างแผง
do
	local cam = workspace.CurrentCamera
	if cam then
		conns[#conns + 1] = cam:GetPropertyChangedSignal("ViewportSize"):Connect(function()
			dockW = dockWidth()
			dock.Size = UDim2.new(0, dockW, 1, 0)
			if dockShown then
				placeDockNow()
			else
				dock.Position = UDim2.fromOffset(vpSize().X + 12, dockY or 0)
			end
			layout()
		end)
	end
end

---------------- สลับภาษา ----------------
local function applyLang()
	for _, b in ipairs(langBinds) do b[1][b[2]] = T(b[3]) end
	langBtn.Text = LANG
	apiLabel.Text = T(apiKey)
	if emptyKey then emptyExp.Text = T(emptyKey) end
	updateHeader()
end
langBtn.Activated:Connect(function()
	LANG = (LANG == "TH") and "EN" or "TH"
	genv.X2ZU_LANG = LANG
	genv.X2ZU_SET_SAVE("lang", LANG)
	applyLang()
end)

---------------- เลือกของในเกมด้วยการแตะ ----------------
-- ยิง ray จากตำแหน่งที่แตะ/คลิก แล้วเลือกชิ้นแรกที่โดน
local function pick(pos)
	local cam = workspace.CurrentCamera
	if not cam then return end
	local ray = cam:ScreenPointToRay(pos.X, pos.Y)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = LP.Character and {LP.Character} or {} -- ไม่เลือกตัวเอง (กัน char nil ตอนตาย/รีสปอน) / exclude self (guarded while dead/respawning)
	local res = workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
	if not res or not res.Instance then return end
	local target = res.Instance
	if target:IsA("Terrain") then toast(T("terrain")) return end
	if wholeModel then target = target:FindFirstAncestorOfClass("Model") or target end
	setSelected(target, true, true)
end

function isTap(i)
	-- คลิกซ้าย / คลิกขวา / แตะจอ ใช้เลือกได้หมด (คลิกขวาแล้วลากหมุนกล้อง จะไม่เลือก เพราะเช็คระยะขยับ < 12px ด้านล่าง)
	-- left click, right click and touch all select (a right-drag to rotate the camera does not, see the 12px check below)
	local t = i.UserInputType
	return t == Enum.UserInputType.MouseButton1 or t == Enum.UserInputType.MouseButton2 or t == Enum.UserInputType.Touch
end
-- เลือกตอน "ปล่อย" และต้องขยับน้อยกว่า 12px (กันเวลาหมุนกล้อง)
-- แตะโดนแผง/ปุ่ม UI จะถูกกินอินพุต (gameProcessed) ไม่ไปเลือกของข้างหลัง
local downPos
conns[#conns + 1] = UIS.InputBegan:Connect(function(i, gp)
	if gp or not isTap(i) then return end
	downPos = Vector2.new(i.Position.X, i.Position.Y)
end)
conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
	if not downPos or not isTap(i) then return end
	local start = downPos
	downPos = nil
	if not pickEnabled or genv.X2ZU_UIPICK then return end
	local now = Vector2.new(i.Position.X, i.Position.Y)
	if (now - start).Magnitude > 12 then return end
	pick(now)
end)

---------------- Watch property + Copy as code ----------------
-- Watch: กดปุ่ม Watch ที่หัว Properties -> เลือก property ของชิ้นที่เลือก -> ทุกครั้งที่ค่าเปลี่ยน จะจดเวลา + ค่าเก่า -> ค่าใหม่ ลงล็อก
--        กดปุ่ม Watch อีกทีแล้วเลือก "ดูล็อก" เพื่ออ่าน (เปิดค้างไว้ได้ ล็อกขยับสด)
-- Code:  ก๊อปชิ้นที่เลือกเป็น `local ชื่อ = game:GetService(...)...` พร้อมวางในสคริปต์ (เลือกหลายชิ้น = หลายบรรทัด)
-- Watch: tap Watch in the Properties header, pick a property of the selected item; every change is logged with time and old -> new.
--        Tap Watch again and choose "View log" to read it (can stay open, updates live).
-- Code:  copies the selection as `local name = game:GetService(...)...`, one line per selected item.
-- ห่อด้วย function ที่เรียกทันที: local ข้างในอยู่ในโควต้าของ function นี้ ไม่นับรวมกับ local ระดับบนสุด (จำกัด 200)
-- (do...end ธรรมดายังนับรวมอยู่ เพราะ local ด้านนอกยังไม่หมดอายุ เลยเคยทำให้คอมไพล์ไม่ผ่าน)
-- wrapped in an immediately-called function: its locals use their own 200 quota, not the main chunk's.
-- (a plain do...end still counts toward the main chunk because the outer locals are still alive, which broke compilation)
end)()
;(function()
	local WATCH_MAX_LOG = 300   -- เก็บล็อกล่าสุดกี่บรรทัด / max log lines kept
	local WATCH_MAX_RATE = 20   -- ค่าที่เปลี่ยนถี่เกินนี้ต่อวินาทีจะข้าม (กันล็อกท่วม) / changes per second before a watch is throttled
	local watches = {}          -- watches[inst][prop] = {conn, last, n, t0}
	local watchLog = {}
	local liveLabel, liveScroll = nil, nil

	local function addLog(text)
		watchLog[#watchLog + 1] = os.date("%H:%M:%S") .. "  " .. text
		if #watchLog > WATCH_MAX_LOG then table.remove(watchLog, 1) end
		if liveLabel and liveLabel.Parent and modal.Visible then
			liveLabel.Text = table.concat(watchLog, "\n")
			if liveScroll then liveScroll.CanvasPosition = Vector2.new(0, liveScroll.AbsoluteCanvasSize.Y) end
		end
	end

	genv.X2ZU_DEX_LOG = addLog -- ให้ setSelected จดตอนชิ้นที่เลือกถูกลบ / lets setSelected log deletions here

	local function countWatches()
		local n = 0
		for _, byInst in pairs(watches) do
			for _ in pairs(byInst) do n = n + 1 end
		end
		return n
	end

	genv.X2ZU_WATCH_HIST = function() return watches end -- ให้ Tools > Timeline อ่าน / lets Tools > Timeline read the watches
	local function stopAll()
		for _, byInst in pairs(watches) do
			for _, w in pairs(byInst) do pcall(function() w.conn:Disconnect() end) end
		end
		watches = {}
	end

	local function stopWatch(inst, prop)
		local byInst = watches[inst]
		local w = byInst and byInst[prop]
		if w then
			pcall(function() w.conn:Disconnect() end)
			byInst[prop] = nil
		end
	end

	local function startWatch(inst, prop)
		local ok, cur = pcall(function() return inst[prop] end)
		if not ok then return false end
		local w = {last = fmt(cur), n = 0, t0 = os.clock(), start = os.clock(), hist = {}}
		local okC, conn = pcall(function()
			return inst:GetPropertyChangedSignal(prop):Connect(function()
				local okV, v = pcall(function() return inst[prop] end)
				if not okV then return end
				if w.frozen then -- Freeze: ถ้าเกมเปลี่ยนค่า ตั้งกลับให้ / Freeze: put the value back if the game changed it
					if v ~= w.freezeVal then
						pcall(function() inst[prop] = w.freezeVal end)
						if w.n < WATCH_MAX_RATE then addLog(inst.Name .. "." .. prop .. ":  frozen, reverted " .. fmt(v) .. " -> " .. fmt(w.freezeVal)) end
						w.n = w.n + 1
					end
					return
				end
				local now = os.clock()
				if now - w.t0 >= 1 then w.t0, w.n = now, 0 end
				w.n = w.n + 1
				local new = fmt(v)
				if new == w.last then return end
				if w.n <= WATCH_MAX_RATE then
					-- ใครเปลี่ยน: ถ้าเปลี่ยนจาก script ฝั่งเรา (event ยิงทันที) จะเห็นใน traceback / who changed it: visible in the traceback only if a client script changed it synchronously
					local by = {}
					local okTb, tb = pcall(debug.traceback)
					if okTb and type(tb) == "string" then
						for line in tb:gmatch("[^\n]+") do
							if not line:find("MiNiDex", 1, true) and not line:find("[C]", 1, true) and not line:find("stack traceback", 1, true) and #by < 3 then
								by[#by + 1] = line:gsub("^%s+", "")
							end
						end
					end
					addLog(inst.Name .. "." .. prop .. ":  " .. w.last .. "  ->  " .. new
						.. (#by > 0 and ("   | by: " .. table.concat(by, " <- ")) or "   | by: (server / no client stack)"))
				elseif w.n == WATCH_MAX_RATE + 1 then
					addLog(inst.Name .. "." .. prop .. ":  (>" .. WATCH_MAX_RATE .. "/s, skipping)")
				end
				w.last = new
				if #w.hist < 500 then w.hist[#w.hist + 1] = {t = now, v = new} end -- ให้ Timeline ใช้ / feeds the Timeline view
			end)
		end)
		if not okC then return false end
		w.conn = conn
		watches[inst] = watches[inst] or {}
		watches[inst][prop] = w
		return true
	end

	-- บันทึกล็อกเป็นไฟล์ .txt ใน workspace ของ executor: MiniDex/<PlaceId>/watchlog_วันที่_เวลา.txt
	-- (โฟลเดอร์เดียวกับ Export แยกตาม PlaceId) ถ้าเขียนไฟล์ไม่ได้ จะก๊อปลงคลิปบอร์ดแทน
	-- Saves the log as a .txt in the executor workspace: MiniDex/<PlaceId>/watchlog_date_time.txt
	-- (same per-PlaceId folder as Export). If files cannot be written it falls back to the clipboard.
	local function saveLogFile()
		if #watchLog == 0 then toast(T("watchEmpty")) return end
		local text = "-- MiniDex watch log | PlaceId: " .. tostring(game.PlaceId) .. " | saved " .. os.date("%Y-%m-%d %H:%M:%S") .. "\n" .. table.concat(watchLog, "\n")
		if type(writefile) ~= "function" then
			if copyText(text) then toast(T("expNoFs")) else toast(T("noClip")) end
			return
		end
		local dir = genv.X2ZU_PLACE_DIR(EXPORT_DIR)
		if type(makefolder) == "function" then
			for _, d in ipairs({EXPORT_DIR, dir}) do
				local has = false
				if type(isfolder) == "function" then
					local okF, ex = pcall(isfolder, d)
					has = okF and ex == true
				end
				if not has then pcall(makefolder, d) end
			end
		end
		local path = dir .. "/watchlog_" .. os.date("%Y%m%d_%H%M%S") .. ".txt"
		if pcall(writefile, path, text) then
			toast(string.format(T("expSaved"), path))
		elseif copyText(text) then
			toast(T("expNoFs"))
		else
			toast(T("noClip"))
		end
	end

	local function openWatchLog()
		openModal(math.min(300, dockW - 20), math.max(200, math.min(380, dock.AbsoluteSize.Y - 60)), function(c)
			mk("TextLabel", {Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -28, 0, 24), BackgroundTransparency = 1, Text = T("watchTitle"), Font = FONT_B,
				TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 42}, c)
			liveScroll = mk("ScrollingFrame", {Position = UDim2.new(0, 8, 0, 36), Size = UDim2.new(1, -16, 1, -92), BackgroundColor3 = C.panel, BackgroundTransparency = 0.3,
				BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 42}, c)
			corner(liveScroll, 8)
			liveLabel = mk("TextLabel", {Size = UDim2.new(1, -8, 0, 0), Position = UDim2.new(0, 4, 0, 2), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1,
				Text = (#watchLog > 0) and table.concat(watchLog, "\n") or T("watchEmpty"), Font = FONT, TextSize = 12, TextColor3 = C.text, TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 43}, liveScroll)
			local function foot(i, key, color, cb) -- ปุ่มล่าง 3 ปุ่มเท่าๆ กัน / three equal buttons at the bottom
				local b = mk("TextButton", {Position = UDim2.new((i - 1) / 3, (i == 1) and 8 or 4, 1, -48), Size = UDim2.new(1 / 3, -12, 0, 36), BackgroundColor3 = color, Text = T(key), Font = FONT_B,
					TextSize = 12, TextColor3 = C.text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 42}, c)
				corner(b, 10)
				b.Activated:Connect(cb)
			end
			foot(1, "watchCopy", C.hover, function()
				if #watchLog == 0 then return end
				if copyText(table.concat(watchLog, "\n")) then toast(T("copied")) else toast(T("noClip")) end
			end)
			foot(2, "watchSave", C.tpBtn, saveLogFile)
			foot(3, "clear", C.hover, function()
				watchLog = {}
				liveLabel.Text = T("watchEmpty")
			end)
			task.defer(function()
				if liveScroll and liveScroll.Parent then liveScroll.CanvasPosition = Vector2.new(0, liveScroll.AbsoluteCanvasSize.Y) end
			end)
		end)
	end

	local function openWatchMenu()
		local inst = selected
		local opts = {{label = string.format(T("watchLog"), #watchLog), value = "__log"}}
		if countWatches() > 0 then opts[#opts + 1] = {label = T("watchStop"), value = "__stop"} end
		if inst then
			local names = {}
			for _, p in ipairs(collectProps(inst)) do
				if pcall(function() return inst[p[1]] end) then names[#names + 1] = p[1] end
			end
			table.sort(names)
			for _, n in ipairs(names) do
				local on = watches[inst] and watches[inst][n]
				opts[#opts + 1] = {label = (on and "● " or "") .. n, value = n}
			end
		end
		openPicker(T("watchTitle"), opts, nil, function(opt)
			if opt.value == "__log" then openWatchLog()
			elseif opt.value == "__stop" then stopAll() toast(string.format(T("watchOff"), "*"))
			elseif inst then
				if watches[inst] and watches[inst][opt.value] then
					stopWatch(inst, opt.value)
					toast(string.format(T("watchOff"), opt.value))
				elseif startWatch(inst, opt.value) then
					toast(string.format(T("watchOn"), opt.value))
				end
			end
		end)
	end

	-- Copy as code
	local RESERVED = {["and"] = 1, ["break"] = 1, ["do"] = 1, ["else"] = 1, ["elseif"] = 1, ["end"] = 1, ["false"] = 1, ["for"] = 1,
		["function"] = 1, ["if"] = 1, ["in"] = 1, ["local"] = 1, ["nil"] = 1, ["not"] = 1, ["or"] = 1, ["repeat"] = 1,
		["return"] = 1, ["then"] = 1, ["true"] = 1, ["until"] = 1, ["while"] = 1, ["game"] = 1, ["workspace"] = 1}
	local function codeOf(list)
		local used, lines = {}, {}
		for _, inst in ipairs(list) do
			local base = tostring(inst.Name):gsub("[^%w_]", "_")
			if base == "" or base:match("^%d") then base = "_" .. base end
			base = base:sub(1, 1):lower() .. base:sub(2)
			if RESERVED[base] then base = base .. "Obj" end
			local name, n = base, 1
			while used[name] do n = n + 1 name = base .. n end -- ชื่อซ้ำ: ต่อเลข / duplicate names get a number
			used[name] = true
			lines[#lines + 1] = "local " .. name .. " = " .. pathOf(inst)
		end
		return table.concat(lines, "\n")
	end
	local function copyAsCode()
		local list = (#selOrder > 0) and selOrder or (selected and {selected}) or {}
		if #list == 0 then toast(T("needSel")) return end
		if copyText(codeOf(list)) then toast(T("copied")) else toast(T("noClip")) end
	end

	-- ปุ่มเล็กบนแถวชื่อของ Properties (Watch เห็นตลอด / Code เห็นเมื่อมีชิ้นที่เลือก ผูกกับปุ่ม Path)
	-- small buttons on the name row (Watch is always shown, Code follows the Path button's visibility)
	propsName.Size = UDim2.new(1, -130, 0, 22)
	local function smallBtn(x, key, followsPath, cb)
		local b = mk("TextButton", {
			AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, x, 0, 5), Size = UDim2.fromOffset(50, 18),
			BackgroundColor3 = C.hover, BackgroundTransparency = 0.35, AutoButtonColor = false, Font = FONT_B, TextSize = 11,
			TextColor3 = C.accent, Text = "", BorderSizePixel = 0, Visible = (not followsPath) or propsPathBtn.Visible,
		}, propsHead)
		corner(b, 6)
		bind(b, "Text", key)
		b.MouseEnter:Connect(function() tween(b, 0.12, {BackgroundColor3 = C.accent, TextColor3 = Color3.new(1, 1, 1)}) end)
		b.MouseLeave:Connect(function() tween(b, 0.15, {BackgroundColor3 = C.hover, TextColor3 = C.accent}) end)
		b.Activated:Connect(cb)
		if followsPath then
			propsPathBtn:GetPropertyChangedSignal("Visible"):Connect(function() b.Visible = propsPathBtn.Visible end)
		end
		return b
	end
	smallBtn(-12, "watch", false, openWatchMenu)
	smallBtn(-66, "codeCopy", true, copyAsCode)

	conns[#conns + 1] = {Disconnect = stopAll} -- ปิดสคริปต์ = เลิก watch ทั้งหมด / closing the script drops every watch
end)()

---------------- Tools: Compare / Snapshot+Diff / Watch children / Highlight / Bookmarks ----------------
-- ปุ่ม Tools ที่หัว Properties รวมเครื่องมือค้นหาสาเหตุบั๊ก:
--   Compare   เลือก 2 ชิ้น (กดค้าง/Ctrl+คลิก) แล้วโชว์เฉพาะ property / attribute / tag ที่ต่างกัน (ซ่อน Position, CFrame, Orientation ที่ต่างอยู่แล้วทุกชิ้น)
--   Snapshot  ถ่ายสภาพชิ้นที่เลือกกับลูกหลาน (สูงสุด 400 ชิ้น) แล้วกด Diff ทีหลังเพื่อดูว่าเกมเปลี่ยน/ลบ/เพิ่มอะไร
--   Watch children  จดลงล็อก (ที่เดียวกับ Watch) ว่ามีอะไรโผล่ขึ้นมาหรือหายไปใต้ชิ้นที่เลือก
--   Highlight  ใส่กรอบในเกมให้ทุกชิ้นที่เจอจากช่องค้นหา (สูงสุด 200)
--   Bookmark   จำชิ้นที่ใช้บ่อย เก็บในไฟล์ MiniDex/<PlaceId>/bookmarks.json
-- Tools button in the Properties header: Compare 2 items (only the differing props/attributes/tags), Snapshot + Diff,
-- Watch children (logged next to Watch), Highlight search results in 3D, and Bookmarks saved per PlaceId.
;(function() -- ห่อด้วย function: local ข้างในไม่นับรวมกับ local ระดับบนสุด (จำกัด 200) / wrapped in a function so its locals do not count toward the main chunk (limit 200)
	local SNAP_MAX = 400          -- Snapshot สูงสุดกี่ชิ้น / max items per snapshot
	local HL_MAX = 200            -- Highlight สูงสุดกี่ชิ้น / max highlighted items
	local TEXT_LINES_PER_LABEL = 60 -- แบ่งข้อความยาวเป็นก้อนละกี่บรรทัด (กัน TextLabel ยาวเกิน) / long text is split into chunks so no single label gets huge
	local DIFF_MAX_LINES = 600
	-- Position/CFrame/Orientation ต่างกันอยู่แล้วทุกชิ้น เลยซ่อนตอน Compare ไม่งั้นรกจนมองไม่เห็นตัวที่สำคัญ
	-- these always differ between two items, so Compare hides them or they would drown the interesting rows
	local COMPARE_SKIP = {Position = true, CFrame = true, Orientation = true, Rotation = true, AssemblyLinearVelocity = true, AssemblyAngularVelocity = true}
	local snap = nil              -- Snapshot ล่าสุด / latest snapshot
	local kidWatch = {}           -- kidWatch[inst] = {conn, conn}
	local hlFolder = nil
	local bookmarks = {}          -- {{chain = {"Workspace","Rocks","X"}}, ...}
	local CollectionService = nil
	pcall(function() CollectionService = game:GetService("CollectionService") end)

	-- ---------- โฟลเดอร์ / ไฟล์ ----------
	local function ensureDir()
		local dir = genv.X2ZU_PLACE_DIR(EXPORT_DIR)
		if type(makefolder) == "function" then
			for _, d in ipairs({EXPORT_DIR, dir}) do
				local has = false
				if type(isfolder) == "function" then
					local okF, ex = pcall(isfolder, d)
					has = okF and ex == true
				end
				if not has then pcall(makefolder, d) end
			end
		end
		return dir
	end
	-- เขียน .txt ลง MiniDex/<PlaceId>/ ถ้าเขียนไม่ได้ก๊อปลงคลิปบอร์ด / writes a .txt there, falls back to the clipboard
	local function saveText(prefix, text)
		if type(writefile) == "function" then
			local path = ensureDir() .. "/" .. prefix .. "_" .. os.date("%Y%m%d_%H%M%S") .. ".txt"
			if pcall(writefile, path, text) then toast(string.format(T("expSaved"), path)) return end
		end
		if copyText(text) then toast(T("expNoFs")) else toast(T("noClip")) end
	end

	-- ---------- หน้าอ่านข้อความ (ก๊อป / บันทึก .txt / ปิด) ----------
	local function openTextViewer(title, text, prefix)
		openModal(math.min(310, dockW - 16), math.max(220, math.min(430, dock.AbsoluteSize.Y - 50)), function(c)
			mk("TextLabel", {Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -28, 0, 24), BackgroundTransparency = 1, Text = title, Font = FONT_B,
				TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 42}, c)
			local sf = mk("ScrollingFrame", {Position = UDim2.new(0, 8, 0, 36), Size = UDim2.new(1, -16, 1, -92), BackgroundColor3 = C.panel, BackgroundTransparency = 0.3,
				BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 42}, c)
			corner(sf, 8)
			local holder = mk("Frame", {Size = UDim2.new(1, -8, 0, 0), Position = UDim2.new(0, 4, 0, 2), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, ZIndex = 43}, sf)
			local lay = Instance.new("UIListLayout")
			lay.SortOrder = Enum.SortOrder.LayoutOrder
			lay.Parent = holder
			local lines = {}
			for line in (text .. "\n"):gmatch("(.-)\n") do lines[#lines + 1] = line end
			local order = 0
			for i = 1, #lines, TEXT_LINES_PER_LABEL do
				order = order + 1
				mk("TextLabel", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = order,
					Text = table.concat(lines, "\n", i, math.min(i + TEXT_LINES_PER_LABEL - 1, #lines)), Font = FONT, TextSize = 12, TextColor3 = C.text, TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 43}, holder)
			end
			local function foot(i, key, color, cb)
				local b = mk("TextButton", {Position = UDim2.new((i - 1) / 3, (i == 1) and 8 or 4, 1, -48), Size = UDim2.new(1 / 3, -12, 0, 36), BackgroundColor3 = color, Text = T(key), Font = FONT_B,
					TextSize = 12, TextColor3 = C.text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 42}, c)
				corner(b, 10)
				b.Activated:Connect(cb)
			end
			foot(1, "watchCopy", C.hover, function()
				if copyText(text) then toast(T("copied")) else toast(T("noClip")) end
			end)
			foot(2, "watchSave", C.tpBtn, function() saveText(prefix or "tools", text) end)
			foot(3, "close", C.hover, closeModal)
		end)
	end

	-- ---------- ค่าทั้งหมดของชิ้นหนึ่ง (property + attribute + tag) เป็น map ข้อความ ----------
	-- all values of one item (properties + attributes + tags) as a text map
	local function propMap(inst)
		local m = {}
		for _, p in ipairs(collectProps(inst)) do
			local ok, v = pcall(function() return inst[p[1]] end)
			if ok then
				local okF, txt = pcall(fmt, v)
				m[p[1]] = okF and txt or tostring(v)
			end
		end
		local okA, attrs = pcall(function() return inst:GetAttributes() end)
		if okA and type(attrs) == "table" then
			for k, v in pairs(attrs) do
				local okF, txt = pcall(fmt, v)
				m["@" .. tostring(k)] = okF and txt or tostring(v)
			end
		end
		if CollectionService then
			local okT, tags = pcall(function() return CollectionService:GetTags(inst) end)
			if okT and type(tags) == "table" and #tags > 0 then
				table.sort(tags)
				m["#tags"] = table.concat(tags, ", ")
			end
		end
		return m
	end

	local function sortedKeys(a, b)
		local seen, keys = {}, {}
		for k in pairs(a) do if not seen[k] then seen[k] = true keys[#keys + 1] = k end end
		for k in pairs(b) do if not seen[k] then seen[k] = true keys[#keys + 1] = k end end
		table.sort(keys)
		return keys
	end

	-- ---------- Compare ----------
	local function compareText(a, b)
		local ma, mb = propMap(a), propMap(b)
		local out = {
			"A = " .. a:GetFullName() .. "  [" .. a.ClassName .. "]",
			"B = " .. b:GetFullName() .. "  [" .. b.ClassName .. "]",
			"-- @ = attribute, # = tag. Position/CFrame/Orientation are hidden.",
			"",
		}
		local diffs, same = 0, 0
		for _, k in ipairs(sortedKeys(ma, mb)) do
			if not COMPARE_SKIP[k] then
				local va, vb = ma[k], mb[k]
				if va ~= vb then
					diffs = diffs + 1
					out[#out + 1] = k .. ":"
					out[#out + 1] = "   A: " .. (va or "(none)")
					out[#out + 1] = "   B: " .. (vb or "(none)")
				else
					same = same + 1
				end
			end
		end
		out[#out + 1] = ""
		out[#out + 1] = string.format("-- %d different, %d identical", diffs, same)
		return table.concat(out, "\n")
	end
	local function doCompare()
		if #selOrder < 2 then toast(T("needTwo")) return end
		openTextViewer(T("cmpTitle"), compareText(selOrder[1], selOrder[2]), "compare")
	end

	-- ---------- Snapshot + Diff ----------
	local function takeSnapshot(root)
		local items, order = {}, {}
		local function add(inst)
			if #order >= SNAP_MAX then return false end
			items[inst] = {path = inst:GetFullName(), cls = inst.ClassName, props = propMap(inst)}
			order[#order + 1] = inst
			return true
		end
		add(root)
		local ok, desc = pcall(function() return root:GetDescendants() end)
		if ok then
			for i, d in ipairs(desc) do
				if not add(d) then break end
				if i % 100 == 0 then task.wait() end -- ไม่ให้จอค้าง / keep the game responsive
			end
		end
		return {t = os.date("%H:%M:%S"), root = root, items = items, order = order, truncated = #order >= SNAP_MAX}
	end
	local function diffText(sn)
		local out = {("-- Snapshot %s vs now | root: %s%s"):format(sn.t, sn.items[sn.root].path, sn.truncated and (" | only the first " .. SNAP_MAX .. " items were captured") or ""), ""}
		local changed, gone, new = 0, 0, 0
		local function push(line)
			if #out < DIFF_MAX_LINES then out[#out + 1] = line elseif #out == DIFF_MAX_LINES then out[#out + 1] = "... (too many lines, the rest is cut)" end
		end
		for _, inst in ipairs(sn.order) do
			local old = sn.items[inst]
			if not inst:IsDescendantOf(game) then
				gone = gone + 1
				push("DELETED  " .. old.path .. "  [" .. old.cls .. "]")
			else
				local cur = propMap(inst)
				local any = false
				for _, k in ipairs(sortedKeys(cur, old.props)) do
					if cur[k] ~= old.props[k] then
						if not any then any = true changed = changed + 1 push("CHANGED  " .. old.path .. "  [" .. old.cls .. "]") end
						push("   " .. k .. ":  " .. (old.props[k] or "(none)") .. "  ->  " .. (cur[k] or "(none)"))
					end
				end
			end
		end
		local ok, desc = pcall(function() return sn.root:GetDescendants() end)
		if ok then
			for _, d in ipairs(desc) do
				if not sn.items[d] then
					new = new + 1
					push("NEW      " .. d:GetFullName() .. "  [" .. d.ClassName .. "]")
				end
			end
		end
		out[#out + 1] = ""
		out[#out + 1] = string.format("-- %d changed, %d deleted, %d new", changed, gone, new)
		return table.concat(out, "\n")
	end
	local function doSnapshot()
		local inst = selected
		if not inst then toast(T("needSel")) return end
		toast(T("snapBusy"))
		task.spawn(function()
			snap = takeSnapshot(inst)
			toast(string.format(T("snapDone"), #snap.order))
		end)
	end
	local function doDiff()
		if not snap then toast(T("noSnap")) return end
		openTextViewer(T("diffTitle"), diffText(snap), "diff")
	end

	-- ---------- Watch children ----------
	local function doKids()
		local inst = selected
		if not inst then toast(T("needSel")) return end
		local w = kidWatch[inst]
		if w then
			for _, c in ipairs(w) do pcall(function() c:Disconnect() end) end
			kidWatch[inst] = nil
			toast(string.format(T("kidsOff"), inst.Name))
			return
		end
		local n, t0 = 0, os.clock()
		local function note(text)
			local now = os.clock()
			if now - t0 >= 1 then t0, n = now, 0 end
			n = n + 1
			if not genv.X2ZU_DEX_LOG then return end
			if n <= 20 then genv.X2ZU_DEX_LOG(text)
			elseif n == 21 then genv.X2ZU_DEX_LOG(inst.Name .. ":  (>20/s, skipping)") end
		end
		local c1 = inst.DescendantAdded:Connect(function(d) note(inst.Name .. ":  + " .. d.Name .. " [" .. d.ClassName .. "]") end)
		local c2 = inst.DescendantRemoving:Connect(function(d) note(inst.Name .. ":  - " .. d.Name .. " [" .. d.ClassName .. "]") end)
		kidWatch[inst] = {c1, c2}
		toast(string.format(T("kidsOn"), inst.Name))
	end

	-- ---------- Highlight ผลค้นหา ----------
	local function clearHl()
		if hlFolder then pcall(function() hlFolder:Destroy() end) hlFolder = nil end
	end
	local function doHighlight()
		if hlFolder then clearHl() toast(T("hlOff")) return end
		if not searchResults or #searchResults == 0 then toast(T("noResults")) return end
		hlFolder = Instance.new("Folder")
		hlFolder.Name = "MiniDexHL"
		hlFolder.Parent = gui
		local n = 0
		for _, r in ipairs(searchResults) do
			if n >= HL_MAX then break end
			local sb = Instance.new("SelectionBox")
			sb.Color3 = C.accent
			sb.LineThickness = 0.05
			sb.SurfaceColor3 = C.accent
			sb.SurfaceTransparency = 0.8
			if pcall(function() sb.Adornee = r.inst end) and sb.Adornee then -- ชิ้นที่ไม่มีตำแหน่ง (Folder ฯลฯ) ใส่กรอบไม่ได้ ข้าม / items without a position (Folder etc.) are skipped
				sb.Parent = hlFolder
				n = n + 1
			else
				sb:Destroy()
			end
		end
		toast(string.format(T("hlOn"), n))
	end

	-- ---------- Bookmarks (เก็บแยกตาม PlaceId) ----------
	local function bmPath(legacy) return genv.X2ZU_PLACE_DIR(EXPORT_DIR, legacy) .. "/bookmarks.json" end
	do
		if type(isfile) == "function" and type(readfile) == "function" then
			local bp = bmPath()
			local okE, ex = pcall(isfile, bp)
			if not (okE and ex) then -- ไม่เจอในโฟลเดอร์ใหม่ ลองโฟลเดอร์แบบเก่า / not in the new folder, try the old PlaceId-only one
				bp = bmPath(true)
				okE, ex = pcall(isfile, bp)
			end
			if okE and ex then
				local ok, data = pcall(function() return HttpService:JSONDecode(readfile(bp)) end)
				if ok and type(data) == "table" then bookmarks = data end
			end
		end
	end
	local function saveBookmarks()
		if type(writefile) ~= "function" then return end
		ensureDir()
		pcall(writefile, bmPath(), HttpService:JSONEncode(bookmarks))
	end
	local function chainOf(inst)
		local chain, cur = {}, inst
		while cur and cur ~= game do table.insert(chain, 1, cur.Name) cur = cur.Parent end
		return chain
	end
	local function resolve(chain)
		local cur = game
		for i, name in ipairs(chain) do
			local nxt = cur:FindFirstChild(name)
			if not nxt and i == 1 then pcall(function() nxt = game:GetService(name) end) end
			if not nxt then return nil end
			cur = nxt
		end
		return cur
	end
	local function bmLabel(chain)
		local txt = table.concat(chain, ".")
		if #txt > 34 then txt = "…" .. txt:sub(-33) end
		return txt
	end
	local function doBmAdd()
		local inst = selected
		if not inst then toast(T("needSel")) return end
		local chain = chainOf(inst)
		local key = table.concat(chain, "\0")
		for _, b in ipairs(bookmarks) do
			if table.concat(b.chain, "\0") == key then toast(T("bmExists")) return end
		end
		local nm = searchBox.Text or "" -- มีคำในช่องค้นหา = ใช้เป็นชื่อ bookmark / text in the search box becomes the bookmark name
		bookmarks[#bookmarks + 1] = {chain = chain, name = (nm ~= "") and nm or nil}
		saveBookmarks()
		toast(T("bmAdded"))
	end
	local function doBmOpen()
		if #bookmarks == 0 then toast(string.format(T("tBmOpen"), 0)) return end
		local opts = {}
		for i, b in ipairs(bookmarks) do opts[i] = {label = (b.name and ("[" .. b.name .. "] ") or "") .. bmLabel(b.chain), value = i} end
		table.sort(opts, function(a, b) return a.label < b.label end) -- เรียงตามชื่อ = จัดกลุ่มด้วยชื่อ [กลุ่ม] ได้ / sorted by label, so [group] names cluster
		openPicker(string.format(T("tBmOpen"), #bookmarks), opts, nil, function(opt)
			local inst = resolve(bookmarks[opt.value].chain)
			if inst then setSelected(inst, true, true) else toast(T("bmMissing")) end
		end)
	end
	local function doBmClear()
		bookmarks = {}
		saveBookmarks()
		toast(T("bmCleared"))
	end

	-- ---------- Script source / ค่าใน script ----------
	-- ดึงโค้ดของ Script/LocalScript/ModuleScript ที่ client เห็น (ฝั่ง server ไม่เคยส่งมา ดึงไม่ได้)
	-- ใช้ function ของ executor เท่าที่มี: decompile -> .Source -> getscriptbytecode (บอกแค่ขนาด)
	-- ค่าที่รันอยู่จริง: getsenv (ตัวแปร/ฟังก์ชันที่ script ประกาศ) + getconstants/getupvalues ของแต่ละฟังก์ชัน
	-- Reads source of Script/LocalScript/ModuleScript visible to the client (server scripts are never sent, impossible).
	-- Uses whatever the executor has: decompile -> .Source -> getscriptbytecode (size only).
	-- Live values: getsenv (what the script declared) + getconstants/getupvalues per function.
	local VIEW_MAX_LINES = 1500   -- viewer แสดงสูงสุดกี่บรรทัด (ไฟล์ .txt ได้ครบ) / viewer line cap (saved .txt is complete)
	local ENV_MAX = 150           -- รายการใน env/module ที่แสดงสูงสุด / max env entries shown
	local ENV_FUNC_MAX = 40       -- ฟังก์ชันที่ลงรายละเอียด (constants/upvalues) สูงสุด / max functions detailed
	local scriptBusy = false

	local function safeName(inst)
		local ok, n = pcall(function() return inst:GetFullName() end)
		if ok and type(n) == "string" then return n end
		return tostring(inst.Name) .. " (no parent)"
	end
	local function fileSafe(s)
		s = tostring(s):gsub("[^%w_%-%.]", "_")
		if #s > 80 then s = s:sub(-80) end -- เก็บท้าย path เพราะชื่อจริงอยู่ท้าย / keep the tail, the real name is there
		return s
	end
	local function canReadScripts()
		return type(decompile) == "function" or type(getscriptbytecode) == "function"
	end

	-- คืน (โค้ด, วิธีที่ได้) หรือ (nil, เหตุผลที่ล้มเหลว) / returns (source, method) or (nil, failure reason)
	local function getSource(inst)
		local why = "no decompile / .Source / getscriptbytecode"
		if type(decompile) == "function" then
			local ok, src = pcall(decompile, inst)
			if ok and type(src) == "string" and src ~= "" then return src, "decompile" end
			why = "decompile: " .. tostring(ok and "empty result" or src)
		end
		local okS, src2 = pcall(function() return inst.Source end)
		if okS and type(src2) == "string" and src2 ~= "" then return src2, "Source" end
		if type(getscriptbytecode) == "function" then
			local okB, bc = pcall(getscriptbytecode, inst)
			if okB and type(bc) == "string" then
				return "-- (อ่านเป็นโค้ดไม่ได้ ได้แค่ bytecode " .. #bc .. " bytes / only bytecode, " .. #bc .. " bytes, no readable source)\n-- " .. why, "bytecode"
			end
		end
		return nil, why
	end

	local function brief(v)
		local t = typeof(v)
		if t == "string" then
			local s = v:gsub("[\r\n]", " ")
			if #s > 80 then s = s:sub(1, 80) .. "..." end
			return '"' .. s .. '"'
		elseif t == "table" then
			local n = 0
			pcall(function() for _ in pairs(v) do n = n + 1 if n > 9999 then break end end end)
			return "table(" .. n .. ")"
		elseif t == "Instance" then
			return safeName(v) .. " [" .. v.ClassName .. "]"
		end
		return tostring(v)
	end

	-- รายละเอียดฟังก์ชัน: ชื่อ/บรรทัด/จำนวน upvalue/constants / function details: name, line, upvalue count, constants
	local function funcDetail(f)
		local parts = {}
		local okL, line = pcall(debug.info, f, "l")
		if okL and line then parts[#parts + 1] = "line " .. tostring(line) end
		if type(getupvalues) == "function" then
			local okU, ups = pcall(getupvalues, f)
			if okU and type(ups) == "table" then
				local n = 0
				for _ in pairs(ups) do n = n + 1 end
				parts[#parts + 1] = n .. " upvalues"
			end
		end
		local out = table.concat(parts, ", ")
		if type(getconstants) == "function" then
			local okC, cs = pcall(getconstants, f)
			if okC and type(cs) == "table" then
				local shown = {}
				for _, c in pairs(cs) do
					if type(c) == "string" or type(c) == "number" then
						shown[#shown + 1] = (type(c) == "string") and ('"' .. c:gsub("[\r\n]", " "):sub(1, 40) .. '"') or tostring(c)
						if #shown >= 25 then break end
					end
				end
				if #shown > 0 then out = out .. "\n        constants: " .. table.concat(shown, ", ") end
			end
		end
		return out
	end

	-- สรุปตาราง (env ของ script หรือค่าที่ module คืนมา) เป็นข้อความ / summarise a table as text
	local function dumpTable(tbl, title)
		local entries = {}
		local okI = pcall(function()
			for k, v in pairs(tbl) do entries[#entries + 1] = {k = tostring(k), v = v} end
		end)
		if not okI then return "-- " .. title .. ": cannot iterate" end
		table.sort(entries, function(a, b) return a.k < b.k end)
		local out = {"-- " .. title .. " (" .. #entries .. " entries)"}
		local funcs = 0
		for i, e in ipairs(entries) do
			if i > ENV_MAX then out[#out + 1] = "-- ... (+" .. (#entries - ENV_MAX) .. " more)" break end
			if type(e.v) == "function" then
				out[#out + 1] = e.k .. " = function  " .. (select(2, pcall(funcDetail, e.v)) or "")
				funcs = funcs + 1
				if funcs == ENV_FUNC_MAX + 1 then out[#out + 1] = "-- (function detail limit reached)" end
			else
				out[#out + 1] = e.k .. " = " .. brief(e.v)
			end
		end
		return table.concat(out, "\n")
	end

	local function liveValues(inst)
		if inst:IsA("ModuleScript") then
			local loaded = false
			if type(getloadedmodules) == "function" then
				pcall(function() for _, m in ipairs(getloadedmodules()) do if m == inst then loaded = true break end end end)
			end
			-- ไม่ require ตัวที่ยังไม่ถูกโหลด เพราะจะไปรันโค้ดของเกมเอง / never require an unloaded module, that would run game code
			if not loaded then return "-- ModuleScript not loaded yet, live values skipped (not run on purpose)" end
			local ok, res = pcall(require, inst)
			if not ok then return "-- require failed: " .. tostring(res) end
			if type(res) == "table" then return dumpTable(res, "module return value") end
			return "-- module returned " .. brief(res)
		end
		if type(getsenv) ~= "function" then return "-- no getsenv in this executor" end
		local ok, env = pcall(getsenv, inst)
		if not ok or type(env) ~= "table" then return "-- getsenv: " .. tostring(env) .. " (script not running?)" end
		return dumpTable(env, "script environment (getsenv)")
	end

	local function scriptHeader(inst, how)
		local out = {"-- Path:   " .. safeName(inst), "-- Class:  " .. inst.ClassName, "-- Method: " .. tostring(how)}
		pcall(function() if inst:IsA("BaseScript") then out[#out + 1] = "-- Enabled/RunContext: " .. tostring(inst.Enabled) .. " / " .. tostring(inst.RunContext) end end)
		if type(getscripthash) == "function" then
			local okH, h = pcall(getscripthash, inst)
			if okH and h then out[#out + 1] = "-- Hash:   " .. tostring(h) end
		end
		return table.concat(out, "\n")
	end

	-- ดู source + ค่าที่รันอยู่ ของ script ที่เลือก / view source + live values of the selected script
	local function doScriptView()
		local inst = selected
		if not inst or not inst:IsA("LuaSourceContainer") then toast(T("scriptNeed")) return end
		if scriptBusy then return end
		scriptBusy = true
		toast(T("scriptWorking"))
		task.spawn(function()
			local src, how = getSource(inst)
			local parts = {scriptHeader(inst, src and how or "FAILED")}
			if src then
				parts[#parts + 1] = "\n" .. src
			else
				parts[#parts + 1] = "\n-- ดึงโค้ดไม่ได้ / cannot get source: " .. tostring(how)
			end
			local okV, live = pcall(liveValues, inst)
			parts[#parts + 1] = "\n\n" .. string.rep("-", 40) .. "\n" .. (okV and live or ("-- live values error: " .. tostring(live)))
			local full = table.concat(parts, "\n")
			scriptBusy = false
			-- viewer จำกัดจำนวนบรรทัด แต่ปุ่ม Save .txt เก็บครบ / viewer is capped, the Save .txt button keeps everything
			local lines, n = {}, 0
			for line in (full .. "\n"):gmatch("(.-)\n") do
				n = n + 1
				if n <= VIEW_MAX_LINES then lines[n] = line end
			end
			local shown = table.concat(lines, "\n")
			if n > VIEW_MAX_LINES then
				shown = shown .. "\n... (" .. (n - VIEW_MAX_LINES) .. " more lines, use Save .txt for the full text)"
			end
			openTextViewer(string.format(T("scriptTitle"), inst.Name), shown, "script_" .. fileSafe(inst.Name))
		end)
	end

	local function collectScripts()
		local list, seen = {}, {}
		local function add(s)
			if typeof(s) == "Instance" and not seen[s] and s:IsA("LuaSourceContainer") then seen[s] = true list[#list + 1] = s end
		end
		if type(getscripts) == "function" then pcall(function() for _, s in ipairs(getscripts()) do add(s) end end) end
		if type(getloadedmodules) == "function" then pcall(function() for _, s in ipairs(getloadedmodules()) do add(s) end end) end
		pcall(function() for _, d in ipairs(game:GetDescendants()) do add(d) end end)
		return list
	end

	-- ดึง source ทุก script ลง MiniDex/<PlaceId>/scripts/ + _report.txt สรุปว่าอันไหนสำเร็จ/ล้มเหลว
	-- dump every readable script to MiniDex/<PlaceId>/scripts/ + _report.txt telling which worked / failed
	local function doScriptAll()
		if scriptBusy then return end
		if not canReadScripts() then toast(T("scriptNoApi")) return end
		if type(writefile) ~= "function" then toast(T("expNoFs")) return end
		scriptBusy = true
		task.spawn(function()
			local list = collectScripts()
			local dir = ensureDir() .. "/scripts"
			if type(makefolder) == "function" then pcall(makefolder, dir) end
			local rep = {"-- Script export report  " .. os.date("%Y-%m-%d %H:%M:%S"), "-- PlaceId " .. tostring(game.PlaceId) .. ", " .. #list .. " scripts found", ""}
			local okN, failN = 0, 0
			for i, s in ipairs(list) do
				local src, how = getSource(s)
				local fname = string.format("%04d_%s.lua", i, fileSafe(safeName(s)))
				if src and pcall(writefile, dir .. "/" .. fname, scriptHeader(s, how) .. "\n\n" .. src) then
					okN = okN + 1
					rep[#rep + 1] = "OK    " .. fname .. "  [" .. how .. "]"
				else
					failN = failN + 1
					rep[#rep + 1] = "FAIL  " .. safeName(s) .. "  [" .. s.ClassName .. "]  " .. tostring(src and "write failed" or how)
				end
				if i % 5 == 0 then task.wait() end -- ไม่ให้เกมค้าง / keep the game responsive
				if i % 25 == 0 then toast(string.format(T("scriptBusy"), i, #list)) end
			end
			rep[#rep + 1] = ""
			rep[#rep + 1] = "-- " .. okN .. " ok, " .. failN .. " failed"
			pcall(writefile, dir .. "/_report.txt", table.concat(rep, "\n"))
			scriptBusy = false
			toast(string.format(T("scriptDone"), okN, failN))
		end)
	end

	-- ---------- เครื่องมือเสริมสำหรับ script: grep / remote refs / snapshot+diff / asset IDs ----------
	-- ทุกอย่างใช้ srcCache (source ของ script ที่ดึงมาแล้ว) เพื่อไม่ต้อง decompile ซ้ำ
	-- All of these share srcCache (already decompiled sources) so nothing is decompiled twice.
	local GREP_MAX = 300          -- ผล grep สูงสุด / max grep hits
	local DIFF_SCRIPT_LINES = 40  -- บรรทัดที่เปลี่ยนที่แสดงต่อ script / changed lines shown per script
	local srcCache = {}           -- srcCache[inst] = source text, หรือ false = ดึงไม่ได้ / or false = unreadable
	local SNAP_MARK = "\n=====SCRIPT:"   -- ตัวคั่นไฟล์ snapshot / separator inside the snapshot file
	local SNAP_END = "=====\n"

	-- รันงานหนักแบบ async ครั้งละหนึ่งงาน / run one heavy job at a time, off the main thread
	local function async(fn)
		if scriptBusy then return end
		scriptBusy = true
		task.spawn(function()
			local ok, err = pcall(fn)
			scriptBusy = false
			if not ok then warn("MiNiDex script tool: " .. tostring(err)) toast(T("expFail")) end
		end)
	end

	-- ดึง source ทุก script เข้า srcCache (ข้ามตัวที่มีแล้ว) แล้วคืนรายการ script
	-- load every script's source into srcCache (skips cached ones) and return the script list
	local function loadAllSources()
		local list = collectScripts()
		for i, s in ipairs(list) do
			if srcCache[s] == nil then
				local src, how = getSource(s)
				srcCache[s] = (src and how ~= "bytecode") and src or false
			end
			if i % 5 == 0 then task.wait() end
			if i % 25 == 0 then toast(string.format(T("scriptBusy"), i, #list)) end
		end
		return list
	end

	local function needReader()
		if not canReadScripts() then toast(T("scriptNoApi")) return false end
		return true
	end

	-- ---------- 1) grep ----------
	local function doGrep()
		local q = searchBox.Text or ""
		if q == "" then toast(T("grepNeed")) return end
		if not needReader() then return end
		async(function()
			local list = loadAllSources()
			local low = q:lower()
			local out, hits, files = {}, 0, 0
			for _, s in ipairs(list) do
				local src = srcCache[s]
				if src then
					local ln, any = 0, false
					for line in (src .. "\n"):gmatch("(.-)\n") do
						ln = ln + 1
						if line:lower():find(low, 1, true) then
							if not any then any = true files = files + 1 end
							hits = hits + 1
							if hits <= GREP_MAX then
								out[#out + 1] = safeName(s) .. ":" .. ln .. ":  " .. line:gsub("^%s+", ""):sub(1, 140)
							end
						end
					end
				end
			end
			local head = string.format("-- grep \"%s\": %d hits in %d scripts (%d scripts scanned)", q, hits, files, #list)
			if hits > GREP_MAX then head = head .. string.format("  [showing first %d]", GREP_MAX) end
			scriptBusy = false
			openTextViewer(T("grepTitle"), head .. "\n\n" .. table.concat(out, "\n"), "grep_" .. fileSafe(q))
		end)
	end

	-- ---------- 2) script ไหนเรียก remote ตัวไหน ----------
	-- จับคู่ "ชื่อ" ของ RemoteEvent/RemoteFunction กับคำ/สตริงใน source (ไม่ได้แปลว่าเรียกจริงเสมอ ชื่อทั่วไปอย่าง "Event" จะมั่ว)
	-- matches remote NAMES against words/strings in the source (a hit is a hint, not proof; generic names like "Event" are noisy)
	local function doRemoteRefs()
		if not needReader() then return end
		async(function()
			local remotes, byName = {}, {}
			pcall(function()
				for _, d in ipairs(game:GetDescendants()) do
					if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d.ClassName == "UnreliableRemoteEvent" then
						remotes[#remotes + 1] = d
						byName[d.Name] = byName[d.Name] or {}
						table.insert(byName[d.Name], d)
					end
				end
			end)
			local list = loadAllSources()
			local refs = {} -- refs[name] = { {script=, line=, text=}, ... }
			for i, s in ipairs(list) do
				local src = srcCache[s]
				if src then
					local ln, seenHere = 0, {}
					for line in (src .. "\n"):gmatch("(.-)\n") do
						ln = ln + 1
						local function test(w)
							if byName[w] and not seenHere[w] then
								seenHere[w] = true
								refs[w] = refs[w] or {}
								table.insert(refs[w], {s = s, line = ln, text = line:gsub("^%s+", ""):sub(1, 110)})
							end
						end
						for w in line:gmatch("[%w_]+") do test(w) end
						for w in line:gmatch('"([^"]+)"') do test(w) end
						for w in line:gmatch("'([^']+)'") do test(w) end
					end
				end
				if i % 10 == 0 then task.wait() end
			end
			local names = {}
			for n in pairs(refs) do names[#names + 1] = n end
			table.sort(names)
			local out = {string.format("-- %d remotes in game, %d have a matching name in some script source", #remotes, #names), ""}
			for _, n in ipairs(names) do
				for _, r in ipairs(byName[n]) do out[#out + 1] = r.ClassName .. "  " .. safeName(r) end
				for _, h in ipairs(refs[n]) do
					out[#out + 1] = "    <- " .. safeName(h.s) .. ":" .. h.line .. "   " .. h.text
				end
				out[#out + 1] = ""
			end
			if #names == 0 then out[#out + 1] = "(none: sources may be obfuscated, or the remotes are built from strings)" end
			scriptBusy = false
			openTextViewer(T("refTitle"), table.concat(out, "\n"), "remoterefs")
		end)
	end

	-- ---------- 3) Snapshot / Diff source ของทุก script (เก็บไฟล์ ข้ามวัน/ข้ามอัปเดตได้) ----------
	local function snapFile() return ensureDir() .. "/scriptsnap.txt" end
	local function snapReadPath() -- ไฟล์ snapshot เดิมอยู่โฟลเดอร์ไหน (ใหม่ก่อน แล้วค่อยแบบเก่า) / where the existing snapshot is (new folder first, then the old one)
		local p = snapFile()
		local okF, has = pcall(isfile, p)
		if okF and has then return p end
		return genv.X2ZU_PLACE_DIR(EXPORT_DIR, true) .. "/scriptsnap.txt"
	end

	local function doScriptSnap()
		if not needReader() then return end
		if type(writefile) ~= "function" then toast(T("expNoFs")) return end
		async(function()
			local list = loadAllSources()
			local parts, n = {"-- MiNiDex script snapshot " .. os.date("%Y-%m-%d %H:%M:%S")}, 0
			for _, s in ipairs(list) do
				local src = srcCache[s]
				if src then
					n = n + 1
					parts[#parts + 1] = SNAP_MARK .. safeName(s) .. SNAP_END .. src
				end
			end
			local ok = pcall(writefile, snapFile(), table.concat(parts, "\n"))
			toast(ok and string.format(T("snapSaved"), n, snapFile()) or T("expFail"))
		end)
	end

	-- อ่านไฟล์ snapshot กลับเป็น {path = source} / parse the snapshot file back into {path = source}
	local function readSnap()
		if type(readfile) ~= "function" or type(isfile) ~= "function" then return nil end
		local okF, has = pcall(isfile, snapReadPath())
		if not okF or not has then return nil end
		local okR, text = pcall(readfile, snapReadPath())
		if not okR or type(text) ~= "string" then return nil end
		local items, header = {}, text:match("^%-%- [^\n]*") or ""
		local pos = 1
		while true do
			local a, b, path = text:find(SNAP_MARK .. "(.-)" .. SNAP_END, pos)
			if not a then break end
			local nextA = text:find(SNAP_MARK, b + 1, true)
			local body = text:sub(b + 1, (nextA or #text + 1) - 1)
			if nextA then body = body:gsub("\n$", "") end -- ตัด \n ที่ตอนเขียนใช้คั่น (ตัวสุดท้ายไม่มี) / strip the join newline (the last entry has none)
			items[path] = body
			pos = nextA or #text + 1
		end
		return items, header
	end

	-- เทียบทีละบรรทัดแบบนับจำนวน (ไม่ใช่ LCS เต็มรูปแบบ แต่พอให้เห็นว่าบรรทัดไหนหาย/เพิ่ม)
	-- line multiset diff (not a full LCS, good enough to see which lines were removed/added)
	local function lineDiff(a, b)
		local cnt = {}
		for line in (a .. "\n"):gmatch("(.-)\n") do cnt[line] = (cnt[line] or 0) + 1 end
		local added = {}
		for line in (b .. "\n"):gmatch("(.-)\n") do
			if (cnt[line] or 0) > 0 then cnt[line] = cnt[line] - 1 else added[#added + 1] = line end
		end
		local removed = {}
		for line in (a .. "\n"):gmatch("(.-)\n") do
			if (cnt[line] or 0) > 0 then cnt[line] = cnt[line] - 1 removed[#removed + 1] = line end
		end
		return removed, added
	end

	local function doScriptDiff()
		if not needReader() then return end
		local old, header = readSnap()
		if not old then toast(T("diffNoSnap")) return end
		async(function()
			local list = loadAllSources()
			local nowItems, nowCount = {}, 0
			for _, s in ipairs(list) do
				if srcCache[s] then nowItems[safeName(s)] = srcCache[s] nowCount = nowCount + 1 end
			end
			local changed, new, gone = {}, {}, {}
			for path, src in pairs(nowItems) do
				if old[path] == nil then new[#new + 1] = path
				elseif old[path] ~= src then changed[#changed + 1] = path end
			end
			for path in pairs(old) do if nowItems[path] == nil then gone[#gone + 1] = path end end
			table.sort(changed) table.sort(new) table.sort(gone)
			local out = {"-- old: " .. header, string.format("-- %d changed, %d new, %d deleted (now %d scripts readable)", #changed, #new, #gone, nowCount), ""}
			for _, p in ipairs(changed) do
				out[#out + 1] = "CHANGED " .. p
				local removed, added = lineDiff(old[p], nowItems[p])
				for i, l in ipairs(removed) do
					if i > DIFF_SCRIPT_LINES then out[#out + 1] = "   ... (+" .. (#removed - DIFF_SCRIPT_LINES) .. " more removed)" break end
					out[#out + 1] = "   - " .. l:sub(1, 140)
				end
				for i, l in ipairs(added) do
					if i > DIFF_SCRIPT_LINES then out[#out + 1] = "   ... (+" .. (#added - DIFF_SCRIPT_LINES) .. " more added)" break end
					out[#out + 1] = "   + " .. l:sub(1, 140)
				end
				out[#out + 1] = ""
			end
			for _, p in ipairs(new) do out[#out + 1] = "NEW     " .. p end
			for _, p in ipairs(gone) do out[#out + 1] = "DELETED " .. p end
			scriptBusy = false
			openTextViewer(T("sdiffTitle"), table.concat(out, "\n"), "scriptdiff")
		end)
	end

	-- ---------- 4) รวบรวม asset ID ทั้งเกม ----------
	-- property ที่เก็บ asset แยกตาม class / which properties hold assets, per class
	local ASSET_PROPS = {
		MeshPart = {"MeshId", "TextureID"}, SpecialMesh = {"MeshId", "TextureId"}, FileMesh = {"MeshId", "TextureId"},
		Decal = {"Texture"}, Texture = {"Texture"}, Sound = {"SoundId"}, Animation = {"AnimationId"},
		ImageLabel = {"Image"}, ImageButton = {"Image", "HoverImage", "PressedImage"},
		ParticleEmitter = {"Texture"}, Beam = {"Texture"}, Trail = {"Texture"},
		Shirt = {"ShirtTemplate"}, Pants = {"PantsTemplate"}, ShirtGraphic = {"Graphic"},
		Sky = {"SkyboxBk", "SkyboxDn", "SkyboxFt", "SkyboxLf", "SkyboxRt", "SkyboxUp", "MoonTextureId", "SunTextureId"},
		SurfaceAppearance = {"ColorMap", "NormalMap", "MetalnessMap", "RoughnessMap"},
		Clouds = {}, Tool = {"TextureId"}, Accessory = {}, Smoke = {}, Highlight = {},
	}
	local function doAssets()
		async(function()
			local found = {} -- found[id] = {n = count, props = {}, paths = {}}
			local function note(val, prop, inst)
				if type(val) ~= "string" or val == "" then return end
				local id = val:match("rbxassetid://(%d+)") or val:match("[%?=](%d+)$") or val:match("^(%d+)$")
				local key = id and ("rbxassetid://" .. id) or (val:find("://", 1, true) and val or nil)
				if not key then return end
				local f = found[key]
				if not f then f = {n = 0, props = {}, paths = {}} found[key] = f end
				f.n = f.n + 1
				f.props[prop] = true
				if #f.paths < 3 then f.paths[#f.paths + 1] = safeName(inst) end
			end
			local descendants = {}
			pcall(function() descendants = game:GetDescendants() end)
			for i, d in ipairs(descendants) do
				local props = ASSET_PROPS[d.ClassName]
				if props then
					for _, p in ipairs(props) do
						local ok, v = pcall(function() return d[p] end)
						if ok then note(v, d.ClassName .. "." .. p, d) end
					end
				end
				if i % 1500 == 0 then task.wait() end
			end
			-- รวม ID ที่เขียนไว้ในโค้ดด้วย ถ้าเคยดึง source ไว้แล้ว (ไม่ดึงใหม่ให้ช้า) / also IDs hardcoded in already-loaded sources
			local fromSrc = 0
			for s, src in pairs(srcCache) do
				if src then
					for id in src:gmatch("rbxassetid://(%d+)") do note("rbxassetid://" .. id, "script", s) fromSrc = fromSrc + 1 end
				end
			end
			local keys = {}
			for k in pairs(found) do keys[#keys + 1] = k end
			table.sort(keys, function(a, b) if found[a].n ~= found[b].n then return found[a].n > found[b].n end return a < b end)
			local out = {string.format("-- %d unique assets (%d IDs from loaded script sources; load sources via grep/dump first to include more)", #keys, fromSrc), ""}
			for _, k in ipairs(keys) do
				local f = found[k]
				local props = {}
				for p in pairs(f.props) do props[#props + 1] = p end
				table.sort(props)
				out[#out + 1] = string.format("%s  x%d  [%s]", k, f.n, table.concat(props, ", "))
				out[#out + 1] = "    " .. table.concat(f.paths, "  |  ")
			end
			scriptBusy = false
			openTextViewer(T("assetTitle"), table.concat(out, "\n"), "assets")
		end)
	end

	-- ---------- ดูลึก: Attribute/Tag, connections, getgc, hidden props, require map ----------
	-- ทุกอย่างอ่านอย่างเดียว ไม่แก้อะไรในเกม (ยกเว้นไม่มี) / everything here is read-only, nothing in the game is modified
	local RESULT_MAX = 120

	-- (A) Attribute / Tag ทั้งเกม: เกมสมัยใหม่เก็บ config (ค่า drop, ราคา ฯลฯ) ไว้ตรงนี้เยอะ
	-- (A) every Attribute and Tag in the game: modern games keep a lot of config (drop rates, prices...) here
	local function doAttrTags()
		async(function()
			local attrs, tags = {}, {}
			local descendants = {}
			pcall(function() descendants = game:GetDescendants() end)
			for i, d in ipairs(descendants) do
				local okA, a = pcall(function() return d:GetAttributes() end)
				if okA and type(a) == "table" then
					for k, v in pairs(a) do
						local e = attrs[k]
						if not e then e = {n = 0, vals = {}, nvals = 0, paths = {}} attrs[k] = e end
						e.n = e.n + 1
						local bv = brief(v)
						if not e.vals[bv] and e.nvals < 5 then e.vals[bv] = true e.nvals = e.nvals + 1 end
						if #e.paths < 3 then e.paths[#e.paths + 1] = safeName(d) end
					end
				end
				if CollectionService then
					local okT, t = pcall(function() return CollectionService:GetTags(d) end)
					if okT and type(t) == "table" then
						for _, tg in ipairs(t) do
							local e = tags[tg]
							if not e then e = {n = 0, paths = {}} tags[tg] = e end
							e.n = e.n + 1
							if #e.paths < 3 then e.paths[#e.paths + 1] = safeName(d) end
						end
					end
				end
				if i % 1500 == 0 then task.wait() end
			end
			local function sortedNames(t)
				local out = {}
				for k in pairs(t) do out[#out + 1] = k end
				table.sort(out, function(a, b) if t[a].n ~= t[b].n then return t[a].n > t[b].n end return tostring(a) < tostring(b) end)
				return out
			end
			local out = {}
			local an = sortedNames(attrs)
			out[#out + 1] = "== ATTRIBUTES (" .. #an .. " names) =="
			for _, k in ipairs(an) do
				local e = attrs[k]
				local vals = {}
				for v in pairs(e.vals) do vals[#vals + 1] = v end
				table.sort(vals)
				out[#out + 1] = string.format("%s  x%d   values: %s", k, e.n, table.concat(vals, ", "))
				out[#out + 1] = "    " .. table.concat(e.paths, "  |  ")
			end
			local tn = sortedNames(tags)
			out[#out + 1] = ""
			out[#out + 1] = "== TAGS (" .. #tn .. " tags) =="
			for _, k in ipairs(tn) do
				out[#out + 1] = string.format("%s  x%d", k, tags[k].n)
				out[#out + 1] = "    " .. table.concat(tags[k].paths, "  |  ")
			end
			scriptBusy = false
			openTextViewer(T("attrTitle"), table.concat(out, "\n"), "attrs_tags")
		end)
	end

	-- (B) connections: ใครผูก function อะไรกับ event/remote ที่เลือก แล้วมาจาก script ไหน
	-- (B) connections: which functions are connected to the selected event/remote, and from which script
	local SIGNALS_BY_CLASS = {
		RemoteEvent = {"OnClientEvent"}, UnreliableRemoteEvent = {"OnClientEvent"}, BindableEvent = {"Event"},
		ProximityPrompt = {"Triggered", "PromptButtonHoldBegan", "PromptButtonHoldEnded"}, ClickDetector = {"MouseClick", "RightMouseClick"},
		TextButton = {"Activated", "MouseButton1Click", "MouseButton1Down"}, ImageButton = {"Activated", "MouseButton1Click", "MouseButton1Down"},
		Humanoid = {"Died", "HealthChanged", "Touched"}, BasePart = {"Touched"}, Tool = {"Activated", "Equipped", "Unequipped"},
		TextBox = {"FocusLost", "Focused"}, Sound = {"Ended", "Played"},
	}
	local function doConnections()
		if type(getconnections) ~= "function" then toast(T("noGetconn")) return end
		local inst = selected
		if not inst then toast(T("needOne")) return end
		local names = {}
		for cls, list in pairs(SIGNALS_BY_CLASS) do
			if inst:IsA(cls) then for _, n in ipairs(list) do names[#names + 1] = n end end
		end
		if #names == 0 then toast(T("noSignals")) return end
		table.sort(names)
		local out = {"-- " .. safeName(inst) .. "  [" .. inst.ClassName .. "]", ""}
		local seenName = {}
		for _, sigName in ipairs(names) do
			if not seenName[sigName] then
				seenName[sigName] = true
				local okS, sig = pcall(function() return inst[sigName] end)
				local okC, conns = false, nil
				if okS then okC, conns = pcall(getconnections, sig) end
				if okC and type(conns) == "table" then
					out[#out + 1] = sigName .. "  (" .. #conns .. " connections)"
					for i, c in ipairs(conns) do
						local f
						pcall(function() f = c.Function end)
						local line = string.format("  [%d] enabled=%s", i, tostring((function() local ok, e = pcall(function() return c.Enabled end) return ok and e end)()))
						if type(f) == "function" then
							local okL, ln = pcall(debug.info, f, "l")
							local okSrc, scr = pcall(function() local e = getfenv(f) return e and e.script end)
							line = line .. "  line=" .. tostring(okL and ln or "?")
							if okSrc and typeof(scr) == "Instance" then line = line .. "  script=" .. safeName(scr) end
							out[#out + 1] = line
							local okD, det = pcall(funcDetail, f)
							if okD and det ~= "" then out[#out + 1] = "        " .. det end
						else
							out[#out + 1] = line .. "  (not a Lua function, engine-side)"
						end
					end
					out[#out + 1] = ""
				end
			end
		end
		openTextViewer(T("connTitle"), table.concat(out, "\n"), "connections_" .. fileSafe(inst.Name))
	end

	-- (C) ค้นค่าใน memory ด้วย getgc: ค่าตัวเลขหรือข้อความจากช่องค้นหา -> table/key ที่เก็บค่านั้น
	-- (C) value search through getgc: number/text from the search box -> the tables/keys holding that value
	local function doGcSearch()
		if type(getgc) ~= "function" then toast(T("noGetgc")) return end
		local q = searchBox.Text or ""
		if q == "" then toast(T("grepNeed")) return end
		local qn = tonumber(q)
		async(function()
			local okG, objs = pcall(getgc, true)
			if not okG or type(objs) ~= "table" then scriptBusy = false toast(T("expFail")) return end
			local out, hits = {}, 0
			for i, o in ipairs(objs) do
				if type(o) == "table" then
					pcall(function()
						for k, v in pairs(o) do
							local match = false
							if qn and type(v) == "number" then match = math.abs(v - qn) < 1e-6
							elseif not qn and type(v) == "string" then match = v:lower():find(q:lower(), 1, true) ~= nil end
							if match then
								hits = hits + 1
								if hits <= RESULT_MAX then
									out[#out + 1] = string.format("%s  [%s] = %s", brief(o), tostring(k), brief(v))
								end
								break -- หนึ่ง table แสดงแค่รายการแรก / one line per table
							end
						end
					end)
				elseif type(o) == "function" and not qn then
					local okN, nm = pcall(debug.info, o, "n")
					if okN and type(nm) == "string" and nm ~= "" and nm:lower() == q:lower() then
						hits = hits + 1
						if hits <= RESULT_MAX then out[#out + 1] = "function " .. nm .. "  " .. tostring((select(2, pcall(funcDetail, o)))) end
					end
				end
				if i % 2000 == 0 then task.wait() end
			end
			local head = string.format("-- getgc search \"%s\": %d hits (%d objects scanned)", q, hits, #objs)
			if hits > RESULT_MAX then head = head .. string.format("  [first %d shown]", RESULT_MAX) end
			scriptBusy = false
			openTextViewer(T("gcTitle"), head .. "\n\n" .. table.concat(out, "\n"), "gcsearch_" .. fileSafe(q))
		end)
	end

	-- (D) property ที่ซ่อนอยู่ (ที่ Properties ปกติไม่โชว์) เท่าที่ executor อ่านได้ / hidden properties the executor can read
	local HIDDEN_BY_CLASS = {
		BasePart = {"NetworkOwnerV3"}, Player = {"SimulationRadius", "MaximumSimulationRadius"}, Humanoid = {"InternalBodyScale"},
	}
	local function doHidden()
		local inst = selected
		if not inst then toast(T("needOne")) return end
		local out = {"-- " .. safeName(inst) .. "  [" .. inst.ClassName .. "]", ""}
		if type(gethiddenproperty) ~= "function" then out[#out + 1] = "-- no gethiddenproperty in this executor" end
		if type(isnetworkowner) == "function" and inst:IsA("BasePart") then
			local ok, own = pcall(isnetworkowner, inst)
			out[#out + 1] = "isnetworkowner (we control this part): " .. tostring(ok and own or "error")
		end
		local tried = 0
		if type(gethiddenproperty) == "function" then
			for cls, props in pairs(HIDDEN_BY_CLASS) do
				if inst:IsA(cls) then
					for _, p in ipairs(props) do
						tried = tried + 1
						local ok, v = pcall(gethiddenproperty, inst, p)
						out[#out + 1] = p .. " = " .. (ok and brief(v) or ("(not readable: " .. tostring(v) .. ")"))
					end
				end
			end
		end
		if tried == 0 and #out <= 3 then out[#out + 1] = "(no known hidden properties for this class)" end
		openTextViewer(T("hiddenTitle"), table.concat(out, "\n"), "hidden_" .. fileSafe(inst.Name))
	end

	-- (E) require map: script ไหนเรียก require อะไร + module ไหนถูกใช้โดยใคร (ดูจาก source ที่ดึงมา)
	-- (E) require map: which script requires what, and which module is used by whom (from the loaded sources)
	local function doRequireMap()
		if not needReader() then return end
		async(function()
			local list = loadAllSources()
			local modules = {}
			for _, s in ipairs(list) do
				if s:IsA("ModuleScript") then
					modules[s.Name] = modules[s.Name] or {}
					table.insert(modules[s.Name], s)
				end
			end
			local forward, usedBy = {}, {}
			for _, s in ipairs(list) do
				local src = srcCache[s]
				if src then
					local ln = 0
					for line in (src .. "\n"):gmatch("(.-)\n") do
						ln = ln + 1
						for expr in line:gmatch("require%s*%((.-)%)") do
							local target = expr:match('"([^"]+)"%s*$') or expr:match("([%w_]+)%s*$") or expr
							forward[#forward + 1] = safeName(s) .. ":" .. ln .. "   require(" .. expr:sub(1, 80) .. ")"
							if modules[target] then
								usedBy[target] = usedBy[target] or {}
								table.insert(usedBy[target], safeName(s))
							end
						end
					end
				end
			end
			local out = {string.format("-- %d require() calls found, %d ModuleScripts known", #forward, (function() local n = 0 for _ in pairs(modules) do n = n + 1 end return n end)()), "", "== USED BY =="}
			local names = {}
			for n in pairs(usedBy) do names[#names + 1] = n end
			table.sort(names, function(a, b) return #usedBy[a] > #usedBy[b] end)
			for _, n in ipairs(names) do
				out[#out + 1] = n .. "  (" .. #usedBy[n] .. ")"
				local seen = {}
				for i, user in ipairs(usedBy[n]) do
					if not seen[user] and i <= 15 then seen[user] = true out[#out + 1] = "    <- " .. user end
				end
			end
			out[#out + 1] = ""
			out[#out + 1] = "== ALL require() CALLS =="
			for i, l in ipairs(forward) do
				if i > 400 then out[#out + 1] = "... (+" .. (#forward - 400) .. " more)" break end
				out[#out + 1] = l
			end
			scriptBusy = false
			openTextViewer(T("reqTitle"), table.concat(out, "\n"), "requiremap")
		end)
	end

	-- ---------- Export ชนิดเฉพาะ + HTML ----------
	-- toast ความคืบหน้าแบบหน่วง: buildTextTree เรียกทุก 200 node ถ้าไม่หน่วงจะท่วมจอ / throttled progress toast (buildTextTree fires every 200 nodes)
	local lastProgToast = 0
	local function progToast(n)
		local now = os.clock()
		if now - lastProgToast > 0.6 then
			lastProgToast = now
			toast(string.format(T("expBusy"), n))
		end
	end
	-- ตัวสร้าง tree/save อยู่คนละ IIFE กับส่วน export หลัก → รับผ่าน genv (เดิมอ้างอิง global ที่ไม่มีค่า = ปุ่มล้มเหลวเสมอ)
	-- the export core lives in another IIFE; previously these calls resolved to nil globals so Export UI / Export HTML always failed
	local buildTextTree = genv.X2ZU_BUILD_TEXT_TREE
	local saveExport = genv.X2ZU_SAVE_EXPORT
	-- UI อย่างเดียว: PlayerGui + StarterGui ลงโฟลเดอร์ UI / UI only: PlayerGui + StarterGui into a UI folder
	local function doExportUI()
		async(function()
			local roots = {}
			pcall(function()
				local lp = game:GetService("Players").LocalPlayer
				local pg = lp and lp:FindFirstChildOfClass("PlayerGui")
				if pg then roots[#roots + 1] = pg end
				roots[#roots + 1] = game:GetService("StarterGui")
			end)
			if #roots == 0 then scriptBusy = false toast(T("expFail")) return end
			local saved = 0
			for _, mode in ipairs({"names", "props"}) do
				local ok, text = pcall(buildTextTree, mode, progToast, roots)
				if ok and type(text) == "string" and text ~= "" and saveExport(mode, text, roots, "UI") then saved = saved + 1 end
				task.wait()
			end
			scriptBusy = false
			toast(saved > 0 and string.format(T("uiDone"), saved) or T("expFail"))
		end)
	end

	-- HTML ไฟล์เดียว ค้นหาได้ (เปิดในเบราว์เซอร์ที่เครื่อง) / one searchable HTML file (open it in a browser)
	local function doExportHtml()
		if type(writefile) ~= "function" then toast(T("expNoFs")) return end
		async(function()
			local roots = {game}
			local ok, text = pcall(buildTextTree, "props", progToast, roots)
			if not ok or type(text) ~= "string" or text == "" then scriptBusy = false toast(T("expFail")) return end
			-- ฝังข้อความเป็น JS string / embed the text as a JS string
			local js = text:gsub("\\", "\\\\"):gsub('"', '\\"'):gsub("\r", ""):gsub("\n", "\\n"):gsub("</", "<\\/")
			local html = table.concat({
				'<!doctype html><meta charset="utf-8"><title>MiNiDex ', tostring(game.PlaceId), '</title>',
				'<style>body{background:#16181d;color:#e6e6e6;font:13px monospace;margin:12px}input{width:100%;padding:8px;font-size:15px;background:#222;color:#fff;border:1px solid #555}pre{white-space:pre-wrap}</style>',
				'<input id=q placeholder="search (case-insensitive) ..."><div id=info></div><pre id=out></pre>',
				'<script>const L="', js, '".split("\\n");const q=document.getElementById("q"),o=document.getElementById("out"),i=document.getElementById("info");',
				'function r(){const t=q.value.toLowerCase();let m=[];for(const l of L){if(!t||l.toLowerCase().includes(t)){m.push(l);if(m.length>=3000)break}}',
				'i.textContent=m.length+" / "+L.length+" lines";o.textContent=m.join("\\n")}q.oninput=r;r()</script>',
			})
			local dir = ensureDir()
			local path = dir .. "/game_tree_" .. os.date("%Y%m%d_%H%M%S") .. ".html"
			local okW = pcall(writefile, path, html)
			scriptBusy = false
			toast(okW and string.format(T("expSaved"), path) or T("expFail"))
		end)
	end

	-- ---------- Preset คำค้นหา (เก็บรวมทุกเกมที่ MiniDex/presets.txt) ----------
	local PRESET_FILE = EXPORT_DIR .. "/presets.txt"
	local function readPresets()
		local list = {}
		if type(readfile) == "function" and type(isfile) == "function" then
			local okF, has = pcall(isfile, PRESET_FILE)
			if okF and has then
				local okR, text = pcall(readfile, PRESET_FILE)
				if okR and type(text) == "string" then
					for line in (text .. "\n"):gmatch("(.-)\n") do
						if line ~= "" then list[#list + 1] = line end
					end
				end
			end
		end
		return list
	end
	local function doPresetSave()
		local q = searchBox.Text or ""
		if q == "" then toast(T("grepNeed")) return end
		if type(writefile) ~= "function" then toast(T("expNoFs")) return end
		local list = readPresets()
		for _, p in ipairs(list) do if p == q then toast(T("presetHave")) return end end
		list[#list + 1] = q
		if type(makefolder) == "function" then pcall(makefolder, EXPORT_DIR) end
		toast(pcall(writefile, PRESET_FILE, table.concat(list, "\n")) and T("presetSaved") or T("expFail"))
	end
	local function doPresetOpen()
		local list = readPresets()
		if #list == 0 then toast(T("presetNone")) return end
		local opts = {}
		for _, p in ipairs(list) do opts[#opts + 1] = {label = p, value = p} end
		openPicker(T("presetTitle"), opts, nil, function(opt) searchBox.Text = opt.value end)
	end

	-- ---------- เช็คอัปเดต script ตอนเข้าเกมอัตโนมัติ (เปิด/ปิดได้ จำค่าไว้ที่ MiniDex/autocheck.txt) ----------
	-- เทียบกับ snapshot ล่าสุดเงียบๆ แล้ว toast สรุป ไม่ทับ snapshot / compares with the last snapshot silently and toasts a summary, never overwrites it
	local AUTO_FILE = EXPORT_DIR .. "/autocheck.txt"
	local function autoOn()
		if type(readfile) ~= "function" or type(isfile) ~= "function" then return false end
		local okF, has = pcall(isfile, AUTO_FILE)
		if not (okF and has) then return false end
		local okR, v = pcall(readfile, AUTO_FILE)
		return okR and tostring(v):find("1", 1, true) ~= nil
	end
	local function doAutoToggle()
		if type(writefile) ~= "function" then toast(T("expNoFs")) return end
		local on = not autoOn()
		if type(makefolder) == "function" then pcall(makefolder, EXPORT_DIR) end
		pcall(writefile, AUTO_FILE, on and "1" or "0")
		toast(T(on and "autoOn" or "autoOff"))
	end
	task.spawn(function()
		task.wait(20) -- รอเกมโหลดก่อน / let the game load first
		if not autoOn() or not canReadScripts() then return end
		local old = readSnap()
		if not old then return end
		async(function()
			local list = loadAllSources()
			local changed, new, seen = 0, 0, {}
			for _, s in ipairs(list) do
				local src = srcCache[s]
				if src then
					local p = safeName(s)
					seen[p] = true
					if old[p] == nil then new = new + 1 elseif old[p] ~= src then changed = changed + 1 end
				end
			end
			local gone = 0
			for p in pairs(old) do if not seen[p] then gone = gone + 1 end end
			toast(string.format(T("autoResult"), changed, new, gone))
		end)
	end)

	-- ---------- Inspector: เจาะดูค่าจริงในโค้ดเกมทีละชั้น (env / upvalues / constants / metatable) ----------
	-- ใช้เปิดจากเมนู Tools; กดแถวที่เป็น table/function เพื่อเจาะลงไป, ปุ่ม Back ย้อนกลับ, Hook (log calls) เมื่ออยู่ที่ function
	-- Drill-down viewer for live values in the game's code: tap a table/function row to go deeper, Back to return,
	-- and a Hook button (log calls) when you are standing on a function.
	local INSPECT_MAX = 300      -- แถวต่อหน้า / rows per node
	local HOOK_RATE = 20         -- log call ต่อวินาทีต่อ function สูงสุด / max logged calls per second per hooked function
	local hooks = {}             -- hooks[f] = {orig = ฟังก์ชันเดิม / original function, name = ชื่อ}

	local function fnName(f)
		local okN, nm = pcall(debug.info, f, "n")
		local okL, ln = pcall(debug.info, f, "l")
		return (okN and nm and nm ~= "" and nm or "anonymous") .. ":" .. tostring(okL and ln or "?")
	end

	-- คำอธิบายสั้นๆ ของค่าหนึ่งตัว / one-line description of a value
	local function descr(v)
		local t = typeof(v)
		if t == "function" then return "function " .. fnName(v) end
		if t == "table" then return brief(v) end
		return brief(v)
	end

	-- ลูกของ node: คืนรายการ {k = ชื่อ, v = ค่า, plain = ไม่เจาะต่อ}
	-- children of a node: a list of {k = label, v = value, plain = not drillable}
	local function inspectorChildren(v)
		local t = type(v)
		local out = {}
		if t == "table" then
			local entries = {}
			pcall(function() for k, x in pairs(v) do entries[#entries + 1] = {k = tostring(k), v = x} end end)
			table.sort(entries, function(a, b) return a.k < b.k end)
			for i, e in ipairs(entries) do
				if i > INSPECT_MAX then out[#out + 1] = {k = "...", v = "(+" .. (#entries - INSPECT_MAX) .. " more)", plain = true} break end
				out[#out + 1] = e
			end
			if type(getrawmetatable) == "function" then
				local ok, mt = pcall(getrawmetatable, v)
				if ok and type(mt) == "table" then out[#out + 1] = {k = "[metatable]", v = mt} end
			end
		elseif t == "function" then
			local okS, src = pcall(debug.info, v, "s")
			out[#out + 1] = {k = "[info]", v = "name/line = " .. fnName(v) .. "   source = " .. tostring(okS and src or "?"), plain = true}
			if type(getupvalues) == "function" then
				local ok, u = pcall(getupvalues, v)
				if ok and type(u) == "table" then out[#out + 1] = {k = "[upvalues]", v = u} end
			end
			if type(getconstants) == "function" then
				local ok, c = pcall(getconstants, v)
				if ok and type(c) == "table" then out[#out + 1] = {k = "[constants]", v = c} end
			end
			local okE, env = pcall(getfenv, v)
			if okE and type(env) == "table" then
				local okSc, scr = pcall(function() return env.script end)
				if okSc and typeof(scr) == "Instance" then out[#out + 1] = {k = "[script]", v = scr} end
			end
		elseif t == "userdata" and typeof(v) == "Instance" then
			out[#out + 1] = {k = "[path]", v = safeName(v), plain = true}
			out[#out + 1] = {k = "[class]", v = v.ClassName, plain = true}
		end
		return out
	end

	local function hookFunction(f, quiet)
		if type(hookfunction) ~= "function" then if not quiet then toast(T("noHook")) end return false end
		if hooks[f] then if not quiet then toast(T("hookHave")) end return false end
		local name = fnName(f)
		local old
		local calls = {} -- call ล่าสุด 30 ครั้ง (ของจริง ไม่ใช่ข้อความ) / last 30 calls, real values
		local reent, n, t0 = false, 0, os.clock()
		local okH = pcall(function()
			old = hookfunction(f, function(...)
				if reent then return old(...) end
				local args = table.pack(...)
				local now = os.clock()
				if now - t0 >= 1 then t0, n = now, 0 end
				n = n + 1
				local ret = table.pack(old(...))
				local rec = {args = args, ret = ret}
				if type(debug.getstack) == "function" then pcall(function() rec.callerStack = debug.getstack(2) end) end -- ถ้า executor มี / only if the executor has it
				calls[#calls + 1] = rec
				if #calls > 30 then table.remove(calls, 1) end
				if n <= HOOK_RATE and genv.X2ZU_DEX_LOG then
					reent = true -- กันลูป: ระหว่าง log ห้ามจับการเรียกซ้อน / no recursion while we log
					pcall(function()
						local a, r = {}, {}
						for i = 1, math.min(args.n, 5) do a[i] = brief(args[i]) end
						for i = 1, math.min(ret.n, 3) do r[i] = brief(ret[i]) end
						genv.X2ZU_DEX_LOG("call " .. name .. "(" .. table.concat(a, ", ") .. (args.n > 5 and ", ..." or "") .. ")"
							.. (ret.n > 0 and ("  ->  " .. table.concat(r, ", ")) or ""))
					end)
					reent = false
				end
				return table.unpack(ret, 1, ret.n)
			end)
		end)
		if okH and old then
			hooks[f] = {orig = old, name = name, calls = calls}
			if not quiet then toast(string.format(T("hookOn"), name)) end
			return true
		else
			if not quiet then toast(T("hookFail")) end
			return false
		end
	end

	local function unhookAll()
		local n = 0
		for f, h in pairs(hooks) do
			local ok = false
			if type(restorefunction) == "function" then ok = pcall(restorefunction, f) end
			if not ok and type(hookfunction) == "function" then ok = pcall(hookfunction, f, h.orig) end
			n = n + 1
		end
		hooks = {}
		toast(string.format(T("hookOff"), n))
	end

	-- Diff ของ table (ตื้น: ดู key เพิ่ม/หาย/ค่าเปลี่ยน) กดครั้งแรก = ถ่ายสถานะ ครั้งต่อไป = เทียบกับครั้งก่อน
	-- shallow table diff (keys added / removed / changed): first press takes a snapshot, later presses compare with the previous one
	local tableSnaps = setmetatable({}, {__mode = "k"})
	local function snapTable(t)
		local m = {}
		pcall(function() for k, v in pairs(t) do m[tostring(k)] = descr(v) end end)
		return m
	end
	local function diffTable(t, label)
		local old = tableSnaps[t]
		local now = snapTable(t)
		tableSnaps[t] = now
		if not old then toast(T("snapTaken")) return end
		local out, keys = {}, {}
		for k in pairs(now) do keys[#keys + 1] = k end
		for k in pairs(old) do if now[k] == nil then keys[#keys + 1] = k end end
		table.sort(keys)
		for _, k in ipairs(keys) do
			if old[k] == nil then out[#out + 1] = "+ " .. k .. " = " .. now[k]
			elseif now[k] == nil then out[#out + 1] = "- " .. k .. " (was " .. old[k] .. ")"
			elseif old[k] ~= now[k] then out[#out + 1] = "~ " .. k .. ":  " .. old[k] .. "  ->  " .. now[k] end
		end
		if #out == 0 then toast(T("noDiffChange")) return end
		openTextViewer(label .. " diff", table.concat(out, "\n"), "tablediff")
	end

	local function openInspector(rootLabel, rootValue)
		local stack = {{label = rootLabel, v = rootValue}}
		openModal(math.min(320, dockW - 12), math.max(240, math.min(440, dock.AbsoluteSize.Y - 40)), function(c)
			local title = mk("TextLabel", {Position = UDim2.new(0, 12, 0, 6), Size = UDim2.new(1, -24, 0, 34), BackgroundTransparency = 1, Text = "", Font = FONT_B,
				TextSize = 11, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 42}, c)
			local sf = mk("ScrollingFrame", {Position = UDim2.new(0, 6, 0, 42), Size = UDim2.new(1, -12, 1, -98), BackgroundColor3 = C.panel, BackgroundTransparency = 0.3,
				BorderSizePixel = 0, ScrollBarThickness = 3, CanvasSize = UDim2.new(0, 0, 0, 0), ZIndex = 42}, c)
			corner(sf, 8)
			sf.AutomaticCanvasSize = Enum.AutomaticSize.Y
			local lay = Instance.new("UIListLayout")
			lay.SortOrder = Enum.SortOrder.LayoutOrder
			lay.Parent = sf
			local hookBtn
			local function nodeText(node, kids)
				local lines = {node.label}
				for _, e in ipairs(kids) do lines[#lines + 1] = e.k .. " = " .. descr(e.v) end
				return table.concat(lines, "\n")
			end
			local render
			render = function()
				for _, ch in ipairs(sf:GetChildren()) do
					if ch:IsA("GuiObject") then ch:Destroy() end
				end
				local node = stack[#stack]
				local path = {}
				for _, s in ipairs(stack) do path[#path + 1] = s.label end
				title.Text = table.concat(path, " > ")
				local kids = inspectorChildren(node.v)
				node.kids = kids
				if hookBtn then
					hookBtn.Visible = type(node.v) == "function" or type(node.v) == "table"
					hookBtn.Text = (type(node.v) == "table") and T("diffBtn") or T("hookBtn")
				end
				for i, e in ipairs(kids) do
					local drill = (not e.plain) and (type(e.v) == "table" or type(e.v) == "function")
					local isInst = (not e.plain) and typeof(e.v) == "Instance"
					local row = mk("TextButton", {Size = UDim2.new(1, -4, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = i,
						BackgroundColor3 = C.hover, BackgroundTransparency = (drill or isInst) and 0.55 or 0.9, AutoButtonColor = false, BorderSizePixel = 0,
						Text = (drill and "> " or (isInst and "@ " or "  ")) .. e.k .. " = " .. descr(e.v), Font = FONT, TextSize = 11, TextColor3 = C.text, TextWrapped = true,
						TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 43}, sf)
					if drill then
						row.Activated:Connect(function()
							stack[#stack + 1] = {label = e.k, v = e.v}
							render()
						end)
					elseif isInst then
						row.Activated:Connect(function() pcall(setSelected, e.v, true, false) toast(T("inspSel")) end)
					end
				end
				if #kids == 0 then
					mk("TextLabel", {Size = UDim2.new(1, 0, 0, 24), BackgroundTransparency = 1, Text = T("inspEmpty"), Font = FONT, TextSize = 12,
						TextColor3 = C.text, ZIndex = 43}, sf)
				end
			end
			local function foot(i, text, color, cb)
				local b = mk("TextButton", {Position = UDim2.new((i - 1) / 4, (i == 1) and 6 or 3, 1, -50), Size = UDim2.new(0.25, -6, 0, 38), BackgroundColor3 = color, Text = text,
					Font = FONT_B, TextSize = 11, TextColor3 = C.text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 42}, c)
				corner(b, 10)
				b.Activated:Connect(cb)
				return b
			end
			foot(1, T("back"), C.hover, function()
				if #stack > 1 then stack[#stack] = nil render() else closeModal() end
			end)
			foot(2, T("watchCopy"), C.hover, function()
				local node = stack[#stack]
				if copyText(nodeText(node, node.kids or {})) then toast(T("copied")) else toast(T("noClip")) end
			end)
			hookBtn = foot(3, T("hookBtn"), C.tpBtn, function()
				local node = stack[#stack]
				if type(node.v) == "function" then hookFunction(node.v)
				elseif type(node.v) == "table" then diffTable(node.v, node.label) end
			end)
			foot(4, T("close"), C.hover, closeModal)
			render()
		end)
	end

	-- จุดเริ่มของ Inspector / entry points
	local function doInspectEnv()
		local inst = selected
		if not inst or not inst:IsA("LuaSourceContainer") then toast(T("scriptNeed")) return end
		if inst:IsA("ModuleScript") then
			local loaded = false
			if type(getloadedmodules) == "function" then
				pcall(function() for _, m in ipairs(getloadedmodules()) do if m == inst then loaded = true break end end end)
			end
			if not loaded then toast(T("modNotLoaded")) return end
			local ok, res = pcall(require, inst)
			if ok then openInspector(inst.Name, (type(res) == "table" or type(res) == "function") and res or {value = res}) else toast(T("expFail")) end
			return
		end
		if type(getsenv) ~= "function" then toast(T("noGetsenv")) return end
		local ok, env = pcall(getsenv, inst)
		if ok and type(env) == "table" then openInspector(inst.Name .. " env", env) else toast(T("noEnv")) end
	end

	local function doInspectConns()
		if type(getconnections) ~= "function" then toast(T("noGetconn")) return end
		local inst = selected
		if not inst then toast(T("needOne")) return end
		local root, seen = {}, {}
		for cls, list in pairs(SIGNALS_BY_CLASS) do
			if inst:IsA(cls) then
				for _, sigName in ipairs(list) do
					if not seen[sigName] then
						seen[sigName] = true
						local okC, conns = pcall(function() return getconnections(inst[sigName]) end)
						if okC and type(conns) == "table" then
							for i, cn in ipairs(conns) do
								local f
								pcall(function() f = cn.Function end)
								if type(f) == "function" then root[sigName .. " #" .. i] = f end
							end
						end
					end
				end
			end
		end
		if next(root) == nil then toast(T("noSignals")) return end
		openInspector(inst.Name .. " connections", root)
	end

	local function doInspectMeta()
		local inst = selected
		if not inst then toast(T("needOne")) return end
		if type(getrawmetatable) ~= "function" then toast(T("noMeta")) return end
		local ok, mt = pcall(getrawmetatable, inst)
		if ok and type(mt) == "table" then openInspector(inst.Name .. " metatable", mt) else toast(T("noMeta")) end
	end

	local function doHooksManage()
		local n = 0
		local names = {}
		for _, h in pairs(hooks) do n = n + 1 names[#names + 1] = h.name end
		if n == 0 then toast(T("hookNone")) return end
		table.sort(names)
		openConfirm(string.format(T("hookAsk"), n, table.concat(names, ", "):sub(1, 120)), "hookOffBtn", unhookAll)
	end

	-- ---------- Spawn / Despawn log: จดทุกชิ้นที่เกมสร้าง/ลบแบบ live ลง Watch log ----------
	-- ถ้าช่องค้นหามีคำ จะจดเฉพาะที่ path หรือ class ตรงกับคำนั้น / if the search box has text, only matching path/class is logged
	local spawnConns = nil
	local function doSpawnToggle()
		if spawnConns then
			for _, cn in ipairs(spawnConns) do pcall(function() cn:Disconnect() end) end
			spawnConns = nil
			toast(T("spawnOff"))
			return
		end
		local n, t0 = 0, os.clock()
		local function emit(sign, d)
			if d:IsDescendantOf(gui) then return end
			local filter = (searchBox.Text or ""):lower()
			local pth = safeName(d)
			if filter ~= "" and not (pth:lower():find(filter, 1, true) or d.ClassName:lower():find(filter, 1, true)) then return end
			local now = os.clock()
			if now - t0 >= 1 then t0, n = now, 0 end
			n = n + 1
			if not genv.X2ZU_DEX_LOG then return end
			if n <= 20 then genv.X2ZU_DEX_LOG(sign .. " " .. pth .. "  [" .. d.ClassName .. "]")
			elseif n == 21 then genv.X2ZU_DEX_LOG("spawn log: (>20/s, skipping)") end
		end
		spawnConns = {
			game.DescendantAdded:Connect(function(d) emit("+", d) end),
			game.DescendantRemoving:Connect(function(d) emit("-", d) end),
		}
		toast(T("spawnOn"))
	end

	-- ---------- สถิติเกม: จำนวน instance ต่อ class + หน่วยความจำ ----------
	local function doStats()
		async(function()
			local counts, total = {}, 0
			local descendants = {}
			pcall(function() descendants = game:GetDescendants() end)
			for i, d in ipairs(descendants) do
				counts[d.ClassName] = (counts[d.ClassName] or 0) + 1
				total = total + 1
				if i % 3000 == 0 then task.wait() end
			end
			local names = {}
			for k in pairs(counts) do names[#names + 1] = k end
			table.sort(names, function(a, b) return counts[a] > counts[b] end)
			local out = {"-- " .. total .. " instances, " .. #names .. " classes", ""}
			pcall(function()
				local stats = game:GetService("Stats")
				out[#out + 1] = string.format("Total memory: %.1f MB", stats:GetTotalMemoryUsageMb())
				local tagRows = {}
				for _, tag in ipairs(Enum.DeveloperMemoryTag:GetEnumItems()) do
					local okM, mb = pcall(function() return stats:GetMemoryUsageMbForTag(tag) end)
					if okM and type(mb) == "number" and mb > 0.5 then tagRows[#tagRows + 1] = {tag.Name, mb} end
				end
				table.sort(tagRows, function(a, b) return a[2] > b[2] end)
				for _, r in ipairs(tagRows) do out[#out + 1] = string.format("  %-22s %.1f MB", r[1], r[2]) end
				out[#out + 1] = ""
			end)
			out[#out + 1] = "== INSTANCES PER CLASS (top 60) =="
			for i = 1, math.min(60, #names) do out[#out + 1] = string.format("%6d  %s", counts[names[i]], names[i]) end
			scriptBusy = false
			openTextViewer(T("statsTitle"), table.concat(out, "\n"), "gamestats")
		end)
	end

	-- ---------- Timeline ของ Watch: ค่าตามเวลาของทุก property ที่กำลัง Watch ----------
	local function doTimeline()
		local getW = genv.X2ZU_WATCH_HIST
		local ws = getW and getW()
		local out, any = {}, false
		if ws then
			for inst, byProp in pairs(ws) do
				for prop, w in pairs(byProp) do
					any = true
					out[#out + 1] = "== " .. safeName(inst) .. "." .. prop .. "  (" .. #(w.hist or {}) .. " changes) =="
					local prev = w.start
					for _, h in ipairs(w.hist or {}) do
						out[#out + 1] = string.format("  +%7.2fs  (%+.2fs)  %s", h.t - w.start, h.t - prev, h.v)
						prev = h.t
					end
					out[#out + 1] = ""
				end
			end
		end
		if not any then toast(T("tlNone")) return end
		openTextViewer(T("tlTitle"), table.concat(out, "\n"), "timeline")
	end

	conns[#conns + 1] = {Disconnect = function() -- ปิดสคริปต์: ถอด hook กับ spawn log / on close: remove hooks and the spawn log
		if spawnConns then for _, cn in ipairs(spawnConns) do pcall(function() cn:Disconnect() end) end spawnConns = nil end
		for f, h in pairs(hooks) do
			local ok = false
			if type(restorefunction) == "function" then ok = pcall(restorefunction, f) end
			if not ok and type(hookfunction) == "function" then pcall(hookfunction, f, h.orig) end
		end
		hooks = {}
	end}

	-- ---------- nil instances / callbacks / Memory scan (แบบ Cheat Engine) ----------
	-- (1) nil instances: ของที่เกมสร้างไว้แต่ไม่ได้ใส่ใน DataModel (Parent = nil) Explorer ปกติมองไม่เห็น
	-- (1) nil instances: things the game created but never parented (Parent = nil), invisible to a normal Explorer
	local function doNilInstances()
		if type(getnilinstances) ~= "function" then toast(T("noNil")) return end
		local ok, list = pcall(getnilinstances)
		if not ok or type(list) ~= "table" or #list == 0 then toast(T("nilNone")) return end
		local root = {}
		for i, inst in ipairs(list) do
			if i > INSPECT_MAX then break end
			root[string.format("%03d %s [%s]", i, tostring(inst.Name), inst.ClassName)] = inst
		end
		openInspector(string.format(T("nilTitle"), #list), root)
	end

	-- (2) callback ที่ฝั่ง client ตั้งไว้ (OnClientInvoke / OnInvoke) ซึ่งไม่ใช่ connection เลยไม่โผล่ใน Connections
	-- (2) client-side callbacks (OnClientInvoke / OnInvoke): not connections, so Connections never shows them
	local function doCallbacks()
		local inst = selected
		if not inst then toast(T("needOne")) return end
		if type(getcallbackvalue) ~= "function" then toast(T("noCb")) return end
		local names = {}
		if inst:IsA("RemoteFunction") then names[#names + 1] = "OnClientInvoke" end
		if inst:IsA("BindableFunction") then names[#names + 1] = "OnInvoke" end
		local root = {}
		for _, n in ipairs(names) do
			local ok, f = pcall(getcallbackvalue, inst, n)
			if ok and type(f) == "function" then root[n] = f end
		end
		if next(root) == nil then toast(T("cbNone")) return end
		openInspector(inst.Name .. " callbacks", root)
	end

	-- (3) Memory scan: Scan ใหม่จากคำในช่องค้นหา -> เล่นเกมให้ค่าเปลี่ยน -> Scan ต่อ (เปลี่ยน/ไม่เปลี่ยน/เพิ่ม/ลด/เท่ากับ) จนเหลือตัวเดียว
	-- (3) memory scan: new scan from the search box text -> play until the value changes -> next scan (changed/unchanged/up/down/equals) until one is left
	local scanState = nil   -- {cands = { {t = table, k = key, v = last value}, ... }}
	local SCAN_MAX = 20000
	local function valueMatches(v, q, qn)
		if qn then return type(v) == "number" and math.abs(v - qn) < 1e-6 end
		return type(v) == "string" and v:lower():find(q:lower(), 1, true) ~= nil
	end
	local function doScanNew()
		if type(getgc) ~= "function" then toast(T("noGetgc")) return end
		local q = searchBox.Text or ""
		if q == "" then toast(T("grepNeed")) return end
		local qn = tonumber(q)
		async(function()
			local okG, objs = pcall(getgc, true)
			if not okG or type(objs) ~= "table" then scriptBusy = false toast(T("expFail")) return end
			local cands = {}
			for i, o in ipairs(objs) do
				if type(o) == "table" and #cands < SCAN_MAX then
					pcall(function()
						for k, v in pairs(o) do
							if valueMatches(v, q, qn) and #cands < SCAN_MAX then cands[#cands + 1] = {t = o, k = k, v = v} end
						end
					end)
				end
				if i % 2000 == 0 then task.wait() end
			end
			scanState = {cands = cands}
			scriptBusy = false
			toast(string.format(T("scanDone"), #cands))
		end)
	end
	local function doScanNext()
		if not scanState then toast(T("scanNeedFirst")) return end
		local opts = {
			{label = T("scanEq"), value = "eq"}, {label = T("scanChanged"), value = "changed"}, {label = T("scanSame"), value = "same"},
			{label = T("scanInc"), value = "inc"}, {label = T("scanDec"), value = "dec"},
		}
		openPicker(T("scanPick"), opts, nil, function(opt)
			local mode = opt.value
			local q = searchBox.Text or ""
			local qn = tonumber(q)
			if mode == "eq" and q == "" then toast(T("grepNeed")) return end
			local keep = {}
			for _, c in ipairs(scanState.cands) do
				local ok, cur = pcall(rawget, c.t, c.k)
				if ok and cur ~= nil then
					local pass = false
					if mode == "eq" then pass = valueMatches(cur, q, qn)
					elseif mode == "changed" then pass = cur ~= c.v
					elseif mode == "same" then pass = cur == c.v
					elseif mode == "inc" then pass = type(cur) == "number" and type(c.v) == "number" and cur > c.v
					elseif mode == "dec" then pass = type(cur) == "number" and type(c.v) == "number" and cur < c.v end
					if pass then c.v = cur keep[#keep + 1] = c end
				end
			end
			scanState.cands = keep
			toast(string.format(T("scanDone"), #keep))
		end)
	end
	local function doScanShow()
		if not scanState or #scanState.cands == 0 then toast(T("scanNone")) return end
		local root = {}
		for i, c in ipairs(scanState.cands) do
			if i > INSPECT_MAX then break end
			root[string.format("%03d [%s] = %s", i, tostring(c.k), brief(c.v))] = c.t
		end
		openInspector(string.format(T("scanTitle"), #scanState.cands), root)
	end

	-- (4) ดู call ที่ hook เก็บไว้ (args/return เป็นของจริง เจาะดู table ข้างในได้)
	-- (4) calls recorded by hooks (real args/returns, drill into any table)
	local function doHookCalls()
		local root, any = {}, false
		for _, h in pairs(hooks) do
			local list = {}
			for i, rec in ipairs(h.calls or {}) do
				local a, r = {}, {}
				for j = 1, rec.args.n do a["arg" .. j] = rec.args[j] end
				for j = 1, rec.ret.n do r["ret" .. j] = rec.ret[j] end
				local entry = {args = a, ret = r}
				if rec.callerStack then entry.callerStack = rec.callerStack end
				list[string.format("#%02d", i)] = entry
			end
			root[h.name] = list
			any = true
		end
		if not any then toast(T("hookNone")) return end
		openInspector(T("hookCallsTitle"), root)
	end

	-- ---------- Error log ของ MiNiDex เอง (ไม่ต้องพึ่ง loader) ----------
	-- จับ error/warning ใน console ที่มาจากโค้ดนี้ (ชื่อ chunk ของเรา หรือคำว่า MiNiDex/X2ZU) แล้วเขียนลง MiniDex/<place>/errors_<เวลา>.txt
	-- captures console errors/warnings that come from this script (our chunk name, or "MiNiDex"/"X2ZU") and writes them to a file
	local errBuf, errDirty, errAlive, errFile = {}, false, true, nil
	local OUR_SRC = nil
	pcall(function() OUR_SRC = debug.info(1, "s") end)
	if type(OUR_SRC) ~= "string" or #OUR_SRC < 6 or OUR_SRC:find("[C]", 1, true) then OUR_SRC = nil end
	local function flushErr()
		if not errDirty or type(writefile) ~= "function" then return end
		errDirty = false
		if not errFile then errFile = ensureDir() .. "/errors_" .. os.date("%Y%m%d_%H%M%S") .. ".txt" end
		pcall(writefile, errFile, table.concat(errBuf, "\n"))
	end
	pcall(function()
		local LogService = game:GetService("LogService")
		conns[#conns + 1] = LogService.MessageOut:Connect(function(msg, mtype)
			if mtype ~= Enum.MessageType.MessageError and mtype ~= Enum.MessageType.MessageWarning then return end
			if (OUR_SRC and msg:find(OUR_SRC, 1, true)) or msg:find("MiNiDex", 1, true) or msg:find("X2ZU", 1, true) then
				if #errBuf < 500 then errBuf[#errBuf + 1] = os.date("%H:%M:%S") .. "  " .. msg errDirty = true end
			end
		end)
	end)
	task.spawn(function()
		while errAlive do
			task.wait(5)
			flushErr()
		end
	end)
	conns[#conns + 1] = {Disconnect = function() errAlive = false flushErr() end}
	local function doErrLog()
		if #errBuf == 0 then toast(T("errNone")) return end
		openTextViewer(string.format(T("errTitle"), #errBuf), table.concat(errBuf, "\n"), "errors")
	end

	-- ---------- ประวัติการเลือก (ย้อน / ไปข้างหน้า) ----------
	local hist, hpos, histSkip = {}, 0, false
	genv.X2ZU_HIST_PUSH = function(inst)
		if histSkip or hist[hpos] == inst then return end
		for i = #hist, hpos + 1, -1 do hist[i] = nil end -- ตัดส่วน "ไปข้างหน้า" ทิ้งเมื่อเลือกอันใหม่ / drop the forward part on a new pick
		hist[#hist + 1] = inst
		if #hist > 50 then table.remove(hist, 1) end
		hpos = #hist
	end
	conns[#conns + 1] = {Disconnect = function() genv.X2ZU_HIST_PUSH = nil end}
	local function histTo(np)
		local inst = hist[np]
		if not inst then toast(T("histEnd")) return end
		hpos, histSkip = np, true
		pcall(setSelected, inst, true, false)
		histSkip = false
	end
	local function doHistList()
		if #hist == 0 then toast(T("histEnd")) return end
		local opts = {}
		for i = #hist, 1, -1 do opts[#opts + 1] = {label = (i == hpos and "● " or "") .. safeName(hist[i]):sub(-40), value = i} end
		openPicker(T("histTitle"), opts, nil, function(opt) histTo(opt.value) end)
	end

	-- ---------- Copy path หลายรูปแบบ ----------
	local function doCopyPathFmt()
		local inst = selected
		if not inst then toast(T("needOne")) return end
		local chain = chainOf(inst)
		local function ident(n) return n:match("^[%a_][%w_]*$") ~= nil end
		local dot = "game"
		for _, n in ipairs(chain) do dot = dot .. (ident(n) and ("." .. n) or ("[" .. string.format("%q", n) .. "]")) end
		local function build(method)
			local out = "game"
			for i, n in ipairs(chain) do
				if i == 1 then out = out .. ':GetService(' .. string.format("%q", n) .. ')'
				else out = out .. ':' .. method .. '(' .. string.format("%q", n) .. ')' end
			end
			return out
		end
		local opts = {
			{label = "GetFullName", value = safeName(inst)},
			{label = "game.A.B  (dot)", value = dot},
			{label = ":FindFirstChild chain", value = build("FindFirstChild")},
			{label = ":WaitForChild chain", value = build("WaitForChild")},
		}
		openPicker(T("fmtTitle"), opts, nil, function(opt)
			if copyText(opt.value) then toast(T("copied")) else toast(T("noClip")) end
		end)
	end

	-- ---------- Filter ด่วนใน Explorer (ใส่คำค้นหาสำเร็จรูปให้) ----------
	local function doFilterPick()
		local opts = {
			{label = "📜 Scripts", value = "isa:LuaSourceContainer"}, {label = "📡 RemoteEvent", value = "class:RemoteEvent"},
			{label = "📡 RemoteFunction", value = "class:RemoteFunction"}, {label = "🖼 UI (GuiObject)", value = "isa:GuiObject"},
			{label = "🧱 Parts", value = "isa:BasePart"}, {label = "📦 Model", value = "class:Model"}, {label = "📁 Folder", value = "class:Folder"},
			{label = "🔊 Sound", value = "class:Sound"}, {label = T("filterClear"), value = ""},
		}
		openPicker(T("filterTitle"), opts, nil, function(opt) searchBox.Text = opt.value end)
	end

	-- ---------- Freeze property (ใช้ได้กับตัวที่ Watch อยู่) ----------
	local function doFreeze()
		local ws = genv.X2ZU_WATCH_HIST and genv.X2ZU_WATCH_HIST()
		local opts = {}
		if ws then
			for inst, byProp in pairs(ws) do
				for prop, w in pairs(byProp) do
					opts[#opts + 1] = {label = (w.frozen and "🧊 " or "") .. inst.Name .. "." .. prop, value = {inst = inst, prop = prop, w = w}}
				end
			end
		end
		if #opts == 0 then toast(T("freezeNone")) return end
		table.sort(opts, function(a, b) return a.label < b.label end)
		openPicker(T("freezeTitle"), opts, nil, function(opt)
			local v = opt.value
			if v.w.frozen then
				v.w.frozen, v.w.freezeVal = nil, nil
				toast(T("freezeOff"))
			else
				local ok, cur = pcall(function() return v.inst[v.prop] end)
				if ok then v.w.frozen, v.w.freezeVal = true, cur toast(T("freezeOn")) else toast(T("expFail")) end
			end
		end)
	end

	-- ---------- อ่านให้ลึกที่สุดเท่าที่ client อ่านได้: function จาก constant / ทุก function ของ script / thread / per-frame / _G ----------
	-- (A) หา function ใน memory จากค่าที่มันใช้ (constants + upvalue ที่เป็นข้อความ/ตัวเลข) ไม่ต้องรู้ชื่อ (เกมส่วนใหญ่ชื่อหายหมด)
	-- (A) find functions in memory by the values they use (constants + primitive upvalues), no name needed (most games strip names)
	local function isOurFunction(f)
		if not OUR_SRC then return false end
		local ok, src = pcall(debug.info, f, "s")
		return ok and src == OUR_SRC
	end
	local function doFuncSearch()
		if type(getgc) ~= "function" then toast(T("noGetgc")) return end
		if type(getconstants) ~= "function" then toast(T("noConsts")) return end
		local q = searchBox.Text or ""
		if q == "" then toast(T("grepNeed")) return end
		local qn = tonumber(q)
		local ql = q:lower()
		async(function()
			local okG, objs = pcall(getgc)
			if not okG or type(objs) ~= "table" then scriptBusy = false toast(T("expFail")) return end
			local root, hits = {}, 0
			local function matches(v)
				if qn then return type(v) == "number" and math.abs(v - qn) < 1e-6 end
				return type(v) == "string" and v:lower():find(ql, 1, true) ~= nil
			end
			for i, f in ipairs(objs) do
				if type(f) == "function" and not isOurFunction(f) then
					local why
					local okC, cs = pcall(getconstants, f)
					if okC and type(cs) == "table" then
						for _, c in pairs(cs) do if matches(c) then why = "const " .. tostring(c):sub(1, 30) break end end
					end
					if not why and type(getupvalues) == "function" then
						local okU, us = pcall(getupvalues, f)
						if okU and type(us) == "table" then
							for _, u in pairs(us) do if matches(u) then why = "upvalue " .. tostring(u):sub(1, 30) break end end
						end
					end
					if why then
						hits = hits + 1
						if hits <= RESULT_MAX then root[string.format("%03d %s  [%s]", hits, fnName(f), why)] = f end
					end
				end
				if i % 1500 == 0 then task.wait() end
			end
			scriptBusy = false
			if hits == 0 then toast(T("funcNone")) return end
			openInspector(string.format(T("funcTitle"), q, hits), root)
		end)
	end

	-- (B) ทุก function ที่เป็นของ script ที่เลือก (แม้ชื่อหาย/obfuscate) แล้วเจาะดู upvalues/constants ต่อได้
	-- (B) every function that belongs to the selected script (even obfuscated / unnamed), then drill into upvalues/constants
	local function doScriptFuncs()
		local inst = selected
		if not inst or not inst:IsA("LuaSourceContainer") then toast(T("scriptNeed")) return end
		if type(getgc) ~= "function" then toast(T("noGetgc")) return end
		async(function()
			local okG, objs = pcall(getgc)
			if not okG or type(objs) ~= "table" then scriptBusy = false toast(T("expFail")) return end
			local list = {}
			for i, f in ipairs(objs) do
				if type(f) == "function" and not isOurFunction(f) then
					local okE, env = pcall(getfenv, f)
					if okE and type(env) == "table" then
						local okS, scr = pcall(function() return env.script end)
						if okS and scr == inst then list[#list + 1] = f end
					end
				end
				if i % 1500 == 0 then task.wait() end
			end
			scriptBusy = false
			if #list == 0 then toast(T("funcNone")) return end
			local root = {}
			for i, f in ipairs(list) do
				if i > INSPECT_MAX then break end
				root[string.format("%03d %s", i, fnName(f))] = f
			end
			openInspector(string.format(T("sfTitle"), inst.Name, #list), root)
		end)
	end

	-- (C) thread ที่ script รันค้างอยู่ (ลูป task.wait / ที่รอ event) พร้อม traceback ว่าค้างตรงบรรทัดไหน
	-- (C) threads scripts have parked (task.wait loops, waits on events) with a traceback showing where each is stuck
	local function doThreads()
		if type(getreg) ~= "function" then toast(T("noReg")) return end
		local ok, reg = pcall(getreg)
		if not ok or type(reg) ~= "table" then toast(T("noReg")) return end
		local out, n, total = {}, 0, 0
		for _, th in pairs(reg) do
			if type(th) == "thread" then
				total = total + 1
				local okT, tb = pcall(debug.traceback, th)
				if okT and type(tb) == "string" and tb ~= "" and not (OUR_SRC and tb:find(OUR_SRC, 1, true)) and not tb:find("MiNiDex", 1, true) then
					n = n + 1
					if n <= 80 then
						local okS, st = pcall(coroutine.status, th)
						out[#out + 1] = string.format("== thread #%d  [%s] ==", n, okS and st or "?")
						out[#out + 1] = tb
						out[#out + 1] = ""
					end
				end
			end
		end
		table.insert(out, 1, string.format("-- %d threads in registry, %d not ours (first 80 shown)", total, n))
		openTextViewer(T("thrTitle"), table.concat(out, "\n"), "threads")
	end

	-- (D) ฟังก์ชันที่รันทุกเฟรม/ทุกอินพุต: connection ของ service หลักๆ (Heartbeat, RenderStepped, Input ฯลฯ)
	-- (D) per-frame / per-input code: connections on the main services (Heartbeat, RenderStepped, input events ...)
	local function doGlobalConns()
		if type(getconnections) ~= "function" then toast(T("noGetconn")) return end
		local targets = {}
		pcall(function()
			local RS = game:GetService("RunService")
			local UIS = game:GetService("UserInputService")
			local P = game:GetService("Players")
			targets = {
				{"Heartbeat", RS.Heartbeat}, {"RenderStepped", RS.RenderStepped}, {"Stepped", RS.Stepped},
				{"InputBegan", UIS.InputBegan}, {"InputEnded", UIS.InputEnded}, {"InputChanged", UIS.InputChanged},
				{"PlayerAdded", P.PlayerAdded}, {"PlayerRemoving", P.PlayerRemoving},
				{"Workspace.ChildAdded", workspace.ChildAdded}, {"Workspace.DescendantAdded", workspace.DescendantAdded},
				{"Workspace.DescendantRemoving", workspace.DescendantRemoving},
			}
			if P.LocalPlayer then
				targets[#targets + 1] = {"LocalPlayer.CharacterAdded", P.LocalPlayer.CharacterAdded}
				targets[#targets + 1] = {"LocalPlayer.Idled", P.LocalPlayer.Idled}
			end
		end)
		local root, total = {}, 0
		for _, t in ipairs(targets) do
			local ok, conns2 = pcall(getconnections, t[2])
			if ok and type(conns2) == "table" then
				for i, cn in ipairs(conns2) do
					local f
					pcall(function() f = cn.Function end)
					if type(f) == "function" and not isOurFunction(f) then
						total = total + 1
						root[string.format("%s #%d  %s", t[1], i, fnName(f))] = f
					end
				end
			end
		end
		if total == 0 then toast(T("noSignals")) return end
		openInspector(string.format(T("gconnTitle"), total), root)
	end

	-- (E) _G / shared และ ModuleScript ที่โหลดแล้ว (require ซ้ำจาก cache ไม่รันโค้ดใหม่)
	-- (E) _G / shared and the modules already loaded (require returns the cache, no new code runs)
	local function doGlobals()
		local root = {}
		pcall(function() root["_G"] = _G end)
		pcall(function() root["shared"] = shared end)
		openInspector("_G / shared", root)
	end
	local function doLoadedModules()
		if type(getloadedmodules) ~= "function" then toast(T("noMods")) return end
		local ok, mods = pcall(getloadedmodules)
		if not ok or type(mods) ~= "table" then toast(T("noMods")) return end
		local root, n = {}, 0
		for _, m in ipairs(mods) do
			if n >= INSPECT_MAX then break end
			local okR, res = pcall(require, m) -- โหลดแล้วเลยได้ค่าจาก cache / already loaded, so this is the cached value
			if okR then
				n = n + 1
				root[string.format("%03d %s", n, safeName(m):sub(-60))] = (type(res) == "table" or type(res) == "function") and res or {value = res}
			end
		end
		if n == 0 then toast(T("noMods")) return end
		openInspector(string.format(T("modsTitle"), n), root)
	end

	-- ---------- Remote Spy: ดัก FireServer/InvokeServer (ทั้งเกม) จดลง Watch log ----------
	-- hook ตัวเมธอดเอง (แชร์กันทั้งคลาส) เลย hook ครั้งเดียวครอบทุก remote / hooking the method itself (shared per class) covers every remote at once
	local spyDone = false
	local function doRemoteSpy()
		if type(hookfunction) ~= "function" then toast(T("noHook")) return end
		if spyDone then toast(T("spyOn")) return end
		local re, rf
		pcall(function()
			for _, d in ipairs(game:GetDescendants()) do
				if not re and d:IsA("RemoteEvent") then re = d end
				if not rf and d:IsA("RemoteFunction") then rf = d end
				if re and rf then break end
			end
		end)
		if not re and not rf then toast(T("spyNone")) return end
		local n = 0
		if re then if hookFunction(re.FireServer, true) then n = n + 1 end end
		if rf then if hookFunction(rf.InvokeServer, true) then n = n + 1 end end
		spyDone = n > 0
		toast(spyDone and T("spyOn") or T("hookFail"))
	end

	-- ---------- Remote explorer: รายชื่อ remote ทั้งเกมพร้อม path ----------
	local function doRemoteList()
		local list = {}
		pcall(function()
			for _, d in ipairs(game:GetDescendants()) do
				if d:IsA("RemoteEvent") or d:IsA("RemoteFunction") or d.ClassName == "UnreliableRemoteEvent" then list[#list + 1] = d end
			end
		end)
		table.sort(list, function(a, b) return safeName(a):lower() < safeName(b):lower() end)
		local out = {string.format("-- %d remotes", #list), ""}
		for i, r in ipairs(list) do out[#out + 1] = string.format("%03d  %s  %s", i, r.ClassName, safeName(r)) end
		openTextViewer(T("remoteTitle"), table.concat(out, "\n"), "remotes")
	end

	-- ---------- Click TP: แตะจุดใน 3D แล้ววาร์ปไปตรงนั้น (กดซ้ำ = ปิด) ----------
	local clickTpConn = nil
	local function doClickTp()
		if clickTpConn then
			clickTpConn:Disconnect() clickTpConn = nil
			toast(T("clickTpOff"))
			return
		end
		clickTpConn = UIS.InputEnded:Connect(function(i, gp)
			if gp or not isTap(i) then return end -- แตะโดน UI (แผง/ปุ่มเกม) ข้าม / skip taps consumed by UI
			local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
			local cam = workspace.CurrentCamera
			if not root or not cam then return end
			local ray = cam:ScreenPointToRay(i.Position.X, i.Position.Y)
			local params = RaycastParams.new()
			params.FilterType = Enum.RaycastFilterType.Exclude
			params.FilterDescendantsInstances = LP.Character and {LP.Character} or {}
			local res = workspace:Raycast(ray.Origin, ray.Direction * 5000, params)
			if res and res.Position then
				root.CFrame = CFrame.new(res.Position + Vector3.new(0, 3, 0))
				root.AssemblyLinearVelocity = Vector3.zero
			end
		end)
		toast(T("clickTpOn"))
	end

	-- ---------- Waypoint: เซฟตำแหน่ง / วาร์ปกลับ (เก็บ JSON แยก PlaceId) ----------
	local waypoints = {}
	local function wpFile() return ensureDir() .. "/waypoints.json" end
	local function saveWaypoints()
		if type(writefile) ~= "function" then return end
		pcall(writefile, wpFile(), HttpService:JSONEncode(waypoints))
	end
	do
		if type(readfile) == "function" and type(isfile) == "function" then
			local okF, has = pcall(isfile, wpFile())
			if okF and has then
				local ok, data = pcall(function() return HttpService:JSONDecode(readfile(wpFile())) end)
				if ok and type(data) == "table" then waypoints = data end
			end
		end
	end
	local function doWaypoints()
		local opts = {{label = T("wpAdd"), value = "__add"}}
		for i, w in ipairs(waypoints) do
			opts[#opts + 1] = {label = w.name .. "  (" .. fmtNum(w.pos.x) .. ", " .. fmtNum(w.pos.y) .. ", " .. fmtNum(w.pos.z) .. ")", value = i}
		end
		opts[#opts + 1] = {label = T("wpClear"), value = "__clear"}
		openPicker(T("wpTitle"), opts, nil, function(opt)
			if opt.value == "__add" then
				local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
				if not root then toast(T("noChar")) return end
				local nm = (searchBox.Text ~= "" and searchBox.Text) or ("WP" .. (#waypoints + 1))
				waypoints[#waypoints + 1] = {name = nm, pos = {x = root.Position.X, y = root.Position.Y, z = root.Position.Z}}
				saveWaypoints()
				toast(T("wpAdded"))
			elseif opt.value == "__clear" then
				waypoints = {}
				saveWaypoints()
				toast(T("wpCleared"))
			else
				local w = waypoints[opt.value]
				if not w then return end
				local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
				if not root then toast(T("noChar")) return end
				root.CFrame = CFrame.new(w.pos.x, w.pos.y, w.pos.z)
				root.AssemblyLinearVelocity = Vector3.zero
				toast(T("tpDone"))
			end
		end)
	end

	-- ---------- Character editor: ค่าตัวละคร (client ภาพล้วน) + noclip + fly ----------
	local noclipConn, flyConn = nil, nil
	local flyKeys = {}
	local function humanoid()
		return LP.Character and LP.Character:FindFirstChildOfClass("Humanoid")
	end
	local function doNoclip()
		local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if noclipConn then
			noclipConn:Disconnect() noclipConn = nil
			toast(T("noclipOff"))
			return
		end
		if not root then toast(T("noChar")) return end
		noclipConn = RunService.Heartbeat:Connect(function()
			local char = LP.Character
			if not char then return end
			for _, d in ipairs(char:GetDescendants()) do
				if d:IsA("BasePart") then d.CanCollide = false end
			end
		end)
		toast(T("noclipOn"))
	end
	local function doFly()
		local root = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
		if flyConn then
			flyConn:Disconnect() flyConn = nil
			for _, c2 in ipairs(flyKeys) do pcall(function() c2:Disconnect() end) end
			flyKeys = {}
			local h = humanoid()
			if h then h.PlatformStand = false end
			toast(T("flyOff"))
			return
		end
		if not root then toast(T("noChar")) return end
		local h = humanoid()
		if h then h.PlatformStand = true end
		local up = false
		flyKeys[#flyKeys + 1] = UIS.InputBegan:Connect(function(i)
			if i.KeyCode == Enum.KeyCode.Space or i.KeyCode == Enum.KeyCode.E then up = true end
		end)
		flyKeys[#flyKeys + 1] = UIS.InputEnded:Connect(function(i)
			if i.KeyCode == Enum.KeyCode.Space or i.KeyCode == Enum.KeyCode.E then up = false end
		end)
		flyConn = RunService.Heartbeat:Connect(function(dt)
			local r = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
			if not r then return end
			r.AssemblyLinearVelocity = Vector3.zero
			local cam = workspace.CurrentCamera
			local dir = Vector3.zero
			if cam then
				local lf = cam.CFrame.LookVector
				dir = dir + Vector3.new(lf.X, 0, lf.Z)
			end
			if up then dir = dir + Vector3.new(0, 1, 0) end
			if dir.Magnitude > 0 then r.CFrame = r.CFrame + dir.Unit * 60 * dt end
		end)
		toast(T("flyOn"))
	end
	local function doCharEditor()
		openModal(math.min(320, dockW - 24), 280, function(c)
			mk("TextLabel", {Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -28, 0, 20), BackgroundTransparency = 1, Text = T("charTitle"), Font = FONT_B, TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42}, c)
			local function statRow(y, label, getter, setter)
				mk("TextLabel", {Position = UDim2.new(0, 14, 0, y), Size = UDim2.new(0.5, 0, 0, 30), BackgroundTransparency = 1, Text = label, Font = FONT, TextSize = 13, TextColor3 = C.sub, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42}, c)
				local box = mk("TextBox", {Position = UDim2.new(0.5, 0, 0, y), Size = UDim2.new(0.5, -14, 0, 30), BackgroundColor3 = C.panel, BorderSizePixel = 0, Font = FONT, TextSize = 13, TextColor3 = C.text, ClearTextOnFocus = false, Text = fmtNum(getter()), ZIndex = 42}, c)
				corner(box, 8)
				pad(box, 8, 4)
				box.FocusLost:Connect(function()
					local n = tonumber(box.Text)
					if n then pcall(setter, n) end
				end)
			end
			statRow(34, "WalkSpeed", function() local h = humanoid() return h and h.WalkSpeed or 0 end, function(v) local h = humanoid() if h then h.WalkSpeed = v end end)
			statRow(70, "JumpPower", function() local h = humanoid() return h and h.JumpPower or 0 end, function(v) local h = humanoid() if h then h.JumpPower = v end end)
			statRow(106, "HipHeight", function() local h = humanoid() return h and h.HipHeight or 0 end, function(v) local h = humanoid() if h then h.HipHeight = v end end)
			statRow(142, "Gravity", function() return workspace.Gravity end, function(v) workspace.Gravity = v end)
			local function toggle(y, label, on, fn)
				local b = mk("TextButton", {Position = UDim2.new(0, 14, 0, y), Size = UDim2.new(1, -28, 0, 38), BackgroundColor3 = on and C.accent or C.hover, Text = label, Font = FONT_B, TextSize = 13, TextColor3 = C.text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 42}, c)
				corner(b, 10)
				b.Activated:Connect(function() closeModal() fn() end)
			end
			toggle(184, (noclipConn and "● " or "") .. T("noclip"), noclipConn ~= nil, doNoclip)
			toggle(228, (flyConn and "● " or "") .. T("fly"), flyConn ~= nil, doFly)
		end)
	end

	-- ---------- Player list: เลือกผู้เล่น → วาร์ปไปหา ----------
	local function doPlayers()
		local list = {}
		for _, p in ipairs(Players:GetPlayers()) do
			if p ~= LP then list[#list + 1] = p end
		end
		table.sort(list, function(a, b) return a.Name:lower() < b.Name:lower() end)
		local opts = {}
		for i, p in ipairs(list) do opts[i] = {label = p.Name, value = i} end
		if #opts == 0 then toast(T("noPlayers")) return end
		openPicker(T("playersTitle"), opts, nil, function(opt)
			local p = list[opt.value]
			if not p then return end
			local root = p.Character and p.Character:FindFirstChild("HumanoidRootPart")
			if not root then toast(T("noChar")) return end
			local my = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
			if my then
				my.CFrame = root.CFrame * CFrame.new(3, 0, 0)
				my.AssemblyLinearVelocity = Vector3.zero
			end
			toast(T("tpDone"))
		end)
	end

	-- ---------- Batch edit: แก้ค่า property เดียวให้ผลค้นหาทั้งชุด ----------
	local function doBatchEdit()
		if not searchResults or #searchResults == 0 then toast(T("noResults")) return end
		local name = (searchBox.Text or ""):match("^%s*prop:%s*([%w_]+)")
		if not name then toast(T("batchNeedProp")) return end
		local inst = searchResults[1].inst
		local def
		for _, p in ipairs(collectProps(inst)) do if p[1] == name then def = p break end end
		if not def then toast(T("editFail")) return end
		local ok, cur = pcall(function() return inst[name] end)
		if not ok then toast(T("editFail")) return end
		openModal(math.min(300, dockW - 24), 200, function(c)
			mk("TextLabel", {Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -28, 0, 32), BackgroundTransparency = 1, Text = string.format(T("batchTitle"), #searchResults, name), Font = FONT_B, TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, ZIndex = 42}, c)
			local box = mk("TextBox", {Position = UDim2.new(0, 14, 0, 44), Size = UDim2.new(1, -28, 0, 34), BackgroundColor3 = C.panel, BorderSizePixel = 0, Font = FONT, TextSize = 13, TextColor3 = C.text, ClearTextOnFocus = false, Text = fmt(cur), ZIndex = 42}, c)
			corner(box, 8)
			pad(box, 8, 8)
			local apply = mk("TextButton", {Position = UDim2.new(0, 14, 1, -52), Size = UDim2.new(1, -28, 0, 38), BackgroundColor3 = C.accent, Text = T("save"), Font = FONT_B, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 42}, c)
			corner(apply, 10)
			apply.Activated:Connect(function()
				local n = 0
				for _, r in ipairs(searchResults) do
					local okC, cur2 = pcall(function() return r.inst[name] end)
					local okE, nv = pcall(parseValue, box.Text, def[3], okC and cur2 or nil)
					if okE and nv ~= nil and pcall(function() r.inst[name] = nv end) then n = n + 1 end
				end
				closeModal()
				toast(string.format(T("batchDone"), n))
			end)
		end)
	end

	-- ---------- Asset preview: เล่นเสียง / ดูรูป จาก asset ในเกม ----------
	local ASSET_PREVIEW = {Sound = {"SoundId"}, ImageLabel = {"Image"}, ImageButton = {"Image"}, Decal = {"Texture"}, Texture = {"Texture"}}
	local function doAssetPreview()
		local items = {}
		pcall(function()
			for _, d in ipairs(game:GetDescendants()) do
				local props = ASSET_PREVIEW[d.ClassName]
				if props then
					for _, p in ipairs(props) do
						local ok, v = pcall(function() return d[p] end)
						if ok and type(v) == "string" and v:find("rbxassetid://") then
							items[#items + 1] = {name = d.Name .. " (" .. p .. ")", id = v, isSound = d.ClassName == "Sound"}
						end
					end
				end
			end
		end)
		local seen, uniq = {}, {}
		for _, it in ipairs(items) do
			if not seen[it.id] then seen[it.id] = true uniq[#uniq + 1] = it end
		end
		if #uniq == 0 then toast(T("assetNone")) return end
		local opts = {}
		for i, it in ipairs(uniq) do opts[i] = {label = (it.isSound and "🔊 " or "🖼 ") .. it.name .. "  " .. it.id:gsub("rbxassetid://", ""), value = i} end
		openPicker(T("assetPrevTitle"), opts, nil, function(opt)
			local it = uniq[opt.value]
			if it.isSound then
				local s = Instance.new("Sound")
				s.SoundId = it.id
				s.Volume = 0.6
				-- ใส่ที่ตัวละครเพื่อให้ได้ยิน (ScreenGui ไม่มีตำแหน่ง 3D เสียงไม่ออก) / parent to the character so it's audible (a ScreenGui has no 3D position)
				local holder = (LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")) or workspace
				s.Parent = holder
				s:Play()
				task.delay(8, function() pcall(function() s:Destroy() end) end)
			else
				openModal(math.min(320, dockW - 24), 260, function(c)
					local img = mk("ImageLabel", {Position = UDim2.new(0, 14, 0, 12), Size = UDim2.new(1, -28, 1, -72), BackgroundColor3 = C.panel, BorderSizePixel = 0, ScaleType = Enum.ScaleType.Fit, Image = it.id, ZIndex = 42}, c)
					corner(img, 8)
					local closeB = mk("TextButton", {Position = UDim2.new(0, 14, 1, -48), Size = UDim2.new(1, -28, 0, 36), BackgroundColor3 = C.hover, Text = T("close"), Font = FONT_B, TextSize = 13, TextColor3 = C.text, AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 42}, c)
					corner(closeB, 9)
					closeB.Activated:Connect(closeModal)
				end)
			end
		end)
	end

	-- ---------- Config editor: ดู/แก้ settings.txt ดิบ (lang/pick/model/tapui แก้ปุ่มหัวแผงได้ทันที) ----------
	local function doConfig()
		local function readRaw()
			if type(readfile) ~= "function" or type(isfile) ~= "function" then return nil end
			local okF, has = pcall(isfile, "MiniDex/settings.txt")
			if okF and has then return readfile("MiniDex/settings.txt") end
			return nil
		end
		openModal(math.min(320, dockW - 24), 250, function(c)
			mk("TextLabel", {Position = UDim2.new(0, 14, 0, 8), Size = UDim2.new(1, -28, 0, 20), BackgroundTransparency = 1, Text = T("configTitle"), Font = FONT_B, TextSize = 13, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 42}, c)
			local box = mk("TextBox", {Position = UDim2.new(0, 14, 0, 32), Size = UDim2.new(1, -28, 0, 120), BackgroundColor3 = C.panel, BorderSizePixel = 0, ClearTextOnFocus = false, MultiLine = true, Text = readRaw() or "", PlaceholderText = "lang=TH", PlaceholderColor3 = C.sub, Font = Enum.Font.Code, TextSize = 12, TextColor3 = C.text, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, ZIndex = 42}, c)
			corner(box, 8)
			pad(box, 6, 6)
			local saveB = mk("TextButton", {Position = UDim2.new(0, 14, 1, -48), Size = UDim2.new(0.5, -18, 0, 36), BackgroundColor3 = C.accent, Text = T("save"), Font = FONT_B, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 42}, c)
			corner(saveB, 9)
			local resetB = mk("TextButton", {Position = UDim2.new(0.5, 6, 1, -48), Size = UDim2.new(0.5, -18, 0, 36), BackgroundColor3 = C.danger, Text = T("reset"), Font = FONT_B, TextSize = 13, TextColor3 = Color3.new(1, 1, 1), AutoButtonColor = false, BorderSizePixel = 0, ZIndex = 42}, c)
			corner(resetB, 9)
			saveB.Activated:Connect(function()
				genv.X2ZU_SET = {}
				for line in (box.Text .. "\n"):gmatch("(.-)\n") do
					local k, v = line:match("^(%w+)=(.*)$")
					if k then genv.X2ZU_SET[k] = v end
				end
				if type(writefile) == "function" then
					local rows = {}
					for k, v in pairs(genv.X2ZU_SET) do rows[#rows + 1] = k .. "=" .. v end
					table.sort(rows)
					if type(makefolder) == "function" then pcall(makefolder, "MiniDex") end
					pcall(writefile, "MiniDex/settings.txt", table.concat(rows, "\n"))
				end
				closeModal()
				toast(T("configSaved"))
			end)
			resetB.Activated:Connect(function()
				genv.X2ZU_SET = {}
				if type(writefile) == "function" then pcall(writefile, "MiniDex/settings.txt", "") end
				closeModal()
				toast(T("configReset"))
			end)
		end)
	end

	-- ---------- เมนู Tools ----------
	local function openToolsMenu()
		local function hookCount() local n = 0 for _ in pairs(hooks) do n = n + 1 end return n end
		local function item(key, fn) return {l = function() return T(key) end, f = fn} end
		-- เมนูจัดเป็นหมวด (กดหมวดก่อน) หรือค้นด้วยคำในช่องค้นหาข้อความเมนู / menu grouped by category, or searched by the search-box text
		local MENU = {
			{key = "catScript", items = {
				item("tScript", doScriptView), item("tScriptAll", doScriptAll), item("tGrep", doGrep), item("tRefs", doRemoteRefs),
				item("tReq", doRequireMap), item("tInspEnv", doInspectEnv), item("tSSnap", doScriptSnap), item("tSDiff", doScriptDiff),
				{l = function() return (autoOn() and "● " or "") .. T("tAuto") end, f = doAutoToggle},
			}},
			{key = "catRemote", items = {
				item("tConn", doConnections), item("tInspConn", doInspectConns), item("tGConn", doGlobalConns), item("tCb", doCallbacks),
				{l = function() return string.format(T("tHooks"), hookCount()) end, f = doHooksManage}, item("tHookCalls", doHookCalls),
				item("tSpy", doRemoteSpy), item("tRemoteList", doRemoteList),
			}},
			{key = "catMemory", items = {
				item("tGc", doGcSearch), item("tScanNew", doScanNew), item("tScanNext", doScanNext),
				{l = function() return string.format(T("tScanShow"), scanState and #scanState.cands or 0) end, f = doScanShow},
				item("tFuncSearch", doFuncSearch), item("tScriptFuncs", doScriptFuncs), item("tThreads", doThreads), item("tGlobals", doGlobals), item("tMods", doLoadedModules),
				item("tInspMeta", doInspectMeta), item("tHidden", doHidden), item("tNil", doNilInstances),
				item("tAttr", doAttrTags), item("tStats", doStats), item("tAssets", doAssets),
			}},
			{key = "catWatch", items = {
				{l = function() return ((selected and kidWatch[selected]) and "● " or "") .. T("tKids") end, f = doKids},
				{l = function() return (spawnConns and "● " or "") .. T("tSpawn") end, f = doSpawnToggle},
				item("tTimeline", doTimeline), item("tFreeze", doFreeze),
			}},
			{key = "catCompare", items = {
				item("tCompare", doCompare), item("tSnap", doSnapshot),
				{l = function() return string.format(T("tDiff"), snap and snap.t or T("tDiffNone")) end, f = doDiff},
				{l = function() return string.format(T("tHl"), searchResults and #searchResults or 0) .. (hlFolder and "  ●" or "") end, f = doHighlight},
			}},
			{key = "catExport", items = {item("tExpUI", doExportUI), item("tExpHtml", doExportHtml), {l = function() return T("tSpeed") .. ": " .. speedLabel() end, f = doSpeedPick}}},
			{key = "catGeneral", items = {
				item("tHistBack", function() histTo(hpos - 1) end), item("tHistFwd", function() histTo(hpos + 1) end), item("tHistList", doHistList),
				item("tCopyFmt", doCopyPathFmt), item("tFilter", doFilterPick),
				item("tBmAdd", doBmAdd), {l = function() return string.format(T("tBmOpen"), #bookmarks) end, f = doBmOpen}, item("tBmClear", doBmClear),
				item("tPresetSave", doPresetSave), item("tPresetOpen", doPresetOpen),
				{l = function() return string.format(T("tErrLog"), #errBuf) end, f = doErrLog},
			}},
			{key = "catGame", items = {
				item("tClickTp", doClickTp), item("tWaypoints", doWaypoints), item("tCharEditor", doCharEditor),
				item("tPlayers", doPlayers), item("tBatchEdit", doBatchEdit), item("tAssetPrev", doAssetPreview),
				item("tConfig", doConfig),
			}},
		}
		local cats = {}
		for i, c in ipairs(MENU) do cats[#cats + 1] = {label = T(c.key) .. "  (" .. #c.items .. ")", value = i} end
		cats[#cats + 1] = {label = T("menuSearch"), value = 0}
		openPicker(T("toolsTitle"), cats, nil, function(opt)
			local items = {}
			if opt.value == 0 then
				local q = (searchBox.Text or ""):lower()
				for _, c in ipairs(MENU) do
					for _, it in ipairs(c.items) do
						local lb = it.l()
						if q == "" or lb:lower():find(q, 1, true) then items[#items + 1] = {label = lb, value = it} end
					end
				end
			else
				for _, it in ipairs(MENU[opt.value].items) do items[#items + 1] = {label = it.l(), value = it} end
			end
			if #items == 0 then toast(T("menuNone")) return end
			openPicker(opt.value == 0 and T("menuSearch") or T(MENU[opt.value].key), items, nil, function(o) o.value.f() end)
		end)
	end

	-- ปุ่ม Tools บนแถวชื่อของ Properties (ซ้ายของปุ่ม Code) / the Tools button on the name row, left of Code
	propsName.Size = UDim2.new(1, -184, 0, 22)
	local tb = mk("TextButton", {
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -120, 0, 5), Size = UDim2.fromOffset(50, 18),
		BackgroundColor3 = C.hover, BackgroundTransparency = 0.35, AutoButtonColor = false, Font = FONT_B, TextSize = 11,
		TextColor3 = C.accent, Text = "", BorderSizePixel = 0,
	}, propsHead)
	corner(tb, 6)
	bind(tb, "Text", "tools")
	tb.MouseEnter:Connect(function() tween(tb, 0.12, {BackgroundColor3 = C.accent, TextColor3 = Color3.new(1, 1, 1)}) end)
	tb.MouseLeave:Connect(function() tween(tb, 0.15, {BackgroundColor3 = C.hover, TextColor3 = C.accent}) end)
	tb.Activated:Connect(openToolsMenu)

	conns[#conns + 1] = {Disconnect = function() -- ปิดสคริปต์: เลิก watch children + ลบ highlight + ปิด toggle เกม/ตัวละคร / on close: drop child watches, highlights and game/char toggles
		clearHl()
		for _, w in pairs(kidWatch) do
			for _, c in ipairs(w) do pcall(function() c:Disconnect() end) end
		end
		kidWatch = {}
		if clickTpConn then pcall(function() clickTpConn:Disconnect() end) clickTpConn = nil end
		if noclipConn then pcall(function() noclipConn:Disconnect() end) noclipConn = nil end
		if flyConn then pcall(function() flyConn:Disconnect() end) flyConn = nil end
		for _, c2 in ipairs(flyKeys) do pcall(function() c2:Disconnect() end) end
		flyKeys = {}
	end}
end)()

---------------- แตะเลือก UI ในเกม (GuiObject) ----------------
-- เปิดด้วยปุ่ม "UI" ที่หัวแผง: แตะตรงไหน เลือก UI ชิ้นบนสุดตรงนั้น แตะที่เดิมซ้ำ = ไล่ลงไปชิ้นที่อยู่ข้างใต้ (ทีละชั้น)
-- ไม่เช็ค gameProcessed เพราะการแตะปุ่มของเกมจะถูกเกมกินไปก่อน แต่เราต้องการเลือกมันนั่นแหละ
-- Enabled by the "UI" pill in the header: tap selects the top-most UI under the finger; tapping the same spot again
-- walks down to the next one underneath. gameProcessed is ignored on purpose: game buttons eat the tap but we want to select them.
-- ห่อด้วย function ที่เรียกทันที: local ข้างในอยู่ในโควต้าของ function นี้ ไม่นับรวมกับ local ระดับบนสุด (จำกัด 200)
-- (do...end ธรรมดายังนับรวมอยู่ เพราะ local ด้านนอกยังไม่หมดอายุ เลยเคยทำให้คอมไพล์ไม่ผ่าน)
-- wrapped in an immediately-called function: its locals use their own 200 quota, not the main chunk's.
-- (a plain do...end still counts toward the main chunk because the outer locals are still alive, which broke compilation)
;(function()
	local GuiService = game:GetService("GuiService")
	local hl = mk("Frame", {BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 5, Active = false}, gui)
	stroke(hl, C.accent, 2, 0)
	local lastPos, lastIdx, lastTime = nil, 0, 0
	local downAt = nil

	local function insideOurs(obj, p) -- p = พิกัดหน้าจอจริง (รวม inset) / real screen point
		local a, sz = obj.AbsolutePosition, obj.AbsoluteSize
		return p.X >= a.X and p.X <= a.X + sz.X and p.Y >= a.Y and p.Y <= a.Y + sz.Y
	end

	-- UI ชิ้นนี้ "เห็นอยู่บนจอจริง" ไหม: ไม่ใช่ของแผง Dex เอง, ScreenGui เปิดอยู่, ทุกชั้นแม่ Visible,
	-- ไม่โดน ClipsDescendants ตัดตรงจุดที่แตะ, และตัวมันเองมีอะไรวาดจริง (พื้นหลัง/ข้อความ/รูป/ขอบ ไม่ใช่เฟรมโปร่งใส)
	-- Is this UI really visible on the player's screen: not our own Dex, ScreenGui enabled, every ancestor Visible,
	-- not clipped away at the tap point, and it draws something itself (background/text/image/stroke, not a see-through frame)
	local function isSeen(o, p)
		if o:IsDescendantOf(gui) then return false end
		local sz = o.AbsoluteSize
		if sz.X <= 0 or sz.Y <= 0 then return false end
		local anc = o.Parent
		while anc do
			if anc:IsA("ScreenGui") then
				if not anc.Enabled then return false end
				break
			elseif anc:IsA("GuiObject") then
				if not anc.Visible then return false end
				if anc:IsA("CanvasGroup") and anc.GroupTransparency >= 1 then return false end
				if anc.ClipsDescendants then
					local a, s2 = anc.AbsolutePosition, anc.AbsoluteSize
					if p.X < a.X or p.X > a.X + s2.X or p.Y < a.Y or p.Y > a.Y + s2.Y then return false end
				end
			end
			anc = anc.Parent
		end
		if o:IsA("CanvasGroup") and o.GroupTransparency >= 1 then return false end
		if o.BackgroundTransparency < 1 then return true end
		if (o:IsA("TextLabel") or o:IsA("TextButton") or o:IsA("TextBox")) and o.Text ~= "" and o.TextTransparency < 1 then return true end
		if (o:IsA("ImageLabel") or o:IsA("ImageButton")) and o.Image ~= "" and o.ImageTransparency < 1 then return true end
		if o:IsA("ViewportFrame") or o:IsA("VideoFrame") then return true end
		for _, ch in ipairs(o:GetChildren()) do
			if ch:IsA("UIStroke") and ch.Enabled and ch.Transparency < 1 then return true end
		end
		return false
	end

	local function pickUI(p)
		local pg = LP:FindFirstChildOfClass("PlayerGui")
		if not pg then return end
		local ok, all = pcall(function() return pg:GetGuiObjectsAtPosition(p.X, p.Y) end)
		local hits = {}
		if ok then
			for _, o in ipairs(all) do
				local okS, seen = pcall(isSeen, o, p)
				if okS and seen then hits[#hits + 1] = o end
			end
		end
		if #hits == 0 then toast(T("noUi")) return end
		if lastPos and (p - lastPos).Magnitude < 8 and os.clock() - lastTime < 4 then
			lastIdx = lastIdx % #hits + 1 -- แตะที่เดิม: ชิ้นถัดไปข้างล่าง / same spot: next one underneath
		else
			lastIdx = 1
		end
		lastPos, lastTime = p, os.clock()
		setSelected(hits[lastIdx], true, true)
	end

	conns[#conns + 1] = UIS.InputBegan:Connect(function(i)
		if genv.X2ZU_UIPICK and isTap(i) then downAt = Vector2.new(i.Position.X, i.Position.Y) end
	end)
	conns[#conns + 1] = UIS.InputEnded:Connect(function(i)
		if not downAt or not isTap(i) then return end
		local start = downAt
		downAt = nil
		if not genv.X2ZU_UIPICK then return end
		local now = Vector2.new(i.Position.X, i.Position.Y)
		if (now - start).Magnitude > 12 then return end -- ลากอยู่ ไม่ใช่แตะ / a drag, not a tap
		local screenP = now + GuiService:GetGuiInset() -- gui ของเราใช้ IgnoreGuiInset เลยต้องบวก inset / our gui ignores the inset
		if insideOurs(dock, screenP) or insideOurs(toggleBtn, screenP) then return end -- แตะแผงตัวเอง ไม่เลือก / ignore taps on our own panel
		pickUI(now)
	end)

	-- กรอบฟ้าครอบ UI ที่เลือก (SelectionBox ใช้กับ GuiObject ไม่ได้) / blue outline for the selected UI (SelectionBox cannot adorn a GuiObject)
	conns[#conns + 1] = RunService.Heartbeat:Connect(function()
		local g = selected
		if g and typeof(g) == "Instance" and g:IsA("GuiObject") and g:IsDescendantOf(game) then
			local a, sz = g.AbsolutePosition, g.AbsoluteSize
			local inset = GuiService:GetGuiInset()
			hl.Position = UDim2.fromOffset(a.X, a.Y + inset.Y)
			hl.Size = UDim2.fromOffset(sz.X, sz.Y)
			hl.Visible = true
		else
			hl.Visible = false
		end
	end)
end)()

---------------- ติดตามเกมเปลี่ยน + อัปเดตค่าสด ----------------
conns[#conns + 1] = game.DescendantAdded:Connect(function(d)
	local p = d.Parent
	if p then sortCache[p] = nil end
	dirty = true
end)
conns[#conns + 1] = game.DescendantRemoving:Connect(function(d)
	local p = d.Parent
	if p then sortCache[p] = nil end
	dirty = true
end)

local acc = 0
conns[#conns + 1] = RunService.Heartbeat:Connect(function(dt)
	acc = acc + dt
	if acc < 0.35 then return end
	acc = 0
	if not dockShown then return end
	if dirty then
		dirty = false
		rebuildFlat()
	end
	-- ชื่อในต้นไม้ (เกมอาจเปลี่ยนชื่อ)
	for _, r in ipairs(treeList.pool) do
		if r.node and r.root.Visible and r.nameL.Text ~= r.node.inst.Name then
			r.nameL.Text = r.node.inst.Name
			local p = r.node.inst.Parent
			if p then sortCache[p] = nil end -- เปลี่ยนชื่อ = ลำดับเรียงเก่าใช้ไม่ได้ ต้องเรียงใหม่ / a rename invalidates the cached sort order
			dirty = true
		end
	end
	if selected and propsName.Text ~= selected.Name then updateHeader() end
	-- ค่า property (ข้ามถ้าแท็บ Properties ไม่ได้เปิดอยู่)
	if mode == "split" or tab == "props" then
		for _, r in ipairs(propList.pool) do
			if r.item and r.root.Visible then refreshRowValue(r) end
		end
	end
end)

---------------- เก็บกวาดตอนรันซ้ำ ----------------
genv.X2ZU_DEX_CLEANUP = function()
	for _, c in ipairs(conns) do pcall(function() c:Disconnect() end) end
	if ancestryConn then pcall(function() ancestryConn:Disconnect() end) end
	pcall(function() gui:Destroy() end)
end

---------------- เริ่มทำงาน ----------------
apiLabel.Text = T(apiKey)
updateHeader()
layout()
placeDockNow()
setTab("explorer", false)
expanded[workspace] = true
rebuildFlat()
buildPropItems(false)
task.defer(layout)

-- โหลด API ใน background (ไม่บล็อก UI)
task.spawn(function()
	local data, fresh = loadAPI()
	if data then
		API = data
		apiKey = "apiReady"
		if fresh then toast(T("loadedFresh")) end
		if selected then buildPropItems(true) end
	else
		apiKey = "apiLimited"
	end
	apiLabel.Text = T(apiKey)
end)
