--[[
  NTA REVEAL DUMP
  Ambil jawaban + poin (1/2/3) dari server lewat powerup Reveal / MegaReveal
  dan dari event WordAccepted saat jawaban diterima.
]]

local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local PG = Players.LocalPlayer:WaitForChild("PlayerGui")
local R = RS:WaitForChild("Remotes")

local Gui = Instance.new("ScreenGui", PG)
Gui.Name = "NTA_RevealDump"
Gui.DisplayOrder = 999
Gui.ResetOnSpawn = false
local F = Instance.new("Frame", Gui)
F.Size = UDim2.new(0, 440, 0, 470)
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

local useBtn  = btn("USE FREE ANSWER (Reveal)", 38, Color3.fromRGB(40,150,85))
local megaBtn = btn("USE MEGA REVEAL", 74, Color3.fromRGB(150,60,160))
local listenBtn = btn("ARM ALL LISTENER", 110, Color3.fromRGB(45,100,180))
local copyBtn = btn("COPY HASIL", 146, Color3.fromRGB(70,80,120))
local saveBtn = btn("SAVE reveal_db.txt", 182, Color3.fromRGB(160,110,40))

local out = Instance.new("TextLabel", F)
out.Size = UDim2.new(1,-24,0,250)
out.Position = UDim2.new(0,12,0,216)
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
    if #lines > 400 then table.remove(lines,1) end
    out.Text = table.concat(lines,"\n")
    print("[NTA-REVEAL] "..s)
end

local function fmt(v, d)
    d = d or 0
    if typeof(v)=="Instance" then return v.ClassName.." "..v:GetFullName() end
    if type(v)=="table" then
        if d>2 then return "table" end
        local t={}
        for k,x in pairs(v) do
            if #t<40 then t[#t+1]=tostring(k).."="..fmt(x,d+1) end
        end
        return "{"..table.concat(t,",").."}"
    end
    return tostring(v)
end

local function arm()
    for _,name in ipairs({"FreeAnswerResult","MegaRevealResult","WordAccepted","WordRejected",
                          "RoundAnswer","RoundUpdate","ActionResult","ShopMessage"}) do
        local r = R:FindFirstChild(name)
        if r and r:IsA("RemoteEvent") then
            pcall(function()
                r.OnClientEvent:Connect(function(...)
                    log("IN "..name.." "..fmt({...}))
                end)
            end)
            log("ARMED "..name)
        end
    end
end
arm()

useBtn.MouseButton1Click:Connect(function()
    local f = R:FindFirstChild("UseFreeAnswer")
    if not f then log("UseFreeAnswer tidak ada") return end
    local ok,err = pcall(function() f:FireServer() end)
    log("USE FreeAnswer -> "..tostring(ok).." "..tostring(err))
end)

megaBtn.MouseButton1Click:Connect(function()
    local f = R:FindFirstChild("UseMegaReveal")
    if not f then log("UseMegaReveal tidak ada") return end
    local ok,err = pcall(function() f:FireServer() end)
    log("USE MegaReveal -> "..tostring(ok).." "..tostring(err))
end)

listenBtn.MouseButton1Click:Connect(function()
    log("Listener sudah aktif dari awal. Coba USE / jawab manual di game.")
end)

copyBtn.MouseButton1Click:Connect(function()
    pcall(function() setclipboard(table.concat(lines,"\n")) end)
    log("tersalin")
end)

saveBtn.MouseButton1Click:Connect(function()
    local ok,err = pcall(function() writefile("NTA_reveal_db.txt", table.concat(lines,"\n")) end)
    log(ok and "Tersimpan NTA_reveal_db.txt" or ("writefile gagal: "..tostring(err)))
end)

log("SIAP. Cara pakai:")
log("1. Masuk round, klik USE FREE ANSWER / MEGA REVEAL")
log("2. Atau jawab manual di game (poin 1/2/3 ke-log)")
log("3. COPY hasil, paste ke sini")
