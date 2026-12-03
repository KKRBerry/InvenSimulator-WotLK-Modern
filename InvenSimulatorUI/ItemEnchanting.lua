local _G = _G
local type = _G.type
local pairs = _G.pairs
local ipairs = _G.ipairs
local unpack = _G.unpack
local select = _G.select
local tonumber = _G.tonumber
local GetItemInfo = _G.GetItemInfo
local GetItemIcon = _G.GetItemIcon
local GetItemGem = _G.GetItemGem

local core = InvenSimulatorUI
local ie = CreateFrame("Frame", "InvenSimulatorItemEnchantingFrame", UIParent)
ie:Hide()
ie:SetToplevel(true)
ie:SetScript("OnShow", function(self) self:CreateFrame() end)
core.itemEnchantingFrame = ie

local LIS = LibStub("LibItemSpec-2.0")

function core:OpenItemEnchantingFrame(slot)
	if slot and self.db.items[slot] then
		if self:GetNumSocket(self.db.items[slot]) > 0 or self:IsEnchantable(self.db.items[slot]) then
			core:ShowTop(ie)
			ie.openSlot = slot
			ie:SetItem(self.db.items[slot])
		elseif ie:IsShown() then
			ie:Hide()
		end
	elseif ie:IsShown() then
		ie:Hide()
	end
end

function ie:UpdateDynamicHeight()
	if not self.tooltip then return end
	local tipH = math.ceil(self.tooltip:GetHeight() or 0)
	if tipH < 80 then tipH = 80 end
	local boxH = tipH + 8
	if self.tooltipBox then
		self.tooltipBox:SetHeight(boxH)
	end
	self:SetHeight(98 + boxH)
end

function ie:CreateFrame()
	if not core.db.itemEnchantPos then
		core.db.itemEnchantPos = { "CENTER", 0, 0 }
	end
	self.levelElements = {}
	self:SetWidth(390)
	self:SetHeight(320)
	self:SetPoint(unpack(core.db.itemEnchantPos))
	self:EnableMouse(true)
	self:SetToplevel(true)
	self:SetMovable(true)
	self:SetClampedToScreen(true)
	self:RegisterForDrag("LeftButton", "RightButton")
	self:SetScript("OnDragStart", self.StartMoving)
	self:SetScript("OnDragStop", function(self)
		self:StopMovingOrSizing()
		InvenSimulatorCharDB.itemEnchantPos[1], _, _, InvenSimulatorCharDB.itemEnchantPos[2], InvenSimulatorCharDB.itemEnchantPos[3] = self:GetPoint()
	end)
	self:SetScript("OnShow", function() PlaySound("igCharacterInfoOpen") end)
	self:SetScript("OnHide", function(self)
		PlaySound("igCharacterInfoClose")
		self.openSlot = nil
	end)

	core:SkinFrame(self, 0.118, 0.133, 0.165, 0.98, 0.24, 0.28, 0.35, 1)

	local topBar = CreateFrame("Frame", nil, self)
	topBar:SetHeight(28)
	topBar:SetPoint("TOPLEFT", 1, -1)
	topBar:SetPoint("TOPRIGHT", -1, -1)
	core:SkinFrame(topBar, 0.15, 0.17, 0.21, 1, 0.22, 0.25, 0.31, 1)

	self.portrait = topBar:CreateTexture(nil, "ARTWORK")
	self.portrait:SetWidth(20)
	self.portrait:SetHeight(20)
	self.portrait:SetPoint("LEFT", 8, 0)
	self.portrait:SetTexCoord(0.08, 0.92, 0.08, 0.92)

	self.title = topBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
	self.title:SetPoint("LEFT", self.portrait, "RIGHT", 8, 0)
	self.title:SetText(InvenSimulator.addonName.." - 아이템 강화")

	self.closeButton = CreateFrame("Button", nil, topBar)
	self.levelElements[self.closeButton] = 1
	self.closeButton:SetWidth(20)
	self.closeButton:SetHeight(20)
	self.closeButton:SetPoint("RIGHT", -5, 0)
	self.closeButton:SetText("X")
	core:SkinButton(self.closeButton)
	self.closeButton:SetScript("OnClick", function() self:Hide() end)

	self.socket = CreateFrame("Frame", nil, self)
	self.levelElements[self.socket] = 1
	self.socket:SetWidth(40)
	self.socket:SetHeight(40)
	self.socket:SetPoint("TOP", topBar, "BOTTOM", 0, -10)

	self.tooltipBox = CreateFrame("Frame", nil, self)
	self.tooltipBox:SetPoint("TOPLEFT", topBar, "BOTTOMLEFT", 8, -58)
	self.tooltipBox:SetPoint("TOPRIGHT", topBar, "BOTTOMRIGHT", -8, -58)
	self.tooltipBox:SetHeight(200)
	core:SkinFrame(self.tooltipBox, 0.08, 0.09, 0.12, 0.98, 0.22, 0.25, 0.31, 1)

	self.tooltip = CreateFrame("GameTooltip", "InvenSimulatorItemEnchantingFrameTooltip", self.tooltipBox, "GameTooltipTemplate")
	self.levelElements[self.tooltip] = 1
	self.tooltip:SetFrameStrata(self:GetFrameStrata())
	self.tooltip:SetBackdrop(nil)

	self.tempTooltip = CreateFrame("GameTooltip", "InvenSimulatorItemEnchantingFrameTempTooltip", self, "GameTooltipTemplate")
	self.tempTooltip.left = { InvenSimulatorItemEnchantingFrameTempTooltipTextLeft1 }
	self.tempTooltip.right = { InvenSimulatorItemEnchantingFrameTempTooltipTextRight1 }
	self.tempTooltip.texture = {}
	self.tempTooltip.textureIcon = {}

	local function buttonOnClick(self)
		if self.buttonType == "enchant" then
			InvenSimulatorUI:OpenEnchantMenu(self)
		else
			InvenSimulatorUI:OpenGemMenu(self)
		end
	end
	local function buttonOnEnter(self)
		if self.link then
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:SetHyperlink(self.link)
			if self.buttonType ~= "enchant" and self.tooltip then
				GameTooltipTextRight1:SetText("|cffffffff"..self.tooltip)
				GameTooltipTextRight1:Show()
			end
			GameTooltip:Show()
		elseif self.tooltip then
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
			GameTooltip:AddLine(self.tooltip)
			GameTooltip:Show()
		else
			GameTooltip:Hide()
		end
	end

	for i = 1, 4 do
		self.socket[i] = CreateFrame("Button", "InvenSimulatorItemEnchantingFrameSocket"..i, self.socket)
		self.levelElements[self.socket[i]] = 2
		self.socket[i]:SetWidth(40)
		self.socket[i]:SetHeight(40)
		core:SkinFrame(self.socket[i], 0.08, 0.09, 0.12, 1, 0.35, 0.40, 0.50, 1)

		self.socket[i].icon = self.socket[i]:CreateTexture(nil, "ARTWORK")
		self.socket[i].icon:SetPoint("TOPLEFT", 2, -2)
		self.socket[i].icon:SetPoint("BOTTOMRIGHT", -2, 2)
		self.socket[i].icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

		self.socket[i]:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")
		self.socket[i]:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
		self.socket[i]:SetScript("OnClick", buttonOnClick)
		self.socket[i]:SetScript("OnEnter", buttonOnEnter)
		self.socket[i]:SetScript("OnLeave", GameTooltip_Hide)
		if i == 1 then
			self.socket[i]:SetPoint("LEFT", self.socket)
		else
			self.socket[i]:SetPoint("LEFT", self.socket[i - 1], "RIGHT", 14, 0)
		end
	end
