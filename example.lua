local SubUI = require(script.Parent.src)

local window = SubUI:CreateWindow({
    Title = "SubUI v2 example",
    ConfigFolder = "SubUI",
    ConfigFile = "example",
})

local tab = window:CreateTab({ Title = "Controls" })
local group = tab:CreateGroup({ Title = "Basics" })
group:CreateToggle({ Flag = "enabled", Title = "Enabled", Default = true })
group:CreateSlider({ Flag = "amount", Title = "Amount", Min = 0, Max = 100, Default = 50 })
group:CreateDropdown({ Flag = "mode", Title = "Mode", Options = { "Safe", "Fast" }, Default = "Safe" })
group:CreateAutocomplete({ Flag = "query", Title = "Query", Suggestions = { "alpha", "beta" } })
group:CreateRadioGroup({ Flag = "layout", Title = "Layout", Options = { "Compact", "Wide" }, Default = "Compact" })

return window
