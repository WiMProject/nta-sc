--[[ NTA / main.lua - entry point ]]
log("NTA v1.0.2 READY  •  " .. #KEYS .. " categories  •  " .. (function() local n=0 for _,v in pairs(DB) do n=n+#v end return n end)() .. " answers")
log("Kalau baris ini tidak muncul, berarti executor masih pakai cache. Restart Flow / Roblox.")
