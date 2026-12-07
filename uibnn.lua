--[[
    RealKid-style UI  |  chỉ có GIAO DIỆN (không có chức năng farm/script nào)
    Dựng theo ảnh mẫu (cửa sổ 753x430 ứng với 1506x859 px, 1 đơn vị = 2 px)

    BẢN SỬA so với bản cũ:
    - Viền cửa sổ: chỉ còn 1 đường viền mảnh xám ngả vàng (đã XÓA lớp vệt sáng trắng dày bên ngoài)
    - Logo góc trái: có thể truyền cfg.Logo = "rbxassetid://ID"; không có thì vẽ chữ R nghiêng
    - Nút bật/tắt (hình ngựa): đúng cỡ 66x60, sát mép trên như ảnh; truyền cfg.ToggleIcon = "rbxassetid://ID"
      (không có thì dùng chữ R làm tạm)

    Logo + icon ngựa là ẢNH trong game nên phải có ID asset mới giống 100%.
    Nếu chữ còn to/nhỏ hơn ảnh một chút: chỉnh TEXT_CAL (to hơn => tăng, nhỏ hơn => giảm)
]]

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local TextService = game:GetService("TextService")

local UI = {}
local Window, Tab, Section = {}, {}, {}
Window.__index, Tab.__index, Section.__index = Window, Tab, Section

-- ============================== MÀU / ĐỘ MỜ / FONT ==============================
local C = {
    Window  = Color3.fromRGB(6, 8, 24),
    Panel   = Color3.fromRGB(10, 11, 16),
    RPanel  = Color3.fromRGB(33, 34, 41),   -- panel phải: xám đậm (đo từ ảnh zoom)
    Line    = Color3.fromRGB(175, 178, 186),  -- viền khung script + đường kẻ header: xám trắng nhạt, mảnh
    TabLine = Color3.fromRGB(235, 235, 235), -- viền trắng mỏng của 2 tab (sidebar / panel phải)
    CardBg  = Color3.fromRGB(9, 10, 13),
    Row     = Color3.fromRGB(34, 35, 42),
    RowDown = Color3.fromRGB(52, 53, 62),
    Input   = Color3.fromRGB(44, 46, 53),
    Border  = Color3.fromRGB(70, 76, 96),
    Edge    = Color3.fromRGB(76, 82, 100),
    Glow    = Color3.fromRGB(228, 232, 255),
    PanelEdge = Color3.fromRGB(84, 92, 116),
    Accent  = Color3.fromRGB(16, 158, 255),
    AccentD = Color3.fromRGB(0, 120, 225),
    Text    = Color3.fromRGB(255, 255, 255),
    Sub     = Color3.fromRGB(226, 228, 234),
    InfoTxt = Color3.fromRGB(238, 239, 243),
    Mute    = Color3.fromRGB(205, 207, 213),
    Select  = Color3.fromRGB(26, 27, 33),
}
-- độ trong suốt (0 = đặc, 1 = trong hoàn toàn)
-- Panel = sidebar, RPanel = panel phải, Card = khung "Secret Quest Sea 1" chứa chữ
local T = {Main = 1, Panel = 0.13, RPanel = 0.1, Card = 0.05, Row = 0.03, Input = 0.05}

local F_B, F_M, F_R = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham
local F_INFO = F_R
local LEFT = Enum.TextXAlignment.Left
local AUTO_Y = Enum.AutomaticSize.Y

local ROW_W = 484
local ROW_GAP = 6
local INFO_GAP = 2

-- ---------- chữ cỡ lẻ ----------
local K = 5
local TEXT_CAL = 1.065
local BIG = Vector2.new(100000, 100000)

local function Measure(text, font, size)
    return TextService:GetTextSize(text, math.clamp(math.floor(size * K + 0.5), 1, 100), font, BIG).X / K / TEXT_CAL
end

local function Fit(font, samples, fallback)
    local ok, res = pcall(function()
        local target = 0
        for _, s in ipairs(samples) do target = target + s[2] end
        local function width(m)
            local w = 0
            for _, s in ipairs(samples) do w = w + TextService:GetTextSize(s[1], m, font, BIG).X end
            return w / K / TEXT_CAL
        end
        local est = math.floor(60 * target / width(60) + 0.5)
        local best, bestErr = est, math.huge
        for m = math.max(est - 3, 6), math.min(est + 3, 100) do
            local e = math.abs(width(m) - target)
            if e < bestErr then best, bestErr = m, e end
        end
        return best / K
    end)
    if ok and res and res >= 6 and res <= 33 then return res end
    return fallback
