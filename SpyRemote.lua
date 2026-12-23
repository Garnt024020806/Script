--!native
--50/50 this breaks but it's a beta for a reason!

if getgenv().SimpleSpyExecuted and type(getgenv().SimpleSpyShutdown) == "function" then
    getgenv().SimpleSpyShutdown()
end

local realconfigs = {
    logcheckcaller = true,
    autoblock = false,
    funcEnabled = true,
    advancedinfo = true,
    --logreturnvalues = false,
    supersecretdevtoggle = true,
    outputMaxNodes = 1024,
    outputMaxDepth = 16,
    outputMaxBytes = 65536,
    outputSegmentBytes = 131072,
    outputMaxPending = 512,           -- คิวรอสร้างโค้ด replay (เกินนี้บันทึกแค่ snapshot กัน memory ค้าง)
    logFrameBudget = 0.004,           -- งบเวลาปลดคิว log ต่อเฟรม (วินาที) กันอืดตอนยิงถี่
    outputSeparatorWidth = 96,        -- ความยาวเส้นคั่นระหว่าง call ในไฟล์ output (0 = ไม่คั่น)
    lang = "TH" -- UI language: "TH" or "EN" (saved in Settings.json)
}

local configs = newproxy(true)
local configsmetatable = getmetatable(configs)

configsmetatable.__index = function(self,index)
    return realconfigs[index]
end

local oth = syn and syn.oth
local unhook = oth and oth.unhook
local hook = oth and oth.hook

local lower = string.lower
local byte = string.byte
local round = math.round
local running = coroutine.running
local resume = coroutine.resume
local status = coroutine.status
local yield = coroutine.yield
local create = coroutine.create
local close = coroutine.close
local OldDebugId = game.GetDebugId
local info = debug.info

local IsA = game.IsA
local tostring = tostring
local tonumber = tonumber
local delay = task.delay
local spawn = task.spawn
local clear = table.clear
local clone = table.clone

local function blankfunction(...)
    return ...
end

local get_thread_identity = (syn and syn.get_thread_identity) or getidentity or getthreadidentity
local set_thread_identity = (syn and syn.set_thread_identity) or setidentity
local islclosure = islclosure or is_l_closure
local threadfuncs = (get_thread_identity and set_thread_identity and true) or false

local getinfo = getinfo or blankfunction
local getupvalues = getupvalues or debug.getupvalues or blankfunction
local getconstants = getconstants or debug.getconstants or blankfunction

local getcustomasset = getsynasset or getcustomasset
local getcallingscript = getcallingscript or blankfunction
local newcclosure = newcclosure or blankfunction
local clonefunction = clonefunction or blankfunction
local cloneref = cloneref or blankfunction
local request = request or syn and syn.request
local makewritable = makewriteable or function(tbl)
    setreadonly(tbl,false)
end
local makereadonly = makereadonly or function(tbl)
    setreadonly(tbl,true)
end
local isreadonly = isreadonly or table.isfrozen

local setclipboard = setclipboard or toclipboard or set_clipboard or (Clipboard and Clipboard.set) or function(...)
    return ErrorPrompt("Attempted to set clipboard: "..(...),true)
end

local hookmetamethod = hookmetamethod or (makewriteable and makereadonly and getrawmetatable) and function(obj: any, metamethod: string, func: any)
    local old = getrawmetatable(obj)

    if hookfunction then
        return hookfunction(old[metamethod],func)
    else
        local oldmetamethod = old[metamethod]
        makewriteable(old)
        old[metamethod] = func
        makereadonly(old)
        return oldmetamethod
    end
end

local function Create(instance, properties, children)
    local obj = Instance.new(instance)

    for i, v in next, properties or {} do
        obj[i] = v
        for _, child in next, children or {} do
            child.Parent = obj;
        end
    end
    return obj;
end

local function SafeGetService(service)
    return cloneref(game:GetService(service))
end

local function Search(logtable,tbl)
    table.insert(logtable,tbl)
    
    for i,v in tbl do
        if type(v) == "table" then
            return table.find(logtable,v) ~= nil or Search(v)
        end
    end
end

-- ของเดิมใช้ "เคยเห็น table นี้ไหม" เป็นเงื่อนไข cycle → args ที่มี table ตัวเดียวกัน 2 ที่ (ไม่ใช่ loop จริง)
-- โดนข้ามทั้ง call และมัน return ที่ table ตัวแรก ทำให้ตรวจไม่ครบทั้ง args
-- ตัวนี้ตรวจ cycle แบบ DFS ตาม path ปัจจุบัน + memo table ที่ตรวจแล้ว จึงไม่ระเบิดกับ DAG และไม่นับของแชร์กัน
local CYCLE_MAX_NODES = 4096
local function IsCyclicTable(root)
    local onPath, done, nodes = {[root] = true}, {}, 0

    local function walk(tbl)
        nodes += 1
        if nodes > CYCLE_MAX_NODES then return false end -- ใหญ่เกินตรวจ: ยอมให้ log ต่อ (deepclone/outputValue กัน cycle ไว้แล้ว)
        for _, v in next, tbl do
            if type(v) == "table" then
                if onPath[v] then return true end -- วนกลับมาหา ancestor ของตัวเอง = cycle จริง
                if not done[v] then
                    onPath[v] = true
                    if walk(v) then return true end
                    onPath[v] = nil
                    done[v] = true
                end
            end
        end
        return false
    end

    return walk(root)
end

local function deepclone(args: any, copies: any): any
    local copy = nil
    copies = copies or {}

    if type(args) == 'table' then
        if copies[args] then
            copy = copies[args]
        else
            copy = {}
            copies[args] = copy
            for i, v in next, args do
                copy[deepclone(i, copies)] = deepclone(v, copies)
            end
        end
    elseif typeof(args) == "Instance" then
        copy = cloneref(args)
    else
        copy = args
    end
    return copy
end

local function rawtostring(userdata)
    if type(userdata) == "table" or typeof(userdata) == "userdata" then
        local rawmetatable = getrawmetatable(userdata)
        local cachedstring = rawmetatable and rawget(rawmetatable, "__tostring")

        if cachedstring then
            local wasreadonly = isreadonly(rawmetatable)
            if wasreadonly then
                makewritable(rawmetatable)
            end
            rawset(rawmetatable, "__tostring", nil)
            local safestring = tostring(userdata)
            rawset(rawmetatable, "__tostring", cachedstring)
            if wasreadonly then
                makereadonly(rawmetatable)
            end
            return safestring
        end
    end
    return tostring(userdata)
end

local CoreGui = SafeGetService("CoreGui")
local Players = SafeGetService("Players")
local RunService = SafeGetService("RunService")
local UserInputService = SafeGetService("UserInputService")
local TweenService = SafeGetService("TweenService")
local ContentProvider = SafeGetService("ContentProvider")
local TextService = SafeGetService("TextService")
local http = SafeGetService("HttpService")
local GuiInset = game:GetService("GuiService"):GetGuiInset() :: Vector2 -- pulled from rewrite

local function jsone(str) return http:JSONEncode(str) end
local function jsond(str)
    local suc,err = pcall(http.JSONDecode,http,str)
    return suc and err or suc
end

function ErrorPrompt(Message,state)
    if getrenv then
        local ErrorPrompt = getrenv().require(CoreGui:WaitForChild("RobloxGui"):WaitForChild("Modules"):WaitForChild("ErrorPrompt")) -- File can be located in your roblox folder (C:\Users\%Username%\AppData\Local\Roblox\Versions\whateverversionitis\ExtraContent\scripts\CoreScripts\Modules)
        local prompt = ErrorPrompt.new("Default",{HideErrorCode = true})
        local ErrorStoarge = Create("ScreenGui",{Parent = CoreGui,ResetOnSpawn = false})
        local thread = state and running()
        prompt:setParent(ErrorStoarge)
        prompt:setErrorTitle("Simple Spy V3 Error")
        prompt:updateButtons({{
            Text = "Proceed",
            Callback = function()
                prompt:_close()
                ErrorStoarge:Destroy()
                if thread then
                    resume(thread)
                end
            end,
            Primary = true
        }}, 'Default')
        prompt:_open(Message)
        if thread then
            yield(thread)
        end
    else
        warn(Message)
    end
end

-- โหลดข้อความโค้ดจากเน็ต: บางเครื่อง game:HttpGet ส่งของผิดชนิดกลับมา เลยเช็คก่อน และมีทางสำรอง
local function fetchText(url)
    local ok, body = pcall(function() return game:HttpGet(url) end)
    if ok and type(body) == "string" then return body end
    local send = request or http_request or (http and http.request)
    if send then
        local okSend, res = pcall(send, {Url = url, Method = "GET"})
        if okSend and type(res) == "table" and res.StatusCode == 200 and type(res.Body) == "string" then
            return res.Body
        end
    end
    error("โหลดไฟล์ไม่ได้ / download failed: " .. url .. " (HttpGet: " .. typeof(body) .. ")", 0)
end

local Highlight = (isfile and loadfile and isfile("Highlight.lua") and loadfile("Highlight.lua")()) or loadstring(fetchText("https://raw.githubusercontent.com/78n/SimpleSpy/main/Highlight.lua"))()
local LazyFix = loadstring(fetchText("https://raw.githubusercontent.com/78n/Roblox/refs/heads/main/Lua/Libraries/DataToCode/DataToCode.luau"))() -- Very lazy fix as I'm legit just pasting it from the rewrite

-------------------------------------------------------------------------------
-- UI THEME: edit colors and sizes here
local Theme = {
    Top    = Color3.fromRGB(17, 19, 26),
    Side   = Color3.fromRGB(22, 25, 34),
    Main   = Color3.fromRGB(27, 30, 41),
    Code   = Color3.fromRGB(13, 15, 21),
    Item   = Color3.fromRGB(37, 42, 57),
    Accent = Color3.fromRGB(94, 234, 212),
    Select = Color3.fromRGB(46, 100, 116),
    Text   = Color3.fromRGB(232, 236, 245),
    Danger = Color3.fromRGB(239, 68, 68),
    Event  = Color3.fromRGB(250, 204, 21),
    Func   = Color3.fromRGB(167, 139, 250),
}
local TOP_H, LEFT_W, FN_H = 30, 150, 130 -- top bar height, log list width, button area height
local SEARCH_H = 52                       -- ความสูงช่องค้นหาเหนือลิสต์ / height of the search box above the log list
-- UI state (ต้องประกาศก่อนสร้าง UI ด้านล่าง ไม่งั้นเป็น nil แล้วสคริปต์ล้ม / must be declared before the UI below is built, or it is nil and the script dies)
--- UI state for the search box / pause toggle (kept in one table to save local slots)
local Extra = {
    paused = false, query = "", box = nil,
    view = "all",                    -- แท็บที่เปิดอยู่: all / out (เรายิงออก) / in (เกมยิงมาหาเรา) / current tab
    cnt = {out = 0, ["in"] = 0}, tabs = {}, -- จำนวนครั้งของแต่ละหมู่ + ปุ่มแท็บ / call counts per group + the tab buttons
    pins = {},                       -- ปักหมุด: pins[remote] = true / pinned remotes
    recording = false, rec = {},     -- อัดสคริปต์ / script recorder
    output = {active = false, count = 0, files = {}, starting = false, stopping = false, closed = false},
    logReturns = true,               -- จับค่าที่ server ตอบกลับ / capture RemoteFunction return values
    incoming = true, incSeen = {}, incConns = {}, incRate = {}, -- remote ที่ server ยิงมา / server -> client remotes
    quiet = {limit = 0, rate = {}, set = {}},  -- Quiet: limit = ยิงเกินกี่ครั้ง/วินาทีถึงซ่อน (0 = ปิด) / calls per second before auto-hiding (0 = off)
    dropped = 0,                     -- จำนวน call ที่คิว log ทิ้ง (ดูได้ในปุ่ม Stats) / calls dropped by the log queue
}
local MIN_W, MIN_H = 480, 300            -- smallest window size

-- Thai text, keyed by the English text used in the code. Add new buttons here.
local TH = {
    ["Copy Code"] = "ก๊อปโค้ด", ["Copy Remote"] = "ก๊อป Remote", ["Run Code"] = "รันโค้ด",
    ["Get Script"] = "หา Script", ["Function Info"] = "ข้อมูล Func", ["Clr Logs"] = "ล้าง Log", ["Pause"] = "หยุดจด", ["Quiet"] = "เงียบ", ["All"] = "รวม", ["Out"] = "ออก", ["In"] = "เข้า", ["Pin"] = "ปักหมุด", ["Stats"] = "สถิติ", ["Record"] = "อัดสคริปต์", ["Save Log"] = "บันทึก Log",
    ["Incoming"] = "รับจาก Server", ["Returns"] = "ค่าตอบกลับ", ["Run Edited"] = "รันที่แก้",
    ["Record Output"] = "อัด Output",
    ["Record IN and OUT to separate folders (in / out) before UI filters; recording continues during teleport. Click again to stop."] = "อัด IN/OUT แยกโฟลเดอร์ (in / out) ก่อนกรอง UI อัดต่อระหว่างย้ายโลก กดอีกทีเพื่อหยุด",
    ["Teleport detected; recording continues"] = "พบการย้ายโลก ยังอัดต่ออยู่",
    ["Recording output..."] = "กำลังอัด Output...",
    ["Output saved"] = "บันทึก Output แล้ว",
    ["Output save failed"] = "บันทึก Output ไม่สำเร็จ",
    ["Output recording requires writefile"] = "อัด Output ไม่ได้: executor ต้องรองรับ writefile",
    ["Could not create output file"] = "สร้างไฟล์ Output ไม่ได้",
    ["Click Record Output to retry"] = "กดอัด Output อีกครั้งเพื่อเซฟข้อมูลที่ค้าง",
    ["Output recovered"] = "เซฟข้อมูลที่ค้างแล้ว",
    ["Output uses numbered parts when appendfile is unavailable"] = "ถ้าไม่มี appendfile จะบันทึกเป็นไฟล์ part เรียงเลข",
    ["Exclude (i)"] = "ซ่อน (ตัวนี้)", ["Exclude (n)"] = "ซ่อน (ชื่อ)", ["Clr Blacklist"] = "เลิกซ่อน",
    ["Block (i)"] = "บล็อก (ตัวนี้)", ["Block (n)"] = "บล็อก (ชื่อ)", ["Clr Blocklist"] = "เลิกบล็อก",
    ["Decompile"] = "Decompile", ["Disable Info"] = "เปิดปิด Info", ["Autoblock"] = "กันสแปม",
    ["Logcheckcaller"] = "Log ฝั่งเรา", ["Advanced Info"] = "Info ละเอียด", ["Join Discord"] = "Discord",

    ["Click to copy code"] = "กดเพื่อก๊อปโค้ด",
    ["Click to copy the path of the remote"] = "กดเพื่อก๊อป path ของ remote",
    ["Click to execute code"] = "กดเพื่อรันโค้ด",
    ["Click to copy calling script to clipboard\nWARNING: Not super reliable, nil == could not find"] = "ก๊อป path ของ script ที่เรียก\nไม่ค่อยชัวร์ ถ้าได้ nil คือหาไม่เจอ",
    ["Click to view calling function information"] = "ดูข้อมูล function ที่เรียก remote",
    ["Click to clear logs"] = "ล้าง log ทั้งหมด",
    ["Click to exclude this Remote.\nExcluding a remote makes SimpleSpy ignore it, but it will continue to be usable."] = "เลิก log remote ตัวนี้ (เกมยังใช้ได้ปกติ)",
    ["Click to exclude all remotes with this name.\nExcluding a remote makes SimpleSpy ignore it, but it will continue to be usable."] = "เลิก log ทุก remote ชื่อนี้ (เกมยังใช้ได้ปกติ)",
    ["Click to clear the blacklist.\nExcluding a remote makes SimpleSpy ignore it, but it will continue to be usable."] = "กลับมา log ตัวที่ซ่อนไว้",
    ["Click to stop this remote from firing.\nBlocking a remote won't remove it from SimpleSpy logs, but it will not continue to fire the server."] = "กันไม่ให้ remote ตัวนี้ยิงไป server (ยัง log อยู่)",
    ["Click to stop remotes with this name from firing.\nBlocking a remote won't remove it from SimpleSpy logs, but it will not continue to fire the server."] = "กันไม่ให้ remote ชื่อนี้ยิงไป server (ยัง log อยู่)",
    ["Click to stop blocking remotes.\nBlocking a remote won't remove it from SimpleSpy logs, but it will not continue to fire the server."] = "เลิกบล็อกทั้งหมด",
    ["Decompile source script"] = "Decompile script ต้นทาง",
    ["Joins The Simple Spy Discord"] = "ก๊อปลิงก์ Discord ของ SimpleSpy",
    ["Toggle function info (because it can cause lag in some games)"] = "เก็บข้อมูล function (บางเกมทำให้แลค)",
    ["[BETA] Intelligently detects and excludes spammy remote calls from logs"] = "[BETA] ตัด remote ที่สแปมออกจาก log",
    ["Log remotes fired by the client"] = "log remote ที่ executor ยิงเองด้วย",
    ["Display more remoteinfo"] = "แสดงข้อมูล remote เพิ่ม",
    ["ENABLED"] = "เปิด", ["DISABLED"] = "ปิด",

    ["Search remote..."] = "ค้นหา remote...",
    ["Auto-hide remotes that fire too often (heartbeat spam). Click to cycle: 5 / 10 / 20 per second / off"] = "ซ่อน remote ที่ยิงถี่เกินอัตโนมัติ (พวก heartbeat) กดวนได้: 5 / 10 / 20 ครั้งต่อวินาที / ปิด",
    ["Pause logging new remotes (the game keeps running normally)"] = "หยุดจด remote ใหม่ชั่วคราว (เกมทำงานปกติ) กดอีกทีเพื่อจดต่อ",
    ["Run the code currently in the code box (edit the args first, then click)"] = "รันโค้ดที่อยู่ในกล่องโค้ดตอนนี้ (แก้ args ก่อนแล้วกด)",
    ["Paused"] = "หยุดจดแล้ว", ["Resumed"] = "จดต่อแล้ว",
    ["Pin the selected remote to the top of the list (click again to unpin)"] = "ปักหมุด remote ที่เลือกไว้บนสุดของลิสต์ (กดอีกทีเพื่อเลิก)",
    ["Show which remotes fire most often (calls, variants, calls per second)"] = "ดูว่า remote ไหนยิงบ่อยสุด (จำนวนครั้ง, แบบ args, ครั้ง/วินาที)",
    ["Record every call you make, click again to stop and turn them into a script with the real delays"] = "อัดทุก remote ที่ยิง กดอีกทีเพื่อหยุดแล้วสร้างสคริปต์พร้อมเวลารอจริง",
    ["Save all logged calls to a .txt file in your workspace (one folder per PlaceId)"] = "บันทึก log ทั้งหมดเป็นไฟล์ .txt ใน workspace (แยกโฟลเดอร์ตาม PlaceId)",
    ["Also log remotes the SERVER fires at you (OnClientEvent)"] = "จด remote ที่ SERVER ยิงมาหาเราด้วย (OnClientEvent)",
    ["Capture what the server returns from RemoteFunctions (shown under the script)"] = "จับค่าที่ server ตอบกลับจาก RemoteFunction (โชว์ใต้สคริปต์)",
    ["Select a remote first"] = "เลือก remote ก่อน", ["Pinned"] = "ปักหมุดแล้ว", ["Unpinned"] = "เลิกปักหมุดแล้ว",
    ["Recording..."] = "กำลังอัด...", ["Nothing recorded"] = "ยังไม่ได้อัดอะไรเลย", ["No logs yet"] = "ยังไม่มี log",
    ["Compare"] = "เทียบค่า",
    ["Show which args of the selected remote change between calls"] = "ดูว่าค่าไหนของ remote ที่เลือกเปลี่ยนในแต่ละครั้ง",
    ["Record is full (500 calls). Press Record to save."] = "อัดเต็มแล้ว (500 ครั้ง) กด Record เพื่อเซฟ",
    ["Recording pinned remotes only..."] = "กำลังอัดเฉพาะ remote ที่ปักหมุด...",
    ["Incoming remote: nothing to re-fire"] = "อันนี้ server ยิงมา ไม่มีอะไรให้ยิงซ้ำ",
    ["ON"] = "เปิด", ["OFF"] = "ปิด",
    ["Copied successfully!"] = "ก๊อปแล้ว", ["Copied!"] = "ก๊อปแล้ว", ["Executing..."] = "กำลังรัน...",
    ["Executed successfully!"] = "รันสำเร็จ", ["Execution error!"] = "รันแล้ว error",
    ["Source not found"] = "ไม่เจอ source", ["Source not found!"] = "ไม่เจอ source", ["Done!"] = "เสร็จแล้ว",
    ["Done! Function info generated by the SimpleSpy V3 Serializer."] = "เสร็จแล้ว ได้ข้อมูล function แล้ว",
    ["Error! Selected function was not found."] = "ไม่เจอ function ที่เลือก",
    ["Clearing..."] = "กำลังล้าง...", ["Logs cleared!"] = "ล้าง log แล้ว", ["Excluded!"] = "เรียบร้อย",
    ["Blacklist cleared!"] = "ล้างรายการซ่อนแล้ว", ["Blocklist cleared!"] = "ล้างรายการบล็อกแล้ว",
    ["Missing function (decompile)"] = "executor ไม่มี decompile",
    ["Copied invite to your clipboard"] = "ก๊อปลิงก์เชิญแล้ว",
}

