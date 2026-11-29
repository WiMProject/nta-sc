--[[
  NTA / ui.lua
  UI menggunakan GlassUILibrary yang di-embed di build (tanpa HttpGet runtime).
  Semua komponen: button, toggle, slider, dropdown, status, log.
]]

local UI = GlassUI

if type(UI) ~= "table" or type(UI.New) ~= "function" then
    warn("[NTA] GlassUI tidak tersedia, UI tidak dibuat.")
    return
end

local totalAnswers = 0
for _, v in pairs(DB) do totalAnswers = totalAnswers + #v end

local Win = UI.New("NAME THEM ALL", "ULTIMATE  •  " .. #KEYS .. " categories  •  " .. totalAnswers .. " answers")

local toggleAuto = nil
local statusLbl = nil
local logBox = nil

local function setStatus(text)
    if statusLbl and statusLbl.Parent then statusLbl.Text = text end
end

-- ================== TAB: MAIN ==================
local tabMain = Win:Tab("Main")

statusLbl = Instance.new("TextLabel")
statusLbl.BackgroundTransparency = 1
statusLbl.Size = UDim2.new(1, -28, 0, 26)
statusLbl.Text = "STANDBY  •  pilih kategori"
statusLbl.TextColor3 = Color3.fromRGB(210, 225, 255)
statusLbl.Font = Enum.Font.GothamBold
statusLbl.TextSize = 15
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.LayoutOrder = 0
statusLbl.Parent = tabMain.Frame

local secMain = tabMain:Section("CONTROL")

secMain:Button("DETECT CATEGORY", function()
    local k = detect()
    if k then
        setCat(k)
        setStatus("DETECTED  •  " .. k:upper())
        log("DETECT => " .. k)
    else
        setStatus("DETECT  •  kategori belum terlihat")
        log("Kategori belum terdeteksi")
    end
end)

secMain:Button("START ANSWERS", function()
    State.on = true
    if toggleAuto then pcall(function() toggleAuto:Set(true) end) end
    run()
end)

secMain:Button("STOP", function()
    State.on = false
    State.running = false
    if toggleAuto then pcall(function() toggleAuto:Set(false) end) end
    setStatus("STOPPED")
    log("STOP")
end)

local secCfg = tabMain:Section("CONFIG")

toggleAuto = secCfg:Toggle("AUTO SUBMIT", false, function(v)
    State.on = v
    log(v and "AUTO ON" or "AUTO OFF")
end)

secCfg:Toggle("AUTO START SAAT ROUND", Config.AutoStartOnRound, function(v)
    Config.AutoStartOnRound = v
    log("Auto-start " .. (v and "ON" or "OFF"))
end)

secCfg:Toggle("SKIP DUPLICATE", Config.SkipDuplicates, function(v)
    Config.SkipDuplicates = v
    log("Skip-duplicate " .. (v and "ON" or "OFF"))
end)

-- Dropdown delay (slider library tidak stabil di executor mobile)
local delayOptions = { "0.05s", "0.08s", "0.10s", "0.15s", "0.25s", "0.40s", "0.50s" }
local delayMap = { ["0.05s"]=0.05, ["0.08s"]=0.08, ["0.10s"]=0.10,
                   ["0.15s"]=0.15, ["0.25s"]=0.25, ["0.40s"]=0.40, ["0.50s"]=0.50 }
secCfg:Dropdown("DELAY", delayOptions, string.format("%.2fs", State.delay), function(v)
    local nd = delayMap[v]
    if nd then
        State.delay = nd
        log("Delay " .. string.format("%.2f", nd) .. "s")
    end
end)

-- ================== TAB: CATEGORIES ==================
local tabCats = Win:Tab("Categories")
local secCats = tabCats:Section("PILIH KATEGORI  (" .. #KEYS .. ")")

local displayToKey = {}
local catNames = {}
for _, k in ipairs(KEYS) do
    local display = k:gsub("_", " "):upper() .. "  (" .. #DB[k] .. ")"
    displayToKey[display] = k
    catNames[#catNames + 1] = display
end

secCats:Dropdown("CATEGORY", catNames, nil, function(v)
    local key = type(v) == "string" and displayToKey[v] or nil
    if key and DB[key] then
        setCat(key)
        setStatus("SELECTED  •  " .. key:upper())
        log("Selected: " .. key .. " (" .. #DB[key] .. " jawaban)")
    else
        log("Kategori tidak dikenal: " .. tostring(v))
    end
end)

secCats:Button("DETECT & SELECT", function()
    local k = detect()
    if k then
        setCat(k)
        setStatus("DETECTED  •  " .. k:upper())
        log("DETECT => " .. k)
    else
        log("Kategori belum terdeteksi")
    end
end)

-- ================== TAB: LOGS ==================
local tabLog = Win:Tab("Logs")

logBox = Instance.new("TextLabel")
logBox.BackgroundColor3 = Color3.fromRGB(8, 10, 18)
logBox.BackgroundTransparency = 0.1
logBox.Size = UDim2.new(1, -28, 0, 250)
logBox.Text = "Belum ada log."
logBox.TextColor3 = Color3.fromRGB(150, 225, 175)
logBox.Font = Enum.Font.Gotham
logBox.TextSize = 13
logBox.TextWrapped = true
logBox.TextYAlignment = Enum.TextYAlignment.Top
logBox.TextXAlignment = Enum.TextXAlignment.Left
logBox.LayoutOrder = 0
Instance.new("UICorner", logBox).CornerRadius = UDim.new(0, 12)
logBox.Parent = tabLog.Frame

local secLog = tabLog:Section("LOG TOOLS")

secLog:Button("COPY LOG", function()
    pcall(function() setclipboard(table.concat(getLog(), "\n")) end)
    log("Log disalin ke clipboard")
end)

secLog:Button("INFO", function()
    log(#KEYS .. " kategori · " .. totalAnswers .. " jawaban · delay " .. string.format("%.2f", State.delay))
end)

secLog:Button("CLEAR LOG", function()
    logLines = {}
    if logBox and logBox.Parent then logBox.Text = "" end
    print("[NTA] log cleared")
end)

-- ================== SINKS ==================
setLogSink(function(msg, all)
    if logBox and logBox.Parent then logBox.Text = table.concat(all, "\n") end
end)

setProgressSink(function(sent, total, cat)
    local pct = total > 0 and math.floor((sent / total) * 100) or 0
    setStatus((cat or "-"):upper() .. "  •  " .. sent .. "/" .. total .. "  (" .. pct .. "%)")
end)

-- ================== AUTO LOOP ==================
task.spawn(function()
    while Win.Gui and Win.Gui.Parent do
        task.wait(0.8)
        if Config.AutoStartOnRound and State.on and not State.running and not State.cat then
            local k = detect()
            if k then
                setCat(k)
                setStatus("ROUND  •  " .. k:upper())
                log("Round detected: " .. k)
                run()
            end
        end
    end
end)

setStatus("READY  •  " .. #KEYS .. " kategori")
log("NTA UI siap. Pilih kategori atau DETECT, lalu START.")
