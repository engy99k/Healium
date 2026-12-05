local MiniMapTexture = "Interface/Icons/Spell_Holy_LayOnHands"  -- Holy Light
local fallbackButton

local function GetLibDBIcon()
  if not LibStub then return nil end
  local ldb = LibStub("LibDataBroker-1.1", true)
  local icon = LibStub("LibDBIcon-1.0", true)
  if ldb and icon then
    return icon, ldb
  end
  return nil
end

local function EnsureMinimapDB()
  if type(Healium.MinimapIcon) ~= "table" then
    Healium.MinimapIcon = {}
  end
  Healium.MinimapIcon.hide = not Healium.ShowMinimapButton
  return Healium.MinimapIcon
end

local function OnMinimapButtonClick(frame, mouseButton)
  if mouseButton == "RightButton" then
    return
  end

  if IsShiftKeyDown() then
    Healium_ToggleAllFrames()
  else
    Lib_ToggleDropDownMenu(1, nil, HealiumMenu, frame, 0, 0)
  end
end

local function OnMinimapButtonTooltipShow(tooltip, isLibDBIcon)
  if not tooltip or not tooltip.AddLine then return end
  tooltip:AddLine(Healium_AddonColor .. Healium_AddonName .. "|r")
  tooltip:AddLine("|cFF55FF55Left Mouse |cFFFFFFFF" .. Healium_AddonName .. " Menu")
  if isLibDBIcon then
    tooltip:AddLine("|cFF55FF55Left Mouse Drag |cFFFFFFFFMove Button")
  else
    tooltip:AddLine("|cFF55FF55Right Mouse Drag |cFFFFFFFFMove Button")
  end
  tooltip:AddLine("|cFF55FF55Shift & Left Mouse |cFFFFFFFFToggle Frames")
end

local function TryRegisterLibDBIcon()
  local icon, ldb = GetLibDBIcon()
  if not icon then return false end

  local db = EnsureMinimapDB()
  if not icon:IsRegistered(Healium_AddonName) then
    local dataObject = ldb:GetDataObjectByName(Healium_AddonName)
    if not dataObject then
      dataObject = ldb:NewDataObject(Healium_AddonName, {
        type = "launcher",
        text = Healium_AddonName,
        icon = MiniMapTexture,
        -- Classic's version of this icon is already tightly framed; unlike Retail,
        -- cropping its edges makes the artwork appear overly zoomed.
        iconCoords = { 0, 1, 0, 1 },
        OnClick = OnMinimapButtonClick,
        OnTooltipShow = function(tooltip)
          OnMinimapButtonTooltipShow(tooltip, true)
        end,
      })
    end
    icon:Register(Healium_AddonName, dataObject, db)
  else
    icon:Refresh(Healium_AddonName, db)
  end

  if fallbackButton then
    fallbackButton:Hide()
    fallbackButton:SetParent(nil)
    fallbackButton = nil
  end

  Healium_MMButton = icon:GetMinimapButton(Healium_AddonName)
  if HealiumMenu and Healium_MMButton then
    HealiumMenu:SetParent(Healium_MMButton)
    HealiumMenu:ClearAllPoints()
    HealiumMenu:SetPoint("TOP", Healium_MMButton, "BOTTOM")
  end

  return true
end

local function CreateFallbackMiniMapButton()
  local button = CreateFrame("Button", "HealiumMiniMap", Minimap)
  button:SetFrameStrata("MEDIUM") -- needed or else appears underneath
  button:SetSize(31, 31)

  button.icon = button:CreateTexture(nil, "BACKGROUND")
  button.icon:SetPoint("CENTER", button, "CENTER")
  button.icon:SetSize(20, 20)
  -- Classic's version of this icon is already tightly framed; unlike Retail,
  -- cropping its edges makes the artwork appear overly zoomed.
  button.icon:SetTexCoord(0, 1, 0, 1)
  local iconMask = button:CreateMaskTexture()
  iconMask:SetTexture("Interface/CharacterFrame/TempPortraitAlphaMask")
  iconMask:SetAllPoints(button.icon)
  button.icon:AddMaskTexture(iconMask)
  button.icon:SetTexture(MiniMapTexture)

  button.overlay = button:CreateTexture(nil, "OVERLAY")
  button.overlay:SetTexture("Interface/Minimap/MiniMap-TrackingBorder")
  button.overlay:SetSize(53, 53)
  button.overlay:SetPoint("TOPLEFT", button, "TOPLEFT")

  button:SetHighlightTexture("Interface/Minimap/UI-Minimap-ZoomButton-Highlight")
  button:SetPushedTexture("Interface/Buttons/UI-Quickslot-Depress")

  button:EnableMouse(true)
  button:RegisterForDrag("RightButton")
  button:RegisterForClicks("AnyUp")
  button:SetMovable(true)

  button:SetPoint("TOPLEFT", Minimap, "TOPLEFT", 62 - (80 * cos(5)), (80 * sin(5)) - 62)

  button:SetScript("OnEnter", function(frame)
    GameTooltip:SetOwner(frame, "ANCHOR_LEFT")
    OnMinimapButtonTooltipShow(GameTooltip, false)
    GameTooltip:Show()
  end)

  button:SetScript("OnLeave", function()
    GameTooltip:Hide()
  end)

  button:SetScript("OnDragStart", function(frame)
    frame:StartMoving()
  end)
  button:SetScript("OnDragStop", function(frame)
    frame:StopMovingOrSizing()
  end)
  button:SetScript("OnClick", OnMinimapButtonClick)

  fallbackButton = button
  Healium_MMButton = button
end

function Healium_CreateMiniMapButton()
  if TryRegisterLibDBIcon() then
    return
  end

  if not fallbackButton then
    CreateFallbackMiniMapButton()
  end
end

function Healium_UpdateMinimapButtonVisibility()
  local db = EnsureMinimapDB()
  local icon = GetLibDBIcon()
  if icon and icon:IsRegistered(Healium_AddonName) then
    icon:Refresh(Healium_AddonName, db)
    if Healium.ShowMinimapButton then
      icon:Show(Healium_AddonName)
    else
      icon:Hide(Healium_AddonName)
    end
    Healium_MMButton = icon:GetMinimapButton(Healium_AddonName)
    return
  end

  if Healium_MMButton then
    if Healium.ShowMinimapButton then
      Healium_MMButton:Show()
    else
      Healium_MMButton:Hide()
    end
  end
end
