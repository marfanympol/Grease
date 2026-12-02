-- Addon de la grasa - minimap button (click to open, drag to move around the rim)
local ADDON, ns = ...
local L = ns.L

local MinimapButton = {}
ns.MinimapButton = MinimapButton

local cos, sin, rad, deg, atan2 = math.cos, math.sin, math.rad, math.deg, math.atan2
local button

local function Place()
    if not button or not Minimap then return end
    local angle = rad(ns.db.minimap.angle or 215)
    local radius = ((Minimap:GetWidth() or 140) / 2) + 6
    button:ClearAllPoints()
    button:SetPoint("CENTER", Minimap, "CENTER", cos(angle) * radius, sin(angle) * radius)
end

local function FollowCursor()
    local centerX, centerY = Minimap:GetCenter()
    local scale = Minimap:GetEffectiveScale()
    if not centerX or not centerY or not scale or scale <= 0 then return end
    local cursorX, cursorY = GetCursorPosition()
    ns.db.minimap.angle = deg(atan2(cursorY / scale - centerY, cursorX / scale - centerX)) % 360
    Place()
end

function MinimapButton.Update()
    if not button then return end
    if ns.db.minimap.hide then
        button:Hide()
    else
        Place()
        button:Show()
    end
end

function MinimapButton.Init()
    if button or not Minimap or not ns.db then return end
    button = CreateFrame("Button", "AddonDeLaGrasaMinimapButton", Minimap)
    button:SetSize(31, 31)
    button:SetFrameStrata("MEDIUM")
    button:SetFrameLevel(8)
    button:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local background = button:CreateTexture(nil, "BACKGROUND")
    background:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    background:SetSize(20, 20)
    background:SetPoint("TOPLEFT", 7, -5)

    local icon = button:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\Icons\\INV_Crate_01")
    icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
    icon:SetSize(17, 17)
    icon:SetPoint("TOPLEFT", 7, -6)

    local border = button:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")

    button:SetScript("OnClick", function()
        ns.UI.Toggle()
    end)
    button:SetScript("OnDragStart", function(self)
        if GameTooltip then GameTooltip:Hide() end
        self:SetScript("OnUpdate", FollowCursor)
    end)
    button:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    button:SetScript("OnEnter", function(self)
        if not GameTooltip then return end
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine(L.TITLE, 0.95, 0.76, 0.31)
        GameTooltip:AddLine(L.MM_CLICK, 1, 1, 1)
        GameTooltip:AddLine(L.MM_DRAG, 0.75, 0.78, 0.83)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave", function()
        if GameTooltip then GameTooltip:Hide() end
    end)

    MinimapButton.Update()
end
