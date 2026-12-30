-- Addon de la grasa - window, lists, reputation planner and settings
local ADDON, ns = ...
local L = ns.L

local UI = {}
ns.UI = UI

local floor, max, min, format, ipairs, pairs, type = math.floor, math.max, math.min, string.format, ipairs, pairs, type
local sort = table.sort

------------------------------------------------------------------------
-- Theme
------------------------------------------------------------------------
local WIDTH, HEIGHT = 1154, 690
local PAD = 16
local RAIL_WIDTH = 84 -- navigation on the left
local TITLE_HEIGHT = 44
local HEADER_HEIGHT = 58 -- page title, subtitle and section tabs
local FOOTER_HEIGHT = 28
local PAGE_TOP = TITLE_HEIGHT + HEADER_HEIGHT
local SUBTAB_HEIGHT = 0
local ROW_HEIGHT = 26
local HEADER_HEIGHT = 28
local LIST_WIDTH = WIDTH - RAIL_WIDTH - PAD * 2
local LIST_Y = 68 -- list offset inside a page (controls row + banner above it)
local LIST_HEIGHT = HEIGHT - PAGE_TOP - SUBTAB_HEIGHT - LIST_Y - FOOTER_HEIGHT - 12
local SCROLL_WIDTH = 6
local WHITE = "Interface\\Buttons\\WHITE8X8"
local MEDIA = "Interface\\AddOns\\" .. ADDON .. "\\Media\\"

local COLOR = {
    bg = { 0.063, 0.068, 0.082, 0.985 },
    panel = { 0.090, 0.098, 0.118, 1 },
    header = { 0.115, 0.125, 0.150, 1 },
    raised = { 0.140, 0.152, 0.182, 1 },
    line = { 1, 1, 1, 0.055 },
    border = { 1, 1, 1, 0.075 },
    edge = { 0, 0, 0, 1 },
    accent = { 0.949, 0.757, 0.306 },
    text = { 0.90, 0.91, 0.93 },
    dim = { 0.56, 0.60, 0.67 },
    good = { 0.45, 0.85, 0.45 },
    bad = { 0.94, 0.42, 0.40 },
    flight = { 0.35, 0.85, 1 },
    rowAlt = { 1, 1, 1, 0.022 },
    rowHover = { 1, 1, 1, 0.06 },
    rowSelected = { 0.949, 0.757, 0.306, 0.09 },
}

local TIER_RGB = { { 154, 163, 178 }, { 111, 194, 118 }, { 90, 169, 242 }, { 197, 138, 249 } }
local STANDING_RGB = { [5] = { 111, 194, 118 }, [6] = { 90, 169, 242 }, [7] = { 197, 138, 249 }, [8] = { 242, 193, 78 } }
local QUALITY_COLOR = { "|cffffffff", "|cff1eff00" }
local ACCENT_HEX = "|cfff2c14e"
local DIM_HEX = "|cff8f99ab"
local GOOD_HEX = "|cff73d973"
-- where a reason for a price comes from
local KIND_RGB = { data = { 0.35, 0.85, 1 }, demand = { 0.949, 0.757, 0.306 }, history = { 0.78, 0.61, 1 },
    community = { 1, 0.56, 0.38 } }
local KIND_HEX = { data = "|cff59d9ff", demand = "|cfff2c14e", history = "|cffc79cff", community = "|cffff8f61" }
local function KindLabel(kind)
    return ({ data = L.WHY_KIND_DATA, demand = L.WHY_KIND_DEMAND, history = L.WHY_KIND_HISTORY,
        community = L.WHY_KIND_COMMUNITY })[kind] or ""
end
local BAD_HEX = "|cfff06b66"
local FLIGHT_HEX = "|cff59d9ff"
local TRANSPORT_HEX = "|cffc79cff"

-- Fonts: one family, a small set of sizes
local FONT = {}
local function DefineFont(key, size, color)
    local name = "AddonDeLaGrasaFont" .. key
    local font = CreateFont(name)
    font:SetFont(STANDARD_TEXT_FONT or "Fonts\\FRIZQT__.TTF", size, "")
    font:SetTextColor(color[1], color[2], color[3])
    font:SetShadowColor(0, 0, 0, 0.7)
    font:SetShadowOffset(1, -1)
    FONT[key] = name
end
DefineFont("Title", 16, COLOR.accent)
DefineFont("Big", 18, { 1, 1, 1 })
DefineFont("Strong", 13, { 1, 1, 1 })
DefineFont("Tab", 13, COLOR.dim)
DefineFont("Body", 12, COLOR.text)
DefineFont("Header", 11, COLOR.dim)
DefineFont("Small", 11, COLOR.dim)

local function Fill(parent, layer, color, sublevel)
    local texture = parent:CreateTexture(nil, layer or "BACKGROUND", nil, sublevel or 0)
    texture:SetTexture(WHITE)
    texture:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
    return texture
end

--- Texture from the add-on's Media folder (white shapes, tinted here).
local function Shape(parent, name, layer, color, sublevel)
    local texture = parent:CreateTexture(nil, layer or "ARTWORK", nil, sublevel or 0)
    texture:SetTexture(MEDIA .. name)
    if color then texture:SetVertexColor(color[1], color[2], color[3], color[4] or 1) end
    return texture
end

--- Rounded rectangle filling its parent (9-slice); a plain rectangle on clients without slicing.
local function Rounded(parent, layer, color, sublevel, small)
    local texture = parent:CreateTexture(nil, layer or "BACKGROUND", nil, sublevel or 0)
    if texture.SetTextureSliceMargins then
        texture:SetTexture(MEDIA .. (small and "round_s" or "round"))
        texture:SetTextureSliceMargins(8, 8, 8, 8)
        if texture.SetTextureSliceMode and Enum and Enum.UITextureSliceMode then
            pcall(texture.SetTextureSliceMode, texture, Enum.UITextureSliceMode.Stretched)
        end
    else
        texture:SetTexture(WHITE)
    end
    if color then texture:SetVertexColor(color[1], color[2], color[3], color[4] or 1) end
    return texture
end

--- Border: a rounded 1px outline; returns its textures so the colour can be changed later.
local function AddBorder(frame, color, small)
    color = color or COLOR.border
    local probe = frame:CreateTexture(nil, "BORDER")
    if probe.SetTextureSliceMargins then
        probe:SetTexture(MEDIA .. (small and "round_s_edge" or "round_edge"))
        probe:SetTextureSliceMargins(8, 8, 8, 8)
        if probe.SetTextureSliceMode and Enum and Enum.UITextureSliceMode then
            pcall(probe.SetTextureSliceMode, probe, Enum.UITextureSliceMode.Stretched)
        end
        probe:SetAllPoints()
        probe:SetVertexColor(color[1], color[2], color[3], color[4] or 1)
        return { probe }
    end
    probe:Hide()
    local sides = {}
    for index = 1, 4 do sides[index] = Fill(frame, "BORDER", color) end
    sides[1]:SetPoint("TOPLEFT")
    sides[1]:SetPoint("TOPRIGHT")
    sides[1]:SetHeight(1)
    sides[2]:SetPoint("BOTTOMLEFT")
    sides[2]:SetPoint("BOTTOMRIGHT")
    sides[2]:SetHeight(1)
    sides[3]:SetPoint("TOPLEFT")
    sides[3]:SetPoint("BOTTOMLEFT")
    sides[3]:SetWidth(1)
    sides[4]:SetPoint("TOPRIGHT")
    sides[4]:SetPoint("BOTTOMRIGHT")
    sides[4]:SetWidth(1)
    return sides
end

local function SetBorderColor(sides, color)
    for _, side in ipairs(sides) do side:SetVertexColor(color[1], color[2], color[3], color[4] or 1) end
end

--- Soft drop shadow: stacked translucent rounded layers outside the frame.
local function AddShadow(frame)
    for offset = 2, 12, 2 do
        local shadow = Rounded(frame, "BACKGROUND", { 0, 0, 0, 0.07 }, -8)
        shadow:SetPoint("TOPLEFT", -offset, offset - 2)
        shadow:SetPoint("BOTTOMRIGHT", offset, -offset - 2)
    end
end

local function Text(parent, font, justify)
    local fontString = parent:CreateFontString(nil, "OVERLAY", FONT[font or "Body"] or font)
    fontString:SetJustifyH(justify or "LEFT")
    fontString:SetWordWrap(false)
    return fontString
end

local function IconText(icon, text)
    return format("|T%s:16:16:0:0:64:64:5:59:5:59|t  %s", tostring(icon), text)
end

--- Small coloured dot followed by text (tier and standing labels).
local function DotText(rgb, text)
    return format("|T%scircle:9:9:0:0:64:64:0:64:0:64:%d:%d:%d|t  %s", MEDIA, rgb[1], rgb[2], rgb[3], text)
end

local function Click()
    if PlaySound and SOUNDKIT and SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON then
        PlaySound(SOUNDKIT.IG_MAINMENU_OPTION_CHECKBOX_ON)
    end
end

------------------------------------------------------------------------
-- Widgets
------------------------------------------------------------------------

--- Flat button. :SetPrimary(true) turns it into the accent call-to-action.
local function CreateButton(parent, label, width, onClick)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(width or 100, 26)
    button.bg = Rounded(button, "BACKGROUND", COLOR.raised, 0, true)
    button.bg:SetAllPoints()
    button.border = AddBorder(button, COLOR.border, true)
    button.label = Text(button, "Body", "CENTER")
    button.label:SetPoint("CENTER")
    button.label:SetText(label)
    button.primary = false

    local function Paint(self, hovered)
        if self.primary then
            local shade = hovered and 1.12 or 1
            self.bg:SetVertexColor(min(1, COLOR.accent[1] * shade), min(1, COLOR.accent[2] * shade),
                min(1, COLOR.accent[3] * shade), 1)
        elseif hovered then
            self.bg:SetVertexColor(0.185, 0.200, 0.240, 1)
        else
            self.bg:SetVertexColor(COLOR.raised[1], COLOR.raised[2], COLOR.raised[3], 1)
        end
    end
    button.Paint = Paint

    function button:SetPrimary(primary)
        self.primary = primary and true or false
        if self.primary then
            self.label:SetTextColor(0.10, 0.08, 0.02)
            self.label:SetShadowColor(0, 0, 0, 0)
        else
            self.label:SetTextColor(COLOR.text[1], COLOR.text[2], COLOR.text[3])
            self.label:SetShadowColor(0, 0, 0, 0.7)
        end
        Paint(self, false)
    end

    function button:FitToText(padding)
        self:SetWidth(max(40, (self.label:GetStringWidth() or 60) + (padding or 26)))
    end

    button:SetScript("OnEnter", function(self) Paint(self, true) end)
    button:SetScript("OnLeave", function(self) Paint(self, false) end)
    button:SetScript("OnClick", function(self)
        Click()
        if onClick then onClick(self) end
    end)
    return button
end

--- Borderless icon button (close, etc.).
local function CreateIconButton(parent, shape, size, onClick)
    local button = CreateFrame("Button", nil, parent)
    button:SetSize(size, size)
    button.icon = Shape(button, shape, "ARTWORK", COLOR.dim)
    button.icon:SetPoint("CENTER")
    button.icon:SetSize(size - 8, size - 8)
    button:SetScript("OnEnter", function(self) self.icon:SetVertexColor(1, 1, 1, 1) end)
    button:SetScript("OnLeave", function(self)
        self.icon:SetVertexColor(COLOR.dim[1], COLOR.dim[2], COLOR.dim[3], 1)
    end)
    button:SetScript("OnClick", function(self)
        Click()
        if onClick then onClick(self) end
    end)
    return button
end

--- Toggle chip: accent text and border while active.
local function CreateChip(parent, label, onClick)
    local chip = CreateButton(parent, label, 80, onClick)
    chip:FitToText(24)
    chip.active = false
    function chip:SetActive(active)
        self.active = active and true or false
        if self.active then
            self.label:SetTextColor(COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
            SetBorderColor(self.border, { COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], 0.55 })
        else
            self.label:SetTextColor(COLOR.dim[1], COLOR.dim[2], COLOR.dim[3])
            SetBorderColor(self.border, COLOR.border)
        end
    end
    chip:SetActive(false)
    return chip
end

