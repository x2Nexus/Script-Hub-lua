local SpecterLib = loadstring(game:HttpGet("วางลิงก์_RAW_ของ_SpecterLib.lua_ตรงนี้"))()

local Window = SpecterLib:CreateWindow({
    Title = "Specter Hub",
    SubTitle = "WarZ 66Z",
    MinimizeKey = Enum.KeyCode.K
})

Window:Notify({
    Title = "Specter Hub Loaded",
    Content = "Custom UI v1.0 พร้อมใช้งาน (กด K เพื่อซ่อน/เปิดเมนู)",
    Duration = 4
})

local InfoTab = Window:AddTab({ Title = "Info", Icon = "info" })
local MainTab = Window:AddTab({ Title = "Main", Icon = "crosshair" })
local SettingsTab = Window:AddTab({ Title = "Settings", Icon = "settings" })

-- Tab: Info
local StatusSec = InfoTab:AddSection({ Title = "Server & Status", Side = "Left" })
StatusSec:AddParagraph({
    Title = "WarZ 66Z | Connected",
    Content = "Library: SpecterLib v1.0\nStatus: Ready for Step 4"
})

-- Tab: Main (ซ้าย Visuals / ขวา Combat)
local VisualSec = MainTab:AddSection({ Title = "Visuals (ESP)", Side = "Left" })
VisualSec:AddToggle({
    Title = "Player ESP",
    Default = false,
    Callback = function(v) print("Player ESP:", v) end
})
VisualSec:AddToggle({
    Title = "Boss ESP (SuperZombie)",
    Default = false,
    Callback = function(v) print("Boss ESP:", v) end
})
VisualSec:AddSlider({
    Title = "ESP Max Distance",
    Min = 100,
    Max = 2000,
    Default = 800,
    Suffix = "m",
    Callback = function(v) print("ESP Distance:", v) end
})

local CombatSec = MainTab:AddSection({ Title = "Combat (Aimbot)", Side = "Right" })
CombatSec:AddToggle({
    Title = "Enable Aimbot",
    Default = false,
    Callback = function(v)
        Window:Notify({ Title = "Aimbot", Content = v and "เปิดระบบ Aimbot แล้ว" or "ปิดระบบ Aimbot แล้ว", Duration = 2 })
    end
})
CombatSec:AddKeybind({
    Title = "Aimbot Key",
    Default = Enum.UserInputType.MouseButton2,
    Mode = "Hold",
    Callback = function(held) print("Aim Key Held:", held) end
})
CombatSec:AddDropdown({
    Title = "Target Part",
    Values = { "Head", "HumanoidRootPart", "UpperTorso" },
    Default = "Head",
    Callback = function(v) print("Target Part:", v) end
})
CombatSec:AddSlider({
    Title = "FOV Radius",
    Min = 30,
    Max = 400,
    Default = 140,
    Suffix = "px",
    Callback = function(v) print("FOV:", v) end
})

-- Tab: Settings
local MenuSec = SettingsTab:AddSection({ Title = "Menu Controls", Side = "Left" })
MenuSec:AddKeybind({
    Title = "Toggle UI Key",
    Default = Enum.KeyCode.K,
    ChangedCallback = function(newKey)
        Window.MinimizeKey = newKey
    end
})
MenuSec:AddButton({
    Title = "Test Notification",
    Callback = function()
        Window:Notify({ Title = "Test Notify", Content = "แจ้งเตือนทำงานปกติ!", Duration = 3 })
    end
})