-- Translate a UI string. Unknown strings are returned unchanged.
local function tr(text)
    if configs.lang ~= "TH" then return text end
    if TH[text] then return TH[text] end
    local state, rest = text:match("^%[(%u+)%] (.+)$") -- "[ENABLED] description"
    if state and TH[state] then
        return "[" .. TH[state] .. "] " .. (TH[rest] or rest)
    end
    local first, tail = text:match("^([^\n]+)(\n.*)$") -- "Title\nreturn value / error"
    if first and TH[first] then
        return TH[first] .. tail
    end
    return text
end

local function Round(obj, radius)
    Create("UICorner",{Parent = obj,CornerRadius = UDim.new(0, radius or 6)})
    return obj
end

local SimpleSpy3 = Create("ScreenGui",{ResetOnSpawn = false})
local Storage = Create("Folder",{})
local Background = Create("Frame",{Parent = SimpleSpy3,BackgroundTransparency = 1,Position = UDim2.new(0, 120, 0, 40),Size = UDim2.fromOffset(MIN_W, MIN_H)})
local LeftPanel = Create("Frame",{Parent = Background,BackgroundColor3 = Theme.Side,BorderSizePixel = 0,Position = UDim2.fromOffset(0, TOP_H),Size = UDim2.fromOffset(LEFT_W, MIN_H - TOP_H)})
local LogList = Create("ScrollingFrame",{Parent = LeftPanel,Active = true,BackgroundTransparency = 1,BorderSizePixel = 0,Position = UDim2.fromOffset(0, 6 + SEARCH_H),Size = UDim2.fromOffset(LEFT_W, MIN_H - TOP_H - 12 - SEARCH_H),CanvasSize = UDim2.new(0, 0, 0, 0),ScrollBarThickness = 4,ScrollBarImageColor3 = Theme.Accent})
local UIListLayout = Create("UIListLayout",{Parent = LogList,HorizontalAlignment = Enum.HorizontalAlignment.Center,SortOrder = Enum.SortOrder.LayoutOrder})
-- ช่องค้นหาชื่อ remote (กรองแถวในลิสต์สด) / search box: filters the rows by remote name as you type
Extra.box = Round(Create("TextBox",{Name = "Search",Parent = LeftPanel,BackgroundColor3 = Theme.Item,BorderSizePixel = 0,Position = UDim2.fromOffset(6, 4),Size = UDim2.fromOffset(LEFT_W - 12, 20),ClearTextOnFocus = false,Font = Enum.Font.Gotham,PlaceholderText = tr("Search remote..."),PlaceholderColor3 = Color3.fromRGB(140, 140, 150),Text = "",TextColor3 = Theme.Text,TextSize = 12,TextXAlignment = Enum.TextXAlignment.Left}))
Create("UIPadding",{Parent = Extra.box,PaddingLeft = UDim.new(0, 6),PaddingRight = UDim.new(0, 6)})
-- แท็บแยกหมู่: รวม / ออก (เรายิงไปหา server) / เข้า (เกมยิงมาหาเรา) / tabs: All / Out (we fire) / In (the game fires at us)
for i, key in ipairs({"all", "out", "in"}) do
    local tab = Round(Create("TextButton",{Name = "Tab_" .. key,Parent = LeftPanel,BackgroundColor3 = Theme.Item,BorderSizePixel = 0,Position = UDim2.fromOffset(6 + (i - 1) * 46, 28),Size = UDim2.fromOffset(43, 20),AutoButtonColor = false,Font = Enum.Font.GothamMedium,Text = "",TextColor3 = Theme.Text,TextSize = 11}), 5)
    tab.MouseButton1Click:Connect(function()
        Extra.view = key
        refreshTabs()
        applyLogFilter()
    end)
    Extra.tabs[key] = tab
end
local RightPanel = Create("Frame",{Parent = Background,BackgroundColor3 = Theme.Main,BorderSizePixel = 0,Position = UDim2.fromOffset(LEFT_W, TOP_H),Size = UDim2.fromOffset(MIN_W - LEFT_W, MIN_H - TOP_H)})
local CodeBox = Create("Frame",{Parent = RightPanel,BackgroundColor3 = Theme.Code,BorderSizePixel = 0,Size = UDim2.fromOffset(MIN_W - LEFT_W, MIN_H - TOP_H - FN_H)})
local ScrollingFrame = Create("ScrollingFrame",{Parent = RightPanel,Active = true,BackgroundTransparency = 1,BorderSizePixel = 0,Position = UDim2.fromOffset(0, MIN_H - TOP_H - FN_H + 6),Size = UDim2.fromOffset(MIN_W - LEFT_W, FN_H - 10),CanvasSize = UDim2.new(0, 0, 0, 0),ScrollBarThickness = 4,ScrollBarImageColor3 = Theme.Accent})
local UIGridLayout = Create("UIGridLayout",{Parent = ScrollingFrame,HorizontalAlignment = Enum.HorizontalAlignment.Center,SortOrder = Enum.SortOrder.LayoutOrder,CellPadding = UDim2.fromOffset(4, 4),CellSize = UDim2.fromOffset(104, 28)})
local TopBar = Create("Frame",{Parent = Background,BackgroundColor3 = Theme.Top,BorderSizePixel = 0,Size = UDim2.fromOffset(MIN_W, TOP_H)})
Create("Frame",{Parent = TopBar,BackgroundColor3 = Theme.Accent,BorderSizePixel = 0,Position = UDim2.new(0, 0, 1, -2),Size = UDim2.new(1, 0, 0, 2)})
local Simple = Create("TextButton",{Parent = TopBar,AutoButtonColor = false,BackgroundTransparency = 1,Position = UDim2.fromOffset(10, 0),Size = UDim2.fromOffset(80, TOP_H - 2),Font = Enum.Font.GothamBold,Text = "SimpleSpy",TextColor3 = Theme.Text,TextSize = 14,TextXAlignment = Enum.TextXAlignment.Left})
local CloseButton = Create("TextButton",{Parent = TopBar,BackgroundColor3 = Theme.Top,BorderSizePixel = 0,AutoButtonColor = false,Position = UDim2.new(1, -30, 0, 0),Size = UDim2.fromOffset(30, TOP_H - 2),Text = ""})
local ImageLabel = Create("ImageLabel",{Parent = CloseButton,BackgroundColor3 = Color3.new(1, 1, 1),BackgroundTransparency = 1,Position = UDim2.new(0.5, -5, 0.5, -5),Size = UDim2.fromOffset(10, 10),Image = "http://www.roblox.com/asset/?id=5597086202"})
local MaximizeButton = Create("TextButton",{Parent = TopBar,BackgroundColor3 = Theme.Top,BorderSizePixel = 0,AutoButtonColor = false,Position = UDim2.new(1, -60, 0, 0),Size = UDim2.fromOffset(30, TOP_H - 2),Text = ""})
local ImageLabel_2 = Create("ImageLabel",{Parent = MaximizeButton,BackgroundColor3 = Color3.new(1, 1, 1),BackgroundTransparency = 1,Position = UDim2.new(0.5, -5, 0.5, -5),Size = UDim2.fromOffset(10, 10),Image = "http://www.roblox.com/asset/?id=5597108117"})
local MinimizeButton = Create("TextButton",{Parent = TopBar,BackgroundColor3 = Theme.Top,BorderSizePixel = 0,AutoButtonColor = false,Position = UDim2.new(1, -90, 0, 0),Size = UDim2.fromOffset(30, TOP_H - 2),Text = ""})
local ImageLabel_3 = Create("ImageLabel",{Parent = MinimizeButton,BackgroundColor3 = Color3.new(1, 1, 1),BackgroundTransparency = 1,Position = UDim2.new(0.5, -5, 0.5, -5),Size = UDim2.fromOffset(10, 10),Image = "http://www.roblox.com/asset/?id=5597105827"})

local ToolTip = Create("Frame",{Parent = SimpleSpy3,BackgroundColor3 = Theme.Code,BorderSizePixel = 0,Size = UDim2.new(0, 200, 0, 50),ZIndex = 3,Visible = false})
Round(ToolTip)
Create("UIStroke",{Parent = ToolTip,Color = Theme.Accent,Thickness = 1})
local TextLabel = Create("TextLabel",{Parent = ToolTip,BackgroundColor3 = Color3.new(1, 1, 1),BackgroundTransparency = 1,Position = UDim2.new(0, 4, 0, 4),Size = UDim2.new(0, 196, 0, 46),ZIndex = 3,Font = Enum.Font.Gotham,Text = "This is some slightly longer text.",TextColor3 = Color3.new(1, 1, 1),TextSize = 14,TextWrapped = true,TextXAlignment = Enum.TextXAlignment.Left,TextYAlignment = Enum.TextYAlignment.Top})

-------------------------------------------------------------------------------

local selectedColor = Color3.new(0.321569, 0.333333, 1)
local deselectedColor = Color3.new(0.8, 0.8, 0.8)
--- So things are descending
local layoutOrderNum = 999999999
--- Whether or not the gui is closing
local mainClosing = false
--- Whether or not the gui is closed (defaults to false)
local closed = false
--- Whether or not the sidebar is closing
local sideClosing = false
--- Whether or not the sidebar is closed (defaults to true but opens automatically on remote selection)
local sideClosed = false
--- Whether or not the code box is maximized (defaults to false)
local maximized = false
--- The event logs to be read from
local logs = {}
--- The event currently selected.Log (defaults to nil)
local selected = nil
--- The blacklist (can be a string name or the Remote Instance)
local blacklist = {}
--- The block list (can be a string name or the Remote Instance)
local blocklist = {}
--- Whether or not to add getNil function
local getNil = false
--- Array of remotes (and original functions) connected to
local connectedRemotes = {}
--- True = hookfunction, false = namecall
local toggle = false
--- used to prevent recursives
local prevTables = {}
--- holds logs (for deletion)
local remoteLogs = {}
--- used for hookfunction
getgenv().SIMPLESPYCONFIG_MaxRemotes = 300
local indent = 4
local scheduled = {}
local schedulerconnect
local SimpleSpy = {}
local topstr = ""
local bottomstr = ""
local remotesFadeIn
local rightFadeIn
local codebox
local p
local getnilrequired = false

-- autoblock variables
local history = {}
local excluding = {}

-- if mouse inside gui
local mouseInGui = false

local connections = {}
local DecompiledScripts = {}
local generation = {}
local running_threads = {}
local originalnamecall

local remoteEvent = Instance.new("RemoteEvent",Storage)
local unreliableRemoteEvent = Instance.new("UnreliableRemoteEvent")
local remoteFunction = Instance.new("RemoteFunction",Storage)
local NamecallHandler = Instance.new("BindableEvent",Storage)
local IndexHandler = Instance.new("BindableEvent",Storage)
local GetDebugIdHandler = Instance.new("BindableFunction",Storage) --Thanks engo for the idea of using BindableFunctions

local originalEvent = remoteEvent.FireServer
local originalUnreliableEvent = unreliableRemoteEvent.FireServer
local originalFunction = remoteFunction.InvokeServer
local GetDebugIDInvoke = GetDebugIdHandler.Invoke

function GetDebugIdHandler.OnInvoke(obj: Instance) -- To avoid having to set thread identity and ect
    return OldDebugId(obj)
end

local function ThreadGetDebugId(obj: Instance): string 
    return GetDebugIDInvoke(GetDebugIdHandler,obj) -- indexing to avoid having to setnamecall later
end

local synv3 = false

if syn and identifyexecutor then
    local _, version = identifyexecutor()
    if (version and version:sub(1, 2) == 'v3') then
        synv3 = true
    end
end

xpcall(function()
    if isfile and readfile and isfolder and makefolder then
        local cachedconfigs = isfile("SimpleSpy//Settings.json") and jsond(readfile("SimpleSpy//Settings.json"))

        if cachedconfigs then
            for i,v in next, realconfigs do
                if cachedconfigs[i] == nil then
                    cachedconfigs[i] = v
                end
            end
            realconfigs = cachedconfigs
        end

        if not isfolder("SimpleSpy") then
            makefolder("SimpleSpy")
        end
        if not isfolder("SimpleSpy//Assets") then
            makefolder("SimpleSpy//Assets")
        end
        if not isfile("SimpleSpy//Settings.json") then
            writefile("SimpleSpy//Settings.json",jsone(realconfigs))
        end

        configsmetatable.__newindex = function(self,index,newindex)
            realconfigs[index] = newindex
            writefile("SimpleSpy//Settings.json",jsone(realconfigs))
        end
    else
        configsmetatable.__newindex = function(self,index,newindex)
            realconfigs[index] = newindex
        end
    end
end,function(err)
    ErrorPrompt(("An error has occured: (%s)"):format(err))
end)

local function logthread(thread: thread)
    table.insert(running_threads,thread)
end

--- Prevents remote spam from causing lag (clears logs after `getgenv().SIMPLESPYCONFIG_MaxRemotes` or 500 remotes)
function clean()
    local max = getgenv().SIMPLESPYCONFIG_MaxRemotes
    if typeof(max) ~= "number" or math.floor(max) ~= max then -- เดิม `not typeof(max) == "number"` ผิดลำดับ ทำให้ไม่เคย reset เป็น 500 / old form had wrong precedence and never reset to 500
        max = 500
    end
    if #remoteLogs > max then
        for i = 101, #remoteLogs do
            local v = remoteLogs[i]
            if typeof(v[1]) == "RBXScriptConnection" then
                v[1]:Disconnect()
            end
            if typeof(v[2]) == "Instance" then
                v[2]:Destroy()
            end
        end
        local newLogs = {}
        for i = 1, 100 do
            table.insert(newLogs, remoteLogs[i])
        end
        remoteLogs = newLogs
        return true -- มีแถวถูกลบ
    end
end

local function ThreadIsNotDead(thread: thread): boolean
    return status(thread) ~= "dead" -- เดิม `not status(thread) == "dead"` ผิดลำดับ ได้ false เสมอ / old form was always false
end

--- Scales the ToolTip to fit containing text
function scaleToolTip()
    local translated = tr(TextLabel.Text)
    if translated ~= TextLabel.Text then
        TextLabel.Text = translated -- fires this function again with the translated text
        return
    end
    local size = TextService:GetTextSize(TextLabel.Text, TextLabel.TextSize, TextLabel.Font, Vector2.new(196, math.huge))
    TextLabel.Size = UDim2.new(0, size.X, 0, size.Y)
    ToolTip.Size = UDim2.new(0, size.X + 8, 0, size.Y + 8)
end

--- Executed when the toggle button (the SimpleSpy logo) is hovered over
function onToggleButtonHover()
    if not toggle then
        TweenService:Create(Simple, TweenInfo.new(0.5), {TextColor3 = Theme.Danger}):Play()
    else
        TweenService:Create(Simple, TweenInfo.new(0.5), {TextColor3 = Theme.Accent}):Play()
    end
end

--- Executed when the toggle button is unhovered over
function onToggleButtonUnhover()
    TweenService:Create(Simple, TweenInfo.new(0.5), {TextColor3 = Theme.Text}):Play()
end

--- Executed when the X button is hovered over
function onXButtonHover()
    TweenService:Create(CloseButton, TweenInfo.new(0.2), {BackgroundColor3 = Theme.Danger}):Play()
end

--- Executed when the X button is unhovered over
function onXButtonUnhover()
    TweenService:Create(CloseButton, TweenInfo.new(0.2), {BackgroundColor3 = Theme.Top}):Play()
end

--- Toggles the remote spy method (when button clicked)
function onToggleButtonClick()
    if toggle then
        TweenService:Create(Simple, TweenInfo.new(0.5), {TextColor3 = Theme.Danger}):Play()
    else
        TweenService:Create(Simple, TweenInfo.new(0.5), {TextColor3 = Theme.Accent}):Play()
    end
    toggleSpyMethod()
end

--- Reconnects bringBackOnResize if the current viewport changes and also connects it initially
function connectResize()
    if not workspace.CurrentCamera then
        workspace:GetPropertyChangedSignal("CurrentCamera"):Wait()
    end
    local lastCam = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(bringBackOnResize)
    workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(function()
        lastCam:Disconnect()
        if typeof(lastCam) == 'Connection' then
            lastCam:Disconnect()
        end
        lastCam = workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(bringBackOnResize)
    end)
end

--- Brings gui back if it gets lost offscreen (connected to the camera viewport changing)
function bringBackOnResize()
    validateSize()
    if sideClosed then
        minimizeSize()
    else
        maximizeSize()
    end
    local currentX = Background.AbsolutePosition.X
    local currentY = Background.AbsolutePosition.Y
    local viewportSize = workspace.CurrentCamera.ViewportSize
    if (currentX < 0) or (currentX > (viewportSize.X - (sideClosed and LEFT_W or Background.AbsoluteSize.X))) then
        if currentX < 0 then
            currentX = 0
        else
            currentX = viewportSize.X - (sideClosed and LEFT_W or Background.AbsoluteSize.X)
        end
    end
    if (currentY < 0) or (currentY > (viewportSize.Y - (closed and TOP_H or Background.AbsoluteSize.Y) - GuiInset.Y)) then
        if currentY < 0 then
            currentY = 0
        else
            currentY = viewportSize.Y - (closed and TOP_H or Background.AbsoluteSize.Y) - GuiInset.Y
        end
    end
    TweenService.Create(TweenService, Background, TweenInfo.new(0.1), {Position = UDim2.new(0, currentX, 0, currentY)}):Play()
end

--- Left click or finger
local function isPress(input)
    return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
end