end

local socketColor = {
	["M"] = { 0.65, 0.45, 0.95 },
	["R"] = { 0.92, 0.25, 0.25 },
	["Y"] = { 0.95, 0.80, 0.15 },
	["B"] = { 0.25, 0.60, 0.98 },
	["N"] = { 0.70, 0.75, 0.85 },
	["E"] = { 0.20, 0.85, 0.45 },
}
local socketTooltip = { ["M"] = "얼개 보석 홈", ["R"] = "붉은색 보석 홈", ["Y"] = "노란색 보석 홈", ["B"] = "푸른색 보석 홈", ["N"] = "다색 보석 홈", ["E"] = "아이템 강화" }
local buttonTypes = { ["M"] = "metagem", ["R"] = "gem", ["Y"] = "gem", ["B"] = "gem", ["N"] = "gem", ["E"] = "enchant" }
local socketIcon = {
	["M"] = "Interface\\ItemSocketingFrame\\UI-EmptySocket-Meta",
	["R"] = "Interface\\ItemSocketingFrame\\UI-EmptySocket-Red",
	["Y"] = "Interface\\ItemSocketingFrame\\UI-EmptySocket-Yellow",
	["B"] = "Interface\\ItemSocketingFrame\\UI-EmptySocket-Blue",
	["N"] = "Interface\\ItemSocketingFrame\\UI-EmptySocket",
	["E"] = "Interface\\Icons\\Trade_Engraving",
}

