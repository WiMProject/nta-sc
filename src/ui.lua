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
-- WATERMARK: WIM HUB
-- ============================================================
local Watermark = nil
local function createWatermark(checkAlive, onClose)
    Watermark = Instance.new("ScreenGui")
    Watermark.Name = "WIM_HUB_Watermark"
    Watermark.DisplayOrder = 997
    Watermark.ResetOnSpawn = false
    pcall(function()
        local hui = typeof(gethui) == "function" and gethui() or nil
        Watermark.Parent = hui or Players.LocalPlayer:WaitForChild("PlayerGui")
    end)

    local box = Instance.new("Frame", Watermark)
    box.Size = UDim2.new(0, 154, 0, 42)
    box.Position = UDim2.new(0, 16, 1, -58)
    box.BackgroundColor3 = Color3.fromRGB(10, 12, 22)
    box.BackgroundTransparency = 0.25
    box.BorderSizePixel = 0
    box.Active = true
    box.Draggable = true
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 10)
    local st = Instance.new("UIStroke", box)
    st.Color = Color3.fromRGB(80, 150, 240)
    st.Thickness = 1
    st.Transparency = 0.35

    local accent = Instance.new("Frame", box)
    accent.Size = UDim2.new(0, 3, 0, 24)
    accent.Position = UDim2.new(0, 8, 0, 9)
    accent.BackgroundColor3 = Color3.fromRGB(70, 200, 255)
    Instance.new("UICorner", accent).CornerRadius = UDim.new(0, 2)

    local t = Instance.new("TextLabel", box)
    t.Size = UDim2.new(1, -24, 0, 20)
    t.Position = UDim2.new(0, 18, 0, 5)
    t.BackgroundTransparency = 1
    t.Text = "WIM HUB"
    t.TextColor3 = Color3.fromRGB(240, 246, 255)
    t.Font = Enum.Font.GothamBlack
    t.TextSize = 14
    t.TextXAlignment = Enum.TextXAlignment.Left

    local s = Instance.new("TextLabel", box)
    s.Size = UDim2.new(1, -24, 0, 14)
    s.Position = UDim2.new(0, 18, 0, 24)
    s.BackgroundTransparency = 1
    s.Text = "NTA ULTIMATE  •  v1.1.0"
    s.TextColor3 = Color3.fromRGB(140, 165, 205)
    s.Font = Enum.Font.Gotham
    s.TextSize = 9
    s.TextXAlignment = Enum.TextXAlignment.Left

    local xBtn = Instance.new("TextButton", box)
    xBtn.Size = UDim2.new(0, 18, 0, 18)
    xBtn.Position = UDim2.new(1, -22, 0, 4)
    xBtn.BackgroundColor3 = Color3.fromRGB(200, 65, 75)
    xBtn.Text = "×"
    xBtn.TextColor3 = Color3.new(1, 1, 1)
    xBtn.Font = Enum.Font.GothamBold
    xBtn.TextSize = 13
    Instance.new("UICorner", xBtn).CornerRadius = UDim.new(0, 6)
    xBtn.MouseButton1Click:Connect(function()
        if onClose then pcall(onClose) end
    end)

    task.spawn(function()
        while Watermark and Watermark.Parent do
            task.wait(1)
            if checkAlive and not checkAlive() then
                if Watermark.Parent then Watermark:Destroy() end
                break
            end
        end
    end)
    return Watermark
end