end

local S = {
    Win = Fit(F_B, {{"RealKid Hub : Blox Fruits", 195.5}}, 19),
    Side = Fit(F_B, {{"Stack Farming", 98}, {"PVP", 27.5}, {"Fishing/Slap Fish", 115}, {"Esp", 24.5}, {"Fruits / Raid", 81},
        {"Teleport Island", 100}, {"Stats", 34}, {"Sea Event", 66.5}, {"Settings", 56}, {"Discord Webhook", 121}}, 16),
    Search = Fit(F_M, {{"Search section or Functi", 165.5}}, 15),
    Page = Fit(F_B, {{"Auto Level 3000", 129}}, 20),
    Card = Fit(F_B, {{"Secret Quest Sea 1", 121.5}}, 16),
    Info = Fit(F_INFO, {{"Secret Quest Status", 129.5}, {"Hoàn thành: 16/39", 115.5}, {"Current Quest", 92},
        {"Đang làm: Sea1/SkyArea2/The Tyrant Awakens", 294.5}, {"Trạng thái: WaitingServerEvent", 201},
        {"Upcoming Secret Quest", 155}, {"Sea1/SkyArea2/The Tyrant Awakens", 224.5}, {"Đảo: Upper Skylands | Dormant", 202},
        {"Còn 97 giây", 75}}, 16),
    Title = Fit(F_B, {{"Auto Secret Quest", 127}, {"Auto Hop Secret Hint", 146}}, 17),
    Desc = Fit(F_B, {{"Hỗ trợ làm nhiệm vụ bí mật 39/39 quest", 273},
        {"Chỉ tìm quest hint chưa xong mỗi giờ khi có. Cần bật Auto", 402}, {"Secret Quest.", 94}}, 16),
}

S.Side = S.Side / 1.017
S.Card = S.Card / 1.034
S.Title = S.Title / 1.05
S.Desc = S.Desc / 1.065

-- ============================== HÀM PHỤ ==============================
local GUI_CLASSES = {Frame = true, TextLabel = true, TextButton = true, TextBox = true, ScrollingFrame = true, ImageLabel = true, ImageButton = true}

local function New(class, props, parent)
    local o = Instance.new(class)
    if GUI_CLASSES[class] then
        o.BorderSizePixel = 0
        if props.BackgroundColor3 == nil and props.BackgroundTransparency == nil then o.BackgroundTransparency = 1 end
        if class == "TextButton" then o.AutoButtonColor = false; o.Text = "" end
        if class == "ScrollingFrame" then o.ScrollBarThickness = 0 end
    end
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    return o
end
local function Corner(o, r) return New("UICorner", {CornerRadius = UDim.new(0, r)}, o) end
local function Stroke(o, color, th, tr) return New("UIStroke", {Color = color, Thickness = th or 1, Transparency = tr or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o) end
local function Pad(o, l, r, t, b)
    return New("UIPadding", {PaddingLeft = UDim.new(0, l or 0), PaddingRight = UDim.new(0, r or 0), PaddingTop = UDim.new(0, t or 0), PaddingBottom = UDim.new(0, b or 0)}, o)
end

-- viền 2 lớp: viền ngoài + 1 vòng viền mảnh lùi vào bên trong (như khung trong ảnh)
local function Layered(o, r, outer, th, tr, off, innerColor, innerTr)
    Stroke(o, outer, th, tr)
    local ring = New("Frame", {Position = UDim2.fromOffset(off, off), Size = UDim2.new(1, -off * 2, 1, -off * 2)}, o)
    Corner(ring, math.max(r - off, 2)); Stroke(ring, innerColor, 1, innerTr)
    return ring
end

local function T3(class, props, parent)
    local sz = props.TextSize
    props.TextSize = math.clamp(math.floor(sz * K + 0.5), 1, 100)
    local s = props.Size or UDim2.new()
    props.Size = UDim2.new(s.X.Scale * K, s.X.Offset * K, s.Y.Scale * K, s.Y.Offset * K)
    local o = New(class, props, parent)
    New("UIScale", {Scale = 1 / K}, o)
    return o
end

local function MagIcon(parent, size, color, pos)
    local h = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = pos, Size = UDim2.fromOffset(size, size)}, parent)
    local ring = New("Frame", {Position = UDim2.fromScale(0.04, 0.04), Size = UDim2.fromScale(0.66, 0.66)}, h)
    Corner(ring, 100); Stroke(ring, color, 1.6)
    local handle = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.8, 0.8), Size = UDim2.fromOffset(size * 0.46, 1.8), Rotation = 45, BackgroundColor3 = color}, h)
    Corner(handle, 100)
    return h
