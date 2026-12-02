--[[ NTA Troll Probe v3 - cek ownership & remote admin ]]
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local PG = Players.LocalPlayer:WaitForChild("PlayerGui")
local R = RS:WaitForChild("Remotes")

local Gui = Instance.new("ScreenGui", PG)
Gui.Name = "NTA_TrollProbe3"
Gui.DisplayOrder = 999
Gui.ResetOnSpawn = false
local F = Instance.new("Frame", Gui)
F.Size = UDim2.new(0, 420, 0, 440)
F.Position = UDim2.new(0, 20, 0, 90)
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

local ownBtn = btn("CEK OWNERSHIP", 38, Color3.fromRGB(45,100,180))
local adminBtn = btn("TEST ADMIN REMOTES", 74, Color3.fromRGB(170,110,40))
local trollBtn = btn("TEST TROLL ARGS", 110, Color3.fromRGB(150,60,60))
local copyBtn = btn("COPY", 146, Color3.fromRGB(70,80,120))

local out = Instance.new("TextLabel", F)
out.Size = UDim2.new(1,-24,0,250)
out.Position = UDim2.new(0,12,0,184)
out.BackgroundColor3 = Color3.fromRGB(8,10,17)
out.TextColor3 = Color3.fromRGB(150,230,170)
out.Font = Enum.Font.Gotham
out.TextSize = 9
out.TextWrapped = true
out.TextYAlignment = Enum.TextYAlignment.Top
Instance.new("UICorner", out).CornerRadius = UDim.new(0,6)
out.Parent = F

local lines={}
local function log(s)
    s=tostring(s)
    lines[#lines+1]=s
    if #lines>140 then table.remove(lines,1) end
    out.Text=table.concat(lines,"\n")
    print("[NTA-P3] "..s)
end

local function fmt(...)
    local t={...} local p={}
    for i,v in ipairs(t) do p[i]=tostring(v) end
    return "{"..table.concat(p,",").."}"
end

-- pasang listener balasan server
pcall(function()
    for _,name in ipairs({"ShopMessage","ActionResult","TrollEvent","MoneyUpdate","ShopOwnershipUpdate","RankUp"}) do
        local r=R:FindFirstChild(name)
        if r and r:IsA("RemoteEvent") then
            r.OnClientEvent:Connect(function(...)
                log("IN "..name.." "..fmt(...))
            end)
        end
    end
end)

ownBtn.MouseButton1Click:Connect(function()
    lines={} out.Text=""
    log("== GetGamepassOwnership ==")
    local f=R:FindFirstChild("GetGamepassOwnership")
    if f and f:IsA("RemoteFunction") then
        local ok,res=pcall(function() return f:InvokeServer() end)
        log("ok="..tostring(ok).." res="..tostring(res))
        if type(res)=="table" then for k,v in pairs(res) do log("  "..tostring(k).." = "..tostring(v)) end end
    else log("tidak ada") end

    log("== GetInventoryData ==")
    local g=R:FindFirstChild("GetInventoryData")
    if g and g:IsA("RemoteFunction") then
        local ok,res=pcall(function() return g:InvokeServer() end)
        log("ok="..tostring(ok).." res="..tostring(res))
        if type(res)=="table" then for k,v in pairs(res) do log("  "..tostring(k).." = "..tostring(v)) end end
    else log("tidak ada") end
end)

local ai=1
local adminCalls={
    {"AdminGive"},{"AdminGive","jumpscare"},{"AdminGive","nuke"},
    {"AdminGiveAllChairs"},{"AdminReset"},{"AdminSetOwnerTag","WIM"}
}
adminBtn.MouseButton1Click:Connect(function()
    local args=adminCalls[((ai-1)%#adminCalls)+1]
    local f=R:FindFirstChild(tostring(args[1]))
    if f then
        local rest={}
        for i=2,#args do rest[i-1]=args[i] end
        local ok,err=pcall(function() f:FireServer(unpack(rest)) end)
        log("ADMIN "..fmt(unpack(args)).." -> "..tostring(ok).." "..tostring(err))
    else log("tidak ada: "..tostring(args[1])) end
    ai=ai+1
end)

local ti=1
local trollCalls={
    {"jumpscare"},{"Jumpscare"},{"jump"},{"nuke"},{"Nuke"},
    {"jumpscare",true},{"nuke",true},{"jumpscare","all"},{"nuke","all"},
    {"JumpscareAll"},{"NukeAll"},{"troll","jumpscare"},{"troll","nuke"},
    {"jumpscare",Players.LocalPlayer},{"nuke",Players.LocalPlayer}
}
trollBtn.MouseButton1Click:Connect(function()
    local args=trollCalls[((ti-1)%#trollCalls)+1]
    local ok,err=pcall(function() R.TrollEvent:FireServer(unpack(args)) end)
    log("TROLL "..fmt(unpack(args)).." -> "..tostring(ok).." "..tostring(err))
    ti=ti+1
end)

copyBtn.MouseButton1Click:Connect(function()
    pcall(function() setclipboard(table.concat(lines,"\n")) end)
    log("tersalin")
end)

log("Klik CEK OWNERSHIP dulu. Balasan server muncul di sini.")