-- ============================================================
-- WINDUI
-- ============================================================
local builtWind = false
if isWind then
    local okBuild, errBuild = pcall(function()
    local LocalPlayer = Players.LocalPlayer
    local Window = UI:CreateWindow({
        Title = "WIM HUB  |  NAME THEM ALL",
        Folder = "WIM_HUB",
        Icon = "solar:crown-bold",
        NewElements = true,
        HideSearchBar = false,
        OpenButton = {
            Title = "WIM HUB",
            CornerRadius = UDim.new(1, 0),
            StrokeThickness = 2,
            Enabled = true,
            Draggable = true,
            OnlyMobile = false,
            Scale = 0.58,
            Color = ColorSequence.new(Color3.fromHex("#46C8FF"), Color3.fromHex("#9B69FF"))
        },
        Topbar = { Height = 44, ButtonsType = "Mac" }
    })

    pcall(function()
        Window:Tag({ Title = "v1.1.0", Icon = "github", Color = Color3.fromHex("#1c1c1c"), Border = true })
    end)

    local function doUnload()
        shutdown()
        pcall(function() Window:Destroy() end)
        if Watermark and Watermark.Parent then Watermark:Destroy() end
    end

    createWatermark(function()
        local ok, alive = pcall(function()
            return Window.Gui ~= nil and Window.Gui.Parent ~= nil
        end)
        return ok and alive
    end, doUnload)

    -- bungkus tiap elemen: kalau satu gagal, yang lain tetap dibuat
    local function E(fn, name)
        local ok, err = pcall(fn)
        if not ok then warn("[NTA] elemen " .. tostring(name) .. " gagal: " .. tostring(err)) end
        return ok
    end

    local statusPara = nil
    local function setStatus(txt)
        statusText = txt
        if statusPara then pcall(function() statusPara:Set({ Desc = txt }) end) end
    end

    -- ================= MAIN =================
    local MainTab = Window:Tab({ Title = "Main", Icon = "solar:home-2-bold" })
    statusPara = MainTab:Paragraph({
        Title = "STATUS",
        Desc = statusText,
        Icon = "solar:activity-bold"
    })

    local ctrl = MainTab:Section({ Title = "CONTROL", Box = true, Opened = true })

    ctrl:Button({
        Title = "DETECT CATEGORY",
        Desc = "Baca kategori round aktif",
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

    ctrl:Button({
        Title = "START ANSWERS",
        Desc = "Kirim semua jawaban kategori terpilih",
        Icon = "solar:play-bold",
        Callback = function() State.on = true run() end
    })

    ctrl:Button({
        Title = "STOP",
        Desc = "Hentikan autoplay + pengiriman",
        Icon = "solar:stop-bold",
        Callback = function() State.on = false State.running = false setStatus("STOPPED") end
    })

    ctrl:Button({
        Title = "RETRY FAILED",
        Desc = "Kirim ulang jawaban yang gagal (delay lebih lama)",
        Icon = "solar:refresh-circle-bold",
        Callback = function() retryFailed(2) end
    })

    ctrl:Button({
        Title = "REVEAL + LEARN",
        Desc = "Pakai powerup Reveal, catat jawaban & poin 1-3",
        Icon = "solar:lightbulb-bold",
        Callback = function()
            pcall(function()
                local r = RS:FindFirstChild("Remotes")
                if r then
                    local f = r:FindFirstChild("UseFreeAnswer")
                    if f then f:FireServer() end
                end
            end)
        end
    })

    ctrl:Button({
        Title = "UNLOAD SCRIPT",
        Desc = "Matikan script + hapus UI & watermark",
        Icon = "solar:power-bold",
        Color = Color3.fromHex("#e34850"),
        Callback = function() doUnload() end
    })

    local quick = MainTab:Section({ Title = "QUICK TOGGLE", Box = true, Opened = true })
    quick:Toggle({
        Title = "AUTO SUBMIT",
        Desc = "Aktifkan pengiriman otomatis",
        Value = State.on,
        Callback = function(v) State.on = v end
    })
    quick:Toggle({
        Title = "AUTOPLAY TIAP ROUND",
        Desc = "Deteksi & kirim otomatis tiap round baru",
        Value = Config.AutoStartOnRound,
        Callback = function(v) Config.AutoStartOnRound = v end
    })

    -- ================= CATEGORIES =================
    local CatsTab = Window:Tab({ Title = "Categories", Icon = "solar:layers-bold" })
    local displayToKey = {}
    local catValues = {}
    for _, k in ipairs(KEYS) do
        local display = k:gsub("_", " "):upper() .. "  (" .. #DB[k] .. ")"
        displayToKey[display] = k
        catValues[#catValues + 1] = display
    end

    CatsTab:Paragraph({
        Title = "KATEGORI",
        Desc = #KEYS .. " kategori · " .. totalAnswers .. " jawaban tersedia",
        Icon = "solar:library-bold"
    })

    CatsTab:Dropdown({
        Title = "PILIH KATEGORI",
        Desc = "Cari atau pilih kategori",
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

    -- ================= SETTINGS =================
    local SetTab = Window:Tab({ Title = "Settings", Icon = "solar:settings-bold" })
    local setSec = SetTab:Section({ Title = "PENGIRIMAN", Box = true, Opened = true })

    setSec:Slider({
        Title = "DELAY",
        Desc = "Jeda antar jawaban (0.05 – 0.50 detik)",
        Step = 1,
        Value = { Min = 5, Max = 50, Default = math.floor(State.delay * 100 + 0.5) },
        Callback = function(v) State.delay = v / 100 end
    })

    setSec:Slider({
        Title = "MAX ANSWERS",
        Desc = "Batas jawaban per round (0 = tanpa batas)",
        Step = 10,
        Value = { Min = 0, Max = 300, Default = Config.MaxAnswers },
        Callback = function(v) Config.MaxAnswers = v end
    })

    setSec:Toggle({
        Title = "SKIP DUPLICATE",
        Desc = "Lewati jawaban yang sudah dikirim di sesi ini",
        Value = Config.SkipDuplicates,
        Callback = function(v) Config.SkipDuplicates = v end
    })

    setSec:Toggle({
        Title = "AUTO START SAAT ROUND",
        Desc = "Mulai otomatis begitu kategori round terbaca",
        Value = Config.AutoStartOnRound,
        Callback = function(v) Config.AutoStartOnRound = v end
    })

    setSec:Button({
        Title = "RESET SESSION",
        Desc = "Hapus daftar jawaban yang sudah dikirim",
        Icon = "solar:refresh-bold",
        Callback = function()
            State.seen = {}
            State.sent = 0
            setStatus("SESSION RESET")
            UI:Notify({ Title = "RESET", Content = "Session dibersihkan", Duration = 2 })
        end
    })

    -- ================= MOVEMENT =================
    local MoveTab = Window:Tab({ Title = "Movement", Icon = "solar:person-standing-bold" })
    local moveSec = MoveTab:Section({ Title = "KARAKTER", Box = true, Opened = true })
    local M = getMove()

    moveSec:Slider({
        Title = "WALK SPEED",
        Desc = "Kecepatan jalan (default 16)",
        Step = 1,
        Value = { Min = 10, Max = 200, Default = 16 },
        Callback = function(v) M.WalkSpeed = v end
    })
    moveSec:Slider({
        Title = "JUMP POWER",
        Desc = "Ketinggian lompat (default 50)",
        Step = 1,
        Value = { Min = 10, Max = 200, Default = 50 },
        Callback = function(v) M.JumpPower = v end
    })
    moveSec:Slider({
        Title = "FLY SPEED",
        Desc = "Kecepatan terbang (default 60)",
        Step = 1,
        Value = { Min = 20, Max = 200, Default = 60 },
        Callback = function(v) M.FlySpeed = v end
    })

    moveSec:Toggle({
        Title = "INFINITE JUMP",
        Desc = "Lompat terus tanpa berhenti (tahan Space)",
        Value = M.InfJump,
        Callback = function(v) M.InfJump = v end
    })
    moveSec:Toggle({
        Title = "FLY",
        Desc = "Terbang: Space naik, Ctrl/C turun",
        Value = M.Fly,
        Callback = function(v) setFly(v) end
    })
    moveSec:Toggle({
        Title = "NOCLIP",
        Desc = "Tembus dinding & lantai",
        Value = M.Noclip,
        Callback = function(v) setNoclip(v) end
    })

    moveSec:Button({
        Title = "RESET MOVEMENT",
        Desc = "Kembalikan speed/jump + matikan fly & noclip",
        Icon = "solar:refresh-bold",
        Callback = function()
            resetMovement()
            UI:Notify({ Title = "MOVEMENT", Content = "Direset ke default", Duration = 2 })
        end
    })

    -- ================= INFO =================
    local InfoTab = Window:Tab({ Title = "Info", Icon = "solar:user-circle-bold" })
    local infoPara = nil
    local function buildInfo()
        local ex = "?"
        pcall(function()
            if identifyexecutor then ex = identifyexecutor()
            elseif getexecutorname then ex = getexecutorname() end
        end)
        local ping = "?"
        pcall(function() ping = math.floor(game:GetService("Stats").Network.ServerStatsItem["Data Ping"]:GetValue()) .. " ms" end)
        local job = game.JobId ~= "" and game.JobId or "-"
        local accAge = "?"
        pcall(function() accAge = tostring(LocalPlayer.AccountAge) .. " hari" end)
        return table.concat({
            "Player      : " .. LocalPlayer.Name,
            "Display     : " .. LocalPlayer.DisplayName,
            "UserId      : " .. tostring(LocalPlayer.UserId),
            "AccountAge  : " .. accAge,
            "",
            "Room / JobId: " .. job,
            "PlaceId     : " .. tostring(game.PlaceId),
            "Ping        : " .. ping,
            "Executor    : " .. tostring(ex),
            "",
            "Kategori    : " .. #KEYS,
            "Jawaban     : " .. totalAnswers,
            "Terkirim    : " .. State.sent .. "/" .. State.total,
            "Version     : 1.1.0"
        }, "\n")
    end

    infoPara = InfoTab:Paragraph({ Title = "SESSION INFO", Desc = buildInfo(), Icon = "solar:id-card-bold" })
    InfoTab:Button({
        Title = "REFRESH INFO",
        Desc = "Perbarui data player, room, ping",
        Icon = "solar:refresh-circle-bold",
        Callback = function()
            pcall(function() infoPara:Set({ Desc = buildInfo() }) end)
            UI:Notify({ Title = "INFO", Content = "Data diperbarui", Duration = 2 })
        end
    })
    InfoTab:Button({
        Title = "COPY USER ID",
        Desc = "Salin UserId ke clipboard",
        Icon = "solar:copy-bold",
        Callback = function()
            pcall(function() setclipboard(tostring(LocalPlayer.UserId)) end)
            UI:Notify({ Title = "COPY", Content = "UserId tersalin", Duration = 2 })
        end
    })
    InfoTab:Button({
        Title = "COPY ROOM ID",
        Desc = "Salin JobId (nomor server/room)",
        Icon = "solar:copy-bold",
        Callback = function()
            pcall(function() setclipboard(game.JobId) end)
            UI:Notify({ Title = "COPY", Content = "JobId tersalin", Duration = 2 })
        end
    })

    -- ================= LOGS =================
    local LogTab = Window:Tab({ Title = "Logs", Icon = "solar:file-text-bold" })
    LogTab:Paragraph({ Title = "CATATAN", Desc = "Log lengkap juga tampil di console executor." })
    LogTab:Button({
        Title = "COPY LOG",
        Icon = "solar:copy-bold",
        Callback = function()
            pcall(function() setclipboard(table.concat(getLog(), "\n")) end)
            UI:Notify({ Title = "LOG", Content = "Tersalin ke clipboard", Duration = 2 })
        end
    })
    LogTab:Button({
        Title = "EXPORT RARITY",
        Desc = "Salin tabel word -> poin (1/2/3) ke clipboard",
        Icon = "solar:database-bold",
        Callback = function()
            local _, n = getRarity()
            pcall(function() setclipboard(dumpRarity()) end)
            UI:Notify({ Title = "RARITY", Content = n .. " jawaban tersalin", Duration = 3 })
        end
    })
    LogTab:Button({
        Title = "CLEAR LOG",
        Icon = "solar:trash-bin-trash-bold",
        Callback = function() logLines = {} end
    })

    local notifyCooldown = {}
    local function notifyOnce(key, msg)
        local now = os and os.time and os.time() or tick()
        if notifyCooldown[key] and now - notifyCooldown[key] < 6 then return end
        notifyCooldown[key] = now
        pcall(function() UI:Notify({ Title = "NTA", Content = msg, Duration = 2 }) end)
    end

    setLogSink(function(msg, all)
        if msg:find("AUTOPLAY") then notifyOnce("autoplay", msg)
        elseif msg:find("DETECT =>") then notifyOnce("detect", msg)
        elseif msg:find("SELESAI") then notifyOnce("selesai", msg) end
    end)

    setProgressSink(function(sent, total, cat)
        local pct = total > 0 and math.floor((sent / total) * 100) or 0
        setStatus((cat or "-"):upper() .. "  •  " .. sent .. "/" .. total .. "  (" .. pct .. "%)")
        pcall(function() infoPara:Set({ Desc = buildInfo() }) end)
    end)

    setCatSink(function(k) setStatus("CATEGORY  •  " .. k:upper()) end)

    pcall(function() if MainTab.Select then MainTab:Select() end end)
    pcall(function() if Window.SelectTab then Window:SelectTab(MainTab) end end)

    log("WindUI aktif. " .. #KEYS .. " kategori · " .. totalAnswers .. " jawaban.")
    builtWind = true
    end)
    if not okBuild or not builtWind then
        warn("[NTA] WindUI build gagal: " .. tostring(errBuild) .. " | pakai GlassUI")
        isWind = false
        UI = type(GlassUI) == "table" and GlassUI or UI
    else
        return
    end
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
sec:Button("UNLOAD SCRIPT", function()
    shutdown()
    pcall(function() Window:Destroy() end)
    if Watermark and Watermark.Parent then Watermark:Destroy() end
end)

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

local function doUnloadGlass()
    shutdown()
    pcall(function() Window:Destroy() end)
    if Watermark and Watermark.Parent then Watermark:Destroy() end
end

createWatermark(function()
    local ok, alive = pcall(function() return Window.Gui ~= nil and Window.Gui.Parent ~= nil end)
    return ok and alive
end, doUnloadGlass)

log("GlassUI fallback aktif.")
