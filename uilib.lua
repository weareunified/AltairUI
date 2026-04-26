-- NeverLose UI Library - Full Implementation
-- Load via: local NeverLose = loadstring(game:HttpGet('PATH_TO_FILE'))()

local NeverLose = {}
NeverLose.Version = "1.0.0"
NeverLose.GlobalLogo = "rbxassetid://120358385035996"

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")

-- Theme defaults
local DefaultTheme = {
    Name = "Default",
    Accent = Color3.fromRGB(78, 127, 252),
    Background = Color3.fromRGB(8, 8, 13),
    Surface = Color3.fromRGB(20, 22, 27),
    Outline = Color3.fromRGB(45, 48, 58),
    Text = Color3.fromRGB(255, 255, 255),
    Placeholder = Color3.fromRGB(140, 140, 155),
    Button = Color3.fromRGB(78, 127, 252),
    Icon = Color3.fromRGB(255, 255, 255)
}

local CurrentTheme = table.clone(DefaultTheme)

-- Window scales
NeverLose.Scales = {
    Small = UDim2.new(0, 500, 0, 350),
    Mobile = UDim2.new(0, 400, 0, 300),
    Default = UDim2.new(0, 550, 0, 400),
    Large = UDim2.new(0, 650, 0, 500)
}

-- Built-in icons (using FontAwesome-style names)
local BuiltInIcons = {
    crosshairs = "➤",
    mouse = "🖱",
    eye = "👁",
    user = "👤",
    settings = "⚙",
    search = "🔍",
    mail = "✉",
    trash = "🗑",
    plus = "➕",
    bell = "🔔",
    chart = "📊",
    cube = "🧊",
    flame = "🔥",
    star = "⭐",
    heart = "❤",
    shield = "🛡",
    sword = "⚔",
    target = "🎯",
    bolt = "⚡",
    cloud = "☁",
    sun = "☀",
    moon = "🌙"
}

-- State
local Windows = {}
local MenuIcons = {}
local Notifications = {}
local Loggers = {}
local Indicators = {}
local Watermarks = {}

-- Helper functions
local function GetIcon(iconName)
    if BuiltInIcons[iconName] then
        return BuiltInIcons[iconName]
    elseif string.sub(iconName, 1, 11) == "rbxassetid" then
        return iconName
    elseif string.sub(iconName, 1, 5) == "https" then
        return iconName
    elseif tonumber(iconName) then
        return "rbxassetid://" .. iconName
    end
    return BuiltInIcons.crosshairs
end

local function CreateUIStroke(parent, color, thickness)
    local stroke = Instance.new("UIStroke")
    stroke.Color = color
    stroke.Thickness = thickness
    stroke.Parent = parent
    return stroke
end

local function CreateUICorner(parent, radius)
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, radius)
    corner.Parent = parent
    return corner
end

local function CreateUIPadding(parent, left, top, right, bottom)
    local padding = Instance.new("UIPadding")
    padding.PaddingLeft = UDim.new(0, left or 0)
    padding.PaddingTop = UDim.new(0, top or 0)
    padding.PaddingRight = UDim.new(0, right or 0)
    padding.PaddingBottom = UDim.new(0, bottom or 0)
    padding.Parent = parent
    return padding
end

local function CreateTextLabel(parent, text, size, position, textXAlignment, textYAlignment)
    local label = Instance.new("TextLabel")
    label.Text = text or ""
    label.Size = size or UDim2.new(1, 0, 0, 20)
    label.Position = position or UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = CurrentTheme.Text
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = textXAlignment or Enum.TextXAlignment.Left
    label.TextYAlignment = textYAlignment or Enum.TextYAlignment.Center
    label.Parent = parent
    return label
end

local function CreateTextButton(parent, text, size, position)
    local button = Instance.new("TextButton")
    button.Text = text or ""
    button.Size = size or UDim2.new(1, 0, 0, 30)
    button.Position = position or UDim2.new(0, 0, 0, 0)
    button.BackgroundColor3 = CurrentTheme.Button
    button.TextColor3 = CurrentTheme.Text
    button.Font = Enum.Font.Gotham
    button.TextSize = 14
    button.AutoButtonColor = false
    button.Parent = parent
    CreateUICorner(button, 4)
    return button
end

local function CreateFrame(parent, size, position, bgColor)
    local frame = Instance.new("Frame")
    frame.Size = size or UDim2.new(1, 0, 1, 0)
    frame.Position = position or UDim2.new(0, 0, 0, 0)
    frame.BackgroundColor3 = bgColor or CurrentTheme.Surface
    frame.BackgroundTransparency = 0
    frame.BorderSizePixel = 0
    frame.Parent = parent
    return frame
end

local function CreateScrollingFrame(parent, size, position)
    local scroll = Instance.new("ScrollingFrame")
    scroll.Size = size or UDim2.new(1, 0, 1, 0)
    scroll.Position = position or UDim2.new(0, 0, 0, 0)
    scroll.BackgroundColor3 = Color3.fromRGB(1, 1, 1)
    scroll.BackgroundTransparency = 1
    scroll.BorderSizePixel = 0
    scroll.ScrollBarThickness = 4
    scroll.ScrollBarImageColor3 = CurrentTheme.Accent
    scroll.Parent = parent
    return scroll
end

-- AddTheme function
function NeverLose:AddTheme(theme)
    for key, value in pairs(theme) do
        if key ~= "Name" then
            CurrentTheme[key] = value
        end
    end
    -- Update existing elements
    for _, window in pairs(Windows) do
        if window.MainFrame then
            window.MainFrame.BackgroundColor3 = CurrentTheme.Background
        end
    end
end

