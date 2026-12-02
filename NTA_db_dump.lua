--[[
  NTA DB DUMP
  Cari ModuleScript / closure yang berisi daftar jawaban + poin rarity (1/2/3).
  Output bisa langsung di-copy ke sini.
]]

local Players = game:GetService("Players")
local PG = Players.LocalPlayer:WaitForChild("PlayerGui")
local RS = game:GetService("ReplicatedStorage")

local Gui = Instance.new("ScreenGui", PG)
Gui.Name = "NTA_DBDump"
Gui.DisplayOrder = 999
Gui.ResetOnSpawn = false
local F = Instance.new("Frame", Gui)
F.Size = UDim2.new(0, 440, 0, 460)
F.Position = UDim2.new(0, 20, 0, 80)
F.BackgroundColor3 = Color3.fromRGB(14,16,26)
F.Active = true
F.Draggable = true
Instance.new("UICorner", F).CornerRadius = UDim.new(0,12)

local function btn(text,y,color)
    local b = Instance.new("TextButton", F)
    b.Size = UDim2.new(1,-24,0,30)
    b.Position = UDim2.new(0,12,0,y)
    b.BackgroundColor3 = color
    b.Text = text
    b.TextColor3 = Color3.new(1,1,1)
    b.Font = Enum.Font.GothamBold
    b.TextSize = 11
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,6)
    b.Parent = F
    return b
end

local scanBtn  = btn("SCAN MODULES", 38, Color3.fromRGB(45,100,180))
local dumpBtn  = btn("DUMP TABLE", 74, Color3.fromRGB(40,150,85))
local fileBtn  = btn("SAVE DB.txt", 110, Color3.fromRGB(160,110,40))
local copyBtn  = btn("COPY", 146, Color3.fromRGB(70,80,120))

local out = Instance.new("TextLabel", F)
out.Size = UDim2.new(1,-24,0,270)
out.Position = UDim2.new(0,12,0,184)
out.BackgroundColor3 = Color3.fromRGB(8,10,17)
out.TextColor3 = Color3.fromRGB(150,230,170)
out.Font = Enum.Font.Gotham
out.TextSize = 9
out.TextWrapped = true
out.TextYAlignment = Enum.TextYAlignment.Top
Instance.new("UICorner", out).CornerRadius = UDim.new(0,6)
out.Parent = F

local lines = {}
local function log(s)
    s = tostring(s)
    lines[#lines+1] = s
    if #lines > 300 then table.remove(lines,1) end
    out.Text = table.concat(lines,"\n")
    print("[NTA-DB] "..s)
end

local found = {}
local modules = {}

local function esc(s)
    return tostring(s):gsub("\\","\\\\"):gsub('"','\\"'):gsub("\n","\\n")
end

local function isAnswerish(t, depth)
    if type(t) ~= "table" or depth > 3 then return false end
    local strings, numbers = 0, 0
    for k,v in pairs(t) do
        if type(v)=="string" then strings=strings+1 end
        if type(v)=="number" then numbers=numbers+1 end
        if type(k)=="string" and type(v)=="table" then return true end
    end
    return strings >= 4 and (numbers > 0 or strings >= 8)
end

local function dumpTable(t, name, depth, seen)
    if type(t) ~= "table" or depth > 4 then return end
    if seen[t] then return end
    seen[t] = true
    local keys = {}
    for k in pairs(t) do keys[#keys+1] = k end
    table.sort(keys, function(a,b) return tostring(a) < tostring(b) end)
    for _,k in ipairs(keys) do
        local v = t[k]
        local keyStr = type(k)=="number" and ("["..tostring(k).."]") or ("[\""..esc(k).."\"]")
        if type(v)=="table" then
            log(name..keyStr.." = {")
            dumpTable(v, name.."  ", depth+1, seen)
            log(name.."}")
        elseif type(v)=="string" then
            log(name..keyStr.." = \""..esc(v).."\"")
        elseif type(v)=="number" then
            log(name..keyStr.." = "..tostring(v))
        elseif type(v)=="boolean" then
            log(name..keyStr.." = "..tostring(v))
        end
    end
end

scanBtn.MouseButton1Click:Connect(function()
    lines={} out.Text=""
    modules={}
    pcall(function()
        for _,o in ipairs(game:GetDescendants()) do
            if o:IsA("ModuleScript") then modules[#modules+1]=o end
        end
    end)
    log("ModuleScript ketemu: "..#modules)
    for i,m in ipairs(modules) do
        local ok, res = pcall(function() return require(m) end)
        if ok and isAnswerish(res,0) then
            found[#found+1] = {name=m:GetFullName(), data=res}
            log("MATCH "..i.." "..m:GetFullName())
        end
    end
    if getloadedmodules then
        pcall(function()
            local lm = getloadedmodules() or {}
            for inst, res in pairs(lm) do
                if isAnswerish(res,0) then
                    local nm = "loaded:"..tostring(inst)
                    found[#found+1] = {name=nm, data=res}
                    log("MATCH loaded "..nm)
                end
            end
        end)
    end
    log("Tabel cocok: "..#found)
end)

dumpBtn.MouseButton1Click:Connect(function()
    lines={} out.Text=""
    if #found==0 then log("Belum ada hasil. Klik SCAN MODULES dulu.") return end
    for i,e in ipairs(found) do
        log("===== "..e.name.." =====")
        dumpTable(e.data, "", 0, {})
    end
    log("DONE "..#found.." tabel")
end)

fileBtn.MouseButton1Click:Connect(function()
    local ok,err = pcall(function() writefile("NTA_game_db.txt", table.concat(lines,"\n")) end)
    log(ok and "Tersimpan NTA_game_db.txt" or ("writefile gagal: "..tostring(err)))
end)

copyBtn.MouseButton1Click:Connect(function()
    pcall(function() setclipboard(table.concat(lines,"\n")) end)
    log("tersalin")
end)

log("Klik SCAN MODULES lalu DUMP TABLE.")
