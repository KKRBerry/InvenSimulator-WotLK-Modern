local _G = _G
local ipairs = _G.ipairs
local pairs = _G.pairs
local tonumber = _G.tonumber
local GetItemInfo = _G.GetItemInfo
local GetItemIcon = _G.GetItemIcon

local slotLayoutLeft = { 1, 2, 3, 15, 5, 4, 19, 9 }
local slotLayoutRight = { 10, 6, 7, 8, 11, 12, 13, 14 }
local slotLayoutBottom = { 16, 17, 18 }

function InvenSimulatorUI:UpdateSlotLabels()
	if not self.slots then return end
	for id = 1, 19 do
		local slot = self.slots[id]
		if slot and slot.itemNameText then
			local link = self.db and self.db.items and self.db.items[id]
			local isRight = (id == 10 or id == 6 or id == 7 or id == 8 or id == 11 or id == 12 or id == 13 or id == 14)
			if link then
				local name, _, quality, ilvl, _, _, _, _, equipLoc = GetItemInfo(link)
				name = name or link:match("%[(.+)%]") or ""
				local hex = (quality and self.qualityColorHex and self.qualityColorHex[quality]) or "|cffffffff"
				slot.itemNameText:SetText(hex..name.."|r")

				local offset = 0
				local enchID = self:GetEnchantID(link)
				if enchID and enchID > 0 and slot.enchantBtn then
					local eLink, eIcon = self:GetEnchantmentLink(enchID, equipLoc)
					slot.enchantBtn.link = eLink
					slot.enchantBtn.fallbackText = "마법부여 #"..enchID
					slot.enchantBtn.tex:SetTexture(eIcon or "Interface\\Icons\\Trade_Engraving")
					slot.enchantBtn:Show()
					offset = 1
				elseif slot.enchantBtn then
					slot.enchantBtn.link = nil
					slot.enchantBtn:Hide()
				end

				local gemCount = 0
				for idx = 1, 4 do
					local _, gemLink = GetItemGem(link, idx)
					if gemLink and gemCount < 3 and slot.gemBtns then
						gemCount = gemCount + 1
						local gBtn = slot.gemBtns[gemCount]
						gBtn:ClearAllPoints()
						if isRight then
							gBtn:SetPoint("BOTTOMRIGHT", slot, "BOTTOMLEFT", -6 - (offset + gemCount - 1) * 18, 1)
						else
							gBtn:SetPoint("BOTTOMLEFT", slot, "BOTTOMRIGHT", 6 + (offset + gemCount - 1) * 18, 1)
						end
						gBtn.link = gemLink
						gBtn.tex:SetTexture(GetItemIcon(gemLink) or "Interface\\Icons\\INV_Misc_Gem_01")
						gBtn:Show()
					end
				end
				if slot.gemBtns then
					for idx = gemCount + 1, 3 do
						slot.gemBtns[idx]:Hide()
					end
				end

				if slot.ilvlText then
					slot.ilvlText:ClearAllPoints()
					if isRight then
						slot.ilvlText:SetPoint("BOTTOMRIGHT", slot, "BOTTOMLEFT", -130, 3)
					else
						slot.ilvlText:SetPoint("BOTTOMLEFT", slot, "BOTTOMRIGHT", 130, 3)
					end
					if ilvl and ilvl > 0 then
						slot.ilvlText:SetFormattedText("|cffffd100%d|r", ilvl)
					else
						slot.ilvlText:SetText("")
					end
				end
			else
				slot.itemNameText:SetText("|cff666c78"..(slot.tooltipText or "").."|r")
				if slot.enchantBtn then slot.enchantBtn:Hide() end
				if slot.gemBtns then
					for idx = 1, 3 do slot.gemBtns[idx]:Hide() end
				end
				if slot.ilvlText then slot.ilvlText:SetText("") end
			end
		end
	end
end

function InvenSimulatorUI:LayoutModernBuffButtons()
	if not self.buffFrame or not self.buffFrame.buff or not self.database or not self.database.buffList then return end
	local cols = 24
	local idx = 0
	for _, bKey in ipairs(self.database.buffList) do
		local btn = self.buffFrame.buff[bKey]
		if btn and btn:IsShown() then
			idx = idx + 1
			btn:SetParent(self.buffFrame)
			btn:ClearAllPoints()
			btn:SetWidth(26)
			btn:SetHeight(26)
			local col = (idx - 1) % cols
			local row = math.floor((idx - 1) / cols)
			btn:SetPoint("TOPLEFT", self.buffFrame, "TOPLEFT", 9 + col * 30, -8 - row * 30)
		end
	end