-- CreateMenuIcon function
function NeverLose:CreateMenuIcon(config)
    config = config or {}
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "NeverLose_MenuIcon"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = game:GetService("CoreGui")
    
    local iconFrame = Instance.new("ImageButton")
    iconFrame.Name = "IconFrame"
    iconFrame.Size = UDim2.new(0, config.Size or 48, 0, config.Size or 48)
    iconFrame.Position = UDim2.new(0, 20, 0.5, -24)
    iconFrame.BackgroundColor3 = config.BGColor or CurrentTheme.Surface
    iconFrame.BorderSizePixel = 0
    iconFrame.Parent = screenGui
    CreateUICorner(iconFrame, 8)
    CreateUIStroke(iconFrame, config.StrokeColor or CurrentTheme.Accent, config.StrokeThick or 1.5)
    
    local iconLabel = Instance.new("TextLabel")
    iconLabel.Name = "Icon"
    iconLabel.Size = UDim2.new(1, 0, 1, 0)
    iconLabel.BackgroundTransparency = 1
    iconLabel.Text = GetIcon(config.Image or "crosshairs")
    iconLabel.TextColor3 = config.IconColor or CurrentTheme.Icon
    iconLabel.Font = Enum.Font.GothamBold
    iconLabel.TextSize = 24
    iconLabel.TextXAlignment = Enum.TextXAlignment.Center
    iconLabel.TextYAlignment = Enum.TextYAlignment.Center
    iconLabel.Parent = iconFrame
    
    local menuIcon = {
        Frame = iconFrame,
        Label = iconLabel,
        Draggable = config.Draggable ~= false,
        Visible = true,
        ToggleCallback = nil
    }
    
    -- Dragging logic
    if menuIcon.Draggable then
        local dragging = false
        local dragStart = nil
        local startPos = nil
        
        iconFrame.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = true
                dragStart = input.Position
                startPos = iconFrame.Position
                input.Changed:Connect(function()
                    if input.UserInputState == Enum.UserInputState.End then
                        dragging = false
                    end
                end)
            elseif input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                dragStart = input.Position
                startPos = iconFrame.Position
            end
        end)
        
        iconFrame.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local delta = input.Position - dragStart
                local newPos = UDim2.new(
                    startPos.X.Scale,
                    startPos.X.Offset + delta.X,
                    startPos.Y.Scale,
                    startPos.Y.Offset + delta.Y
                )
                -- Clamp to screen
                local viewport = workspace.CurrentCamera.ViewportSize
                newPos = UDim2.new(
                    0, math.clamp(newPos.X.Offset, 0, viewport.X - iconFrame.AbsoluteSize.X),
                    0, math.clamp(newPos.Y.Offset, 0, viewport.Y - iconFrame.AbsoluteSize.Y)
                )
                iconFrame.Position = newPos
            end
        end)
    end
    
    -- Click to toggle
    iconFrame.MouseButton1Click:Connect(function()
        if menuIcon.ToggleCallback then
            menuIcon.ToggleCallback()
        end
    end)
    
    -- Runtime API
    function menuIcon:SetIcon(icon)
        self.Label.Text = GetIcon(icon)
    end
    
    function menuIcon:SetIconColor(color)
        self.Label.TextColor3 = color
    end
    
    function menuIcon:SetBGColor(color)
        self.Frame.BackgroundColor3 = color
    end
    
    function menuIcon:SetStrokeColor(color)
        self.Frame.UIStroke.Color = color
    end
    
    function menuIcon:SetStrokeThick(thick)
        self.Frame.UIStroke.Thickness = thick
    end
    
    function menuIcon:SetSize(size)
        self.Frame.Size = UDim2.new(0, size, 0, size)
    end
    
    function menuIcon:SetDraggable(draggable)
        self.Draggable = draggable
    end
    
    function menuIcon:SetVisible(visible)
        self.Visible = visible
        screenGui.Enabled = visible
    end
    
    table.insert(MenuIcons, menuIcon)
    return menuIcon
end

-- CreateNotification function
function NeverLose:CreateNotification()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "NeverLose_Notification"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = game:GetService("CoreGui")
    
    local container = Instance.new("Frame")
    container.Name = "Container"
    container.Size = UDim2.new(0, 300, 1, 0)
    container.Position = UDim2.new(1, -320, 0, 20)
    container.BackgroundTransparency = 1
    container.Parent = screenGui
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
    layout.Parent = container
    
    local notification = {
        Container = container,
        Layout = layout
    }
    
    function notification:Add(title, message, duration)
        duration = duration or 5
        
        local notifFrame = Instance.new("Frame")
        notifFrame.Name = "Notification"
        notifFrame.Size = UDim2.new(1, 0, 0, 60)
        notifFrame.BackgroundColor3 = CurrentTheme.Surface
        notifFrame.BorderSizePixel = 0
        notifFrame.Parent = container
        CreateUICorner(notifFrame, 6)
        CreateUIStroke(notifFrame, CurrentTheme.Accent, 1)
        
        local titleLabel = CreateTextLabel(notifFrame, title, UDim2.new(1, -20, 0, 20), UDim2.new(0, 10, 0, 8))
        titleLabel.Font = Enum.Font.GothamBold
        titleLabel.TextSize = 16
        
        local msgLabel = CreateTextLabel(notifFrame, message, UDim2.new(1, -20, 0, 30), UDim2.new(0, 10, 0, 28))
        msgLabel.TextColor3 = CurrentTheme.Placeholder
        msgLabel.TextSize = 12
        msgLabel.TextWrapped = true
        
        -- Animate in
        notifFrame.Size = UDim2.new(0, 0, 0, 60)
        notifFrame:TweenSize(UDim2.new(1, 0, 0, 60), "Out", "Quad", 0.3, true)
        
        -- Remove after duration
        task.delay(duration, function()
            notifFrame:TweenSize(UDim2.new(0, 0, 0, 60), "In", "Quad", 0.3, true)
            task.wait(0.3)
            notifFrame:Destroy()
        end)
    end
    
    table.insert(Notifications, notification)
    return notification
end

-- CreateLogger function
function NeverLose:CreateLogger()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "NeverLose_Logger"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = game:GetService("CoreGui")
    
    local container = Instance.new("Frame")
    container.Name = "Container"
    container.Size = UDim2.new(0, 250, 1, 0)
    container.Position = UDim2.new(0, 10, 0, 10)
    container.BackgroundTransparency = 1
    container.Parent = screenGui
    
    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 4)
    layout.Parent = container
    
    local logger = {
        Container = container,
        Layout = layout,
        MaxLogs = 10
    }
    
    function logger:Log(message, color)
        color = color or CurrentTheme.Text
        
        local logLabel = CreateTextLabel(container, message, UDim2.new(1, 0, 0, 18))
        logLabel.BackgroundColor3 = CurrentTheme.Background
        logLabel.BackgroundTransparency = 0.5
        logLabel.TextColor3 = color
        logLabel.TextSize = 12
        logLabel.TextXAlignment = Enum.TextXAlignment.Left
        CreateUICorner(logLabel, 4)
        
        -- Remove old logs
        if #container:GetChildren() > logger.MaxLogs + 1 then
            container:GetChildren()[2]:Destroy()
        end
        
        container:TweenPosition(UDim2.new(0, 10, 0, 10), "Out", "Quad", 0.2, true)
        task.wait(0.2)
        container:TweenPosition(UDim2.new(0, 10, 0, 10), "In", "Quad", 0.2, true)
    end
    
    table.insert(Loggers, logger)
    return logger
end

