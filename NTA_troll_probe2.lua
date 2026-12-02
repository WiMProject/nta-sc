--[[ NTA Troll Probe v2 - curam semua signal tombol Jumpscare / Nuke ]]
local Players = game:GetService("Players")
local PG = Players.LocalPlayer:WaitForChild("PlayerGui")

local Gui = Instance.new("ScreenGui", PG)
Gui.Name = "NTA_TrollProbe2"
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

local dumpBtn = btn("DUMP SEMUA SIGNAL", 38, Color3.fromRGB(45,100,180))
local hookBtn = btn("ARM TrollEvent LOG", 74, Color3.fromRGB(160,100,40))
local copyBtn = btn("COPY", 110, Color3.fromRGB(70,80,120))

local out = Instance.new("TextLabel", F)
out.Size = UDim2.new(1,-24,0,290)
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
    if #lines > 160 then table.remove(lines,1) end
    out.Text = table.concat(lines,"\n")
    print("[NTA-TROLL2] "..s)
end

local SIGNALS = {"MouseButton1Click","MouseButton1Down","MouseButton1Up","TouchTap",
    "InputBegan","InputEnded","InputChanged","Activated","MouseEnter","MouseLeave","Focused","FocusLost"}

local function dumpVal(v,d)
    if typeof(v)=="Instance" then return v.ClassName.." "..v:GetFullName() end
    if type(v)=="function" then
        local info pcall(function() info=debug.getinfo(v) end)
        return "fn@"..tostring(info and info.short_src or "?")..":"..tostring(info and info.currentline or "?")
    end
    if type(v)=="table" then
        if d>1 then return "table" end
        local t={} for k,x in pairs(v) do if #t<12 then t[#t+1]=tostring(k).."="..dumpVal(x,d+1) end end
        return "table{"..table.concat(t,",").."}"
    end
    return type(v).." "..tostring(v)
end

local function inspectInst(inst)
    log("--- "..inst:GetFullName().." ["..inst.ClassName.."] ---")
    for _,sig in ipairs(SIGNALS) do
        local s
        pcall(function() s = inst[sig] end)
        if s then
            local conns={}
            pcall(function() conns=getconnections(s) or {} end)
            if #conns>0 then
                log("  "..sig.." conns="..#conns)
                for i,c in ipairs(conns) do
                    local fn=c.Function or c.fn or c[1]
                    if fn then
                        local src="?"
                        pcall(function()
                            local info=debug.getinfo(fn)
                            src=tostring(info.short_src)..":"..tostring(info.currentline)
                        end)
                        log("    fn "..i.." "..src)
                        for u=1,25 do
                            local ok,n,v=pcall(function() return debug.getupvalue(fn,u) end)
                            if not ok or not n then break end
                            log("      up["..u.."] "..tostring(n).." = "..dumpVal(v,0))
                        end
                        if getconstants then
                            pcall(function()
                                for ci,cv in ipairs(getconstants(fn) or {}) do
                                    if ci<=30 then log("      const["..ci.."] = "..dumpVal(cv,0)) end
                                end
                            end)
                        end
                    end
                end
            end
        end
    end
end

dumpBtn.MouseButton1Click:Connect(function()
    lines={} out.Text=""
    local bar = PG:FindFirstChild("TrollBarUI")
    local root = bar and bar:FindFirstChild("Bar")
    for _,name in ipairs({"Troll_jumpscare","Troll_nuke"}) do
        local b = root and root:FindFirstChild(name)
        if b then
            inspectInst(b)
            for _,d in ipairs(b:GetDescendants()) do
                if d:IsA("GuiButton") or d:IsA("ImageLabel") then inspectInst(d) end
            end
        end
    end
    log("DONE")
end)

hookBtn.MouseButton1Click:Connect(function()
    pcall(function()
        local r = game:GetService("ReplicatedStorage").Remotes.TrollEvent
        r.OnClientEvent:Connect(function(...)
            local t={...} local p={}
            for i,v in ipairs(t) do p[i]=tostring(v) end
            log("INCOMING TrollEvent {"..table.concat(p,",").."}")
        end)
    end)
    log("ARMED. Sekarang klik tombol Jumpscare / Nuke asli di game.")
end)

copyBtn.MouseButton1Click:Connect(function()
    pcall(function() setclipboard(table.concat(lines,"\n")) end)
    log("tersalin")
end)

log("Klik DUMP SEMUA SIGNAL, lalu COPY.")
