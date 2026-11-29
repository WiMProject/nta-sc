--[[
  NTA Loader
  Paste/load file ini di executor (Flow, dll).
  Loader ambil dist/main.lua dari GitHub lalu jalankan.
]]

local REPO   = "WiMProject/nta-sc"
local BRANCH = "main"
local PATH   = "dist/main.lua"
local URL    = "https://raw.githubusercontent.com/" .. REPO .. "/" .. BRANCH .. "/" .. PATH

local function fetch(u)
    local ok, body

    ok, body = pcall(function()
        if game and game.HttpGet then return game:HttpGet(u, true) end
    end)
    if ok and type(body) == "string" and #body > 0 then return body end

    ok, body = pcall(function()
        if request then return request({ Url = u, Method = "GET" }).Body end
        if http_request then return http_request({ Url = u, Method = "GET" }).Body end
        if syn and syn.request then return syn.request({ Url = u, Method = "GET" }).Body end
    end)
    if ok and type(body) == "string" and #body > 0 then return body end

    error("Gagal fetch: " .. tostring(URL) .. " | " .. tostring(body))
end

local src = fetch(URL)

if type(src) ~= "string" or #src < 100 then
    error("Respons bukan script Lua. Cek branch repo (main/master).")
end

local fn, err = loadstring(src)
if not fn then error("Compile error: " .. tostring(err)) end

print("[NTA Loader] " .. URL .. " (" .. #src .. " bytes)")
fn()