-- CreateIndicator function
function NeverLose:CreateIndicator()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "NeverLose_Indicator"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = game:GetService("CoreGui")
    
    local indicator = Instance.new("Frame")
    indicator.Name = "Indicator"
    indicator.Size = UDim2.new(0, 120, 0, 30)
    indicator.Position = UDim2.new(0, 10, 0, 100)
    indicator.BackgroundColor3 = CurrentTheme.Surface
    indicator.BorderSizePixel = 0
    indicator.Parent = screenGui
    CreateUICorner(indicator, 15)
    CreateUIStroke(indicator, CurrentTheme.Accent, 1)
    
    local label = CreateTextLabel(indicator, "NeverLose", UDim2.new(1, 0, 1, 0))
    label.Font = Enum.Font.GothamBold
    label.TextSize = 14
    
    local indObj = {
        Frame = indicator,
        Label = label
    }
    
    function indObj:SetText(text)
        self.Label.Text = text
    end
    
    function indObj:SetColor(color)
        self.Frame.UIStroke.Color = color
    end
    
    table.insert(Indicators, indObj)
    return indObj
end

-- CreateWindow function
function NeverLose:CreateWindow(config)
    config = config or {}
    
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "NeverLose_Window"
    screenGui.ResetOnSpawn = false
    screenGui.Parent = game:GetService("CoreGui")
    
    local windowSize = config.Size or NeverLose.Scales.Default
    
    -- Main window frame
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "Window"
    mainFrame.Size = windowSize
    mainFrame.Position = UDim2.new(0.5, -windowSize.X.Offset / 2, 0.5, -windowSize.Y.Offset / 2)
    mainFrame.BackgroundColor3 = CurrentTheme.Background
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui
    mainFrame.Visible = false
    CreateUICorner(mainFrame, 8)
    CreateUIStroke(mainFrame, CurrentTheme.Outline, 1)
    
    -- Header
    local header = CreateFrame(mainFrame, UDim2.new(1, 0, 0, 60), UDim2.new(0, 0, 0, 0), CurrentTheme.Surface)
    CreateUICorner(header, 8)
    
    local headerCornerFix = Instance.new("Frame")
    headerCornerFix.Name = "CornerFix"
    headerCornerFix.Size = UDim2.new(1, 0, 0, 30)
    headerCornerFix.Position = UDim2.new(0, 0, 0, 30)
    headerCornerFix.BackgroundColor3 = CurrentTheme.Surface
    headerCornerFix.BorderSizePixel = 0
    headerCornerFix.Parent = header
    
    -- Logo
    local logoLabel = Instance.new("TextLabel")
    logoLabel.Name = "Logo"
    logoLabel.Size = UDim2.new(0, 40, 0, 40)
    logoLabel.Position = UDim2.new(0, 15, 0, 10)
    logoLabel.BackgroundTransparency = 1
    logoLabel.Text = GetIcon(config.Logo or "crosshairs")
    logoLabel.TextColor3 = CurrentTheme.Accent
    logoLabel.Font = Enum.Font.GothamBold
    logoLabel.TextSize = 28
    logoLabel.TextXAlignment = Enum.TextXAlignment.Center
    logoLabel.TextYAlignment = Enum.TextYAlignment.Center
    logoLabel.Parent = header
    
    -- Title
    local titleLabel = CreateTextLabel(header, config.Name or "NeverLose", UDim2.new(1, -70, 0, 25), UDim2.new(0, 65, 0, 10))
    titleLabel.Font = Enum.Font.GothamBold
    titleLabel.TextSize = 18
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Subtitle
    local subtitleLabel = CreateTextLabel(header, config.Content or "UI Library", UDim2.new(1, -70, 0, 20), UDim2.new(0, 65, 0, 32))
    subtitleLabel.TextColor3 = CurrentTheme.Placeholder
    subtitleLabel.TextSize = 12
    subtitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Sidebar
    local sidebar = CreateFrame(mainFrame, UDim2.new(0, 140, 1, -60), UDim2.new(0, 0, 0, 60))
    CreateUICorner(sidebar, 8)
    
    local sidebarCornerFix = Instance.new("Frame")
    sidebarCornerFix.Name = "CornerFix"
    sidebarCornerFix.Size = UDim2.new(1, 0, 0, 30)
    sidebarCornerFix.Position = UDim2.new(0, 0, 1, -30)
    sidebarCornerFix.BackgroundColor3 = CurrentTheme.Surface
    sidebarCornerFix.BorderSizePixel = 0
    sidebarCornerFix.Parent = sidebar
    
    -- Tab container
    local tabContainer = CreateScrollingFrame(sidebar, UDim2.new(1, 0, 1, -10), UDim2.new(0, 0, 0, 5))
    tabContainer.AutomaticCanvasSize = Enum.AutomaticSize.Y
    CreateUIPadding(tabContainer, 5, 0, 5, 0)
    
    local tabLayout = Instance.new("UIListLayout")
    tabLayout.Padding = UDim.new(0, 2)
    tabLayout.Parent = tabContainer
    
    -- User profile section at bottom
    local userProfile = CreateFrame(sidebar, UDim2.new(1, -10, 0, 50), UDim2.new(0, 5, 1, -55))
    CreateUICorner(userProfile, 6)
    
    local userAvatar = Instance.new("Frame")
    userAvatar.Name = "Avatar"
    userAvatar.Size = UDim2.new(0, 35, 0, 35)
    userAvatar.Position = UDim2.new(0, 8, 0, 7)
    userAvatar.BackgroundColor3 = CurrentTheme.Accent
    userAvatar.BorderSizePixel = 0
    userAvatar.Parent = userProfile
    CreateUICorner(userAvatar, 17)
    
    local userName = CreateTextLabel(userProfile, Players.LocalPlayer.Name, UDim2.new(1, -55, 0, 20), UDim2.new(0, 50, 0, 8))
    userName.Font = Enum.Font.GothamBold
    userName.TextSize = 13
    userName.TextXAlignment = Enum.TextXAlignment.Left
    userName.TextTruncate = Enum.TextTruncate.AtEnd
    
    local userStatus = CreateTextLabel(userProfile, "Online", UDim2.new(1, -55, 0, 15), UDim2.new(0, 50, 0, 26))
    userStatus.TextColor3 = CurrentTheme.Placeholder
    userStatus.TextSize = 11
    userStatus.TextXAlignment = Enum.TextXAlignment.Left
    
    -- Content area
    local contentArea = CreateFrame(mainFrame, UDim2.new(1, -140, 1, -60), UDim2.new(0, 140, 0, 60))
    contentArea.BackgroundTransparency = 1
    
    -- Top bar
    local topBar = CreateFrame(contentArea, UDim2.new(1, 0, 0, 40), UDim2.new(0, 0, 0, 0))
    CreateUICorner(topBar, 6)
    
    -- Newest dropdown
    local newestBtn = CreateTextButton(topBar, "Newest ▼", UDim2.new(0, 80, 0, 28), UDim2.new(0, 10, 0, 6))
    newestBtn.BackgroundColor3 = CurrentTheme.Button
    CreateUICorner(newestBtn, 4)
    
    -- Add Friend button
    local addFriendBtn = CreateTextButton(topBar, "+ Add Friend", UDim2.new(0, 90, 0, 28), UDim2.new(0, 100, 0, 6))
    addFriendBtn.BackgroundColor3 = CurrentTheme.Button
    CreateUICorner(addFriendBtn, 4)
    
    -- Friend Requests button with badge
    local friendReqBtn = CreateTextButton(topBar, "Friend Requests", UDim2.new(0, 110, 0, 28), UDim2.new(0, 200, 0, 6))
    friendReqBtn.BackgroundColor3 = CurrentTheme.Button
    CreateUICorner(friendReqBtn, 4)
    
    local badge = Instance.new("Frame")
    badge.Name = "Badge"
    badge.Size = UDim2.new(0, 18, 0, 18)
    badge.Position = UDim2.new(1, -8, 0, -8)
    badge.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
    badge.BorderSizePixel = 0
    badge.Parent = friendReqBtn
    CreateUICorner(badge, 9)
    
    local badgeLabel = CreateTextLabel(badge, "3", UDim2.new(1, 0, 1, 0))
    badgeLabel.Font = Enum.Font.GothamBold
    badgeLabel.TextSize = 10
    
    -- Search icon
    local searchIcon = Instance.new("TextButton")
    searchIcon.Name = "SearchIcon"
    searchIcon.Size = UDim2.new(0, 28, 0, 28)
    searchIcon.Position = UDim2.new(1, -70, 0, 6)
    searchIcon.BackgroundTransparency = 1
    searchIcon.Text = "🔍"
    searchIcon.TextColor3 = CurrentTheme.Placeholder
    searchIcon.Font = Enum.Font.Gotham
    searchIcon.TextSize = 16
    searchIcon.Parent = topBar
    
    -- Settings icon
    local settingsIcon = Instance.new("TextButton")
    settingsIcon.Name = "SettingsIcon"
    settingsIcon.Size = UDim2.new(0, 28, 0, 28)
    settingsIcon.Position = UDim2.new(1, -36, 0, 6)
    settingsIcon.BackgroundTransparency = 1
    settingsIcon.Text = "⚙"
    settingsIcon.TextColor3 = CurrentTheme.Placeholder
    settingsIcon.Font = Enum.Font.Gotham
    settingsIcon.TextSize = 16
    settingsIcon.Parent = topBar
    
    -- Tab content area
    local tabContent = CreateFrame(contentArea, UDim2.new(1, 0, 1, -45), UDim2.new(0, 0, 0, 45))
    tabContent.BackgroundTransparency = 1
    
    -- Window object
    local window = {
        MainFrame = mainFrame,
        ScreenGui = screenGui,
        Header = header,
        Sidebar = sidebar,
        TabContainer = tabContainer,
        TabLayout = tabLayout,
        ContentArea = contentArea,
        TabContent = tabContent,
        TopBar = topBar,
        UserProfile = userProfile,
        Keybind = config.Keybind or "RightControl",
        ConfigFolder = config.ConfigFolder or "NeverLoseConfigs",
        Tabs = {},
        CurrentTab = nil,
        MenuIcon = nil,
        WatermarkObj = nil,
        UserSettings = {}
    }
    
    -- Toggle interface
    function window:ToggleInterface()
        self.MainFrame.Visible = not self.MainFrame.Visible
    end
    
    -- Set size
    function window:SetSize(size)
        self.MainFrame.Size = size
        self.MainFrame.Position = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2)
    end
    
    -- Attach menu icon
    function window:AttachMenuIcon(menuIcon)
        self.MenuIcon = menuIcon
        menuIcon.ToggleCallback = function()
            self:ToggleInterface()
        end
    end
    
    -- AddTabLabel
    function window:AddTabLabel(text)
        local label = Instance.new("TextLabel")
        label.Name = "TabLabel"
        label.Size = UDim2.new(1, -10, 0, 20)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = CurrentTheme.Placeholder
        label.Font = Enum.Font.GothamBold
        label.TextSize = 11
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = self.TabContainer
        return label
    end
    
    -- AddTab
    function window:AddTab(config)
        config = config or {}
        
        local tabBtn = Instance.new("TextButton")
        tabBtn.Name = "Tab_" .. (config.Name or "Tab")
        tabBtn.Size = UDim2.new(1, -10, 0, 35)
        tabBtn.BackgroundTransparency = 1
        tabBtn.Text = ""
        tabBtn.BorderSizePixel = 0
        tabBtn.Parent = self.TabContainer
        
        local tabIcon = Instance.new("TextLabel")
        tabIcon.Name = "Icon"
        tabIcon.Size = UDim2.new(0, 20, 0, 20)
        tabIcon.Position = UDim2.new(0, 10, 0.5, -10)
        tabIcon.BackgroundTransparency = 1
        tabIcon.Text = GetIcon(config.Icon or "star")
        tabIcon.TextColor3 = CurrentTheme.Placeholder
        tabIcon.Font = Enum.Font.Gotham
        tabIcon.TextSize = 16
        tabIcon.TextXAlignment = Enum.TextXAlignment.Center
        tabIcon.TextYAlignment = Enum.TextYAlignment.Center
        tabIcon.Parent = tabBtn
        
        local tabName = Instance.new("TextLabel")
        tabName.Name = "Name"
        tabName.Size = UDim2.new(1, -40, 1, 0)
        tabName.Position = UDim2.new(0, 35, 0, 0)
        tabName.BackgroundTransparency = 1
        tabName.Text = config.Name or "Tab"
        tabName.TextColor3 = CurrentTheme.Placeholder
        tabName.Font = Enum.Font.Gotham
        tabName.TextSize = 13
        tabName.TextXAlignment = Enum.TextXAlignment.Left
        tabName.TextYAlignment = Enum.TextYAlignment.Center
        tabName.Parent = tabBtn
        
        -- Tab content frame
        local tabFrame = Instance.new("Frame")
        tabFrame.Name = "TabContent_" .. (config.Name or "Tab")
        tabFrame.Size = UDim2.new(1, 0, 1, 0)
        tabFrame.BackgroundTransparency = 1
        tabFrame.Visible = false
        tabFrame.Parent = self.TabContent
        
        local tabType = config.Type or "Double"
        local leftColumn, rightColumn
        
        if tabType == "Double" then
            leftColumn = CreateScrollingFrame(tabFrame, UDim2.new(0.5, -5, 1, 0), UDim2.new(0, 0, 0, 0))
            rightColumn = CreateScrollingFrame(tabFrame, UDim2.new(0.5, -5, 1, 0), UDim2.new(0.5, 5, 0, 0))
        else
            leftColumn = CreateScrollingFrame(tabFrame, UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0))
        end
        
        CreateUIPadding(leftColumn, 5, 5, 5, 5)
        if rightColumn then
            CreateUIPadding(rightColumn, 5, 5, 5, 5)
        end
        
        local leftLayout = Instance.new("UIListLayout")
        leftLayout.Padding = UDim.new(0, 8)
        leftLayout.Parent = leftColumn
        
        local rightLayout
        if rightColumn then
            rightLayout = Instance.new("UIListLayout")
            rightLayout.Padding = UDim.new(0, 8)
            rightLayout.Parent = rightColumn
        end
        
        local tab = {
            Button = tabBtn,
            Icon = tabIcon,
            NameLabel = tabName,
            Frame = tabFrame,
            LeftColumn = leftColumn,
            RightColumn = rightColumn,
            LeftLayout = leftLayout,
            RightLayout = rightLayout,
            Sections = {},
            Window = window
        }
        
        -- Click handler
        tabBtn.MouseButton1Click:Connect(function()
            -- Hide all tabs
            for _, t in pairs(window.Tabs) do
                t.Frame.Visible = false
                t.Icon.TextColor3 = CurrentTheme.Placeholder
                t.NameLabel.TextColor3 = CurrentTheme.Placeholder
                t.Button.BackgroundColor3 = Color3.fromRGB(1, 1, 1)
                t.Button.BackgroundTransparency = 1
            end
            -- Show this tab
            tab.Frame.Visible = true
            tab.Icon.TextColor3 = CurrentTheme.Accent
            tab.NameLabel.TextColor3 = CurrentTheme.Text
            tab.Button.BackgroundColor3 = CurrentTheme.Surface
            tab.Button.BackgroundTransparency = 0
            window.CurrentTab = tab
        end)
        
        table.insert(window.Tabs, tab)
        return tab
    end
    
    -- Watermark
    function window:Watermark()
        local screenGui = Instance.new("ScreenGui")
        screenGui.Name = "NeverLose_Watermark"
        screenGui.ResetOnSpawn = false
        screenGui.Parent = game:GetService("CoreGui")
        
        local watermark = Instance.new("Frame")
        watermark.Name = "Watermark"
        watermark.Size = UDim2.new(0, 200, 0, 25)
        watermark.Position = UDim2.new(1, -210, 0, 10)
        watermark.BackgroundColor3 = CurrentTheme.Surface
        watermark.BorderSizePixel = 0
        watermark.Parent = screenGui
        watermark.Visible = false
        CreateUICorner(watermark, 12)
        CreateUIStroke(watermark, CurrentTheme.Accent, 1)
        
        local layout = Instance.new("UIListLayout")
        layout.FillDirection = Enum.FillDirection.Horizontal
        layout.Padding = UDim.new(0, 8)
        layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
        layout.VerticalAlignment = Enum.VerticalAlignment.Center
        layout.Parent = watermark
        
        local wmObj = {
            Frame = watermark,
            ScreenGui = screenGui,
            Blocks = {}
        }
        
        function wmObj:AddBlock(icon, text)
            local block = Instance.new("Frame")
            block.Name = "Block"
            block.Size = UDim2.new(0, 60, 0, 20)
            block.BackgroundTransparency = 1
            block.Parent = watermark
            
            local iconLabel = Instance.new("TextLabel")
            iconLabel.Name = "Icon"
            iconLabel.Size = UDim2.new(0, 16, 0, 16)
            iconLabel.Position = UDim2.new(0, 0, 0.5, -8)
            iconLabel.BackgroundTransparency = 1
            iconLabel.Text = GetIcon(icon)
            iconLabel.TextColor3 = CurrentTheme.Accent
            iconLabel.Font = Enum.Font.Gotham
            iconLabel.TextSize = 12
            iconLabel.TextXAlignment = Enum.TextXAlignment.Center
            iconLabel.TextYAlignment = Enum.TextYAlignment.Center
            iconLabel.Parent = block
            
            local textLabel = Instance.new("TextLabel")
            textLabel.Name = "Text"
            textLabel.Size = UDim2.new(1, -20, 1, 0)
            textLabel.Position = UDim2.new(0, 18, 0, 0)
            textLabel.BackgroundTransparency = 1
            textLabel.Text = text or ""
            textLabel.TextColor3 = CurrentTheme.Text
            textLabel.Font = Enum.Font.Gotham
            textLabel.TextSize = 11
            textLabel.TextXAlignment = Enum.TextXAlignment.Left
            textLabel.TextYAlignment = Enum.TextYAlignment.Center
            textLabel.Parent = block
            
            local blockObj = {
                Frame = block,
                IconLabel = iconLabel,
                TextLabel = textLabel
            }
            
            function blockObj:SetText(newText)
                self.TextLabel.Text = newText
            end
            
            function blockObj:Input(callback)
                block.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        if callback then
                            callback()
                        else
                            window:ToggleInterface()
                        end
                    end
                end)
            end
            
            table.insert(wmObj.Blocks, blockObj)
            return blockObj
        end
        
        function wmObj:SetRender(visible)
            self.Frame.Visible = visible
        end
        
        self.WatermarkObj = wmObj
        table.insert(Watermarks, wmObj)
        return wmObj
    end
    
    -- Keybind handling
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if gameProcessed then return end
        if input.KeyCode == Enum.KeyCode[window.Keybind] then
            window:ToggleInterface()
        end
    end)
    
    table.insert(Windows, window)
    return window