end

local function Wrap(text, font, size, width)
    local lines = {}
    for para in (tostring(text) .. "\n"):gmatch("(.-)\n") do
        local cur = ""
        for word in para:gmatch("%S+") do
            local try = (cur == "") and word or (cur .. " " .. word)
            if cur ~= "" and Measure(try, font, size) > width then
                table.insert(lines, cur); cur = word
            else cur = try end
        end
        table.insert(lines, cur)
    end
    return lines
end

local function GetParent()
    local ok, r = pcall(function() return gethui and gethui() end)
    if ok and r then return r end
    ok, r = pcall(function() return CoreGui.Name and CoreGui end)
    if ok and r then return r end
    return Players.LocalPlayer:WaitForChild("PlayerGui")
end

local function IsPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function IsMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end

local function Draggable(handle, target, conns)
    local st = {moved = false}
    local dragging, startIn, startPos = false, nil, nil
    handle.InputBegan:Connect(function(i)
        if IsPress(i) then
            dragging, startIn, startPos, st.moved = true, i.Position, target.Position, false
            i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    table.insert(conns, UIS.InputChanged:Connect(function(i)
        if dragging and IsMove(i) then
            local d = i.Position - startIn
            if d.Magnitude > 6 then st.moved = true end
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + math.floor(d.X + 0.5), startPos.Y.Scale, startPos.Y.Offset + math.floor(d.Y + 0.5)) -- làm tròn pixel để ánh sáng không nhấp nháy
        end
    end))
    return st
end

