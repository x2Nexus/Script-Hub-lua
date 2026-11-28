-- ============================================================
-- SPECTER UI LIBRARY | COMPLETE SOURCE CODE (v1.0)
-- Custom Cyber-Blue & Groupbox Architecture
-- ============================================================
local SpecterLib = {}
SpecterLib.__index = SpecterLib

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer

-- เคลียร์ตัวเก่าทิ้งอัตโนมัติถ้ารันซ้ำ
if getgenv().SpecterLibCleanup then
    pcall(getgenv().SpecterLibCleanup)
end

-- คลังไอคอนในตัว
local Icons = {
    home = "rbxassetid://10723407389",
    info = "rbxassetid://10723415903",
    crosshair = "rbxassetid://10709818534",
    eye = "rbxassetid://10723346959",
    settings = "rbxassetid://10734950309",
    shield = "rbxassetid://10734951847",
    sword = "rbxassetid://10734975486",
    user = "rbxassetid://10747373176",
    sliders = "rbxassetid://10734963400",
    bell = "rbxassetid://10709775704",
    zap = "rbxassetid://10747384394"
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

local function Tween(inst, duration, props, style, dir)
    local tw = TweenService:Create(
        inst,
        TweenInfo.new(duration, style or Enum.EasingStyle.Quad, dir or Enum.EasingDirection.Out),
        props
    )
    tw:Play()
    return tw
end

-- เอฟเฟกต์ขอบวิ่ง Cyber Blue
local function ApplySnakeBorder(uiStroke, baseColor, speed)
    local h, s, v = baseColor:ToHSV()
    local darkColor = Color3.fromHSV(h, s, v * 0.2)
    local brightColor = Color3.fromRGB(255, 255, 255)

    local gradient = Create("UIGradient", {
        Color = ColorSequence.new({
            ColorSequenceKeypoint.new(0, darkColor),
            ColorSequenceKeypoint.new(0.35, darkColor),
            ColorSequenceKeypoint.new(0.48, baseColor),
            ColorSequenceKeypoint.new(0.5, brightColor),
            ColorSequenceKeypoint.new(0.52, baseColor),
            ColorSequenceKeypoint.new(0.65, darkColor),
            ColorSequenceKeypoint.new(1, darkColor)
        }),
        Parent = uiStroke
    })

    local tween = TweenService:Create(
        gradient,
        TweenInfo.new(speed or 3.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1),
        { Rotation = 360 }
    )
    tween:Play()
    return tween
end

-- ชุดสีหลัก
SpecterLib.Theme = {
    Background = Color3.fromRGB(11, 13, 18),
    Topbar = Color3.fromRGB(15, 18, 26),
    Sidebar = Color3.fromRGB(13, 16, 23),
    Section = Color3.fromRGB(16, 20, 29),
    Element = Color3.fromRGB(22, 27, 39),
    ElementHover = Color3.fromRGB(29, 36, 52),
    Border = Color3.fromRGB(32, 43, 65),
    Accent = Color3.fromRGB(0, 170, 255),
    AccentLight = Color3.fromRGB(90, 210, 255),
    Text = Color3.fromRGB(242, 244, 248),
    TextMuted = Color3.fromRGB(130, 140, 158),
    Online = Color3.fromRGB(45, 210, 115)
}

function SpecterLib:CreateWindow(options)
    options = options or {}
    local Title = options.Title or "Specter Hub"
    local SubTitle = options.SubTitle or "v1.0"
    local Logo = options.Logo or "rbxthumb://type=Asset&id=134948262267804&w=420&h=420"
    local Size = options.Size or UDim2.fromOffset(610, 435)
    local ToggleKey = options.MinimizeKey or Enum.KeyCode.K

    local targetParent = (gethui and gethui()) or CoreGui or LocalPlayer:WaitForChild("PlayerGui")
    if targetParent:FindFirstChild("SpecterLib_UI") then
        targetParent.SpecterLib_UI:Destroy()
    end

    local Connections = {}
    local function Track(conn)
        table.insert(Connections, conn)
        return conn
    end

    local ScreenGui = Create("ScreenGui", {
        Name = "SpecterLib_UI",
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
        IgnoreGuiInset = true,
        Parent = targetParent
    })

    -- Wrapper สำหรับวางเงาและย่อ/ขยายสมูทๆ โดยไม่โดน ClipsDescendants ตัด
    local Wrapper = Create("Frame", {
        Name = "Wrapper",
        Size = Size,
        Position = UDim2.fromScale(0.5, 0.5),
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Parent = ScreenGui
    })

    local UIScale = Create("UIScale", { Scale = 0.94, Parent = Wrapper })
    Tween(UIScale, 0.25, { Scale = 1 }, Enum.EasingStyle.Back)

    -- Drop Shadow
    Create("ImageLabel", {
        Name = "Shadow",
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 44, 1, 44),
        BackgroundTransparency = 1,
        Image = "rbxassetid://6014261993",
        ImageColor3 = Color3.fromRGB(0, 0, 0),
        ImageTransparency = 0.35,
        ScaleType = Enum.ScaleType.Slice,
        SliceCenter = Rect.new(49, 49, 450, 450),
        ZIndex = 0,
        Parent = Wrapper
    })

    -- กรอบหน้าต่างหลัก
    local Main = Create("Frame", {
        Name = "Main",
        Size = UDim2.fromScale(1, 1),
        BackgroundColor3 = self.Theme.Background,
        BorderSizePixel = 0,
        ClipsDescendants = true,
        Parent = Wrapper
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 10), Parent = Main })

    local MainStroke = Create("UIStroke", {
        Color = Color3.fromRGB(255, 255, 255),
        Thickness = 1.6,
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
        Parent = Main
    })
    local borderTween = ApplySnakeBorder(MainStroke, self.Theme.Accent, 4.0)

    -- ==========================================
    -- TOPBAR
    -- ==========================================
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
        AutoButtonColor = false,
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
        AutoButtonColor = false,
        Parent = Topbar
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = CloseBtn })

    MinBtn.MouseEnter:Connect(function() Tween(MinBtn, 0.15, { BackgroundColor3 = self.Theme.ElementHover, TextColor3 = self.Theme.Text }) end)
    MinBtn.MouseLeave:Connect(function() Tween(MinBtn, 0.15, { BackgroundColor3 = self.Theme.Element, TextColor3 = self.Theme.TextMuted }) end)
    CloseBtn.MouseEnter:Connect(function() Tween(CloseBtn, 0.15, { BackgroundColor3 = Color3.fromRGB(200, 60, 60), TextColor3 = Color3.fromRGB(255, 255, 255) }) end)
    CloseBtn.MouseLeave:Connect(function() Tween(CloseBtn, 0.15, { BackgroundColor3 = self.Theme.Element, TextColor3 = self.Theme.TextMuted }) end)

    -- ==========================================
    -- SIDEBAR + USER PROFILE CARD
    -- ==========================================
    local Sidebar = Create("Frame", {
        Name = "Sidebar",
        Size = UDim2.new(0, 160, 1, -44),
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
        Size = UDim2.new(1, -16, 1, -76),
        Position = UDim2.new(0, 8, 0, 10),
        BackgroundTransparency = 1,
        ScrollBarThickness = 0,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Parent = Sidebar
    })
    Create("UIListLayout", { Padding = UDim.new(0, 6), Parent = TabHolder })

    -- การ์ดโปรไฟล์มุมซ้ายล่าง
    local UserCard = Create("Frame", {
        Name = "UserCard",
        Size = UDim2.new(1, -16, 0, 50),
        Position = UDim2.new(0, 8, 1, -58),
        BackgroundColor3 = self.Theme.Element,
        BorderSizePixel = 0,
        Parent = Sidebar
    })
    Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = UserCard })
    Create("UIStroke", { Color = self.Theme.Border, Thickness = 1, Parent = UserCard })

    local Avatar = Create("ImageLabel", {
        Size = UDim2.fromOffset(32, 32),
        Position = UDim2.new(0, 9, 0.5, -16),
        BackgroundColor3 = self.Theme.Background,
        Image = "",
        Parent = UserCard
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Avatar })
    Create("UIStroke", { Color = self.Theme.Accent, Thickness = 1.2, Parent = Avatar })

    -- จุดไฟสถานะสีเขียว
    local StatusDot = Create("Frame", {
        Size = UDim2.fromOffset(9, 9),
        Position = UDim2.new(0, 33, 0.5, 8),
        BackgroundColor3 = self.Theme.Online,
        BorderSizePixel = 0,
        Parent = UserCard
    })
    Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = StatusDot })
    Create("UIStroke", { Color = self.Theme.Element, Thickness = 1.5, Parent = StatusDot })

    task.spawn(function()
        local ok, thumb = pcall(function()
            return Players:GetUserThumbnailAsync(LocalPlayer.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
        end)
        if ok and thumb then
            Avatar.Image = thumb
        end
    end)

    Create("TextLabel", {
        Size = UDim2.new(1, -52, 0, 16),
        Position = UDim2.new(0, 48, 0, 9),
        BackgroundTransparency = 1,
        Text = LocalPlayer.DisplayName,
        TextColor3 = self.Theme.Text,
        TextSize = 11,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextTruncate = Enum.TextTruncate.AtEnd,
        Parent = UserCard
    })

    Create("TextLabel", {
        Size = UDim2.new(1, -52, 0, 14),
        Position = UDim2.new(0, 48, 0, 25),
        BackgroundTransparency = 1,
        Text = "Specter Member",
        TextColor3 = self.Theme.Accent,
        TextSize = 10,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = UserCard
    })

    -- Container หน้าเนื้อหา
    local Container = Create("Frame", {
        Name = "Container",
        Size = UDim2.new(1, -160, 1, -44),
        Position = UDim2.new(0, 160, 0, 44),
        BackgroundTransparency = 1,
        Parent = Main
    })

    -- ==========================================
    -- NOTIFICATION HOLDER (มุมขวาล่าง)
    -- ==========================================
    local NotifyHolder = Create("Frame", {
        Name = "Notifications",
        Size = UDim2.new(0, 260, 1, -30),
        Position = UDim2.new(1, -275, 0, 15),
        BackgroundTransparency = 1,
        ZIndex = 50,
        Parent = ScreenGui
    })
    Create("UIListLayout", {
        Padding = UDim.new(0, 8),
        VerticalAlignment = Enum.VerticalAlignment.Bottom,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = NotifyHolder
    })

    -- ==========================================
    -- DRAGGING SYSTEM
    -- ==========================================
    local dragging, dragStart, startPos
    Topbar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = Wrapper.Position
        end
    end)

    Track(UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            Wrapper.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end))

    Track(UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = false
        end
    end))

    -- ==========================================
    -- WINDOW METHODS
    -- ==========================================
    local Window = {
        Tabs = {},
        MinimizeKey = ToggleKey,
        Visible = true
    }

    function Window:Notify(nOptions)
        nOptions = nOptions or {}
        local NTitle = nOptions.Title or "Specter Hub"
        local NContent = nOptions.Content or ""
        local Duration = nOptions.Duration or 3.5

        local Card = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = SpecterLib.Theme.Section,
            BorderSizePixel = 0,
            ClipsDescendants = true,
            Parent = NotifyHolder
        })
        Create("UICorner", { CornerRadius = UDim.new(0, 8), Parent = Card })
        Create("UIStroke", { Color = SpecterLib.Theme.Accent, Thickness = 1.2, Parent = Card })

        local Body = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Parent = Card
        })
        Create("UIPadding", { PaddingTop = UDim.new(0, 9), PaddingBottom = UDim.new(0, 11), PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12), Parent = Body })
        Create("UIListLayout", { Padding = UDim.new(0, 3), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Body })

        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 15),
            BackgroundTransparency = 1,
            Text = NTitle,
            TextColor3 = SpecterLib.Theme.Accent,
            TextSize = 12,
            Font = Enum.Font.GothamBold,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 1,
            Parent = Body
        })

        Create("TextLabel", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Text = NContent,
            TextColor3 = SpecterLib.Theme.Text,
            TextSize = 11,
            Font = Enum.Font.Gotham,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            Parent = Body
        })

        -- แถบเวลาวิ่งถอยหลังด้านล่าง
        local TimerBar = Create("Frame", {
            Size = UDim2.new(1, 0, 0, 2),
            Position = UDim2.new(0, 0, 1, -2),
            BackgroundColor3 = SpecterLib.Theme.Accent,
            BorderSizePixel = 0,
            Parent = Card
        })

        Tween(TimerBar, Duration, { Size = UDim2.new(0, 0, 0, 2) }, Enum.EasingStyle.Linear)

        task.delay(Duration, function()
            if Card and Card.Parent then
                Tween(Card, 0.2, { BackgroundTransparency = 1 })
                task.wait(0.2)
                if Card then Card:Destroy() end
            end
        end)
    end

    function Window:Toggle()
        self.Visible = not self.Visible
        if self.Visible then
            Wrapper.Visible = true
            Tween(UIScale, 0.2, { Scale = 1 }, Enum.EasingStyle.Back)
        else
            local tw = Tween(UIScale, 0.15, { Scale = 0.92 })
            tw.Completed:Connect(function()
                if not self.Visible then
                    Wrapper.Visible = false
                end
            end)
        end
    end

    function Window:Destroy()
        pcall(function() borderTween:Cancel() end)
        for _, c in ipairs(Connections) do
            pcall(function() c:Disconnect() end)
        end
        if ScreenGui then ScreenGui:Destroy() end
    end

    getgenv().SpecterLibCleanup = function()
        Window:Destroy()
    end

    MinBtn.MouseButton1Click:Connect(function() Window:Toggle() end)
    CloseBtn.MouseButton1Click:Connect(function() Window:Destroy() end)

    Track(UserInputService.InputBegan:Connect(function(input, gp)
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
        Create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8), Parent = Left })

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
        Create("UIPadding", { PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 8), Parent = Right })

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

            -- ------------------------------------------
            -- 1. PARAGRAPH
            -- ------------------------------------------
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
                function ParaObj:SetTitle(t) TLabel.Text = t end
                function ParaObj:SetContent(c) CLabel.Text = c end
                function ParaObj:Set(t, c)
                    if t then TLabel.Text = t end
                    if c then CLabel.Text = c end
                end
                return ParaObj
            end

            -- ------------------------------------------
            -- 2. BUTTON
            -- ------------------------------------------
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

                Create("TextLabel", {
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

            -- ------------------------------------------
            -- 3. TOGGLE
            -- ------------------------------------------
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

                Row.MouseEnter:Connect(function() Tween(Row, 0.15, { BackgroundColor3 = SpecterLib.Theme.ElementHover }) end)
                Row.MouseLeave:Connect(function() Tween(Row, 0.15, { BackgroundColor3 = SpecterLib.Theme.Element }) end)
                Row.MouseButton1Click:Connect(function() ToggleObj:Set(not State) end)

                if State then task.spawn(Callback, true) end
                return ToggleObj
            end

            -- ------------------------------------------
            -- 4. SLIDER
            -- ------------------------------------------
            function Section:AddSlider(sOptions)
                sOptions = sOptions or {}
                local STitle = sOptions.Title or "Slider"
                local Min = sOptions.Min or 0
                local Max = sOptions.Max or 100
                local Default = math.clamp(sOptions.Default or Min, Min, Max)
                local Rounding = sOptions.Rounding or 0
                local Suffix = sOptions.Suffix or ""
                local Callback = sOptions.Callback or function() end

                local Box = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 44),
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    BorderSizePixel = 0,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = Box })

                Create("TextLabel", {
                    Size = UDim2.new(1, -70, 0, 18),
                    Position = UDim2.new(0, 10, 0, 5),
                    BackgroundTransparency = 1,
                    Text = STitle,
                    TextColor3 = SpecterLib.Theme.Text,
                    TextSize = 12,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Box
                })

                local ValLabel = Create("TextLabel", {
                    Size = UDim2.new(0, 60, 0, 18),
                    Position = UDim2.new(1, -70, 0, 5),
                    BackgroundTransparency = 1,
                    Text = tostring(Default) .. Suffix,
                    TextColor3 = SpecterLib.Theme.Accent,
                    TextSize = 11,
                    Font = Enum.Font.GothamBold,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    Parent = Box
                })

                local Hitbox = Create("TextButton", {
                    Size = UDim2.new(1, -20, 0, 16),
                    Position = UDim2.new(0, 10, 0, 23),
                    BackgroundTransparency = 1,
                    Text = "",
                    Parent = Box
                })

                local Bar = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 5),
                    Position = UDim2.new(0, 0, 0.5, -2.5),
                    BackgroundColor3 = SpecterLib.Theme.Background,
                    BorderSizePixel = 0,
                    Parent = Hitbox
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Bar })

                local initPct = (Default - Min) / math.max(Max - Min, 0.0001)

                local Fill = Create("Frame", {
                    Size = UDim2.new(initPct, 0, 1, 0),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0,
                    Parent = Bar
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Fill })
                Create("UIGradient", {
                    Color = ColorSequence.new(SpecterLib.Theme.Accent, SpecterLib.Theme.AccentLight),
                    Parent = Fill
                })

                local Knob = Create("Frame", {
                    Size = UDim2.fromOffset(11, 11),
                    Position = UDim2.new(1, -5.5, 0.5, -5.5),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BorderSizePixel = 0,
                    Parent = Fill
                })
                Create("UICorner", { CornerRadius = UDim.new(1, 0), Parent = Knob })

                local SliderObj = { Value = Default }

                local function RoundNum(num)
                    local mult = 10 ^ Rounding
                    return math.floor(num * mult + 0.5) / mult
                end

                function SliderObj:Set(val)
                    val = RoundNum(math.clamp(val, Min, Max))
                    SliderObj.Value = val
                    local pct = (val - Min) / math.max(Max - Min, 0.0001)
                    Fill.Size = UDim2.new(pct, 0, 1, 0)
                    ValLabel.Text = tostring(val) .. Suffix
                    task.spawn(Callback, val)
                end

                local sliding = false
                local function UpdateFromInput(input)
                    local pct = math.clamp((input.Position.X - Bar.AbsolutePosition.X) / math.max(Bar.AbsoluteSize.X, 1), 0, 1)
                    local rawVal = Min + (Max - Min) * pct
                    SliderObj:Set(rawVal)
                end

                Hitbox.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = true
                        UpdateFromInput(input)
                    end
                end)

                Track(UserInputService.InputChanged:Connect(function(input)
                    if sliding and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                        UpdateFromInput(input)
                    end
                end))

                Track(UserInputService.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                        sliding = false
                    end
                end))

                task.spawn(Callback, Default)
                return SliderObj
            end

            -- ------------------------------------------
            -- 5. DROPDOWN (รองรับ Single & Multi)
            -- ------------------------------------------
            function Section:AddDropdown(dOptions)
                dOptions = dOptions or {}
                local DTitle = dOptions.Title or "Dropdown"
                local Values = dOptions.Values or {}
                local Multi = dOptions.Multi or false
                local Default = dOptions.Default
                local Callback = dOptions.Callback or function() end

                local Selected = Multi and {} or Default
                if Multi and type(Default) == "table" then
                    for _, v in ipairs(Default) do Selected[v] = true end
                end

                local Holder = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    BorderSizePixel = 0,
                    ClipsDescendants = true,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = Holder })
                Create("UIListLayout", { Padding = UDim.new(0, 0), SortOrder = Enum.SortOrder.LayoutOrder, Parent = Holder })

                local HeaderBtn = Create("TextButton", {
                    Size = UDim2.new(1, 0, 0, 34),
                    BackgroundTransparency = 1,
                    Text = "",
                    LayoutOrder = 1,
                    Parent = Holder
                })

                Create("TextLabel", {
                    Size = UDim2.new(0.5, -10, 1, 0),
                    Position = UDim2.new(0, 10, 0, 0),
                    BackgroundTransparency = 1,
                    Text = DTitle,
                    TextColor3 = SpecterLib.Theme.Text,
                    TextSize = 12,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = HeaderBtn
                })

                local ValueText = Create("TextLabel", {
                    Size = UDim2.new(0.5, -26, 1, 0),
                    Position = UDim2.new(0.5, 0, 0, 0),
                    BackgroundTransparency = 1,
                    Text = "None",
                    TextColor3 = SpecterLib.Theme.Accent,
                    TextSize = 11,
                    Font = Enum.Font.GothamBold,
                    TextXAlignment = Enum.TextXAlignment.Right,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = HeaderBtn
                })

                local Arrow = Create("TextLabel", {
                    Size = UDim2.fromOffset(16, 16),
                    Position = UDim2.new(1, -22, 0.5, -8),
                    BackgroundTransparency = 1,
                    Text = "▼",
                    TextColor3 = SpecterLib.Theme.TextMuted,
                    TextSize = 9,
                    Font = Enum.Font.GothamBold,
                    Parent = HeaderBtn
                })

                local ListFrame = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 0),
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundColor3 = SpecterLib.Theme.Background,
                    BorderSizePixel = 0,
                    Visible = false,
                    LayoutOrder = 2,
                    Parent = Holder
                })
                Create("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 6), PaddingLeft = UDim.new(0, 6), PaddingRight = UDim.new(0, 6), Parent = ListFrame })
                Create("UIListLayout", { Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder, Parent = ListFrame })

                local DropObj = { Value = Selected }
                local OptionButtons = {}

                local function UpdateDisplay()
                    if Multi then
                        local list = {}
                        for _, val in ipairs(Values) do
                            if Selected[val] then table.insert(list, tostring(val)) end
                        end
                        ValueText.Text = #list > 0 and table.concat(list, ", ") or "None"
                    else
                        ValueText.Text = Selected ~= nil and tostring(Selected) or "None"
                    end
                end

                function DropObj:Set(val)
                    if Multi then
                        Selected = {}
                        if type(val) == "table" then
                            for k, v in pairs(val) do
                                if type(k) == "number" then Selected[v] = true else Selected[k] = v end
                            end
                        end
                    else
                        Selected = val
                    end
                    DropObj.Value = Selected
                    UpdateDisplay()
                    for optName, btn in pairs(OptionButtons) do
                        local isActive = Multi and Selected[optName] or (Selected == optName)
                        Tween(btn, 0.12, {
                            BackgroundColor3 = isActive and SpecterLib.Theme.Accent or SpecterLib.Theme.Element,
                            TextColor3 = isActive and Color3.fromRGB(255, 255, 255) or SpecterLib.Theme.TextMuted
                        })
                    end
                    task.spawn(Callback, Selected)
                end

                function DropObj:Refresh(newValues)
                    Values = newValues or {}
                    for _, child in ipairs(ListFrame:GetChildren()) do
                        if child:IsA("TextButton") then child:Destroy() end
                    end
                    OptionButtons = {}

                    for _, opt in ipairs(Values) do
                        local isActive = Multi and Selected[opt] or (Selected == opt)
                        local OptBtn = Create("TextButton", {
                            Size = UDim2.new(1, 0, 0, 26),
                            BackgroundColor3 = isActive and SpecterLib.Theme.Accent or SpecterLib.Theme.Element,
                            Text = "  " .. tostring(opt),
                            TextColor3 = isActive and Color3.fromRGB(255, 255, 255) or SpecterLib.Theme.TextMuted,
                            TextSize = 11,
                            Font = Enum.Font.GothamMedium,
                            TextXAlignment = Enum.TextXAlignment.Left,
                            AutoButtonColor = false,
                            Parent = ListFrame
                        })
                        Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = OptBtn })
                        OptionButtons[opt] = OptBtn

                        OptBtn.MouseButton1Click:Connect(function()
                            if Multi then
                                Selected[opt] = not Selected[opt]
                                DropObj:Set(Selected)
                            else
                                DropObj:Set(opt)
                                ListFrame.Visible = false
                                Tween(Arrow, 0.15, { Rotation = 0 })
                            end
                        end)
                    end
                    UpdateDisplay()
                end

                local opened = false
                HeaderBtn.MouseButton1Click:Connect(function()
                    opened = not opened
                    ListFrame.Visible = opened
                    Tween(Arrow, 0.15, { Rotation = opened and 180 or 0 })
                end)

                DropObj:Refresh(Values)
                if Selected ~= nil then
                    task.spawn(Callback, Selected)
                end

                return DropObj
            end

            -- ------------------------------------------
            -- 6. KEYBIND (รองรับคีย์บอร์ด + ปุ่มเมาส์ + Hold/Toggle)
            -- ------------------------------------------
            function Section:AddKeybind(kOptions)
                kOptions = kOptions or {}
                local KTitle = kOptions.Title or "Keybind"
                local Default = kOptions.Default or Enum.KeyCode.Unknown
                local Mode = kOptions.Mode or "Toggle" -- "Toggle" หรือ "Hold"
                local Callback = kOptions.Callback or function() end
                local ChangedCallback = kOptions.ChangedCallback or function() end

                local CurrentKey = Default
                local Listening = false
                local ActiveState = false

                local function FormatKey(key)
                    if not key or key == Enum.KeyCode.Unknown then return "None" end
                    local name = key.Name
                    local shortMap = {
                        MouseButton1 = "LMB",
                        MouseButton2 = "RMB",
                        MouseButton3 = "MMB",
                        LeftShift = "LShift",
                        RightShift = "RShift",
                        LeftControl = "LCtrl",
                        RightControl = "RCtrl"
                    }
                    return shortMap[name] or name
                end

                local Row = Create("Frame", {
                    Size = UDim2.new(1, 0, 0, 32),
                    BackgroundColor3 = SpecterLib.Theme.Element,
                    BorderSizePixel = 0,
                    Parent = ItemContainer
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 6), Parent = Row })

                Create("TextLabel", {
                    Size = UDim2.new(1, -80, 1, 0),
                    Position = UDim2.new(0, 10, 0, 0),
                    BackgroundTransparency = 1,
                    Text = KTitle,
                    TextColor3 = SpecterLib.Theme.Text,
                    TextSize = 12,
                    Font = Enum.Font.GothamMedium,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Row
                })

                local KeyBtn = Create("TextButton", {
                    Size = UDim2.fromOffset(62, 22),
                    Position = UDim2.new(1, -70, 0.5, -11),
                    BackgroundColor3 = SpecterLib.Theme.Background,
                    Text = FormatKey(CurrentKey),
                    TextColor3 = SpecterLib.Theme.Accent,
                    TextSize = 11,
                    Font = Enum.Font.GothamBold,
                    AutoButtonColor = false,
                    Parent = Row
                })
                Create("UICorner", { CornerRadius = UDim.new(0, 5), Parent = KeyBtn })
                local KeyStroke = Create("UIStroke", { Color = SpecterLib.Theme.Border, Thickness = 1, Parent = KeyBtn })

                local KeyObj = { Value = CurrentKey }

                function KeyObj:Set(newKey)
                    CurrentKey = newKey
                    KeyObj.Value = newKey
                    KeyBtn.Text = FormatKey(newKey)
                    task.spawn(ChangedCallback, newKey)
                end

                function KeyObj:GetState()
                    return ActiveState
                end

                KeyBtn.MouseButton1Click:Connect(function()
                    if Listening then return end
                    KeyBtn.Text = "..."
                    Tween(KeyStroke, 0.15, { Color = SpecterLib.Theme.Accent })
                    task.defer(function()
                        Listening = true
                    end)
                end)

                local function MatchInput(input)
                    if CurrentKey == Enum.KeyCode.Unknown then return false end
                    if CurrentKey.EnumType == Enum.KeyCode then
                        return input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == CurrentKey
                    elseif CurrentKey.EnumType == Enum.UserInputType then
                        return input.UserInputType == CurrentKey
                    end
                    return false
                end

                Track(UserInputService.InputBegan:Connect(function(input, gp)
                    if Listening then
                        if input.UserInputType == Enum.UserInputType.Keyboard then
                            Listening = false
                            Tween(KeyStroke, 0.15, { Color = SpecterLib.Theme.Border })
                            if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Escape then
                                KeyObj:Set(Enum.KeyCode.Unknown)
                            else
                                KeyObj:Set(input.KeyCode)
                            end
                        elseif input.UserInputType == Enum.UserInputType.MouseButton1
                            or input.UserInputType == Enum.UserInputType.MouseButton2
                            or input.UserInputType == Enum.UserInputType.MouseButton3 then
                            Listening = false
                            Tween(KeyStroke, 0.15, { Color = SpecterLib.Theme.Border })
                            KeyObj:Set(input.UserInputType)
                        end
                        return
                    end

                    if gp then return end
                    if MatchInput(input) then
                        if Mode == "Hold" then
                            ActiveState = true
                            task.spawn(Callback, true)
                        else
                            ActiveState = not ActiveState
                            task.spawn(Callback, ActiveState)
                        end
                    end
                end))

                Track(UserInputService.InputEnded:Connect(function(input)
                    if Mode == "Hold" and MatchInput(input) then
                        ActiveState = false
                        task.spawn(Callback, false)
                    end
                end))

                return KeyObj
            end

            return Section
        end

        return Tab
    end

    return Window
end

return SpecterLib