end

-- Tab: AddSection
function NeverLose:AddSection(tab, config)
    config = config or {}
    
    local position = config.Position or "left"
    local column = position == "right" and tab.RightColumn or tab.LeftColumn
    
    local section = Instance.new("Frame")
    section.Name = "Section_" .. (config.Name or "Section")
    section.Size = UDim2.new(1, 0, 0, 30)
    section.BackgroundColor3 = CurrentTheme.Surface
    section.BorderSizePixel = 0
    section.Parent = column
    CreateUICorner(section, 6)
    
    local sectionLabel = CreateTextLabel(section, config.Name or "SECTION", UDim2.new(1, -10, 1, 0), UDim2.new(0, 5, 0, 0))
    sectionLabel.Font = Enum.Font.GothamBold
    sectionLabel.TextSize = 12
    sectionLabel.TextXAlignment = Enum.TextXAlignment.Left
    
    local sectionObj = {
        Frame = section,
        Label = sectionLabel,
        Column = column,
        Elements = {},
        Tab = tab
    }
    
    -- Element methods
    function sectionObj:AddLabel(text)
        local label = CreateTextLabel(self.Column, text or "", UDim2.new(1, 0, 0, 20))
        label.TextColor3 = CurrentTheme.Placeholder
        label.TextSize = 12
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.LayoutOrder = #self.Column:GetChildren()
        table.insert(self.Elements, label)
        return label
    end
    
    function sectionObj:AddToggle(config)
        config = config or {}
        
        local toggleFrame = Instance.new("Frame")
        toggleFrame.Name = "Toggle"
        toggleFrame.Size = UDim2.new(1, 0, 0, 25)
        toggleFrame.BackgroundTransparency = 1
        toggleFrame.Parent = self.Column
        toggleFrame.LayoutOrder = #self.Column:GetChildren()
        
        local toggleBtn = Instance.new("TextButton")
        toggleBtn.Name = "Button"
        toggleBtn.Size = UDim2.new(0, 18, 0, 18)
        toggleBtn.Position = UDim2.new(0, 0, 0.5, -9)
        toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
        toggleBtn.BorderSizePixel = 0
        toggleBtn.Text = ""
        toggleBtn.Parent = toggleFrame
        CreateUICorner(toggleBtn, 4)
        
        local toggleLabel = CreateTextLabel(toggleFrame, config.Name or "Toggle", UDim2.new(1, -25, 1, 0), UDim2.new(0, 25, 0, 0))
        toggleLabel.TextSize = 13
        toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
        
        local state = config.Default or false
        local callback = config.Callback or function() end
        
        local function updateToggle()
            if state then
                toggleBtn.BackgroundColor3 = CurrentTheme.Accent
            else
                toggleBtn.BackgroundColor3 = Color3.fromRGB(60, 60, 70)
            end
        end
        
        updateToggle()
        
        toggleBtn.MouseButton1Click:Connect(function()
            state = not state
            updateToggle()
            callback(state)
        end)
        
        local toggleObj = {
            Frame = toggleFrame,
            Button = toggleBtn,
            Label = toggleLabel,
            State = state
        }
        
        function toggleObj:SetState(newState)
            state = newState
            updateToggle()
        end
        
        function toggleObj:GetState()
            return state
        end
        
        table.insert(self.Elements, toggleObj)
        return toggleObj
    end
    
    function sectionObj:AddButton(config)
        config = config or {}
        
        local btn = CreateTextButton(self.Column, config.Name or "Button", UDim2.new(1, 0, 0, 28))
        btn.LayoutOrder = #self.Column:GetChildren()
        btn.BackgroundColor3 = CurrentTheme.Button
        
        local callback = config.Callback or function() end
        
        btn.MouseButton1Click:Connect(function()
            callback()
        end)
        
        local btnObj = {
            Button = btn
        }
        
        table.insert(self.Elements, btnObj)
        return btnObj
    end
    
    function sectionObj:AddSlider(config)
        config = config or {}
        
        local sliderFrame = Instance.new("Frame")
        sliderFrame.Name = "Slider"
        sliderFrame.Size = UDim2.new(1, 0, 0, 40)
        sliderFrame.BackgroundTransparency = 1
        sliderFrame.Parent = self.Column
        sliderFrame.LayoutOrder = #self.Column:GetChildren()
        
        local nameLabel = CreateTextLabel(sliderFrame, config.Name or "Slider", UDim2.new(1, 0, 0, 18))
        nameLabel.TextSize = 13
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        
        local valueLabel = CreateTextLabel(sliderFrame, tostring(config.Default or config.Min or 0), UDim2.new(0, 40, 0, 18), UDim2.new(1, -40, 0, 0))
        valueLabel.TextSize = 13
        valueLabel.TextXAlignment = Enum.TextXAlignment.Right
        
        local sliderBg = Instance.new("Frame")
        sliderBg.Name = "SliderBg"
        sliderBg.Size = UDim2.new(1, 0, 0, 6)
        sliderBg.Position = UDim2.new(0, 0, 0, 22)
        sliderBg.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
        sliderBg.BorderSizePixel = 0
        sliderBg.Parent = sliderFrame
        CreateUICorner(sliderBg, 3)
        
        local sliderFill = Instance.new("Frame")
        sliderFill.Name = "Fill"
        sliderFill.Size = UDim2.new(0, 0, 1, 0)
        sliderFill.BackgroundColor3 = CurrentTheme.Accent
        sliderFill.BorderSizePixel = 0
        sliderFill.Parent = sliderBg
        CreateUICorner(sliderFill, 3)
        
        local sliderBtn = Instance.new("TextButton")
        sliderBtn.Name = "SliderButton"
        sliderBtn.Size = UDim2.new(1, 0, 1, 0)
        sliderBtn.BackgroundTransparency = 1
        sliderBtn.Text = ""
        sliderBtn.Parent = sliderBg
        
        local minVal = config.Min or 0
        local maxVal = config.Max or 100
        local currentVal = config.Default or minVal
        local callback = config.Callback or function() end
        
        local function updateSlider()
            local percent = (currentVal - minVal) / (maxVal - minVal)
            sliderFill.Size = UDim2.new(percent, 0, 1, 0)
            valueLabel.Text = tostring(math.floor(currentVal * 100) / 100)
        end
        
        updateSlider()
        
        local dragging = false
        
        sliderBtn.MouseButton1Down:Connect(function()
            dragging = true
        end)
        
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                dragging = false
            end
        end)
        
        sliderBtn.MouseMoved:Connect(function(x, y)
            if dragging then
                local sliderSize = sliderBg.AbsoluteSize.X
                local mousePos = x - sliderBg.AbsolutePosition.X
                local percent = math.clamp(mousePos / sliderSize, 0, 1)
                currentVal = minVal + (maxVal - minVal) * percent
                updateSlider()
                callback(currentVal)
            end
        end)
        
        local sliderObj = {
            Frame = sliderFrame,
            ValueLabel = valueLabel,
            Value = currentVal
        }
        
        function sliderObj:SetValue(val)
            currentVal = math.clamp(val, minVal, maxVal)
            updateSlider()
        end
        
        function sliderObj:GetValue()
            return currentVal
        end
        
        table.insert(self.Elements, sliderObj)
        return sliderObj
    end
    
    function sectionObj:AddDropdown(config)
        config = config or {}
        
        local dropdownFrame = Instance.new("Frame")
        dropdownFrame.Name = "Dropdown"
        dropdownFrame.Size = UDim2.new(1, 0, 0, 30)
        dropdownFrame.BackgroundTransparency = 1
        dropdownFrame.Parent = self.Column
        dropdownFrame.LayoutOrder = #self.Column:GetChildren()
        
        local dropdownBtn = Instance.new("TextButton")
        dropdownBtn.Name = "Button"
        dropdownBtn.Size = UDim2.new(1, 0, 0, 28)
        dropdownBtn.BackgroundColor3 = CurrentTheme.Surface
        dropdownBtn.BorderSizePixel = 0
        dropdownBtn.Text = ""
        dropdownBtn.Parent = dropdownFrame
        CreateUICorner(dropdownBtn, 4)
        
        local selectedLabel = CreateTextLabel(dropdownBtn, config.Default or config.Options[1] or "Select", UDim2.new(1, -30, 1, 0), UDim2.new(0, 10, 0, 0))
        selectedLabel.TextSize = 13
        selectedLabel.TextXAlignment = Enum.TextXAlignment.Left
        
        local arrowLabel = CreateTextLabel(dropdownBtn, "▼", UDim2.new(0, 20, 1, 0), UDim2.new(1, -25, 0, 0))
        arrowLabel.TextSize = 10
        
        local optionsList = Instance.new("Frame")
        optionsList.Name = "OptionsList"
        optionsList.Size = UDim2.new(1, 0, 0, 0)
        optionsList.Position = UDim2.new(0, 0, 1, 5)
        optionsList.BackgroundColor3 = CurrentTheme.Surface
        optionsList.BorderSizePixel = 0
        optionsList.Visible = false
        optionsList.Parent = dropdownFrame
        CreateUICorner(optionsList, 4)
        CreateUIStroke(optionsList, CurrentTheme.Outline, 1)
        
        local optionsLayout = Instance.new("UIListLayout")
        optionsLayout.Parent = optionsList
        
        local isOpen = false
        local selected = config.Default or config.Options[1] or "Select"
        local options = config.Options or {}
        local callback = config.Callback or function() end
        
        local function updateOptions()
            for _, child in pairs(optionsList:GetChildren()) do
                if child:IsA("TextButton") then
                    child:Destroy()
                end
            end
            
            for i, option in pairs(options) do
                local optBtn = Instance.new("TextButton")
                optBtn.Name = "Option_" .. i
                optBtn.Size = UDim2.new(1, 0, 0, 25)
                optBtn.BackgroundTransparency = 1
                optBtn.Text = option
                optBtn.TextColor3 = CurrentTheme.Text
                optBtn.Font = Enum.Font.Gotham
                optBtn.TextSize = 13
                optBtn.TextXAlignment = Enum.TextXAlignment.Left
                optBtn.Parent = optionsList
                
                optBtn.MouseButton1Click:Connect(function()
                    selected = option
                    selectedLabel.Text = option
                    isOpen = false
                    optionsList.Visible = false
                    arrowLabel.Text = "▼"
                    callback(option)
                end)
                
                optBtn.MouseEnter:Connect(function()
                    optBtn.BackgroundColor3 = CurrentTheme.Button
                end)
                
                optBtn.MouseLeave:Connect(function()
                    optBtn.BackgroundTransparency = 1
                end)
            end
            
            optionsList.Size = UDim2.new(1, 0, 0, #options * 25)
        end
        
        updateOptions()
        
        dropdownBtn.MouseButton1Click:Connect(function()
            isOpen = not isOpen
            optionsList.Visible = isOpen
            arrowLabel.Text = isOpen and "▲" or "▼"
        end)
        
        local dropdownObj = {
            Frame = dropdownFrame,
            Button = dropdownBtn,
            SelectedLabel = selectedLabel,
            OptionsList = optionsList
        }
        
        function dropdownObj:SetOption(option)
            selected = option
            selectedLabel.Text = option
            callback(option)
        end
        
        function dropdownObj:GetOption()
            return selected
        end
        
        function dropdownObj:Refresh(newOptions)
            options = newOptions or options
            updateOptions()
        end
        
        table.insert(self.Elements, dropdownObj)
        return dropdownObj
    end
    
    function sectionObj:AddInput(config)
        config = config or {}
        
        local inputFrame = Instance.new("Frame")
        inputFrame.Name = "Input"
        inputFrame.Size = UDim2.new(1, 0, 0, 35)
        inputFrame.BackgroundTransparency = 1
        inputFrame.Parent = self.Column
        inputFrame.LayoutOrder = #self.Column:GetChildren()
        
        local nameLabel = CreateTextLabel(inputFrame, config.Name or "Input", UDim2.new(1, 0, 0, 18))
        nameLabel.TextSize = 13
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        
        local inputBox = Instance.new("TextBox")
        inputBox.Name = "InputBox"
        inputBox.Size = UDim2.new(1, 0, 0, 25)
        inputBox.Position = UDim2.new(0, 0, 0, 18)
        inputBox.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        inputBox.BorderSizePixel = 0
        inputBox.Text = config.Default or ""
        inputBox.PlaceholderText = config.Placeholder or "Enter text..."
        inputBox.PlaceholderColor3 = CurrentTheme.Placeholder
        inputBox.TextColor3 = CurrentTheme.Text
        inputBox.Font = Enum.Font.Gotham
        inputBox.TextSize = 13
        inputBox.ClearTextOnFocus = false
        inputBox.Parent = inputFrame
        CreateUICorner(inputBox, 4)
        CreateUIPadding(inputBox, 8, 0, 8, 0)
        
        local callback = config.Callback or function() end
        
        inputBox.FocusLost:Connect(function(enterPressed)
            callback(inputBox.Text, enterPressed)
        end)
        
        local inputObj = {
            Frame = inputFrame,
            InputBox = inputBox
        }
        
        function inputObj:SetText(text)
            self.InputBox.Text = text
        end
        
        function inputObj:GetText()
            return self.InputBox.Text
        end
        
        table.insert(self.Elements, inputObj)
        return inputObj
    end
    
    function sectionObj:AddKeybind(config)
        config = config or {}
        
        local keybindFrame = Instance.new("Frame")
        keybindFrame.Name = "Keybind"
        keybindFrame.Size = UDim2.new(1, 0, 0, 25)
        keybindFrame.BackgroundTransparency = 1
        keybindFrame.Parent = self.Column
        keybindFrame.LayoutOrder = #self.Column:GetChildren()
        
        local nameLabel = CreateTextLabel(keybindFrame, config.Name or "Keybind", UDim2.new(1, -80, 1, 0), UDim2.new(0, 0, 0, 0))
        nameLabel.TextSize = 13
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        
        local keybindBtn = Instance.new("TextButton")
        keybindBtn.Name = "KeybindButton"
        keybindBtn.Size = UDim2.new(0, 75, 0, 20)
        keybindBtn.Position = UDim2.new(1, -80, 0.5, -10)
        keybindBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 40)
        keybindBtn.BorderSizePixel = 0
        keybindBtn.Text = config.Default or "None"
        keybindBtn.TextColor3 = CurrentTheme.Accent
        keybindBtn.Font = Enum.Font.Gotham
        keybindBtn.TextSize = 12
        keybindBtn.Parent = keybindFrame
        CreateUICorner(keybindBtn, 4)
        
        local isBinding = false
        local currentKey = config.Default or "None"
        local callback = config.Callback or function() end
        
        keybindBtn.MouseButton1Click:Connect(function()
            if isBinding then
                isBinding = false
                keybindBtn.Text = currentKey
                return
            end
            
            isBinding = true
            keybindBtn.Text = "..."
            
            local inputConnection
            inputConnection = UserInputService.InputBegan:Connect(function(input, gameProcessed)
                if gameProcessed then return end
                if input.UserInputType == Enum.UserInputType.Keyboard then
                    currentKey = input.KeyCode.Name
                    keybindBtn.Text = currentKey
                    isBinding = false
                    inputConnection:Disconnect()
                    callback(currentKey)
                elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                    isBinding = false
                    keybindBtn.Text = currentKey
                    inputConnection:Disconnect()
                end
            end)
        end)
        
        local keybindObj = {
            Frame = keybindFrame,
            Button = keybindBtn
        }
        
        function keybindObj:SetKey(key)
            currentKey = key
            self.Button.Text = key
        end
        
        function keybindObj:GetKey()
            return currentKey
        end
        
        table.insert(self.Elements, keybindObj)
        return keybindObj
    end
    
    function sectionObj:AddColorPicker(config)
        config = config or {}
        
        local colorFrame = Instance.new("Frame")
        colorFrame.Name = "ColorPicker"
        colorFrame.Size = UDim2.new(1, 0, 0, 25)
        colorFrame.BackgroundTransparency = 1
        colorFrame.Parent = self.Column
        colorFrame.LayoutOrder = #self.Column:GetChildren()
        
        local nameLabel = CreateTextLabel(colorFrame, config.Name or "Color", UDim2.new(1, -50, 1, 0), UDim2.new(0, 0, 0, 0))
        nameLabel.TextSize = 13
        nameLabel.TextXAlignment = Enum.TextXAlignment.Left
        
        local colorBtn = Instance.new("TextButton")
        colorBtn.Name = "ColorButton"
        colorBtn.Size = UDim2.new(0, 40, 0, 20)
        colorBtn.Position = UDim2.new(1, -45, 0.5, -10)
        colorBtn.BackgroundColor3 = config.Default or Color3.fromRGB(255, 255, 255)
        colorBtn.BorderSizePixel = 0
        colorBtn.Text = ""
        colorBtn.Parent = colorFrame
        CreateUICorner(colorBtn, 4)
        
        local currentColor = config.Default or Color3.fromRGB(255, 255, 255)
        local callback = config.Callback or function() end
        
        colorBtn.MouseButton1Click:Connect(function()
            -- Simple color picker (opens a basic picker)
            local pickerGui = Instance.new("ScreenGui")
            pickerGui.Name = "ColorPickerGui"
            pickerGui.ResetOnSpawn = false
            pickerGui.Parent = game:GetService("CoreGui")
            
            local pickerFrame = Instance.new("Frame")
            pickerFrame.Name = "Picker"
            pickerFrame.Size = UDim2.new(0, 200, 0, 150)
            pickerFrame.Position = UDim2.new(0.5, -100, 0.5, -75)
            pickerFrame.BackgroundColor3 = CurrentTheme.Surface
            pickerFrame.BorderSizePixel = 0
            pickerFrame.Parent = pickerGui
            CreateUICorner(pickerFrame, 8)
            CreateUIStroke(pickerFrame, CurrentTheme.Outline, 1)
            
            -- Preset colors
            local presets = {
                Color3.fromRGB(255, 0, 0),
                Color3.fromRGB(0, 255, 0),
                Color3.fromRGB(0, 0, 255),
                Color3.fromRGB(255, 255, 0),
                Color3.fromRGB(255, 0, 255),
                Color3.fromRGB(0, 255, 255),
                Color3.fromRGB(255, 128, 0),
                Color3.fromRGB(128, 0, 255),
                Color3.fromRGB(255, 255, 255),
                Color3.fromRGB(128, 128, 128),
                Color3.fromRGB(0, 0, 0),
                CurrentTheme.Accent
            }
            
            local presetLayout = Instance.new("UIGridLayout")
            presetLayout.CellSize = UDim2.new(0, 40, 0, 40)
            presetLayout.CellPadding = UDim2.new(0, 5, 0, 5)
            presetLayout.Parent = pickerFrame
            
            for i, color in pairs(presets) do
                local presetBtn = Instance.new("TextButton")
                presetBtn.Size = UDim2.new(0, 40, 0, 40)
                presetBtn.BackgroundColor3 = color
                presetBtn.BorderSizePixel = 0
                presetBtn.Text = ""
                presetBtn.Parent = pickerFrame
                CreateUICorner(presetBtn, 6)
                
                presetBtn.MouseButton1Click:Connect(function()
                    currentColor = color
                    colorBtn.BackgroundColor3 = color
                    callback(color)
                    pickerGui:Destroy()
                end)
            end
            
            -- Close on click outside
            pickerFrame.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    pickerGui:Destroy()
                end
            end)
        end)
        
        local colorObj = {
            Frame = colorFrame,
            Button = colorBtn
        }
        
        function colorObj:SetColor(color)
            currentColor = color
            self.Button.BackgroundColor3 = color
        end
        
        function colorObj:GetColor()
            return currentColor
        end
        
        table.insert(self.Elements, colorObj)
        return colorObj
    end
    
    table.insert(tab.Sections, sectionObj)
    return sectionObj
end

-- Fire keybind globally
function NeverLose:FireKeybind()
    for _, window in pairs(Windows) do
        window:ToggleInterface()
    end
end

return NeverLose