-- ============================== CỬA SỔ ==============================
function UI:CreateWindow(cfg)
    cfg = cfg or {}
    local W = setmetatable({Tabs = {}, Current = nil, _conns = {}, Highlight = cfg.SelectedHighlight == true}, Window)
    local guiName = cfg.Name or "RealKidUI"
    local parent = GetParent()
    pcall(function() local old = parent:FindFirstChild(guiName); if old then old:Destroy() end end)

    local gui = New("ScreenGui", {Name = guiName, ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999}, parent)
    W.Gui = gui

    local holder = New("Frame", {Name = "Holder", Size = UDim2.fromOffset(0, 0), Position = UDim2.fromScale(0.527, 0.568)}, gui)
    W.Holder = holder
    local main = New("Frame", {Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(753, 430), BackgroundColor3 = C.Window, BackgroundTransparency = T.Main}, holder)
    Corner(main, 6)
    -- viền khung script (xám ngả vàng, mảnh)
    Stroke(main, C.TabLine, 0.7, 0.1)
    -- ÁNH SÁNG TRẮNG TOẢ NHẠT DẦN: viền khung -> KHE trống (GAP) -> ánh sáng trắng dịu, mờ dần ra ngoài (không có đường viền cứng)
    do
        local GLOW_R = 0                            -- góc bo ánh sáng (0 = vuông, số lớn = bo tròn). Dùng thẳng số này, KHÔNG cộng off
        local GAP  = 6                              -- khe trống giữa viền khung script và ánh sáng (tăng = cách xa hơn)
        local FADE = {0.66, 0.78, 0.88, 0.94, 0.98}  -- độ trong suốt từng lớp, từ SÁT KHE ra NGOÀI. Số đầu nhỏ = trắng hơn; thêm số = toả rộng hơn
        for i, tr in ipairs(FADE) do
            local off = GAP + (i - 1)
            local ring = New("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(1, off * 2, 1, off * 2), ZIndex = 0}, main)
            Corner(ring, GLOW_R); Stroke(ring, C.Glow, 1, tr)
        end
    end
    local uiScale = New("UIScale", {}, main)

    -- ---------- header ----------
    local header = New("Frame", {Name = "Header", Size = UDim2.new(1, 0, 0, 30), Active = true}, main)
    local logo = New("Frame", {Position = UDim2.fromOffset(9, 2), Size = UDim2.fromOffset(28, 28), ZIndex = 10, BackgroundColor3 = Color3.fromRGB(8, 12, 30)}, main)
    Corner(logo, 14); Stroke(logo, Color3.fromRGB(45, 70, 130), 1.5)
    if cfg.Logo then
        local img = New("ImageLabel", {Size = UDim2.fromScale(1, 1), Image = cfg.Logo, ScaleType = Enum.ScaleType.Crop}, logo)
        Corner(img, 14)
    else
        -- chữ R nghiêng, xanh, giống logo hơn
        New("TextLabel", {Size = UDim2.fromScale(1, 1), Text = "<i>R</i>", RichText = true, Font = Enum.Font.GothamBlack, TextSize = 17, ZIndex = 6, TextColor3 = C.Accent}, logo)
    end
    local title = T3("TextLabel", {Position = UDim2.fromOffset(45, 0), Size = UDim2.new(1, -120, 1, 0), Font = F_B, TextSize = S.Win, TextColor3 = C.Text, RichText = true}, header)
    function W:SetTitle(name, sub)
        title.Text = '<font face="GothamBlack" color="rgb(16,158,255)">' .. tostring(name) .. '</font>' .. (sub and (" : " .. tostring(sub)) or "")
    end
    W:SetTitle(cfg.Title or "VzNam Hub", cfg.Sub)
    New("Frame", {Position = UDim2.fromOffset(0, 30), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.Line, BackgroundTransparency = 0.2}, main)
    Draggable(header, holder, W._conns)
    Draggable(logo, holder, W._conns)

    -- ---------- sidebar ----------
    local left = New("Frame", {Position = UDim2.fromOffset(6, 36), Size = UDim2.fromOffset(216, 390), BackgroundColor3 = C.Panel, BackgroundTransparency = T.Panel}, main)
    Corner(left, 5); Stroke(left, C.TabLine, 0.7, 0.1)
    local sbox = New("Frame", {Position = UDim2.fromOffset(6, 6), Size = UDim2.new(1, -12, 0, 30), BackgroundColor3 = C.Input, BackgroundTransparency = T.Input}, left)
    Corner(sbox, 6)
    MagIcon(sbox, 17, C.Text, UDim2.fromOffset(16, 15))
    local sInput = T3("TextBox", {Position = UDim2.fromOffset(35, 0), Size = UDim2.new(1, -35, 1, 0), Font = F_M, TextSize = S.Search, TextColor3 = C.Text,
        PlaceholderText = "Search section or Function", PlaceholderColor3 = C.Mute, Text = "", TextXAlignment = LEFT, ClearTextOnFocus = false, ClipsDescendants = true}, sbox)
    local list = New("ScrollingFrame", {Position = UDim2.fromOffset(0, 32), Size = UDim2.new(1, 0, 1, -32), AutomaticCanvasSize = AUTO_Y, CanvasSize = UDim2.new(), ScrollBarThickness = 2, ScrollBarImageColor3 = Color3.fromRGB(80, 85, 100)}, left)
    New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, list)
    Pad(list, 6, 6, 0, 0)
    W._list = list
    sInput:GetPropertyChangedSignal("Text"):Connect(function()
        local q = sInput.Text:lower()
        for _, t in ipairs(W.Tabs) do t.Button.Visible = (q == "" or t.Name:lower():find(q, 1, true) ~= nil) end
    end)

    -- ---------- panel phải ----------
    local right = New("Frame", {Position = UDim2.fromOffset(227, 36), Size = UDim2.fromOffset(520, 390), BackgroundColor3 = C.RPanel, BackgroundTransparency = T.RPanel}, main)
    Corner(right, 5) -- khung chức năng: không viền
    local pTitle = T3("TextLabel", {Position = UDim2.fromOffset(6, 0), Size = UDim2.new(1, -50, 0, 30), Font = F_B, TextSize = S.Page, TextColor3 = C.Text, TextXAlignment = LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, right)
    W._title = pTitle
    local cInput = New("TextBox", {Position = UDim2.fromOffset(6, 3), Size = UDim2.new(1, -44, 0, 24), BackgroundColor3 = C.Input, BackgroundTransparency = T.Input, Font = F_M, TextSize = 12, TextColor3 = C.Text,
        PlaceholderText = "Search...", PlaceholderColor3 = C.Mute, Text = "", TextXAlignment = LEFT, ClearTextOnFocus = false, Visible = false, ClipsDescendants = true}, right)
    Corner(cInput, 5); Pad(cInput, 8, 8, 0, 0)
    W._cinput = cInput
    local sBtn = New("TextButton", {Position = UDim2.new(1, -30, 0, 5), Size = UDim2.fromOffset(24, 24), BackgroundColor3 = C.Input, BackgroundTransparency = T.Input}, right)
    Corner(sBtn, 5)
    MagIcon(sBtn, 16, C.Text, UDim2.fromScale(0.5, 0.5))
    sBtn.Activated:Connect(function()
        local s = not cInput.Visible
        cInput.Visible, pTitle.Visible = s, not s
        if s then cInput:CaptureFocus() else cInput.Text = "" end
    end)
    cInput:GetPropertyChangedSignal("Text"):Connect(function()
        local t = W.Current; if not t then return end
        local q = cInput.Text:lower()
        for _, it in ipairs(t.Items) do it.Inst.Visible = (q == "" or it.Text:find(q, 1, true) ~= nil) end
    end)
    local pages = New("Frame", {Position = UDim2.fromOffset(6, 35), Size = UDim2.new(1, -21.5, 1, -35), ClipsDescendants = true}, right)
    W._pages = pages

    -- ---------- nút bật/tắt menu (hình ngựa) ----------
    -- cỡ 66x60, tràn lên mép trên màn hình như ảnh (đáy ~ y=55 đơn vị)
    local tog = New("TextButton", {Name = "ToggleBtn", Position = UDim2.new(0.341, -33, 0, -5), Size = UDim2.fromOffset(66, 60), BackgroundColor3 = Color3.fromRGB(8, 12, 28), BackgroundTransparency = 0.1}, gui)
    Corner(tog, 12); Stroke(tog, C.Accent, 2.5)
    local togScale = New("UIScale", {}, tog)
    if cfg.ToggleIcon or cfg.Logo then
        local im = New("ImageLabel", {Position = UDim2.fromOffset(8, 12), Size = UDim2.new(1, -16, 1, -20), Image = cfg.ToggleIcon or cfg.Logo, ScaleType = Enum.ScaleType.Fit}, tog)
        Corner(im, 8)
    else
        New("TextLabel", {Position = UDim2.fromOffset(0, 5), Size = UDim2.new(1, 0, 1, -5), Text = "R", Font = Enum.Font.GothamBlack, TextSize = 26, TextColor3 = Color3.new(1, 1, 1)}, tog)
    end
    local tst = Draggable(tog, tog, W._conns)
    tog.Activated:Connect(function() if not tst.moved then W:Toggle() end end)
    table.insert(W._conns, UIS.InputBegan:Connect(function(i, gp)
        if not gp and i.KeyCode == (cfg.Keybind or Enum.KeyCode.RightControl) then W:Toggle() end
    end))

    -- ---------- tự co giãn ----------
    local function rescale()
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or Vector2.new(1280, 720)
        local s = math.min(vp.Y * 0.80 / 430, vp.X * 0.63 / 753)
        local mobile = UIS.TouchEnabled and not UIS.KeyboardEnabled
        if not mobile then s = math.min(s, 1) end
        s = math.max(s, 0.35)
        uiScale.Scale = s; togScale.Scale = mobile and s or 1
    end
    rescale()
    if workspace.CurrentCamera then table.insert(W._conns, workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(rescale)) end

    return W
end

function Window:Toggle(state)
    if state == nil then state = not self.Holder.Visible end
    self.Holder.Visible = state
end
function Window:Destroy()
    for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
    self.Gui:Destroy()
end

-- ============================== TAB (sidebar) ==============================
function Window:AddTab(name, pageTitle)
    local tab = setmetatable({Window = self, Name = name, Title = pageTitle or name, Items = {}, _sc = 0}, Tab)
    tab.Button = New("TextButton", {Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.Select, BackgroundTransparency = 1, LayoutOrder = #self.Tabs + 1}, self._list)
    Corner(tab.Button, 6)
    T3("TextLabel", {Position = UDim2.fromOffset(18, 0), Size = UDim2.new(1, -22, 1, 0), Text = name, Font = F_B, TextSize = S.Side, TextColor3 = C.Text, TextXAlignment = LEFT}, tab.Button)
    tab.Page = New("ScrollingFrame", {Size = UDim2.fromScale(1, 1), AutomaticCanvasSize = AUTO_Y, CanvasSize = UDim2.new(), ScrollBarThickness = 2, ScrollBarImageColor3 = Color3.fromRGB(80, 85, 100), Visible = false}, self._pages)
    New("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, tab.Page)
    table.insert(self.Tabs, tab)
    tab.Button.Activated:Connect(function() self:SelectTab(tab) end)
    if not self.Current then self:SelectTab(tab) end
    return tab
end

function Window:SelectTab(tab)
    local prev = self.Current
    if prev then
        prev.Page.Visible = false
        prev.Button.BackgroundTransparency = 1
        for _, it in ipairs(prev.Items) do it.Inst.Visible = true end
    end
    self.Current = tab
    tab.Page.Visible = true
    if self.Highlight then tab.Button.BackgroundTransparency = 0 end
    self._title.Text = tab.Title
    if self._cinput.Text ~= "" then self._cinput.Text = "" end
end

-- ============================== SECTION ==============================
function Tab:AddSection(title)
    local sec = setmetatable({Tab = self, Order = 0}, Section)
    self._sc = self._sc + 1
    local card = New("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, BackgroundColor3 = C.CardBg, BackgroundTransparency = T.Card, LayoutOrder = self._sc}, self.Page)
    Corner(card, 4); Stroke(card, C.Edge, 1, 0.55)
    New("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, card)

    local head = New("Frame", {Size = UDim2.new(1, 0, 0, 42), LayoutOrder = 0}, card)
    T3("TextLabel", {Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 0, 24), Text = title or "Section", Font = F_B, TextSize = S.Card, TextColor3 = C.Text}, head)
    local bar = New("Frame", {Position = UDim2.new(0, 4, 0, 28), Size = UDim2.new(1, -8, 0, 7), BackgroundColor3 = Color3.fromRGB(18, 19, 24), BackgroundTransparency = 0.05}, head)
    Corner(bar, 3); Stroke(bar, C.Border, 1, 0.1)
    local glow = New("Frame", {Position = UDim2.new(0, 0, 0.5, -1), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = C.Accent}, bar)
    New("UIGradient", {Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(0.15, 0.7), NumberSequenceKeypoint.new(0.5, 0),
        NumberSequenceKeypoint.new(0.85, 0.7), NumberSequenceKeypoint.new(1, 1)})}, glow)

    sec.Rows = New("Frame", {Size = UDim2.new(1, 0, 0, 0), AutomaticSize = AUTO_Y, LayoutOrder = 1}, card)
    New("UIListLayout", {Padding = UDim.new(0, ROW_GAP), SortOrder = Enum.SortOrder.LayoutOrder}, sec.Rows)
    Pad(sec.Rows, 6, 6, 0, 6)
    return sec
end

local function NextOrder(sec, kind)
    sec.Order = sec.Order + 1
    local prev = sec.Last
    if prev and prev.Trim and kind ~= "info" then prev:Trim() end
    sec.Last = nil
    return sec.Order
end
local function Register(sec, inst, text) table.insert(sec.Tab.Items, {Inst = inst, Text = tostring(text or ""):lower()}) end

local function Label(parent, text, font, size, color, x, y, rightW, h, align)
    return T3("TextLabel", {AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromOffset(x, y + h / 2), Size = UDim2.new(1, -(x + rightW), 0, math.max(h, 30)),
        Text = text, Font = font, TextSize = size, TextColor3 = color, TextXAlignment = align or LEFT, TextTruncate = Enum.TextTruncate.AtEnd}, parent)
end

local function BuildRow(sec, class, title, desc, rightW)
    local lines = (desc and desc ~= "") and Wrap(desc, F_B, S.Desc, ROW_W - 18 - rightW) or {}
    local h = (#lines > 0) and (32 + 15 * #lines) or 34
    local row = New(class, {Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = C.Row, BackgroundTransparency = T.Row, LayoutOrder = NextOrder(sec)}, sec.Rows)
    Corner(row, 5)
    Label(row, title or "", F_B, S.Title, C.Text, 12, (#lines > 0) and 4 or 8, rightW, 18)
    for i, l in ipairs(lines) do Label(row, l, F_B, S.Desc, C.Sub, 18, 24 + (i - 1) * 15, rightW, 15) end
    return row, h
end

function Section:AddInfo(text)
    local wrap = New("Frame", {Size = UDim2.new(1, 0, 0, 45), LayoutOrder = NextOrder(self, "info")}, self.Rows)
    local row = New("Frame", {Size = UDim2.new(1, 0, 0, 45), BackgroundColor3 = C.Row, BackgroundTransparency = T.Row}, wrap)
    Corner(row, 5)
    local labels, h, trimmed = {}, 45, false
    local obj = {Instance = wrap}
    local function resize()
        row.Size = UDim2.new(1, 0, 0, h)
        wrap.Size = UDim2.new(1, 0, 0, h - (trimmed and (ROW_GAP - INFO_GAP) or 0))
    end
    function obj:Trim() trimmed = true; resize() end
    function obj:Set(t)
        for _, l in ipairs(labels) do l:Destroy() end
        labels = {}
        local lines = Wrap(t or "", F_INFO, S.Info, ROW_W - 24)
        for i, line in ipairs(lines) do
            labels[i] = Label(row, line, F_INFO, S.Info, C.InfoTxt, 14, 11 + (i - 1) * 15, 10, 15)
        end
        h = 15 + 15 * #lines
        resize()
    end
    obj:Set(text)
    self.Last = obj
    Register(self, wrap, text)
    return obj
end

function Section:AddToggle(o)
    o = o or {}
    local value = o.Default and true or false
    local OFF = Color3.fromRGB(20, 22, 28)
    local ON_FILL, ON_EDGE = Color3.fromRGB(0, 132, 255), Color3.fromRGB(28, 176, 255)
    local row = BuildRow(self, "TextButton", o.Title or "Toggle", o.Desc, 50)
    local box = New("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(18, 18), BackgroundColor3 = OFF}, row)
    Corner(box, 3)
    local bs = Stroke(box, C.Accent, 2)
    local obj = {Instance = row}
    local function paint()
        box.BackgroundColor3 = value and ON_FILL or OFF
        bs.Color = value and ON_EDGE or C.Accent
    end
    function obj:Set(v, silent)
        value = v and true or false; paint()
        if not silent and o.Callback then task.spawn(pcall, o.Callback, value) end
    end
    function obj:Get() return value end
    row.Activated:Connect(function() obj:Set(not value) end)
    paint()
    Register(self, row, (o.Title or "") .. " " .. (o.Desc or ""))
    return obj
end

function Section:AddButton(o)
    o = o or {}
    local row = BuildRow(self, "TextButton", o.Title or "Button", o.Desc, 12)
    row.MouseButton1Down:Connect(function() row.BackgroundColor3 = C.RowDown end)
    row.MouseButton1Up:Connect(function() row.BackgroundColor3 = C.Row end)
    row.MouseLeave:Connect(function() row.BackgroundColor3 = C.Row end)
    row.Activated:Connect(function() if o.Callback then task.spawn(pcall, o.Callback) end end)
    Register(self, row, (o.Title or "") .. " " .. (o.Desc or ""))
    return {Instance = row}
end

function Section:AddInput(o)
    o = o or {}
    local row = BuildRow(self, "Frame", o.Title or "Input", o.Desc, 172)
    local tb = New("TextBox", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0, 17), Size = UDim2.fromOffset(150, 24), BackgroundColor3 = C.Input, BackgroundTransparency = T.Input,
        Font = F_M, TextSize = 14, TextColor3 = C.Text, PlaceholderText = o.Placeholder or "", PlaceholderColor3 = C.Mute, Text = o.Default or "", ClearTextOnFocus = false, ClipsDescendants = true}, row)
    Corner(tb, 5); Pad(tb, 8, 8, 0, 0)
    tb.FocusLost:Connect(function(enter) if o.Callback then task.spawn(pcall, o.Callback, tb.Text, enter) end end)
    Register(self, row, (o.Title or "") .. " " .. (o.Desc or ""))
    local obj = {Instance = row}
    function obj:Set(t) tb.Text = t end
    function obj:Get() return tb.Text end
    return obj
end

function Section:AddSlider(o)
    o = o or {}
    local min, max, inc = o.Min or 0, o.Max or 100, o.Increment or 1
    local value = math.clamp(o.Default or min, min, max)
    local row = New("Frame", {Size = UDim2.new(1, 0, 0, 46), BackgroundColor3 = C.Row, BackgroundTransparency = T.Row, LayoutOrder = NextOrder(self)}, self.Rows)
    Corner(row, 5)
    Label(row, o.Title or "Slider", F_B, S.Title, C.Text, 12, 4, 90, 18)
    local valLbl = T3("TextLabel", {Position = UDim2.new(1, -82, 0, 4), Size = UDim2.fromOffset(70, 18), Font = F_B, TextSize = S.Desc, TextColor3 = C.Sub, TextXAlignment = Enum.TextXAlignment.Right}, row)
    local track = New("Frame", {Position = UDim2.fromOffset(12, 32), Size = UDim2.new(1, -24, 0, 6), BackgroundColor3 = C.Input}, row)
    Corner(track, 3)
    local fill = New("Frame", {Size = UDim2.new(0, 0, 1, 0), BackgroundColor3 = C.Accent}, track)
    Corner(fill, 3)
    local hit = New("TextButton", {Position = UDim2.new(0, 0, 0, -8), Size = UDim2.new(1, 0, 1, 16)}, track)
    local obj = {Instance = row}
    local function render()
        fill.Size = UDim2.new((value - min) / math.max(max - min, 1e-9), 0, 1, 0)
        valLbl.Text = tostring(value)
    end
    function obj:Set(v, silent)
        v = math.clamp(math.floor((v - min) / inc + 0.5) * inc + min, min, max)
        value = tonumber(string.format("%.6g", v)); render()
        if not silent and o.Callback then task.spawn(pcall, o.Callback, value) end
    end
    function obj:Get() return value end
    local conn
    hit.InputBegan:Connect(function(i)
        if not IsPress(i) then return end
        local function upd(x) obj:Set(min + math.clamp((x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), 0, 1) * (max - min)) end
        upd(i.Position.X)
        if conn then conn:Disconnect() end
        conn = UIS.InputChanged:Connect(function(m) if IsMove(m) then upd(m.Position.X) end end)
        i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End and conn then conn:Disconnect(); conn = nil end end)
    end)
    render()
    Register(self, row, o.Title)
    return obj
end

function Section:AddDropdown(o)
    o = o or {}
    local value = o.Default
    local count, open = 0, false
    local row = New("Frame", {Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = C.Row, BackgroundTransparency = T.Row, ClipsDescendants = true, LayoutOrder = NextOrder(self)}, self.Rows)
    Corner(row, 5)
    local head = New("TextButton", {Size = UDim2.new(1, 0, 0, 34)}, row)
    Label(head, o.Title or "Dropdown", F_B, S.Title, C.Text, 12, 8, 150, 18)
    local cur = T3("TextLabel", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 8), Size = UDim2.fromOffset(140, 18), Font = F_B, TextSize = S.Desc, TextColor3 = C.Accent,
        TextXAlignment = Enum.TextXAlignment.Right, TextTruncate = Enum.TextTruncate.AtEnd}, head)
    local listF = New("Frame", {Position = UDim2.fromOffset(6, 38), Size = UDim2.new(1, -12, 0, 0)}, row)
    New("UIListLayout", {Padding = UDim.new(0, 4), SortOrder = Enum.SortOrder.LayoutOrder}, listF)
    local obj = {Instance = row}
    local function resize() row.Size = UDim2.new(1, 0, 0, open and (42 + count * 30) or 34) end
    local function show() cur.Text = (value ~= nil and tostring(value) or "—") .. "  ▾" end
    function obj:Set(v, silent)
        value = v; show()
        if not silent and o.Callback then task.spawn(pcall, o.Callback, value) end
    end
    function obj:Get() return value end
    function obj:Refresh(opts)
        for _, c in ipairs(listF:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
        count = 0
        for idx, opt in ipairs(opts or {}) do
            count = idx
            local b = New("TextButton", {Size = UDim2.new(1, 0, 0, 26), BackgroundColor3 = C.Input, BackgroundTransparency = T.Input, LayoutOrder = idx}, listF)
            Corner(b, 5)
            T3("TextLabel", {Size = UDim2.fromScale(1, 1), Font = F_M, TextSize = 14, TextColor3 = C.Text, Text = tostring(opt)}, b)
            b.Activated:Connect(function() obj:Set(opt); open = false; resize() end)
        end
        resize()
    end
    head.Activated:Connect(function() open = not open; resize() end)
    obj:Refresh(o.Options)
    show()
    Register(self, row, o.Title)
    return obj
end

-- ============================== VÍ DỤ (execute file này là hiện UI luôn) ==============================
local Win = UI:CreateWindow({
    Title = "VzNam Hub",
    Sub = "Blox Fruit",
    -- Logo = "rbxassetid://XXXXXXXX",        -- ảnh logo R xanh (góc trái tiêu đề)
    -- ToggleIcon = "rbxassetid://XXXXXXXX",  -- ảnh icon ngựa của nút bật/tắt
})

local Farm = Win:AddTab("Stack Farming", "Auto Level 3000")
local Sec = Farm:AddSection("Secret Quest Sea 1")
Sec:AddInfo("Secret Quest Status\nHoàn thành: 16/39")
Sec:AddInfo("Current Quest\nĐang làm: Sea1/SkyArea2/The Tyrant Awakens\nTrạng thái: WaitingServerEvent")
Sec:AddInfo("Upcoming Secret Quest\nSea1/SkyArea2/The Tyrant Awakens\nĐảo: Upper Skylands | Dormant\nCòn 97 giây")
Sec:AddToggle({Title = "Auto Secret Quest", Desc = "Hỗ trợ làm nhiệm vụ bí mật 39/39 quest", Default = true, Callback = function(v) end})
Sec:AddToggle({Title = "Auto Hop Secret Hint", Desc = "Chỉ tìm quest hint chưa xong mỗi giờ khi có. Cần bật Auto Secret Quest.", Default = false, Callback = function(v) end})

for _, name in ipairs({"PVP", "Fishing/Slap Fish", "Esp", "Fruits / Raid", "Teleport Island", "Stats", "Sea Event", "Settings", "Discord Webhook"}) do
    Win:AddTab(name)
end

return UI
