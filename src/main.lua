--[[ NTA / main.lua - entry point ]]
log("NTA loaded  •  " .. #KEYS .. " categories  •  " .. (function() local n=0 for _,v in pairs(DB) do n=n+#v end return n end)() .. " answers")
