local Hub = loadstring(game:HttpGet("https://raw.githubusercontent.com/jodta/TopLib/refs/heads/main/TopLib.lua"))()

local window = Hub:CreateWindow({
	Id = "example",
	Title = "Top Bar Hub",
	Icon = { mode = "Text", value = "H" },
	Keybind = Enum.KeyCode.RightShift,
})

local home = window:AddTab("Home")
local quick = home:AddSection("Quick toggles")

quick:AddToggle({ Id = "fly", Text = "Fly" })
quick:AddToggle({ Id = "noclip", Text = "Noclip" })
quick:AddToggle({ Id = "esp", Text = "ESP" })

local controlsTab = window:AddTab("Controls")
local controls = controlsTab:AddSection("Inputs")

controls:AddSlider({ Id = "speed", Text = "Speed", Min = 1, Max = 100, Default = 25 })
controls:AddDropdown({ Id = "mode", Text = "Mode", Options = { "Default", "Quiet", "Fast" } })
controls:AddTextbox({ Id = "target", Text = "Player", Placeholder = "Username" })
controls:AddButton({
	Text = "Show notification",
	Callback = function()
		window:Notify({ Title = "TopBarHub", Text = "This is a sample notification.", Type = "Info" })
	end,
})
controls:AddLabel({ Text = "Example controls only" })

window:Show()

return Hub, window
