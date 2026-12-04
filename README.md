# TopBarHub
A simple ui lib

## Window

### CreateWindow

**How to use**

```lua
local otherWindow = assert(Hub:CreateWindow({
    Id = "other",
    Title = "Other Window",
    Icon = { mode = "Image", value = "rbxassetid://123456789" },
}))
```

Use a unique `Id` for each window. `Icon` accepts `mode = "Text"` or `mode = "Image"`.

### AddTab

**How to use**

```lua
local settingsTab = window:AddTab({
    Id = "settings",
    Text = "Settings",
    Icon = { mode = "Text", value = "S" },
})
settingsTab:Select()
```

`window:AddTab("Settings")` also works.

### AddSection

**How to use**

```lua
local settings = settingsTab:AddSection("Options")
```

`window:AddSection("Options")` also works.

### Show, Hide, Toggle

**How to use**

```lua
window:Show()
window:Hide()
window:Toggle()
```

### SetTitle

**How to use**

```lua
window:SetTitle("New title")
```

### SetIcon

**How to use**

```lua
window:SetIcon({ mode = "Image", value = "rbxassetid://123456789" })
window:SetIcon({ mode = "Text", value = "H" })
```

### SaveConfig, LoadConfig

**How to use**

```lua
window:SaveConfig()
window:LoadConfig()
```

Control values and the dragged panel position save automatically. Disk saving uses executor file functions when available.

### ResetPosition

**How to use**

```lua
window:ResetPosition()
```

### Destroy

**How to use**

```lua
window:Destroy()
```

## Controls

### Toggle

**How to use**

```lua
local toggle = section:AddToggle({
    Id = "enabled",
    Text = "Enabled",
    Default = false,
    Callback = function(value)
        print(value)
    end,
})
```

### Button

**How to use**

```lua
local button = section:AddButton({
    Text = "Run",
    Callback = function()
        print("Clicked")
    end,
})
```

### Slider

**How to use**

```lua
local slider = section:AddSlider({
    Id = "speed",
    Text = "Speed",
    Min = 0,
    Max = 100,
    Step = 1,
    Default = 25,
    Callback = function(value)
        print(value)
    end,
})
```

### Dropdown

**How to use**

```lua
local dropdown = section:AddDropdown({
    Id = "mode",
    Text = "Mode",
    Options = { "Default", "Fast", "Quiet" },
    Default = "Default",
    Callback = function(value)
        print(value)
    end,
})
```

### Textbox

**How to use**

```lua
local textbox = section:AddTextbox({
    Id = "username",
    Text = "Username",
    Placeholder = "Enter a name",
    Default = "",
    Callback = function(value)
        print(value)
    end,
})
```

### Label

**How to use**

```lua
local label = section:AddLabel({ Text = "Ready" })
```

### Get, Set

**How to use**

```lua
print(toggle:Get())
toggle:Set(true)
slider:Set(50)
dropdown:Set("Fast")
textbox:Set("PlayerName")
toggle:Set(false, true) -- true skips the Callback
```

`Get` and `Set` work on toggles, sliders, dropdowns, and textboxes. Set `Persist = false` in a control's config to disable saving its value.

### SetOptions

**How to use**

```lua
dropdown:SetOptions({ "Default", "Quiet", "Turbo" })
dropdown:Set("Turbo")
```

### SetText

**How to use**

```lua
button:SetText("Run again")
label:SetText("Done")
```

### Fire

**How to use**

```lua
button:Fire()
```

### Destroy

**How to use**

```lua
toggle:Destroy()
section:Destroy()
tab:Destroy()
```

## Notifications

### Notify

**How to use**

```lua
local notice = window:Notify({
    Title = "Saved",
    Text = "Config updated",
    Type = "Success",
    Duration = 4,
})
```

`Hub:Notify({ Title = "Hello", Text = "Ready" })` also works. `Type` can be `Info`, `Success`, `Warning`, or `Error`. Set `Duration = 0` to keep a notice open.

### Dismiss

**How to use**

```lua
notice:Dismiss()
```

## Library

### IsAlive

**How to use**

```lua
print(Hub:IsAlive())
```

### UnloadAll

**How to use**

```lua
Hub:UnloadAll()
```

## Run the example

Place `top_bar_hub.luau` and `example.lua` together in your executor's file directory.

```lua
assert(loadstring(readfile("example.lua")))()
```

The example controls are visual only; connect your own actions through callbacks.

## License

[TopbarPlus license and credit terms](LICENSE) · [Third-party notices](THIRD_PARTY_NOTICES.md)