--- Screen position of the mouse or the finger (same space as GetMouseLocation)
local function pointerPos(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        return Vector2.new(input.Position.X, input.Position.Y) + GuiInset
    end
    return UserInputService:GetMouseLocation()
end

--- Drags gui (so long as mouse is held down)
--- @param input InputObject
function onBarInput(input)
    if isPress(input) then
        local lastPos = pointerPos(input)
        local mainPos = Background.AbsolutePosition
        local offset = mainPos - lastPos
        local currentPos = offset + lastPos
        if not connections["drag"] then
            connections["drag"] = RunService.RenderStepped:Connect(function()
                local newPos = pointerPos(input)
                if newPos ~= lastPos then
                    local currentX = (offset + newPos).X
                    local currentY = (offset + newPos).Y
                    local viewportSize = workspace.CurrentCamera.ViewportSize
                    if (currentX < 0 and currentX < currentPos.X) or (currentX > (viewportSize.X - (sideClosed and LEFT_W or TopBar.AbsoluteSize.X)) and currentX > currentPos.X) then
                        if currentX < 0 then
                            currentX = 0
                        else
                            currentX = viewportSize.X - (sideClosed and LEFT_W or TopBar.AbsoluteSize.X)
                        end
                    end
                    if (currentY < 0 and currentY < currentPos.Y) or (currentY > (viewportSize.Y - (closed and TOP_H or Background.AbsoluteSize.Y) - GuiInset.Y) and currentY > currentPos.Y) then
                        if currentY < 0 then
                            currentY = 0
                        else
                            currentY = viewportSize.Y - (closed and TOP_H or Background.AbsoluteSize.Y) - GuiInset.Y
                        end
                    end
                    currentPos = Vector2.new(currentX, currentY)
                    lastPos = newPos
                    TweenService.Create(TweenService, Background, TweenInfo.new(0.1), {Position = UDim2.new(0, currentPos.X, 0, currentPos.Y)}):Play()
                end
                    -- if input.UserInputState ~= Enum.UserInputState.Begin then
                    --     RunService.UnbindFromRenderStep(RunService, "drag")
                    -- end
            end)
        end
        table.insert(connections, UserInputService.InputEnded:Connect(function(inputE)
            if input == inputE then
                if connections["drag"] then
                    connections["drag"]:Disconnect()
                    connections["drag"] = nil
                end
            end
        end))
    end
end

--- Fades out the table of elements (and makes them invisible), returns a function to make them visible again
function fadeOut(elements)
    local data = {}
    for _, v in next, elements do
        if typeof(v) == "Instance" and v:IsA("GuiObject") and v.Visible then
            spawn(function()
                data[v] = {
                    BackgroundTransparency = v.BackgroundTransparency
                }
                TweenService:Create(v, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
                if v:IsA("TextBox") or v:IsA("TextButton") or v:IsA("TextLabel") then
                    data[v].TextTransparency = v.TextTransparency
                    TweenService:Create(v, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
                elseif v:IsA("ImageButton") or v:IsA("ImageLabel") then
                    data[v].ImageTransparency = v.ImageTransparency
                    TweenService:Create(v, TweenInfo.new(0.5), {ImageTransparency = 1}):Play()
                end
                delay(0.5,function()
                    v.Visible = false
                    for i, x in next, data[v] do
                        v[i] = x
                    end
                    data[v] = true
                end)
            end)
        end
    end
    return function()
        for i, _ in next, data do
            spawn(function()
                local properties = {
                    BackgroundTransparency = i.BackgroundTransparency
                }
                i.BackgroundTransparency = 1
                TweenService:Create(i, TweenInfo.new(0.5), {BackgroundTransparency = properties.BackgroundTransparency}):Play()
                if i:IsA("TextBox") or i:IsA("TextButton") or i:IsA("TextLabel") then
                    properties.TextTransparency = i.TextTransparency
                    i.TextTransparency = 1
                    TweenService:Create(i, TweenInfo.new(0.5), {TextTransparency = properties.TextTransparency}):Play()
                elseif i:IsA("ImageButton") or i:IsA("ImageLabel") then
                    properties.ImageTransparency = i.ImageTransparency
                    i.ImageTransparency = 1
                    TweenService:Create(i, TweenInfo.new(0.5), {ImageTransparency = properties.ImageTransparency}):Play()
                end
                i.Visible = true
            end)
        end
    end
end

--- Expands and minimizes the gui (closed is the toggle boolean)
function toggleMinimize(override)
    if mainClosing and not override or maximized then
        return
    end
    mainClosing = true
    closed = not closed
    if closed then
        if not sideClosed then
            toggleSideTray(true)
        end
        LeftPanel.Visible = true
        remotesFadeIn = fadeOut(LeftPanel:GetDescendants())
        TweenService:Create(LeftPanel, TweenInfo.new(0.5), {Size = UDim2.fromOffset(LEFT_W, 0)}):Play()
        wait(0.5)
    else
        TweenService:Create(LeftPanel, TweenInfo.new(0.5), {Size = UDim2.fromOffset(LEFT_W, Background.AbsoluteSize.Y - TOP_H)}):Play()
        wait(0.5)
        if remotesFadeIn then
            remotesFadeIn()
            remotesFadeIn = nil
        end
        bringBackOnResize()
    end
    mainClosing = false
end

--- Expands and minimizes the sidebar (sideClosed is the toggle boolean)
function toggleSideTray(override)
    if sideClosing and not override or maximized then
        return
    end
    sideClosing = true
    sideClosed = not sideClosed
    if sideClosed then
        rightFadeIn = fadeOut(RightPanel:GetDescendants())
        wait(0.5)
        minimizeSize(0.5)
        wait(0.5)
        RightPanel.Visible = false
    else
        if closed then
            toggleMinimize(true)
        end
        RightPanel.Visible = true
        maximizeSize(0.5)
        wait(0.5)
        if rightFadeIn then
            rightFadeIn()
        end
        bringBackOnResize()
    end
    sideClosing = false
end

--- Expands code box to fit screen for more convenient viewing
function toggleMaximize()
    if not sideClosed and not maximized then
        maximized = true
        local disable = Instance.new("TextButton")
        local prevSize = UDim2.new(0, CodeBox.AbsoluteSize.X, 0, CodeBox.AbsoluteSize.Y)
        local prevPos = UDim2.new(0,CodeBox.AbsolutePosition.X, 0, CodeBox.AbsolutePosition.Y)
        disable.Size = UDim2.new(1, 0, 1, 0)
        disable.BackgroundColor3 = Color3.new()
        disable.BorderSizePixel = 0
        disable.Text = 0
        disable.ZIndex = 3
        disable.BackgroundTransparency = 1
        disable.AutoButtonColor = false
        CodeBox.ZIndex = 4
        CodeBox.Position = prevPos
        CodeBox.Size = prevSize
        TweenService:Create(CodeBox, TweenInfo.new(0.5), {Size = UDim2.new(0.5, 0, 0.5, 0), Position = UDim2.new(0.25, 0, 0.25, 0)}):Play()
        TweenService:Create(disable, TweenInfo.new(0.5), {BackgroundTransparency = 0.5}):Play()
        disable.MouseButton1Click:Connect(function()
            if UserInputService:GetMouseLocation().Y + GuiInset.Y >= CodeBox.AbsolutePosition.Y and UserInputService:GetMouseLocation().Y + GuiInset.Y <= CodeBox.AbsolutePosition.Y + CodeBox.AbsoluteSize.Y and UserInputService:GetMouseLocation().X >= CodeBox.AbsolutePosition.X and UserInputService:GetMouseLocation().X <= CodeBox.AbsolutePosition.X + CodeBox.AbsoluteSize.X then
                return
            end
            TweenService:Create(CodeBox, TweenInfo.new(0.5), {Size = prevSize, Position = prevPos}):Play()
            TweenService:Create(disable, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
            wait(0.5)
            disable:Destroy()
            CodeBox.Size = UDim2.new(1, 0, 0.5, 0)
            CodeBox.Position = UDim2.new(0, 0, 0, 0)
            CodeBox.ZIndex = 0
            maximized = false
        end)
    end
end

--- Checks if cursor is within resize range
--- @param p Vector2
function isInResizeRange(p)
    local relativeP = p - Background.AbsolutePosition
    local range = UserInputService.TouchEnabled and 14 or 5 -- bigger grab area for fingers
    if relativeP.X >= TopBar.AbsoluteSize.X - range and relativeP.Y >= Background.AbsoluteSize.Y - range
        and relativeP.X <= TopBar.AbsoluteSize.X and relativeP.Y <= Background.AbsoluteSize.Y then
        return true, 'B'
    elseif relativeP.X >= TopBar.AbsoluteSize.X - range and relativeP.X <= Background.AbsoluteSize.X then
        return true, 'X'
    elseif relativeP.Y >= Background.AbsoluteSize.Y - range and relativeP.Y <= Background.AbsoluteSize.Y then
        return true, 'Y'
    end
    return false
end

--- Checks if cursor is within dragging range
--- @param p Vector2
function isInDragRange(p)
    local relativeP = p - Background.AbsolutePosition
    local topbarAS = TopBar.AbsoluteSize
    return relativeP.X <= topbarAS.X - CloseButton.AbsoluteSize.X * 4 and relativeP.X >= 0 and relativeP.Y <= topbarAS.Y and relativeP.Y >= 0 or false
end

--- Called when mouse enters SimpleSpy
local customCursor = Create("ImageLabel",{Parent = SimpleSpy3,Visible = false,Size = UDim2.fromOffset(200, 200),ZIndex = 1e9,BackgroundTransparency = 1,Image = "",Parent = SimpleSpy3})
function mouseEntered()
    local con = connections["SIMPLESPY_CURSOR"]
    if con then
        con:Disconnect()
        connections["SIMPLESPY_CURSOR"] = nil
    end
    connections["SIMPLESPY_CURSOR"] = RunService.RenderStepped:Connect(function()
        UserInputService.MouseIconEnabled = not mouseInGui
        customCursor.Visible = mouseInGui
        if mouseInGui and getgenv().SimpleSpyExecuted then
            local mouseLocation = UserInputService:GetMouseLocation() - GuiInset
            customCursor.Position = UDim2.fromOffset(mouseLocation.X - customCursor.AbsoluteSize.X / 2, mouseLocation.Y - customCursor.AbsoluteSize.Y / 2)
            local inRange, type = isInResizeRange(mouseLocation)
            if inRange and not closed then
                if not sideClosed then
                    customCursor.Image = type == 'B' and "rbxassetid://6065821980" or type == 'X' and "rbxassetid://6065821086" or type == 'Y' and "rbxassetid://6065821596"
                elseif type == 'Y' or type == 'B' then
                    customCursor.Image = "rbxassetid://6065821596"
                end
            elseif customCursor.Image ~= "rbxassetid://6065775281" then
                customCursor.Image = "rbxassetid://6065775281"
            end
        else
            connections["SIMPLESPY_CURSOR"]:Disconnect()
        end
    end)
end

--- Called when mouse moves
function mouseMoved()
    local mousePos = UserInputService:GetMouseLocation() - GuiInset
    if not closed
    and mousePos.X >= TopBar.AbsolutePosition.X and mousePos.X <= TopBar.AbsolutePosition.X + TopBar.AbsoluteSize.X
    and mousePos.Y >= Background.AbsolutePosition.Y and mousePos.Y <= Background.AbsolutePosition.Y + Background.AbsoluteSize.Y then
        if not mouseInGui then
            mouseInGui = true
            mouseEntered()
        end
    else
        mouseInGui = false
    end
end

--- Adjusts the ui elements to the 'Maximized' size
function maximizeSize(speed)
    if not speed then
        speed = 0.05
    end
    TweenService:Create(LeftPanel, TweenInfo.new(speed), { Size = UDim2.fromOffset(LeftPanel.AbsoluteSize.X, Background.AbsoluteSize.Y - TopBar.AbsoluteSize.Y) }):Play()
    TweenService:Create(RightPanel, TweenInfo.new(speed), { Size = UDim2.fromOffset(Background.AbsoluteSize.X - LeftPanel.AbsoluteSize.X, Background.AbsoluteSize.Y - TopBar.AbsoluteSize.Y) }):Play()
    TweenService:Create(TopBar, TweenInfo.new(speed), { Size = UDim2.fromOffset(Background.AbsoluteSize.X, TopBar.AbsoluteSize.Y) }):Play()
    TweenService:Create(ScrollingFrame, TweenInfo.new(speed), { Size = UDim2.fromOffset(Background.AbsoluteSize.X - LeftPanel.AbsoluteSize.X, FN_H - 10), Position = UDim2.fromOffset(0, Background.AbsoluteSize.Y - FN_H - TopBar.AbsoluteSize.Y + 6) }):Play()
    TweenService:Create(CodeBox, TweenInfo.new(speed), { Size = UDim2.fromOffset(Background.AbsoluteSize.X - LeftPanel.AbsoluteSize.X, Background.AbsoluteSize.Y - FN_H - TopBar.AbsoluteSize.Y) }):Play()
    TweenService:Create(LogList, TweenInfo.new(speed), { Size = UDim2.fromOffset(LogList.AbsoluteSize.X, Background.AbsoluteSize.Y - TopBar.AbsoluteSize.Y - 12 - SEARCH_H) }):Play()
end

--- Adjusts the ui elements to close the side
function minimizeSize(speed)
    if not speed then
        speed = 0.05
    end
    TweenService:Create(LeftPanel, TweenInfo.new(speed), { Size = UDim2.fromOffset(LeftPanel.AbsoluteSize.X, Background.AbsoluteSize.Y - TopBar.AbsoluteSize.Y) }):Play()
    TweenService:Create(RightPanel, TweenInfo.new(speed), { Size = UDim2.fromOffset(0, Background.AbsoluteSize.Y - TopBar.AbsoluteSize.Y) }):Play()
    TweenService:Create(TopBar, TweenInfo.new(speed), { Size = UDim2.fromOffset(LeftPanel.AbsoluteSize.X, TopBar.AbsoluteSize.Y) }):Play()
    TweenService:Create(ScrollingFrame, TweenInfo.new(speed), { Size = UDim2.fromOffset(0, FN_H - 10), Position = UDim2.fromOffset(0, Background.AbsoluteSize.Y - FN_H - TopBar.AbsoluteSize.Y + 6) }):Play()
    TweenService:Create(CodeBox, TweenInfo.new(speed), { Size = UDim2.fromOffset(0, Background.AbsoluteSize.Y - FN_H - TopBar.AbsoluteSize.Y) }):Play()
    TweenService:Create(LogList, TweenInfo.new(speed), { Size = UDim2.fromOffset(LogList.AbsoluteSize.X, Background.AbsoluteSize.Y - TopBar.AbsoluteSize.Y - 12 - SEARCH_H) }):Play()
end

--- Ensures size is within screensize limitations
function validateSize()
    local x, y = Background.AbsoluteSize.X, Background.AbsoluteSize.Y
    local screenSize = workspace.CurrentCamera.ViewportSize
    if x + Background.AbsolutePosition.X > screenSize.X then
        if screenSize.X - Background.AbsolutePosition.X >= MIN_W then
            x = screenSize.X - Background.AbsolutePosition.X
        else
            x = MIN_W
        end
    elseif y + Background.AbsolutePosition.Y > screenSize.Y then
        if screenSize.X - Background.AbsolutePosition.Y >= MIN_H then
            y = screenSize.Y - Background.AbsolutePosition.Y
        else
            y = MIN_H
        end
    end
    Background.Size = UDim2.fromOffset(x, y)
end

--- Called on user input while mouse in 'Background' frame
--- @param input InputObject
function backgroundUserInput(input)
    if not isPress(input) then return end
    local mousePos = pointerPos(input) - GuiInset
    local inResizeRange, type = isInResizeRange(mousePos)
    if inResizeRange then
        local lastPos = pointerPos(input)
        local offset = Background.AbsoluteSize - lastPos
        local currentPos = lastPos + offset
        if not connections["SIMPLESPY_RESIZE"] then
            connections["SIMPLESPY_RESIZE"] = RunService.RenderStepped:Connect(function()
                local newPos = pointerPos(input)
                if newPos ~= lastPos then
                    local currentX = (newPos + offset).X
                    local currentY = (newPos + offset).Y
                    if currentX < MIN_W then
                        currentX = MIN_W
                    end
                    if currentY < MIN_H then
                        currentY = MIN_H
                    end
                    currentPos = Vector2.new(currentX, currentY)
                    Background.Size = UDim2.fromOffset((not sideClosed and not closed and (type == "X" or type == "B")) and currentPos.X or Background.AbsoluteSize.X, (--[[(not sideClosed or currentPos.X <= LeftPanel.AbsolutePosition.X + LeftPanel.AbsoluteSize.X) and]] not closed and (type == "Y" or type == "B")) and currentPos.Y or Background.AbsoluteSize.Y)
                    validateSize()
                    if sideClosed then
                        minimizeSize()
                    else
                        maximizeSize()
                    end
                    lastPos = newPos
                end
            end)
        end
        table.insert(connections, UserInputService.InputEnded:Connect(function(inputE)
            if input == inputE then
                if connections["SIMPLESPY_RESIZE"] then
                    connections["SIMPLESPY_RESIZE"]:Disconnect()
                    connections["SIMPLESPY_RESIZE"] = nil
                end
            end
        end))
    elseif isInDragRange(mousePos) then
        onBarInput(input)
    end
end

--- Gets the player an instance is descended from
function getPlayerFromInstance(instance)
    for _, v in next, Players:GetPlayers() do
        if v.Character and (instance:IsDescendantOf(v.Character) or instance == v.Character) then
            return v
        end
    end
end

--- Runs on MouseButton1Click of an event frame
function eventSelect(frame)
    if selected and selected.Log  then
        if selected.Button then
            spawn(function()
                TweenService:Create(selected.Button, TweenInfo.new(0.5), {BackgroundColor3 = Theme.Item}):Play()
            end)
        end
        selected = nil
    end
    for _, v in next, logs do
        if frame == v.Log then
            selected = v
        end
    end
    if selected and selected.Log then
        spawn(function()
            TweenService:Create(frame.Button, TweenInfo.new(0.5), {BackgroundColor3 = Theme.Select}):Play()
        end)
        codebox:setRaw(selected.GenScript)
    end
    if sideClosed then
        toggleSideTray()
    end
end

--- Updates the canvas size to fit the current amount of function buttons
function updateFunctionCanvas()
    ScrollingFrame.CanvasSize = UDim2.fromOffset(UIGridLayout.AbsoluteContentSize.X, UIGridLayout.AbsoluteContentSize.Y)
end

--- Updates the canvas size to fit the amount of current remotes
function updateRemoteCanvas()
    LogList.CanvasSize = UDim2.fromOffset(UIListLayout.AbsoluteContentSize.X, UIListLayout.AbsoluteContentSize.Y)
end

--- Allows for toggling of the tooltip and easy setting of le description
--- @param enable boolean
--- @param text string
function makeToolTip(enable, text)
    if enable and text then
        if ToolTip.Visible then
            ToolTip.Visible = false
            local tooltip = connections["ToolTip"]
            if tooltip then
                tooltip:Disconnect()
            end
        end
        local first = true
        connections["ToolTip"] = RunService.RenderStepped:Connect(function()
            local MousePos = UserInputService:GetMouseLocation()
            local topLeft = MousePos + Vector2.new(20, -15)
            local bottomRight = topLeft + ToolTip.AbsoluteSize
            local ViewportSize = workspace.CurrentCamera.ViewportSize
            local ViewportSizeX = ViewportSize.X
            local ViewportSizeY = ViewportSize.Y

            if topLeft.X < 0 then
                topLeft = Vector2.new(0, topLeft.Y)
            elseif bottomRight.X > ViewportSizeX then
                topLeft = Vector2.new(ViewportSizeX - ToolTip.AbsoluteSize.X, topLeft.Y)
            end
            if topLeft.Y < 0 then
                topLeft = Vector2.new(topLeft.X, 0)
            elseif bottomRight.Y > ViewportSizeY - 35 then
                topLeft = Vector2.new(topLeft.X, ViewportSizeY - ToolTip.AbsoluteSize.Y - 35)
            end
            if topLeft.X <= MousePos.X and topLeft.Y <= MousePos.Y then
                topLeft = Vector2.new(MousePos.X - ToolTip.AbsoluteSize.X - 2, MousePos.Y - ToolTip.AbsoluteSize.Y - 2)
            end
            if first then
                ToolTip.Position = UDim2.fromOffset(topLeft.X, topLeft.Y)
                first = false
            else
                ToolTip:TweenPosition(UDim2.fromOffset(topLeft.X, topLeft.Y), "Out", "Linear", 0.1)
            end
        end)
        TextLabel.Text = text
        TextLabel.TextScaled = true
        ToolTip.Visible = true
        return
    else
        if ToolTip.Visible then
            ToolTip.Visible = false
            local tooltip = connections["ToolTip"]
            if tooltip then
                tooltip:Disconnect()
            end
        end
    end
end

local buttonLabels = {} -- {TextLabel, English name}

--- Creates new function button (below codebox)
--- @param name string
---@param description function
---@param onClick function
function newButton(name, description, onClick)
    local FunctionTemplate = Create("Frame",{Name = "FunctionTemplate",Parent = ScrollingFrame,BackgroundTransparency = 1})
    local Button = Round(Create("TextButton",{Name = "Button",Parent = FunctionTemplate,BackgroundColor3 = Theme.Item,BorderSizePixel = 0,Size = UDim2.fromScale(1, 1),AutoButtonColor = true,Text = ""}))
    local Text = Create("TextLabel",{Text = tr(name),Name = "Text",Parent = FunctionTemplate,BackgroundTransparency = 1,Position = UDim2.fromOffset(4, 0),Size = UDim2.new(1, -8, 1, 0),ZIndex = 2,Font = Enum.Font.GothamMedium,TextColor3 = Theme.Text,TextSize = 12,TextTruncate = Enum.TextTruncate.AtEnd})
    table.insert(buttonLabels, {Text, name}) -- kept so the language button can relabel it

    Button.MouseEnter:Connect(function()
        makeToolTip(true, tr(description()))
    end)
    Button.MouseLeave:Connect(function()
        makeToolTip(false)
    end)
    FunctionTemplate.AncestryChanged:Connect(function()
        makeToolTip(false)
    end)
    Button.MouseButton1Click:Connect(function(...)
        logthread(running())
        onClick(FunctionTemplate, ...)
    end)
    updateFunctionCanvas()
end

--- รวม remote ที่ยิงซ้ำ (remote + method + args เหมือนกัน) เป็นแถวเดียว โชว์จำนวนเป็น X1, X2, ...
--- Merge repeated calls (same remote + method + args) into one row with an X<count> badge
local repeatIndex = {} -- signature -> log

--- แถวนี้อยู่ในหมู่ที่เปิดอยู่ไหม / does this row belong to the open tab
function viewMatches(log)
    return Extra.view == "all" or ((Extra.view == "in") == (log.Incoming == true))
end

--- อัปเดตตัวหนังสือ + สีของแท็บ (มีตัวเลขจำนวนครั้ง) / refresh the tab labels (with counts) and highlight the open one
function refreshTabs()
    local c = Extra.cnt
    Extra.tabs.all.Text = tr("All")
    Extra.tabs.out.Text = tr("Out") .. " " .. c.out
    Extra.tabs["in"].Text = tr("In") .. " " .. c["in"]
    for key, tab in next, Extra.tabs do
        tab.BackgroundColor3 = (key == Extra.view) and Theme.Select or Theme.Item
    end
end

--- ซ่อน/โชว์แถวตามช่องค้นหา + แท็บ + แถวที่ถูก Exclude / show or hide rows by the search text, the open tab and the Excluded flag
function applyLogFilter()
    local q = Extra.query
    for _, log in next, logs do
        local show = (not log.Excluded) and viewMatches(log)
        if show and q ~= "" then
            show = tostring(log.Name or ""):lower():find(q, 1, true) ~= nil
        end
        if log.Log then log.Log.Visible = show end
    end
    updateRemoteCanvas()
end

--- ปักหมุด: แถวของ remote ที่ปักไว้ใช้ LayoutOrder ติดลบ เลยอยู่บนสุดเสมอ / pinned rows get a hugely negative LayoutOrder so they stay on top
function pinOffset(remote)
    return Extra.pins[remote] and -2000000000 or 0
end

--- มี Pin อยู่ = อัดเฉพาะตัวที่ Pin, ไม่มี Pin = อัดทุกตัว
--- เทียบด้วย debug id เพราะ cloneref ทำให้ remote ตัวเดียวกันอาจเทียบด้วย == ไม่เท่า
function Extra.wanted(remote)
    if not next(Extra.pins) then return true end
    local ok, id = pcall(OldDebugId, remote)
    for pinned in next, Extra.pins do
        if pinned == remote then return true end
        local okP, pid = pcall(OldDebugId, pinned)
        if ok and okP and pid == id then return true end
    end
    return false
end

--- สรุปว่า remote ตัวเดียวกัน ค่าตำแหน่งไหนเหมือนเดิม ตำแหน่งไหนเปลี่ยน
function Extra.compareText(target)
    local rows, maxArgs = {}, 0
    for _, log in next, logs do
        if log.DebugId == target.DebugId and log.Incoming == target.Incoming then
            rows[#rows + 1] = log
            maxArgs = math.max(maxArgs, log.ArgCount or #log.args)
        end
    end
    local out = {("-- %s | %d different calls | %d args"):format(tostring(target.BaseName), #rows, maxArgs)}
    for i = 1, maxArgs do
        local seen, values = {}, {}
        for _, log in ipairs(rows) do
            local ok, text = pcall(Extra.outputValue, log.args[i], {})
            text = ok and text or "<could not read>"
            if not seen[text] then
                seen[text] = true
                values[#values + 1] = text:sub(1, 80)
            end
        end
        if #values == 1 then
            out[#out + 1] = ("-- arg %d: same = %s"):format(i, values[1])
        else
            out[#out + 1] = ("-- arg %d: CHANGES (%d values)"):format(i, #values)
            for n = 1, math.min(#values, 8) do out[#out + 1] = "--     " .. values[n] end
            if #values > 8 then out[#out + 1] = "--     ..." end
        end
    end
    return table.concat(out, "\n")
end

--- ตั้งชื่อบนแถว: "* " = ปักหมุด, "<< " = server ยิงมา / row label: "* " pinned, "<< " received from the server
function relabelLog(log)
    if log.Label then
        log.Label.Text = (Extra.pins[log.Remote] and "* " or "") .. (log.Incoming and "<< " or "") .. tostring(log.BaseName)
    end
end

--- ข้อความค่าตอบกลับของ RemoteFunction (ต่อท้ายสคริปต์ที่ gen) / the return-value text appended under the generated script
function returnText(rv)
    if not rv or not rv.done then return nil end
    if (rv.n or 0) == 0 then return "\n\n-- >> the server returned nothing" end
    local budget = {nodes = 0, bytes = 0}
    local safe, snapshot = pcall(Extra.outputValue, rv.data, {}, budget)
    if not safe or budget.shared or budget.truncated then
        return "\n\n-- >> returned snapshot (code generation skipped):\n" .. (safe and snapshot or "<could not serialize return values>")
    end
    local ok, txt = pcall(function() return LazyFix.Convert(rv.data, true) end)
    return "\n\n-- >> the server returned this to InvokeServer:\nlocal returned = " .. (ok and tostring(txt) or "nil -- could not convert")
end

--- บันทึกไฟล์ลง workspace: SimpleSpy/<PlaceId>_<ชื่อเกม>/<prefix>_วันที่_เวลา.<ext> คืน path หรือ nil ถ้าเขียนไม่ได้ (แล้วก๊อปลงคลิปบอร์ดแทน)
--- Saves into the workspace: SimpleSpy/<PlaceId>/<prefix>_date_time.<ext>. Returns the path, or nil if it could not write (text is copied instead).
--- โฟลเดอร์ของ place = <base>/<PlaceId>_<ชื่อเกม> (ชื่อดึงจาก MarketplaceService ครั้งเดียวแล้วจำไว้ เอาแค่ a-z 0-9 - ที่เหลือเป็น _ ถ้าดึงไม่ได้ใช้ PlaceId อย่างเดียว)
--- place folder = <base>/<PlaceId>_<game name> (name fetched once and cached; only a-z 0-9 - kept, the rest becomes _; falls back to the bare PlaceId)
function placeFolder(base)
    local id = tostring(game.PlaceId)
    if Extra.placeName == nil then
        local name = false
        pcall(function()
            local info = game:GetService("MarketplaceService"):GetProductInfo(game.PlaceId)
            if info and type(info.Name) == "string" then name = info.Name end
        end)
        Extra.placeName = name
    end
    local n = Extra.placeName
    if type(n) == "string" then
        n = n:gsub("[^%w%-]+", "_")
        n = n:gsub("^_+", "")
        n = n:gsub("_+$", "")
        n = n:sub(1, 40)
        if n ~= "" then return base .. "/" .. id .. "_" .. n end
    end
    return base .. "/" .. id
end

--- sub = ชื่อโฟลเดอร์ย่อยใต้โฟลเดอร์ของ place (เช่น "in" / "out") → SimpleSpy/<place>/<sub>/<prefix>_<date>_<time>.<ext>
function saveTextFile(prefix, ext, text, sub)
    local dir = placeFolder("SimpleSpy")
    local leaf = sub and (dir .. "/" .. sub) or dir
    if type(writefile) == "function" then
        if type(makefolder) == "function" then
            for _, d in ipairs({"SimpleSpy", dir, leaf}) do
                local has = false
                if type(isfolder) == "function" then
                    local okF, ex = pcall(isfolder, d)
                    has = okF and ex == true
                end
                if not has then pcall(makefolder, d) end
            end
        end
        local path = leaf .. "/" .. prefix .. "_" .. os.date("%Y%m%d_%H%M%S") .. "." .. ext
        if pcall(writefile, path, text) then return path end
    end
    if setclipboard then pcall(setclipboard, text) end
    return nil
end

--- ล้างคิวเขียนลงดิสก์ วนจน pending หมด
--- force=true สำหรับ coroutine ของเราเอง (ปุ่ม/worker): ยอมนั่งรอ writer ตัวอื่นได้
--- force=nil ใช้จาก hook ของเกม: ห้าม yield เด็ดขาด ถ้ามี writer ค้างอยู่ให้คืน true = "รับไว้แล้ว"
--- (writer ที่ค้างอยู่จะวนล้างทั้งคิวรวมรายการใหม่ด้วย เพราะเช็ค #file.pending ทุกรอบ)
function Extra.flushOutput(session, direction, force)
    local file = session.files[direction]
    if file.writing then
        if not force then return true end
        while file.writing and not session.failed do task.wait() end
    end
    if session.failed then return false end
    if file.writing then return true end
    file.writing = true
    while #file.pending > 0 and not session.failed do
        local item = file.pending[1]
        local path, content = file.path, item.text
        local newPart = not session.useAppend or file.rotate or file.bytes + #content > session.segmentBytes
        if newPart then
            if not file.hasData and file.part == 0 then
                path = file.root
            else
                file.part += 1
                path = file.root:gsub("%.txt$", "") .. ("_part%06d.txt"):format(file.part)
            end
            content = file.header .. content
        end
        local ok, err
        if newPart then
            ok, err = pcall(writefile, path, content)
        else
            ok, err = pcall(appendfile, path, content)
        end
        if ok then
            file.path, file.hasData = path, true
            file.bytes = newPart and #content or file.bytes + #content
            file.rotate = false
            table.remove(file.pending, 1)
            item.ok = true
        else
            session.failed = true
            file.rotate = true
            if not newPart then session.useAppend = false end
            if Extra.output.session == session then
                Extra.output.active = false
                if Extra.output.button then Extra.output.button.BackgroundColor3 = Theme.Item end
                TextLabel.Text = tr("Output save failed") .. "\n" .. tr("Click Record Output to retry") .. "\n" .. path .. "\n" .. tostring(err)
            end
        end
    end
    file.writing = false
    return not session.failed
end

function Extra.writeOutput(text, direction, session, force)
    session = session or Extra.output.session
    if not session or session.closed or session.failed then return false end
    direction = direction or "out"
    local item = {text = text, ok = false}
    table.insert(session.files[direction].pending, item)
    -- คืน true เมื่อ "เขียนเสร็จแล้ว" หรือ "มี writer รับปากว่าจะเขียน" (item.ok ยัง false แต่อยู่ใน pending)
    local flushed = Extra.flushOutput(session, direction, force)
    return item.ok or flushed, item
end

-- ตัดแท็กสีของเกมออกจากข้อความ ให้ไฟล์ที่อัดไว้อ่านง่าย (เหลือแต่ตัวหนังสือ)
-- ตัดเฉพาะ <font ...>, <stroke ...> และ <Color=...> ส่วน <...> แบบอื่นไม่แตะ
function Extra.stripColorTags(text)
    text = text:gsub("</?font[^<>]*>", "")
    text = text:gsub("</?stroke[^<>]*>", "")
    text = text:gsub("<[Cc]olor=[^<>]*>", "")
    return text -- คืนแค่ข้อความ ไม่คืนจำนวนที่ gsub ตัดได้
end

function Extra.outputValue(value, seen, budget, depth)
    budget = budget or {nodes = 0, bytes = 0}
    depth = depth or 0
    if budget.nodes >= configs.outputMaxNodes or budget.bytes >= configs.outputMaxBytes or depth >= configs.outputMaxDepth then
        budget.truncated = true
        return '"<truncated>"'
    end
    budget.nodes += 1
    local kind, text = typeof(value)
    if kind == "table" then
        if seen[value] then
            budget.shared = true
            return seen[value] == 1 and '"<cycle>"' or '"<ref>"'
        end
        seen[value] = 1
        local parts = {}
        for key, item in next, value do
            if budget.nodes >= configs.outputMaxNodes or budget.bytes >= configs.outputMaxBytes then
                budget.truncated = true
                parts[#parts + 1] = '"<truncated>"'
                break
            end
            parts[#parts + 1] = "[" .. Extra.outputValue(key, seen, budget, depth + 1) .. "] = " .. Extra.outputValue(item, seen, budget, depth + 1)
            budget.bytes += 6
        end
        seen[value] = 2
        return "{" .. table.concat(parts, ", ") .. "}"
    elseif kind == "string" then
        value = Extra.stripColorTags(value)
        local limit = math.max(0, math.floor((configs.outputMaxBytes - budget.bytes) / 4) - 4)
        if #value > limit then value = value:sub(1, limit) .. "<truncated>" budget.truncated = true end
        text = string.format("%q", value)
    elseif kind == "nil" or kind == "number" or kind == "boolean" then
        text = tostring(value)
    elseif kind == "Instance" then
        local ok, path = pcall(value.GetFullName, value)
        text = "Instance(" .. string.format("%q", ok and path or value.Name) .. ")"
    elseif kind == "function" or kind == "thread" or kind == "userdata" then
        text = '"<' .. kind .. '>"'
    else
        local ok, converted = pcall(tostring, value)
        text = kind .. "(" .. string.format("%q", ok and converted or "?") .. ")"
    end
    budget.bytes += #text
    return text
end

function Extra.recordOutput(data)
    local output, session = Extra.output, Extra.output.session
    if not output.active then return end
    local direction = data.incoming and "in" or "out"
    local file = session.files[direction]
    session.count += 1
    output.count = session.count
    file.count += 1
    local call, budget = session.count, {nodes = 0, bytes = 0}
    local okPath, path = pcall(data.remote.GetFullName, data.remote)
    local okArgs, args = pcall(Extra.outputValue, data.args, {}, budget)
    -- เส้นคั่นก่อนทุก call: ไล่อ่านไฟล์ยาวๆ แล้วแยก block ออกจากกันได้
    local divider = ("-"):rep(math.clamp(tonumber(configs.outputSeparatorWidth) or 96, 0, 240))
    local text = ("%s\n-- #%d [%s] [%s] %s (%s) | %s\n-- Path: %s\n-- Argument count: %d\n-- Snapshot (diagnostic text):\n%s\n\n"):format(
        divider,
        call, os.date("%Y-%m-%d %H:%M:%S"), direction:upper(), tostring(data.remote.Name),
        data.remote.ClassName, tostring(data.method), okPath and path or tostring(data.remote.Name),
        data.argCount or #data.args, okArgs and args or "<could not serialize arguments>")
    -- เขียน snapshot ก่อน genScript เพื่อไม่เสีย args ถ้า serializer yield หรือย้ายโลก
    if not Extra.writeOutput(text, direction, session) then return end
    data.outputSession, data.outputCall, data.outputDirection = session, call, direction
    if not output.active or output.session ~= session then return end
    if not okArgs or budget.truncated then
        Extra.writeOutput(("-- Code for call #%d skipped: snapshot contains truncated data\n\n"):format(call), direction, session)
        return
    end
    -- genScript ต้อง yield ได้ (i2p เดินหา path ทีละ parent + scheduleWait ทุก 100 node)
    -- ถ้าเรียกใน thread ของเกมจะกลายเป็น yield กลาง FireServer → call นั้นหายทั้งคู่ จึงส่งเข้าคิวให้ worker
    -- args ที่ค้างในคิวเป็น reference เดิม ถ้าเกมแก้ table ระหว่างรอ โค้ดอาจต่างจาก snapshot (snapshot เชื่อถือได้กว่า)
    if budget.shared or #session.gen >= configs.outputMaxPending then
        Extra.writeOutput(("-- Code for call #%d skipped: arguments contain shared references or the generation queue is full\n\n"):format(call), direction, session)
        return
    end
    session.gen[#session.gen + 1] = data
end

--- worker สร้างโค้ด replay แยกจาก thread ของเกม (เริ่มด้วย task.spawn เพื่อให้ความ yield ต่อได้)
function Extra.outputWorker(session)
    while not session.genDone do
        if session.failed then
            -- เซฟพลาด: รอ retry ก่อน ห้ามกินคิวทิ้ง ไม่งั้นโค้ดที่เหลือจะหายตอนกดอัดอีกครั้ง
            task.wait()
        else
            local data = table.remove(session.gen, 1)
            if data then
                local ok, script = pcall(genScript, data.remote, data.args, data.argCount)
                local label = data.incoming and "-- IN: received from server; code below is for reference only\n" or ""
                local generated = ok and tostring(script) or ("-- Code generation failed: " .. string.format("%q", tostring(script):sub(1, configs.outputMaxBytes)))
                -- ขาเข้าเป็นโค้ดไว้อ่านเฉยๆ ตัดแท็กสีได้ ขาออกต้องคงเดิมเพราะเอาไปยิงซ้ำ
                if data.incoming then generated = Extra.stripColorTags(generated) end
                Extra.writeOutput(("-- Code for call #%d\n"):format(data.outputCall) .. label .. generated .. "\n\n",
                    data.outputDirection, session, true)
            else
                if session.genClosed then break end
                task.wait()
            end
        end
    end
    session.genDone = true
end

--- เปิด worker (เรียกตอนเริ่มอัด และตอน retry ถ้า thread ตายไปก่อน) / start the code generation worker
function Extra.startOutputWorker(session)
    session.genClosed, session.genDone = false, false
    if type(session.genThread) == "thread" and status(session.genThread) ~= "dead" then return end
    local thread = spawn(function() Extra.outputWorker(session) end)
    session.genThread = thread
    if type(thread) == "thread" then logthread(thread) end
end

function Extra.teleportOutput(state)
    local output, session = Extra.output, Extra.output.session
    if not output.active then return end
    local text = ("-- Teleport state: %s | %s | recording continues\n\n"):format(
        tostring(state), os.date("%Y-%m-%d %H:%M:%S"))
    Extra.writeOutput(text, "out", session)
    Extra.writeOutput(text, "in", session)
    if output.active and output.session == session then TextLabel.Text = tr("Teleport detected; recording continues") .. "\n" .. output.paths end
end

function Extra.stopOutput(message, quick)
    local output, session = Extra.output, Extra.output.session
    if not session or session.closed or output.stopping then return end
    output.stopping, output.active = true, false
    session.closing = true
    -- รอ worker gen ค้างอยู่ก่อนปิดไฟล์ (อย่างมาก ~3 วิ) ไม่งั้น footer จะไปคั่นกลางบล็อกโค้ด
    -- quick=true สำหรับ shutdown: ไม่เสียเวลารอโค้ด replay ที่ไม่ได้ใช้ตอนนี้
    session.genClosed = true
    if not quick then
        local deadline = os.clock() + 3
        while #session.gen > 0 and not session.failed and os.clock() < deadline do task.wait() end
    end
    if #session.gen > 0 and not session.failed then
        -- ที่ gen ไม่ทัน: เขียนบรรทัดบอกในไฟล์แทนหายไปเงียบๆ แล้วเคลียร์คิวให้ worker หยุดได้
        for _, data in ipairs(session.gen) do
            Extra.writeOutput(("-- Code for call #%d skipped: recording stopped before generation finished\n\n"):format(
                data.outputCall), data.outputDirection, session, true)
        end
        clear(session.gen)
    end
    local ok = not session.failed
    for _, direction in ipairs({"out", "in"}) do
        local file = session.files[direction]
        if not file.footer or not file.footer.ok then
            local saved, item = Extra.writeOutput(("-- Recording stopped | %d %s calls | %s\n"):format(
                file.count, direction:upper(), os.date("%Y-%m-%d %H:%M:%S")), direction, session, true)
            file.footer = item
            if not saved then ok = false end
        end
    end
    session.closed = ok
    output.stopping = false
    if output.button then output.button.BackgroundColor3 = Theme.Item end
    if ok then TextLabel.Text = tr(message) .. "\n" .. output.paths end
end

function Extra.retryOutput()
    local output, session = Extra.output, Extra.output.session
    if not session or not session.failed then return end
    output.starting = true
    for _, direction in ipairs({"out", "in"}) do
        local file = session.files[direction]
        while file.writing do task.wait() end
        file.rotate = true
    end
    session.failed = false
    for _, direction in ipairs({"out", "in"}) do Extra.flushOutput(session, direction, true) end
    output.starting = false
    if not session.failed and output.session == session then
        if session.closing then
            Extra.stopOutput("Output recovered")
        else
            output.active = not output.closed
            if not output.closed then Extra.startOutputWorker(session) end -- worker ตายตอนเซฟพลาด → เปิดใหม่ให้โค้ดที่ค้างได้ gen ต่อ
            if output.button then output.button.BackgroundColor3 = output.active and Theme.Accent or Theme.Item end
            TextLabel.Text = tr("Output recovered") .. "\n" .. output.paths
        end
    end
end

--- สถิติ: เรียงตามจำนวนครั้งที่ยิง / stats: ranked by number of calls
function statsText()
    local by, list = {}, {}
    local total, minT, maxT = 0, math.huge, 0
    for _, log in next, logs do
        local dir = log.Incoming and "in" or "out"
        by[log.Remote] = by[log.Remote] or {}
        local e = by[log.Remote][dir]
        if not e then
            e = {name = tostring(log.BaseName or log.Name), class = log.Remote.ClassName, dir = dir, calls = 0, rows = 0, first = log.First or 0, last = log.Last or 0}
            by[log.Remote][dir] = e
            list[#list + 1] = e
        end
        e.calls += log.Count
        e.rows += 1
        e.first = math.min(e.first, log.First or e.first)
        e.last = math.max(e.last, log.Last or e.last)
        total += log.Count
        minT = math.min(minT, log.First or minT)
        maxT = math.max(maxT, log.Last or maxT)
    end
    table.sort(list, function(a, b) return a.calls > b.calls end)
    local out = {("-- SimpleSpy stats | %d remotes | %d calls | window %.0fs"):format(#list, total, (minT == math.huge) and 0 or (maxT - minT)),
                 "-- dir: ^ = we fired it, v = the server fired it at us | variants = different args"}
    -- บอกดื้อๆ ว่ามี call ตกหล่นจากคิว log แดจริง (คนมักอ่านว่า spy จับไม่หมด) / surface dropped calls instead of failing silently
    if (Extra.dropped or 0) > 0 then
        out[#out + 1] = ("-- %d calls were dropped by the log queue (raise SIMPLESPYCONFIG_MaxRemotes or fire slower)"):format(Extra.dropped)
    end
    out[#out + 1] = ""
    for i = 1, math.min(#list, 30) do
        local e = list[i]
        local span = e.last - e.first
        local rate = (span >= 1) and ("%.1f/s"):format(e.calls / span) or "-"
        out[#out + 1] = ("%2d. %s %-26s %5d calls  %3d variants  %s"):format(i, e.dir == "in" and "v" or "^", e.name:sub(1, 26), e.calls, e.rows, rate)
    end
    if #list == 0 then out[#out + 1] = "(no logs yet)" end
    return table.concat(out, "\n")
end

--- log ทั้งหมดเป็นข้อความ (สูงสุด 300 แถว) / the whole log as text (up to 300 rows)
function logsToText()
    local out = {("-- SimpleSpy log | PlaceId %s | saved %s | %d rows"):format(tostring(game.PlaceId), os.date("%Y-%m-%d %H:%M:%S"), #logs), ""}
    for i = math.max(1, #logs - 299), #logs do -- เอา 300 แถวใหม่สุด
        local log = logs[i]
        out[#out + 1] = ("-- #%d [%s] %s%s  x%d  (%s)"):format(i, log.Time or "?", log.Incoming and "<< " or "", tostring(log.BaseName), log.Count, log.Remote.ClassName)
        local ok, g = pcall(genScript, log.Remote, log.args, log.ArgCount)
        out[#out + 1] = ok and tostring(g) or "-- could not convert this call"
        local rt = returnText(log.returnvalue)
        if rt then out[#out + 1] = rt end
        out[#out + 1] = ""
    end
    if #logs > 300 then out[#out + 1] = ("-- ... %d more rows not written"):format(#logs - 300) end
    return table.concat(out, "\n")
end

--- สร้างสคริปต์จากที่อัดไว้: เรียงตามลำดับ + task.wait ตามเวลาจริง (ห่างกัน 0.05-30 วิ) / builds a script from the recording with the real delays
function buildRecording()
    local rec = Extra.rec
    local out = {("-- SimpleSpy recording | PlaceId %s | %d calls | %s"):format(tostring(game.PlaceId), #rec, os.date("%Y-%m-%d %H:%M:%S")), ""}
    local codes, waits = {}, {}
    for i, r in ipairs(rec) do
        local ok, g = pcall(genScript, r.remote, r.args, r.argCount)
        codes[i] = ok and tostring(g) or ("-- could not convert call #" .. i)
        waits[i] = i > 1 and math.clamp(r.t - rec[i - 1].t, 0, 30) or 0
    end
    local i = 1
    while i <= #rec do
        -- นับว่ามี call ถัดไปที่โค้ดเหมือนกันและเว้นจังหวะใกล้กัน (ต่างไม่เกิน 0.1 วิ) กี่ครั้ง
        local j = i
        while j < #rec and codes[j + 1] == codes[i] and math.abs(waits[j + 1] - waits[i + 1]) <= 0.1 do
            j = j + 1
        end
        if waits[i] >= 0.05 then out[#out + 1] = ("task.wait(%.2f)"):format(waits[i]) end
        if j == i then
            out[#out + 1] = "do\n" .. codes[i] .. "\nend"
        else
            local total = 0
            for k = i + 1, j do total = total + waits[k] end
            local gap = total / (j - i)
            local pause = gap >= 0.05 and ("if n > 1 then task.wait(%.2f) end\n"):format(gap) or ""
            out[#out + 1] = ("for n = 1, %d do\n"):format(j - i + 1) .. pause .. codes[i] .. "\nend"
        end
        i = j + 1
    end
    return table.concat(out, "\n")
end

--- ซ่อนแถวที่เข้าเงื่อนไขทันที (ใช้ตอนกด Exclude) / hide matching rows right away (used by Exclude)
function hideLogsWhere(pred)
    for _, log in next, logs do
        if not log.Excluded and pred(log) then log.Excluded = true end
    end
    if selected and selected.Excluded then
        selected = nil
        if codebox then codebox:setRaw("") end
    end
    applyLogFilter()
end

--- ทำ signature ของ args แบบเบาๆ (จำกัดความลึกกันค้าง) / cheap args signature (depth-limited so it cannot hang)
local function argSig(v, depth)
    depth = depth or 0
    local t = typeof(v)
    if t == "table" then
        if depth >= 3 then return "{...}" end
        local parts, n = {}, 0
        for k, x in next, v do
            n += 1
            if n > 50 then parts[#parts + 1] = "..." break end
            parts[#parts + 1] = argSig(k, depth + 1) .. "=" .. argSig(x, depth + 1)
        end
        table.sort(parts) -- next ไม่รับประกันลำดับ ต้องเรียงก่อนเทียบ / pairs order is not stable
        return "{" .. table.concat(parts, ",") .. "}"
    elseif t == "Instance" then
        return "I:" .. OldDebugId(v)
    end
    return t .. ":" .. rawtostring(v)
end

local function callSignature(data)
    local ok, sig = pcall(function()
        local parts = {}
        for i, v in next, data.args do parts[#parts + 1] = argSig(v) end
        return tostring(data.id) .. "|" .. tostring(data.method) .. "|" .. table.concat(parts, ",")
    end)
    return ok and sig or nil
end

--- Adds new Remote to logs
--- @param name string The name of the remote being logged
--- @param type string The type of the remote being logged (either 'function' or 'event')
--- @param args any
--- @param remote any
--- @param function_info string
--- @param blocked any
function newRemote(type, data)
    -- อัดสคริปต์: เก็บทุกครั้งที่ยิง (แยกจากการรวมแถว X1/X2 จะได้ลำดับกับเวลาครบ) / the recorder keeps every call, independent of the X1/X2 row merging
    -- ไม่เก็บ call ที่โดน Block ไว้ และถ้ามี remote ที่ Pin อยู่ จะเก็บเฉพาะตัวที่ Pin
    if Extra.recording and not data.incoming and not (data.blocked or data.blockcheck) and #Extra.rec < 500 and Extra.wanted(data.remote) then
        Extra.rec[#Extra.rec + 1] = {t = data.time or os.clock(), remote = data.remote, args = data.args, argCount = data.argCount}
        if #Extra.rec == 500 and TextLabel then TextLabel.Text = tr("Record is full (500 calls). Press Record to save.") end
    end
    if Extra.paused then return end -- กด Pause อยู่: ไม่จดอันใหม่ / paused: do not log new calls
    -- Quiet: remote ที่ยิงเกินกำหนดต่อวินาทีจะถูกซ่อนทั้งแถวเดิมและอันใหม่ (กด Quiet วนจนปิดเพื่อเอากลับ)
    -- Quiet: a remote firing more than the limit per second gets hidden (old rows and new calls); cycle Quiet to off to restore
    local q = Extra.quiet
    if q.limit > 0 then
        local qr = data.remote
        if q.set[qr] then return end
        local now = os.clock()
        local w = q.rate[qr]
        if not w or now - w.t0 >= 1 then w = {t0 = now, n = 0} q.rate[qr] = w end
        w.n += 1
        if w.n > q.limit then
            q.set[qr] = true
            for _, l in next, logs do
                if l.Remote == qr and not l.Excluded then l.Excluded = true l.Quiet = true end
            end
            if selected and selected.Excluded then selected = nil if codebox then codebox:setRaw("") end end
            applyLogFilter()
            if TextLabel then TextLabel.Text = "Quiet: hid " .. tostring(qr.Name) end
            return
        end
    end
    if layoutOrderNum < 1 then layoutOrderNum = 999999999 end
    local remote = data.remote
    local callingscript = data.callingscript

    -- เคยเจอการยิงแบบนี้แล้ว: บวกจำนวน + ดันแถวขึ้นบนสุด ไม่สร้างแถวใหม่
    -- seen this exact call before: bump the count and move the row to the top instead of adding a new one
    local sig = callSignature(data)
    local prev = sig and repeatIndex[sig]
    if prev and prev.Log and prev.Log.Parent then
        prev.Count += 1
        local grp = prev.Incoming and "in" or "out"
        Extra.cnt[grp] += 1
        refreshTabs()
        prev.Badge.Text = "X" .. prev.Count
        prev.Last = data.time or os.clock()
        prev.Log.LayoutOrder = layoutOrderNum + pinOffset(prev.Remote)
        layoutOrderNum -= 1
        return
    end

    local RemoteTemplate = Create("Frame",{LayoutOrder = layoutOrderNum + pinOffset(remote),Name = "RemoteTemplate",Parent = LogList,BackgroundTransparency = 1,Size = UDim2.fromOffset(LEFT_W - 12, 30)})
    local Button = Round(Create("TextButton",{Name = "Button",Parent = RemoteTemplate,BackgroundColor3 = Theme.Item,BorderSizePixel = 0,Size = UDim2.new(1, 0, 0, 26),AutoButtonColor = false,Text = ""}))
    local ColorBar = Round(Create("Frame",{Name = "ColorBar",Parent = RemoteTemplate,BackgroundColor3 = (data.incoming and Theme.Accent) or (type == "event" and Theme.Event) or Theme.Func,BorderSizePixel = 0,Position = UDim2.fromOffset(5, 6),Size = UDim2.fromOffset(4, 14),ZIndex = 2}), 2)
    local Text = Create("TextLabel",{TextTruncate = Enum.TextTruncate.AtEnd,Name = "Text",Parent = RemoteTemplate,BackgroundTransparency = 1,Position = UDim2.fromOffset(15, 0),Size = UDim2.new(1, -52, 0, 26),ZIndex = 2,Font = Enum.Font.Gotham,Text = remote.Name,TextColor3 = Theme.Text,TextSize = 12,TextXAlignment = Enum.TextXAlignment.Left})
    -- ป้ายจำนวนครั้งที่ยิง (X1, X2, ...) ชิดขวาของแถว / call-count badge on the right of the row
    local Badge = Create("TextLabel",{Name = "Badge",Parent = RemoteTemplate,BackgroundTransparency = 1,AnchorPoint = Vector2.new(1, 0),Position = UDim2.new(1, -4, 0, 0),Size = UDim2.fromOffset(34, 26),ZIndex = 2,Font = Enum.Font.GothamBold,Text = "X1",TextColor3 = Theme.Accent,TextSize = 11,TextXAlignment = Enum.TextXAlignment.Right})

    local log = {
        Name = remote.name,
        Function = data.infofunc or "--Function Info is disabled",
        Remote = remote,
        DebugId = data.id,
        metamethod = data.metamethod,
        args = data.args,
        ArgCount = data.argCount,
        Log = RemoteTemplate,
        Button = Button,
        Badge = Badge,
        Label = Text,
        BaseName = remote.Name,
        Incoming = data.incoming,
        Time = os.date("%H:%M:%S"),
        First = data.time or os.clock(),
        Last = data.time or os.clock(),
        Count = 1,
        Blocked = data.blocked or data.blockcheck, -- hook ส่งมาชื่อ blockcheck / the hook passes it as blockcheck
        Source = callingscript,
        returnvalue = data.returnvalue,
        GenScript = "-- Generating, please wait...\n-- (If this message persists, the remote args are likely extremely long)"
    }

    logs[#logs + 1] = log
    relabelLog(log)
    Extra.cnt[log.Incoming and "in" or "out"] += 1
    refreshTabs()
    if (Extra.query ~= "" and not tostring(log.Name or ""):lower():find(Extra.query, 1, true)) or not viewMatches(log) then
        RemoteTemplate.Visible = false -- ไม่ตรงกับคำค้นหรืออยู่คนละแท็บ / does not match the search or belongs to another tab
    end
    if sig then repeatIndex[sig] = log end
    local connect = Button.MouseButton1Click:Connect(function()
        logthread(running())
        eventSelect(RemoteTemplate)
        local ok, script = pcall(genScript, log.Remote, log.args, log.ArgCount)
        log.GenScript = ok and script or ("-- Code generation failed: " .. string.format("%q", tostring(script)))
        if log.Incoming then
            log.GenScript = "-- << RECEIVED from the server (OnClientEvent), we did not fire this.\n-- The last line below would send it BACK to the server. Delete it if you only want to read the data.\n\n" .. log.GenScript
        end
        local rt = returnText(log.returnvalue)
        if rt then log.GenScript = log.GenScript .. rt end
        -- บอกว่า script ไหนยิง (ไม่ต้องกด Get Script) / say which script fired it (no need to press Get Script)
        if log.Source and not log.Incoming then
            local okP, spath = pcall(function() return log.Source:GetFullName() .. "  (" .. log.Source.ClassName .. ")" end)
            if okP then log.GenScript = "-- Fired by script: " .. spath .. "\n-- (press Decompile to read it)\n" .. log.GenScript end
        end
        if log.Blocked then
            log.GenScript = "-- THIS REMOTE WAS PREVENTED FROM FIRING TO THE SERVER BY SIMPLESPY\n\n" .. log.GenScript
        end
        if selected == log and RemoteTemplate then
            eventSelect(RemoteTemplate)
        end
    end)
    layoutOrderNum -= 1
    table.insert(remoteLogs, 1, {connect, RemoteTemplate})
    if clean() then
        -- ลบข้อมูลของแถวที่ถูกทำลายแล้ว ไม่งั้นกินแรมเรื่อยๆ
        for i = #logs, 1, -1 do
            if not logs[i].Log.Parent then
                if selected == logs[i] then selected = nil end
                table.remove(logs, i)
            end
        end
        for key, l in next, repeatIndex do
            if not l.Log.Parent then repeatIndex[key] = nil end
        end
    end
    updateRemoteCanvas()
end

--- Generates a script from the provided arguments (first has to be remote path)
function genScript(remote, args, argCount)
    local budget = {nodes = 0, bytes = 0}
    Extra.outputValue(args, {}, budget)
    if budget.shared or budget.truncated then error("Code generation skipped: arguments exceed the snapshot limits or contain shared references", 0) end
    prevTables = {}
    local gen = ""
    argCount = argCount or #args
    if argCount > 0 then
        gen = "local args = " .. LazyFix.Convert(args, true) .. "\n"
        if not remote:IsDescendantOf(game) and not getnilrequired then
            gen = "function getNil(name,class) for _,v in next, getnilinstances()do if v.ClassName==class and v.Name==name then return v;end end end\n\n" .. gen
        end
        if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
            gen ..= LazyFix.ConvertKnown("Instance", remote) .. (":FireServer(table.unpack(args, 1, %d))"):format(argCount)
        elseif remote:IsA("RemoteFunction") then
            gen = gen .. LazyFix.ConvertKnown("Instance", remote) .. (":InvokeServer(table.unpack(args, 1, %d))"):format(argCount)
        end
    else
        if remote:IsA("RemoteEvent") or remote:IsA("UnreliableRemoteEvent") then
            gen ..= LazyFix.ConvertKnown("Instance", remote) .. ":FireServer()"
        elseif remote:IsA("RemoteFunction") then
            gen ..= LazyFix.ConvertKnown("Instance", remote) .. ":InvokeServer()"
        end
    end
    prevTables = {}
    return gen
end

--- value-to-string: value, string (out), level (indentation), parent table, var name, is from tovar
local CustomGeneration = {
    Vector3 = (function()
        local temp = {}
        for i,v in Vector3 do
            if type(v) == "vector" then
                temp[v] = `Vector3.{i}`
            end
        end
        return temp
    end)(),
    Vector2 = (function()
        local temp = {}
        for i,v in Vector2 do
            if type(v) == "userdata" then
                temp[v] = `Vector2.{i}`
            end
        end
        return temp
    end)(),
    CFrame = {
        [CFrame.identity] = "CFrame.identity"
    }
}

local number_table = {
    ["inf"] = "math.huge",
    ["-inf"] = "-math.huge",
    ["nan"] = "0/0"
}

local ufunctions
ufunctions = {
    TweenInfo = function(u)
        return `TweenInfo.new({u.Time}, {u.EasingStyle}, {u.EasingDirection}, {u.RepeatCount}, {u.Reverses}, {u.DelayTime})`
    end,
    Ray = function(u)
        local Vector3tostring = ufunctions["Vector3"]

        return `Ray.new({Vector3tostring(u.Origin)}, {Vector3tostring(u.Direction)})`
    end,
    BrickColor = function(u)
        return `BrickColor.new({u.Number})`
    end,
    NumberRange = function(u)
        return `NumberRange.new({u.Min}, {u.Max})`
    end,
    Region3 = function(u)
        local center = u.CFrame.Position
        local centersize = u.Size/2
        local Vector3tostring = ufunctions["Vector3"]

        return `Region3.new({Vector3tostring(center-centersize)}, {Vector3tostring(center+centersize)})`
    end,
    Faces = function(u)
        local faces = {}
        if u.Top then
            table.insert(faces, "Top")
        end
        if u.Bottom then
            table.insert(faces, "Enum.NormalId.Bottom")
        end
        if u.Left then
            table.insert(faces, "Enum.NormalId.Left")
        end
        if u.Right then
            table.insert(faces, "Enum.NormalId.Right")
        end
        if u.Back then
            table.insert(faces, "Enum.NormalId.Back")
        end
        if u.Front then
            table.insert(faces, "Enum.NormalId.Front")
        end
        return `Faces.new({table.concat(faces, ", ")})`
    end,
    EnumItem = function(u)
        return tostring(u)
    end,
    Enums = function(u)
        return "Enum"
    end,
    Enum = function(u)
        return `Enum.{u}`
    end,
    Vector3 = function(u)
        return CustomGeneration.Vector3[u] or `Vector3.new({u})`
    end,
    Vector2 = function(u)
        return CustomGeneration.Vector2[u] or `Vector2.new({u})`
    end,
    CFrame = function(u)
        return CustomGeneration.CFrame[u] or `CFrame.new({table.concat({u:GetComponents()},", ")})`
    end,
    PathWaypoint = function(u)
        return `PathWaypoint.new({ufunctions["Vector3"](u.Position)}, {u.Action}, "{u.Label}")`
    end,
    UDim = function(u)
        return `UDim.new({u})`
    end,
    UDim2 = function(u)
        return `UDim2.new({u})`
    end,
    Rect = function(u)
        local Vector2tostring = ufunctions["Vector2"]
        return `Rect.new({Vector2tostring(u.Min)}, {Vector2tostring(u.Max)})`
    end,
    Color3 = function(u)
        return `Color3.new({u.R}, {u.G}, {u.B})`
    end,
    RBXScriptSignal = function(u) -- The server doesnt recive this
        return "RBXScriptSignal --[[RBXScriptSignal's are not supported]]"
    end,
    RBXScriptConnection = function(u) -- The server doesnt recive this
        return "RBXScriptConnection --[[RBXScriptConnection's are not supported]]"
    end,
}

local typeofv2sfunctions = {
    number = function(v)
        local number = tostring(v)
        return number_table[number] or number
    end,
    boolean = function(v)
        return tostring(v)
    end,
    string = function(v,l)
        return formatstr(v, l)
    end,
    ["function"] = function(v) -- The server doesnt recive this
        return f2s(v)
    end,
    table = function(v, l, p, n, vtv, i, pt, path, tables, tI)
        return t2s(v, l, p, n, vtv, i, pt, path, tables, tI)
    end,
    Instance = function(v)
        local DebugId = OldDebugId(v)
        return i2p(v,generation[DebugId])
    end,
    userdata = function(v) -- The server doesnt recive this
        if configs.advancedinfo then
            if getrawmetatable(v) then
                return "newproxy(true)"
            end
            return "newproxy(false)"
        end
        return "newproxy(true)"
    end
}

local typev2sfunctions = {
    userdata = function(v,vtypeof)
        if ufunctions[vtypeof] then
            return ufunctions[vtypeof](v)
        end
        return `{vtypeof}({rawtostring(v)}) --[[Generation Failure]]`
    end,
    vector = ufunctions["Vector3"]
}


function v2s(v, l, p, n, vtv, i, pt, path, tables, tI)
    local vtypeof = typeof(v)
    local vtypeoffunc = typeofv2sfunctions[vtypeof]
    local vtypefunc = typev2sfunctions[type(v)]
    local vtype = type(v)
    if not tI then
        tI = {0}
    else
        tI[1] += 1
    end

    if vtypeoffunc then
        return vtypeoffunc(v, l, p, n, vtv, i, pt, path, tables, tI)
    elseif vtypefunc then
        return vtypefunc(v,vtypeof)
    end
    return `{vtypeof}({rawtostring(v)}) --[[Generation Failure]]`
end

--- value-to-variable
--- @param t any
function v2v(t)
    topstr = ""
    bottomstr = ""
    getnilrequired = false
    local ret = ""
    local count = 1
    for i, v in next, t do
        if type(i) == "string" and i:match("^[%a_]+[%w_]*$") then
            ret = ret .. "local " .. i .. " = " .. v2s(v, nil, nil, i, true) .. "\n"
        elseif rawtostring(i):match("^[%a_]+[%w_]*$") then
            ret = ret .. "local " .. lower(rawtostring(i)) .. "_" .. rawtostring(count) .. " = " .. v2s(v, nil, nil, lower(rawtostring(i)) .. "_" .. rawtostring(count), true) .. "\n"
        else
            ret = ret .. "local " .. type(v) .. "_" .. rawtostring(count) .. " = " .. v2s(v, nil, nil, type(v) .. "_" .. rawtostring(count), true) .. "\n"
        end
        count = count + 1
    end
    if getnilrequired then
        topstr = "function getNil(name,class) for _,v in next, getnilinstances() do if v.ClassName==class and v.Name==name then return v;end end end\n" .. topstr
    end
    if #topstr > 0 then
        ret = topstr .. "\n" .. ret
    end
    if #bottomstr > 0 then
        ret = ret .. bottomstr
    end
    return ret
end

function tabletostring(tbl: any,format: boolean)
    
end

--- table-to-string
--- @param t table
--- @param l number
--- @param p table
--- @param n string
--- @param vtv boolean
--- @param i any
--- @param pt table
--- @param path string
--- @param tables table
--- @param tI table
function t2s(t, l, p, n, vtv, i, pt, path, tables, tI)
    local globalIndex = table.find(getgenv(), t) -- checks if table is a global
    if type(globalIndex) == "string" then
        return globalIndex
    end
    if not tI then
        tI = {0}
    end
    if not path then -- sets path to empty string (so it doesn't have to manually provided every time)
        path = ""
    end
    if not l then -- sets the level to 0 (for indentation) and tables for logging tables it already serialized
        l = 0
        tables = {}
    end
    if not p then -- p is the previous table but doesn't really matter if it's the first
        p = t
    end
    for _, v in next, tables do -- checks if the current table has been serialized before
        if n and rawequal(v, t) then
            bottomstr = bottomstr .. "\n" .. rawtostring(n) .. rawtostring(path) .. " = " .. rawtostring(n) .. rawtostring(({v2p(v, p)})[2])
            return "{} --[[DUPLICATE]]"
        end
    end
    table.insert(tables, t) -- logs table to past tables
    local s =  "{" -- start of serialization
    local size = 0
    l += indent -- set indentation level
    for k, v in next, t do -- iterates over table
        size = size + 1 -- changes size for max limit
        if size > (getgenv().SimpleSpyMaxTableSize or 1000) then
            s = s .. "\n" .. string.rep(" ", l) .. "-- MAXIMUM TABLE SIZE REACHED, CHANGE 'getgenv().SimpleSpyMaxTableSize' TO ADJUST MAXIMUM SIZE "
            break
        end
        if rawequal(k, t) then -- checks if the table being iterated over is being used as an index within itself (yay, lua)
            bottomstr ..= `\n{n}{path}[{n}{path}] = {(rawequal(v,k) and `{n}{path}` or v2s(v, l, p, n, vtv, k, t, `{path}[{n}{path}]`, tables))}`
            --bottomstr = bottomstr .. "\n" .. rawtostring(n) .. rawtostring(path) .. "[" .. rawtostring(n) .. rawtostring(path) .. "]" .. " = " .. (rawequal(v, k) and rawtostring(n) .. rawtostring(path) or v2s(v, l, p, n, vtv, k, t, path .. "[" .. rawtostring(n) .. rawtostring(path) .. "]", tables))
            size -= 1
            continue
        end
        local currentPath = "" -- initializes the path of 'v' within 't'
        if type(k) == "string" and k:match("^[%a_]+[%w_]*$") then -- cleanly handles table path generation (for the first half)
            currentPath = "." .. k
        else
            currentPath = "[" .. v2s(k, l, p, n, vtv, k, t, path .. currentPath, tables, tI) .. "]"
        end
        if size % 100 == 0 then
            scheduleWait()
        end
        -- actually serializes the member of the table
        s = s .. "\n" .. string.rep(" ", l) .. "[" .. v2s(k, l, p, n, vtv, k, t, path .. currentPath, tables, tI) .. "] = " .. v2s(v, l, p, n, vtv, k, t, path .. currentPath, tables, tI) .. ","
    end
    if #s > 1 then -- removes the last comma because it looks nicer (no way to tell if it's done 'till it's done so...)
        s = s:sub(1, #s - 1)
    end
    if size > 0 then -- cleanly indents the last curly bracket
        s = s .. "\n" .. string.rep(" ", l - indent)
    end
    return s .. "}"
end

--- function-to-string
function f2s(f)
    for k, x in next, getgenv() do
        local isgucci, gpath
        if rawequal(x, f) then
            isgucci, gpath = true, ""
        elseif type(x) == "table" then
            isgucci, gpath = v2p(f, x)
        end
        if isgucci and type(k) ~= "function" then
            if type(k) == "string" and k:match("^[%a_]+[%w_]*$") then
                return k .. gpath
            else
                return "getgenv()[" .. v2s(k) .. "]" .. gpath
            end
        end
    end
    
    if configs.funcEnabled then
        local funcname = info(f,"n")
        
        if funcname and funcname:match("^[%a_]+[%w_]*$") then
            return `function {funcname}() end -- Function Called: {funcname}`
        end
    end
    return tostring(f)
end

--- instance-to-path
--- @param i userdata
function i2p(i,customgen)
    if customgen then
        return customgen
    end
    local player = getplayer(i)
    local parent = i
    local out = ""
    if parent == nil then
        return "nil"
    elseif player then
        while true do
            if parent and parent == player.Character then
                if player == Players.LocalPlayer then
                    return 'game:GetService("Players").LocalPlayer.Character' .. out
                else
                    return i2p(player) .. ".Character" .. out
                end
            else
                if parent.Name:match("[%a_]+[%w+]*") ~= parent.Name then
                    out = ':FindFirstChild(' .. formatstr(parent.Name) .. ')' .. out
                else
                    out = "." .. parent.Name .. out
                end
            end
            task.wait()
            parent = parent.Parent
        end
    elseif parent ~= game then
        while true do
            if parent and parent.Parent == game then
                if SafeGetService(parent.ClassName) then
                    if lower(parent.ClassName) == "workspace" then
                        return `workspace{out}`
                    else
                        return 'game:GetService("' .. parent.ClassName .. '")' .. out
                    end
                else
                    if parent.Name:match("[%a_]+[%w_]*") then
                        return "game." .. parent.Name .. out
                    else
                        return 'game:FindFirstChild(' .. formatstr(parent.Name) .. ')' .. out
                    end
                end
            elseif not parent.Parent then
                getnilrequired = true
                return 'getNil(' .. formatstr(parent.Name) .. ', "' .. parent.ClassName .. '")' .. out
            else
                if parent.Name:match("[%a_]+[%w_]*") ~= parent.Name then
                    out = ':WaitForChild(' .. formatstr(parent.Name) .. ')' .. out
                else
                    out = ':WaitForChild("' .. parent.Name .. '")'..out
                end
            end
            if i:IsDescendantOf(Players.LocalPlayer) then
                return 'game:GetService("Players").LocalPlayer'..out
            end
            parent = parent.Parent
            task.wait()
        end
    else
        return "game"
    end
end

--- Gets the player an instance is descended from
function getplayer(instance)
    for _, v in next, Players:GetPlayers() do
        if v.Character and (instance:IsDescendantOf(v.Character) or instance == v.Character) then
            return v
        end
    end
end

--- value-to-path (in table)
function v2p(x, t, path, prev)
    if not path then
        path = ""
    end
    if not prev then
        prev = {}
    end
    if rawequal(x, t) then
        return true, ""
    end
    for i, v in next, t do
        if rawequal(v, x) then
            if type(i) == "string" and i:match("^[%a_]+[%w_]*$") then
                return true, (path .. "." .. i)
            else
                return true, (path .. "[" .. v2s(i) .. "]")
            end
        end
        if type(v) == "table" then
            local duplicate = false
            for _, y in next, prev do
                if rawequal(y, v) then
                    duplicate = true
                end
            end
            if not duplicate then
                table.insert(prev, t)
                local found
                found, p = v2p(x, v, path, prev)
                if found then
                    if type(i) == "string" and i:match("^[%a_]+[%w_]*$") then
                        return true, "." .. i .. p
                    else
                        return true, "[" .. v2s(i) .. "]" .. p
                    end
                end
            end
        end
    end
    return false, ""
end

--- format s: string, byte encrypt (for weird symbols)
function formatstr(s, indentation)
    if not indentation then
        indentation = 0
    end
    local handled, reachedMax = handlespecials(s, indentation)
    return '"' .. handled .. '"' .. (reachedMax and " --[[ MAXIMUM STRING SIZE REACHED, CHANGE 'getgenv().SimpleSpyMaxStringSize' TO ADJUST MAXIMUM SIZE ]]" or "")
end

--- Adds \'s to the text as a replacement to whitespace chars and other things because string.format can't yayeet

local function isFinished(coroutines: {any})
    for _, v in next, coroutines do
        if status(v) == "running" then
            return false
        end
    end
    return true
end

local specialstrings = {
    ["\n"] = function(thread,index)
        resume(thread,index,"\\n")
    end,
    ["\t"] = function(thread,index)
        resume(thread,index,"\\t")
    end,
    ["\\"] = function(thread,index)
        resume(thread,index,"\\\\")
    end,
    ['"'] = function(thread,index)
        resume(thread,index,"\\\"")
    end
}

function handlespecials(s, indentation)
    local i = 0
    local n = 1
    local coroutines = {}
    local coroutineFunc = function(i, r)
        s = s:sub(0, i - 1) .. r .. s:sub(i + 1, -1)
    end
    local timeout = 0
    repeat
        i += 1
        if timeout >= 10 then
            task.wait()
            timeout = 0
        end
        local char = s:sub(i, i)

        if byte(char) then
            timeout += 1
            local c = create(coroutineFunc)
            table.insert(coroutines, c)
            local specialfunc = specialstrings[char]

            if specialfunc then
                specialfunc(c,i)
                i += 1
            elseif byte(char) > 126 or byte(char) < 32 then
                resume(c, i, "\\" .. byte(char))
                -- s = s:sub(0, i - 1) .. "\\" .. byte(char) .. s:sub(i + 1, -1)
                i += #rawtostring(byte(char))
            end
            if i >= n * 100 then
                local extra = string.format('" ..\n%s"', string.rep(" ", indentation + indent))
                s = s:sub(0, i) .. extra .. s:sub(i + 1, -1)
                i += #extra
                n += 1
            end
        end
    until char == "" or i > (getgenv().SimpleSpyMaxStringSize or 10000)
    while not isFinished(coroutines) do
        RunService.Heartbeat:Wait()
    end
    clear(coroutines)
    if i > (getgenv().SimpleSpyMaxStringSize or 10000) then
        s = string.sub(s, 0, getgenv().SimpleSpyMaxStringSize or 10000)
        return s, true
    end
    return s, false
end

--- finds script from 'src' from getinfo, returns nil if not found
--- @param src string
function getScriptFromSrc(src)
    local realPath
    local runningTest
    --- @type number
    local s, e
    local match = false
    if src:sub(1, 1) == "=" then
        realPath = game
        s = 2
    else
        runningTest = src:sub(2, e and e - 1 or -1)
        for _, v in next, getnilinstances() do
            if v.Name == runningTest then
                realPath = v
                break
            end
        end
        s = #runningTest + 1
    end
    if realPath then
        e = src:sub(s, -1):find("%.")
        local i = 0
        repeat
            i += 1
            if not e then
                runningTest = src:sub(s, -1)
                local test = realPath.FindFirstChild(realPath, runningTest)
                if test then
                    realPath = test
                end
                match = true
            else
                runningTest = src:sub(s, e)
                local test = realPath.FindFirstChild(realPath, runningTest)
                local yeOld = e
                if test then
                    realPath = test
                    s = e + 2
                    e = src:sub(e + 2, -1):find("%.")
                    e = e and e + yeOld or e
                else
                    e = src:sub(e + 2, -1):find("%.")
                    e = e and e + yeOld or e
                end
            end
        until match or i >= 50
    end
    return realPath
end

--- schedules the provided function (and calls it with any args after)

function schedule(f, ...)
    table.insert(scheduled, {f, ...})
end

--- yields the current thread until the scheduler gives the ok
function scheduleWait()
    local thread = running()
    schedule(function()
        resume(thread)
    end)
    yield()
end

--- the big (well tbh small now) boi task scheduler himself, handles p much anything as quicc as possible
--- ตัวเดิมปลดแค่ 1 รายการ/เฟรม และพอคิวล้นก็ `table.remove(scheduled, #scheduled)` = ทิ้ง call ล่าสุดเงียบๆ
--- ตอนย้ายแมพ FPS ตก => คิวล้นแล้ว log หายพอดีกับremote ที่เราอยากได้
--- ตอนนี้ปลดทีละหลายรายการภายในงบเวลาต่อเฟรม และถ้าล้นจริงให้ทิ้งตัวเก่าสุด (เห็นมาแล้ว) แทน
local function taskscheduler()
    if not toggle then
        scheduled = {}
        return
    end
    local deadline = os.clock() + configs.logFrameBudget
    local guard = 0
    repeat
        if #scheduled > SIMPLESPYCONFIG_MaxRemotes + 100 then
            table.remove(scheduled, 1)
            Extra.dropped = (Extra.dropped or 0) + 1
        end
        local currentf = table.remove(scheduled, 1)
        if type(currentf) == "table" and type(currentf[1]) == "function" then
            pcall(table.unpack(currentf)) -- ของเดิมใช้ global `unpack` ซึ่งบาง executor ไม่มี
        end
        guard += 1
    until #scheduled == 0 or guard >= 200 or os.clock() >= deadline
end

local function tablecheck(tabletocheck,instance,id)
    return tabletocheck[id] or tabletocheck[instance.Name]
end

function remoteHandler(data)
    if configs.autoblock then
        local id = data.id

        if excluding[id] then
            return
        end
        local h = history[id]
        if not h then
            history[id] = {badOccurances = 0, lastCall = tick()} -- ครั้งแรกต้องได้จด
        else
            -- ยิงห่างกันไม่ถึง 1 วิ = นับว่ารัว เว้นนานกว่านั้นเริ่มนับใหม่
            h.badOccurances = (tick() - h.lastCall < 1) and h.badOccurances + 1 or 0
            h.lastCall = tick()
            if h.badOccurances > 3 then
                excluding[id] = true
                return
            end
        end
    end

    if (data.remote:IsA("RemoteEvent") or data.remote:IsA("UnreliableRemoteEvent")) and lower(data.method) == "fireserver" then
        newRemote("event", data)
    elseif data.remote:IsA("RemoteFunction") and lower(data.method) == "invokeserver" then
        newRemote("function", data)
    end
end

--- เรียกของจริงแล้วเก็บค่าที่ server ตอบกลับ (RemoteFunction) ไว้ใน data.returnvalue ก่อนคืนให้เกม
--- calls the real function, stores what the server returned in data.returnvalue, then hands it back to the game unchanged
local function captureReturn(orig, data, method, ...)
    if method and setnamecallmethod then setnamecallmethod(method) end -- ให้ namecall method ยังเป็นตัวเดิม / keep the namecall method intact
    local ret = table.pack(orig(...))
    local arr = {}
    for i = 1, ret.n do arr[i] = ret[i] end
    data.returnvalue.data = arr
    data.returnvalue.n = ret.n
    data.returnvalue.done = true
    if data.outputCall and Extra.output.active and data.outputSession == Extra.output.session then
        local ok, text = pcall(Extra.outputValue, arr, {})
        Extra.writeOutput(("-- Return for call #%d | n=%d\n%s\n\n"):format(
            data.outputCall, ret.n, ok and text or "<could not serialize return values>"), data.outputDirection, data.outputSession)
    end
    return table.unpack(ret, 1, ret.n)
end

--- remote ที่ SERVER ยิงมาหาเรา (OnClientEvent): ต่อ event ฟังตรงๆ ไม่ต้อง hook / server -> client remotes: we just listen, no hooking
function hookIncoming(remote)
    if Extra.output.closed then return end
    local key = OldDebugId(remote)
    if Extra.incSeen[key] then return end
    Extra.incSeen[key] = true
    local okC, conn = pcall(function()
        return remote.OnClientEvent:Connect(function(...)
            if Extra.output.closed then return end
            local args = {...}
            local now = os.clock()
            if Extra.output.active then
                Extra.recordOutput({remote = remote, args = args, argCount = select("#", ...),
                    method = "OnClientEvent", time = now, incoming = true})
            end
            if not Extra.incoming then return end
            local rate = Extra.incRate[key]
            if not rate or now - rate.t0 >= 1 then rate = {t0 = now, n = 0} Extra.incRate[key] = rate end
            rate.n += 1
            if rate.n > 40 then return end
            local id = ThreadGetDebugId(remote)
            if tablecheck(blacklist, remote, id) or IsCyclicTable(args) then return end
            newRemote("event", {
                remote = remote, args = deepclone(args), method = "OnClientEvent", metamethod = "OnClientEvent",
                id = id, returnvalue = {}, time = now, incoming = true, argCount = select("#", ...),
            })
        end)
    end)
    if okC and conn then table.insert(Extra.incConns, conn) end
end

function startIncoming()
    local token = {}
    Extra.incToken = token
    table.insert(connections, game.DescendantAdded:Connect(function(d)
        if Extra.incToken ~= token then return end
        if IsA(d, "RemoteEvent") or IsA(d, "UnreliableRemoteEvent") then hookIncoming(cloneref(d) or d) end
    end))
    Extra.incScan = task.spawn(function()
        local n = 0
        for _, d in ipairs(game:GetDescendants()) do
            if Extra.incToken ~= token then return end
            if IsA(d, "RemoteEvent") or IsA(d, "UnreliableRemoteEvent") then hookIncoming(cloneref(d) or d) end
            n += 1
            if n % 3000 == 0 then task.wait() end
        end
    end)
end

local newindex = function(method,originalfunction,...)
    if typeof(...) == 'Instance' then
        local remote = cloneref(...)

        if remote:IsA("RemoteEvent") or remote:IsA("RemoteFunction") or remote:IsA("UnreliableRemoteEvent") then
            local outputData
            if Extra.output.active and (configs.logcheckcaller or not checkcaller()) then
                outputData = {remote = remote, method = method, args = {select(2, ...)},
                    argCount = select("#", ...) - 1, time = os.clock()}
                Extra.recordOutput(outputData)
            end
            if not configs.logcheckcaller and checkcaller() then return originalfunction(...) end
            local id = ThreadGetDebugId(remote)
            local blockcheck = tablecheck(blocklist,remote,id)
            if blockcheck and outputData and outputData.outputCall then
                Extra.writeOutput(("-- Call #%d BLOCKED: not forwarded to the server\n\n"):format(outputData.outputCall), "out", outputData.outputSession)
            end
            local args = {select(2,...)}

            if not tablecheck(blacklist,remote,id) and not IsCyclicTable(args) then
                local data = {
                    method = method,
                    remote = remote,
                    args = deepclone(args),
                    argCount = select("#", ...) - 1,
                    infofunc = infofunc,
                    callingscript = callingscript,
                    metamethod = "__index",
                    blockcheck = blockcheck,
                    id = id,
                    time = os.clock(),
                    returnvalue = {}
                }
                args = nil

                if configs.funcEnabled then
                    data.infofunc = info(2,"f")
                    local calling = getcallingscript()
                    data.callingscript = calling and cloneref(calling) or nil
                end

                if outputData then
                    data.outputSession, data.outputCall, data.outputDirection = outputData.outputSession, outputData.outputCall, outputData.outputDirection
                end
                schedule(remoteHandler,data)

                if (Extra.logReturns or Extra.output.active) and not blockcheck and IsA(remote,"RemoteFunction") then
                    return captureReturn(originalfunction, data, nil, ...)
                end

                --[[if configs.logreturnvalues and remote:IsA("RemoteFunction") then
                    local thread = running()
                    local returnargs = {...}
                    local returndata

                    spawn(function()
                        setnamecallmethod(method)
                        returndata = originalnamecall(unpack(returnargs))
                        data.returnvalue.data = returndata
                        if ThreadIsNotDead(thread) then
                            resume(thread)
                        end
                     end)
                    yield()
                    if not blockcheck then
                        return returndata
                    end
                end]]
                end
            if blockcheck then return end
        end
    end
    return originalfunction(...)
end

local newnamecall = newcclosure(function(...)
    local method = getnamecallmethod()

    if method and (method == "FireServer" or method == "fireServer" or method == "InvokeServer" or method == "invokeServer") then
        if typeof(...) == 'Instance' then
            local remote = cloneref(...)

            if IsA(remote,"RemoteEvent") or IsA(remote,"RemoteFunction") or IsA(remote,"UnreliableRemoteEvent") then
                local outputData
                if Extra.output.active and (configs.logcheckcaller or not checkcaller()) then
                    outputData = {remote = remote, method = method, args = {select(2, ...)},
                        argCount = select("#", ...) - 1, time = os.clock()}
                    Extra.recordOutput(outputData)
                end
                if not configs.logcheckcaller and checkcaller() then return originalnamecall(...) end
                local id = ThreadGetDebugId(remote)
                local blockcheck = tablecheck(blocklist,remote,id)
                if blockcheck and outputData and outputData.outputCall then
                    Extra.writeOutput(("-- Call #%d BLOCKED: not forwarded to the server\n\n"):format(outputData.outputCall), "out", outputData.outputSession)
                end
                local args = {select(2,...)}

                if not tablecheck(blacklist,remote,id) and not IsCyclicTable(args) then
                    local data = {
                        method = method,
                        remote = remote,
                        args = deepclone(args),
                        argCount = select("#", ...) - 1,
                        infofunc = infofunc,
                        callingscript = callingscript,
                        metamethod = "__namecall",
                        blockcheck = blockcheck,
                        id = id,
                        time = os.clock(),
                        returnvalue = {}
                    }
                    args = nil

                    if configs.funcEnabled then
                        data.infofunc = info(2,"f")
                        local calling = getcallingscript()
                        data.callingscript = calling and cloneref(calling) or nil
                    end

                    if outputData then
                        data.outputSession, data.outputCall, data.outputDirection = outputData.outputSession, outputData.outputCall, outputData.outputDirection
                    end
                    schedule(remoteHandler,data)

                    if (Extra.logReturns or Extra.output.active) and not blockcheck and IsA(remote,"RemoteFunction") then
                        return captureReturn(originalnamecall, data, method, ...)
                    end

                    --[[if configs.logreturnvalues and remote.IsA(remote,"RemoteFunction") then
                        local thread = running()
                        local returnargs = {...}
                        local returndata

                        spawn(function()
                            setnamecallmethod(method)
                            returndata = originalnamecall(unpack(returnargs))
                            data.returnvalue.data = returndata
                            if ThreadIsNotDead(thread) then
                                resume(thread)
                            end
                        end)
                        yield()
                        if not blockcheck then
                            return returndata
                        end
                    end]]
                end
                if blockcheck then return end
            end
        end
    end
    return originalnamecall(...)
end)

local newFireServer = newcclosure(function(...)
    return newindex("FireServer",originalEvent,...)
end)

local newUnreliableFireServer = newcclosure(function(...)
    return newindex("FireServer",originalUnreliableEvent,...)
end)

local newInvokeServer = newcclosure(function(...)
    return newindex("InvokeServer",originalFunction,...)
end)

local function disablehooks()
    if synv3 then
        unhook(getrawmetatable(game).__namecall,originalnamecall)
        unhook(Instance.new("RemoteEvent").FireServer, originalEvent)
        unhook(Instance.new("RemoteFunction").InvokeServer, originalFunction)
        unhook(Instance.new("UnreliableRemoteEvent").FireServer, originalUnreliableEvent)
        restorefunction(originalnamecall)
        restorefunction(originalEvent)
        restorefunction(originalFunction)
    else
        if hookmetamethod then
            hookmetamethod(game,"__namecall",originalnamecall)
        else
            hookfunction(getrawmetatable(game).__namecall,originalnamecall)
        end
        hookfunction(Instance.new("RemoteEvent").FireServer, originalEvent)
        hookfunction(Instance.new("RemoteFunction").InvokeServer, originalFunction)
        hookfunction(Instance.new("UnreliableRemoteEvent").FireServer, originalUnreliableEvent)
    end
end

--- Toggles on and off the remote spy
function toggleSpy()
    if not toggle then
        local oldnamecall
        if synv3 then
            oldnamecall = hook(getrawmetatable(game).__namecall,clonefunction(newnamecall))
            originalEvent = hook(Instance.new("RemoteEvent").FireServer, clonefunction(newFireServer))
            originalFunction = hook(Instance.new("RemoteFunction").InvokeServer, clonefunction(newInvokeServer))
            originalUnreliableEvent = hook(Instance.new("UnreliableRemoteEvent").FireServer, clonefunction(newUnreliableFireServer))
        else
            if hookmetamethod then
                oldnamecall = hookmetamethod(game, "__namecall", clonefunction(newnamecall))
            else
                oldnamecall = hookfunction(getrawmetatable(game).__namecall,clonefunction(newnamecall))
            end
            originalEvent = hookfunction(Instance.new("RemoteEvent").FireServer, clonefunction(newFireServer))
            originalFunction = hookfunction(Instance.new("RemoteFunction").InvokeServer, clonefunction(newInvokeServer))
            originalUnreliableEvent = hookfunction(Instance.new("UnreliableRemoteEvent").FireServer, clonefunction(newUnreliableFireServer))
        end
        originalnamecall = originalnamecall or function(...)
            return oldnamecall(...)
        end
    else
        disablehooks()
    end
end

--- Toggles between the two remotespy methods (hookfunction currently = disabled)
function toggleSpyMethod()
    toggleSpy()
    toggle = not toggle
end

--- Shuts down the remote spy
local function shutdown()
    Extra.output.closed = true
    Extra.incToken = nil
    if Extra.incScan and Extra.incScan ~= running() then
        if type(task.cancel) == "function" then pcall(task.cancel, Extra.incScan) else pcall(close, Extra.incScan) end
    end
    Extra.incScan = nil
    Extra.stopOutput("Output saved", true) -- quick: ปิดสคริปต์ไม่ต้องรอ gen โค้ดค้างคิว
    if schedulerconnect then
        schedulerconnect:Disconnect()
    end
    for _, connection in next, connections do
        connection:Disconnect()
    end
    for i,v in next, running_threads do
        if v ~= running() and ThreadIsNotDead(v) then
            pcall(close, v)
        end
    end
    clear(running_threads)
    clear(connections)
    clear(logs)
    clear(repeatIndex)
    clear(remoteLogs)
    Extra.incoming = false
    for _, c in ipairs(Extra.incConns) do pcall(function() c:Disconnect() end) end
    disablehooks()
    SimpleSpy3:Destroy()
    Storage:Destroy()
    UserInputService.MouseIconEnabled = true
    getgenv().SimpleSpyExecuted = false
end

-- main
if not getgenv().SimpleSpyExecuted then
    local succeeded,err = pcall(function()
        if not RunService:IsClient() then
            error("SimpleSpy cannot run on the server!")
        end
        getgenv().SimpleSpyShutdown = shutdown
        onToggleButtonClick()
        if not hookmetamethod then
            ErrorPrompt("Simple Spy V3 will not function to it's fullest capablity due to your executor not supporting hookmetamethod.",true)
        end
        codebox = Highlight.new(CodeBox)
        -- ให้พิมพ์แก้โค้ดในกล่องได้ (ใช้กับปุ่ม Run Edited) / make the box editable for "Run Edited"
        pcall(function()
            for _, d in ipairs(CodeBox:GetDescendants()) do
                if d:IsA("TextBox") then d.TextEditable = true d.ClearTextOnFocus = false end
            end
        end)
        Extra.box:GetPropertyChangedSignal("Text"):Connect(function()
            Extra.query = Extra.box.Text:lower()
            applyLogFilter()
        end)
        startIncoming()
        table.insert(connections, Players.LocalPlayer.OnTeleport:Connect(function(state)
            Extra.teleportOutput(state)
        end))
        refreshTabs()
        logthread(spawn(function()
            local suc,err = pcall(game.HttpGet,game,"https://raw.githubusercontent.com/78n/SimpleSpy/main/UpdateLog.lua")
            codebox:setRaw((suc and err) or "")
        end))
        getgenv().SimpleSpy = SimpleSpy
        getgenv().getNil = function(name,class)
            for _,v in next, getnilinstances() do
                if v.ClassName == class and v.Name == name then
                    return v;
                end
            end
        end
        Background.MouseEnter:Connect(function(...)
            mouseInGui = true
            mouseEntered()
        end)
        Background.MouseLeave:Connect(function(...)
            mouseInGui = false
            mouseEntered()
        end)
        TextLabel:GetPropertyChangedSignal("Text"):Connect(scaleToolTip)
        -- TopBar.InputBegan:Connect(onBarInput)
        MinimizeButton.MouseButton1Click:Connect(toggleMinimize)
        MaximizeButton.MouseButton1Click:Connect(toggleSideTray)
        Simple.MouseButton1Click:Connect(onToggleButtonClick)
        CloseButton.MouseEnter:Connect(onXButtonHover)
        CloseButton.MouseLeave:Connect(onXButtonUnhover)
        Simple.MouseEnter:Connect(onToggleButtonHover)
        Simple.MouseLeave:Connect(onToggleButtonUnhover)
        CloseButton.MouseButton1Click:Connect(shutdown)
        -- TH / EN switch, shows the current language
        local LangButton = Create("TextButton",{Parent = TopBar,BackgroundColor3 = Theme.Top,BorderSizePixel = 0,Position = UDim2.new(1, -120, 0, 0),Size = UDim2.fromOffset(30, TOP_H - 2),Font = Enum.Font.GothamBold,Text = configs.lang,TextColor3 = Theme.Accent,TextSize = 12})
        LangButton.MouseButton1Click:Connect(function()
            configs.lang = configs.lang == "TH" and "EN" or "TH"
            LangButton.Text = configs.lang
            for _, entry in next, buttonLabels do
                entry[1].Text = tr(entry[2])
            end
            Extra.box.PlaceholderText = tr("Search remote...")
            refreshTabs()
            makeToolTip(false)
        end)
        table.insert(connections, UserInputService.InputBegan:Connect(backgroundUserInput))
        connectResize()
        SimpleSpy3.Enabled = true
        logthread(spawn(function()
            delay(1,onToggleButtonUnhover)
        end))
        schedulerconnect = RunService.Heartbeat:Connect(taskscheduler)
        bringBackOnResize()
        SimpleSpy3.Parent = (gethui and gethui()) or (syn and syn.protect_gui and syn.protect_gui(SimpleSpy3)) or CoreGui
        logthread(spawn(function()
            local lp = Players.LocalPlayer or Players:GetPropertyChangedSignal("LocalPlayer"):Wait() or Players.LocalPlayer
            generation = {
                [OldDebugId(lp)] = 'game:GetService("Players").LocalPlayer',
                [OldDebugId(lp:GetMouse())] = 'game:GetService("Players").LocalPlayer:GetMouse',
                [OldDebugId(game)] = "game",
                [OldDebugId(workspace)] = "workspace"
            }
        end))
    end)
    if succeeded then
        getgenv().SimpleSpyExecuted = true
    else
        shutdown()
        ErrorPrompt("An error has occured:\n"..rawtostring(err))
        return
    end
else
    SimpleSpy3:Destroy()
    return
end

function SimpleSpy:newButton(name, description, onClick)
    return newButton(name, description, onClick)
end

----- ADD ONS ----- (easily add or remove additonal functionality to the RemoteSpy!)
--[[
    Some helpful things:
        - add your function in here, and create buttons for them through the 'newButton' function
        - the first argument provided is the TextButton the player clicks to run the function
        - generated scripts are generated when the namecall is initially fired and saved in remoteFrame objects
        - blacklisted remotes will be ignored directly in namecall (less lag)
        - the properties of a 'remoteFrame' object:
            {
                Name: (string) The name of the Remote
                GenScript: (string) The generated script that appears in the codebox (generated when namecall fired)
                Source: (Instance (LocalScript)) The script that fired/invoked the remote
                Remote: (Instance (RemoteEvent) | Instance (RemoteFunction)) The remote that was fired/invoked
                Log: (Instance (TextButton)) The button being used for the remote (same as 'selected.Log')
            }
        - globals list: (contact @exx#9394 for more information or if you have suggestions for more to be added)
            - closed: (boolean) whether or not the GUI is currently minimized
            - logs: (table[remoteFrame]) full of remoteFrame objects (properties listed above)
            - selected: (remoteFrame) the currently selected remoteFrame (properties listed above)
            - blacklist: (string[] | Instance[] (RemoteEvent) | Instance[] (RemoteFunction)) an array of blacklisted names and remotes
            - codebox: (Instance (TextBox)) the textbox that holds all the code- cleared often
]]
-- Copies the contents of the codebox
newButton(
    "Copy Code",
    function() return "Click to copy code" end,
    function()
        setclipboard(codebox:getString())
        TextLabel.Text = "Copied successfully!"
    end
)

--- Copies the source script (that fired the remote)
newButton(
    "Copy Remote",
    function() return "Click to copy the path of the remote" end,
    function()
        if selected and selected.Remote then
            setclipboard(v2s(selected.Remote))
            TextLabel.Text = "Copied!"
        end
    end
)

-- Executes the contents of the codebox through loadstring
newButton("Run Code",
    function() return "Click to execute code" end,
    function()
        if selected and selected.Incoming then
            TextLabel.Text = "Incoming remote: nothing to re-fire"
            return
        end
        local Remote = selected and selected.Remote
        if Remote then
            TextLabel.Text = "Executing..."
            xpcall(function()
                local returnvalue
                if Remote:IsA("RemoteEvent") or Remote:IsA("UnreliableRemoteEvent") then
                    returnvalue = Remote:FireServer(unpack(selected.args))
                elseif Remote:IsA("RemoteFunction") then
                    returnvalue = Remote:InvokeServer(unpack(selected.args))
                end

                TextLabel.Text = ("Executed successfully!\n%s"):format(v2s(returnvalue))
            end,function(err)
                TextLabel.Text = ("Execution error!\n%s"):format(err)
            end)
            return
        end
        TextLabel.Text = "Source not found"
    end
)

-- รันโค้ดที่อยู่ในกล่องโค้ดตอนนี้ (แก้ args ในสคริปต์ที่ gen ให้ก่อน แล้วกดปุ่มนี้)
-- ส่วน "Run Code" เดิมจะยิง remote ด้วย args ต้นฉบับเสมอ ไม่สนสิ่งที่แก้
-- Runs whatever is in the code box now (edit the generated args, then click). The old "Run Code" always re-fires the ORIGINAL args.
newButton(
    "Run Edited",
    function() return "Run the code currently in the code box (edit the args first, then click)" end,
    function()
        local fn, err = loadstring(codebox:getString())
        if not fn then
            TextLabel.Text = ("Execution error!\n%s"):format(tostring(err))
            return
        end
        TextLabel.Text = "Executing..."
        xpcall(function()
            fn()
            TextLabel.Text = "Executed successfully!"
        end, function(e)
            TextLabel.Text = ("Execution error!\n%s"):format(tostring(e))
        end)
    end
)

--- Gets the calling script (not super reliable but w/e)
newButton(
    "Get Script",
    function() return "Click to copy calling script to clipboard\nWARNING: Not super reliable, nil == could not find" end,
    function()
        if selected then
            if not selected.Source then
                selected.Source = rawget(getfenv(selected.Function),"script")
            end
            setclipboard(v2s(selected.Source))
            TextLabel.Text = "Done!"
        end
    end
)

--- Decompiles the script that fired the remote and puts it in the code box
newButton("Function Info",function() return "Click to view calling function information" end,
function()
    local func = selected and selected.Function
    if func then
        local typeoffunc = typeof(func)

        if typeoffunc ~= 'string' then
            codebox:setRaw("--[[Generating Function Info please wait]]")
            RunService.Heartbeat:Wait()
            local lclosure = islclosure(func)
            local SourceScript = rawget(getfenv(func),"script")
            local CallingScript = selected.Source or nil
            local info = {}
            
            info = {
                info = getinfo(func),
                constants = lclosure and deepclone(getconstants(func)) or "N/A --Lua Closure expected got C Closure",
                upvalues = deepclone(getupvalues(func)),
                script = {
                    SourceScript = SourceScript or 'nil',
                    CallingScript = CallingScript or 'nil'
                }
            }
                    
            if configs.advancedinfo then
                local Remote = selected.Remote

                info["advancedinfo"] = {
                    Metamethod = selected.metamethod,
                    DebugId = {
                        SourceScriptDebugId = SourceScript and typeof(SourceScript) == "Instance" and OldDebugId(SourceScript) or "N/A",
                        CallingScriptDebugId = CallingScript and typeof(SourceScript) == "Instance" and OldDebugId(CallingScript) or "N/A",
                        RemoteDebugId = OldDebugId(Remote)
                    },
                    Protos = lclosure and getprotos(func) or "N/A --Lua Closure expected got C Closure"
                }

                if Remote:IsA("RemoteFunction") then
                    info["advancedinfo"]["OnClientInvoke"] = getcallbackmember and (getcallbackmember(Remote,"OnClientInvoke") or "N/A") or "N/A --Missing function getcallbackmember"
                elseif getconnections then
                    info["advancedinfo"]["OnClientEvents"] = {}

                    for i,v in next, getconnections(Remote.OnClientEvent) do
                        info["advancedinfo"]["OnClientEvents"][i] = {
                            Function = v.Function or "N/A",
                            State = v.State or "N/A"
                        }
                    end
                end
            end
            codebox:setRaw("--[[Converting table to string please wait]]")
            selected.Function = v2v({functionInfo = info})
        end
        codebox:setRaw("-- Calling function info\n-- Generated by the SimpleSpy V3 serializer\n\n"..selected.Function)
        TextLabel.Text = "Done! Function info generated by the SimpleSpy V3 Serializer."
    else
        TextLabel.Text = "Error! Selected function was not found."
    end
end)

--- Clears the Remote logs
newButton(
    "Clr Logs",
    function() return "Click to clear logs" end,
    function()
        TextLabel.Text = "Clearing..."
        clear(logs)
        clear(repeatIndex)
        Extra.cnt = {out = 0, ["in"] = 0}
        refreshTabs()
        for i,v in next, LogList:GetChildren() do
            if not v:IsA("UIListLayout") then
                v:Destroy()
            end
        end
        codebox:setRaw("")
        selected = nil
        TextLabel.Text = "Logs cleared!"
    end
)

--- หยุด/จดต่อ: ปุ่มเป็นสี accent ตอนหยุดอยู่ / toggles logging, the button is tinted while paused
newButton(
    "Pause",
    function() return "Pause logging new remotes (the game keeps running normally)" end,
    function(tpl)
        Extra.paused = not Extra.paused
        tpl.Button.BackgroundColor3 = Extra.paused and Theme.Accent or Theme.Item
        TextLabel.Text = Extra.paused and "Paused" or "Resumed"
    end
)

--- Quiet: วนค่า 5 / 10 / 20 ครั้งต่อวินาที / ปิด / cycles the auto-hide limit
newButton(
    "Quiet",
    function() return "Auto-hide remotes that fire too often (heartbeat spam). Click to cycle: 5 / 10 / 20 per second / off" end,
    function(tpl)
        local q = Extra.quiet
        local nextLimit = ({[0] = 5, [5] = 10, [10] = 20, [20] = 0})[q.limit] or 0
        q.limit = nextLimit
        q.rate = {}
        if nextLimit == 0 then -- ปิด: เอาแถวที่ Quiet ซ่อนไว้กลับมา / off: restore the rows Quiet hid
            q.set = {}
            for _, l in next, logs do
                if l.Quiet then l.Quiet = nil l.Excluded = false end
            end
            applyLogFilter()
        end
        tpl.Button.BackgroundColor3 = nextLimit > 0 and Theme.Accent or Theme.Item
        TextLabel.Text = nextLimit > 0 and ("Quiet: hide remotes over " .. nextLimit .. "/s") or "Quiet off"
    end
)

--- ตัวช่วย: เอาปุ่มล่าสุดที่เพิ่งสร้าง (ไว้ย้อมสีปุ่มสลับ ON/OFF) / the button that was just created, so toggles can tint it
function lastFunctionButton()
    local kids = ScrollingFrame:GetChildren()
    for i = #kids, 1, -1 do
        if kids[i].Name == "FunctionTemplate" then return kids[i] end
    end
end

--- ปักหมุด remote ที่เลือกไว้บนสุด / pin the selected remote to the top
newButton(
    "Pin",
    function() return "Pin the selected remote to the top of the list (click again to unpin)" end,
    function()
        if not selected then TextLabel.Text = "Select a remote first" return end
        local r = selected.Remote
        Extra.pins[r] = (not Extra.pins[r]) or nil
        for _, log in next, logs do
            if log.Remote == r then
                log.Log.LayoutOrder = log.Log.LayoutOrder + (Extra.pins[r] and -2000000000 or 2000000000)
                relabelLog(log)
            end
        end
        TextLabel.Text = Extra.pins[r] and "Pinned" or "Unpinned"
    end
)

--- เทียบค่าของ remote ที่เลือก / compare the args of the selected remote
newButton(
    "Compare",
    function() return "Show which args of the selected remote change between calls" end,
    function()
        if not selected then TextLabel.Text = tr("Select a remote first") return end
        codebox:setRaw(Extra.compareText(selected))
    end
)

--- สถิติ remote ที่ยิงบ่อยสุด (แสดงในกล่องโค้ด) / most frequent remotes, shown in the code box
newButton(
    "Stats",
    function() return "Show which remotes fire most often (calls, variants, calls per second)" end,
    function()
        codebox:setRaw(statsText())
    end
)

--- อัดสคริปต์: กดเริ่ม -> เล่นในเกม -> กดหยุด ได้สคริปต์ลำดับเดียวกันพร้อม task.wait ตามเวลาจริง
--- record: click to start, play, click again to stop and get a script with the same order and real delays
newButton(
    "Record",
    function() return "Record every call you make, click again to stop and turn them into a script with the real delays" end,
    function(tpl)
        if not Extra.recording then
            Extra.rec = {}
            Extra.recording = true
            tpl.Button.BackgroundColor3 = Theme.Accent
            TextLabel.Text = next(Extra.pins) and tr("Recording pinned remotes only...") or "Recording..."
            return
        end
        Extra.recording = false
        tpl.Button.BackgroundColor3 = Theme.Item
        if #Extra.rec == 0 then TextLabel.Text = "Nothing recorded" return end
        local script = buildRecording()
        codebox:setRaw(script)
        local path = saveTextFile("record", "lua", script)
        TextLabel.Text = path and ("Saved: " .. path) or "Done! (could not write a file, copied to the clipboard)"
    end
)

newButton(
    "Record Output",
    function() return "Record IN and OUT to separate folders (in / out) before UI filters; recording continues during teleport. Click again to stop." end,
    function(tpl)
        local output = Extra.output
        if output.closed or output.starting or output.stopping then return end
        if output.session and output.session.failed then Extra.retryOutput() return end
        if output.active then
            Extra.stopOutput("Output saved")
            return
        end
        if type(writefile) ~= "function" then
            TextLabel.Text = tr("Output recording requires writefile")
            return
        end
        output.starting = true
        local header = ("-- SimpleSpy output | PlaceId %s | JobId %s | started %s\n-- Each call is saved before UI filters; snapshots remain even if script generation fails.\n"):format(
            tostring(game.PlaceId), tostring(game.JobId), os.date("%Y-%m-%d %H:%M:%S"))
        local id = http:GenerateGUID(false):sub(1, 8)
        local session = {files = {}, count = 0, gen = {}, useAppend = type(appendfile) == "function",
            segmentBytes = configs.outputSegmentBytes}
        for _, direction in ipairs({"out", "in"}) do
            local text = header .. "-- Direction: " .. direction:upper() .. "\n\n"
            local path = saveTextFile("output_" .. direction .. "_" .. id, "txt", text, direction)
            if not path or output.closed then
                output.starting = false
                if not output.closed then TextLabel.Text = tr("Could not create output file") end
                return
            end
            session.files[direction] = {root = path, path = path, count = 0, part = 0,
                header = text, bytes = #text, pending = {}, writing = false}
        end
        output.session, output.files = session, session.files
        output.paths = "OUT: " .. session.files.out.root .. "\nIN: " .. session.files["in"].root
        output.count = 0
        output.button = tpl.Button
        output.active, output.starting = true, false
        Extra.startOutputWorker(session) -- สร้างโค้ด replay ใน coroutine ของเราเอง ไม่ใช่ thread ของเกม
        tpl.Button.BackgroundColor3 = Theme.Accent
        TextLabel.Text = tr("Recording output...") .. "\n" .. output.paths
        if not session.useAppend then TextLabel.Text ..= "\n" .. tr("Output uses numbered parts when appendfile is unavailable") end
    end
)

--- บันทึก log ทั้งหมดเป็น .txt / save the whole log as .txt
newButton(
    "Save Log",
    function() return "Save all logged calls to a .txt file in your workspace (one folder per PlaceId)" end,
    function()
        if #logs == 0 then TextLabel.Text = "No logs yet" return end
        TextLabel.Text = "Working..."
        local path = saveTextFile("log", "txt", logsToText())
        TextLabel.Text = path and ("Saved: " .. path) or "Done! (could not write a file, copied to the clipboard)"
    end
)

--- สลับ: จด remote ที่ server ยิงมา / toggle: log what the server fires at us
newButton(
    "Incoming",
    function() return "Also log remotes the SERVER fires at you (OnClientEvent)" end,
    function(tpl)
        Extra.incoming = not Extra.incoming
        tpl.Button.BackgroundColor3 = Extra.incoming and Theme.Accent or Theme.Item
        TextLabel.Text = Extra.incoming and "ON" or "OFF"
    end
)
lastFunctionButton().Button.BackgroundColor3 = Theme.Accent -- เริ่มต้นเปิด / starts ON

--- สลับ: จับค่าที่ server ตอบกลับ / toggle: capture RemoteFunction return values
newButton(
    "Returns",
    function() return "Capture what the server returns from RemoteFunctions (shown under the script)" end,
    function(tpl)
        Extra.logReturns = not Extra.logReturns
        tpl.Button.BackgroundColor3 = Extra.logReturns and Theme.Accent or Theme.Item
        TextLabel.Text = Extra.logReturns and "ON" or "OFF"
    end
)
lastFunctionButton().Button.BackgroundColor3 = Theme.Accent -- เริ่มต้นเปิด / starts ON

--- Excludes the selected.Log Remote from the RemoteSpy
newButton(
    "Exclude (i)",
    function() return "Click to exclude this Remote.\nExcluding a remote makes SimpleSpy ignore it, but it will continue to be usable." end,
    function()
        if selected then
            blacklist[OldDebugId(selected.Remote)] = true
            local r = selected.Remote
            hideLogsWhere(function(l) return l.Remote == r end)
            TextLabel.Text = "Excluded!"
        end
    end
)

--- Excludes all Remotes that share the same name as the selected.Log remote from the RemoteSpy
newButton(
    "Exclude (n)",
    function() return "Click to exclude all remotes with this name.\nExcluding a remote makes SimpleSpy ignore it, but it will continue to be usable." end,
    function()
        if selected then
            blacklist[selected.Name] = true
            local nm = selected.Name
            hideLogsWhere(function(l) return l.Name == nm end)
            TextLabel.Text = "Excluded!"
        end
    end
)

--- clears blacklist
newButton("Clr Blacklist",
function() return "Click to clear the blacklist.\nExcluding a remote makes SimpleSpy ignore it, but it will continue to be usable." end,
function()
    blacklist = {}
    for _, log in next, logs do log.Excluded = nil end -- แถวที่ซ่อนไว้กลับมาโชว์ / hidden rows come back
    applyLogFilter()
    TextLabel.Text = "Blacklist cleared!"
end)

--- Prevents the selected.Log Remote from firing the server (still logged)
newButton(
    "Block (i)",
    function() return "Click to stop this remote from firing.\nBlocking a remote won't remove it from SimpleSpy logs, but it will not continue to fire the server." end,
    function()
        if selected then
            blocklist[OldDebugId(selected.Remote)] = true
            TextLabel.Text = "Excluded!"
        end
    end
)

--- Prevents all remotes from firing that share the same name as the selected.Log remote from the RemoteSpy (still logged)
newButton("Block (n)",function()
    return "Click to stop remotes with this name from firing.\nBlocking a remote won't remove it from SimpleSpy logs, but it will not continue to fire the server." end,
    function()
        if selected then
            blocklist[selected.Name] = true
            TextLabel.Text = "Excluded!"
        end
    end
)

--- clears blacklist
newButton(
    "Clr Blocklist",
    function() return "Click to stop blocking remotes.\nBlocking a remote won't remove it from SimpleSpy logs, but it will not continue to fire the server." end,
    function()
        blocklist = {}
        TextLabel.Text = "Blocklist cleared!"
    end
)

--- Attempts to decompile the source script
newButton("Decompile",
    function()
        return "Decompile source script"
    end,function()
        if decompile then
            if selected and selected.Source then
                local Source = selected.Source
                if not DecompiledScripts[Source] then
                    codebox:setRaw("--[[Decompiling]]")

                    xpcall(function()
                        local decompiledsource = decompile(Source):gsub("-- Decompiled with the Synapse X Luau decompiler.","")
                        local Sourcev2s = v2s(Source)
                        if (decompiledsource):find("script") and Sourcev2s then
                            DecompiledScripts[Source] = ("local script = %s\n%s"):format(Sourcev2s,decompiledsource)
                        end
                    end,function(err)
                        return codebox:setRaw(("--[[\nAn error has occured\n%s\n]]"):format(err))
                    end)
                end
                codebox:setRaw(DecompiledScripts[Source] or "--No Source Found")
                TextLabel.Text = "Done!"
            else
                TextLabel.Text = "Source not found!"
            end
        else
            TextLabel.Text = "Missing function (decompile)"
        end
    end
)

    --[[newButton(
        "returnvalue",
        function() return "Get a Remote's return data" end,
        function()
            if selected then
                local Remote = selected.Remote
                if Remote and Remote:IsA("RemoteFunction") then
                    if selected.returnvalue and selected.returnvalue.data then
                        return codebox:setRaw(v2s(selected.returnvalue.data))
                    end
                    return codebox:setRaw("No data was returned")
                else
                    codebox:setRaw("RemoteFunction expected got "..(Remote and Remote.ClassName))
                end
            end
        end
    )]]

newButton(
    "Disable Info",
    function() return string.format("[%s] Toggle function info (because it can cause lag in some games)", configs.funcEnabled and "ENABLED" or "DISABLED") end,
    function()
        configs.funcEnabled = not configs.funcEnabled
        TextLabel.Text = string.format("[%s] Toggle function info (because it can cause lag in some games)", configs.funcEnabled and "ENABLED" or "DISABLED")
    end
)

newButton(
    "Autoblock",
    function() return string.format("[%s] [BETA] Intelligently detects and excludes spammy remote calls from logs", configs.autoblock and "ENABLED" or "DISABLED") end,
    function()
        configs.autoblock = not configs.autoblock
        TextLabel.Text = string.format("[%s] [BETA] Intelligently detects and excludes spammy remote calls from logs", configs.autoblock and "ENABLED" or "DISABLED")
        history = {}
        excluding = {}
    end
)

newButton("Logcheckcaller",function()
    return ("[%s] Log remotes fired by the client"):format(configs.logcheckcaller and "ENABLED" or "DISABLED")
end,
function()
    configs.logcheckcaller = not configs.logcheckcaller
    TextLabel.Text = ("[%s] Log remotes fired by the client"):format(configs.logcheckcaller and "ENABLED" or "DISABLED")
end)

--[[newButton("Log returnvalues",function()
    return ("[BETA] [%s] Log RemoteFunction's return values"):format(configs.logcheckcaller and "ENABLED" or "DISABLED")
end,
function()
    configs.logreturnvalues = not configs.logreturnvalues
    TextLabel.Text = ("[BETA] [%s] Log RemoteFunction's return values"):format(configs.logreturnvalues and "ENABLED" or "DISABLED")
end)]]

newButton("Advanced Info",function()
    return ("[%s] Display more remoteinfo"):format(configs.advancedinfo and "ENABLED" or "DISABLED")
end,
function()
    configs.advancedinfo = not configs.advancedinfo
    TextLabel.Text = ("[%s] Display more remoteinfo"):format(configs.advancedinfo and "ENABLED" or "DISABLED")
end)

newButton("Join Discord",function()
    return "Joins The Simple Spy Discord"
end,
function()
    setclipboard("https://discord.com/invite/AWS6ez9")
    TextLabel.Text = "Copied invite to your clipboard"
    if request then
        request({Url = 'http://127.0.0.1:6463/rpc?v=1',Method = 'POST',Headers = {['Content-Type'] = 'application/json', Origin = 'https://discord.com'},Body = http:JSONEncode({cmd = 'INVITE_BROWSER',nonce = http:GenerateGUID(false),args = {code = 'AWS6ez9'}})})
    end
end)

if configs.supersecretdevtoggle then
    newButton("Load SSV2.2",function()
        return "Load's Simple Spy V2.2"
    end,
    function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/exxtremestuffs/SimpleSpySource/master/SimpleSpy.lua"))()
    end)
    newButton("Load SSV3",function()
        return "Load's Simple Spy V3"
    end,
    function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/78n/SimpleSpy/main/SimpleSpySource.lua"))()
    end)
    local SuperSecretFolder = Create("Folder",{Parent = SimpleSpy3})
    newButton("SUPER SECRET BUTTON",function()
        return "You dont need a discription you already know what it does"
    end,
    function()
        SuperSecretFolder:ClearAllChildren()
        local random = listfiles("Music")
        local NotSound = Create("Sound",{Parent = SuperSecretFolder,Looped = false,Volume = math.random(1,5),SoundId = getsynasset(random[math.random(1,#random)])})
        NotSound:Play()
    end)
end
