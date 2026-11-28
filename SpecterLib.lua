-- ==========================================
-- SPECTER UI LIBRARY | SOURCE CODE (Step 2)
-- ==========================================
local SpecterLib = {}
SpecterLib.__index = SpecterLib

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

local Icons = {
    home = "rbxassetid://10723407389",
    info = "rbxassetid://10723415903",
    crosshair = "rbxassetid://10709818534",
    eye = "rbxassetid://10723346959",
    settings = "rbxassetid://10734950309",
    shield = "rbxassetid://10734951847",
    sword = "rbxassetid://10734975486",
    user = "rbxassetid://10747373176"
}

local function GetIcon(name)
    if not name then return "" end
    if string.find(name, "rbxassetid://") or string.find(name, "rbxthumb://") then
        return name
    end
    return Icons[string.lower(name)] or ""
end

local function Create(class, props)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do
        if k ~= "Parent" then
            inst[k] = v
        end
    end
    if props and props.Parent then
        inst.Parent = props.Parent
    end
    return inst
end

local function Tween(inst, time, props)
    local tw = TweenService:Create(inst, TweenInfo.new(time, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props)
    tw:Play()
    return tw
end

SpecterLib.Theme = {
    Background = Color3.fromRGB(12, 14, 20),
    Topbar = Color3.fromRGB(16, 19, 27),
    Sidebar = Color3.fromRGB(14, 17, 24),
    Section = Color3.fromRGB(17, 21, 30),
    Element = Color3.fromRGB(23, 28, 40),
    ElementHover = Color3.fromRGB(30, 36, 51),
    Border = Color3.fromRGB(34, 44, 66),
    Accent = Color3.fromRGB(0, 170, 255),
    Text = Color3.fromRGB(242, 244, 248),
    TextMuted = Color3.fromRGB(130, 140, 158)
}

function SpecterLib:CreateWindow(options)
    options = options or {}
    local Title = options.Title or "Specter Hub"
    local SubTitle = options.SubTitle or "v1.0"
    local Logo = options.Logo or "rbxthumb://type=Asset&id=134948262267804&w=420&h=420"
    local Size = options.Size or UDim2.fromOffset(600, 420)
    local ToggleKey = options.MinimizeKey or Enum.KeyCode.K

    local targetParent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
    if targetParent:FindFirstChild("SpecterLib_UI") then
        targetParent.SpecterLib_UI:Destroy()
    end

    local ScreenGui = Create("ScreenGui", {
        Name = "SpecterLib_UI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        Parent = targetParent
    })

    local Main = Create("Frame", {
        Name = "Main",
        Size = Size,
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = ScreenGui
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = Main })
    Create("UIStroke", { Color = self.Theme.Border, Thickness = 1.5, Parent = Main })

    -- Topbar
    local Topbar = Create("Frame", {
        Name = "Topbar",
        Size = UDim2.new(1, 0, 0, 44),
        BackgroundColor3 = self.Theme.Topbar,
        BorderSizePixel = 0,
        Parent = Main
    })
    Create("Frame", {
        Size = UDim2.new(1, 0, 0, 1),
        Position = UDim2.new(0, 0, 1, -1),
        BackgroundColor3 = self.Theme.Border,
        BorderSizePixel = 0,
        Parent = Topbar
    })

    Create("ImageLabel", {
        Size = UDim2.fromOffset(24, 24),
        Position = UDim2.new(0, 14, 0.5, -12),
        BackgroundTransparency = 1,
        Image = Logo,
        Parent = Topbar
    })

    Create("TextLabel", {
        Size = UDim2.new(0, 320, 1, 0),
        Position = UDim2.new(0, 46, 0, 0),
        BackgroundTransparency = 1,
        RichText = true,
        Text = string.format('<b>%s</b>  <font color="#00AAFF">|  %s</font>', Title, SubTitle),
        TextColor3 = self.Theme.Text,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Topbar
    })

    local MinBtn = Create("TextButton", {
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.new(1, -64, 0.5, -13),
        BackgroundColor3 = self.Theme.Element,
        Text = "—",
        TextColor3 = self.Theme.TextMuted,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        Parent = Topbar
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = MinBtn })

    local CloseBtn = Create("TextButton", {
        Size = UDim2.fromOffset(26, 26),
        Position = UDim2.new(1, -32, 0.5, -13),
        BackgroundColor3 = self.Theme.Element,
        Text = "✕",
        TextColor3 = self.Theme.TextMuted,
        TextSize = 12,
        Font = Enum.Font.GothamBold,
        Parent = Topbar
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = CloseBtn })

    -- Sidebar
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 155, 1, -44),
        Position = UDim2.new(0, 0, 0, 44),
        BackgroundColor3 = self.Theme.Sidebar,
        BorderSizePixel = 0,
        Parent = Main
    })
    Create("Frame", {
        Size = UDim2.new(0, 1, 1, 0),
        Position = UDim2.new(1, -1, 0, 0),
        BackgroundColor3 = self.Theme.Border,
        BorderSizePixel = 0,
        Parent = Sidebar
    })

    local TabHolder = Create("ScrollingFrame", {
        Size = UDim2.new(1, -16, 1, -16),
        Position = UDim2.new(0, 8, 0, 8),
        BackgroundTransparency = 1,
        ScrollBarThickness = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = Sidebar
    })
    Create("UIListLayout", { Padding = UDim.new(0, 6), Parent = TabHolder })

    -- Container
    local Container = Create("Frame", {
        Name = "Container",
        Size = UDim2.new(1, -155, 1, -44),
        Position = UDim2.new(0, 155, 0, 44),
        BackgroundTransparency = 1,
        Parent = Main
    })

    -- Dragging
    local dragging, dragStart, startPos
    Topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Main.Position
        end
    end)

    local Connections = {}
    table.insert(Connections, UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))

    table.insert(Connections, UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    local Window = {
        Tabs = {},
        MinimizeKey = ToggleKey,
        Visible = true
    }

    function Window:Toggle()
        self.Visible = not self.Visible
        Main.Visible = self.Visible
    end

    function Window:Destroy()
        for _, c in ipairs(Connections) do
            pcall(function() c:Disconnect() end)
        end
        ScreenGui:Destroy()
    end

    MinBtn.MouseButton1Click:Connect(function() Window:Toggle() end)
    CloseBtn.MouseButton1Click:Connect(function() Window:Destroy() end)

    table.insert(Connections, UserInputService.InputBegan:Connect(function(input, gp)
        if not gp and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == Window.MinimizeKey then
            Window:Toggle()
        end
    end))

    -- ==========================================
    -- TAB SYSTEM
    -- ==========================================
    function Window:AddTab(tabOptions)
        tabOptions = type(tabOptions) == "string" and { Title = tabOptions } or (tabOptions or {})
        local TabTitle = tabOptions.Title or "Tab"
        local TabIcon = GetIcon(tabOptions.Icon)

        local TabBtn = Create("TextButton", {
            Size = UDim2.new(1, 0, 0, 34),
            BackgroundColor3 = SpecterLib.Theme.Element,
            BackgroundTransparency = 1,
            Text = "",
            AutoButtonColor = false,
            Parent = TabHolder
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = TabBtn })

        local ActiveBar = Create("Frame", {
            Size = UDim2.new(0, 3, 0, 16),
            Position = UDim2.new(0, 0, 0.5, -8),
            BackgroundColor3 = SpecterLib.Theme.Accent,
            BorderSizePixel = 0,
            Visible = false,
            Parent = TabBtn
        })
        Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = ActiveBar })

        local IconImg = Create("ImageLabel", {
            Size = UDim2.fromOffset(16, 16),
            Position = UDim2.new(0, 12, 0.5, -8),
            BackgroundTransparency = 1,
            Image = TabIcon,
            ImageColor3 = SpecterLib.Theme.TextMuted,
            Visible = TabIcon ~= "",
            Parent = TabBtn
        })

        local Label = Create("TextLabel", {
            Size = UDim2.new(1, -38, 1, 0),
            Position = UDim2.new(0, TabIcon ~= "" and 34 or 12, 0, 0),
            BackgroundTransparency = 1,
            Text = TabTitle,
            TextColor3 = SpecterLib.Theme.TextMuted,
            TextSize = 13,
            Font = Enum.Font.GothamMedium,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = TabBtn
        })

        local Page = Create("Frame", {
            Size = UDim2.new(1, -20, 1, -20),
            Position = UDim2.new(0, 10, 0, 10),
            BackgroundTransparency = 1,
            Visible = false,
            Parent = Container
        })

        local Left = Create("ScrollingFrame", {
            Name = "Left",
            Size = UDim2.new(0.5, -5, 1, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = SpecterLib.Theme.Border,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Parent = Page
        })
        Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Left })
        Create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 6), Parent = Left })

        local Right = Create("ScrollingFrame", {
            Name = "Right",
            Size = UDim2.new(0.5, -5, 1, 0),
            Position = UDim2.new(0.5, 5, 0, 0),
            BackgroundTransparency = 1,
            ScrollBarThickness = 2,
            ScrollBarImageColor3 = SpecterLib.Theme.Border,
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            CanvasSize = UDim2.new(0, 0, 0, 0),
            Parent = Page
        })
        Create("UIListLayout", { Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Right })
        Create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 6), Parent = Right })

        local Tab = {}

        function Tab:Select()
            for _, t in ipairs(Window.Tabs) do
                t._Page.Visible = false
                t._Bar.Visible = false
                Tween(t._Btn, 0.15, { BackgroundTransparency = 1 })
                Tween(t._Label, 0.15, { TextColor3 = SpecterLib.Theme.TextMuted })
                Tween(t._Icon, 0.15, { ImageColor3 = SpecterLib.Theme.TextMuted })
            end
            Page.Visible = true
            ActiveBar.Visible = true
            Tween(TabBtn, 0.15, { BackgroundTransparency = 0 })
            Tween(Label, 0.15, { TextColor3 = SpecterLib.Theme.Text })
            Tween(IconImg, 0.15, { ImageColor3 = SpecterLib.Theme.Accent })
        end

        TabBtn.MouseButton1Click:Connect(function() Tab:Select() end)

        table.insert(Window.Tabs, {
            _Page = Page,
            _Bar = ActiveBar,
            _Btn = TabBtn,
            _Label = Label,
            _Icon = IconImg
        })

        if #Window.Tabs == 1 then
            Tab:Select()
        end

        -- ==========================================
        -- SECTION (GROUPBOX ซ้าย / ขวา)
        -- ==========================================
        function Tab:AddSection(secOptions)
            secOptions = type(secOptions) == "string" and { Title = secOptions } or (secOptions or {})
            local SecTitle = secOptions.Title or "Section"
            local Side = (secOptions.Side and string.lower(secOptions.Side) == "right") and Right or Left

            local SecFrame = Create("Frame", {
                Name = SecTitle .. "_Section",
                Size = UDim2.new(1, 0, 0, 0),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = SpecterLib.Theme.Section,
                BorderSizePixel = 0,
                Parent = Side
            })
            Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = SecFrame })
            Create("UIStroke", { Color = SpecterLib.Theme.Border, Thickness = 1, Parent = SecFrame })

            local Header = Create("Frame", {
                Size = UDim2.new(1, 0, 0, 30),
                BackgroundTransparency = 1,
                Parent = SecFrame
            })

            Create("TextLabel", {
                Size = UDim2.new(1, -20, 1, 0),
                Position = UDim2.new(0, 12, 0, 0),
                BackgroundTransparency = 1,
                Text = string.upper(SecTitle),
                TextColor3 = SpecterLib.Theme.Accent,
                TextSize = 11,
                Font = Enum.Font.GothamBold,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Header
            })

            Create("Frame", {
                Size = UDim2.new(1, -20, 0, 1),
                Position = UDim2.new(0, 10, 1, -1),
                BackgroundColor3 = SpecterLib.Theme.Border,
                BorderSizePixel = 0,
                Parent = Header
            })

            local ItemContainer = Create("Frame", {
                Name = "Items",
                Size = UDim2.new(1, 0, 0, 0),
                Position = UDim2.new(0, 0, 0, 32),
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Parent = SecFrame
            })
            Create("UIListLayout", { Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder, Parent = ItemContainer })
            Create("UIPadding", { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 10), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = ItemContainer })

            local Section = {}

            -- 1. PARAGRAPH (กล่องข้อความ)
            function Section:AddParagraph(pOptions)
                pOptions = pOptions or {}
                local PTitle = pOptions.Title or "Info"
                local PContent = pOptions.Content or ""

                local Box = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    BorderSizePixel = 0,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = Box })
                Create("UIPadding", { PaddingTop = UDim.new(0, 8), PaddingBottom = UDim.new(0, 8), PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = Box })
                Create("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Box })

                local TLabel = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 16),
                    BackgroundTransparency = 1,
                    Text = PTitle,
                    TextColor3 = SpecterLib.Theme.Text,
                    TextSize = 12,
                    Font = Enum.Font.GothamBold,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    LayoutOrder = 1,
                    Parent = Box
                })

                local CLabel = Create("TextLabel", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    RichText = true,
                    Text = PContent,
                    TextColor3 = SpecterLib.Theme.TextMuted,
                    TextSize = 11,
                    Font = Enum.Font.Gotham,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    LayoutOrder = 2,
                    Parent = Box
                })

                local ParaObj = {}
                function ParaObj:SetTitle(newTitle) TLabel.Text = newTitle end
                function ParaObj:SetContent(newText) CLabel.Text = newText end
                function ParaObj:Set(newTitle, newText)
                    if newTitle then TLabel.Text = newTitle end
                    if newText then CLabel.Text = newText end
                end
                return ParaObj
            end

            -- 2. BUTTON (ปุ่มกด)
            function Section:AddButton(bOptions)
                bOptions = bOptions or {}
                local BTitle = bOptions.Title or "Button"
                local Callback = bOptions.Callback or function() end

                local Btn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = Btn })
                local BtnStroke = Create("UIStroke", { Color = SpecterLib.Theme.Border, Thickness = 1, Parent = Btn })

                local BLabel = Create("TextLabel", {
                    Size = UDim2.new(1, -20, 1, 0),
                    Position = UDim2.new(0, 10, 0, 0),
                    BackgroundTransparency = 1,
                    Text = BTitle,
                    TextColor3 = SpecterLib.Theme.Text,
                    TextSize = 12,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Center,
                    Parent = Btn
                })

                Btn.MouseEnter:Connect(function()
                    Tween(Btn, 0.15, { BackgroundColor3 = SpecterLib.Theme.ElementHover })
                    Tween(BtnStroke, 0.15, { Color = SpecterLib.Theme.Accent })
                end)

                Btn.MouseLeave:Connect(function()
                    Tween(Btn, 0.15, { BackgroundColor3 = SpecterLib.Theme.Element })
                    Tween(BtnStroke, 0.15, { Color = SpecterLib.Theme.Border })
                end)

                Btn.MouseButton1Click:Connect(function()
                    Tween(Btn, 0.08, { BackgroundColor3 = SpecterLib.Theme.Accent })
                    task.delay(0.1, function()
                        Tween(Btn, 0.15, { BackgroundColor3 = SpecterLib.Theme.ElementHover })
                    end)
                    task.spawn(Callback)
                end)
            end

            -- 3. TOGGLE (สวิตช์เปิด/ปิด)
            function Section:AddToggle(tOptions)
                tOptions = tOptions or {}
                local TTitle = tOptions.Title or "Toggle"
                local State = tOptions.Default or false
                local Callback = tOptions.Callback or function() end

                local Row = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    Text = "",
                    AutoButtonColor = false,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = Row })

                local TLabel = Create("TextLabel", {
                    Size = UDim2.new(1, -56, 1, 0),
                    Position = UDim2.new(0, 10, 0, 0),
                    BackgroundTransparency = 1,
                    Text = TTitle,
                    TextColor3 = State and SpecterLib.Theme.Text or SpecterLib.Theme.TextMuted,
                    TextSize = 12,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Row
                })

                local Track = Create("Frame", {
                    Size = UDim2.fromOffset(34, 18),
                    Position = UDim2.new(1, -44, 0.5, -9),
                    BackgroundColor3 = State and SpecterLib.Theme.Accent or SpecterLib.Theme.Background,
                    BorderSizePixel = 0,
                    Parent = Row
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Track })
                Create("UIStroke", { Color = SpecterLib.Theme.Border, Thickness = 1, Parent = Track })

                local Knob = Create("Frame", {
                    Size = UDim2.fromOffset(12, 12),
                    Position = State and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
                    BackgroundColor3 = State and Color3.fromRGB(255, 255, 255) or SpecterLib.Theme.TextMuted,
                    BorderSizePixel = 0,
                    Parent = Track
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Knob })

                local ToggleObj = { Value = State }

                function ToggleObj:Set(newVal)
                    State = newVal
                    ToggleObj.Value = State
                    Tween(Track, 0.18, { BackgroundColor3 = State and SpecterLib.Theme.Accent or SpecterLib.Theme.Background })
                    Tween(Knob, 0.18, {
                        Position = State and UDim2.new(1, -15, 0.5, -6) or UDim2.new(0, 3, 0.5, -6),
                        BackgroundColor3 = State and Color3.fromRGB(255, 255, 255) or SpecterLib.Theme.TextMuted
                    })
                    Tween(TLabel, 0.18, { TextColor3 = State and SpecterLib.Theme.Text or SpecterLib.Theme.TextMuted })
                    task.spawn(Callback, State)
                end

                Row.MouseEnter:Connect(function()
                    Tween(Row, 0.15, { BackgroundColor3 = SpecterLib.Theme.ElementHover })
                end)
                Row.MouseLeave:Connect(function()
                    Tween(Row, 0.15, { BackgroundColor3 = SpecterLib.Theme.Element })
                end)
                Row.MouseButton1Click:Connect(function()
                    ToggleObj:Set(not State)
                end)

                if State then
                    task.spawn(Callback, true)
                end

                return ToggleObj
            end

            return Section
        end

        return Tab
    end

    return Window
end

return SpecterLib