end

function InvenSimulatorUI:ApplyModernLayout()
	if self.modernLayoutApplied then return end
	self.modernLayoutApplied = true

	-- 1. 메인 프레임 확장 (920 x 650)
	self:SetWidth(920)
	self:SetHeight(650)
	for _, r in ipairs({ self:GetRegions() }) do
		if r:GetObjectType() == "Texture" then r:Hide() end
	end
	self:SkinFrame(self, 0.118, 0.133, 0.165, 0.97, 0.22, 0.25, 0.31, 1)

	local topBar = CreateFrame("Frame", nil, self)
	topBar:SetHeight(30)
	topBar:SetPoint("TOPLEFT", 1, -1)
	topBar:SetPoint("TOPRIGHT", -1, -1)
	self:SkinFrame(topBar, 0.15, 0.17, 0.21, 1, 0.22, 0.25, 0.31, 1)

	local goldAccent = topBar:CreateTexture(nil, "OVERLAY")
	goldAccent:SetTexture("Interface\\Buttons\\WHITE8X8")
	goldAccent:SetVertexColor(0.94, 0.72, 0.04, 1)
	goldAccent:SetHeight(2)
	goldAccent:SetPoint("TOPLEFT", 0, 0)
	goldAccent:SetPoint("TOPRIGHT", 0, 0)

	if self.title then
		self.title:ClearAllPoints()
		self.title:SetPoint("LEFT", topBar, "LEFT", 10, 0)
		self.title:SetFontObject(GameFontNormal)
	end
	if self.profileName then
		self.profileName:ClearAllPoints()
		self.profileName:SetPoint("LEFT", self.title, "RIGHT", 12, 0)
		self.profileName:SetFontObject(GameFontHighlightSmall)
	end

	-- 2. 불필요 기존 요소 숨김
	if self.portrait then self.portrait:Hide() end
	if self.modelFrame then self.modelFrame:Hide() end
	if self.showHelm then self.showHelm:Hide() end
	if self.showCloak then self.showCloak:Hide() end
	if self.attributesFrame then self.attributesFrame:Hide() end
	if self.resistFrame then self.resistFrame:Hide() end

	-- 3-A. 상단 좌측: [종족 ▼] / [직업 ▼] / [특성/문양] (맨 왼쪽 정렬)
	if self.title then self.title:Hide() end

	local raceBtn = CreateFrame("Button", "InvenSimulatorModernRaceBtn", topBar, "UIPanelButtonTemplate")
	raceBtn:SetWidth(72)
	raceBtn:SetHeight(20)
	raceBtn:SetPoint("LEFT", topBar, "LEFT", 8, 0)
	raceBtn:SetText((self.race or "종족").." ▼")
	self:SkinButton(raceBtn)
	raceBtn:SetScript("OnClick", function(btn)
		if self.OpenRaceMenu then self:OpenRaceMenu(btn) end
	end)
	self.modernRaceBtn = raceBtn

	local classBtn = CreateFrame("Button", "InvenSimulatorModernClassBtn", topBar, "UIPanelButtonTemplate")
	classBtn:SetWidth(78)
	classBtn:SetHeight(20)
	classBtn:SetPoint("LEFT", raceBtn, "RIGHT", 4, 0)
	classBtn:SetText((self.class or "직업").." ▼")
	self:SkinButton(classBtn)
	classBtn:SetScript("OnClick", function(btn)
		if self.OpenClassMenu then self:OpenClassMenu(btn) end
	end)
	self.modernClassBtn = classBtn

	if self.talentButton then
		self.talentButton:SetParent(topBar)
		self.talentButton:SetScale(1)
		self.talentButton:ClearAllPoints()
		self.talentButton:SetWidth(68)
		self.talentButton:SetHeight(20)
		self.talentButton:SetText("특성/문양")
		self.talentButton:SetPoint("LEFT", classBtn, "RIGHT", 4, 0)
		self:SkinButton(self.talentButton)
	end

	-- 3-B. 상단 중앙: [현재 프로필 ▼] 드롭다운 버튼 (중앙 정렬)
	local curProfBtn = CreateFrame("Button", "InvenSimulatorCurrentProfileBtn", topBar, "UIPanelButtonTemplate")
	curProfBtn:SetWidth(164)
	curProfBtn:SetHeight(20)
	curProfBtn:SetPoint("CENTER", topBar, "CENTER", -35, 0)
	self:SkinButton(curProfBtn)
	curProfBtn:SetScript("OnClick", function(btn)
		if self.OpenProfileListMenu then self:OpenProfileListMenu(btn) end
	end)
	self.profileListButton = curProfBtn
	self:UpdateProfileName()

	-- 우측 구역: [프로필 저장] [현재 장비] [새로고침] [비교] [X]
	local rightButtons = {
		{ btn = self.closeButton, w = 22, text = "X" },
		{ btn = self.statLinkButton, w = 40, text = "비교" },
		{ btn = self.reflashButton, w = 58, text = "새로고침" },
		{ btn = self.copyItem, w = 64, text = "현재 장비" },
		{ btn = self.profileButton, w = 72, text = "프로필 저장" },
	}
	local prevBtn = nil
	for _, info in ipairs(rightButtons) do
		if info.btn then
			info.btn:SetParent(topBar)
			info.btn:SetScale(1)
			info.btn:ClearAllPoints()
			info.btn:SetHeight(20)
			info.btn:SetWidth(info.w)
			if info.text then info.btn:SetText(info.text) end
			self:SkinButton(info.btn)
			if info.btn == self.closeButton then
				info.btn:SetScript("OnClick", function()
					self:Hide()
				end)
			end
			if not prevBtn then
				info.btn:SetPoint("RIGHT", topBar, "RIGHT", -6, 0)
			else
				info.btn:SetPoint("RIGHT", prevBtn, "LEFT", -4, 0)
			end
			prevBtn = info.btn
		end
	end

	-- 4. 슬롯 라벨(아이템명 + 보석 아이콘 + 마부 아이콘 및 툴팁 버튼) 생성
	local function subIconOnEnter(btn)
		if btn.link then
			GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
			GameTooltip:SetHyperlink(btn.link)
			GameTooltip:Show()
		elseif btn.fallbackText then
			GameTooltip:SetOwner(btn, "ANCHOR_RIGHT")
			GameTooltip:AddLine(btn.fallbackText, 0.12, 1, 0)
			GameTooltip:Show()
		end
	end

	local function setupSlotLabel(slot, isRightSide, customWidth)
		self:SkinFrame(slot, 0.08, 0.09, 0.11, 1, 0.28, 0.31, 0.38, 1)
		if slot.normalTexture then slot.normalTexture:Hide() end
		if slot.border then slot.border:Hide() end
		slot.icon:ClearAllPoints()
		slot.icon:SetPoint("TOPLEFT", 2, -2)
		slot.icon:SetPoint("BOTTOMRIGHT", -2, 2)
		slot.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

		local nameFS = slot:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		nameFS:SetWidth(customWidth or 185)
		nameFS:SetWordWrap(false)
		nameFS:SetJustifyH(isRightSide and "RIGHT" or "LEFT")
		if isRightSide then
			nameFS:SetPoint("TOPRIGHT", slot, "TOPLEFT", -6, -2)
		else
			nameFS:SetPoint("TOPLEFT", slot, "TOPRIGHT", 6, -2)
		end
		slot.itemNameText = nameFS

		local encBtn = CreateFrame("Button", nil, slot)
		encBtn:SetWidth(16)
		encBtn:SetHeight(16)
		encBtn:SetFrameLevel(slot:GetFrameLevel() + 2)
		encBtn.tex = encBtn:CreateTexture(nil, "OVERLAY")
		encBtn.tex:SetAllPoints()
		encBtn.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		if isRightSide then
			encBtn:SetPoint("BOTTOMRIGHT", slot, "BOTTOMLEFT", -6, 1)
		else
			encBtn:SetPoint("BOTTOMLEFT", slot, "BOTTOMRIGHT", 6, 1)
		end
		encBtn:SetScript("OnEnter", subIconOnEnter)
		encBtn:SetScript("OnLeave", GameTooltip_Hide)
		encBtn:Hide()
		slot.enchantBtn = encBtn

		local ilvlFS = slot:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		ilvlFS:SetJustifyH(isRightSide and "RIGHT" or "LEFT")
		slot.ilvlText = ilvlFS

		slot.gemBtns = {}
		for idx = 1, 3 do
			local gBtn = CreateFrame("Button", nil, slot)
			gBtn:SetWidth(16)
			gBtn:SetHeight(16)
			gBtn:SetFrameLevel(slot:GetFrameLevel() + 2)
			gBtn.tex = gBtn:CreateTexture(nil, "OVERLAY")
			gBtn.tex:SetAllPoints()
			gBtn.tex:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			gBtn:SetScript("OnEnter", subIconOnEnter)
			gBtn:SetScript("OnLeave", GameTooltip_Hide)
			gBtn:Hide()
			slot.gemBtns[idx] = gBtn
		end
	end

	-- 좌측 1열 (x=14, 세로 간격 49px)
	for idx, slotId in ipairs(slotLayoutLeft) do
		local slot = self.slots[slotId]
		if slot then
			slot:ClearAllPoints()
			slot:SetPoint("TOPLEFT", self, "TOPLEFT", 14, -40 - (idx - 1) * 49)
			setupSlotLabel(slot, false, 185)
		end
	end
	-- 좌측 2열 (x=690, 세로 간격 49px)
	for idx, slotId in ipairs(slotLayoutRight) do
		local slot = self.slots[slotId]
		if slot then
			slot:ClearAllPoints()
			slot:SetPoint("TOPLEFT", self, "TOPLEFT", 690, -40 - (idx - 1) * 49)
			setupSlotLabel(slot, true, 185)
		end
	end
	-- 하단 무기 3슬롯 (위로 상향: y = -450)
	for idx, slotId in ipairs(slotLayoutBottom) do
		local slot = self.slots[slotId]
		if slot then
			slot:ClearAllPoints()
			slot:SetPoint("TOPLEFT", self, "TOPLEFT", 104 + (idx - 1) * 210, -450)
			setupSlotLabel(slot, false, 155)
		end
	end
	if self.ammoSlot then
		self.ammoSlot:ClearAllPoints()
		self.ammoSlot:SetPoint("LEFT", self.slots[18], "RIGHT", 6, 0)
		self:SkinFrame(self.ammoSlot, 0.08, 0.09, 0.11, 1, 0.28, 0.31, 0.38, 1)
	end

	-- 5. 중앙 보석 현황 & 세트 효과 뷰어 패널 (높이 380px)
	local centerPanel = CreateFrame("Frame", nil, self)
	centerPanel:SetPoint("TOPLEFT", self, "TOPLEFT", 244, -40)
	centerPanel:SetWidth(256)
	centerPanel:SetHeight(380)
	self:SkinFrame(centerPanel, 0.145, 0.165, 0.205, 0.96, 0.22, 0.25, 0.31, 1)
	self.modernCenterPanel = centerPanel

	self.modernGemText = centerPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	self.modernGemText:SetPoint("TOPLEFT", 8, -8)
	self.modernGemText:SetPoint("TOPRIGHT", -8, -8)
	self.modernGemText:SetJustifyH("LEFT")
	self.modernGemText:SetText("얼개: 0  붉은: 0  노란: 0  푸른: 0  용눈: 0")

	local divider = centerPanel:CreateTexture(nil, "ARTWORK")
	divider:SetTexture("Interface\\Buttons\\WHITE8X8")
	divider:SetVertexColor(0.25, 0.28, 0.35, 1)
	divider:SetHeight(1)
	divider:SetPoint("TOPLEFT", 6, -26)
	divider:SetPoint("TOPRIGHT", -6, -26)

	self.modernSetText = centerPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	self.modernSetText:SetPoint("TOPLEFT", 8, -32)
	self.modernSetText:SetPoint("TOPRIGHT", -8, -32)
	self.modernSetText:SetHeight(165)
	self.modernSetText:SetJustifyH("LEFT")
	self.modernSetText:SetJustifyV("TOP")
	self.modernSetText:SetSpacing(3)
	self.modernSetText:SetText("")

	self.modernSetBonusText = centerPanel:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	self.modernSetBonusText:SetPoint("TOPLEFT", 8, -195)
	self.modernSetBonusText:SetPoint("BOTTOMRIGHT", -8, 8)
	self.modernSetBonusText:SetJustifyH("LEFT")
	self.modernSetBonusText:SetJustifyV("BOTTOM")
	self.modernSetBonusText:SetSpacing(3)
	self.modernSetBonusText:SetText("")

	-- 6. 하단 버프 바 및 좌·중·우 버튼 배치
	if self.buffFrame then
		if self.buffFrame.left then self.buffFrame.left:Hide() end
		if self.buffFrame.right then self.buffFrame.right:Hide() end
		self.buffFrame.SetHeight = function() end
		self.buffFrame:SetParent(self)
		self.buffFrame:SetFrameLevel(self:GetFrameLevel() + 5)
		self.buffFrame:ClearAllPoints()
		self.buffFrame:SetPoint("BOTTOMLEFT", self, "BOTTOMLEFT", 0, 0)
		self.buffFrame:SetWidth(735)
		getmetatable(self.buffFrame).__index.SetHeight(self.buffFrame, 102)
		self:SkinFrame(self.buffFrame, 0.135, 0.153, 0.192, 0.98, 0.22, 0.25, 0.31, 1)
		self.buffFrame:Show()
		self:LayoutModernBuffButtons()

		local enableAllBtn = CreateFrame("Button", "InvenSimulatorEnableAllBuffButton", self, "UIPanelButtonTemplate")
		enableAllBtn:SetWidth(100)
		enableAllBtn:SetHeight(22)
		enableAllBtn:SetText("모든 버프 활성")
		enableAllBtn:SetPoint("BOTTOMLEFT", self.buffFrame, "TOPLEFT", 14, 8)
		self:SkinButton(enableAllBtn, 0.23, 0.51, 0.96)
		enableAllBtn:SetScript("OnClick", function()
			local db = InvenSimulatorUI.database
			if db and db.buffList and db.buffDB then
				for _, bKey in ipairs(db.buffList) do
					local btn = self.buffFrame.buff[bKey]
					if btn and btn:IsShown() and not btn.status then
						local bData = db.buffDB[bKey]
						if type(bData) == "table" then
							self:SetEnableBuff(bKey, bData.max or 0)
						elseif type(bData) == "string" then
							self:SetEnableBuff(bKey, 0)
						end
					end
				end
				self:Calculate()
			end
		end)

		local removeAllBtn = self.buffFrame.removeAllButton or CreateFrame("Button", "InvenSimulatorRemoveAllBuffButton", self, "UIPanelButtonTemplate")
		removeAllBtn:SetParent(self)
		removeAllBtn:SetScale(1)
		removeAllBtn:ClearAllPoints()
		removeAllBtn:SetWidth(100)
		removeAllBtn:SetHeight(22)
		removeAllBtn:SetText("모든 버프 제거")
		removeAllBtn:SetPoint("LEFT", enableAllBtn, "RIGHT", 6, 0)
		self:SkinButton(removeAllBtn, 0.9, 0.3, 0.3)
		removeAllBtn:SetScript("OnClick", function()
			if InvenSimulatorCharDB and InvenSimulatorCharDB.buffs then
				for k in pairs(InvenSimulatorCharDB.buffs) do
					self:SetEnableBuff(k, nil)
				end
				self:Calculate()
			end
		end)
		removeAllBtn:Show()

		local clearEquipBtn = CreateFrame("Button", "InvenSimulatorClearEquipButton", self, "UIPanelButtonTemplate")
		clearEquipBtn:SetWidth(94)
		clearEquipBtn:SetHeight(22)
		clearEquipBtn:SetText("장비 초기화")
		clearEquipBtn:SetPoint("BOTTOM", self.buffFrame, "TOP", 0, 8)
		self:SkinButton(clearEquipBtn, 0.9, 0.3, 0.3)
		clearEquipBtn:SetScript("OnClick", function()
			for i = 1, 19 do
				self:SetItem(i, nil, nil, nil)
			end
			self.db.ammo = nil
			self:ToggleAmmoSlot()
			self:ModelUpdate()
			self:ScanItem()
		end)
	end

	-- 7. 전문기술 단일 버튼 (우측 끝 정렬)
	if self.tradeSkillButton2 then self.tradeSkillButton2:Hide() end
	if self.tradeSkillButton1 then
		self.tradeSkillButton = self.tradeSkillButton1
		self.tradeSkillButton:SetParent(self)
		self.tradeSkillButton:SetScale(1)
		self.tradeSkillButton:ClearAllPoints()
		self.tradeSkillButton:SetWidth(118)
		self.tradeSkillButton:SetHeight(22)
		if self.buffFrame then
			self.tradeSkillButton:SetPoint("BOTTOMRIGHT", self.buffFrame, "TOPRIGHT", -14, 8)
		else
			self.tradeSkillButton:SetPoint("TOPLEFT", self, "TOPLEFT", 602, -550)
		end
		self:SkinButton(self.tradeSkillButton, 0.23, 0.51, 0.96)
		local cnt = 0
		if self.db and type(self.db.tradeSkill) == "table" then
			for _, v in pairs(self.db.tradeSkill) do if v then cnt = cnt + 1 end end
		end
		self.tradeSkillButton:SetText(cnt > 0 and ("전문기술 ("..cnt..")") or "전문기술 (없음)")
	end

	self:UpdateSlotLabels()
end