function ie:SetSocketButton(id, color, icon)
	if self.socket[id] then
		if color and socketColor[color] then
			self.socket[id].buttonType = buttonTypes[color]
			self.socket[id].tooltip = socketTooltip[color]
			self.socket[id].tooltipIcon = socketIcon[color]
			local c = socketColor[color]
			self.socket[id]:SetBackdropBorderColor(c[1], c[2], c[3], 1)
			if icon then
				self.socket[id].icon:SetTexture(icon)
				self.socket[id].icon:SetDesaturated(nil)
				self.socket[id].icon:SetAlpha(1)
			else
				self.socket[id].icon:SetTexture(socketIcon[color])
				self.socket[id].icon:SetDesaturated(true)
				self.socket[id].icon:SetAlpha(0.55)
			end
			self.socket[id]:Show()
		else
			self.socket[id]:Hide()
		end
	end
end

local text, textR, r, g, b, rR, gR, bR, start, copyStart, endLine, runCopy, enchantText, enchantIcon, texturePos
local gems, enchant, socketText, numSocket, gemIndex, gemLink = {}

local function tooltipOnUpdate(tooltip)
	tooltip:Show()
	ie:UpdateDynamicHeight()
	tooltip:SetScript("OnUpdate", nil)
end

local function copy(line, icon, forceText, forceR, forceG, forceB)
	if ie.tempTooltip.left[line] and ie.tempTooltip.left[line]:IsShown() then
		text = forceText or ie.tempTooltip.left[line]:GetText()
		if forceR and forceG and forceB then
			r, g, b = forceR, forceG, forceB
		else
			r, g, b = ie.tempTooltip.left[line]:GetTextColor()
			if icon and not (r < 0.6 and g < 0.6 and b < 0.6) then
				r, g, b = 1, 1, 1
			end
		end
		if line ~= 1 and r == 0 and g > 0.99 and b == 0 and enchantText == nil then
			if not (text:find("^방어도 (%d+)$") or text:find("보석 장착 보너스:") or text:find("착용 효과:") or text:find("사용 효과:") or text:find("발동 효과:") or text:find("변신 상태") or text == "상급") then
				enchantText = text
			end
		end
		if r > 0.9 and g < 0.2 and b < 0.2 then
			r, g, b = 0, 1, 0
		end
		if ie.tempTooltip.right[line] and ie.tempTooltip.right[line]:IsShown() then
			textR = ie.tempTooltip.right[line]:GetText()
			rR, gR, bR = ie.tempTooltip.right[line]:GetTextColor()
			if rR > 0.9 and gR < 0.2 and bR < 0.2 then
				rR, gR, bR = 1, 1, 1
			end
			ie.tooltip:AddDoubleLine(text, textR, r, g, b, rR, gR, bR, 1)
		else
			ie.tooltip:AddLine(text, r, g, b, 1)
		end
		if icon then
			ie.tooltip:AddTexture(icon)
		end
		return text
	end
	return nil
end

local skipText = { "직업:", "마법부여 (.+) %((%d+)%)", "요구 사항:", "마법부여 유효 요구 레벨 (%d+)", "종족: (.+)", "아이템 레벨 (%d+)", "^"..ITEM_QUALITY0_DESC.."$", "^"..ITEM_QUALITY1_DESC.."$", "^"..ITEM_QUALITY2_DESC.."$", "^"..ITEM_QUALITY3_DESC.."$", "^"..ITEM_QUALITY4_DESC.."$", "^"..ITEM_QUALITY5_DESC.."$", "^"..ITEM_QUALITY6_DESC.."$", "^"..ITEM_QUALITY7_DESC.."$" }
local addSocketCode = { [3729] = true, [3723] = true, [3717] = true }

