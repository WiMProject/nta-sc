--[[
  NTA / ui.lua
  Pakai GlassUILibrary (https://github.com/i3wF/GlassUILibrary).
  Library eksternal, style "premium hub" kayak script orang lain.
]]

local LIB_URL = "https://raw.githubusercontent.com/i3wF/GlassUILibrary/main/source.lua"

local UI
local okLib, errLib = pcall(function()
    if game and game.HttpGet then
        UI = loadstring(game:HttpGet(LIB_URL, true))()
    elseif request then
        UI = loadstring(request({ Url = LIB_URL, Method = "GET" }).Body)()
    elseif http_request then
        UI = loadstring(http_request({ Url = LIB_URL, Method = "GET" }).Body)()
    end
end)

if not okLib or type(UI) ~= "table" or type(UI.New) ~= "function" then
    warn("[NTA] Gagal load GlassUI: " .. tostring(errLib))
    return
end

local Win = UI.New("NAME THEM ALL", "ULTIMATE  •  " .. #KEYS .. " categories  •  auto-submit")

-- =================== STATUS ===================
local function statusText(txt, color)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Size = UDim2.new(1, -28, 0, 24)
    l.Text = txt
    l.TextColor3 = color or Color3.fromRGB(200, 215, 255)
    l.Font = Enum.Font.GothamBold
    l.TextSize = 14
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.LayoutOrder = 0
    return l
end

local tabMain = Win:Tab("Main")
local secMain = tabMain:Section("STATUS")
local mainStatus = statusText("STANDBY  •  pilih kategori")
mainStatus.Parent = tabMain.Frame

local secControl = tabMain:Section("CONTROL")
secControl:Button("DETECT CATEGORY", function()
    local k = detect()
    if k then
        setCat(k)
        mainStatus.Text = "DETECTED  •  " .. k:upper()
        log("DETECT => " .. k)
    else
        mainStatus.Text = "DETECT  •  kategori belum terlihat"
        log("Kategori belum terdeteksi")
    end
end)

secControl:Button("START ANSWERS", function()
    State.on = true
    if toggleAuto then pcall(function() toggleAuto:Set(true) end) end
    run()
end)

secControl:Button("STOP", function()
    State.on = false
    State.running = false
    if toggleAuto then pcall(function() toggleAuto:Set(false) end) end
    log("STOP")
end)

local secSetting = tabMain:Section("SETTINGS")
local toggleAuto = secSetting:Toggle("AUTO SUBMIT", false, function(v)
    State.on = v
    log(v and "AUTO ON" or "AUTO OFF")
end)

local toggleAutoStart = secSetting:Toggle("AUTO START SAAT ROUND", Config.AutoStartOnRound, function(v)
    Config.AutoStartOnRound = v
    log("Auto-start " .. (v and "ON" or "OFF"))
end)

local toggleDup = secSetting:Toggle("SKIP DUPLICATE", Config.SkipDuplicates, function(v)
    Config.SkipDuplicates = v
    log("Skip-duplicate " .. (v and "ON" or "OFF"))
end)

secSetting:Slider("DELAY (detik)", 0.05, 0.50, State.delay, function(v)
    State.delay = v
end)

-- =================== CATEGORIES ===================
local tabCats = Win:Tab("Categories")
local secCats = tabCats:Section("PILIH KATEGORI  (" .. #KEYS .. ")")

local catNames = {}
for _, k in ipairs(KEYS) do
    catNames[#catNames + 1] = k:gsub("_", " "):upper() .. "  (" .. #DB[k] .. ")"
end

local catDropdown = secCats:Dropdown("CATEGORY", catNames, nil, function(v)
    if not v then return end
    local key = v:match("^([%w ]+)")
    key = key and key:gsub("%s+$", ""):lower():gsub(" ", "_") or nil
    -- cari key asli dari DB
    if not (key and DB[key]) then
        for _, k in ipairs(KEYS) do
            if v:find(k:gsub("_", " "):upper(), 1, true) then key = k break end
        end
    end
    if key and DB[key] then
        setCat(key)
        mainStatus.Text = "SELECTED  •  " .. key:upper()
        log("Selected: " .. key)
    end
end)

secCats:Button("DETECT & SELECT", function()
    local k = detect()
    if k then
        setCat(k)
        mainStatus.Text = "DETECTED  •  " .. k:upper()
        log("DETECT => " .. k)
    else
        log("Kategori belum terdeteksi")
    end
end)

-- =================== LOGS ===================
local tabLog = Win:Tab("Logs")
local secLog = tabLog:Section("LIVE LOG")

local logBox = Instance.new("TextLabel")
logBox.BackgroundColor3 = Color3.fromRGB(10, 12, 20)
logBox.BackgroundTransparency = 0.15
logBox.Size = UDim2.new(1, -28, 0, 240)
logBox.TextColor3 = Color3.fromRGB(150, 225, 175)
logBox.Font = Enum.Font.Gotham
logBox.TextSize = 13
logBox.TextWrapped = true
logBox.TextYAlignment = Enum.TextYAlignment.Top
logBox.TextXAlignment = Enum.TextXAlignment.Left
logBox.LayoutOrder = 0
logBox.Parent = tabLog.Frame

setLogSink(function(msg, all)
    if logBox and logBox.Parent then logBox.Text = table.concat(all, "\n") end
end)

secLog:Button("COPY LOG", function()
    pcall(function() setclipboard(table.concat(getLog(), "\n")) end)
    log("Log disalin")
end)

secLog:Button("INFO", function()
    local n = 0
    for _, v in pairs(DB) do n = n + #v end
    log(#KEYS .. " kategori · " .. n .. " jawaban")
end)

-- =================== PROGRESS ===================
setProgressSink(function(sent, total, cat)
    local pct = total > 0 and math.floor((sent / total) * 100) or 0
    mainStatus.Text = (cat or "-"):upper() .. "  •  " .. sent .. "/" .. total .. "  (" .. pct .. "%)"
end)

-- =================== AUTO LOOP ===================
task.spawn(function()
    while true do
        task.wait(0.8)
        if Config.AutoStartOnRound and State.on and not State.running and not State.cat then
            local k = detect()
            if k then
                setCat(k)
                mainStatus.Text = "ROUND  •  " .. k:upper()
                log("Round detected: " .. k)
                run()
            end
        end
        task.wait(0.2)
    end
end)

log("UI loaded (GlassUILibrary)")
