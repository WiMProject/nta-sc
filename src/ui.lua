--[[
  NTA / ui.lua
  UI memakai WindUI (https://github.com/Footagesus/WindUI).
  Fallback ke GlassUI (embedded) kalau WindUI gagal dimuat.
]]

local WIND_URL = "https://raw.githubusercontent.com/Footagesus/WindUI/main/dist/main.lua"

local UI, isWind = nil, false
local okWind, errWind = pcall(function()
    local src
    if game and game.HttpGet then
        src = game:HttpGet(WIND_URL, true)
    elseif request then
        src = request({ Url = WIND_URL, Method = "GET" }).Body
    elseif http_request then
        src = http_request({ Url = WIND_URL, Method = "GET" }).Body
    end
    if type(src) == "string" and #src > 1000 then
        UI = loadstring(src)()
    end
end)

if okWind and type(UI) == "table" and type(UI.CreateWindow) == "function" then
    isWind = true
else
    warn("[NTA] WindUI gagal: " .. tostring(errWind) .. " | fallback GlassUI")
    UI = type(GlassUI) == "table" and GlassUI or nil
end

if type(UI) ~= "table" then
    warn("[NTA] Tidak ada UI library yang tersedia.")
    return
end

local totalAnswers = 0
for _, v in pairs(DB) do totalAnswers = totalAnswers + #v end

local statusText = "READY  •  " .. #KEYS .. " kategori"

-- ============================================================
-- WINDUI
-- ============================================================
if isWind then
    local Window = UI:CreateWindow({
        Title = "NAME THEM ALL  |  ULTIMATE",
        Folder = "NTA_Ultimate",
        Icon = "solar:bot-bold",
        NewElements = true,
        HideSearchBar = false,
        OpenButton = {
            Title = "Open NTA Hub",
            CornerRadius = UDim.new(1, 0),
            Enabled = true,
            Draggable = true,
            OnlyMobile = false,
            Scale = 0.55,
            Color = ColorSequence.new(Color3.fromHex("#46C8FF"), Color3.fromHex("#9B69FF"))
        },
        Topbar = { Height = 44, ButtonsType = "Mac" }
    })

    local statusPara = nil
    local function setStatus(txt)
        statusText = txt
        if statusPara then
            pcall(function() statusPara:Set({ Desc = txt }) end)
        end
    end

    local MainTab = Window:Tab({ Title = "Main", Icon = "solar:home-2-bold" })
    statusPara = MainTab:Paragraph({
        Title = "STATUS",
        Desc = statusText,
        Icon = "solar:activity-bold"
    })

    MainTab:Button({
        Title = "DETECT CATEGORY",
        Desc = "Baca kategori round yang sedang aktif",
        Icon = "solar:scan-bold",
        Callback = function()
            local k = detect()
            if k then
                setCat(k)
                setStatus("DETECTED  •  " .. k:upper())
                UI:Notify({ Title = "DETECT", Content = k:upper(), Duration = 2 })
            else
                setStatus("DETECT  •  kategori belum terlihat")
            end
        end
    })

    MainTab:Button({
        Title = "START ANSWERS",
        Desc = "Kirim semua jawaban kategori terpilih",
        Icon = "solar:play-bold",
        Callback = function()
            State.on = true
            run()
        end
    })

    MainTab:Button({
        Title = "STOP",
        Desc = "Hentikan pengiriman",
        Icon = "solar:stop-bold",
        Callback = function()
            State.on = false
            State.running = false
            setStatus("STOPPED")
        end
    })

    local autoToggle = MainTab:Toggle({
        Title = "AUTO SUBMIT",
        Desc = "Nyalakan autoplay",
        Value = State.on,
        Callback = function(v) State.on = v end
    })

    MainTab:Toggle({
        Title = "AUTOPLAY TIAP ROUND",
        Desc = "Deteksi & kirim otomatis setiap round baru",
        Value = Config.AutoStartOnRound,
        Callback = function(v) Config.AutoStartOnRound = v end
    })

    MainTab:Toggle({
        Title = "SKIP DUPLICATE",
        Desc = "Lewati jawaban yang sudah dikirim",
        Value = Config.SkipDuplicates,
        Callback = function(v) Config.SkipDuplicates = v end
    })

    MainTab:Slider({
        Title = "DELAY",
        Desc = "Jeda antar jawaban (detik)",
        Step = 1,
        Value = { Min = 5, Max = 50, Default = math.floor(State.delay * 100 + 0.5) },
        Callback = function(v)
            State.delay = v / 100
        end
    })

    local CatsTab = Window:Tab({ Title = "Categories", Icon = "solar:layers-bold" })
    local displayToKey = {}
    local catValues = {}
    for _, k in ipairs(KEYS) do
        local display = k:gsub("_", " "):upper() .. "  (" .. #DB[k] .. ")"
        displayToKey[display] = k
        catValues[#catValues + 1] = display
    end

    CatsTab:Dropdown({
        Title = "CATEGORY",
        Desc = #KEYS .. " kategori tersedia",
        Values = catValues,
        Callback = function(opt)
            local key = nil
            if type(opt) == "string" then key = displayToKey[opt]
            elseif type(opt) == "table" then key = displayToKey[opt.Title] end
            if key and DB[key] then
                setCat(key)
                setStatus("SELECTED  •  " .. key:upper())
            end
        end
    })

    CatsTab:Button({
        Title = "DETECT & SELECT",
        Icon = "solar:scan-bold",
        Callback = function()
            local k = detect()
            if k then setCat(k) setStatus("SELECTED  •  " .. k:upper()) end
        end
    })

    local LogTab = Window:Tab({ Title = "Logs", Icon = "solar:file-text-bold" })
    LogTab:Paragraph({ Title = "INFO", Desc = "Log juga tampil di console executor (F9 / Flow)." })
    LogTab:Button({
        Title = "COPY LOG",
        Icon = "solar:copy-bold",
        Callback = function()
            pcall(function() setclipboard(table.concat(getLog(), "\n")) end)
            UI:Notify({ Title = "LOG", Content = "Tersalin ke clipboard", Duration = 2 })
        end
    })
    LogTab:Button({
        Title = "CLEAR LOG",
        Icon = "solar:trash-bin-trash-bold",
        Callback = function() logLines = {} end
    })

    setLogSink(function(msg, all)
        -- WindUI: pakai notify untuk event penting saja
        if msg:find("AUTOPLAY") or msg:find("DETECT") or msg:find("SELESAI") then
            pcall(function() UI:Notify({ Title = "NTA", Content = msg, Duration = 2 }) end)
        end
    end)

    setProgressSink(function(sent, total, cat)
        local pct = total > 0 and math.floor((sent / total) * 100) or 0
        setStatus((cat or "-"):upper() .. "  •  " .. sent .. "/" .. total .. "  (" .. pct .. "%)")
    end)

    setCatSink(function(k) setStatus("CATEGORY  •  " .. k:upper()) end)

    log("WindUI aktif. " .. #KEYS .. " kategori.")
    return
end

-- ============================================================
-- FALLBACK: GLASSUI
-- ============================================================
local Glass = UI
local Window = Glass.New("NAME THEM ALL", "ULTIMATE  •  " .. totalAnswers .. " answers")

local toggleAuto = nil
local statusLbl = nil
local logBox = nil

local function setStatus(txt)
    if statusLbl and statusLbl.Parent then statusLbl.Text = txt end
end

local MainTab = Window:Tab("Main")
statusLbl = Instance.new("TextLabel")
statusLbl.BackgroundTransparency = 1
statusLbl.Size = UDim2.new(1, -28, 0, 26)
statusLbl.Text = statusText
statusLbl.TextColor3 = Color3.fromRGB(210, 225, 255)
statusLbl.Font = Enum.Font.GothamBold
statusLbl.TextSize = 15
statusLbl.TextXAlignment = Enum.TextXAlignment.Left
statusLbl.LayoutOrder = 0
statusLbl.Parent = MainTab.Frame

local sec = MainTab:Section("CONTROL")
sec:Button("DETECT CATEGORY", function()
    local k = detect()
    if k then setCat(k) setStatus("DETECTED  •  " .. k:upper()) end
end)
sec:Button("START ANSWERS", function() State.on = true run() end)
sec:Button("STOP", function() State.on = false State.running = false setStatus("STOPPED") end)

local cfg = MainTab:Section("CONFIG")
toggleAuto = cfg:Toggle("AUTO SUBMIT", false, function(v) State.on = v end)
cfg:Toggle("AUTOPLAY TIAP ROUND", Config.AutoStartOnRound, function(v) Config.AutoStartOnRound = v end)
cfg:Toggle("SKIP DUPLICATE", Config.SkipDuplicates, function(v) Config.SkipDuplicates = v end)

local delayOptions = { "0.05s", "0.08s", "0.10s", "0.15s", "0.25s", "0.40s", "0.50s" }
local delayMap = { ["0.05s"] = 0.05, ["0.08s"] = 0.08, ["0.10s"] = 0.10,
    ["0.15s"] = 0.15, ["0.25s"] = 0.25, ["0.40s"] = 0.40, ["0.50s"] = 0.50 }
cfg:Dropdown("DELAY", delayOptions, string.format("%.2fs", State.delay), function(v)
    if delayMap[v] then State.delay = delayMap[v] end
end)

local CatsTab = Window:Tab("Categories")
local cSec = CatsTab:Section("PILIH KATEGORI")
local displayToKey = {}
local catNames = {}
for _, k in ipairs(KEYS) do
    local d = k:gsub("_", " "):upper() .. "  (" .. #DB[k] .. ")"
    displayToKey[d] = k
    catNames[#catNames + 1] = d
end
cSec:Dropdown("CATEGORY", catNames, nil, function(v)
    local k = type(v) == "string" and displayToKey[v] or nil
    if k then setCat(k) setStatus("SELECTED  •  " .. k:upper()) end
end)

local LogTab = Window:Tab("Logs")
logBox = Instance.new("TextLabel")
logBox.BackgroundTransparency = 0.9
logBox.Size = UDim2.new(1, -28, 0, 240)
logBox.TextColor3 = Color3.fromRGB(150, 225, 175)
logBox.Font = Enum.Font.Gotham
logBox.TextSize = 13
logBox.TextWrapped = true
logBox.TextYAlignment = Enum.TextYAlignment.Top
logBox.LayoutOrder = 0
logBox.Parent = LogTab.Frame
local lsec = LogTab:Section("LOG")
lsec:Button("COPY LOG", function() pcall(function() setclipboard(table.concat(getLog(), "\n")) end) end)
lsec:Button("CLEAR LOG", function() logLines = {} if logBox.Parent then logBox.Text = "" end end)

setLogSink(function(msg, all) if logBox and logBox.Parent then logBox.Text = table.concat(all, "\n") end end)
setProgressSink(function(sent, total, cat)
    local pct = total > 0 and math.floor((sent / total) * 100) or 0
    setStatus((cat or "-"):upper() .. "  •  " .. sent .. "/" .. total .. "  (" .. pct .. "%)")
end)
setCatSink(function(k) setStatus("CATEGORY  •  " .. k:upper()) end)

log("GlassUI fallback aktif.")