--- Segmented control: a rounded track with one selected segment.
local function CreateSegmented(parent, items, onSelect)
    local control = CreateFrame("Frame", nil, parent)
    control:SetHeight(28)
    local track = Rounded(control, "BACKGROUND", COLOR.panel, 0, true)
    track:SetAllPoints()
    AddBorder(control, COLOR.border, true)
    control.buttons = {}
    local x = 3
    for _, item in ipairs(items) do
        local button = CreateFrame("Button", nil, control)
        button.key = item.key
        button.bg = Rounded(button, "BACKGROUND", COLOR.raised, 1, true)
        button.bg:SetAllPoints()
        button.label = Text(button, "Body", "CENTER")
        button.label:SetPoint("CENTER")
        button.label:SetText(item.label)
        button:SetSize((button.label:GetStringWidth() or 60) + 28, 22)
        button:SetPoint("LEFT", x, 0)
        x = x + button:GetWidth() + 2
        button:SetScript("OnEnter", function(self)
            if not self.active then self.label:SetTextColor(1, 1, 1) end
        end)
        button:SetScript("OnLeave", function(self) control:SetActive(control.activeKey) end)
        button:SetScript("OnClick", function(self)
            Click()
            onSelect(self.key)
        end)
        control.buttons[#control.buttons + 1] = button
    end
    control:SetWidth(x + 1)
    function control:SetActive(key)
        self.activeKey = key
        for _, button in ipairs(self.buttons) do
            button.active = button.key == key
            if button.active then
                button.bg:Show()
                button.label:SetTextColor(1, 1, 1)
            else
                button.bg:Hide()
                button.label:SetTextColor(COLOR.dim[1], COLOR.dim[2], COLOR.dim[3])
            end
        end
    end
    return control
end

local function CreateBox(parent, size)
    local box = CreateFrame("Frame", nil, parent)
    box:SetSize(size, size)
    local background = Rounded(box, "BACKGROUND", COLOR.header, 0, true)
    background:SetAllPoints()
    box.border = AddBorder(box, { 1, 1, 1, 0.16 }, true)
    box.mark = Shape(box, "check", "ARTWORK", COLOR.accent)
    box.mark:SetPoint("CENTER")
    box.mark:SetSize(size, size)
    return box
end

--- Checkbox with a text label; returns the clickable frame.
local function CreateCheck(parent, label, getter, setter)
    local check = CreateFrame("Button", nil, parent)
    check:SetHeight(22)
    check.box = CreateBox(check, 15)
    check.box:SetPoint("LEFT")
    check.label = Text(check, "Body")
    check.label:SetPoint("LEFT", check.box, "RIGHT", 8, 0)
    check.label:SetText(label)
    check:SetWidth(26 + (check.label:GetStringWidth() or 120))
    function check:Sync()
        if getter() then self.box.mark:Show() else self.box.mark:Hide() end
    end
    check:SetScript("OnEnter", function(self) self.label:SetTextColor(1, 1, 1) end)
    check:SetScript("OnLeave", function(self)
        self.label:SetTextColor(COLOR.text[1], COLOR.text[2], COLOR.text[3])
    end)
    check:SetScript("OnClick", function(self)
        Click()
        setter(not getter())
        self:Sync()
    end)
    check:Sync()
    return check
end

--- On/off switch with a label (text, or a function returning the text for the current state);
-- returns the clickable frame.
local function CreateSwitch(parent, label, getter, setter)
    local labelFn = type(label) == "function" and label or nil
    local switch = CreateFrame("Button", nil, parent)
    switch:SetHeight(24)
    switch.track = Shape(switch, "circle", "BACKGROUND")
    switch.track:SetSize(16, 16)
    switch.track:SetPoint("LEFT", 0, 0)
    switch.track2 = Shape(switch, "circle", "BACKGROUND")
    switch.track2:SetSize(16, 16)
    switch.track2:SetPoint("LEFT", 14, 0)
    switch.trackMid = Fill(switch, "BACKGROUND", COLOR.header)
    switch.trackMid:SetPoint("LEFT", 8, 0)
    switch.trackMid:SetSize(14, 16)
    switch.knob = Shape(switch, "circle", "ARTWORK", { 1, 1, 1, 1 })
    switch.knob:SetSize(12, 12)
    switch.label = Text(switch, "Strong")
    switch.label:SetPoint("LEFT", 38, 0)
    switch.label:SetText(labelFn and labelFn() or label)
    switch:SetWidth(44 + (switch.label:GetStringWidth() or 100))
    function switch:Sync()
        local on = getter()
        if labelFn then
            self.label:SetText(labelFn())
            self:SetWidth(44 + (self.label:GetStringWidth() or 100))
        end
        local color = on and COLOR.accent or { 0.25, 0.27, 0.32 }
        for _, part in ipairs({ self.track, self.track2, self.trackMid }) do
            part:SetVertexColor(color[1], color[2], color[3], 1)
        end
        self.knob:ClearAllPoints()
        self.knob:SetPoint("LEFT", on and 16 or 2, 0)
        if on then
            self.label:SetTextColor(1, 1, 1)
        else
            self.label:SetTextColor(COLOR.dim[1], COLOR.dim[2], COLOR.dim[3])
        end
    end
    switch:SetScript("OnClick", function(self)
        Click()
        setter(not getter())
        self:Sync()
    end)
    switch:Sync()
    return switch
end

ns.Widgets = { Fill = Fill, Rounded = Rounded, Shape = Shape, AddBorder = AddBorder, SetBorderColor = SetBorderColor, AddShadow = AddShadow,
    Text = Text, IconText = IconText, CreateButton = CreateButton, CreateIconButton = CreateIconButton,
    COLOR = COLOR, PAD = PAD, MEDIA = MEDIA }

------------------------------------------------------------------------
-- Sortable virtual list
------------------------------------------------------------------------
-- column = { title, width, justify, sortKey, text = function(item) }
--   sub    = function(item)  second, dimmer line (use with a taller rowHeight)
--   check  = true            tick box driven by item.selected
--   badge  = function(item)  number inside a circle; nil hides it
--   button = "label"         small button calling column.onClick(item)

local function CompareFactory(key, ascending)
    return function(a, b)
        local va, vb = a[key], b[key]
        if va == nil and vb == nil then
            return (a.name or "") < (b.name or "")
        elseif va == nil then
            return false -- entries without a value always sink to the bottom
        elseif vb == nil then
            return true
        end
        if type(va) == "boolean" then va = va and 1 or 0 end
        if type(vb) == "boolean" then vb = vb and 1 or 0 end
        if va == vb then
            return (a.name or "") < (b.name or "")
        end
        if ascending then return va < vb end
        return va > vb
    end
end

local function CreateList(parent, columns, height, width, rowHeight)
    width = width or LIST_WIDTH
    rowHeight = rowHeight or ROW_HEIGHT
    local list = CreateFrame("Frame", nil, parent)
    list:SetSize(width, height)
    UI.lists = UI.lists or {}
    UI.lists[#UI.lists + 1] = list -- for the light refresh (see UI.Refresh)
    list.columns = columns
    list.data = {}
    list.rows = {}
    list.offset = 0
    list.sortKey, list.sortAscending = nil, true
    list.visible = max(1, floor((height - HEADER_HEIGHT - 2) / rowHeight))

    local background = Rounded(list, "BACKGROUND", COLOR.panel)
    background:SetAllPoints()
    AddBorder(list)

    -- header: no fill, just a hairline under the column titles
    local header = CreateFrame("Frame", nil, list)
    header:SetPoint("TOPLEFT", 1, -1)
    header:SetPoint("TOPRIGHT", -1, -1)
    header:SetHeight(HEADER_HEIGHT)
    local headerLine = Fill(header, "ARTWORK", COLOR.line)
    headerLine:SetPoint("BOTTOMLEFT")
    headerLine:SetPoint("BOTTOMRIGHT")
    headerLine:SetHeight(1)
    list.headerButtons = {}

    local x = 0
    for index, column in ipairs(columns) do
        column.x = x
        local button = CreateFrame("Button", nil, header)
        button:SetPoint("TOPLEFT", x, 0)
        button:SetSize(column.width, HEADER_HEIGHT)
        button.label = Text(button, "Header", column.justify)
        button.arrow = Shape(button, "chevron", "ARTWORK", COLOR.accent)
        button.arrow:SetSize(10, 10)
        button.arrow:Hide()
        if column.justify == "RIGHT" then
            button.label:SetPoint("RIGHT", -10, 0)
            button.arrow:SetPoint("RIGHT", button.label, "LEFT", -3, 0)
        else
            button.label:SetPoint("LEFT", 10, 0)
            button.arrow:SetPoint("LEFT", button.label, "RIGHT", 3, 0)
        end
        button.column = column
        if column.sortKey then
            button:SetScript("OnClick", function()
                if list.sortKey == column.sortKey then
                    list.sortAscending = not list.sortAscending
                else
                    list.sortKey, list.sortAscending = column.sortKey, not column.descendingFirst
                end
                list:Sort()
                list:Update()
            end)
            button:SetScript("OnEnter", function(self) self.label:SetTextColor(1, 1, 1) end)
            button:SetScript("OnLeave", function() list:UpdateHeader() end)
        end
        list.headerButtons[index] = button
        x = x + column.width
    end

    -- body
    local body = CreateFrame("Frame", nil, list)
    body:SetPoint("TOPLEFT", 1, -(HEADER_HEIGHT + 1))
    body:SetPoint("BOTTOMRIGHT", -1, 1)
    body:EnableMouseWheel(true)
    list.body = body

    list.empty = Text(body, "Small", "CENTER")
    list.empty:SetPoint("CENTER", 0, 10)
    list.empty:SetWidth(width - 80)
    list.empty:SetWordWrap(true)

    -- scrollbar
    local slider = CreateFrame("Slider", nil, body)
    slider:SetOrientation("VERTICAL")
    slider:SetPoint("TOPRIGHT", -3, -3)
    slider:SetPoint("BOTTOMRIGHT", -3, 3)
    slider:SetWidth(SCROLL_WIDTH)
    local track = Fill(slider, "BACKGROUND", { 1, 1, 1, 0.03 })
    track:SetAllPoints()
    local thumb = slider:CreateTexture(nil, "ARTWORK")
    thumb:SetTexture(WHITE)
    thumb:SetVertexColor(1, 1, 1, 0.25)
    thumb:SetSize(SCROLL_WIDTH, 54)
    slider:SetThumbTexture(thumb)
    slider:SetMinMaxValues(0, 0)
    slider:SetValueStep(1)
    slider:SetValue(0)
    slider:SetScript("OnValueChanged", function(_, value)
        local offset = floor((value or 0) + 0.5)
        if offset ~= list.offset then
            list.offset = offset
            list:Update()
        end
    end)
    list.slider = slider

    body:SetScript("OnMouseWheel", function(_, delta)
        local low, high = slider:GetMinMaxValues()
        local value = (slider:GetValue() or 0) - delta * 3
        slider:SetValue(max(low or 0, min(high or 0, value)))
    end)

    local function CreateRow(index)
        local row = CreateFrame("Button", nil, body)
        row:SetHeight(rowHeight)
        row:SetPoint("TOPLEFT", 0, -(index - 1) * rowHeight)
        row:SetPoint("TOPRIGHT", -(SCROLL_WIDTH + 8), -(index - 1) * rowHeight)
        row.stripe = Fill(row, "BACKGROUND", COLOR.rowAlt)
        row.stripe:SetPoint("TOPLEFT", 4, 0)
        row.stripe:SetPoint("BOTTOMRIGHT", 0, 0)
        row.selectedBg = Rounded(row, "BACKGROUND", COLOR.rowSelected, 1, true)
        row.selectedBg:SetPoint("TOPLEFT", 4, 0)
        row.selectedBg:SetPoint("BOTTOMRIGHT", 0, 0)
        row.selectedBg:Hide()
        row.selectedBar = Fill(row, "ARTWORK", COLOR.accent)
        row.selectedBar:SetPoint("TOPLEFT", 4, -5)
        row.selectedBar:SetPoint("BOTTOMLEFT", 4, 5)
        row.selectedBar:SetWidth(2)
        row.selectedBar:Hide()
        row.hover = Rounded(row, "BACKGROUND", COLOR.rowHover, 2, true)
        row.hover:SetPoint("TOPLEFT", 4, 0)
        row.hover:SetPoint("BOTTOMRIGHT", 0, 0)
        row.hover:Hide()
        -- a line across the text columns for crossed-out entries
        row.strike = Fill(row, "OVERLAY", { 1, 1, 1, 0.7 })
        row.strike:SetHeight(1)
        row.strike:Hide()
        local textEnd = 0
        for _, column in ipairs(columns) do
            if not column.button then textEnd = column.x + column.width end
        end
        row.strike:SetPoint("LEFT", 10, 0)
        row.strike:SetWidth(max(1, textEnd - 20))
        row.cells = {}
        for columnIndex, column in ipairs(columns) do
            if column.check then
                local box = CreateBox(row, 15)
                box:SetPoint("LEFT", column.x + floor((column.width - 15) / 2), 0)
                row.cells[columnIndex] = box
            elseif column.badge then
                local badge = CreateFrame("Frame", nil, row)
                badge:SetSize(24, 24)
                badge:SetPoint("LEFT", column.x + floor((column.width - 24) / 2), 0)
                badge.disc = Shape(badge, "circle", "ARTWORK", COLOR.accent)
                badge.disc:SetAllPoints()
                badge.text = Text(badge, "Strong", "CENTER")
                badge.text:SetPoint("CENTER", 0, 0)
                badge.text:SetTextColor(0.10, 0.08, 0.02)
                badge.text:SetShadowColor(0, 0, 0, 0)
                row.cells[columnIndex] = badge
            elseif column.button then
                local action = CreateButton(row, column.button, column.width - 12, function()
                    if row.item then column.onClick(row.item) end
                end)
                action:SetHeight(rowHeight - 8)
                action:SetPoint("LEFT", column.x + 6, 0)
                action.label:SetTextColor(COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
                row.cells[columnIndex] = action
            else
                local cell = Text(row, "Body", column.justify)
                cell:SetWidth(column.width - 20)
                if column.sub then
                    cell:SetPoint("TOPLEFT", column.x + 10, -6)
                    cell.sub = Text(row, "Small", column.justify)
                    cell.sub:SetWidth(column.width - 20)
                    cell.sub:SetPoint("TOPLEFT", column.x + 10, -22)
                else
                    cell:SetPoint("LEFT", column.x + 10, 0)
                end
                row.cells[columnIndex] = cell
            end
        end
        row:SetScript("OnEnter", function(self)
            self.hover:Show()
            if list.onEnter and self.item then list.onEnter(self, self.item) end
        end)
        row:SetScript("OnLeave", function(self)
            self.hover:Hide()
            if GameTooltip then GameTooltip:Hide() end
        end)
        row:SetScript("OnClick", function(self)
            if list.onClick and self.item then list.onClick(self.item) end
        end)
        return row
    end

    function list:UpdateHeader()
        for _, button in ipairs(self.headerButtons) do
            local column = button.column
            button.label:SetText(column.title or "")
            if column.sortKey and column.sortKey == self.sortKey then
                button.label:SetTextColor(COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
                -- the chevron points up for ascending, flipped for descending
                if self.sortAscending then
                    button.arrow:SetTexCoord(0, 1, 0, 1)
                else
                    button.arrow:SetTexCoord(0, 1, 1, 0)
                end
                button.arrow:Show()
            else
                button.label:SetTextColor(COLOR.dim[1], COLOR.dim[2], COLOR.dim[3])
                button.arrow:Hide()
            end
        end
    end

    -- An entry with `under` (another entry of the list) always comes right after that entry;
    -- the rest is sorted by the chosen column.
    function list:Sort()
        local data = self.data
        local hasChildren = false
        for _, item in ipairs(data) do
            if item.under then hasChildren = true break end
        end
        if not hasChildren then
            if self.sortKey then sort(data, CompareFactory(self.sortKey, self.sortAscending)) end
            return
        end
        local present, children, tops = {}, {}, {}
        for _, item in ipairs(data) do present[item] = true end
        for _, item in ipairs(data) do
            if item.under and present[item.under] and item.under ~= item then
                children[item.under] = children[item.under] or {}
                local list_ = children[item.under]
                list_[#list_ + 1] = item
            else
                tops[#tops + 1] = item
            end
        end
        if self.sortKey then sort(tops, CompareFactory(self.sortKey, self.sortAscending)) end
        local ordered, placed = {}, {}
        local function Place(item)
            if placed[item] then return end
            placed[item] = true
            ordered[#ordered + 1] = item
            local kids = children[item]
            if kids then
                sort(kids, function(a, b) return (a.name or "") < (b.name or "") end)
                for _, kid in ipairs(kids) do Place(kid) end
            end
        end
        for _, item in ipairs(tops) do Place(item) end
        -- (an entry caught in a loop of `under` still shows up)
        for _, item in ipairs(data) do Place(item) end
        for index, item in ipairs(ordered) do data[index] = item end
    end

    function list:SetData(data, emptyText)
        self.data = data or {}
        self.empty:SetText(emptyText or "")
        self:Sort()
        local maxOffset = max(0, #self.data - self.visible)
        self.slider:SetMinMaxValues(0, maxOffset)
        if self.offset > maxOffset then self.offset = maxOffset end
        self.slider:SetValue(self.offset)
        if maxOffset > 0 then self.slider:Show() else self.slider:Hide() end
        self:Update()
    end

    function list:Update()
        self:UpdateHeader()
        local data = self.data
        if #data == 0 then self.empty:Show() else self.empty:Hide() end
        for index = 1, self.visible do
            local item = data[index + self.offset]
            local row = self.rows[index]
            if item then
                if not row then
                    row = CreateRow(index)
                    self.rows[index] = row
                end
                row.item = item
                if (index + self.offset) % 2 == 0 then row.stripe:Show() else row.stripe:Hide() end
                if item.selected then
                    row.selectedBg:Show()
                    row.selectedBar:Show()
                else
                    row.selectedBg:Hide()
                    row.selectedBar:Hide()
                end
                for columnIndex, column in ipairs(self.columns) do
                    local cell = row.cells[columnIndex]
                    if column.check then
                        if item.selected then cell.mark:Show() else cell.mark:Hide() end
                    elseif column.badge then
                        local value = column.badge(item)
                        if value then
                            cell.text:SetText(tostring(value))
                            cell:Show()
                        else
                            cell:Hide()
                        end
                    elseif column.button then
                        if column.shown and not column.shown(item) then cell:Hide() else cell:Show() end
                    else
                        cell:SetText(column.text(item) or "")
                        if cell.sub then cell.sub:SetText(column.sub(item) or "") end
                    end
                end
                if item.crossed then row.strike:Show() else row.strike:Hide() end
                row:SetAlpha(item.faded and 0.45 or 1)
                row:Show()
            elseif row then
                row.item = nil
                row:Hide()
            end
        end
    end

    list:UpdateHeader()
    return list
end

------------------------------------------------------------------------
-- Cell text helpers
------------------------------------------------------------------------
local function TierText(tier)
    return DotText(TIER_RGB[tier] or TIER_RGB[1], L["TIER_" .. tier])
end

local OWNED_MARK = format(" |T%scheck:12:12:0:0:32:32:0:32:0:32:115:217:115|t", MEDIA)

--- Market price, with a tick when the player already owns that part.
local function PriceCell(price, owned)
    if owned then return ns.Money(price) .. OWNED_MARK end
    return ns.Money(price)
end

--- "Ratchet > Booty Bay": the crossing or the flight that defines a leg, if any.
function UI.LegSummary(leg)
    if not leg then return nil end
    local parts = {}
    for _, segment in ipairs(leg.segments) do
        if segment.mode == "boat" or segment.mode == "zeppelin" then
            parts[#parts + 1] = (segment.from.name or "?") .. " > " .. (segment.to.name or "?")
        end
    end
    if #parts > 0 then return table.concat(parts, ",  ") end
    if leg.firstFlight then
        return (leg.firstFlight.from.name or "?") .. " > " .. (leg.lastFlight.to.name or "?")
    end
    return nil
end

--- Short ("Boat 9 min") or long, step-by-step description of how a stop is reached.
function UI.LegText(stop, long)
    local leg = stop and stop.leg
    if not leg then return "" end
    local time = ns.Route.FormatTime(leg.seconds)
    if leg.mode == "travel" then return L.LEG_TRAVEL end
    if not long then
        if leg.mode == "transport" then
            return format(leg.transport.mode == "zeppelin" and L.LEG_ZEPPELIN or L.LEG_BOAT, time)
        elseif leg.mode == "flight" then
            return format(L.LEG_FLIGHT, time)
        end
        return format(L.LEG_GROUND, time)
    end
    local parts = {}
    for _, segment in ipairs(leg.segments) do
        if segment.mode == "ground" then
            parts[#parts + 1] = segment.to.name and format(L.SEG_GROUND_TO, segment.to.name) or L.SEG_GROUND_END
        else
            local template = segment.mode == "flight" and L.SEG_FLIGHT
                or (segment.mode == "zeppelin" and L.SEG_ZEPPELIN or L.SEG_BOAT)
            parts[#parts + 1] = format(template, segment.from.name or "?", segment.to.name or "?")
        end
    end
    return table.concat(parts, "  >  ") .. ".  " .. format(L.SEG_TOTAL, time)
end

local function ShortCrateName(name)
    return (name:gsub("^Waylaid Crate: ", ""))
end

------------------------------------------------------------------------
-- Tooltips
------------------------------------------------------------------------
--- The item an addon row stands for, if any.
local function ItemOf(item)
    if type(item) ~= "table" then return nil end
    local id = item.itemID or item.id
    if type(id) ~= "number" and item.crate then id = item.crate.id end
    if type(id) ~= "number" and item.recipe then id = item.recipe.product end
    if type(id) ~= "number" and item.def then id = item.def.id end
    return type(id) == "number" and id > 0 and id or nil
end

--- Places the tooltip. With an item, it starts with the game's own tooltip for it
-- and returns true, so the caller can skip its own name line.
local function AnchorTooltip(owner, itemID)
    -- ANCHOR_CURSOR_RIGHT keeps the tooltip beside the pointer on very wide rows
    if not pcall(GameTooltip.SetOwner, GameTooltip, owner, "ANCHOR_CURSOR_RIGHT") then
        GameTooltip:SetOwner(owner, "ANCHOR_CURSOR")
    end
    if itemID and GameTooltip.SetItemByID and pcall(GameTooltip.SetItemByID, GameTooltip, itemID)
        and (GameTooltip:NumLines() or 0) > 0 then
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L.TT_ADDON, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
        return true
    end
    return false
end

--- Just the game's tooltip for an item.
local function ItemTooltip(owner, itemID)
    if not (GameTooltip and itemID) then return end
    if not pcall(GameTooltip.SetOwner, GameTooltip, owner, "ANCHOR_CURSOR_RIGHT") then
        GameTooltip:SetOwner(owner, "ANCHOR_CURSOR")
    end
    if GameTooltip.SetItemByID and pcall(GameTooltip.SetItemByID, GameTooltip, itemID) then GameTooltip:Show() end
end

local function DimLine(text)
    GameTooltip:AddLine(text, COLOR.dim[1], COLOR.dim[2], COLOR.dim[3], true)
end

local function PairLine(left, right)
    GameTooltip:AddDoubleLine(left, right, 0.75, 0.78, 0.83, 1, 1, 1)
end

local function CrateTooltip(row, item)
    if not GameTooltip then return end
    if not AnchorTooltip(row, ItemOf(item)) then
        GameTooltip:AddLine((QUALITY_COLOR[item.quality] or "") .. item.name .. "|r")
    end
    PairLine(L.TT_CRATE_AH, ns.Money(item.ahPrice))
    if item.owned > 0 then
        GameTooltip:AddLine(format(L.TT_CRATE_OWNED, item.owned), COLOR.good[1], COLOR.good[2], COLOR.good[3])
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.TT_OPTIONS, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
    for _, option in ipairs(item.options) do
        local left = format("%d x %s", option.qty, option.name)
        local right
        if option.cost then
            right = format("%s  %s(%s)|r", ns.Money(option.cost), DIM_HEX, format(L.TT_EACH, ns.Money(option.unit)))
        else
            right = DIM_HEX .. L.NO_PRICE .. "|r"
        end
        if option == item.best then
            GameTooltip:AddDoubleLine(left, right, COLOR.good[1], COLOR.good[2], COLOR.good[3], 1, 1, 1)
        else
            GameTooltip:AddDoubleLine(left, right, 0.85, 0.86, 0.88, 1, 1, 1)
        end
    end
    GameTooltip:AddLine(" ")
    GameTooltip:AddDoubleLine(L.COL_TOTAL, ns.Money(item.total), 1, 1, 1, 1, 1, 1)
    if item.owned > 0 and ns.db.ownedFree then DimLine(L.TT_OWNED_FREE) end
    if item.favor then
        PairLine(L.COL_FAVOR, tostring(item.favor) .. (item.favorExpected and "?" or ""))
        if item.favorExpected then DimLine(L.FAVOR_EXPECTED) end
    else
        DimLine(L.TT_FAVOR_UNKNOWN)
    end
    GameTooltip:Show()
end

local function WritTooltip(row, item)
    if not GameTooltip then return end
    local writ = item.def
    if not AnchorTooltip(row, ItemOf(item)) then
        GameTooltip:AddLine(ns.ItemName(writ.id, "Craftsman's Writ: " .. writ.itemName), 1, 1, 1)
    end
    GameTooltip:AddLine(L["TIER_" .. writ.tier] .. "  " .. DIM_HEX .. L["PROF_" .. writ.prof] .. "|r",
        COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
    GameTooltip:AddLine(" ")
    PairLine(L.TT_WRIT_PRICE, ns.Money(item.ahPrice))
    PairLine(L.TT_ITEM_PRICE, (writ.qty > 1 and (writ.qty .. " x ") or "") .. item.name)
    if item.itemUnit then
        local right = ns.Money(item.itemUnit * writ.qty)
        if writ.qty > 1 then
            right = format("%s  %s(%s)|r", right, DIM_HEX, format(L.TT_EACH, ns.Money(item.itemUnit)))
        end
        GameTooltip:AddDoubleLine(" ", right, 1, 1, 1, 1, 1, 1)
    else
        GameTooltip:AddDoubleLine(" ", DIM_HEX .. L.NO_PRICE .. "|r", 1, 1, 1, 1, 1, 1)
    end
    if item.itemOwned > 0 then
        GameTooltip:AddLine(format(L.TT_ITEM_OWNED, item.itemOwned, writ.qty), COLOR.good[1], COLOR.good[2], COLOR.good[3])
    end
    PairLine(L.COL_VALUE, ns.Money(item.value))
    if ns.db.ownedFree and (item.owned > 0 or item.onQuest) and item.ahPrice then
        GameTooltip:AddDoubleLine(L.TT_LESS_WRIT, "- " .. ns.Money(item.ahPrice), 0.75, 0.78, 0.83,
            COLOR.good[1], COLOR.good[2], COLOR.good[3])
    end
    if ns.db.ownedFree and item.missing < writ.qty and item.itemUnit then
        GameTooltip:AddDoubleLine(format(L.TT_LESS_ITEMS, writ.qty - item.missing),
            "- " .. ns.Money(item.itemUnit * (writ.qty - item.missing)), 0.75, 0.78, 0.83,
            COLOR.good[1], COLOR.good[2], COLOR.good[3])
    end
    GameTooltip:AddDoubleLine(L.COL_TO_PAY, ns.Money(item.total), 1, 1, 1, 1, 1, 1)
    GameTooltip:AddDoubleLine(L.TT_REP, "+" .. writ.rep, 0.75, 0.78, 0.83, COLOR.good[1], COLOR.good[2], COLOR.good[3])
    GameTooltip:AddLine(" ")
    PairLine(L.TT_DEST, item.dest or L.UNKNOWN_DEST)
    if not item.hasCoords then DimLine(L.TT_LEARN) end
    if item.done then
        GameTooltip:AddLine(L.DONE_TODAY, COLOR.bad[1], COLOR.bad[2], COLOR.bad[3])
    end
    DimLine(L.TT_DAILY)
    GameTooltip:AddLine(L.TT_CLICK_SELECT, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], true)
    GameTooltip:Show()
end

local function RouteTooltip(row, item)
    if not GameTooltip then return end
    local name = item.name
    if item.qty > 1 then name = item.qty .. " x " .. name end
    AnchorTooltip(row, ItemOf(item))
    GameTooltip:AddLine((item.order and (item.order .. ". ") or "") .. name, 1, 1, 1)
    PairLine(L.COL_ZONE, item.zoneName)
    PairLine(L.COL_NPC, item.npc or L.UNKNOWN)
    PairLine(L.COL_COORDS, item.x and format("%.1f, %.1f", item.x * 100, item.y * 100) or L.COORDS_PENDING)
    PairLine(L.COL_HAVE, format("%d / %d", item.itemOwned, item.qty))
    PairLine(L.COL_STATUS, item.onQuest and L.WRIT_ACTIVE or (item.owned > 0 and L.WRIT_OWNED or L.WRIT_TO_BUY))
    if item.stop then
        GameTooltip:AddLine(UI.LegText(item.stop, true), COLOR.flight[1], COLOR.flight[2], COLOR.flight[3], true)
    elseif not item.zoneKnown then
        DimLine(L.TT_LEARN)
    end
    GameTooltip:AddLine(L.ROUTE_HINT, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], true)
    GameTooltip:Show()
end

local function StepTooltip(row, step)
    if not GameTooltip then return end
    if not AnchorTooltip(row, ItemOf(step)) then GameTooltip:AddLine(step.name, 1, 1, 1) end
    if step.kind == "writ" then
        PairLine(L.TT_DEST, step.row.dest or L.UNKNOWN_DEST)
        PairLine(L.COL_PER_REP, ns.Money(step.perRep))
        if step.times > 1 and step.row.total ~= step.row.value then DimLine(L.PLAN_TT_FIRST_FREE) end
        if step.times > 1 then DimLine(format(L.PLAN_TT_REPEAT, step.times)) end
        if not step.today then DimLine(L.PLAN_TT_NOT_TODAY) end
    elseif step.kind == "label" then
        PairLine(L.PLAN_TT_CRATE, step.crate and ShortCrateName(step.crate.name) or "?")
        if step.crate and step.crate.best then
            PairLine(L.COL_BEST_FILL, format("%d x %s", step.crate.best.qty, step.crate.best.name))
        end
        DimLine(L.PLAN_TT_LABEL)
    elseif step.kind == "receipt" then
        PairLine(L.PLAN_TT_CRATE, step.crate and ShortCrateName(step.crate.name) or "?")
        PairLine(L.COL_PER_REP, ns.Money(step.perRep))
        DimLine(L.PLAN_TT_RECEIPT)
    elseif step.own then
        PairLine(L.COL_FAVOR, tostring(step.favor))
        DimLine(L.PLAN_TT_FAVOR_OWN)
    else
        PairLine(L.COL_FAVOR, tostring(step.favor))
        PairLine(L.PLAN_TT_CRATE, step.crate and ShortCrateName(step.crate.name) or "?")
        if step.crate and step.crate.best then
            PairLine(L.COL_BEST_FILL, format("%d x %s", step.crate.best.qty, step.crate.best.name))
        end
        DimLine(L.PLAN_TT_FAVOR)
    end
    GameTooltip:Show()
end

------------------------------------------------------------------------
-- Window
------------------------------------------------------------------------
local frame
local pages = {}
local tabButtons = {}
local currentTab = "crates"
local writTier = nil -- nil = all tiers
local planTarget = nil -- index into ns.Plan.TIERS
local planResult, planSteps
local SECTIONS = {
    { key = "aca", label = "SECTION_ACA", icon = "Interface\\Icons\\INV_Crate_01",
        pages = { "crates", "writs", "route", "plan" } },
    { key = "prof", label = "SECTION_PROF", icon = "Interface\\Icons\\Trade_BlackSmithing", pages = { "prof" } },
    { key = "market", label = "SECTION_MARKET", icon = "Interface\\Icons\\INV_Misc_Coin_02",
        pages = { "market", "flips", "vendor", "community" } },
    { key = "settings", label = "TAB_SETTINGS", icon = "Interface\\Icons\\INV_Gizmo_02", pages = { "settings" } },
}
local TAB_LABEL = { crates = "TAB_CRATES", writs = "TAB_WRITS", route = "TAB_ROUTE", plan = "TAB_PLAN",
    market = "TAB_PRICES", flips = "TAB_FLIPS", vendor = "TAB_VENDOR", community = "TAB_COMMUNITY" }
local segmented = {} -- [section key] = segmented control
local PAGE_SECTION, lastPage = {}, {}
for _, section in ipairs(SECTIONS) do
    lastPage[section.key] = section.pages[1]
    for _, key in ipairs(section.pages) do PAGE_SECTION[key] = section.key end
end

local function SelectTab(tab)
    currentTab = tab
    local section = PAGE_SECTION[tab]
    lastPage[section] = tab
    for key, page in pairs(pages) do
        if key == tab then page:Show() else page:Hide() end
    end
    for key, button in pairs(tabButtons) do button:SetActive(key == section) end
    for key, control in pairs(segmented) do
        if key == section then
            control:Show()
            control:SetActive(tab)
        else
            control:Hide()
        end
    end
    if frame.pageTitle then
        frame.pageTitle:SetText(ns.Text("PAGE_" .. tab:upper()) or "")
        frame.pageSubtitle:SetText(ns.Text("PAGE_" .. tab:upper() .. "_SUB") or "")
    end
    UI.Refresh()
end

--- A page: a row of controls at the top, an optional banner under it, content below.
local function CreatePage(key, withBanner)
    local page = CreateFrame("Frame", nil, frame)
    page:SetPoint("TOPLEFT", RAIL_WIDTH, -PAGE_TOP)
    page:SetPoint("BOTTOMRIGHT", 0, FOOTER_HEIGHT)
    page:Hide()
    pages[key] = page
    if withBanner then
        local banner = CreateFrame("Frame", nil, page)
        banner:SetPoint("TOPLEFT", PAD, -32)
        banner:SetSize(LIST_WIDTH, 28)
        local background = Rounded(banner, "BACKGROUND", { COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], 0.06 })
        background:SetAllPoints()
        page.summary = Text(banner, "Body")
        page.summary:SetPoint("LEFT", 12, 0)
        page.summary:SetWidth(LIST_WIDTH - 24)
        page.summary:SetWordWrap(false) -- one line: a long text is cut, never spills over the list
        page.banner = banner
    end
    return page
end

local function BuildCratesPage()
    local page = CreatePage("crates", true)

    page.onlyAvailable = CreateCheck(page, L.ONLY_AVAILABLE,
        function() return ns.db.onlyAvailable end,
        function(value) ns.db.onlyAvailable = value; UI.Refresh() end)
    page.onlyAvailable:SetPoint("TOPLEFT", PAD, 0)

    local columns = {
        { title = L.COL_CRATE, width = 210, sortKey = "name", text = function(item)
            local name = (QUALITY_COLOR[item.quality] or "") .. ShortCrateName(item.name) .. "|r"
            if item.owned > 0 then name = name .. "  " .. GOOD_HEX .. "x" .. item.owned .. "|r" end
            return IconText(ns.ItemIcon(item.id), name)
        end },
        { title = L.COL_TIER, width = 100, sortKey = "tier", text = function(item) return TierText(item.tier) end },
        { title = L.COL_CRATE_PRICE, width = 104, justify = "RIGHT", sortKey = "ahPrice", text = function(item)
            return PriceCell(item.ahPrice, item.owned > 0)
        end },
        { title = L.COL_BEST_FILL, width = 190, sortKey = "bestName", text = function(item)
            if not item.best then return DIM_HEX .. L.NO_PRICE .. "|r" end
            return IconText(ns.ItemIcon(item.best.itemID), format("%d x %s", item.best.qty, item.best.name))
        end },
        { title = L.COL_FILL_COST, width = 100, justify = "RIGHT", sortKey = "fill", text = function(item)
            return ns.Money(item.fill)
        end },
        { title = L.COL_TOTAL, width = 104, justify = "RIGHT", sortKey = "total", text = function(item)
            return ns.Money(item.total)
        end },
        { title = L.COL_FAVOR, width = 56, justify = "RIGHT", sortKey = "favor", descendingFirst = true,
            text = function(item)
                if not item.favor then return DIM_HEX .. "?|r" end
                return item.favorExpected and (DIM_HEX .. item.favor .. "?|r") or tostring(item.favor)
            end },
        { title = L.COL_PER_FAVOR, width = 84, justify = "RIGHT", sortKey = "perFavor", text = function(item)
            return ns.Money(item.perFavor)
        end },
        { title = "", width = 74, button = L.BUY, onClick = function(item) ns.Buy.OpenCrate(item) end },
    }
    page.list = CreateList(page, columns, LIST_HEIGHT)
    page.list:SetPoint("TOPLEFT", PAD, -LIST_Y)
    page.list.sortKey = "total"
    page.list.onEnter = CrateTooltip
end

local function BuildWritsPage()
    local page = CreatePage("writs", true)

    page.tierChips = {}
    local previous
    for _, tier in ipairs({ 0, 2, 3, 4 }) do
        local chip = CreateChip(page, tier == 0 and L.TIER_ALL or L["TIER_" .. tier], function()
            writTier = tier ~= 0 and tier or nil
            UI.Refresh()
        end)
        if previous then
            chip:SetPoint("LEFT", previous, "RIGHT", 6, 0)
        else
            chip:SetPoint("TOPLEFT", PAD, 0)
        end
        chip.tier = tier
        page.tierChips[#page.tierChips + 1] = chip
        previous = chip
    end

    page.onlyAvailable = CreateCheck(page, L.ONLY_AVAILABLE,
        function() return ns.db.onlyAvailable end,
        function(value) ns.db.onlyAvailable = value; UI.Refresh() end)
    page.onlyAvailable:SetPoint("LEFT", previous, "RIGHT", 22, 0)

    page.hideDone = CreateCheck(page, L.HIDE_DONE,
        function() return ns.db.hideDone end,
        function(value) ns.db.hideDone = value; UI.Refresh() end)
    page.hideDone:SetPoint("LEFT", page.onlyAvailable, "RIGHT", 22, 0)

    local columns = {
        { check = true, title = "", width = 30, sortKey = "selected", descendingFirst = true },
        { title = L.COL_WRIT, width = 172, sortKey = "name", text = function(item)
            local name = item.name
            if item.qty > 1 then name = item.qty .. " x " .. name end
            if item.done then name = name .. "  " .. BAD_HEX .. L.DONE_TODAY .. "|r" end
            return IconText(ns.ItemIcon(item.def.item), name)
        end },
        { title = L.COL_TIER, width = 86, sortKey = "tier", text = function(item) return TierText(item.tier) end },
        { title = L.COL_PROF, width = 80, sortKey = "prof", text = function(item)
            return DIM_HEX .. L["PROF_" .. item.prof] .. "|r"
        end },
        { title = L.COL_WRIT_PRICE, width = 88, justify = "RIGHT", sortKey = "ahPrice", text = function(item)
            return PriceCell(item.ahPrice, item.owned > 0 or item.onQuest)
        end },
        { title = L.COL_ITEM_COST, width = 88, justify = "RIGHT", sortKey = "itemPrice", text = function(item)
            return PriceCell(item.itemPrice, item.itemOwned >= item.qty)
        end },
        { title = L.COL_VALUE, width = 90, justify = "RIGHT", sortKey = "value", text = function(item)
            return DIM_HEX .. ns.Money(item.value) .. "|r"
        end },
        { title = L.COL_TO_PAY, width = 94, justify = "RIGHT", sortKey = "total", text = function(item)
            return ns.Money(item.total)
        end },
        { title = L.COL_REP, width = 48, justify = "RIGHT", sortKey = "rep", descendingFirst = true,
            text = function(item) return GOOD_HEX .. "+" .. item.rep .. "|r" end },
        { title = L.COL_PER_REP, width = 80, justify = "RIGHT", sortKey = "perRep", text = function(item)
            return ns.Money(item.perRep)
        end },
        { title = L.COL_DEST, width = 106, sortKey = "dest", text = function(item)
            if not item.dest then return DIM_HEX .. L.UNKNOWN_DEST .. "|r" end
            if item.hasCoords then return item.dest end
            return DIM_HEX .. item.dest .. "|r"
        end },
        { title = "", width = 70, button = L.BUY, onClick = function(item) ns.Buy.OpenWrit(item) end },
    }
    page.list = CreateList(page, columns, LIST_HEIGHT)
    page.list:SetPoint("TOPLEFT", PAD, -LIST_Y)
    page.list.sortKey = "perRep"
    page.list.onEnter = WritTooltip
    page.list.onClick = function(item)
        ns.ToggleSelected(item.id)
        UI.Refresh()
    end
end

local ROUTE_LIST_WIDTH = 500

local function BuildRoutePage()
    local page = CreatePage("route", true)

    page.recalc = CreateButton(page, L.ROUTE_RECALC, 130, function() UI.Refresh() end)
    page.recalc:FitToText()
    page.recalc:SetPrimary(true)
    page.recalc:SetPoint("TOPLEFT", PAD, 0)

    page.tomtom = CreateButton(page, L.SEND_TOMTOM, 130, function()
        local sent = ns.Map.SendToTomTom()
        if sent then
            ns.Print(format(L.TOMTOM_SENT, sent))
        else
            ns.Print(L.TOMTOM_MISSING)
        end
    end)
    page.tomtom:FitToText()
    page.tomtom:SetPoint("LEFT", page.recalc, "RIGHT", 6, 0)

    page.gameMap = CreateButton(page, L.MAP_GAME, 130, function()
        ns.Map.Open(page.map:GetMapID())
    end)
    page.gameMap:FitToText()
    page.gameMap:SetPoint("LEFT", page.tomtom, "RIGHT", 6, 0)

    page.clear = CreateButton(page, L.CLEAR_SELECTION, 130, function()
        ns.ClearSelection()
        ns.Map.ClearTomTom()
        UI.Refresh()
    end)
    page.clear:FitToText()
    page.clear:SetPoint("LEFT", page.gameMap, "RIGHT", 6, 0)

    page.hint = Text(page, "Small")
    page.hint:SetPoint("LEFT", page.clear, "RIGHT", 16, 0)
    page.hint:SetText(L.MAP_HELP)

    local columns = {
        { title = "#", width = 44, sortKey = "order", badge = function(item) return item.order end },
        { title = L.COL_DELIVERY, width = 296, sortKey = "name",
            text = function(item)
                local color = item.itemOwned >= item.qty and GOOD_HEX or "|cffffffff"
                local name = item.name
                if item.qty > 1 then name = item.qty .. " x " .. name end
                return IconText(ns.ItemIcon(item.def.item), color .. name .. "|r")
            end,
            sub = function(item)
                local where = item.npc and (item.npc .. "  ·  " .. item.zoneName) or item.zoneName
                if not item.x and item.zoneKnown then where = where .. "  ·  " .. L.COORDS_PENDING end
                return where
            end },
        { title = L.COL_LEG, width = 144, sortKey = "order",
            text = function(item)
                if not item.stop then return DIM_HEX .. "-|r" end
                local text = UI.LegText(item.stop, false)
                local mode = item.stop.leg and item.stop.leg.mode
                if mode == "flight" then return FLIGHT_HEX .. text .. "|r" end
                if mode == "transport" then return TRANSPORT_HEX .. text .. "|r" end
                return text
            end,
            sub = function(item)
                local summary = item.stop and UI.LegSummary(item.stop.leg)
                if summary then return summary end
                if item.onQuest then return L.WRIT_ACTIVE end
                return item.owned > 0 and L.WRIT_OWNED or L.WRIT_TO_BUY
            end },
    }
    page.list = CreateList(page, columns, LIST_HEIGHT, ROUTE_LIST_WIDTH, 42)
    page.list:SetPoint("TOPLEFT", PAD, -LIST_Y)
    page.list.sortKey = "order"
    page.list.onEnter = RouteTooltip
    page.list.onClick = function(item)
        page.map:Focus(item.mapID, item.x, item.y)
    end

    page.map = ns.RouteMap.Create(page, {
        y = -LIST_Y,
        height = LIST_HEIGHT,
        x = PAD + ROUTE_LIST_WIDTH + 10,
        width = LIST_WIDTH - ROUTE_LIST_WIDTH - 10,
        fullX = PAD,
        fullWidth = LIST_WIDTH,
        onExpand = function(expanded)
            if expanded then page.list:Hide() else page.list:Show() end
        end,
    })
end

------------------------------------------------------------------------
-- Reputation planner page
------------------------------------------------------------------------
local CARD_GAP = 10
local CARD_WIDTH = (LIST_WIDTH - CARD_GAP * 3) / 4
local CARD_HEIGHT = 104
local PLAN_LIST_Y = 54 + 34 + CARD_HEIGHT + 16

local function CreateCard(page, index)
    local card = CreateFrame("Button", nil, page)
    card:SetSize(CARD_WIDTH, CARD_HEIGHT)
    card:SetPoint("TOPLEFT", PAD + (index - 1) * (CARD_WIDTH + CARD_GAP), -(54 + 34))
    card.bg = Rounded(card, "BACKGROUND", COLOR.panel)
    card.bg:SetAllPoints()
    card.border = AddBorder(card)
    card.title = Text(card, "Strong")
    card.title:SetPoint("TOPLEFT", 14, -12)
    card.need = Text(card, "Small", "RIGHT")
    card.need:SetPoint("TOPRIGHT", -14, -14)
    card.cost = Text(card, "Big")
    card.cost:SetPoint("TOPLEFT", 14, -38)
    card.detail = Text(card, "Small")
    card.detail:SetPoint("TOPLEFT", 14, -66)
    card.detail:SetWidth(CARD_WIDTH - 28)
    card.detail2 = Text(card, "Small")
    card.detail2:SetPoint("TOPLEFT", 14, -82)
    card.detail2:SetWidth(CARD_WIDTH - 28)
    card:SetScript("OnEnter", function(self) self.bg:SetVertexColor(COLOR.header[1], COLOR.header[2], COLOR.header[3], 1) end)
    card:SetScript("OnLeave", function(self) self.bg:SetVertexColor(COLOR.panel[1], COLOR.panel[2], COLOR.panel[3], 1) end)
    card:SetScript("OnClick", function()
        Click()
        planTarget = index
        UI.Refresh()
    end)
    return card
end

local function BuildPlanPage()
    local page = CreatePage("plan", false)

    -- standing and progress to the next rank
    page.standing = Text(page, "Strong")
    page.standing:SetPoint("TOPLEFT", PAD, -2)
    page.progressText = Text(page, "Small", "RIGHT")
    page.progressText:SetPoint("TOPRIGHT", -PAD, -4)
    local track = CreateFrame("Frame", nil, page)
    track:SetPoint("TOPLEFT", PAD, -24)
    track:SetSize(LIST_WIDTH, 8)
    local trackBg = Fill(track, "BACKGROUND", COLOR.header)
    trackBg:SetAllPoints()
    page.progress = Fill(track, "ARTWORK", COLOR.accent)
    page.progress:SetPoint("TOPLEFT")
    page.progress:SetPoint("BOTTOMLEFT")
    page.progress:SetWidth(1)

    -- controls
    local label = Text(page, "Small")
    label:SetPoint("TOPLEFT", PAD, -50)
    label:SetText(L.PLAN_HORIZON)
    page.dayChips = {}
    local previous
    for _, days in ipairs(ns.Plan.HORIZONS) do
        local chip = CreateChip(page, days == 1 and L.PLAN_TODAY or format(L.PLAN_DAYS, days), function()
            ns.db.planDays = days
            UI.Refresh()
        end)
        chip.days = days
        if previous then
            chip:SetPoint("LEFT", previous, "RIGHT", 6, 0)
        else
            chip:SetPoint("LEFT", label, "RIGHT", 10, 0)
        end
        page.dayChips[#page.dayChips + 1] = chip
        previous = chip
    end
    page.valueFavor = CreateCheck(page, L.PLAN_VALUE_FAVOR,
        function() return ns.db.planValueFavor end,
        function(value) ns.db.planValueFavor = value; UI.Refresh() end)
    page.valueFavor:SetPoint("LEFT", previous, "RIGHT", 22, 0)

    page.addToRoute = CreateButton(page, L.PLAN_ADD_ROUTE, 200, function()
        if planSteps then
            local added = ns.Plan.SelectToday(planSteps)
            ns.Print(format(L.PLAN_ADDED, added))
            UI.Refresh()
        end
    end)
    page.addToRoute:FitToText()
    page.addToRoute:SetPrimary(true)
    page.addToRoute:SetPoint("TOPRIGHT", -PAD, -44)

    page.cards = {}
    for index = 1, #ns.Plan.TIERS do page.cards[index] = CreateCard(page, index) end

    local columns = {
        { title = L.PLAN_COL_STEP, width = 386, text = function(step)
            if step.kind == "writ" then
                local name = step.name
                if step.row.qty > 1 then name = step.row.qty .. " x " .. name end
                if not step.today then name = name .. "  " .. DIM_HEX .. L.PLAN_FROM_TOMORROW .. "|r" end
                return IconText(ns.ItemIcon(step.row.def.item), name)
            end
            local icon = step.crate and ns.ItemIcon(step.crate.id) or "Interface\\Icons\\INV_Misc_Coin_01"
            return IconText(icon, ACCENT_HEX .. step.name .. "|r")
        end },
        { title = L.COL_TIER, width = 110, text = function(step)
            if step.kind == "writ" then return TierText(step.tier) end
            if step.kind == "label" then return ACCENT_HEX .. L.PLAN_KIND_LABEL .. "|r" end
            return DIM_HEX .. (step.kind == "receipt" and L.PLAN_KIND_RECEIPT or L.PLAN_KIND_FAVOR) .. "|r"
        end },
        { title = L.PLAN_COL_TIMES, width = 88, justify = "RIGHT", text = function(step)
            if step.own then return step.favor .. " " .. L.COL_FAVOR end
            -- a writ can only be delivered once a day: repeats are on different days
            if step.kind == "writ" and step.times > 1 then return format(L.PLAN_TIMES_DAYS, step.times) end
            return "x" .. step.times
        end },
        { title = L.COL_REP, width = 96, justify = "RIGHT", text = function(step)
            return step.rep > 0 and (GOOD_HEX .. "+" .. step.rep .. "|r") or (DIM_HEX .. "-|r")
        end },
        { title = L.PLAN_COL_EACH, width = 116, justify = "RIGHT", text = function(step)
            return step.own and (DIM_HEX .. "-|r") or ns.Money(step.each)
        end },
        { title = L.COL_PER_REP, width = 104, justify = "RIGHT", text = function(step)
            return step.perRep and ns.Money(step.perRep) or (DIM_HEX .. "-|r")
        end },
        { title = L.PLAN_COL_COST, width = 122, justify = "RIGHT", text = function(step)
            return ns.Money(step.cost)
        end },
    }
    local listHeight = HEIGHT - PAGE_TOP - SUBTAB_HEIGHT - PLAN_LIST_Y - FOOTER_HEIGHT - 12 - 22
    page.list = CreateList(page, columns, listHeight)
    page.list:SetPoint("TOPLEFT", PAD, -PLAN_LIST_Y)
    page.list.onEnter = StepTooltip

    page.note = Text(page, "Small")
    page.note:SetPoint("TOPLEFT", page.list, "BOTTOMLEFT", 2, -7)
    page.note:SetWidth(LIST_WIDTH)
    page.note:SetText(L.PLAN_NOTE)
end

local function RefreshPlan()
    local page = pages.plan
    local plan = ns.Plan
    local days = ns.db.planDays
    planResult = plan.Compute(days, ns.db.planValueFavor)
    local standing = planResult.standing

    -- header
    local name = standing.reaction >= 5 and plan.StandingName(standing.reaction) or plan.StandingName(4)
    local rgb = STANDING_RGB[standing.reaction] or TIER_RGB[1]
    local headline = ns.FactionName() .. "    " .. DotText(rgb, name)
    if not standing.known then headline = headline .. "   " .. DIM_HEX .. L.PLAN_UNKNOWN .. "|r" end
    page.standing:SetText(headline)
    if standing.ceiling then
        local span = standing.ceiling - standing.floor
        local done = standing.value - standing.floor
        page.progressText:SetText(format("%d / %d", done, span))
        page.progress:SetWidth(max(1, LIST_WIDTH * min(1, done / span)))
    else
        page.progressText:SetText("")
        page.progress:SetWidth(LIST_WIDTH)
    end

    for _, chip in ipairs(page.dayChips) do chip:SetActive(chip.days == days) end
    page.valueFavor:Sync()

    -- default target: the first standing not reached yet
    if not planTarget or planResult.targets[planTarget].reached then
        planTarget = nil
        for index, target in ipairs(planResult.targets) do
            if not target.reached then
                planTarget = index
                break
            end
        end
    end

    for index, card in ipairs(page.cards) do
        local target = planResult.targets[index]
        local color = STANDING_RGB[target.reaction]
        card.title:SetText(DotText(color, target.name))
        card.detail2:SetText("")
        if target.reached then
            card.need:SetText("")
            card.cost:SetText(GOOD_HEX .. L.PLAN_REACHED .. "|r")
            card.detail:SetText("")
        elseif target.reachable then
            card.need:SetText(format(L.PLAN_NEED, target.need))
            card.cost:SetText(ns.Money(target.cost))
            card.detail:SetText(format(L.PLAN_MIX, target.writs, target.receipts))
            card.detail2:SetText(format(L.PLAN_PER_REP, ns.Money(target.cost / target.need)))
        else
            card.need:SetText(format(L.PLAN_NEED, target.need))
            card.cost:SetText(BAD_HEX .. L.PLAN_UNREACHABLE .. "|r")
            card.detail:SetText(format(L.PLAN_SHORT, target.shortfall))
            card.detail2:SetText(target.threshold > 3000 and L.PLAN_SHORT_HINT or L.PLAN_SHORT_HINT_FRIENDLY)
        end
        if index == planTarget then
            SetBorderColor(card.border, { COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], 0.8 })
        else
            SetBorderColor(card.border, COLOR.border)
        end
    end

    planSteps = planTarget and plan.Steps(planResult, planTarget) or {}
    local empty = L.PLAN_EMPTY
    if not ns.HasPrices() then
        empty = L.NO_PRICES
    elseif not planTarget then
        empty = L.PLAN_ALL_DONE
    end
    page.list:SetData(planSteps, empty)
    local hasToday = false
    for _, step in ipairs(planSteps) do
        if step.kind == "writ" and step.today then hasToday = true end
    end
    page.addToRoute:SetAlpha(hasToday and 1 or 0.4)
    if page.addToRoute.SetEnabled then page.addToRoute:SetEnabled(hasToday) end
end

------------------------------------------------------------------------
-- Professions page
------------------------------------------------------------------------
local PROF_SIDE = 218
local PROF_X = PAD + PROF_SIDE + 12
local PROF_WIDTH = LIST_WIDTH - PROF_SIDE - 12
local PROF_LIST_Y = 68
local AIM_H = 34 -- the "aim for skill" bar above the steps and shopping lists
local PROF_LIST_HEIGHT = HEIGHT - PAGE_TOP - PROF_LIST_Y - FOOTER_HEIGHT - 12 - 38 -- two note lines
local profView = "steps"
local profFrom = {} -- [profession key] = start typed by the player
local profTo = {}
local profSetAside -- function(itemID): what the professions above this one take of it (Prof.OwnedFor)

--- What a shopping row has, split: in the bags, and bought and still in the mailbox. A row only
-- has what the professions above it leave (Prof.OwnedFor), the bags first.
local function HaveSplit(entry)
    local pending = ns.Inventory.Pending(entry.id)
    local bags = min(entry.have, max(0, ns.ItemCount(entry.id) - pending))
    return bags, entry.have - bags
end
local profPlan

--- Tools the player chose to do without for a profession (their recipes are left out), or nil.
local function AvoidSet(key)
    local set = ns.char.profAvoid and ns.char.profAvoid[key]
    return set and next(set) and set or nil
end

--- The avoided tools as text for the plan signature, and their names for the summary (or nil).
local function AvoidSig(key)
    local ids = {}
    for item in pairs(AvoidSet(key) or {}) do ids[#ids + 1] = item end
    table.sort(ids)
    return table.concat(ids, ",")
end
local function AvoidNames(key)
    local names = {}
    for item in pairs(AvoidSet(key) or {}) do names[#names + 1] = ns.Prof.ItemName(item) end
    if #names == 0 then return nil end
    table.sort(names)
    return table.concat(names, ", ")
end

--- What the buy window counts as owned for the shown profession: with the character
--- switch, what the professions above it leave (nil = bags plus purchases in the mail).
local function ShopOwnedFn()
    if not (ns.db.profCharacter and profPlan) then return nil end
    return (ns.Prof.OwnedFor(profPlan.key))
end

--- A shopping row as a buy-window line: the whole amount the list needs, minus what is owned.
local function ShopBuyItem(entry, ownedFn)
    return { itemID = entry.id, qty = max(1, entry.quantity or entry.toBuy or 1), name = entry.name,
        estimate = entry.unit, need = true, ownedFn = ownedFn }
end

--- Rows of the shopping list that can be bought on the Auction House and still miss something.
local function ShopBuyable()
    local list = {}
    for _, entry in ipairs(profPlan and profPlan.shopping or {}) do
        if entry.kind ~= "craft" and not entry.crossed and (entry.toBuy or 0) > 0
            and not (entry.kind == "recipe" and entry.how == "vendor") then
            list[#list + 1] = entry
        end
    end
    -- the dearest first: the ones that matter most for the gold
    table.sort(list, function(a, b) return (a.cost or 0) > (b.cost or 0) end)
    return list
end

local COLOR_HEX = { orange = "|cffff8040", yellow = "|cffffff00", green = "|cff40c040", grey = "|cff909090" }

local ConfidenceText
local function Thresholds(recipe)
    return format("%s%d|r  %s%d|r  %s%d|r  %s%d|r", COLOR_HEX.orange, recipe.orange, COLOR_HEX.yellow, recipe.yellow,
        COLOR_HEX.green, recipe.green, COLOR_HEX.grey, recipe.grey)
end

-- where a recipe's numbers come from: the game, Classic values that match the game, or an estimate
local CONF_HEX = { game = GOOD_HEX, forever = GOOD_HEX, classic = ACCENT_HEX, estimate = "|cffff8f61" }
ConfidenceText = function(recipe)
    local level = ns.Prof.Confidence(recipe)
    return (CONF_HEX[level] or DIM_HEX) .. L["PROF_CONF_" .. level:upper()] .. "|r"
end

local EST_TEXT = { classic = "PROF_EST_CLASSIC", estimate = "PROF_EST_ESTIMATE", observed = "PROF_EST_OBSERVED",
    forever = "PROF_EST_FOREVER" }
local function FieldOrigin(recipe, field)
    local est = recipe.est and recipe.est[field]
    if not est then return GOOD_HEX .. L.PROF_EST_GAME .. "|r" end
    if est == "classic" and not recipe.inGame then return "|cffff8f61" .. L.PROF_EST_CLASSIC_UNSEEN .. "|r" end
    return (est == "estimate" and "|cffff8f61" or ACCENT_HEX) .. L[EST_TEXT[est]] .. "|r"
end

local function SourceText(recipe)
    if recipe.known then return L.PROF_SRC_KNOWN end
    if recipe.source == "unknown" then return L.PROF_SRC_UNKNOWN end
    if recipe.source == "trainer" then
        if recipe.trainerCost and recipe.trainerCost > 0 then return format(L.PROF_SRC_TRAINER_COST, ns.Money(recipe.trainerCost)) end
        return L.PROF_SRC_TRAINER
    end
    -- (Enchanting's formulas are known by the enchant's name only)
    local name = recipe.recipeItem and ns.Prof.ItemName(recipe.recipeItem)
        or (recipe.name and format(L.PROF_FORMULA, recipe.name)) or "?"
    if recipe.source == "vendor" then return format(L.PROF_SRC_VENDOR, name) end
    return format(L.PROF_SRC_OTHER, name)
end

local function HowText(how)
    if how == "vendor" then return L.PROF_HOW_VENDOR end
    if how == "craft" then return L.PROF_HOW_CRAFTED end
    return L.PROF_HOW_AH
end

--- A cooldown's length: "4 days", "23 h".
local function HoursText(hours)
    if hours >= 24 then return format(L.PROF_CD_DAYS, floor(hours / 24 + 0.5)) end
    return format(L.PROF_CD_HOURS, floor(hours + 0.5))
end

--- Where to get a recipe the character does not know, in a few words: the first vendor of its
-- faction (with the Merchant's Favor it costs), else what SourceText says.
local function WhereText(recipe, learnUnknown)
    local key = profPlan and profPlan.key
    if not key then return (learnUnknown and BAD_HEX or ACCENT_HEX) .. SourceText(recipe) .. "|r" end
    local way = ns.Prof.LearnWay(key, recipe, ns.db.profCharacter and ns.ItemCount or nil)
    local how, text = way.how, nil
    local place = way.name and (way.zone and format("%s (%s)", way.name, way.zone) or way.name)
    local cost = way.cost and way.cost > 0 and ns.Money(way.cost) or way.text
    if how == "known" then
        return GOOD_HEX .. L.PROF_SRC_KNOWN .. "|r"
    elseif how == "bags" then
        return GOOD_HEX .. format(L.PROF_WAY, L.PROF_WAY_BAGS) .. "|r"
    elseif how == "trainer" then
        text = L.PROF_WAY_TRAINER .. (place and (" " .. place) or "") .. (cost and (", " .. cost) or "")
    elseif how == "vendor" then
        text = L.PROF_WAY_VENDOR .. (place and (" " .. place) or "") .. (cost and (", " .. cost) or "")
    elseif how == "ah" then
        text = format(L.PROF_WAY_AH, ns.Money(way.cost))
    elseif how == "favor" then
        text = format(L.PROF_WAY_FAVOR, place or "?", way.favor)
    elseif how == "quest" then
        text = format(L.PROF_WAY_QUEST, way.text)
    elseif how == "drop" then
        text = way.text and format(L.PROF_WAY_DROP, way.text) or L.PROF_WAY_DROP_ANY
    elseif how == "object" then
        text = format(L.PROF_WAY_OBJECT, way.text)
    elseif how == "world" then
        text = format(L.PROF_WAY_WORLD, way.text)
    else
        return BAD_HEX .. format(L.PROF_WAY, L.PROF_SRC_UNKNOWN) .. "|r"
    end
    return ACCENT_HEX .. format(L.PROF_WAY, text) .. "|r"
end

--- What a craft step needs besides materials, for its second line: a pick of the player's, a
-- cooldown, where to get the recipe (first use only), tools and workstations the game named.
local function StepNotes(step)
    local recipe = step.recipe
    local notes = {}
    if step.picked then notes[#notes + 1] = ACCENT_HEX .. L.PROF_PICKED .. "|r" end
    if step.cooldown then notes[#notes + 1] = BAD_HEX .. format(L.PROF_CD_EVERY, HoursText(step.cooldown))
        .. (step.noOther and (" (" .. L.PROF_CD_NO_OTHER .. ")") or "") .. "|r" end
    -- a recipe needed for the first time: the best (or only) way to get it
    if step.firstUse and not recipe.known and not recipe.disenchant then
        notes[#notes + 1] = WhereText(recipe, step.learnUnknown)
    end
    if recipe.needs then notes[#notes + 1] = DIM_HEX .. format(L.PROF_NEEDS, table.concat(recipe.needs, ", ")) .. "|r" end
    return table.concat(notes, "   ")
end

--- What a tool step is for: made, bought because the skill cannot make it yet, or bought.
--- With `withWhere`, a recipe still to learn adds where to get it.
--- A tool step the player cannot simply do: made only at a higher skill, or a workstation with
--- nothing saying it can be bought.
local function ToolAlert(step)
    -- (a price on the Auction House or at a vendor means it can be bought: no alert)
    return step.kind == "tool" and not step.recipe and step.noPrice and (step.tooLow or step.station) and true or false
end

local function ToolText(step, withWhere)
    local text
    if step.recipe then
        text = format(step.station and L.PROF_TOOL_STATION or L.PROF_TOOL_CRAFT, step.forStep or "?")
        if withWhere and not step.recipe.known then text = text .. "   " .. WhereText(step.recipe) end
    else
        -- bought: where, and why not made
        text = format(step.station and L.PROF_TOOL_STATION or L.PROF_TOOL_CRAFT, step.forStep or "?")
        local parts = {}
        if step.buyHow then parts[#parts + 1] = format(L.PROF_TOOL_BUY_AT, HowText(step.buyHow)) end
        if step.tooLow then
            parts[#parts + 1] = L.PROF_TOOL_LOW
        elseif step.craftable and step.buyHow then
            parts[#parts + 1] = L.PROF_TOOL_CHEAPER
        end
        if #parts > 0 then text = text .. "  ·  " .. table.concat(parts, ", ") end
    end
    -- it cannot be made yet, or nothing says it can be bought: say so, and how to plan without it
    if ToolAlert(step) then
        text = BAD_HEX .. text .. "  ·  " .. format(L.PROF_TOOL_ALERT, step.name) .. "|r"
    end
    return text
end

local RouteUI = {} -- helpers of the professions page (one local: this file is near Lua's limit of 200)

--- Tooltip lines with who to visit: name, zone, coordinates and travel time, the closest first.
function RouteUI.NPCLines(npcs)
    for index, npc in ipairs(npcs) do
        if index > 6 then
            DimLine(format(L.PROF_LEARN_MORE, #npcs - 6))
            break
        end
        local where = npc.x and npc.x > 0 and format("%.1f, %.1f", npc.x, npc.y) or "?"
        if npc.seconds then where = where .. "   " .. DIM_HEX .. ns.Route.FormatTime(npc.seconds) .. "|r" end
        PairLine(RouteUI.NPCText(npc), where)
    end
end

local function CraftReagents(entry)
    local parts = {}
    for _, reagent in ipairs(entry.via and entry.via.reagents or {}) do
        parts[#parts + 1] = (reagent.count * entry.crafts) .. " " .. ns.Prof.ItemName(reagent.id)
    end
    return table.concat(parts, " + ")
end

--- "12 from 24 Linen Cloth" (plus where to learn the recipe when it is not known yet).
local function PrepText(step)
    local text = format(L.PROF_PREP_SUB, step.quantity, CraftReagents({ via = step.recipe, crafts = step.crafts }))
    -- only when the profession window was read: otherwise "not known" is a guess
    if not step.recipe.known and profPlan and ns.ProfGame.Get(profPlan.key) then
        local npc = ns.Prof.Trainers(profPlan.key, min(300, (step.recipe.orange or 0) + 1))[1]
        text = text .. "  ·  " .. ACCENT_HEX .. L.PROF_PREP_LEARN .. (npc and (": " .. RouteUI.NPCText(npc)) or "") .. "|r"
    end
    return text
end

local function ProfStepTooltip(row, step)
    if not GameTooltip then return end
    if step.kind == "prep" then
        AnchorTooltip(row, step.item)
        GameTooltip:AddLine(format(L.PROF_PREP, step.name), COLOR.good[1], COLOR.good[2], COLOR.good[3])
        DimLine(PrepText(step))
        DimLine(step.start and L.PROF_PREP_TT_START or format(L.PROF_PREP_TT_LATER, step.from))
        GameTooltip:Show()
        return
    end
    AnchorTooltip(row, step.kind == "craft" and ItemOf(step) or nil)
    if step.kind == "train" then
        GameTooltip:AddLine(format(L.PROF_TRAIN, step.name), COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
        DimLine(format(L.PROF_TRAIN_SUB, step.rank.skill, step.rank.level, step.at))
        if profPlan and (profPlan.key == "Cooking" or profPlan.key == "First Aid") and step.rank.skill >= 125 then
            DimLine(L.PROF_TRAIN_SECONDARY)
        end
        if profPlan then
            local bring = RouteUI.BringText(ns.Prof.RankSource(profPlan.key, step.rank.cap))
            if bring then DimLine(bring) end
            RouteUI.NPCLines(ns.Prof.Trainers(profPlan.key, step.rank.cap, true))
        end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L.PROF_CLICK_DETAILS, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
        GameTooltip:Show()
        return
    end
    if step.kind == "tool" then
        -- a runed rod the enchants need
        AnchorTooltip(row, step.item)
        PairLine(L.PROF_COL_COST, ns.Money(step.cost))
        DimLine(ToolText(step, true))
        if step.rod then DimLine(L.PROF_TOOL_TT) end
        GameTooltip:Show()
        return
    end
    local recipe = step.recipe
    GameTooltip:AddLine(step.name, 1, 1, 1)
    PairLine(L.PROF_TT_LEVELS, Thresholds(recipe))
    if recipe.disenchant then
        -- disenchanting: the gear it buys and what it gives
        PairLine(L.PROF_DE_CLASSIC, tostring(recipe.deSkill or 1))
        DimLine(L.PROF_DE_TT)
        DimLine(L.PROF_DE_COLOURS)
        GameTooltip:AddLine(" ")
        PairLine(L.PROF_TT_CHANCE, format("%d%%", floor((ns.Prof.Chance(recipe, step.from) or 0) * 100 + 0.5)))
        PairLine(L.PROF_TT_EXPECTED, format("%.1f  >  %d", step.expected, step.crafts))
        PairLine(L.PROF_DE_POOL, format(L.PROF_DE_POOL_N, recipe.pool or 0))
        if step.poolShort then DimLine(BAD_HEX .. L.PROF_DE_SHORT .. "|r") end
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(L.PROF_DE_GIVES, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
        for _, out in ipairs(recipe.outputs or {}) do
            GameTooltip:AddDoubleLine(format("%.2f x %s", out.count, ns.Prof.ItemName(out.id)),
                ns.Money((ns.Prof.BuyPrice(out.id) or 0) * out.count), 0.85, 0.86, 0.88, 1, 1, 1)
        end
        GameTooltip:AddDoubleLine(L.PROF_DE_EACH, ns.Money(step.each), 1, 1, 1, 1, 1, 1)
        GameTooltip:Show()
        return
    end
    PairLine(L.PROF_TT_SOURCE, recipe.known and SourceText(recipe) or WhereText(recipe, step.learnUnknown))
    if step.cooldown then
        PairLine(format(L.PROF_CD_EVERY, HoursText(step.cooldown)),
            BAD_HEX .. format(L.PROF_CD_STEP, step.crafts, HoursText((step.days or 0) * 24)) .. "|r")
        if step.noOther then DimLine(BAD_HEX .. L.PROF_CD_NO_OTHER .. "|r") end
    end
    if recipe.needs then DimLine(format(L.PROF_NEEDS, table.concat(recipe.needs, ", "))) end
    if step.picked then DimLine(ACCENT_HEX .. L.PROF_PICKED .. "|r") end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.PROF_TT_ORIGIN, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
    PairLine(L.PROF_TT_O_LEARN, FieldOrigin(recipe, "learn"))
    PairLine(L.PROF_TT_O_YELLOW, FieldOrigin(recipe, "yellow"))
    PairLine(L.PROF_TT_O_GREEN, FieldOrigin(recipe, "green"))
    PairLine(L.PROF_TT_O_GREY, FieldOrigin(recipe, "grey"))
    PairLine(L.PROF_TT_O_REAGENTS, recipe.inGame and (GOOD_HEX .. L.PROF_EST_GAME .. "|r")
        or (profPlan and profPlan.key == "Enchanting" and (GOOD_HEX .. L.PROF_EST_FOREVER .. "|r"))
        or ("|cffff8f61" .. L.PROF_EST_CLASSIC_UNSEEN .. "|r"))
    if recipe.enchant then
        local rod = ns.Prof.RodFor(recipe)
        if rod then PairLine(L.PROF_TT_ROD, ns.Prof.ItemName(rod)) end
    end
    if recipe.yield ~= 1 then PairLine(L.PROF_TT_YIELD, tostring(recipe.yield)) end
    GameTooltip:AddLine(" ")
    PairLine(L.PROF_TT_CHANCE, format("%d%%", floor((ns.Prof.Chance(recipe, step.from) or 0) * 100 + 0.5)))
    PairLine(L.PROF_TT_EXPECTED, format("%.1f  >  %d", step.expected, step.crafts))
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.PROF_TT_REAGENTS, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
    for _, reagent in ipairs(recipe.reagents) do
        local unit, how = ns.Prof.UnitPrice(profPlan.key, reagent.id, 1, step.from)
        GameTooltip:AddDoubleLine(format("%d x %s", reagent.count, ns.Prof.ItemName(reagent.id)),
            ns.Money(unit and unit * reagent.count) .. "  " .. DIM_HEX .. HowText(how) .. "|r",
            0.85, 0.86, 0.88, 1, 1, 1)
    end
    GameTooltip:AddDoubleLine(L.PROF_COL_EACH, ns.Money(step.each), 1, 1, 1, 1, 1, 1)
    if step.saleEach and recipe.product then
        local _, how = ns.Prof.SellPrice(recipe.product)
        PairLine(L.PROF_TT_SELLS, ns.Money(step.saleEach) .. "  " .. DIM_HEX .. HowText(how) .. "|r")
        PairLine(L.PROF_TT_NET, step.each and step.each >= step.saleEach and ns.Money(step.each - step.saleEach)
            or (GOOD_HEX .. "+" .. ns.Money(step.saleEach - (step.each or 0)) .. "|r"))
    end
    if step.learn and step.learn > 0 then PairLine(L.PROF_TT_LEARN, ns.Money(step.learn)) end
    if step.learnUnknown then DimLine(L.PROF_TT_UNKNOWN) end
    GameTooltip:AddLine(" ")
    GameTooltip:AddLine(L.PROF_CLICK_DETAILS, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
    GameTooltip:Show()
end

--- Names of the crafted materials a shopping entry goes into.
local function ShopParents(entry)
    local names = {}
    for _, itemID in ipairs(entry.parents or {}) do names[#names + 1] = ns.Prof.ItemName(itemID) end
    return table.concat(names, ", ")
end

--- "24 Linen Cloth + 1 Coarse Thread": everything a crafted row's crafts use.
local function ShopTooltip(row, entry)
    if not GameTooltip then return end
    if not AnchorTooltip(row, ItemOf(entry)) then GameTooltip:AddLine(entry.name, 1, 1, 1) end
    if entry.kind == "craft" then
        if (entry.crafts or 0) > 0 then
            GameTooltip:AddLine(format(L.PROF_CRAFT_INTO, CraftReagents(entry), entry.quantity, entry.name, entry.crafts),
                COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], true)
        end
        PairLine(L.PROF_TT_CRAFT_TOTAL, tostring(entry.total))
        PairLine(L.PROF_TT_CRAFT_USED, tostring(entry.used))
        if entry.fromSteps > 0 then PairLine(L.PROF_TT_CRAFT_STEPS, tostring(entry.fromSteps)) end
        PairLine(L.PROF_TT_CRAFT_LEFT, tostring(entry.quantity))
        PairLine(L.PROF_TT_CRAFT_EACH, ns.Money(entry.unit))
        if entry.parents then DimLine(format(L.PROF_FOR, ShopParents(entry))) end
        DimLine(L.PROF_TT_CRAFT_ROW)
        GameTooltip:Show()
        return
    end
    PairLine(L.PROF_COL_NEED, tostring(entry.quantity))
    if ns.db.profCharacter then
        local bags, inMail = HaveSplit(entry)
        PairLine(L.PROF_COL_HAVE, format(L.PROF_HAVE_BAGS, bags))
        if inMail > 0 then
            GameTooltip:AddLine(format(L.PROF_HAVE_MAIL, inMail), COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], true)
        end
        local _, _, bank, mail = ns.Inventory.Count(entry.id)
        mail = max(0, mail - ns.Inventory.Pending(entry.id))
        if bank + mail > 0 then DimLine(format(L.PROF_HAVE_ELSEWHERE, bank, mail)) end
        -- what other professions' lists keep for themselves
        for _, taken in ipairs(profSetAside and profSetAside(entry.id) or {}) do
            local info = ns.Prof.BY_KEY[taken.key]
            DimLine(format(L.PROF_HAVE_SET_ASIDE, taken.n, info and L[info.label] or taken.key))
        end
    end
    PairLine(L.PROF_COL_BUY, tostring(entry.toBuy))
    PairLine(L.PROF_COL_UNIT, ns.Money(entry.unit) .. "  " .. DIM_HEX .. HowText(entry.how) .. "|r")
    if entry.parents then DimLine(format(L.PROF_FOR, ShopParents(entry))) end
    if entry.kind == "recipe" then DimLine(format(L.PROF_RECIPE_ROW, entry.forStep, entry.forSkill)) end
    if entry.crossed then DimLine(L.PROF_TT_CROSSED) end
    if entry.kind == "recipe" and entry.how == "vendor" and entry.recipe then
        DimLine(WhereText(entry.recipe))
    elseif entry.how == "vendor" then
        DimLine(L.PROF_TT_VENDOR)
    end
    GameTooltip:Show()
end

------------------------------------------------------------------------
-- Professions route (all the character's professions at once)
------------------------------------------------------------------------
function RouteUI.ProfLabel(key)
    local info = ns.Prof.BY_KEY[key]
    return info and L[info.label] or key
end

--- "Auction House (Orgrimmar)", or the NPC's name.
function RouteUI.StopTitle(stop)
    local site = stop.site
    if site.kind ~= "city" then return site.name end
    local auction = false
    for _, errand in ipairs(stop.errands) do if errand.kind == "ah" then auction = true end end
    return format("%s (%s)", auction and L.PROF_ROUTE_AUCTION or L.PROF_ROUTE_SUPPLIES, site.name)
end

--- "Cooking: Artisan, quest Clamlette Surprise", "First Aid: Expert, buy and use Expert First Aid - Under Wraps"
function RouteUI.RankText(key, rank, source)
    local text = format("%s: %s", RouteUI.ProfLabel(key), L[rank.label])
    if not source then return text end
    if source.how == "book" then return text .. ", " .. format(L.PROF_LEARN_BOOK, ns.Prof.ItemName(source.item)) end
    return text .. ", " .. format(L.PROF_LEARN_QUEST, source.quest)
end

--- "Bring 12 x Giant Egg, 10 x Zesty Clam Meat", or nil.
function RouteUI.BringText(source)
    if not source or not source.bring then return nil end
    local parts = {}
    for _, bring in ipairs(source.bring) do parts[#parts + 1] = bring[2] .. " x " .. ns.Prof.ItemName(bring[1]) end
    return format(L.PROF_LEARN_BRING, table.concat(parts, ", "))
end

--- "Timothy Worthington (Dustwallow Marsh)"
function RouteUI.NPCText(npc)
    return npc.zone and npc.zone ~= "" and format("%s (%s)", npc.name, npc.zone) or npc.name
end

function RouteUI.ErrandText(errand)
    local prof = RouteUI.ProfLabel(errand.key)
    if errand.kind == "ah" then return format(L.PROF_ROUTE_DO_AH, #errand.items, prof) end
    if errand.kind == "supplies" then return format(L.PROF_ROUTE_DO_SUPPLIES, #errand.items, prof) end
    if errand.kind == "recipe" then return format(L.PROF_ROUTE_DO_RECIPE, ns.Prof.ItemName(errand.items[1].id)) end
    if errand.kind == "rank" then
        local text = RouteUI.RankText(errand.key, errand.rank, errand.source)
        return errand.craftTo and text .. " (" .. format(L.PROF_ROUTE_CRAFT_TO, errand.craftTo) .. ")" or text
    end
    -- one visit, lesson by lesson: "1 recipes, craft to 290, 1 recipes"
    local parts = {}
    for _, group in ipairs(errand.groups) do
        if group.craftTo then parts[#parts + 1] = format(L.PROF_ROUTE_CRAFT_TO, group.craftTo) end
        for _, rank in ipairs(group.ranks) do parts[#parts + 1] = L[rank.label] end
        if #group.recipes > 0 then parts[#parts + 1] = format(L.PROF_ROUTE_RECIPES, #group.recipes) end
    end
    return format(L.PROF_ROUTE_DO_TRAIN, prof, table.concat(parts, ", "))
end

--- True when something has to be crafted at a stop (or on the way) before its lessons are over.
function RouteUI.CraftsAt(errand)
    if errand.craftTo then return true end
    for _, group in ipairs(errand.groups or {}) do if group.craftTo then return true end end
    return false
end

--- "Alchemy 112 > 125,  Tailoring 80 > 150"
function RouteUI.CraftText(craft)
    local parts = {}
    for _, step in ipairs(craft) do
        parts[#parts + 1] = format("%s %d > %d", RouteUI.ProfLabel(step.key), step.from or 0, step.to)
    end
    return table.concat(parts, ",  ")
end

function RouteUI.RowTooltip(row, item)
    if not GameTooltip then return end
    AnchorTooltip(row)
    if item.kind == "craft" then
        GameTooltip:AddLine(L.PROF_ROUTE_CRAFT, 1, 1, 1)
        GameTooltip:AddLine(RouteUI.CraftText(item.craft), COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], true)
        DimLine(item.last and L.PROF_ROUTE_CRAFT_LAST or L.PROF_ROUTE_CRAFT_TT)
    elseif item.kind == "trip" then
        local trip = item.trip
        GameTooltip:AddLine(format(trip.now and L.PROF_ROUTE_TRIP_NOW or L.PROF_ROUTE_TRIP, trip.index), 1, 1, 1)
        PairLine(L.PROF_ROUTE_COL_TRAVEL, ns.Route.FormatTime(trip.seconds))
        if trip.cost > 0 then PairLine(L.PROF_COL_COST, ns.Money(trip.cost)) end
        DimLine(L.PROF_ROUTE_TRIP_TT)
    elseif item.kind == "missing" then
        GameTooltip:AddLine(RouteUI.ErrandText(item.errand), 1, 1, 1)
        DimLine(L.PROF_ROUTE_NOWHERE_SUB)
    else
        local stop = item.stop
        GameTooltip:AddLine(stop.order .. ". " .. RouteUI.StopTitle(stop), 1, 1, 1)
        PairLine(L.COL_ZONE, stop.site.zone or "?")
        for _, errand in ipairs(stop.errands) do
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(RouteUI.ErrandText(errand), COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], true)
            for _, entry in ipairs(errand.items or {}) do
                PairLine(entry.n .. " x " .. ns.Prof.ItemName(entry.id), entry.bring and L.PROF_LEARN_BRING_TAG or entry.cost and ns.Money(entry.cost) or (DIM_HEX .. L.NO_PRICE .. "|r"))
            end
            for _, recipe in ipairs(errand.recipes or {}) do
                PairLine(ns.Prof.RecipeName(recipe), recipe.trainerCost and ns.Money(recipe.trainerCost) or "")
            end
            if RouteUI.CraftsAt(errand) then DimLine(L.PROF_ROUTE_STAY_TT) end
        end
        GameTooltip:AddLine(" ")
        if stop.leg then
            GameTooltip:AddLine(UI.LegText(stop, true), 0.85, 0.86, 0.88, true)
        else
            DimLine(L.PROF_ROUTE_HERE)
        end
        if stop.site.approx then DimLine(L.PROF_ROUTE_APPROX_TT) end
        GameTooltip:AddLine(L.PROF_ROUTE_CLICK, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], true)
    end
    GameTooltip:Show()
end

local function CreateProfButton(page, prof, index)
    local button = CreateFrame("Button", nil, page)
    button:SetSize(PROF_SIDE, 40)
    button:SetPoint("TOPLEFT", PAD, -(26 + (index - 1) * 42))
    button.bg = Rounded(button, "BACKGROUND", COLOR.panel)
    button.bg:SetAllPoints()
    button.border = AddBorder(button)
    button.bar = Fill(button, "ARTWORK", COLOR.accent)
    button.bar:SetPoint("TOPLEFT")
    button.bar:SetPoint("BOTTOMLEFT")
    button.bar:SetWidth(2)
    button.bar:Hide()
    button.icon = button:CreateTexture(nil, "ARTWORK")
    button.icon:SetSize(26, 26)
    button.icon:SetPoint("LEFT", 10, 0)
    button.icon:SetTexture(prof.icon)
    button.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    button.name = Text(button, "Strong")
    button.name:SetPoint("TOPLEFT", 46, -5)
    button.name:SetText(L[prof.label])
    button.skill = Text(button, "Small")
    button.skill:SetPoint("TOPLEFT", 46, -22)
    button.prof = prof
    button:SetScript("OnEnter", function(self) self.bg:SetVertexColor(COLOR.header[1], COLOR.header[2], COLOR.header[3], 1) end)
    button:SetScript("OnLeave", function(self) self.bg:SetVertexColor(COLOR.panel[1], COLOR.panel[2], COLOR.panel[3], 1) end)
    button:SetScript("OnClick", function()
        Click()
        ns.db.profKey = prof.key
        UI.Refresh()
    end)
    return button
end

-- The professions page is built in parts: Lua refuses the whole file if one function uses more than 60
-- outer locals, and BuildProfPage was over it.

--- The route view of the professions page.
function RouteUI.Build(page)
    -- route view: every profession of the character together, trip by trip
    local routeBar = CreateFrame("Frame", nil, page)
    routeBar:SetPoint("TOPLEFT", PROF_X, -PROF_LIST_Y)
    routeBar:SetSize(PROF_WIDTH, AIM_H - 6)
    local routeBarBg = Rounded(routeBar, "BACKGROUND", COLOR.panel, 0, true)
    routeBarBg:SetAllPoints()
    AddBorder(routeBar, COLOR.border, true)
    routeBar:Hide()
    page.routeBar = routeBar
    local function BarTooltip(button, title, text)
        button:HookScript("OnEnter", function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(title, 1, 1, 1)
            GameTooltip:AddLine(text, COLOR.dim[1], COLOR.dim[2], COLOR.dim[3], true)
            GameTooltip:Show()
        end)
        button:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end
    page.routeTomTom = CreateButton(routeBar, L.PROF_ROUTE_TOMTOM, 120, function()
        local route = ns.ProfRoute.Get()
        local trip = route and route.trips[1]
        if not trip then return end
        local points = {}
        for _, stop in ipairs(trip.stops) do
            local site = stop.site
            points[#points + 1] = { mapID = site.mapID, x = site.x, y = site.y,
                title = stop.order .. ". " .. RouteUI.StopTitle(stop) }
        end
        local sent = ns.Map.SendPointsToTomTom(points)
        if ns.Print then ns.Print(sent and format(L.PROF_ROUTE_SENT, sent) or L.PROF_ROUTE_NO_TOMTOM) end
    end)
    page.routeTomTom:SetHeight(22)
    page.routeTomTom:SetPoint("RIGHT", -6, 0)
    BarTooltip(page.routeTomTom, L.PROF_ROUTE_TOMTOM, L.PROF_ROUTE_TOMTOM_TT)
    page.routeBuy = CreateButton(routeBar, L.PROF_BUY_ALL, 100, function()
        local route = ns.ProfRoute.Get()
        local items = {}
        for _, trip in ipairs(route and route.trips or {}) do
            for _, stop in ipairs(trip.stops) do
                for _, errand in ipairs(stop.errands) do
                    if errand.kind == "ah" then
                        local ownedFn = ns.Prof.OwnedFor(errand.key)
                        for _, item in ipairs(errand.items) do
                            items[#items + 1] = { itemID = item.id, qty = max(1, math.ceil((item.need or item.n) - 0.001)),
                                name = ns.Prof.ItemName(item.id), estimate = item.unit, need = true, ownedFn = ownedFn }
                        end
                    end
                end
            end
        end
        if #items == 0 then return end
        ns.Buy.OpenItems(L.PROF_ROUTE_BUY_TITLE, items)
    end)
    page.routeBuy:SetHeight(22)
    page.routeBuy:SetPoint("RIGHT", page.routeTomTom, "LEFT", -6, 0)
    BarTooltip(page.routeBuy, L.PROF_BUY_ALL, L.PROF_ROUTE_BUY_TT)
    page.routeRedo = CreateButton(routeBar, L.PROF_ROUTE_REDO, 110, function()
        ns.ProfRoute.Invalidate()
        UI.Refresh()
    end)
    page.routeRedo:SetHeight(22)
    page.routeRedo:SetPoint("RIGHT", page.routeBuy, "LEFT", -6, 0)
    BarTooltip(page.routeRedo, L.PROF_ROUTE_REDO, L.PROF_ROUTE_REDO_TT)
    page.routeInfo = Text(routeBar, "Small")
    page.routeInfo:SetPoint("LEFT", 12, 0)
    page.routeInfo:SetPoint("RIGHT", page.routeRedo, "LEFT", -10, 0)
    page.routeInfo:SetWordWrap(false)

    local routeColumns = {
        { title = L.PROF_ROUTE_COL_STOP, width = 220, text = function(row)
            if row.kind == "trip" then
                return ACCENT_HEX .. format(row.trip.now and L.PROF_ROUTE_TRIP_NOW or L.PROF_ROUTE_TRIP, row.trip.index) .. "|r"
            elseif row.kind == "craft" then
                return IconText("Interface\\Icons\\Trade_BlackSmithing", L.PROF_ROUTE_CRAFT)
            elseif row.kind == "missing" then
                return BAD_HEX .. L.PROF_ROUTE_NOWHERE .. "|r"
            end
            local icon = row.stop.site.kind == "city" and "Interface\\Icons\\INV_Misc_Coin_02" or "Interface\\Icons\\INV_Misc_Book_09"
            return IconText(icon, row.stop.order .. ". " .. RouteUI.StopTitle(row.stop))
        end, sub = function(row)
            if row.kind == "trip" then
                return format(L.PROF_ROUTE_TRIP_SUB, #row.trip.stops, ns.Route.FormatTime(row.trip.seconds))
            elseif row.kind ~= "stop" then
                return ""
            end
            local site = row.stop.site
            return DIM_HEX .. (site.zone or "") .. (site.approx and ("  " .. L.PROF_ROUTE_APPROX) or "") .. "|r"
        end },
        { title = L.PROF_ROUTE_COL_TODO, width = 340, text = function(row)
            if row.kind == "craft" then return RouteUI.CraftText(row.craft) end
            if row.kind == "missing" then return RouteUI.ErrandText(row.errand) end
            if row.kind == "trip" then return "" end
            local parts = {}
            for _, errand in ipairs(row.stop.errands) do parts[#parts + 1] = RouteUI.ErrandText(errand) end
            return table.concat(parts, ";  ")
        end, sub = function(row)
            if row.kind == "craft" then return DIM_HEX .. (row.last and L.PROF_ROUTE_CRAFT_LAST or L.PROF_ROUTE_CRAFT_SUB) .. "|r" end
            if row.kind == "missing" then return DIM_HEX .. L.PROF_ROUTE_NOWHERE_SUB .. "|r" end
            if row.kind ~= "stop" then return "" end
            local names, crafts = {}, false
            for _, errand in ipairs(row.stop.errands) do
                crafts = crafts or RouteUI.CraftsAt(errand)
                for _, item in ipairs(errand.items or {}) do
                    if #names < 6 then names[#names + 1] = item.n .. " x " .. ns.Prof.ItemName(item.id) end
                end
            end
            if #names == 0 and crafts then names[1] = L.PROF_ROUTE_STAY end
            return DIM_HEX .. table.concat(names, ", ") .. "|r"
        end },
        { title = L.PROF_ROUTE_COL_TRAVEL, width = 134, text = function(row)
            return row.kind == "stop" and (row.stop.leg and UI.LegText(row.stop) or L.PROF_ROUTE_HERE) or ""
        end, sub = function(row)
            return row.kind == "stop" and (DIM_HEX .. (UI.LegSummary(row.stop.leg) or "") .. "|r") or ""
        end },
        { title = L.PROF_COL_COST, width = 100, justify = "RIGHT", text = function(row)
            if row.kind == "stop" then return row.stop.cost > 0 and ns.Money(row.stop.cost) or "" end
            if row.kind == "trip" then return row.trip.cost > 0 and ns.Money(row.trip.cost) or "" end
            return ""
        end },
    }
    page.route = CreateList(page, routeColumns, PROF_LIST_HEIGHT - AIM_H, PROF_WIDTH, 42)
    page.route:SetPoint("TOPLEFT", PROF_X, -(PROF_LIST_Y + AIM_H))
    page.route:Hide()
    page.route.onEnter = RouteUI.RowTooltip
    page.route.onClick = function(row)
        if row.kind ~= "stop" then return end
        local site = row.stop.site
        if site.mapID then ns.Map.PointTo(site.mapID, site.x, site.y, RouteUI.StopTitle(row.stop)) end
    end
end

--- The learn view: every rank and recipe the plan still needs, and who to visit for each.
function RouteUI.BuildLearn(page)
    local columns = {
        { title = L.PROF_LEARN_COL_WHAT, width = 270, text = function(row)
            if row.kind == "rank" then
                return IconText("Interface\\Icons\\INV_Misc_Book_09", ACCENT_HEX .. format(L.PROF_TRAIN, row.name) .. "|r")
            end
            return IconText(row.recipe.product and ns.ItemIcon(row.recipe.product) or "Interface\\Icons\\INV_Scroll_03", row.name)
        end, sub = function(row)
            if row.source then
                return DIM_HEX .. (row.source.how == "book" and format(L.PROF_LEARN_BOOK, ns.Prof.ItemName(row.source.item))
                    or format(L.PROF_LEARN_QUEST, row.source.quest)) .. "|r"
            end
            if row.kind == "rank" then return DIM_HEX .. format(L.PROF_LEARN_RANK, row.rank.level or 1, row.by) .. "|r" end
            return DIM_HEX .. format(L.PROF_LEARN_USED, row.by) .. "|r"
        end },
        { title = L.PROF_LEARN_COL_WHEN, width = 90, text = function(row)
            if profPlan and row.at <= profPlan.from then return GOOD_HEX .. L.PROF_LEARN_NOW .. "|r" end
            return format(L.PROF_LEARN_AT, row.at)
        end },
        { title = L.PROF_LEARN_COL_WHO, width = 334, text = function(row)
            local npc = row.npcs[1]
            if npc then return RouteUI.NPCText(npc) end
            if row.recipe then return WhereText(row.recipe) end
            return BAD_HEX .. L.PROF_ROUTE_NOWHERE .. "|r"
        end, sub = function(row)
            local npc = row.npcs[1]
            if not npc then return "" end
            local text = npc.x and npc.x > 0 and format("/way %.1f %.1f", npc.x, npc.y) or ""
            if npc.seconds then text = text .. "  ·  " .. ns.Route.FormatTime(npc.seconds) end
            if #row.npcs > 1 then text = text .. "  ·  " .. format(L.PROF_LEARN_MORE, #row.npcs - 1) end
            return DIM_HEX .. text .. "|r"
        end },
        { title = L.PROF_COL_COST, width = 100, justify = "RIGHT", text = function(row)
            return row.cost and row.cost > 0 and ns.Money(row.cost) or ""
        end },
    }
    page.learn = CreateList(page, columns, PROF_LIST_HEIGHT - AIM_H, PROF_WIDTH, 42)
    page.learn:SetPoint("TOPLEFT", PROF_X, -(PROF_LIST_Y + AIM_H))
    page.learn:Hide()
    page.learn.onEnter = function(row, lesson)
        if not GameTooltip then return end
        AnchorTooltip(row, lesson.recipe and lesson.recipe.product or nil)
        GameTooltip:AddLine(lesson.name, 1, 1, 1)
        if lesson.recipe then PairLine(L.PROF_TT_SOURCE, WhereText(lesson.recipe)) end
        local bring = RouteUI.BringText(lesson.source)
        if bring then DimLine(bring) end
        if #lesson.npcs > 0 then
            GameTooltip:AddLine(" ")
            RouteUI.NPCLines(lesson.npcs)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L.PROF_LEARN_CLICK, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
        end
        GameTooltip:Show()
    end
    page.learn.onClick = function(lesson)
        local npc = lesson.npcs[1]
        if not npc then return end
        if ns.Map.WaypointToNPC(npc) then
            ns.Print(format(L.PROF_WAY_SET, npc.name, npc.zone, npc.x, npc.y))
        else
            ns.Print(format(L.PROF_WAY_NONE, npc.name))
        end
    end
end

function RouteUI.RefreshLearn(page)
    local lessons = profPlan and ns.Prof.Lessons(profPlan, ns.db.profCharacter and ns.ItemCount or nil) or {}
    page.learn:SetData(lessons, profPlan and L.PROF_LEARN_NONE or L.PROF_DONE)
end

--- The steps list of the professions page.
function RouteUI.BuildSteps(page)
    -- steps
    local stepColumns = {
        { title = L.PROF_COL_RANGE, width = 96, text = function(step)
            if step.kind == "train" then return ACCENT_HEX .. "> " .. step.at .. "|r" end
            if step.kind == "prep" then
                return GOOD_HEX .. (step.start and L.PROF_PREP_START or ("> " .. step.from)) .. "|r"
            end
            return format("%d  >  %d", step.from, step.to)
        end },
        { title = L.PROF_COL_RECIPE, width = 330,
            text = function(step)
                if step.kind == "train" then
                    return format("|T%s:16:16:0:0:64:64:5:59:5:59|t  %s", "Interface\\Icons\\INV_Misc_Book_09",
                        ACCENT_HEX .. format(L.PROF_TRAIN, step.name) .. "|r")
                end
                if step.kind == "tool" then
                    return IconText(ns.ItemIcon(step.item), ACCENT_HEX .. format(step.recipe and L.PROF_TOOL or L.PROF_TOOL_GET, step.name) .. "|r")
                end
                if step.kind == "prep" then
                    return IconText(ns.ItemIcon(step.item), GOOD_HEX .. format(L.PROF_PREP, step.name) .. "|r")
                end
                local icon
                if step.recipe.disenchant then icon = "Interface\\Icons\\INV_Enchant_Disenchant"
                elseif not step.recipe.product then icon = "Interface\\Icons\\Trade_Engraving"
                else icon = ns.ItemIcon(step.recipe.product) end
                return IconText(icon, step.name)
            end,
            sub = function(step)
                if step.kind == "train" then
                    -- who to visit first: the closest one
                    local npc = profPlan and ns.Prof.Trainers(profPlan.key, step.rank.cap, true)[1]
                    if npc then
                        return format(L.PROF_TRAIN_WHO, RouteUI.NPCText(npc), step.rank.skill, step.rank.level)
                    end
                    return format(L.PROF_TRAIN_SUB, step.rank.skill, step.rank.level, step.at)
                end
                if step.kind == "tool" then
                    return ToolText(step, true)
                end
                if step.kind == "prep" then return PrepText(step) end
                if step.recipe.disenchant then
                    return Thresholds(step.recipe) .. "  " .. ConfidenceText(step.recipe) .. "   " .. DIM_HEX
                        .. format(L.PROF_DE_SUB, step.recipe.pool or 0) .. "|r"
                end
                -- what it needs besides materials takes the place of where the numbers come from
                local notes = StepNotes(step)
                if notes ~= "" then return Thresholds(step.recipe) .. "   " .. notes end
                return Thresholds(step.recipe) .. "  " .. ConfidenceText(step.recipe)
            end },
        { title = L.PROF_COL_CRAFTS, width = 72, justify = "RIGHT", text = function(step)
            return (step.kind == "craft" or step.kind == "tool" or step.kind == "prep") and ("x" .. step.crafts) or ""
        end },
        { title = L.PROF_COL_EACH, width = 100, justify = "RIGHT", text = function(step)
            return (step.kind == "craft" or step.kind == "tool") and ns.Money(step.each) or ""
        end },
        { title = L.PROF_COL_COST, width = 104, justify = "RIGHT", text = function(step)
            return (step.kind == "craft" or step.kind == "tool") and ns.Money(step.cost) or ""
        end },
        { title = L.PROF_COL_RUNNING, width = 92, justify = "RIGHT", text = function(step)
            return step.running and (DIM_HEX .. ns.Money(step.running) .. "|r") or ""
        end },
    }
    page.steps = CreateList(page, stepColumns, PROF_LIST_HEIGHT - AIM_H, PROF_WIDTH, 42)
    page.steps:SetPoint("TOPLEFT", PROF_X, -(PROF_LIST_Y + AIM_H))
    page.steps.onEnter = ProfStepTooltip
    page.steps.onClick = function(step) if step.kind ~= "prep" then page.ShowDetails(step) end end
end

--- The details panel of a step: defines page.ShowDetails.
function RouteUI.BuildDetails(page)
    -- details of a step, opened by clicking it: what it needs besides materials, the NPCs to
    -- visit (waypoint, Wowhead link) and other recipes for the same skill points
    local DETAILS_W = PROF_WIDTH
    local DETAILS_H = PROF_LIST_Y - 32 + PROF_LIST_HEIGHT
    local details = CreateFrame("Frame", nil, page)
    details:SetSize(DETAILS_W, DETAILS_H)
    details:SetPoint("TOPLEFT", PROF_X, -32)
    details:SetFrameStrata("DIALOG")
    details:EnableMouse(true)
    local detailsBg = Rounded(details, "BACKGROUND", { 0.075, 0.082, 0.100, 0.99 })
    detailsBg:SetAllPoints()
    AddBorder(details, { 1, 1, 1, 0.12 })
    AddShadow(details)
    details:Hide()
    page:HookScript("OnHide", function() details:Hide() end)
    page.details = details

    local detailsClose = CreateIconButton(details, "close", 26, function() details:Hide() end)
    detailsClose:SetPoint("TOPRIGHT", -8, -8)
    details.title = Text(details, "Header")
    details.title:SetPoint("TOPLEFT", 16, -14)
    details.title:SetWidth(DETAILS_W - 420)
    -- links to Wowhead's WoW Forever pages: shown in a box to copy (the game cannot open a browser)
    local copyBox = CreateFrame("EditBox", nil, details)
    copyBox:SetSize(DETAILS_W - 32 - 170, 24)
    copyBox:SetPoint("BOTTOMLEFT", 16, 12)
    copyBox:SetAutoFocus(false)
    copyBox:SetFontObject("ChatFontNormal")
    copyBox:SetTextInsets(8, 8, 0, 0)
    local copyBg = Rounded(copyBox, "BACKGROUND", COLOR.panel, 0, true)
    copyBg:SetAllPoints()
    AddBorder(copyBox, { 1, 1, 1, 0.14 }, true)
    copyBox:SetScript("OnTextChanged", function(self, user)
        if user then self:SetText(self.value or "") self:HighlightText() end -- read-only
    end)
    copyBox:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
    copyBox:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
    copyBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    details.status = Text(details, "Small")
    details.status:SetPoint("BOTTOMLEFT", copyBox, "TOPLEFT", 2, 6)
    details.status:SetWidth(DETAILS_W - 40)
    local function Copy(url, status)
        copyBox.value = url
        copyBox:SetText(url)
        copyBox:SetFocus()
        copyBox:HighlightText()
        details.status:SetText(status or (DIM_HEX .. L.PROF_COPY_HINT .. "|r"))
    end
    local WOWHEAD = "https://www.wowhead.com/forever/"
    local function NpcURL(npc)
        if npc.id and npc.id > 0 then return WOWHEAD .. "npc=" .. npc.id end
        return WOWHEAD .. "search?q=" .. npc.name:gsub(" ", "+")
    end
    -- back to the cheapest plan: forget the recipes picked for this profession
    details.reset = CreateButton(details, L.PROF_RESET_PICKS, 150, function()
        if profPlan then ns.char.profPrefer[profPlan.key] = nil end
        if profPlan and ns.char.profAvoid then ns.char.profAvoid[profPlan.key] = nil end
        details:Hide()
        UI.Refresh()
    end)
    details.reset:FitToText(28)
    details.reset:SetPoint("BOTTOMRIGHT", -16, 11)
    -- a tool that cannot be had yet: plan with recipes that do not need it
    details.avoid = CreateButton(details, L.PROF_TOOL_AVOID, 170, function(self)
        if not (profPlan and self.item) then return end
        ns.char.profAvoid = ns.char.profAvoid or {}
        ns.char.profAvoid[profPlan.key] = ns.char.profAvoid[profPlan.key] or {}
        ns.char.profAvoid[profPlan.key][self.item] = true
        details:Hide()
        UI.Refresh()
    end)
    details.avoid:FitToText(28)
    details.avoid:SetPrimary(true)
    details.avoid:Hide()
    details.linkItem = CreateButton(details, L.PROF_LINK_ITEM, 120, function(self)
        if self.url then Copy(self.url) end
    end)
    details.linkItem:FitToText(28)
    details.linkItem:SetPoint("RIGHT", detailsClose, "LEFT", -10, 0)
    details.linkRecipe = CreateButton(details, L.PROF_LINK_RECIPE, 120, function(self)
        if self.url then Copy(self.url) end
    end)
    details.linkRecipe:FitToText(28)
    details.linkRecipe:SetPoint("RIGHT", details.linkItem, "LEFT", -6, 0)

    details.info = Text(details, "Small")
    details.info:SetPoint("TOPLEFT", 16, -42)
    details.info:SetWidth(DETAILS_W - 32)
    details.info:SetWordWrap(true)
    details.info:SetJustifyV("TOP")
    details.info:SetHeight(56)

    local LIST_INNER = DETAILS_W - 32
    details.placesTitle = Text(details, "Strong")
    details.placesTitle:SetPoint("TOPLEFT", 16, -104)
    local placeColumns = {
        { title = L.PROF_COL_PLACE, width = LIST_INNER - 444,
            text = function(npc) return npc.name end,
            sub = function(npc)
                if npc.station then
                    -- a workstation: craft next to one, or make one from its blueprint
                    local text = npc.placed and L.PROF_STATION_PLACED or L.PROF_STATION
                    if npc.blueprint then
                        local info = ns.Prof.BY_KEY[npc.blueprintProf]
                        text = text .. "  ·  " .. format(npc.placed and L.PROF_STATION_MAKE_PLACED or L.PROF_STATION_MAKE, ns.Prof.ItemName(npc.blueprint),
                            info and L[info.label] or npc.blueprintProf)
                    end
                    return DIM_HEX .. text .. "|r"
                end
                local faction = npc.faction == "A" and L.PROF_FACTION_A or (npc.faction == "H" and L.PROF_FACTION_H) or nil
                local text = npc.zone .. (faction and ("  ·  " .. faction) or "")
                if npc.cap then text = text .. "  ·  " .. L.PROF_TO .. " " .. npc.cap end
                return DIM_HEX .. text .. "|r"
            end },
        { title = L.PROF_COL_WHERE, width = 190, text = function(npc)
            if npc.station then return DIM_HEX .. (npc.placed and L.PROF_STATION_WHERE_PLACED or L.PROF_STATION_WHERE) .. "|r" end
            if npc.x and npc.x > 0 then return format("/way %.1f %.1f", npc.x, npc.y) end
            return DIM_HEX .. "-|r"
        end },
        { title = "", width = 120, button = L.PROF_WAYPOINT, onClick = function(npc)
            if ns.Map.WaypointToNPC(npc) then
                details.status:SetText(GOOD_HEX .. format(L.PROF_WAY_SET, npc.name, npc.zone, npc.x, npc.y) .. "|r")
            else
                Copy(NpcURL(npc), ACCENT_HEX .. format(L.PROF_WAY_NONE, npc.name) .. "|r  " .. DIM_HEX
                    .. L.PROF_COPY_HINT .. "|r")
            end
        end },
        { title = "", width = 110, button = L.PROF_WOWHEAD, onClick = function(npc) Copy(NpcURL(npc)) end },
    }
    local PLACES_H = 28 + 2 * 36 + 4
    details.places = CreateList(details, placeColumns, PLACES_H, LIST_INNER, 36)
    details.places:SetPoint("TOPLEFT", 16, -122)

    details.altTitle = Text(details, "Strong")
    details.altTitle:SetPoint("TOPLEFT", 16, -122 - PLACES_H - 10)
    local altColumns = {
        { title = L.PROF_COL_RECIPE, width = LIST_INNER - 434,
            text = function(alt)
                local icon = alt.recipe.product and ns.ItemIcon(alt.recipe.product) or "Interface\\Icons\\Trade_Engraving"
                return IconText(icon, alt.name)
            end,
            sub = function(alt)
                local notes = {}
                if alt.cooldown then notes[#notes + 1] = BAD_HEX .. format(L.PROF_CD_EVERY, HoursText(alt.cooldown)) .. "|r" end
                if not alt.recipe.known and alt.recipe.source ~= "trainer" then notes[#notes + 1] = WhereText(alt.recipe, alt.learnUnknown) end
                if alt.recipe.needs then notes[#notes + 1] = DIM_HEX .. format(L.PROF_NEEDS, table.concat(alt.recipe.needs, ", ")) .. "|r" end
                return Thresholds(alt.recipe) .. "   " .. table.concat(notes, "   ")
            end },
        { title = L.PROF_COL_REACH, width = 90, justify = "RIGHT", text = function(alt)
            if alt.full then return tostring(alt.to) end
            return ACCENT_HEX .. format(L.PROF_ALT_PARTIAL, alt.to) .. "|r"
        end },
        { title = L.PROF_COL_CRAFTS, width = 70, justify = "RIGHT", text = function(alt) return "x" .. alt.crafts end },
        { title = L.PROF_COL_COST, width = 150, justify = "RIGHT",
            text = function(alt) return ns.Money(alt.cost) end,
            sub = function(alt)
                if alt.learnUnknown then return BAD_HEX .. L.PROF_ALT_UNKNOWN .. "|r" end
                if alt.learn and alt.learn > 0 then return DIM_HEX .. format(L.PROF_ALT_LEARN, ns.Money(alt.learn)) .. "|r" end
                if alt.days then return BAD_HEX .. HoursText(alt.days * 24) .. "|r" end
                return ""
            end },
        { title = "", width = 100, button = L.PROF_USE, onClick = function(alt)
            if not profPlan then return end
            local key = profPlan.key
            -- the pick replaces any earlier pick on these points
            local kept = {}
            for _, pick in ipairs(ns.char.profPrefer[key] or {}) do
                if pick.b <= alt.from or pick.a >= alt.to then kept[#kept + 1] = pick end
            end
            kept[#kept + 1] = { r = alt.id, a = alt.from, b = alt.to }
            ns.char.profPrefer[key] = kept
            details:Hide()
            UI.Refresh()
        end },
    }
    local altTop = 122 + PLACES_H + 28
    details.alts = CreateList(details, altColumns, max(28 + 2 * 40, DETAILS_H - altTop - 60), LIST_INNER, 40)
    details.alts:SetPoint("TOPLEFT", 16, -altTop)
    details.alts.onEnter = function(row, alt)
        if not GameTooltip then return end
        if not AnchorTooltip(row, alt.recipe.product) then GameTooltip:AddLine(alt.name, 1, 1, 1) end
        GameTooltip:AddLine(" ")
        DimLine(format(L.PROF_ALT_TT, alt.from, alt.to))
        GameTooltip:Show()
    end

    function page.ShowDetails(step)
        if not profPlan or not step then return end
        local key = profPlan.key
        local Prof = ns.Prof
        details.step = step
        copyBox.value = ""
        copyBox:SetText("")
        copyBox:ClearFocus()
        details.status:SetText(DIM_HEX .. L.PROF_COPY_HINT .. "|r")
        local picks = ns.char.profPrefer[key]
        if (picks and #picks > 0) or AvoidSet(key) then details.reset:Show() else details.reset:Hide() end
        details.avoid:Hide()
        local lines, places = {}, {}
        details.linkRecipe:Hide()
        details.linkItem:Hide()
        if step.kind == "train" then
            details.title:SetText(format(L.PROF_TRAIN, step.name))
            lines[#lines + 1] = format(L.PROF_TRAIN_SUB, step.rank.skill, step.rank.level, step.at)
            if key == "Cooking" or key == "First Aid" then lines[#lines + 1] = DIM_HEX .. L.PROF_TRAIN_SECONDARY .. "|r" end
            local source = Prof.RankSource(key, step.rank.cap)
            if source then lines[#lines + 1] = ACCENT_HEX .. RouteUI.RankText(key, step.rank, source) .. "|r" end
            local bring = RouteUI.BringText(source)
            if bring then lines[#lines + 1] = bring end
            places = Prof.Trainers(key, step.rank.cap, true)
            details.placesTitle:SetText(format(L.PROF_DETAILS_TRAIN, step.rank.cap))
            details.altTitle:SetText("")
            details.alts:SetData({}, "")
            details.alts:Hide()
        elseif step.kind == "tool" then
            details.title:SetText(format(step.recipe and L.PROF_TOOL or L.PROF_TOOL_GET, step.name))
            lines[#lines + 1] = ToolText(step)
            if ToolAlert(step) then
                lines[#lines + 1] = BAD_HEX .. format(L.PROF_TOOL_ALERT_LONG, step.name, step.forStep or "?") .. "|r"
                details.avoid.item = step.item
                details.avoid:ClearAllPoints()
                if details.reset:IsShown() then
                    details.avoid:SetPoint("RIGHT", details.reset, "LEFT", -8, 0)
                else
                    details.avoid:SetPoint("BOTTOMRIGHT", -16, 11)
                end
                details.avoid:Show()
            end
            if step.recipe and not step.recipe.known then lines[#lines + 1] = WhereText(step.recipe) end
            if step.rod then lines[#lines + 1] = DIM_HEX .. L.PROF_TOOL_TT .. "|r" end
            details.placesTitle:SetText(L.PROF_DETAILS_PLACES)
            details.altTitle:SetText("")
            details.alts:SetData({}, "")
            details.alts:Hide()
        else
            local recipe = step.recipe
            details.title:SetText(format("%d > %d   %s", step.from, step.to, step.name))
            local entry = Prof.SourceOf(key, recipe)
            -- the recipe and where it comes from
            if recipe.known then
                lines[#lines + 1] = GOOD_HEX .. L.PROF_DETAILS_KNOWN .. "|r"
            elseif recipe.source == "trainer" then
                lines[#lines + 1] = WhereText(recipe, step.learnUnknown)
            else
                lines[#lines + 1] = WhereText(recipe, step.learnUnknown)
                local item = (entry and entry.i) or recipe.recipeItem
                local name = (entry and entry.r) or (item and Prof.ItemName(item)) or SourceText(recipe)
                local text = format(L.PROF_DETAILS_RECIPE, name)
                if entry and entry.f then text = text .. "  ·  " .. format(L.PROF_SRC_FAVOR, entry.f)
                elseif entry and entry.p then text = text .. "  ·  " .. entry.p end
                if entry and entry.lim then text = text .. "  ·  " .. L.PROF_SRC_LIMITED end
                lines[#lines + 1] = ACCENT_HEX .. text .. "|r"
                if item then
                    details.linkItem.url = WOWHEAD .. "item=" .. item
                    details.linkItem:Show()
                end
            end
            for _, line in ipairs(entry and entry.t or {}) do lines[#lines + 1] = line end
            if step.cooldown then
                lines[#lines + 1] = BAD_HEX .. format(L.PROF_CD_EVERY, HoursText(step.cooldown)) .. "  ·  "
                    .. format(L.PROF_CD_STEP, step.crafts, HoursText((step.days or 0) * 24)) .. "|r"
            end
            if recipe.needs then lines[#lines + 1] = format(L.PROF_NEEDS, table.concat(recipe.needs, ", ")) end
            if recipe.enchant then
                local rod = Prof.RodFor(recipe)
                if rod then lines[#lines + 1] = format(L.PROF_NEEDS, Prof.ItemName(rod)) end
            end
            if step.picked then lines[#lines + 1] = ACCENT_HEX .. L.PROF_PICKED .. "|r" end
            if #lines == 1 and recipe.source == "trainer" and not step.cooldown then
                lines[#lines + 1] = DIM_HEX .. L.PROF_DETAILS_NOTHING .. "|r"
            end
            local spell = recipe.recipeID or recipe.spellID
            if spell then
                details.linkRecipe.url = WOWHEAD .. "spell=" .. spell
                details.linkRecipe:Show()
            end
            -- where to go: the workstation it is made at, then who teaches or sells the recipe
            places = Prof.StationsFor(recipe)
            if not recipe.known then
                local who = recipe.source == "trainer"
                    and Prof.Trainers(key, min(300, (recipe.orange or 0) + 1)) or Prof.Vendors(key, recipe)
                for _, npc in ipairs(who) do places[#places + 1] = npc end
            end
            details.placesTitle:SetText(L.PROF_DETAILS_PLACES)
            details.altTitle:SetText(format(L.PROF_DETAILS_ALTS, step.from, step.to))
            local options = { vendor = ns.db.profVendor, drop = ns.db.profDrop,
                owned = ns.db.profCharacter and Prof.OwnedFor(key) or nil, profit = ns.db.profProfit,
                disenchant = ns.db.profDisenchant, cooldown = true, avoidTools = AvoidSet(key) }
            details.alts:Show()
            details.alts:SetData(Prof.Alternatives(key, step, options, 8), L.PROF_DETAILS_NO_ALTS)
        end
        if not details.linkItem:IsShown() then
            details.linkRecipe:ClearAllPoints()
            details.linkRecipe:SetPoint("RIGHT", detailsClose, "LEFT", -10, 0)
        else
            details.linkRecipe:ClearAllPoints()
            details.linkRecipe:SetPoint("RIGHT", details.linkItem, "LEFT", -6, 0)
        end
        details.info:SetText(table.concat(lines, "\n"))
        details.places:SetData(places, L.PROF_DETAILS_NO_PLACES)
        page.options:Hide()
        details:Show()
    end
end

--- Columns of the shopping list.
function RouteUI.ShopColumns()
    return {
        { title = L.PROF_COL_ITEM, width = 266, sortKey = "name",
            text = function(entry)
                local text = IconText(ns.ItemIcon(entry.id), entry.name)
                -- crafted materials sit indented under what they are made from
                if entry.under then text = "      " .. text end
                return text
            end,
            sub = function(entry)
                local indent = entry.under and "      " or ""
                if entry.kind == "craft" and entry.fromDisenchant then
                    -- a material the disenchanting steps give
                    local text = format(L.PROF_DE_ROW, entry.fromSteps)
                    if entry.used > 0 then text = text .. ", " .. format(L.PROF_CRAFT_ROW_USED, entry.used) end
                    return indent .. text
                end
                if entry.kind == "craft" and (entry.crafts or 0) > 0 then
                    -- the reminder: what to turn into this before the steps that use it
                    return indent .. ACCENT_HEX .. format(L.PROF_CRAFT_FROM, entry.quantity, CraftReagents(entry)) .. "|r"
                end
                if entry.kind == "craft" then
                    local text = format(L.PROF_CRAFT_ROW, entry.total)
                    if entry.used > 0 then text = text .. ", " .. format(L.PROF_CRAFT_ROW_USED, entry.used) end
                    if entry.fromSteps > 0 then text = text .. ", " .. format(L.PROF_CRAFT_ROW_STEPS, entry.fromSteps) end
                    return indent .. text
                end
                if entry.kind == "recipe" then
                    -- a recipe to buy and learn; it leaves the list once learned
                    local text = ACCENT_HEX .. format(L.PROF_RECIPE_ROW, entry.forStep, entry.forSkill) .. "|r"
                    if entry.toBuy == 0 then text = text .. "  ·  " .. GOOD_HEX .. L.PROF_RECIPE_OWNED .. "|r"
                    elseif entry.how == "vendor" and entry.recipe then text = text .. "  ·  " .. WhereText(entry.recipe) end
                    return indent .. text
                end
                local text = HowText(entry.how)
                if entry.parents then text = text .. "  ·  " .. format(L.PROF_FOR, ShopParents(entry)) end
                if entry.disenchant then text = text .. "  ·  " .. ACCENT_HEX .. L.PROF_FOR_DE .. "|r" end
                if entry.crossed then text = text .. "  ·  " .. GOOD_HEX .. L.PROF_ALREADY_CRAFTED .. "|r" end
                return indent .. text
            end },
        { title = L.PROF_COL_NEED, width = 76, justify = "RIGHT", sortKey = "quantity", descendingFirst = true,
            text = function(entry)
                if entry.kind == "craft" and entry.quantity == 0 then return GOOD_HEX .. "0|r" end
                return tostring(entry.quantity)
            end },
        { title = L.PROF_COL_HAVE, width = 70, justify = "RIGHT", sortKey = "have", descendingFirst = true,
            text = function(entry)
                if entry.have <= 0 then return DIM_HEX .. "0|r" end
                -- bought and still in the mailbox: shown apart, as a reminder to pick it up
                local bags, mail = entry.have, 0
                if entry.kind ~= "craft" and ns.db.profCharacter then bags, mail = HaveSplit(entry) end
                if mail > 0 then
                    return (bags > 0 and (GOOD_HEX .. bags .. "|r ") or "") .. ACCENT_HEX .. "+" .. mail .. "|r"
                end
                return GOOD_HEX .. entry.have .. "|r"
            end },
        { title = L.PROF_COL_BUY, width = 76, justify = "RIGHT", sortKey = "toBuy", descendingFirst = true,
            text = function(entry)
                if entry.kind == "craft" then return DIM_HEX .. "-|r" end
                return entry.toBuy > 0 and ("|cffffffff" .. entry.toBuy .. "|r") or (GOOD_HEX .. "0|r")
            end },
        { title = L.PROF_COL_UNIT, width = 102, justify = "RIGHT", sortKey = "unit",
            text = function(entry) return ns.Money(entry.unit) end },
        { title = L.PROF_COL_COST, width = 108, justify = "RIGHT", sortKey = "cost", descendingFirst = true,
            text = function(entry) return ns.Money(entry.cost) end },
        { title = "", width = 74, button = L.BUY,
            shown = function(entry)
                -- (a vendor's recipe is bought from that vendor, not on the Auction House)
                return entry.kind ~= "craft" and not entry.crossed
                    and not (entry.kind == "recipe" and (entry.toBuy == 0 or entry.how == "vendor"))
            end,
            onClick = function(entry)
            ns.Buy.OpenItems(entry.name, { ShopBuyItem(entry, ShopOwnedFn()) })
        end },
    }
end

local function BuildProfPage()
    local page = CreatePage("prof", false)

    local sideTitle = Text(page, "Header")
    sideTitle:SetPoint("TOPLEFT", PAD + 2, -4)
    sideTitle:SetText(L.PROF_PICK)
    page.profButtons = {}
    for index, prof in ipairs(ns.Prof.LIST) do page.profButtons[index] = CreateProfButton(page, prof, index) end

    -- options: a dropdown opened from a button next to the page title
    local options = CreateFrame("Frame", nil, page)
    options:SetSize(340, 208)
    options:SetFrameStrata("DIALOG")
    local optionsBg = Rounded(options, "BACKGROUND", { 0.075, 0.082, 0.100, 0.99 })
    optionsBg:SetAllPoints()
    AddBorder(options, { 1, 1, 1, 0.12 })
    AddShadow(options)
    options:Hide()
    -- a click anywhere else in the window closes it
    local catcher = CreateFrame("Button", nil, page)
    catcher:SetAllPoints(frame)
    catcher:SetFrameStrata("DIALOG")
    catcher:SetFrameLevel(max(1, options:GetFrameLevel() - 1))
    catcher:SetScript("OnClick", function() options:Hide() end)
    catcher:Hide()
    options:SetScript("OnShow", function() catcher:Show() end)
    options:SetScript("OnHide", function() catcher:Hide() end)
    local optionsButton = CreateButton(frame, L.SET_OPTIONS, 100, function()
        if options:IsShown() then options:Hide() else options:Show() end
    end)
    optionsButton.label:ClearAllPoints()
    optionsButton.label:SetPoint("LEFT", 12, 0)
    optionsButton.arrow = Shape(optionsButton, "chevron", "ARTWORK", COLOR.dim)
    optionsButton.arrow:SetSize(10, 10)
    optionsButton.arrow:SetTexCoord(0, 1, 1, 0) -- pointing down
    optionsButton.arrow:SetPoint("RIGHT", -10, 0)
    optionsButton:SetWidth((optionsButton.label:GetStringWidth() or 60) + 44)
    optionsButton:SetPoint("LEFT", frame.pageTitle, "RIGHT", 16, 0)
    optionsButton:Hide()
    options:SetPoint("TOPLEFT", optionsButton, "BOTTOMLEFT", 0, -4)
    page:HookScript("OnShow", function() optionsButton:Show() end)
    page:HookScript("OnHide", function()
        optionsButton:Hide()
        options:Hide()
    end)
    page.options, page.optionsButton = options, optionsButton
    page.vendor = CreateCheck(options, L.PROF_OPT_VENDOR,
        function() return ns.db.profVendor end,
        function(value) ns.db.profVendor = value; UI.Refresh() end)
    page.vendor:SetPoint("TOPLEFT", options, "TOPLEFT", 14, -14)
    page.drop = CreateCheck(options, L.PROF_OPT_DROP,
        function() return ns.db.profDrop end,
        function(value) ns.db.profDrop = value; UI.Refresh() end)
    page.drop:SetPoint("TOPLEFT", options, "TOPLEFT", 14, -38)
    -- Enchanting: buy cheap green and blue gear and disenchant it for skill and materials
    page.disenchant = CreateCheck(options, L.PROF_OPT_DE,
        function() return ns.db.profDisenchant end,
        function(value) ns.db.profDisenchant = value; UI.Refresh() end)
    page.disenchant:SetPoint("TOPLEFT", options, "TOPLEFT", 14, -62)
    -- recipes that can only be crafted once every day or few days (Mooncloth, transmutes)
    page.cooldown = CreateCheck(options, L.PROF_OPT_COOLDOWN,
        function() return ns.db.profCooldown end,
        function(value) ns.db.profCooldown = value; UI.Refresh() end)
    page.cooldown:SetPoint("TOPLEFT", options, "TOPLEFT", 14, -86)
    page.cooldown:HookScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(L.PROF_OPT_COOLDOWN, 1, 1, 1)
        GameTooltip:AddLine(L.PROF_OPT_COOLDOWN_TT, COLOR.dim[1], COLOR.dim[2], COLOR.dim[3], true)
        GameTooltip:Show()
    end)
    page.cooldown:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

    local function SwitchTooltip(switch, title, body)
        switch:SetScript("OnEnter", function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(title, 1, 1, 1)
            GameTooltip:AddLine(body, COLOR.dim[1], COLOR.dim[2], COLOR.dim[3], true)
            GameTooltip:Show()
        end)
        switch:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end
    -- what the plan minimises: materials, or materials minus what the crafts sell for
    page.profit = CreateSwitch(options,
        function() return ns.db.profProfit and L.PROF_MODE_PROFIT or L.PROF_MODE_COST end,
        function() return ns.db.profProfit end,
        function(value) ns.db.profProfit = value; UI.Refresh() end)
    page.profit:SetPoint("TOPLEFT", options, "TOPLEFT", 14, -114)
    SwitchTooltip(page.profit, L.PROF_MODE_TITLE, L.PROF_MODE_TT)
    -- cost - sale mode: the most gold the plan may ask for (empty = no limit)
    local budgetLabel = Text(options, "Small")
    budgetLabel:SetPoint("TOPLEFT", options, "TOPLEFT", 18, -148)
    budgetLabel:SetText(L.PROF_BUDGET)
    local budget = CreateFrame("EditBox", nil, options)
    budget:SetSize(70, 22)
    budget:SetPoint("LEFT", budgetLabel, "RIGHT", 8, 0)
    budget:SetAutoFocus(false)
    budget:SetNumeric(true)
    budget:SetMaxLetters(7)
    budget:SetFontObject("ChatFontNormal")
    budget:SetJustifyH("CENTER")
    local budgetBg = Rounded(budget, "BACKGROUND", COLOR.panel, 0, true)
    budgetBg:SetAllPoints()
    AddBorder(budget, { 1, 1, 1, 0.14 }, true)
    local budgetUnit = Text(options, "Small")
    budgetUnit:SetPoint("LEFT", budget, "RIGHT", 6, 0)
    budgetUnit:SetText(L.PROF_BUDGET_UNIT)
    local function BudgetText() return ns.db.profBudget and tostring(ns.db.profBudget) or "" end
    local function CommitBudget(self)
        local value = tonumber(self:GetText())
        ns.db.profBudget = value and value > 0 and value or nil
        self:SetText(BudgetText())
        self:ClearFocus()
        UI.Refresh()
    end
    budget:SetScript("OnEnterPressed", CommitBudget)
    budget:SetScript("OnEditFocusLost", function(self)
        if (tonumber(self:GetText()) or 0) ~= (ns.db.profBudget or 0) then CommitBudget(self) end
    end)
    budget:SetScript("OnEscapePressed", function(self)
        self:SetText(BudgetText())
        self:ClearFocus()
    end)
    budget:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:AddLine(L.PROF_BUDGET, 1, 1, 1)
        GameTooltip:AddLine(L.PROF_BUDGET_TT, COLOR.dim[1], COLOR.dim[2], COLOR.dim[3], true)
        GameTooltip:Show()
    end)
    budget:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    function budget:Sync()
        if not self:HasFocus() then self:SetText(BudgetText()) end
        local alpha = ns.db.profProfit and 1 or 0.4
        self:SetAlpha(alpha)
        budgetLabel:SetAlpha(alpha)
        budgetUnit:SetAlpha(alpha)
    end
    page.budget = budget
    -- keep the recipes of the plan shown now, whatever prices and bags do next
    page.lock = CreateSwitch(options,
        function() return ns.db.profLock and L.PROF_LOCK_ON or L.PROF_LOCK_OFF end,
        function() return ns.db.profLock end,
        function(value)
            ns.db.profLock = value
            wipe(ns.char.profLocks)
            if value and profPlan and page.lockSig then
                ns.char.profLocks[profPlan.key] = { sig = page.lockSig, steps = ns.Prof.LockOf(profPlan) }
            end
            UI.Refresh()
        end)
    page.lock:SetPoint("TOPLEFT", options, "TOPLEFT", 14, -174)
    SwitchTooltip(page.lock, L.PROF_LOCK_TITLE, L.PROF_LOCK_TT)

    -- top row: character switch, start, target and view
    page.character = CreateSwitch(page, L.PROF_CHARACTER,
        function() return ns.db.profCharacter end,
        function(value) ns.db.profCharacter = value; UI.Refresh() end)
    page.character:SetPoint("TOPLEFT", PROF_X, 0)
    page.character:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_BOTTOMRIGHT")
        GameTooltip:AddLine(L.PROF_CHARACTER, 1, 1, 1)
        GameTooltip:AddLine(L.PROF_CHARACTER_TT, COLOR.dim[1], COLOR.dim[2], COLOR.dim[3], true)
        GameTooltip:Show()
    end)
    page.character:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

    local fromLabel = Text(page, "Small")
    fromLabel:SetPoint("LEFT", page.character, "RIGHT", 20, 0)
    fromLabel:SetText(L.PROF_FROM)
    local box = CreateFrame("EditBox", nil, page)
    box:SetSize(52, 24)
    box:SetPoint("LEFT", fromLabel, "RIGHT", 8, 0)
    box:SetAutoFocus(false)
    box:SetNumeric(true)
    box:SetMaxLetters(3)
    box:SetFontObject("ChatFontNormal")
    box:SetJustifyH("CENTER")
    local boxBg = Rounded(box, "BACKGROUND", COLOR.panel, 0, true)
    boxBg:SetAllPoints()
    AddBorder(box, { 1, 1, 1, 0.14 }, true)
    local function CommitFrom(self)
        local value = tonumber(self:GetText())
        profFrom[ns.db.profKey] = value and max(1, min(299, value)) or nil
        self:ClearFocus()
        UI.Refresh()
    end
    box:SetScript("OnEnterPressed", CommitFrom)
    box:SetScript("OnEditFocusLost", function(self)
        if tonumber(self:GetText()) ~= page.fromValue then CommitFrom(self) end
    end)
    box:SetScript("OnEscapePressed", function(self)
        self:SetText(tostring(page.fromValue or 1))
        self:ClearFocus()
    end)
    page.fromBox = box
    local toLabel = Text(page, "Small")
    toLabel:SetPoint("LEFT", box, "RIGHT", 20, 0)
    toLabel:SetText(L.PROF_TO)
    page.targetChips = {}
    local previous = toLabel
    for _, target in ipairs(ns.Prof.TARGETS) do
        local chip = CreateChip(page, tostring(target), function()
            profTo[ns.db.profKey] = target
            UI.Refresh()
        end)
        chip:SetWidth(50)
        chip.target = target
        chip:SetPoint("LEFT", previous, "RIGHT", previous == toLabel and 8 or 4, 0)
        page.targetChips[#page.targetChips + 1] = chip
        previous = chip
    end

    page.viewChips = {}
    local viewPrevious
    local viewLabels = { steps = L.PROF_VIEW_STEPS, shop = L.PROF_VIEW_SHOP, route = L.PROF_VIEW_ROUTE,
        learn = L.PROF_VIEW_LEARN }
    for _, view in ipairs({ "route", "learn", "shop", "steps" }) do
        local chip = CreateChip(page, viewLabels[view], function()
            profView = view
            UI.Refresh()
        end)
        chip.view = view
        if viewPrevious then
            chip:SetPoint("RIGHT", viewPrevious, "LEFT", -4, 0)
        else
            chip:SetPoint("TOPRIGHT", -PAD, 0)
        end
        page.viewChips[#page.viewChips + 1] = chip
        viewPrevious = chip
    end

    -- summary banner
    local banner = CreateFrame("Frame", nil, page)
    banner:SetPoint("TOPLEFT", PROF_X, -32)
    banner:SetSize(PROF_WIDTH, 28)
    local bannerBg = Rounded(banner, "BACKGROUND", { COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], 0.06 })
    bannerBg:SetAllPoints()
    page.summary = Text(banner, "Body")
    page.summary:SetPoint("LEFT", 12, 0)
    page.summary:SetWidth(PROF_WIDTH - 24)

    RouteUI.BuildSteps(page)
    RouteUI.BuildDetails(page)

    -- shopping list
    local shopColumns = RouteUI.ShopColumns()
    -- toolbar shared by both views: the skill the plan aims for (slider, typed number, -/+)
    local aim = CreateFrame("Frame", nil, page)
    aim:SetPoint("TOPLEFT", PROF_X, -PROF_LIST_Y)
    aim:SetSize(PROF_WIDTH, AIM_H - 6)
    local aimBg = Rounded(aim, "BACKGROUND", COLOR.panel, 0, true)
    aimBg:SetAllPoints()
    AddBorder(aim, COLOR.border, true)
    page.aim = aim

    local function SetAim(value)
        local key = ns.db.profKey
        local low, high = page.aimLow or 2, page.aimHigh or 300
        value = floor(tonumber(value) or high)
        profTo[key] = max(low, min(high, value))
        UI.Refresh()
    end

    local aimLabel = Text(aim, "Small")
    aimLabel:SetPoint("LEFT", 12, 0)
    aimLabel:SetText(L.PROF_AIM)

    local minus = CreateButton(aim, "-", 24, function()
        SetAim((page.aimValue or 300) - (IsShiftKeyDown and IsShiftKeyDown() and 10 or 1))
    end)
    minus:SetHeight(22)
    minus:SetPoint("LEFT", aimLabel, "RIGHT", 10, 0)

    local aimBox = CreateFrame("EditBox", nil, aim)
    aimBox:SetSize(48, 22)
    aimBox:SetPoint("LEFT", minus, "RIGHT", 4, 0)
    aimBox:SetAutoFocus(false)
    aimBox:SetNumeric(true)
    aimBox:SetMaxLetters(3)
    aimBox:SetFontObject("ChatFontNormal")
    aimBox:SetJustifyH("CENTER")
    local aimBoxBg = Rounded(aimBox, "BACKGROUND", COLOR.raised, 0, true)
    aimBoxBg:SetAllPoints()
    AddBorder(aimBox, { 1, 1, 1, 0.14 }, true)
    aimBox:SetScript("OnEnterPressed", function(self)
        self:ClearFocus()
        SetAim(self:GetText())
    end)
    aimBox:SetScript("OnEditFocusLost", function(self)
        if tonumber(self:GetText()) ~= page.aimValue then SetAim(self:GetText()) end
    end)
    aimBox:SetScript("OnEscapePressed", function(self)
        self:SetText(tostring(page.aimValue or ""))
        self:ClearFocus()
    end)
    page.aimBox = aimBox

    local plus = CreateButton(aim, "+", 24, function()
        SetAim((page.aimValue or 300) + (IsShiftKeyDown and IsShiftKeyDown() and 10 or 1))
    end)
    plus:SetHeight(22)
    plus:SetPoint("LEFT", aimBox, "RIGHT", 4, 0)
    for _, button in ipairs({ minus, plus }) do
        button:HookScript("OnEnter", function(self)
            if not GameTooltip then return end
            GameTooltip:SetOwner(self, "ANCHOR_TOP")
            GameTooltip:AddLine(L.PROF_AIM, 1, 1, 1)
            GameTooltip:AddLine(L.PROF_AIM_TT, COLOR.dim[1], COLOR.dim[2], COLOR.dim[3], true)
            GameTooltip:Show()
        end)
        button:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    end

    -- the slider: dragging shows the number, letting go plans to it
    page.aimLowText = Text(aim, "Small")
    page.aimLowText:SetPoint("LEFT", plus, "RIGHT", 14, 0)
    local bar = CreateFrame("Slider", nil, aim)
    bar:SetOrientation("HORIZONTAL")
    bar:SetSize(300, 14)
    bar:SetPoint("LEFT", plus, "RIGHT", 44, 0)
    local barTrack = Fill(bar, "BACKGROUND", { 1, 1, 1, 0.08 })
    barTrack:SetPoint("LEFT")
    barTrack:SetPoint("RIGHT")
    barTrack:SetHeight(4)
    local barThumb = bar:CreateTexture(nil, "ARTWORK")
    barThumb:SetTexture(WHITE)
    barThumb:SetVertexColor(COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], 1)
    barThumb:SetSize(10, 14)
    bar:SetThumbTexture(barThumb)
    bar:SetMinMaxValues(2, 300)
    bar:SetValueStep(1)
    if bar.SetObeyStepOnDrag then bar:SetObeyStepOnDrag(true) end
    bar:EnableMouseWheel(true)
    bar:SetScript("OnValueChanged", function(self, value)
        if page.aimSyncing then return end
        value = floor((value or 0) + 0.5)
        if not aimBox:HasFocus() then aimBox:SetText(tostring(value)) end
        if not self.dragging then SetAim(value) end
    end)
    bar:SetScript("OnMouseDown", function(self) self.dragging = true end)
    bar:SetScript("OnMouseUp", function(self)
        self.dragging = nil
        SetAim(floor((self:GetValue() or 0) + 0.5))
    end)
    bar:SetScript("OnMouseWheel", function(_, delta) SetAim((page.aimValue or 300) + delta) end)
    page.aimBar = bar
    page.aimHighText = Text(aim, "Small")
    page.aimHighText:SetPoint("LEFT", bar, "RIGHT", 8, 0)

    -- shopping view: every missing material in one buy window (each purchase still takes two clicks)
    page.buyAll = CreateButton(aim, L.PROF_BUY_ALL, 110, function()
        local rows = ShopBuyable()
        if #rows == 0 or not profPlan then return end
        local ownedFn = ShopOwnedFn()
        local items = {}
        for _, entry in ipairs(rows) do items[#items + 1] = ShopBuyItem(entry, ownedFn) end
        ns.Buy.OpenItems(format(L.PROF_BUY_ALL_TITLE, L[ns.Prof.BY_KEY[profPlan.key].label], page.aimValue or 300), items)
    end)
    page.buyAll:SetHeight(22)
    page.buyAll:SetPoint("RIGHT", -6, 0)
    page.buyAll:HookScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_TOP")
        GameTooltip:AddLine(L.PROF_BUY_ALL, 1, 1, 1)
        GameTooltip:AddLine(L.PROF_BUY_ALL_TT, COLOR.dim[1], COLOR.dim[2], COLOR.dim[3], true)
        GameTooltip:Show()
    end)
    page.buyAll:HookScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)

    page.aimInfo = Text(aim, "Small", "RIGHT")
    page.aimInfo:SetPoint("RIGHT", -12, 0)
    page.aimInfo:SetPoint("LEFT", page.aimHighText, "RIGHT", 12, 0)
    page.aimInfo:SetWordWrap(false)

    page.shop = CreateList(page, shopColumns, PROF_LIST_HEIGHT - AIM_H, PROF_WIDTH, 42)
    page.shop:SetPoint("TOPLEFT", PROF_X, -(PROF_LIST_Y + AIM_H))
    page.shop.sortKey, page.shop.sortAscending = "cost", false
    page.shop.onEnter = ShopTooltip

    RouteUI.Build(page)
    RouteUI.BuildLearn(page)

    page.note = Text(page, "Small")
    page.note:SetPoint("TOPLEFT", PROF_X + 2, -(PROF_LIST_Y + PROF_LIST_HEIGHT + 7))
    page.note:SetWidth(PROF_WIDTH)
    -- second line, under it: where the "Have" numbers come from
    page.note2 = Text(page, "Small")
    page.note2:SetPoint("TOPLEFT", page.note, "BOTTOMLEFT", 0, -4)
    page.note2:SetWidth(PROF_WIDTH)
    page.note2:SetText(L.PROF_NOTE)
end

--- Start and target the page uses for a profession: from, to, capped, levelCap, nextRank.
-- With the character switch on, the target stops at what its level lets it train.
local function ProfRange(key, character)
    local Prof = ns.Prof
    local rank = Prof.GetSkill(Prof.BY_KEY[key])
    local from
    if character then
        from = rank or 1 -- the character's real skill
    else
        from = profFrom[key] or rank or 1
    end
    from = max(1, min(299, from))
    local level = UnitLevel and UnitLevel("player") or 60
    local levelCap, nextRank = Prof.LevelCap(level)
    local to = profTo[key]
    if not to or to <= from then
        to = 300
        for _, target in ipairs(Prof.TARGETS) do
            if target > from then
                to = target
                break
            end
        end
    end
    local capped = false
    if character and to > levelCap then
        to, capped = levelCap, true
    end
    return from, to, capped, levelCap, nextRank
end

--- The plan the page shows for a profession, kept or locked the way the page keeps it.
-- owned: what the character can count (Prof.OwnedFor), nil without the character switch.
-- Returns plan, picks, sig.
local function ProfPlanFor(key, from, to, character, owned)
    local Prof = ns.Prof
    local _, maxRank = Prof.GetSkill(Prof.BY_KEY[key])
    local options = { vendor = ns.db.profVendor, drop = ns.db.profDrop,
        avoidTools = AvoidSet(key),
        owned = owned, maxRank = character and maxRank or nil,
        profit = ns.db.profProfit, disenchant = ns.db.profDisenchant, cooldown = ns.db.profCooldown,
        budget = ns.db.profProfit and ns.db.profBudget and ns.db.profBudget * 10000 or nil }
    -- recipes the player picked for some points (details panel, "Use")
    local picks = ns.char.profPrefer[key]
    if picks and #picks == 0 then picks, ns.char.profPrefer[key] = nil, nil end
    options.prefer = picks
    local pickSig = {}
    for _, pick in ipairs(picks or {}) do pickSig[#pickSig + 1] = pick.r .. "@" .. pick.a .. "-" .. pick.b end
    -- a lock holds while the settings it was made with stay the same; the start only
    -- counts without the character switch (with it, the start is the skill reached so far)
    local sig = table.concat({ to, ns.db.profProfit and 1 or 0, ns.db.profVendor and 1 or 0,
        ns.db.profDrop and 1 or 0, character and "char" or from, ns.db.profDisenchant and 1 or 0,
        ns.db.profProfit and ns.db.profBudget or 0, ns.db.profCooldown and 1 or 0,
        table.concat(pickSig, ","), AvoidSig(key) }, ":")
    local plan
    local locked = false
    if ns.db.profLock then
        local saved = ns.char.profLocks[key]
        if saved and saved.sig == sig then
            options.lock = saved.steps
            plan = Prof.Plan(key, from, to, options)
            options.lock = nil
            locked = plan and true or false
        end
    end
    if not plan then
        -- without the lock, the plan shown last time is still kept unless a clearly cheaper one appears
        local last = ns.char.profLast[key]
        if last and last.sig == sig then options.previous = last.steps end
        plan = Prof.Plan(key, from, to, options)
        options.previous = nil
        if ns.db.profLock then ns.char.profLocks[key] = { sig = sig, steps = Prof.LockOf(plan) } end
        locked = ns.db.profLock and true or false
    end
    ns.char.profLast[key] = { sig = sig, steps = Prof.LockOf(plan) }
    plan.locked = locked
    local running = 0
    for _, step in ipairs(plan.steps) do
        if step.kind == "craft" or step.kind == "tool" then
            running = running + step.cost
            step.running = running
        end
    end
    return plan, picks, sig
end

--- Every profession the character is levelling, planned the way its own page plans it,
-- plus a signature that changes when a skill, a target or an option does.
function RouteUI.Entries()
    local Prof = ns.Prof
    local entries, sig = {}, { ns.db.profVendor and 1 or 0, ns.db.profDrop and 1 or 0, ns.db.profProfit and 1 or 0,
        ns.db.profCooldown and 1 or 0, ns.db.profDisenchant and 1 or 0 }
    local lists = Prof.ActiveLists()
    for _, prof in ipairs(Prof.LIST) do
        local rank = Prof.GetSkill(prof)
        if rank then
            local from, to, _, levelCap = ProfRange(prof.key, true)
            sig[#sig + 1] = prof.key .. from .. ">" .. to .. AvoidSig(prof.key)
            if from < 300 and from < levelCap and to > from then
                entries[#entries + 1] = { key = prof.key, from = from, to = to, lists = lists }
            end
        end
    end
    return entries, table.concat(sig, ":")
end

--- The route view: builds the route when it is missing or out of date, then fills the list.
function RouteUI.Refresh(page)
    if not ns.db.profCharacter then
        page.route:SetData({}, L.PROF_ROUTE_NEED_CHAR)
        page.routeInfo:SetText("")
        page.summary:SetText(ACCENT_HEX .. L.PROF_ROUTE_NEED_CHAR .. "|r")
        return
    end
    local entries, sig = RouteUI.Entries()
    local route = ns.ProfRoute.Get()
    if not route or route.sig ~= sig then
        local planned = {}
        for _, entry in ipairs(entries) do
            local owned = ns.Prof.OwnedFor(entry.key, entry.lists)
            local plan = ProfPlanFor(entry.key, entry.from, entry.to, true, owned)
            if plan and #plan.steps > 0 then
                planned[#planned + 1] = { key = entry.key, from = entry.from, to = plan.blockedAt or entry.to, plan = plan }
            end
        end
        if #planned == 0 then
            ns.ProfRoute.Invalidate()
            page.route:SetData({}, L.PROF_ROUTE_NONE)
            page.routeInfo:SetText("")
            page.summary:SetText(DIM_HEX .. L.PROF_ROUTE_NONE .. "|r")
            return
        end
        local ok, built = pcall(ns.ProfRoute.Compute, planned)
        if not ok then
            ns.ProfRoute.Invalidate()
            page.route:SetData({}, BAD_HEX .. tostring(built) .. "|r")
            page.routeInfo:SetText("")
            return
        end
        route = built
        route.sig = sig
    end
    local rows = {}
    for _, trip in ipairs(route.trips) do
        if #trip.craft > 0 then rows[#rows + 1] = { kind = "craft", craft = trip.craft } end
        rows[#rows + 1] = { kind = "trip", trip = trip }
        for _, stop in ipairs(trip.stops) do rows[#rows + 1] = { kind = "stop", stop = stop, trip = trip } end
        for _, errand in ipairs(trip.missing) do rows[#rows + 1] = { kind = "missing", errand = errand } end
    end
    local finish = {}
    for _, step in ipairs(route.finish) do
        if (step.from or 0) < step.to then finish[#finish + 1] = step end
    end
    if #finish > 0 then rows[#rows + 1] = { kind = "craft", craft = finish, last = true } end
    page.route:SetData(rows, L.PROF_ROUTE_NOTHING)

    local names = {}
    for _, entry in ipairs(route.professions) do
        names[#names + 1] = format("%s %d > %d", RouteUI.ProfLabel(entry.key), entry.from, entry.to)
    end
    page.summary:SetText(format(L.PROF_ROUTE_SUMMARY, #route.professions, table.concat(names, ",  ")))
    page.routeInfo:SetText(format(L.PROF_ROUTE_INFO, #route.trips, route.stops, ns.Route.FormatTime(route.seconds),
        ns.Money(route.cost), route.flightCount or 0))
end

local function RefreshProf()
    local page = pages.prof
    local Prof = ns.Prof
    if not Prof.BY_KEY[ns.db.profKey] then ns.db.profKey = Prof.LIST[1].key end
    local key = ns.db.profKey

    for _, button in ipairs(page.profButtons) do
        local rank, maxRank = Prof.GetSkill(button.prof)
        if rank then
            button.skill:SetText(format("%d / %d", rank, maxRank or 0))
        else
            button.skill:SetText(DIM_HEX .. L.PROF_NOT_LEARNED .. "|r")
        end
        local selected = button.prof.key == key
        if selected then
            button.bar:Hide()
            button.name:SetTextColor(COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
            SetBorderColor(button.border, { COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], 0.5 })
        else
            button.bar:Hide()
            button.name:SetTextColor(1, 1, 1)
            SetBorderColor(button.border, COLOR.border)
        end
    end
    page.vendor:Sync()
    page.drop:Sync()
    page.disenchant:Sync()
    page.cooldown:Sync()
    page.disenchant:SetAlpha(key == "Enchanting" and 1 or 0.4)
    page.profit:Sync()
    page.budget:Sync()
    page.lock:Sync()

    local character = ns.db.profCharacter
    page.character:Sync()
    local from, to, capped, levelCap, nextRank = ProfRange(key, character)
    page.fromValue = from
    if not page.fromBox:HasFocus() then page.fromBox:SetText(tostring(from)) end
    page.fromBox:EnableMouse(not character)
    page.fromBox:SetAlpha(character and 0.5 or 1)
    if character and page.fromBox:HasFocus() then page.fromBox:ClearFocus() end

    for _, chip in ipairs(page.targetChips) do
        chip:SetActive(chip.target == to)
        local usable = chip.target > from and (not character or chip.target <= levelCap)
        chip:SetAlpha(usable and 1 or 0.4)
    end
    for _, chip in ipairs(page.viewChips) do chip:SetActive(chip.view == profView) end

    -- the shopping toolbar shows the same target, any skill between the start and the cap
    local aimHigh = character and min(300, levelCap) or 300
    page.aimLow, page.aimHigh, page.aimValue = min(from + 1, aimHigh), aimHigh, to
    page.aimSyncing = true
    page.aimBar:SetMinMaxValues(page.aimLow, max(page.aimLow, aimHigh))
    page.aimBar:SetValue(to)
    page.aimSyncing = nil
    if not page.aimBox:HasFocus() then page.aimBox:SetText(tostring(to)) end
    page.aimLowText:SetText(tostring(page.aimLow))
    page.aimHighText:SetText(tostring(aimHigh))
    page.aimInfo:SetText("")

    if from >= 300 or (character and from >= levelCap) then
        profPlan = nil
        local text = L.PROF_DONE
        if from < 300 and nextRank then text = format(L.PROF_NEED_LEVEL, nextRank.level, L[nextRank.label]) end
        page.summary:SetText((from >= 300 and GOOD_HEX or ACCENT_HEX) .. text .. "|r")
        page.steps:SetData({}, text)
        page.shop:SetData({}, text)
    else
        -- with the character switch: bags and mail, minus what the professions above this one keep
        local owned
        if character then owned, profSetAside = Prof.OwnedFor(key) else profSetAside = nil end
        local picks, sig
        profPlan, picks, sig = ProfPlanFor(key, from, to, character, owned)
        page.lockSig = sig
        local text
        if #profPlan.steps == 0 then
            text = DIM_HEX .. (ns.HasPrices() and format(L.PROF_BLOCKED, from) or L.NO_PRICES) .. "|r"
        else
            local reached = profPlan.blockedAt or to
            if character then
                local owned = 0
                for _, entry in ipairs(profPlan.shopping) do
                    if entry.kind == "craft" then
                        owned = owned + (entry.unit or 0) * entry.used -- already crafted
                    elseif not entry.crossed then
                        -- plus anything else in the mailbox (as last seen), besides what was bought
                        local _, _, _, inMail = ns.Inventory.Count(entry.id)
                        local otherMail = max(0, inMail - ns.Inventory.Pending(entry.id))
                        owned = owned + (entry.unit or 0) * min(entry.have + otherMail, entry.quantity)
                    end
                end
                text = format(L.PROF_SUMMARY_CHAR, from, reached, profPlan.crafts, ns.Money(profPlan.spend))
                if owned > 0 then
                    text = text .. "   " .. GOOD_HEX .. format(L.PROF_SUMMARY_OWNED, ns.Money(owned)) .. "|r"
                end
                if capped and nextRank then
                    text = text .. "   " .. ACCENT_HEX .. format(L.PROF_NEED_LEVEL, nextRank.level, L[nextRank.label]) .. "|r"
                end
                -- nothing left to buy: say so up front, and remember the list for the notice
                local nothingToBuy, anyRow = true, false
                for _, entry in ipairs(profPlan.shopping) do
                    if entry.kind ~= "craft" and not entry.crossed then
                        anyRow = true
                        if (entry.toBuy or 0) > 0 then nothingToBuy = false break end
                    end
                end
                Prof.NoteNeeds(key, to, profPlan.shopping, nothingToBuy)
                if nothingToBuy and anyRow then
                    text = GOOD_HEX .. L.PROF_ALL_BOUGHT_TAG .. "|r  " .. text
                end
            else
                text = format(L.PROF_SUMMARY, from, reached, profPlan.crafts, ns.Money(profPlan.total))
            end
            if profPlan.profit then
                -- what is left to pay once the crafts are sold, or what they earn
                local net = (character and profPlan.spend or profPlan.total) - profPlan.sale
                text = text .. "   " .. GOOD_HEX .. format(L.PROF_SUMMARY_SALE, ns.Money(profPlan.sale)) .. "|r  "
                    .. (net >= 0 and format(L.PROF_SUMMARY_NET, ns.Money(net))
                        or (GOOD_HEX .. format(L.PROF_SUMMARY_GAIN, ns.Money(-net)) .. "|r"))
                if profPlan.overBudget then
                    text = text .. "   " .. BAD_HEX .. format(L.PROF_BUDGET_OVER, ns.Money(profPlan.budget)) .. "|r"
                elseif profPlan.budgeted then
                    text = text .. "   " .. ACCENT_HEX .. format(L.PROF_BUDGET_FIT, ns.Money(profPlan.budget)) .. "|r"
                end
            end
            -- Enchanting with disenchanting on but no gear to price: a new full scan is needed
            if key == "Enchanting" and ns.db.profDisenchant and #Prof.DisenchantRecipes() == 0 then
                text = text .. "   " .. DIM_HEX .. L.PROF_DE_NOSCAN .. "|r"
            end
            if profPlan.cooldownSteps then
                text = text .. "   " .. BAD_HEX .. format(L.PROF_SUMMARY_COOLDOWN, profPlan.cooldownSteps) .. "|r"
            end
            if picks then text = ACCENT_HEX .. L.PROF_PICKS_TAG .. "|r  " .. text end
            local alerts = 0
            for _, step in ipairs(profPlan.steps) do if ToolAlert(step) then alerts = alerts + 1 end end
            if alerts > 0 then text = text .. "   " .. BAD_HEX .. format(L.PROF_TOOL_ALERT_SUMMARY, alerts) .. "|r" end
            local avoiding = AvoidNames(key)
            if avoiding then text = ACCENT_HEX .. format(L.PROF_AVOID_TAG, avoiding) .. "|r  " .. text end
            if profPlan.locked then
                text = ACCENT_HEX .. L.PROF_LOCKED_TAG .. "|r  " .. text
            elseif profPlan.kept then
                text = DIM_HEX .. L.PROF_KEPT_TAG .. "|r  " .. text
            end
            if profPlan.blockedAt then
                text = text .. "   " .. BAD_HEX .. format(L.PROF_BLOCKED, profPlan.blockedAt) .. "|r"
            elseif profPlan.unknownRecipes then
                text = text .. "   " .. ACCENT_HEX .. format(L.PROF_UNKNOWN, profPlan.unknownRecipes) .. "|r"
            end
        end
        page.summary:SetText(text)
        local empty = ns.HasPrices() and format(L.PROF_BLOCKED, from) or L.NO_PRICES
        page.steps:SetData(profPlan.steps, empty)
        page.shop:SetData(profPlan.shopping, empty)
        if #profPlan.steps > 0 then
            page.aimInfo:SetText(format(L.PROF_AIM_INFO, profPlan.blockedAt or to, profPlan.crafts, ns.Money(profPlan.spend)))
        end
    end
    -- the second line under the list says where "Have" comes from, and what waits in the mail
    if character then
        local waiting = ns.Inventory.PendingList()
        if #waiting > 0 then
            page.note2:SetText(L.PROF_INVENTORY_NOTE .. "   " .. ACCENT_HEX .. ns.Inventory.PendingText(waiting) .. "|r")
        else
            page.note2:SetText(L.PROF_INVENTORY_NOTE)
        end
    else
        page.note2:SetText(L.PROF_NOTE)
    end
    -- what the game has said about this profession
    local game = ns.ProfGame.Get(ns.db.profKey)
    local recipes = ns.Prof.Recipes(ns.db.profKey)
    local gameLine
    if game and game.t then
        gameLine = format(L.PROF_GAME_SEEN, UI.AgeText(time() - game.t), recipes.removed or 0, recipes.added or 0)
    else
        gameLine = format(L.PROF_GAME_NEVER, L[ns.Prof.BY_KEY[ns.db.profKey].label])
    end
    page.note:SetText(ACCENT_HEX .. gameLine .. "|r")

    local routing = profView == "route"
    page.steps:SetShown(profView == "steps")
    page.shop:SetShown(profView == "shop")
    page.route:SetShown(routing)
    page.learn:SetShown(profView == "learn")
    if profView == "learn" then RouteUI.RefreshLearn(page) end
    page.routeBar:SetShown(routing)
    page.aim:SetShown(not routing)
    if routing then RouteUI.Refresh(page) end
    -- "Buy all" sits at the right of the toolbar on the shopping view only
    local shopping = profView == "shop"
    page.buyAll:SetShown(shopping)
    local canBuy = shopping and #ShopBuyable() > 0
    page.buyAll:SetEnabled(canBuy)
    page.buyAll:SetAlpha(canBuy and 1 or 0.45)
    page.aimInfo:ClearAllPoints()
    page.aimInfo:SetPoint("LEFT", page.aimHighText, "RIGHT", 12, 0)
    if shopping then
        page.aimInfo:SetPoint("RIGHT", page.buyAll, "LEFT", -10, 0)
    else
        page.aimInfo:SetPoint("RIGHT", -12, 0)
    end
end

------------------------------------------------------------------------
-- Market: prices and flips
------------------------------------------------------------------------
local MARKET_SIDE = 280
local MARKET_X = PAD + MARKET_SIDE + 14
local MARKET_WIDTH = LIST_WIDTH - MARKET_SIDE - 14
local MARKET_HEIGHT = HEIGHT - PAGE_TOP - FOOTER_HEIGHT - 16
local QUALITY_HEX = { [1] = "|cffffffff", [2] = "|cff1eff00", [3] = "|cff0070dd", [4] = "|cffa335ee" }
local SERIES_MIN = { 0.949, 0.757, 0.306 }
local SERIES_MARKET = { 0.35, 0.85, 1 }
local SERIES_NEUTRAL = { 0.78, 0.61, 1 }
local REF_HIST = { 0.78, 0.61, 1, 0.85 }
local REF_REGION = { 0.6, 0.62, 0.68, 0.85 }
local marketItem
local marketRange = 30
local flipFilters = { profit = 2, roi = 2, age = 2, direction = "both" }

local function QualityName(itemID)
    return (QUALITY_HEX[ns.Market.Quality(itemID)] or "|cffffffff") .. ns.Market.Name(itemID) .. "|r"
end

local function Percent(value)
    if not value then return DIM_HEX .. "-|r" end
    return format("%d%%", floor(value * 100 + 0.5))
end

local function Change(now, reference)
    if not now or not reference or reference <= 0 then return "" end
    local delta = (now - reference) / reference
    local color = delta <= -0.005 and GOOD_HEX or (delta >= 0.005 and BAD_HEX or DIM_HEX)
    return format("%s%+d%%|r", color, floor(delta * 100 + (delta >= 0 and 0.5 or -0.5)))
end

local function SelectItem(itemID)
    if not itemID then return end
    marketItem = itemID
    ns.Market.Viewed(itemID)
    if currentTab ~= "market" then SelectTab("market") else UI.Refresh() end
end

local function CreateTile(parent, x, y, width)
    local tile = CreateFrame("Frame", nil, parent)
    tile:SetPoint("TOPLEFT", x, y)
    tile:SetSize(width, 60)
    local bg = Rounded(tile, "BACKGROUND", COLOR.panel)
    bg:SetAllPoints()
    tile.label = Text(tile, "Small")
    tile.label:SetPoint("TOPLEFT", 12, -11)
    tile.value = Text(tile, "Strong")
    tile.value:SetPoint("TOPLEFT", 12, -30)
    tile.extra = Text(tile, "Small", "RIGHT")
    tile.extra:SetPoint("TOPRIGHT", -10, -11)
    return tile
end

local function BuildMarketPage()
    local page = CreatePage("market", false)

    -- search box
    local search = CreateFrame("EditBox", nil, page)
    search:SetSize(MARKET_SIDE, 32)
    search:SetPoint("TOPLEFT", PAD, 0)
    search:SetAutoFocus(false)
    search:SetFontObject("ChatFontNormal")
    search:SetTextInsets(30, 10, 0, 0)
    search:SetMaxLetters(80)
    local searchBg = Rounded(search, "BACKGROUND", COLOR.panel)
    searchBg:SetAllPoints()
    search.border = AddBorder(search, { 1, 1, 1, 0.14 })
    local glass = Shape(search, "search", "ARTWORK", COLOR.dim)
    glass:SetSize(14, 14)
    glass:SetPoint("LEFT", 10, 0)
    search.hint = Text(search, "Small")
    search.hint:SetPoint("LEFT", 30, 0)
    search.hint:SetText(L.MARKET_SEARCH_HINT)
    page.search = search

    -- results dropdown
    local drop = CreateFrame("Frame", nil, page)
    drop:SetPoint("TOPLEFT", search, "BOTTOMLEFT", 0, -4)
    drop:SetWidth(MARKET_SIDE + 160)
    drop:SetFrameStrata("DIALOG")
    local dropBg = Rounded(drop, "BACKGROUND", { 0.075, 0.082, 0.100, 0.99 })
    dropBg:SetAllPoints()
    AddBorder(drop, { 1, 1, 1, 0.12 })
    AddShadow(drop)
    drop:Hide()
    drop.rows = {}
    for index = 1, 12 do
        local row = CreateFrame("Button", nil, drop)
        row:SetSize(MARKET_SIDE + 152, 28)
        row:SetPoint("TOPLEFT", 4, -4 - (index - 1) * 28)
        row.hover = Rounded(row, "BACKGROUND", COLOR.rowHover, 0, true)
        row.hover:SetAllPoints()
        row.hover:Hide()
        row.name = Text(row, "Body")
        row.name:SetPoint("LEFT", 8, 0)
        row.name:SetWidth(MARKET_SIDE + 20)
        row.price = Text(row, "Small", "RIGHT")
        row.price:SetPoint("RIGHT", -8, 0)
        row:SetScript("OnEnter", function(self)
            self.hover:Show()
            ItemTooltip(self, self.itemID)
        end)
        row:SetScript("OnLeave", function(self)
            self.hover:Hide()
            if GameTooltip then GameTooltip:Hide() end
        end)
        row:SetScript("OnClick", function(self)
            drop:Hide()
            search:SetText("")
            search:ClearFocus()
            SelectItem(self.itemID)
        end)
        drop.rows[index] = row
    end
    page.drop = drop

    local function UpdateResults()
        local text = search:GetText() or ""
        if text == "" then search.hint:Show() else search.hint:Hide() end
        if #text < 2 and not text:match("^%d+$") and not text:find("item:") then
            drop:Hide()
            return
        end
        local results = ns.Market.Search(text)
        if #results == 0 then
            drop:Hide()
            return
        end
        for index, row in ipairs(drop.rows) do
            local itemID = results[index]
            row.itemID = itemID
            if itemID then
                row.name:SetText(IconText(ns.ItemIcon(itemID), QualityName(itemID)))
                row.price:SetText(ns.Money(ns.Price(itemID, "dbminbuyout")))
                row:Show()
            else
                row:Hide()
            end
        end
        drop:SetHeight(8 + #results * 28)
        drop:Show()
    end
    search:SetScript("OnTextChanged", UpdateResults)
    search:SetScript("OnEnterPressed", function(self)
        local results = ns.Market.Search(self:GetText())
        drop:Hide()
        self:SetText("")
        self:ClearFocus()
        if results[1] then SelectItem(results[1]) end
    end)
    search:SetScript("OnEscapePressed", function(self)
        self:SetText("")
        self:ClearFocus()
        drop:Hide()
    end)
    search:SetScript("OnEditFocusGained", function()
        SetBorderColor(search.border, { COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], 0.6 })
        ns.Market.StartIndexer()
    end)
    search:SetScript("OnEditFocusLost", function()
        SetBorderColor(search.border, { 1, 1, 1, 0.14 })
        C_Timer.After(0.2, function() if not search:HasFocus() then drop:Hide() end end)
    end)
    -- shift-click an item anywhere to search it
    if hooksecurefunc and ChatEdit_InsertLink then
        hooksecurefunc("ChatEdit_InsertLink", function(link)
            if search:HasFocus() and type(link) == "string" then
                local itemID = link:match("item:(%d+)")
                if itemID then
                    search:SetText("")
                    search:ClearFocus()
                    SelectItem(tonumber(itemID))
                end
            end
        end)
    end

    page.indexNote = Text(page, "Small")
    page.indexNote:SetPoint("TOPLEFT", search, "BOTTOMLEFT", 2, -8)
    page.indexNote:SetWidth(MARKET_SIDE)

    -- followed and recent items
    local trackedColumns = {
        { title = L.MARKET_TRACKED, width = MARKET_SIDE - 14,
            text = function(entry)
                local star = entry.watched and format("|T%sstar:11:11:0:0:32:32:0:32:0:32:242:193:78|t ", MEDIA) or ""
                return star .. IconText(ns.ItemIcon(entry.id), QualityName(entry.id))
            end,
            sub = function(entry)
                return ns.Money(entry.now) .. "   " .. Change(entry.now, entry.market)
            end },
    }
    page.tracked = CreateList(page, trackedColumns, MARKET_HEIGHT - 60, MARKET_SIDE, 42)
    page.tracked:SetPoint("TOPLEFT", PAD, -60)
    page.tracked.onClick = function(entry) SelectItem(entry.id) end
    page.tracked.onEnter = function(row, entry) ItemTooltip(row, entry.id) end

    -- detail
    local detail = CreateFrame("Frame", nil, page)
    detail:SetPoint("TOPLEFT", MARKET_X, 0)
    detail:SetSize(MARKET_WIDTH, MARKET_HEIGHT)
    page.detail = detail
    detail.icon = detail:CreateTexture(nil, "ARTWORK")
    detail.icon:SetSize(40, 40)
    detail.icon:SetPoint("TOPLEFT", 0, 0)
    detail.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    -- hovering the icon or the name shows the game's tooltip
    detail.hit = CreateFrame("Frame", nil, detail)
    detail.hit:SetPoint("TOPLEFT", 0, 0)
    detail.hit:SetSize(360, 40)
    detail.hit:EnableMouse(true)
    detail.hit:SetScript("OnEnter", function(self) ItemTooltip(self, marketItem) end)
    detail.hit:SetScript("OnLeave", function() if GameTooltip then GameTooltip:Hide() end end)
    local mask = detail.CreateMaskTexture and detail:CreateMaskTexture()
    if mask then
        mask:SetTexture(MEDIA .. "round_s", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        mask:SetAllPoints(detail.icon)
        detail.icon:AddMaskTexture(mask)
    end
    detail.name = Text(detail, "Big")
    detail.name:SetPoint("TOPLEFT", 52, -2)
    detail.name:SetWidth(MARKET_WIDTH - 300)
    detail.sub = Text(detail, "Small")
    detail.sub:SetPoint("TOPLEFT", 52, -26)
    detail.buy = CreateButton(detail, L.BUY, 90, function()
        if marketItem then
            ns.Buy.OpenItems(ns.Market.Name(marketItem), { { itemID = marketItem, qty = 1,
                name = ns.Market.Name(marketItem), estimate = ns.Price(marketItem, "dbminbuyout") } })
        end
    end)
    detail.buy:FitToText(30)
    detail.buy:SetPoint("TOPRIGHT", 0, -6)
    detail.watch = CreateButton(detail, L.MARKET_FOLLOW, 110, function()
        if marketItem then
            ns.Market.ToggleWatch(marketItem)
            UI.Refresh()
        end
    end)
    detail.watch:SetPoint("RIGHT", detail.buy, "LEFT", -8, 0)
    detail.watch.star = Shape(detail.watch, "star", "ARTWORK", COLOR.accent)
    detail.watch.star:SetSize(12, 12)
    detail.watch.label:ClearAllPoints()
    detail.watch.label:SetPoint("CENTER", 8, 0)
    detail.watch.star:SetPoint("RIGHT", detail.watch.label, "LEFT", -6, 0)

    local tileWidth = (MARKET_WIDTH - 5 * 8) / 6
    detail.tiles = {}
    for index, key in ipairs({ "now", "recent", "market", "historical", "region", "sold" }) do
        local tile = CreateTile(detail, (index - 1) * (tileWidth + 8), -56, tileWidth)
        tile.key = key
        tile.label:SetText(L["MARKET_TILE_" .. key:upper()])
        detail.tiles[index] = tile
    end

    local chartTop = -130
    detail.chartTitle = Text(detail, "Strong")
    detail.chartTitle:SetPoint("TOPLEFT", 0, chartTop)
    detail.chartTitle:SetText(L.MARKET_CHART)
    local ranges = {}
    for _, days in ipairs({ 7, 30, 90, 400 }) do
        ranges[#ranges + 1] = { key = days, label = days == 400 and L.MARKET_RANGE_ALL or format(L.MARKET_RANGE_DAYS, days) }
    end
    detail.range = CreateSegmented(detail, ranges, function(days)
        marketRange = days
        UI.Refresh()
    end)
    detail.range:SetPoint("TOPRIGHT", 0, chartTop + 6)
    -- chart on the left, reasons on the right
    local reasonsWidth = 300
    local chartWidth = MARKET_WIDTH - reasonsWidth - 12
    local chartHeight = MARKET_HEIGHT + chartTop - 30 - 40
    detail.range:ClearAllPoints()
    detail.range:SetPoint("TOPRIGHT", detail, "TOPLEFT", chartWidth, chartTop + 6)
    local chartFrame = CreateFrame("Frame", nil, detail)
    chartFrame:SetPoint("TOPLEFT", 0, chartTop - 30)
    chartFrame:SetSize(chartWidth, chartHeight)
    local chartBg = Rounded(chartFrame, "BACKGROUND", COLOR.panel)
    chartBg:SetAllPoints()
    detail.chart = ns.Chart.Create(chartFrame, chartWidth, chartHeight)
    detail.chart:SetPoint("TOPLEFT")
    detail.legend = Text(detail, "Small")
    detail.legend:SetPoint("TOPLEFT", chartFrame, "BOTTOMLEFT", 2, -8)
    detail.legend:SetWidth(chartWidth)
    detail.legend:SetWordWrap(true)
    detail.legend:SetJustifyV("TOP")

    local reasons = CreateFrame("Frame", nil, detail)
    reasons:SetPoint("TOPRIGHT", 0, chartTop)
    reasons:SetSize(reasonsWidth, chartHeight + 30)
    local reasonsBg = Rounded(reasons, "BACKGROUND", COLOR.panel)
    reasonsBg:SetAllPoints()
    reasons.title = Text(reasons, "Strong")
    reasons.title:SetPoint("TOPLEFT", 16, -14)
    reasons.title:SetText(L.WHY_TITLE)
    reasons.items = {}
    for index = 1, 6 do
        local tag = Text(reasons, "Small")
        tag:SetWidth(reasonsWidth - 32)
        local body = Text(reasons, "Body")
        body:SetWidth(reasonsWidth - 32)
        body:SetWordWrap(true)
        body:SetJustifyV("TOP")
        body:SetSpacing(2)
        reasons.items[index] = { tag = tag, body = body }
    end
    detail.reasons = reasons

    -- empty state
    local empty = CreateFrame("Frame", nil, page)
    empty:SetPoint("TOPLEFT", MARKET_X, 0)
    empty:SetSize(MARKET_WIDTH, MARKET_HEIGHT)
    local emptyBg = Rounded(empty, "BACKGROUND", COLOR.panel)
    emptyBg:SetAllPoints()
    local emptyIcon = Shape(empty, "search", "ARTWORK", { 1, 1, 1, 0.15 })
    emptyIcon:SetSize(48, 48)
    emptyIcon:SetPoint("CENTER", 0, 30)
    local emptyTitle = Text(empty, "Strong", "CENTER")
    emptyTitle:SetPoint("TOP", emptyIcon, "BOTTOM", 0, -14)
    emptyTitle:SetText(L.MARKET_EMPTY_TITLE)
    local emptyText = Text(empty, "Small", "CENTER")
    emptyText:SetPoint("TOP", emptyTitle, "BOTTOM", 0, -8)
    emptyText:SetWidth(380)
    emptyText:SetWordWrap(true)
    emptyText:SetText(L.MARKET_EMPTY_TEXT)
    page.empty = empty
end

--- The line under the search box: how far the name index has got (also on light refreshes).
function UI.MarketIndexNote()
    local page = pages.market
    if not page then return end
    local progress = ns.Market.IndexProgress()
    local walk = ns.Market.DiscoverState()
    if walk.running then
        page.indexNote:SetText(format(L.MARKET_DISCOVERING, walk.found or 0))
    elseif progress and progress < 1 then
        page.indexNote:SetText(format(L.MARKET_INDEXING, floor(progress * 100)))
    else
        page.indexNote:SetText(L.MARKET_SEARCH_TIP)
    end
end

local function RefreshMarket()
    local page = pages.market
    local Market = ns.Market

    UI.MarketIndexNote()

    local tracked = Market.Tracked()
    for _, entry in ipairs(tracked) do
        entry.now = ns.Price(entry.id, "dbminbuyout")
        entry.market = ns.Price(entry.id, "dbmarket")
        entry.selected = entry.id == marketItem
        entry.name = Market.Name(entry.id)
    end
    page.tracked:SetData(tracked, L.MARKET_TRACKED_EMPTY)

    local detail = page.detail
    if not marketItem then
        detail:Hide()
        page.empty:Show()
        return
    end
    page.empty:Hide()
    detail:Show()

    local itemID = marketItem
    detail.icon:SetTexture(ns.ItemIcon(itemID))
    detail.name:SetText(QualityName(itemID))
    local stats = Market.Stats(itemID)
    local history = Market.History(itemID)
    detail.sub:SetText(format(L.MARKET_SUB, itemID, #history))
    local watched = Market.IsWatched(itemID)
    detail.watch.label:SetText(watched and L.MARKET_FOLLOWING or L.MARKET_FOLLOW)
    detail.watch.star:SetTexture(MEDIA .. (watched and "star" or "star_edge"))
    detail.watch:SetWidth((detail.watch.label:GetStringWidth() or 60) + 50)

    for _, tile in ipairs(detail.tiles) do
        tile.extra:SetText("")
        if tile.key == "now" then
            tile.value:SetText(ns.Money(stats.minBuyout))
            tile.extra:SetText(Change(stats.minBuyout, stats.market))
        elseif tile.key == "recent" then
            tile.value:SetText(ns.Money(stats.recent))
        elseif tile.key == "market" then
            tile.value:SetText(ns.Money(stats.market))
        elseif tile.key == "historical" then
            tile.value:SetText(ns.Money(stats.historical))
            tile.extra:SetText(Change(stats.market, stats.historical))
        elseif tile.key == "region" then
            tile.value:SetText(ns.Money(stats.region))
        elseif tile.key == "sold" then
            tile.value:SetText(stats.soldPerDay and format("%.1f", stats.soldPerDay) or (DIM_HEX .. "-|r"))
            tile.extra:SetText(stats.saleRate and (DIM_HEX .. Percent(stats.saleRate) .. "|r") or "")
        end
    end

    -- reasons, stacked under each other
    local reasons = detail.reasons
    local list = ns.HasPrices() and ns.Insights.For(itemID, stats) or {}
    local y = -44
    local maxY = -(reasons:GetHeight() or 400) + 12
    for index, slot in ipairs(reasons.items) do
        local reason = list[index]
        if index == 1 and not reason then
            slot.tag:SetText("")
            slot.body:SetText(DIM_HEX .. (ns.HasPrices() and L.WHY_NONE or L.NO_PRICES) .. "|r")
            slot.body:ClearAllPoints()
            slot.body:SetPoint("TOPLEFT", 16, y)
            slot.body:Show()
            slot.tag:Hide()
        elseif reason then
            slot.tag:SetText((KIND_HEX[reason.kind] or "") .. KindLabel(reason.kind) .. "|r"
                .. (reason.source and ("  " .. DIM_HEX .. reason.source .. "|r") or ""))
            slot.tag:ClearAllPoints()
            slot.tag:SetPoint("TOPLEFT", 16, y)
            slot.body:SetText(reason.text)
            slot.body:ClearAllPoints()
            slot.body:SetPoint("TOPLEFT", 16, y - 16)
            local height = 16 + (slot.body:GetStringHeight() or 30) + 14
            if y - height < maxY then
                slot.tag:Hide()
                slot.body:Hide()
            else
                slot.tag:Show()
                slot.body:Show()
                y = y - height
            end
        else
            slot.tag:Hide()
            slot.body:Hide()
        end
    end

    detail.range:SetActive(marketRange)
    if not ns.HasPrices() then
        detail.chart:ShowMessage(L.NO_PRICES)
        detail.legend:SetText("")
    elseif #history >= 2 then
        -- the add-on's own scans of each house, then TSM's values when there are any
        local series = {
            { key = "f", name = ns.Scan.HouseName("faction"), color = SERIES_MIN },
            { key = "n", name = ns.Scan.HouseName("neutral"), color = SERIES_NEUTRAL },
            { key = "v", name = L.MARKET_TILE_MARKET .. " (TSM)", color = SERIES_MARKET },
        }
        detail.chart:ShowHistory(history, marketRange, {
            { name = L.MARKET_TILE_HISTORICAL, value = stats.historical, color = REF_HIST },
            { name = L.MARKET_TILE_REGION, value = stats.region, color = REF_REGION },
        }, series)
        detail.legend:SetText(format(L.MARKET_LEGEND_HISTORY, #history))
    else
        detail.chart:ShowTrend({
            { label = L.MARKET_TREND_60, value = stats.historical },
            { label = L.MARKET_TREND_14, value = stats.market },
            { label = L.MARKET_TREND_RECENT, value = stats.recent },
            { label = L.MARKET_TREND_NOW, value = stats.minBuyout },
        }, SERIES_MIN, nil)
        if not (stats.historical or stats.market or stats.recent or stats.minBuyout) then
            detail.chart:ShowMessage(L.MARKET_NO_DATA)
        end
        detail.legend:SetText(L.MARKET_LEGEND_TREND)
    end
end

local function FlipOptions()
    return {
        minProfit = ns.Market.FLIP_PROFITS[flipFilters.profit],
        minRoi = ns.Market.FLIP_ROIS[flipFilters.roi],
        maxAge = ns.Market.FLIP_AGES[#ns.Market.FLIP_AGES], -- how old each scan is shows as a risk instead
        direction = flipFilters.direction,
    }
end

local function HouseLabel(kind)
    return ns.Scan.HouseName(kind)
end

local function AgeText(seconds)
    if not seconds then return L.XF_NEVER end
    if seconds < 3600 then return format(L.XF_AGE_MIN, max(1, floor(seconds / 60 + 0.5))) end
    if seconds < 86400 * 2 then return format(L.XF_AGE_HOURS, floor(seconds / 3600 + 0.5)) end
    return format(L.XF_AGE_DAYS, floor(seconds / 86400 + 0.5))
end
UI.AgeText = AgeText

local function DirectionText(flip)
    if flip.mode == "tsm" then return L.XF_TSM_DIR end
    return HouseLabel(flip.from) .. "  >  " .. HouseLabel(flip.to)
end

local function CanBuyHere(flip)
    local state = ns.Scan.state
    if flip.mode == "tsm" then return state.open and state.kind ~= "neutral" end
    return state.open and state.kind == flip.from
end

local function BuyFlip(flip)
    if not CanBuyHere(flip) then
        ns.Print(format(L.XF_GO_BUY, HouseLabel(flip.from)))
        return
    end
    ns.Buy.OpenItems(flip.name, { { itemID = flip.id, qty = flip.units, name = flip.name, estimate = flip.spent } })
end

local function BuildFlipsPage()
    local page = CreatePage("flips", true)

    page.scan = CreateButton(page, L.XF_SCAN, 140, function()
        -- compare with the loosest filters; the chips then narrow the results without comparing again
        local loose = { minProfit = ns.Market.FLIP_PROFITS[1], minRoi = ns.Market.FLIP_ROIS[1],
            maxAge = ns.Market.FLIP_AGES[#ns.Market.FLIP_AGES] }
        local started = ns.Market.ScanFlips(loose, function(share)
            page.progress:SetText(format(L.FLIPS_SCANNING, floor(share * 100)))
        end, function()
            page.progress:SetText("")
            UI.Refresh()
        end)
        if not started then page.progress:SetText("") end
        UI.Refresh()
    end)
    page.scan:FitToText(36)
    page.scan:SetPrimary(true)
    page.scan:SetPoint("TOPLEFT", PAD, 0)
    page.progress = Text(page, "Small")
    page.progress:SetPoint("LEFT", page.scan, "RIGHT", 12, 0)

    -- filters, right-aligned in one row: profit, margin, direction
    local function Segmented(labelText, items, key, anchor)
        local control = CreateSegmented(page, items, function(value)
            flipFilters[key] = value
            UI.Refresh()
        end)
        if anchor then
            control:SetPoint("RIGHT", anchor, "LEFT", -18, 0)
        else
            control:SetPoint("TOPRIGHT", -PAD, 0)
        end
        local label = Text(page, "Small", "RIGHT")
        label:SetPoint("RIGHT", control, "LEFT", -8, 0)
        label:SetText(labelText)
        control.key, control.caption = key, label
        return control, label
    end
    local directions = {
        { key = "both", label = L.XF_DIR_BOTH },
        { key = "tofaction", label = L.XF_DIR_TOFACTION },
        { key = "toneutral", label = L.XF_DIR_TONEUTRAL },
    }
    local dirControl, dirLabel = Segmented(L.XF_DIRECTION, directions, "direction")
    local rois = {}
    for index, value in ipairs(ns.Market.FLIP_ROIS) do rois[#rois + 1] = { key = index, label = Percent(value) } end
    local roiControl, roiLabel = Segmented(L.FLIPS_ROI, rois, "roi", dirLabel)
    local profits = {}
    for index, value in ipairs(ns.Market.FLIP_PROFITS) do
        profits[#profits + 1] = { key = index, label = (ns.Money(value):gsub(" 00|T[^|]*|t", "")) }
    end
    local profitControl = Segmented(L.XF_PROFIT_UNIT, profits, "profit", roiLabel)
    page.filters = { profit = profitControl, roi = roiControl, direction = dirControl }

    local columns = {
        { title = L.COL_ITEM_NAME, width = 250, sortKey = "name",
            text = function(flip) return IconText(ns.ItemIcon(flip.id), QualityName(flip.id)) end,
            sub = function(flip) return ACCENT_HEX .. DirectionText(flip) .. "|r" end },
        { title = L.XF_COL_BUY, width = 105, justify = "RIGHT", sortKey = "buy",
            text = function(flip) return ns.Money(flip.buy) end },
        { title = L.XF_COL_SELL, width = 105, justify = "RIGHT", sortKey = "sell",
            text = function(flip) return ns.Money(flip.sell) end },
        { title = L.XF_COL_PROFIT, width = 105, justify = "RIGHT", sortKey = "profit", descendingFirst = true,
            text = function(flip) return GOOD_HEX .. "+|r" .. ns.Money(flip.profit) end },
        { title = L.XF_COL_UNITS, width = 70, justify = "RIGHT", sortKey = "units", descendingFirst = true,
            text = function(flip) return tostring(flip.units) end },
        { title = L.XF_COL_TOTAL, width = 120, justify = "RIGHT", sortKey = "totalProfit", descendingFirst = true,
            text = function(flip) return GOOD_HEX .. "+|r" .. ns.Money(flip.totalProfit) end },
        { title = L.XF_COL_THERE, width = 90, justify = "RIGHT", sortKey = "destQty",
            text = function(flip)
                if flip.mode == "tsm" then return DIM_HEX .. "-|r" end
                return tostring(flip.destQty or "?")
            end },
        { title = "", width = 82, button = L.FLIPWHY_BUTTON, onClick = function(flip) page.ShowWhy(flip) end },
        { title = "", width = 74, button = L.BUY, onClick = BuyFlip },
    }
    page.list = CreateList(page, columns, LIST_HEIGHT, nil, 42)
    page.list:SetPoint("TOPLEFT", PAD, -LIST_Y)
    page.list.sortKey, page.list.sortAscending = "score", false
    page.list.onClick = function(flip) page.ShowWhy(flip) end

    -- per-item "why this flip works" drawer, on the right over the list
    local drawerWidth = 470
    local drawer = CreateFrame("Frame", nil, page)
    drawer:SetPoint("TOPRIGHT", -PAD, -LIST_Y)
    drawer:SetSize(drawerWidth, LIST_HEIGHT)
    drawer:SetFrameLevel(page.list:GetFrameLevel() + 20)
    drawer:EnableMouse(true)
    AddShadow(drawer)
    local drawerBg = Rounded(drawer, "BACKGROUND", { 0.078, 0.085, 0.104, 0.99 })
    drawerBg:SetAllPoints()
    AddBorder(drawer, { 1, 1, 1, 0.12 })
    drawer.icon = drawer:CreateTexture(nil, "ARTWORK")
    drawer.icon:SetSize(34, 34)
    drawer.icon:SetPoint("TOPLEFT", 20, -18)
    drawer.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    drawer.name = Text(drawer, "Strong")
    drawer.name:SetPoint("TOPLEFT", 64, -20)
    drawer.name:SetWidth(drawerWidth - 120)
    drawer.profit = Text(drawer, "Small")
    drawer.profit:SetPoint("TOPLEFT", 64, -38)
    local drawerClose = CreateIconButton(drawer, "close", 26, function() drawer:Hide() end)
    drawerClose:SetPoint("TOPRIGHT", -12, -14)
    drawerClose.isClose = true
    local divider = Fill(drawer, "ARTWORK", COLOR.line)
    divider:SetPoint("TOPLEFT", 20, -66)
    divider:SetPoint("TOPRIGHT", -20, -66)
    divider:SetHeight(1)

    local scroll = CreateFrame("ScrollFrame", nil, drawer)
    scroll:SetPoint("TOPLEFT", 20, -76)
    scroll:SetPoint("BOTTOMRIGHT", -20, 56)
    local body = CreateFrame("Frame", nil, scroll)
    body:SetSize(drawerWidth - 40, 10)
    scroll:SetScrollChild(body)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local range = max(0, (body:GetHeight() or 0) - (self:GetHeight() or 0))
        self:SetVerticalScroll(max(0, min(range, (self:GetVerticalScroll() or 0) - delta * 40)))
    end)
    drawer.scroll, drawer.body = scroll, body
    drawer.lines = {}

    drawer.buy = CreateButton(drawer, L.BUY, 100, function()
        if drawer.flip then BuyFlip(drawer.flip) end
    end)
    drawer.buy:FitToText(36)
    drawer.buy:SetPrimary(true)
    drawer.buy:SetPoint("BOTTOMRIGHT", -20, 16)
    drawer.chart = CreateButton(drawer, L.FLIPWHY_OPEN, 120, function()
        if drawer.flip then
            drawer:Hide()
            SelectItem(drawer.flip.id)
        end
    end)
    drawer.chart:FitToText(30)
    drawer.chart:SetPoint("RIGHT", drawer.buy, "LEFT", -8, 0)
    drawer:Hide()
    page.drawer = drawer

    --- Fills the drawer with the deal, the reasons and the risks of one flip.
    function page.ShowWhy(flip)
        drawer.flip = flip
        drawer.icon:SetTexture(ns.ItemIcon(flip.id))
        drawer.name:SetText(QualityName(flip.id))
        drawer.profit:SetText(ACCENT_HEX .. DirectionText(flip) .. "|r   " .. GOOD_HEX .. "+|r"
            .. ns.Money(flip.totalProfit) .. DIM_HEX .. "  " .. format(L.XF_IN_TOTAL, flip.units) .. "|r")
        drawer.buy:SetAlpha(CanBuyHere(flip) and 1 or 0.45)

        local used, y = 0, 0
        local function Line(text, font, gapAfter, color)
            used = used + 1
            local line = drawer.lines[used]
            if not line then
                line = Text(body, font)
                line:SetWidth(drawerWidth - 40)
                line:SetWordWrap(true)
                line:SetJustifyV("TOP")
                line:SetSpacing(3)
                drawer.lines[used] = line
            end
            line:SetFontObject(FONT[font] or font)
            line:SetText(text)
            if color then line:SetTextColor(color[1], color[2], color[3]) else line:SetTextColor(COLOR.text[1], COLOR.text[2], COLOR.text[3]) end
            line:ClearAllPoints()
            line:SetPoint("TOPLEFT", 0, -y)
            line:Show()
            y = y + (line:GetStringHeight() or 14) + (gapAfter or 6)
        end
        local function Heading(text)
            if y > 0 then y = y + 8 end
            Line(text, "Strong", 8, COLOR.accent)
        end
        local from, to = HouseLabel(flip.from), HouseLabel(flip.to)

        if flip.mode == "tsm" then
            -- a flip inside your own house, from TSM's data (no scans of both houses yet)
            Heading(L.FLIPWHY_DEAL)
            Line(format(L.FLIPWHY_BUY, ns.Money(flip.buy)), "Body")
            if flip.vendorCap then
                Line(format(L.FLIPWHY_SELL_VENDORCAP, ns.Money(flip.sell), ns.Money(flip.marketValue)), "Body")
            elseif flip.capped and flip.historical then
                Line(format(L.FLIPWHY_SELL_CAPPED, ns.Money(flip.sell), ns.Money(flip.marketValue),
                    ns.Money(flip.historical)), "Body")
            else
                Line(format(L.FLIPWHY_SELL, ns.Money(flip.sell)), "Body")
            end
            Line(format(L.FLIPWHY_CUT, floor(flip.cut * 100 + 0.5), ns.Money(flip.sell * flip.cut)), "Body")
            Line(format(L.FLIPWHY_PROFIT, ns.Money(flip.profit), Percent(flip.roi)), "Body")

            local stats = { minBuyout = flip.buy, market = flip.marketValue or flip.sell, historical = flip.historical,
                soldPerDay = flip.soldPerDay, region = ns.Price(flip.id, "dbregionmarketavg"),
                recent = ns.Price(flip.id, "dbrecent") }
            local reasons = ns.Insights.For(flip.id, stats)
            Heading(L.FLIPWHY_WHY)
            if #reasons == 0 then Line(L.FLIPWHY_ONLY_PRICE, "Body") end
            for _, reason in ipairs(reasons) do
                Line(KindLabel(reason.kind) .. (reason.source and ("  " .. DIM_HEX .. reason.source .. "|r") or ""),
                    "Small", 2, KIND_RGB[reason.kind])
                Line(reason.text, "Body", 10)
            end

            Heading(L.FLIPWHY_RISKS)
            if not flip.soldPerDay then
                Line(L.FLIPWHY_RISK_NODATA, "Body")
            elseif flip.soldPerDay < 1 then
                Line(format(L.FLIPWHY_RISK_SLOW, format("%.1f", flip.soldPerDay)), "Body")
            end
            if flip.saleRate and flip.saleRate < 0.25 then
                Line(format(L.FLIPWHY_RISK_RATE, Percent(flip.saleRate)), "Body")
            end
            if flip.roi < 0.3 then Line(format(L.FLIPWHY_RISK_THIN, Percent(1 - flip.buy / flip.net)), "Body") end
            if flip.capped then Line(L.FLIPWHY_RISK_SPIKE, "Body") end
            if flip.avoid then Line(L.FLIPWHY_RISK_COMMUNITY, "Body", nil, COLOR.bad) end
            Line(L.FLIPWHY_RISK_ONE, "Body")
            Line(L.FLIPWHY_RISK_LIVE, "Body")
            Line(L.XF_TSM_HINT, "Body", 0, COLOR.dim)
        else
            Heading(L.FLIPWHY_DEAL)
            Line(format(L.XF_WHY_BUY, from, flip.units, ns.Money(flip.buy), ns.Money(flip.avgBuy), ns.Money(flip.spent)), "Body")
            if flip.vendorCap then
                Line(format(L.XF_WHY_SELL_CAP, to, ns.Money(flip.sell), ns.Money(flip.destCheapest)), "Body")
            elseif flip.spike then
                Line(format(L.XF_WHY_SELL_SPIKE, to, ns.Money(flip.sell), ns.Money(flip.destCheapest),
                    ns.Money(flip.destMedian or flip.sell)), "Body")
            else
                Line(format(L.XF_WHY_SELL, to, ns.Money(flip.sell), AgeText(flip.sellAge)), "Body")
            end
            Line(format(L.XF_WHY_CUT, to, floor(flip.cut * 100 + 0.5), ns.Money(flip.sell * flip.cut)), "Body")
            Line(format(L.XF_WHY_PROFIT, ns.Money(flip.profit), Percent(flip.roi), ns.Money(flip.totalProfit), flip.units), "Body")
            if flip.deposit and flip.deposit > 0 then
                Line(format(L.XF_WHY_DEPOSIT, ns.Money(flip.deposit), to), "Body", nil, COLOR.dim)
            end

            Heading(L.FLIPWHY_WHY)
            Line(flip.to == "neutral" and L.XF_WHY_GAP_TONEUTRAL or L.XF_WHY_GAP_TOFACTION, "Body", 10)
            if flip.destMedian then
                Line(format(L.XF_WHY_MEDIAN, to, ns.Money(flip.destMedian)), "Body", 10)
            end
            if flip.buyMedian then
                Line(format(L.XF_WHY_MEDIAN_FROM, from, ns.Money(flip.buyMedian)), "Body", 10)
            end
            for _, reason in ipairs(ns.Insights.For(flip.id, {})) do
                if reason.kind ~= "data" then
                    Line(KindLabel(reason.kind) .. (reason.source and ("  " .. DIM_HEX .. reason.source .. "|r") or ""),
                        "Small", 2, KIND_RGB[reason.kind])
                    Line(reason.text, "Body", 10)
                end
            end

            Heading(L.FLIPWHY_RISKS)
            for _, side in ipairs({ { flip.buyAge, from }, { flip.sellAge, to } }) do
                if side[1] and side[1] > 2 * 3600 then Line(format(L.XF_RISK_OLD, side[2], AgeText(side[1])), "Body") end
            end
            if flip.destQty and flip.destQty > 0 then
                Line(format(L.XF_RISK_COMPETITION, flip.destQty, to), "Body")
            else
                Line(format(L.XF_RISK_NONE_THERE, to), "Body")
            end
            local undercut = 1 - flip.buy / flip.net
            if flip.roi < 0.3 then Line(format(L.FLIPWHY_RISK_THIN, Percent(undercut)), "Body") end
            if flip.spike then Line(L.FLIPWHY_RISK_SPIKE, "Body") end
            if flip.avoid then Line(L.FLIPWHY_RISK_COMMUNITY, "Body", nil, COLOR.bad) end
            if flip.saleRate and flip.saleRate < 0.25 then
                Line(format(L.FLIPWHY_RISK_RATE, Percent(flip.saleRate)), "Body")
            end
            Line(L.XF_RISK_CARRY, "Body")
            if flip.to == "neutral" then Line(L.XF_RISK_NEUTRAL_DEPOSIT, "Body") end
            Line(L.XF_RISK_LIVE, "Body", 0, COLOR.dim)

        end

        for index = used + 1, #drawer.lines do drawer.lines[index]:Hide() end
        body:SetHeight(max(10, y))
        scroll:SetVerticalScroll(0)
        drawer:Show()
    end

    page.list.onEnter = function(row, flip)
        if not GameTooltip then return end
        if not AnchorTooltip(row, flip.id) then GameTooltip:AddLine(QualityName(flip.id)) end
        GameTooltip:AddLine(DirectionText(flip), COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
        PairLine(flip.mode == "tsm" and L.FLIPS_COL_BUY or format(L.XF_TT_BUY, HouseLabel(flip.from)), ns.Money(flip.buy))
        PairLine(flip.mode == "tsm" and L.FLIPS_COL_SELL or format(L.XF_TT_SELL, HouseLabel(flip.to)), ns.Money(flip.sell))
        PairLine(format(L.FLIPS_TT_CUT, floor(flip.cut * 100 + 0.5)), "- " .. ns.Money(flip.sell * flip.cut))
        GameTooltip:AddDoubleLine(L.XF_COL_PROFIT, ns.Money(flip.profit), 1, 1, 1, COLOR.good[1], COLOR.good[2], COLOR.good[3])
        GameTooltip:AddDoubleLine(format(L.XF_IN_TOTAL, flip.units), ns.Money(flip.totalProfit), 1, 1, 1,
            COLOR.good[1], COLOR.good[2], COLOR.good[3])
        GameTooltip:AddLine(" ")
        if flip.mode == "tsm" then
            DimLine(L.FLIPS_WARNING)
        else
            DimLine(format(L.XF_TT_AGES, HouseLabel(flip.from), AgeText(flip.buyAge), HouseLabel(flip.to), AgeText(flip.sellAge)))
        end
        GameTooltip:AddLine(L.XF_TT_CLICK, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], true)
        GameTooltip:Show()
    end
end

local function RefreshFlips()
    local page = pages.flips
    local state = ns.Market.FlipState()
    for key, control in pairs(page.filters) do control:SetActive(flipFilters[key]) end
    page.scan:SetAlpha(state.running and 0.5 or 1)

    local mode = ns.Market.FlipMode()
    -- the direction only means something between the two houses
    page.filters.direction:SetShown(mode ~= "tsm")
    page.filters.direction.caption:SetShown(mode ~= "tsm")
    page.scan.label:SetText(mode == "tsm" and L.FLIPS_SCAN or L.XF_SCAN)
    page.scan:FitToText(36)

    -- filters apply to the last search without searching again; results from another mode are dropped
    local options = FlipOptions()
    local rows = {}
    if state.mode == mode then
        for _, flip in ipairs(state.results) do
            local fresh
            if flip.mode == "tsm" then
                fresh = ns.Market.CheckTSM(flip.id, options)
            else
                local direction = options.direction
                local wanted = direction == "both" or (direction == "tofaction" and flip.to == "faction")
                    or (direction == "toneutral" and flip.to == "neutral")
                fresh = wanted and ns.Market.CheckCross(flip.id, flip.from, flip.to, options) or nil
            end
            if fresh then rows[#rows + 1] = fresh end
        end
    end

    local Scan = ns.Scan
    local factionAge, neutralAge = Scan.Age("faction"), Scan.Age("neutral")
    local ages = format(L.XF_AGES, HouseLabel("faction"), AgeText(factionAge), HouseLabel("neutral"), AgeText(neutralAge))
    local empty
    if not mode then
        empty = L.XF_NEED_BOTH
    elseif state.running then
        empty = L.FLIPS_WAIT
    elseif state.mode ~= mode or not state.time then
        empty = mode == "tsm" and L.XF_TSM_FIRST or L.XF_FIRST
    else
        empty = L.FLIPS_NONE
    end
    page.list:SetData(rows, empty)
    if mode == "tsm" then
        page.summary:SetText(ACCENT_HEX .. L.XF_TSM_MODE .. "|r  " .. DIM_HEX .. ages .. "|r")
    elseif state.time and state.mode == mode then
        page.summary:SetText(format(L.XF_SUMMARY, #rows, state.compared or 0) .. "   " .. DIM_HEX .. ages .. "|r")
    else
        page.summary:SetText(DIM_HEX .. L.XF_INTRO .. "  " .. ages .. "|r")
    end
end

------------------------------------------------------------------------
-- Community page: what guides and players say about specific items
------------------------------------------------------------------------
local communityFilter = "all"
local RefreshCommunity
local TAG_ORDER = { cap = 1, hold = 2, demand = 3, watch = 4, sell = 5, avoid = 6 }
local TAG_HEX = { cap = "|cff59d9ff", hold = GOOD_HEX, demand = ACCENT_HEX, watch = "|cffc79cff", sell = "|cffff8f61",
    avoid = BAD_HEX }
local LEVEL_ORDER = { official = 1, multi = 2, single = 3, beta = 4, contradicted = 5 }
local LEVEL_HEX = { official = "|cff59d9ff", multi = GOOD_HEX, single = ACCENT_HEX, beta = "|cffc79cff",
    contradicted = BAD_HEX }
local function LevelText(level)
    if not level then return "" end
    return (LEVEL_HEX[level] or DIM_HEX) .. (L["COMM_LEVEL_" .. level:upper()] or level) .. "|r"
end
local function TagText(tag)
    return (TAG_HEX[tag] or DIM_HEX) .. (L["COMM_TAG_" .. (tag or ""):upper()] or tag or "") .. "|r"
end

local function DaysText(days)
    if days == 0 then return L.COMM_TODAY end
    if days == 1 then return L.COMM_TOMORROW end
    if days < 0 then return format(L.COMM_DAYS_AGO, -days) end
    return format(L.COMM_IN_DAYS, days)
end

------------------------------------------------------------------------
-- Vendor page: items on sale under, at or near what a vendor pays
------------------------------------------------------------------------
local vendorFilters = { house = "both", near = 2 }

local function VendorKinds()
    if vendorFilters.house == "faction" then return { "faction" } end
    if vendorFilters.house == "neutral" then return { "neutral" } end
    return { "faction", "neutral" }
end

local function BuyVendor(row)
    local state = ns.Scan.state
    if not (state.open and state.kind == row.kind) then
        ns.Print(format(L.XF_GO_BUY, HouseLabel(row.kind)))
        return
    end
    if row.below <= 0 then
        ns.Print(L.VENDOR_NOTHING_UNDER)
        return
    end
    ns.Buy.OpenItems(row.name, { { itemID = row.id, qty = row.below, name = row.name,
        estimate = floor(row.cost / row.below + 0.5) } })
end

local function BuildVendorPage()
    local page = CreatePage("vendor", true)

    local function Segmented(labelText, items, key, anchor)
        local control = CreateSegmented(page, items, function(value)
            vendorFilters[key] = value
            UI.Refresh()
        end)
        if anchor then
            control:SetPoint("RIGHT", anchor, "LEFT", -18, 0)
        else
            control:SetPoint("TOPRIGHT", -PAD, 0)
        end
        local label = Text(page, "Small", "RIGHT")
        label:SetPoint("RIGHT", control, "LEFT", -8, 0)
        label:SetText(labelText)
        return control, label
    end
    local nears = {}
    for index, value in ipairs(ns.Market.VENDOR_NEARS) do nears[#nears + 1] = { key = index, label = "+" .. Percent(value) } end
    local nearControl, nearLabel = Segmented(L.VENDOR_NEAR, nears, "near")
    local houses = {
        { key = "both", label = L.VENDOR_HOUSE_BOTH },
        { key = "faction", label = L.SET_HOUSE_FACTION },
        { key = "neutral", label = L.SET_HOUSE_NEUTRAL },
    }
    local houseControl = Segmented(L.VENDOR_HOUSE, houses, "house", nearLabel)
    page.filters = { near = nearControl, house = houseControl }

    page.intro = Text(page, "Small")
    page.intro:SetPoint("TOPLEFT", PAD, -6)
    page.intro:SetWidth(380)
    page.intro:SetWordWrap(false)
    page.intro:SetText(DIM_HEX .. L.VENDOR_INTRO .. "|r")

    local columns = {
        { title = L.COL_ITEM_NAME, width = 260, sortKey = "name",
            text = function(row) return IconText(ns.ItemIcon(row.id), QualityName(row.id)) end,
            sub = function(row) return DIM_HEX .. HouseLabel(row.kind) .. "  ·  " .. AgeText(row.age) .. "|r" end },
        { title = L.VENDOR_COL_MIN, width = 115, justify = "RIGHT", sortKey = "min",
            text = function(row) return ns.Money(row.min) end,
            sub = function(row)
                local color = row.ratio < 1 and GOOD_HEX or (row.ratio == 1 and ACCENT_HEX or DIM_HEX)
                return color .. format(L.VENDOR_OF_VENDOR, Percent(row.ratio)) .. "|r"
            end },
        { title = L.VENDOR_COL_VENDOR, width = 110, justify = "RIGHT", sortKey = "vendor",
            text = function(row) return ns.Money(row.vendor) end },
        { title = L.VENDOR_COL_BELOW, width = 90, justify = "RIGHT", sortKey = "below", descendingFirst = true,
            text = function(row)
                if row.below == 0 then return DIM_HEX .. "0|r" end
                return GOOD_HEX .. row.below .. (row.partial and "+" or "") .. "|r"
            end },
        { title = L.VENDOR_COL_AT, width = 80, justify = "RIGHT", sortKey = "at", descendingFirst = true,
            text = function(row) return row.at == 0 and DIM_HEX .. "0|r" or tostring(row.at) end },
        { title = L.VENDOR_COL_CLOSE, width = 80, justify = "RIGHT", sortKey = "close", descendingFirst = true,
            text = function(row) return row.close == 0 and DIM_HEX .. "0|r" or tostring(row.close) end },
        { title = L.VENDOR_COL_PROFIT, width = 130, justify = "RIGHT", sortKey = "profit", descendingFirst = true,
            text = function(row)
                if row.profit <= 0 then return DIM_HEX .. "-|r" end
                return GOOD_HEX .. "+|r" .. ns.Money(row.profit)
            end,
            sub = function(row)
                if row.below == 0 then return "" end
                return DIM_HEX .. format(L.VENDOR_COST, ns.Money(row.cost)) .. "|r"
            end },
        { title = "", width = 74, button = L.BUY, onClick = BuyVendor },
    }
    page.list = CreateList(page, columns, LIST_HEIGHT, nil, 42)
    page.list:SetPoint("TOPLEFT", PAD, -LIST_Y)
    page.list.sortKey, page.list.sortAscending = "profit", false
    page.list.onEnter = function(rowFrame, row)
        if not GameTooltip then return end
        if not AnchorTooltip(rowFrame, row.id) then GameTooltip:AddLine(QualityName(row.id)) end
        PairLine(L.VENDOR_HOUSE, HouseLabel(row.kind) .. "  " .. DIM_HEX .. AgeText(row.age) .. "|r")
        PairLine(L.VENDOR_COL_MIN, ns.Money(row.min) .. "  " .. DIM_HEX .. format(L.VENDOR_OF_VENDOR, Percent(row.ratio)) .. "|r")
        PairLine(L.VENDOR_COL_VENDOR, ns.Money(row.vendor))
        PairLine(L.VENDOR_TT_BELOW, tostring(row.below) .. (row.partial and "+" or ""))
        PairLine(L.VENDOR_TT_AT, tostring(row.at))
        PairLine(format(L.VENDOR_TT_CLOSE, Percent(ns.Market.VENDOR_NEARS[vendorFilters.near])), tostring(row.close))
        PairLine(L.VENDOR_TT_ON_SALE, tostring(row.quantity or "?"))
        if row.below > 0 then
            GameTooltip:AddLine(" ")
            PairLine(L.VENDOR_TT_COST, ns.Money(row.cost))
            PairLine(L.VENDOR_TT_PROFIT, GOOD_HEX .. "+|r" .. ns.Money(row.profit))
            DimLine(L.VENDOR_TT_HOW)
        end
        if row.partial then DimLine(L.VENDOR_TT_PARTIAL) end
        GameTooltip:Show()
    end
end

local function RefreshVendor()
    local page = pages.vendor
    for key, control in pairs(page.filters) do control:SetActive(vendorFilters[key]) end
    local near = ns.Market.VENDOR_NEARS[vendorFilters.near] or 0.1
    local kinds = VendorKinds()
    local rows = ns.Market.VendorDeals(kinds, near)
    local profit, below = 0, 0
    for _, row in ipairs(rows) do
        profit = profit + row.profit
        below = below + row.below
    end
    local ages, scanned = {}, false
    for _, kind in ipairs(kinds) do
        local _, age = ns.Scan.Items(kind)
        if age then scanned = true end
        ages[#ages + 1] = HouseLabel(kind) .. " " .. AgeText(age)
    end
    if scanned then
        page.summary:SetText(format(L.VENDOR_SUMMARY, #rows, below, ns.Money(profit)) .. "   " .. DIM_HEX
            .. table.concat(ages, "  ·  ") .. "|r")
    else
        page.summary:SetText(ACCENT_HEX .. L.VENDOR_NO_SCAN .. "|r")
    end
    page.list:SetData(rows, scanned and L.VENDOR_EMPTY or L.VENDOR_NO_SCAN_LONG)
end

local function BuildCommunityPage()
    local page = CreatePage("community", true)
    local C = ns.Community

    local filterItems = { { key = "all", label = L.COMM_FILTER_ALL } }
    for _, tag in ipairs({ "cap", "hold", "demand", "watch", "sell", "avoid" }) do
        filterItems[#filterItems + 1] = { key = tag, label = L["COMM_TAG_" .. tag:upper()] }
    end
    filterItems[#filterItems + 1] = { key = "tips", label = L.COMM_FILTER_TIPS }
    page.filter = CreateSegmented(page, filterItems, function(key)
        communityFilter = key
        UI.Refresh()
    end)
    page.filter:SetPoint("TOPLEFT", PAD, 0)

    local function Open(row)
        if row.id then SelectItem(row.id) end
    end
    local columns = {
        { title = L.COL_ITEM_NAME, width = 250, sortKey = "name",
            text = function(row)
                if row.id then return IconText(ns.ItemIcon(row.id), QualityName(row.id)) end
                return IconText("Interface\\Icons\\INV_Misc_QuestionMark", row.name)
            end,
            sub = function(row) return DIM_HEX .. row.source .. "|r" end },
        { title = L.COMM_COL_TAG, width = 100, sortKey = "tagOrder", text = function(row) return TagText(row.entry.tag) end },
        { title = L.COMM_COL_LEVEL, width = 120, sortKey = "levelOrder",
            text = function(row) return LevelText(row.entry.level) end },
        { title = L.COMM_COL_THEN, width = 95, justify = "RIGHT", sortKey = "thenPrice",
            text = function(row) return row.thenPrice and ns.Money(row.thenPrice) or (DIM_HEX .. "-|r") end },
        { title = L.COMM_COL_NOW, width = 95, justify = "RIGHT", sortKey = "now",
            text = function(row) return row.now and ns.Money(row.now) or (DIM_HEX .. "-|r") end },
        { title = L.COMM_COL_CHANGE, width = 70, justify = "RIGHT", sortKey = "change",
            text = function(row)
                if not row.change then return DIM_HEX .. "-|r" end
                local color = row.change >= 0.005 and GOOD_HEX or (row.change <= -0.005 and BAD_HEX or DIM_HEX)
                return format("%s%+d%%|r", color, floor(row.change * 100 + (row.change >= 0 and 0.5 or -0.5)))
            end },
        { title = "", width = 120, text = function(row)
            if row.entry.cap then return DIM_HEX .. format(L.COMM_CAP_AT, ns.Money(row.entry.cap)) .. "|r" end
            if not row.id then return DIM_HEX .. L.COMM_NO_ID .. "|r" end
            return ""
        end },
        { title = "", width = 82, button = L.FLIPWHY_BUTTON, onClick = Open },
        { title = "", width = 74, button = L.BUY, onClick = function(row)
            if row.id then
                local name = ns.Market.Name(row.id)
                ns.Buy.OpenItems(name, { { itemID = row.id, qty = 1, name = name, estimate = row.now } })
            end
        end },
    }
    page.list = CreateList(page, columns, LIST_HEIGHT - 26, nil, 42)
    page.list:SetPoint("TOPLEFT", PAD, -LIST_Y)
    page.list.sortKey, page.list.sortAscending = "tagOrder", true
    page.list.onClick = Open
    page.list.onEnter = function(rowFrame, row)
        if not GameTooltip then return end
        if not AnchorTooltip(rowFrame, row.id) then GameTooltip:AddLine(row.id and QualityName(row.id) or row.name) end
        GameTooltip:AddLine(TagText(row.entry.tag) .. "  " .. LevelText(row.entry.level) .. "  " .. DIM_HEX
            .. row.source .. "|r")
        GameTooltip:AddLine(" ")
        GameTooltip:AddLine(C.Text(row.entry), 1, 1, 1, true)
        local checked = C.CheckText(row.entry)
        if checked then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L.COMM_CHECKED, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
            GameTooltip:AddLine(checked, COLOR.dim[1], COLOR.dim[2], COLOR.dim[3], true)
        end
        if row.verdictText then
            local c = row.verdict == "disagrees" and COLOR.bad or (row.verdict == "agrees" and COLOR.good or COLOR.dim)
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L.COMM_TODAY_CHECK, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
            GameTooltip:AddLine(row.verdictText, c[1], c[2], c[3], true)
        end
        if row.thenPrice and row.now then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(format(L.WHY_COMMUNITY_THEN, C.FormatDate(row.entry.date), ns.Money(row.thenPrice),
                ns.Money(row.now)), COLOR.dim[1], COLOR.dim[2], COLOR.dim[3], true)
        end
        if row.id then
            GameTooltip:AddLine(" ")
            GameTooltip:AddLine(L.COMM_TT_CLICK, COLOR.accent[1], COLOR.accent[2], COLOR.accent[3], true)
        end
        GameTooltip:Show()
    end

    -- dates and general advice: plain text, scrolling
    local panel = CreateFrame("Frame", nil, page)
    panel:SetPoint("TOPLEFT", PAD, -LIST_Y)
    panel:SetSize(LIST_WIDTH, LIST_HEIGHT - 26)
    local panelBg = Rounded(panel, "BACKGROUND", COLOR.panel)
    panelBg:SetAllPoints()
    local scroll = CreateFrame("ScrollFrame", nil, panel)
    scroll:SetPoint("TOPLEFT", 22, -18)
    scroll:SetPoint("BOTTOMRIGHT", -22, 18)
    local body = CreateFrame("Frame", nil, scroll)
    body:SetSize(LIST_WIDTH - 44, 10)
    scroll:SetScrollChild(body)
    scroll:EnableMouseWheel(true)
    scroll:SetScript("OnMouseWheel", function(self, delta)
        local range = max(0, (body:GetHeight() or 0) - (self:GetHeight() or 0))
        self:SetVerticalScroll(max(0, min(range, (self:GetVerticalScroll() or 0) - delta * 40)))
    end)
    panel.body, panel.scroll, panel.lines = body, scroll, {}
    panel:Hide()
    page.panel = panel

    page.footnote = Text(page, "Small")
    page.footnote:SetPoint("TOPLEFT", PAD, -(LIST_Y + LIST_HEIGHT - 18))
    page.footnote:SetWidth(LIST_WIDTH)
end

local function FillCommunityPanel(panel)
    local C = ns.Community
    local used, y = 0, 0
    local width = LIST_WIDTH - 44
    local function Line(text, font, gapAfter, x)
        used = used + 1
        local line = panel.lines[used]
        if not line then
            line = Text(panel.body, font)
            line:SetWordWrap(true)
            line:SetJustifyV("TOP")
            line:SetSpacing(3)
            panel.lines[used] = line
        end
        line:SetFontObject(FONT[font] or font)
        line:SetWidth(width - (x or 0))
        line:SetText(text)
        line:ClearAllPoints()
        line:SetPoint("TOPLEFT", x or 0, -y)
        line:Show()
        y = y + (line:GetStringHeight() or 14) + (gapAfter or 6)
    end
    for _, item in ipairs(C.Upcoming()) do
        local event = item.event
        Line(ACCENT_HEX .. C.FormatDate(event.date) .. "|r  " .. DIM_HEX .. DaysText(item.days) .. "  ·  "
            .. C.Source(event) .. "|r  " .. LevelText(event.level), "Small", 3)
        Line(C.Text(event), "Body", C.CheckText(event) and 3 or 14)
        if C.CheckText(event) then Line(DIM_HEX .. C.CheckText(event) .. "|r", "Small", 14) end
    end
    for _, tip in ipairs(C.TIPS) do
        Line(TagText("tip") .. "  " .. DIM_HEX .. C.Source(tip) .. "|r  " .. LevelText(tip.level), "Small", 3)
        Line(C.Text(tip), "Body", C.CheckText(tip) and 3 or 14)
        if C.CheckText(tip) then Line(DIM_HEX .. C.CheckText(tip) .. "|r", "Small", 14) end
    end
    for index = used + 1, #panel.lines do panel.lines[index]:Hide() end
    panel.body:SetHeight(max(10, y))
end

RefreshCommunity = function()
    local page = pages.community
    local C = ns.Community
    page.filter:SetActive(communityFilter)

    local next_ = C.Upcoming()[1]
    if next_ then
        page.summary:SetText(format(L.COMM_NEXT, C.FormatDate(next_.event.date), DaysText(next_.days),
            DIM_HEX .. C.Text(next_.event) .. "|r"))
    else
        page.summary:SetText("")
    end
    page.footnote:SetText(DIM_HEX .. format(L.COMM_DISCLAIMER, C.FormatDate(C.COLLECTED)) .. "|r")

    if communityFilter == "tips" then
        page.list:Hide()
        page.panel:Show()
        FillCommunityPanel(page.panel)
        return
    end
    page.panel:Hide()
    page.list:Show()

    local rows = {}
    for _, entry in ipairs(C.ENTRIES) do
        if communityFilter == "all" or entry.tag == communityFilter then
            local row = { entry = entry, id = entry.id, tagOrder = (TAG_ORDER[entry.tag] or 9) * 1000,
                levelOrder = LEVEL_ORDER[entry.level] or 9,
                source = format(L.WHY_COMMUNITY_SOURCE, C.Source(entry), C.FormatDate(entry.date)),
                thenPrice = entry.price }
            row.name = entry.id and ns.Market.Name(entry.id) or entry.name
            if entry.id and ns.HasPrices() then
                row.now = ns.Price(entry.id, "dbmarket") or ns.Price(entry.id, "dbminbuyout")
            end
            if row.now and row.thenPrice and row.thenPrice > 0 then row.change = row.now / row.thenPrice - 1 end
            if entry.id and ns.HasPrices() then
                row.verdict, row.verdictText = C.PriceCheck(entry, { minBuyout = ns.Price(entry.id, "dbminbuyout"),
                    market = ns.Price(entry.id, "dbmarket"), historical = ns.Price(entry.id, "dbhistorical") })
            end
            rows[#rows + 1] = row
        end
    end
    page.list:SetData(rows, L.COMM_EMPTY)
end

------------------------------------------------------------------------
-- Settings page
------------------------------------------------------------------------
local function CreateSourceBox(page, label, dbKey, y)
    local title = Text(page, "Body")
    title:SetPoint("TOPLEFT", PAD, y)
    title:SetText(label)

    local box = CreateFrame("EditBox", nil, page)
    box:SetSize(420, 26)
    box:SetPoint("TOPLEFT", PAD, y - 20)
    box:SetAutoFocus(false)
    box:SetFontObject("ChatFontNormal")
    box:SetTextInsets(10, 10, 0, 0)
    box:SetMaxLetters(200)
    local background = Rounded(box, "BACKGROUND", COLOR.panel, 0, true)
    background:SetAllPoints()
    AddBorder(box, { 1, 1, 1, 0.14 }, true)

    box.status = Text(page, "Body")
    box.status:SetPoint("LEFT", box, "RIGHT", 12, 0)
    box.status:SetWidth(LIST_WIDTH - 440)

    local function ShowStatus(saved)
        local ok, err = ns.ValidateSource(box:GetText())
        if ok then
            box.status:SetText(GOOD_HEX .. (saved and L.SET_SAVED or L.SET_VALID) .. "|r")
        else
            box.status:SetText(BAD_HEX .. format(L.SET_INVALID, err or "") .. "|r")
        end
        return ok
    end

    local function Commit()
        local value = (box:GetText() or ""):gsub("^%s+", ""):gsub("%s+$", "")
        box:SetText(value)
        if ShowStatus(true) then
            ns.db[dbKey] = value
            UI.Refresh()
        end
    end

    box:SetScript("OnEnterPressed", function(self)
        Commit()
        self:ClearFocus()
    end)
    box:SetScript("OnEscapePressed", function(self)
        self:SetText(ns.db[dbKey])
        self:ClearFocus()
        ShowStatus(false)
    end)
    box:SetScript("OnEditFocusLost", function(self)
        if self:GetText() ~= ns.db[dbKey] then Commit() end
    end)
    function box:Sync()
        self:SetText(ns.db[dbKey])
        if ns.HasTSM() then ShowStatus(false) else self.status:SetText("") end
    end
    return box
end

local function BuildSettingsPage()
    local page = CreatePage("settings", false)

    local function Heading(text, y)
        local heading = Text(page, "Strong")
        heading:SetPoint("TOPLEFT", PAD, y)
        heading:SetText(text)
        heading:SetTextColor(COLOR.accent[1], COLOR.accent[2], COLOR.accent[3])
        local rule = Fill(page, "ARTWORK", COLOR.line)
        rule:SetPoint("TOPLEFT", PAD, y - 20)
        rule:SetSize(LIST_WIDTH, 1)
    end

    local function Paragraph(text, y)
        local paragraph = Text(page, "Small")
        paragraph:SetPoint("TOPLEFT", PAD, y)
        paragraph:SetWidth(LIST_WIDTH)
        paragraph:SetWordWrap(true)
        paragraph:SetJustifyV("TOP")
        paragraph:SetSpacing(4)
        paragraph:SetText(text)
        return paragraph
    end

    Heading(L.SET_SOURCES, -2)
    page.listingBox = CreateSourceBox(page, L.SET_LISTING, "sourceListing", -36)
    page.materialBox = CreateSourceBox(page, L.SET_MATERIAL, "sourceMaterial", -94)
    Paragraph(L.SET_SOURCE_HELP, -150)

    Heading(L.SET_OPTIONS, -186)
    page.ownedFree = CreateCheck(page, L.SET_OWNED_FREE,
        function() return ns.db.ownedFree end,
        function(value) ns.db.ownedFree = value; UI.Refresh() end)
    page.ownedFree:SetPoint("TOPLEFT", PAD, -218)
    page.routeAuto = CreateCheck(page, L.SET_ROUTE_AUTO,
        function() return ns.db.routeAutoUpdate end,
        function(value) ns.db.routeAutoUpdate = value end)
    page.routeAuto:SetPoint("LEFT", page.ownedFree, "RIGHT", 28, 0)
    page.mapPins = CreateCheck(page, L.SET_MAP_PINS,
        function() return ns.db.mapPins end,
        function(value) ns.db.mapPins = value; ns.Map.Refresh() end)
    page.mapPins:SetPoint("TOPLEFT", PAD, -246)
    page.minimap = CreateCheck(page, L.SET_MINIMAP,
        function() return not ns.db.minimap.hide end,
        function(value) ns.db.minimap.hide = not value; ns.MinimapButton.Update() end)
    page.minimap:SetPoint("LEFT", page.mapPins, "RIGHT", 28, 0)
    page.autoScan = CreateCheck(page, L.SET_AUTOSCAN,
        function() return ns.db.autoScan end,
        function(value) ns.db.autoScan = value end)
    page.autoScan:SetPoint("TOPLEFT", PAD, -274)
    local houseLabel = Text(page, "Body")
    houseLabel:SetPoint("LEFT", page.autoScan, "RIGHT", 28, 0)
    houseLabel:SetText(L.SET_PRICE_HOUSE)
    page.priceHouse = CreateSegmented(page, {
        { key = "faction", label = L.SET_HOUSE_FACTION },
        { key = "neutral", label = L.SET_HOUSE_NEUTRAL },
        { key = "best", label = L.SET_HOUSE_BEST },
    }, function(key)
        ns.db.priceHouse = key
        UI.Refresh()
    end)
    page.priceHouse:SetPoint("LEFT", houseLabel, "RIGHT", 10, 0)

    local languageLabel = Text(page, "Body")
    languageLabel:SetPoint("TOPLEFT", PAD, -312)
    languageLabel:SetText(L.SET_LANGUAGE)

    local function LanguageName(code)
        return code == "auto" and L.LANG_AUTO or ns.LanguageNames[code] or code
    end
    page.language = CreateButton(page, LanguageName(ns.db.language), 130, function(self)
        local nextIndex = 1
        for index, code in ipairs(ns.Languages) do
            if code == ns.db.language then nextIndex = index % #ns.Languages + 1 end
        end
        ns.db.language = ns.Languages[nextIndex]
        self.label:SetText(LanguageName(ns.db.language))
        page.reloadNote:Show()
    end)
    page.language:SetPoint("LEFT", languageLabel, "RIGHT", 12, 0)
    page.reloadNote = Text(page, "Body")
    page.reloadNote:SetPoint("LEFT", page.language, "RIGHT", 12, 0)
    page.reloadNote:SetText(ACCENT_HEX .. L.SET_RELOAD .. "|r")
    page.reloadNote:Hide()

    Heading(L.SET_ABOUT, -352)
    Paragraph(L.SET_ABOUT_TEXT, -384)
    Paragraph(L.SET_DATA_NOTE, -436)

    local version = Text(page, "Small")
    version:SetPoint("BOTTOMLEFT", PAD, 14)
    version:SetText(L.TITLE .. " " .. ns.version)

    function page:Sync()
        self.listingBox:Sync()
        self.materialBox:Sync()
        self.ownedFree:Sync()
        self.mapPins:Sync()
        self.minimap:Sync()
        self.autoScan:Sync()
        self.routeAuto:Sync()
        self.priceHouse:SetActive(ns.db.priceHouse)
    end
end

------------------------------------------------------------------------
-- Frame
------------------------------------------------------------------------
local function Build()
    frame = CreateFrame("Frame", "AddonDeLaGrasaFrame", UIParent)
    frame:SetSize(WIDTH, HEIGHT)
    frame:SetFrameStrata("HIGH")
    frame:SetToplevel(true)
    frame:SetClampedToScreen(true)
    frame:EnableMouse(true)
    frame:SetMovable(true)
    frame:Hide()

    local position = ns.db.position
    if type(position) == "table" and position.point then
        frame:SetPoint(position.point, UIParent, position.relativePoint or position.point, position.x or 0, position.y or 0)
    else
        frame:SetPoint("CENTER")
    end

    AddShadow(frame)
    local background = Rounded(frame, "BACKGROUND", COLOR.bg)
    background:SetAllPoints()
    AddBorder(frame, { 1, 1, 1, 0.08 })

    -- title bar (drag handle): one surface with the window, a hairline under it
    local titleBar = CreateFrame("Frame", nil, frame)
    titleBar:SetPoint("TOPLEFT", 1, -1)
    titleBar:SetPoint("TOPRIGHT", -1, -1)
    titleBar:SetHeight(TITLE_HEIGHT)
    titleBar:EnableMouse(true)
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function() frame:StartMoving() end)
    titleBar:SetScript("OnDragStop", function()
        frame:StopMovingOrSizing()
        local point, _, relativePoint, x, y = frame:GetPoint(1)
        ns.db.position = { point = point, relativePoint = relativePoint, x = x, y = y }
    end)
    local titleLine = Fill(titleBar, "ARTWORK", COLOR.line)
    titleLine:SetPoint("BOTTOMLEFT")
    titleLine:SetPoint("BOTTOMRIGHT")
    titleLine:SetHeight(1)

    local icon = titleBar:CreateTexture(nil, "ARTWORK")
    icon:SetSize(22, 22)
    icon:SetPoint("LEFT", 16, 0)
    icon:SetTexture("Interface\\Icons\\INV_Crate_01")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    local iconMask = titleBar.CreateMaskTexture and titleBar:CreateMaskTexture()
    if iconMask then
        iconMask:SetTexture(MEDIA .. "round_s", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
        iconMask:SetAllPoints(icon)
        icon:AddMaskTexture(iconMask)
    end

    local title = Text(titleBar, "Title")
    title:SetPoint("LEFT", icon, "RIGHT", 10, 0)
    title:SetText(L.TITLE)
    title:SetTextColor(1, 1, 1)

    local close = CreateIconButton(titleBar, "close", 26, function() frame:Hide() end)
    close:SetPoint("RIGHT", -10, 0)
    close.isClose = true

    -- Refresh gives feedback: for a moment the button turns green with a tick and says
    -- "Updated", and a note to its left keeps the time of the last refresh, so a click that
    -- changes nothing on screen still visibly did something.
    local refresh, refreshNote
    local refreshToken = 0
    local function RefreshClicked()
        UI.Refresh()
        refreshToken = refreshToken + 1
        local token = refreshToken
        refresh.label:SetText(L.REFRESH_DONE)
        refresh.label:SetTextColor(COLOR.good[1], COLOR.good[2], COLOR.good[3])
        SetBorderColor(refresh.border, { COLOR.good[1], COLOR.good[2], COLOR.good[3], 0.6 })
        refresh.tick:Show()
        refreshNote:SetText(format(L.REFRESH_AT, date("%H:%M:%S")))
        C_Timer.After(2, function()
            if token ~= refreshToken then return end -- clicked again meanwhile
            refresh.label:SetText(L.REFRESH)
            refresh.label:SetTextColor(COLOR.text[1], COLOR.text[2], COLOR.text[3])
            SetBorderColor(refresh.border, COLOR.border)
            refresh.tick:Hide()
        end)
    end
    refresh = CreateButton(titleBar, L.REFRESH, 90, RefreshClicked)
    refresh.tick = Shape(refresh, "check", "OVERLAY", COLOR.good)
    refresh.tick:SetSize(12, 12)
    refresh.tick:SetPoint("RIGHT", refresh.label, "LEFT", -4, 0)
    refresh.tick:Hide()
    -- wide enough for both labels and the tick, so the button does not jump
    refresh.label:SetText(L.REFRESH_DONE)
    local doneWidth = (refresh.label:GetStringWidth() or 60) + 16
    refresh.label:SetText(L.REFRESH)
    refresh:SetWidth(max(40, max(doneWidth, refresh.label:GetStringWidth() or 60) + 26))
    refresh:SetPoint("RIGHT", close, "LEFT", -8, 0)
    refreshNote = Text(titleBar, "Small", "RIGHT")
    refreshNote:SetPoint("RIGHT", refresh, "LEFT", -10, 0)

    -- navigation rail
    local rail = CreateFrame("Frame", nil, frame)
    rail:SetPoint("TOPLEFT", 1, -(TITLE_HEIGHT + 1))
    rail:SetPoint("BOTTOMLEFT", 1, 1)
    rail:SetWidth(RAIL_WIDTH - 1)
    local railLine = Fill(rail, "ARTWORK", COLOR.line)
    railLine:SetPoint("TOPRIGHT")
    railLine:SetPoint("BOTTOMRIGHT")
    railLine:SetWidth(1)
    for index, section in ipairs(SECTIONS) do
        local nav = CreateFrame("Button", nil, rail)
        nav:SetSize(RAIL_WIDTH - 17, 60)
        nav:SetPoint("TOP", -1, -(10 + (index - 1) * 66))
        nav.bg = Rounded(nav, "BACKGROUND", COLOR.raised)
        nav.bg:SetAllPoints()
        nav.bg:Hide()
        nav.pill = Rounded(nav, "ARTWORK", COLOR.accent, 0, true)
        nav.pill:SetSize(3, 22)
        nav.pill:SetPoint("LEFT", -6, 0)
        nav.icon = nav:CreateTexture(nil, "ARTWORK")
        nav.icon:SetSize(26, 26)
        nav.icon:SetPoint("TOP", 0, -9)
        nav.icon:SetTexture(section.icon)
        nav.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
        nav.label = Text(nav, "Small", "CENTER")
        nav.label:SetPoint("BOTTOM", 0, 7)
        nav.label:SetWidth(RAIL_WIDTH - 19)
        nav.label:SetText(ns.Text(section.label .. "_SHORT") or L[section.label])
        function nav:SetActive(active)
            self.active = active
            if active then
                self.bg:Show()
                self.pill:Show()
                self.icon:SetDesaturated(false)
                self.icon:SetAlpha(1)
                self.label:SetTextColor(1, 1, 1)
            else
                self.bg:Hide()
                self.pill:Hide()
                self.icon:SetDesaturated(true)
                self.icon:SetAlpha(0.7)
                self.label:SetTextColor(COLOR.dim[1], COLOR.dim[2], COLOR.dim[3])
            end
        end
        nav:SetScript("OnEnter", function(self)
            if not self.active then
                self.icon:SetDesaturated(false)
                self.label:SetTextColor(COLOR.text[1], COLOR.text[2], COLOR.text[3])
            end
        end)
        nav:SetScript("OnLeave", function(self) self:SetActive(self.active) end)
        nav:SetScript("OnClick", function()
            Click()
            SelectTab(lastPage[section.key])
        end)
        nav:SetActive(false)
        tabButtons[section.key] = nav
    end

    -- page header: title, subtitle and the section's tabs
    frame.pageTitle = Text(frame, "Big")
    frame.pageTitle:SetPoint("TOPLEFT", RAIL_WIDTH + PAD, -(TITLE_HEIGHT + 12))
    frame.pageSubtitle = Text(frame, "Small")
    frame.pageSubtitle:SetPoint("TOPLEFT", frame.pageTitle, "BOTTOMLEFT", 0, -5)
    frame.pageSubtitle:SetWidth(560)
    for _, section in ipairs(SECTIONS) do
        if #section.pages > 1 then
            local items = {}
            for _, key in ipairs(section.pages) do items[#items + 1] = { key = key, label = L[TAB_LABEL[key]] } end
            local control = CreateSegmented(frame, items, function(key) SelectTab(key) end)
            control:SetPoint("TOPRIGHT", -PAD, -(TITLE_HEIGHT + 16))
            control:Hide()
            segmented[section.key] = control
        end
    end

    -- footer: status on a hairline
    local footer = CreateFrame("Frame", nil, frame)
    footer:SetPoint("BOTTOMLEFT", RAIL_WIDTH, 1)
    footer:SetPoint("BOTTOMRIGHT", -1, 1)
    footer:SetHeight(FOOTER_HEIGHT)
    local footerLine = Fill(footer, "ARTWORK", COLOR.line)
    footerLine:SetPoint("TOPLEFT")
    footerLine:SetPoint("TOPRIGHT")
    footerLine:SetHeight(1)
    frame.statusDot = Shape(footer, "circle", "ARTWORK", COLOR.good)
    frame.statusDot:SetSize(7, 7)
    frame.statusDot:SetPoint("LEFT", PAD, 0)
    frame.status = Text(footer, "Small")
    frame.status:SetPoint("LEFT", frame.statusDot, "RIGHT", 7, 0)
    -- read the open Auction House now (only while it is open and outside the 15-minute wait)
    frame.scanButton = CreateButton(footer, L.SCAN_BUTTON, 90, function()
        if ns.Scan.Request() then UI.Refresh() end
    end)
    frame.scanButton:FitToText(24)
    frame.scanButton:SetHeight(20)
    frame.scanButton:SetPoint("LEFT", frame.status, "RIGHT", 12, 0)
    frame.scanButton:Hide()
    frame.selection = Text(footer, "Small", "RIGHT")
    frame.selection:SetPoint("RIGHT", -PAD, 0)

    BuildCratesPage()
    BuildWritsPage()
    BuildRoutePage()
    BuildPlanPage()
    BuildProfPage()
    BuildMarketPage()
    BuildFlipsPage()
    BuildVendorPage()
    BuildCommunityPage()
    BuildSettingsPage()

    frame:SetScript("OnShow", function()
        ns.RequestItemData()
        UI.Refresh()
    end)
    frame:SetScript("OnHide", function() ns.Buy.Close() end)

    if UISpecialFrames then
        tinsert(UISpecialFrames, "AddonDeLaGrasaFrame") -- close with Escape
    end
end

------------------------------------------------------------------------
-- Refresh
------------------------------------------------------------------------
local function FirstPriced(rows, key)
    local best
    for _, row in ipairs(rows) do
        if row[key] and not row.done and (not best or row[key] < best[key]) then best = row end
    end
    return best
end

local function RefreshCrates()
    local page = pages.crates
    page.onlyAvailable:Sync()
    local rows = ns.AnalyzeCrates()
    local best = FirstPriced(rows, "total")
    local summary
    if best then
        summary = format(L.BEST_CRATE, ACCENT_HEX .. ShortCrateName(best.name) .. "|r", ns.Money(best.total))
        local cheapest = FirstPriced(rows, "ahPrice")
        if cheapest then
            summary = summary .. "        " .. DIM_HEX .. format(L.CHEAPEST_EMPTY,
                "|r" .. ShortCrateName(cheapest.name) .. DIM_HEX, "|r" .. ns.Money(cheapest.ahPrice))
        end
    else
        summary = DIM_HEX .. L.BEST_NONE .. "|r"
    end
    page.summary:SetText(summary)
    page.list:SetData(rows, ns.HasPrices() and L.BEST_NONE or L.NO_PRICES)
end

local function RefreshWrits()
    local page = pages.writs
    page.onlyAvailable:Sync()
    page.hideDone:Sync()
    for _, chip in ipairs(page.tierChips) do
        chip:SetActive((writTier or 0) == chip.tier)
    end
    local rows = ns.AnalyzeWrits(writTier)
    for _, row in ipairs(rows) do row.faded = row.done end
    local best = FirstPriced(rows, "perRep")
    if best then
        page.summary:SetText(format(L.BEST_WRIT, ACCENT_HEX .. best.name .. "|r",
            ns.Money(best.total), ns.Money(best.perRep)))
    else
        page.summary:SetText(DIM_HEX .. L.BEST_NONE .. "|r")
    end
    page.list:SetData(rows, ns.HasPrices() and L.BEST_NONE or L.NO_PRICES)
end

local function RefreshRoute(rows)
    local page = pages.route
    -- the route is recomputed from the player's current position on every refresh
    local route = ns.Route.Compute()
    for _, row in ipairs(rows) do
        row.stop = route.byWrit[row.id]
        row.order = row.stop and row.stop.order or nil
    end
    page.list:SetData(rows, L.SEL_NONE)
    if #route.stops > 0 then
        local side = (UnitFactionGroup and UnitFactionGroup("player") == "Horde") and (FACTION_HORDE or "Horde")
            or (FACTION_ALLIANCE or "Alliance")
        local text = format(L.ROUTE_SUMMARY, #route.stops, ns.Route.FormatTime(route.seconds), route.flightCount,
            side, #route.ports)
        if not route.start then text = text .. "  " .. DIM_HEX .. L.ROUTE_NO_START .. "|r" end
        if route.flightCount == 0 then text = text .. "  " .. DIM_HEX .. L.ROUTE_NO_FLIGHTS .. "|r" end
        page.summary:SetText(text)
    else
        page.summary:SetText(DIM_HEX .. L.SEL_NONE .. "|r")
    end
    page.map:Refresh()
end

local function UpdateScanButton()
    local button = frame and frame.scanButton
    if not button then return end
    local state = ns.Scan.state
    if not state.open or state.reading or state.pending then
        button:Hide()
        return
    end
    local wait = ns.Scan.Cooldown()
    if wait > 0 then
        button.label:SetText(format(L.SCAN_WAIT, ns.Route.FormatTime(wait)))
        button:SetAlpha(0.5)
    else
        button.label:SetText(L.SCAN_BUTTON .. " (" .. ns.Scan.HouseName(state.kind) .. ")")
        button:SetAlpha(1)
    end
    button:FitToText(24)
    button:Show()
end

--- Redraws the visible lists only, for item names that just arrived: a row still showing
-- "item:ID" gets its name now. Nothing is planned or priced again.
local function Redraw()
    for _, list in ipairs(UI.lists or {}) do
        if list:IsVisible() then
            for _, item in ipairs(list.data) do
                if type(item) == "table" and type(item.name) == "string" and item.name:find("^item:") then
                    if item.recipe and ns.Prof then
                        item.name = ns.Prof.RecipeName(item.recipe)
                    elseif type(item.id) == "number" then
                        item.name = ns.ItemName(item.id)
                    end
                end
            end
            list:Update()
        end
    end
end

--- True on the pages that depend on the quest log (the writs of the Commerce section).
function UI.UsesQuests()
    return PAGE_SECTION[currentTab] == "aca"
end

--- Refreshes the window. light: only redraw what is shown (item names arrived, or the quest log
-- changed on a page that does not use it), instead of planning and pricing everything again.
function UI.Refresh(light)
    if not frame or not frame:IsShown() then return end
    if not light then ns.WipePrices() end

    -- where prices come from: the add-on's own scans of each house, and TSM as a backup
    local Scan = ns.Scan
    local scans = format(L.SCAN_STATUS, Scan.HouseName("faction"), UI.AgeText(Scan.Age("faction")),
        Scan.HouseName("neutral"), UI.AgeText(Scan.Age("neutral")))
    if ns.HasTSM() then scans = scans .. "   " .. DIM_HEX .. L.SCAN_TSM .. "|r" end
    if Scan.state.reading then
        scans = scans .. "   " .. ACCENT_HEX .. format(L.SCAN_READING,
            floor(Scan.state.progress / max(1, Scan.state.total) * 100)) .. "|r"
    end
    if ns.HasPrices() then
        frame.statusDot:SetVertexColor(COLOR.good[1], COLOR.good[2], COLOR.good[3], 1)
        frame.status:SetText(scans)
    else
        frame.statusDot:SetVertexColor(COLOR.bad[1], COLOR.bad[2], COLOR.bad[3], 1)
        frame.status:SetText(L.NO_PRICES)
    end
    UpdateScanButton()
    if PAGE_SECTION[currentTab] == "aca" then
        frame.pageSubtitle:SetText(ns.FactionName() .. "  ·  " .. (ns.Text("PAGE_" .. currentTab:upper() .. "_SUB") or ""))
    end
    if light then
        if currentTab == "market" then UI.MarketIndexNote() end
        Redraw()
        ns.Buy.Refresh()
        return
    end

    -- the writ selection only matters on the Commerce pages
    local routeRows, totals
    if PAGE_SECTION[currentTab] == "aca" then routeRows, totals = ns.AnalyzeRoute() end
    if totals and totals.count > 0 then
        local cost = ns.Money(totals.cost)
        if not totals.complete then cost = cost .. DIM_HEX .. "+|r" end
        frame.selection:SetText(format(L.SEL_SUMMARY, totals.count, cost, totals.rep))
    else
        frame.selection:SetText("")
    end

    if currentTab == "crates" then
        RefreshCrates()
    elseif currentTab == "writs" then
        RefreshWrits()
    elseif currentTab == "route" then
        RefreshRoute(routeRows)
    elseif currentTab == "plan" then
        RefreshPlan()
    elseif currentTab == "prof" then
        RefreshProf()
    elseif currentTab == "market" then
        RefreshMarket()
    elseif currentTab == "flips" then
        RefreshFlips()
    elseif currentTab == "vendor" then
        RefreshVendor()
    elseif currentTab == "community" then
        RefreshCommunity()
    elseif currentTab == "settings" then
        pages.settings:Sync()
    end
    ns.Map.Refresh()
    ns.Buy.Refresh()
end

function UI.GetFrame()
    return frame
end

function UI.IsShown()
    return frame and frame:IsShown() and true or false
end

function UI.Toggle()
    if not frame then
        Build()
        SelectTab(currentTab)
    end
    if frame:IsShown() then
        frame:Hide()
    else
        frame:Show()
    end
end
