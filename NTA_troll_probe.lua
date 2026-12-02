--[[ NTA Troll Probe - baca format remote tombol Jumpscare / Nuke ]]
local Players = game:GetService("Players")
local PG = Players.LocalPlayer:WaitForChild("PlayerGui")

local Gui = Instance.new("ScreenGui", PG)
Gui.Name = "NTA_TrollProbe"
Gui.DisplayOrder = 999
Gui.ResetOnSpawn = false
local F = Instance.new("Frame", Gui)
F.Size = UDim2.new(0, 400, 0, 420)
F.Position = UDim2.new(0, 20, 0, 100)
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

local dumpBtn = btn("DUMP TROLL BUTTONS", 38, Color3.fromRGB(45,100,180))
local fireBtn = btn("FIRE TrollEvent", 74, Color3.fromRGB(150,60,60))
local copyBtn = btn("COPY", 110, Color3.fromRGB(70,80,120))

local out = Instance.new("TextLabel", F)
out.Size = UDim2.new(1,-24,0,270)
out.Position = UDim2.new(0,12,0,148)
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
    if #lines > 120 then table.remove(lines,1) end
    out.Text = table.concat(lines,"\n")
    print("[NTA-TROLL] "..s)
end

local function dumpVal(v, d)
    if typeof(v)=="Instance" then return v.ClassName.." "..v:GetFullName() end
    if type(v)=="function" then
        local info pcall(function() info=debug.getinfo(v) end)
        return "fn@"..tostring(info and info.short_src or "?")
    end
    if type(v)=="table" then
        if d>1 then return "table" end
        local t={} for k,x in pairs(v) do if #t<10 then t[#t+1]=tostring(k).."="..dumpVal(x,d+1) end end
        return "table{"..table.concat(t,",").."}"
    end
    return type(v).." "..tostring(v)
end

local function inspect(btnInst)
    if not btnInst then log("button tidak ketemu") return end
    log("=== "..btnInst:GetFullName().." ===")
    local conns = {}
    pcall(function() conns = getconnections(btnInst.MouseButton1Click) or {} end)
    log("MouseButton1Click conns="..#conns)
    for i,c in ipairs(conns) do
        local fn = c.Function or c.fn or c[1]
        if fn then
            pcall(function()
                local info=debug.getinfo(fn)
                log("  fn src="..tostring(info.short_src).." line="..tostring(info.currentline))
            end)
            for u=1,30 do
                local ok,n,v = pcall(function() return debug.getupvalue(fn,u) end)
                if not ok or not n then break end
                log("  up["..u.."] "..tostring(n).." = "..dumpVal(v,0))
            end
            if getconstants then
                pcall(function()
                    for ci,cv in ipairs(getconstants(fn) or {}) do
                        if ci<=40 then log("  const["..ci.."] = "..dumpVal(cv,0)) end
                    end
                end)
            end
        end
    end
end

dumpBtn.MouseButton1Click:Connect(function()
    lines={} out.Text=""
    local bar = PG:FindFirstChild("TrollBarUI")
    local b1 = bar and bar:FindFirstChild("Bar")
    inspect(b1 and b1:FindFirstChild("Troll_jumpscare"))
    inspect(b1 and b1:FindFirstChild("Troll_nuke"))
    log("=== REMOTE ===")
    pcall(function()
        local r = game:GetService("ReplicatedStorage"):FindFirstChild("Remotes")
        if r then for _,o in ipairs(r:GetChildren()) do
            if o.Name:find("Troll") or o.Name:find("Report") then log(o.ClassName.." "..o:GetFullName()) end
        end end
    end)
    log("DONE")
end)

local trial = 1
local trials = {
    {"jumpscare"}, {"Jumpscare"}, {"nuke"}, {"Nuke"},
    {"jumpscare",true}, {"nuke",true}, {"jumpscare","all"}, {"nuke","all"},
    {"JumpscareAll"}, {"NukeAll"}, {"troll","jumpscare"}, {"troll","nuke"}
}
fireBtn.MouseButton1Click:Connect(function()
    local args = trials[((trial-1)%#trials)+1]
    local p={} for i,v in ipairs(args) do p[i]=tostring(v) end
    local ok,err = pcall(function()
        game:GetService("ReplicatedStorage").Remotes.TrollEvent:FireServer(unpack(args))
    end)
    log("FIRE {"..table.concat(p,",").."} -> "..tostring(ok).." "..tostring(err))
    trial = trial + 1
end)

copyBtn.MouseButton1Click:Connect(function()
    pcall(function() setclipboard(table.concat(lines,"\n")) end)
    log("tersalin")
end)

log("Klik DUMP, lalu COPY.")