function ie:SetItem(link)
	if type(link) == "string" and link:find("item:(%d+)") then
		self.tempTooltip:SetOwner(UIParent, "ANCHOR_NONE")
		self.tempTooltip:SetHyperlink(link)
		self.tempTooltip:Show()
		self.itemType1, _, self.itemType2 = select(7, GetItemInfo(link))
		self.portrait:SetTexture(GetItemIcon(link))
		if InvenSimulatorItemEnchantingFrameTempTooltipMoneyFrame1 and InvenSimulatorItemEnchantingFrameTempTooltipMoneyFrame1:IsShown() then
			endLine = (select(2, InvenSimulatorItemEnchantingFrameTempTooltipMoneyFrame1:GetPoint()):GetName() or ""):match("InvenSimulatorItemEnchantingFrameTempTooltipTextLeft(%d+)")
			if endLine then
				endLine = tonumber(endLine) - 1
			else
				endLine = self.tempTooltip:NumLines()
			end
		else
			endLine = self.tempTooltip:NumLines()
		end
		for i = 1, 10 do
			self.tempTooltip.texture[i] = self.tempTooltip.texture[i] or _G["InvenSimulatorItemEnchantingFrameTempTooltipTexture"..i]
			if self.tempTooltip.texture[i] and self.tempTooltip.texture[i]:IsShown() and type(self.tempTooltip.texture[i]:GetTexture()) == "string" then
				texturePos = tonumber((select(2, self.tempTooltip.texture[i]:GetPoint()):GetName()):match("(%d+)") or "")
				if texturePos then
					self.tempTooltip.textureIcon[texturePos] = self.tempTooltip.texture[i]:GetTexture()
				end
			end
		end
		self.tooltip:SetOwner(self.tooltipBox, "ANCHOR_NONE")
		self.tooltip:ClearLines()
		copy(1)
		enchantText = nil
		copyStart = nil
		start = select(9, GetItemInfo(link))
		start = _G[start]
		for i = 2, endLine do
			if not self.tempTooltip.left[i] then
				self.tempTooltip.left[i] = _G["InvenSimulatorItemEnchantingFrameTempTooltipTextLeft"..i]
				self.tempTooltip.right[i] = _G["InvenSimulatorItemEnchantingFrameTempTooltipTextRight"..i]
			end
			text = self.tempTooltip.left[i]:GetText()
			if text == start then
				copyStart = true
			elseif i == 2 and text == "상급" or text:find("^상급 ") and self.tempTooltip.textureIcon[i] == nil then
				copy(i, nil, "상급", 0, 1, 0)
			elseif text == " " then
				break
			end
			if copyStart and text then
				if text:find("팔보호구 보석 홈") or text:find("장갑 보석 홈") or text:find("허리띠 보석 홈") then
					copy(i, "Interface\\ItemSocketingFrame\\UI-EmptySocket", "다색 보석 홈", 0.5, 0.5, 0.5)
				elseif text:find("필요 조건:") then
					text = text:gsub("cff808080", "cffffffff")
					text = text:gsub("\n", "")
					copy(i, self.tempTooltip.textureIcon[i], text:gsub("필요 조건:(.+)", ""), 1, 1, 1)
				else
					runCopy = true
					for _, rp in ipairs(skipText) do
						if text:find(rp) then
							runCopy = nil
							break
						end
					end
					if runCopy then
						copy(i, self.tempTooltip.textureIcon[i])
					end
				end
			end
		end
		self.tooltip:SetMinimumWidth(346, 1)
		self.tooltip:Show()
		self.tooltip:ClearAllPoints()
		self.tooltip:SetPoint("TOPLEFT", self.tooltipBox, "TOPLEFT", 2, -2)
		self:UpdateDynamicHeight()
		self.tooltip.updateCount = 0
		self.tooltip:SetScript("OnUpdate", function(tip)
			tip.updateCount = (tip.updateCount or 0) + 1
			ie:UpdateDynamicHeight()
			if tip.updateCount >= 2 then
				tip:SetScript("OnUpdate", nil)
			end
		end)
		for p in pairs(self.tempTooltip.textureIcon) do
			self.tempTooltip.textureIcon[p] = nil
		end
		socketText = LIS:GetItemGemInfo(link)
		numSocket, socketText, gems[1], gems[2], gems[3] = core:GetNumSocket(link)
		enchant = core:GetEnchantID(link)
		if core:IsEnchantable(link) then
			socketText = "E"..socketText
			gemIndex = 0
			numSocket = numSocket + 1
		else
			gemIndex = 1
		end
		if numSocket == 0 then
			self:Hide()
		end
		for i = 1, numSocket do
			self.socket[i]:SetID(gemIndex)
			if gemIndex == 0 then
				self.socket[i].link, enchantIcon = core:GetEnchantmentLink(enchant, self.itemType2)
				self.socket[i].code = enchant or 0
				if self.socket[i].link then
					self:SetSocketButton(i, socketText:sub(i, i), enchantIcon or socketIcon["E"])
				elseif enchantText then
					self:SetSocketButton(i, socketText:sub(i, i), socketIcon["E"])
					self.socket[i].tooltip = "|cff00ff00"..enchantText.."|r"
				else
					self:SetSocketButton(i, socketText:sub(i, i), nil)
				end
			else
				gemLink = select(2, GetItemGem(link, gemIndex))
				if gemLink then
					self.socket[i].link = gemLink
					self.socket[i].code = addSocketCode[gems[gemIndex]] and 0 or gems[gemIndex]
					self:SetSocketButton(i, socketText:sub(i, i), GetItemIcon(gemLink))
				else
					self.socket[i].link = nil
					self.socket[i].code = 0
					self:SetSocketButton(i, socketText:sub(i, i), nil)
				end
			end
			gemIndex = gemIndex + 1
		end
		for i = numSocket + 1, #self.socket do
			self.socket[i]:Hide()
		end
		self.socket:SetWidth(40 + (numSocket - 1) * 54)
	end
end
