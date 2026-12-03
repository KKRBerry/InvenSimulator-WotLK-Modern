local _G = _G
local pairs = _G.pairs
local next = _G.next
local type = _G.type

local flatBackdrop = {
	bgFile = "Interface\\Buttons\\WHITE8X8",
	edgeFile = "Interface\\Buttons\\WHITE8X8",
	tile = false, tileSize = 0, edgeSize = 1,
	insets = { left = 0, right = 0, top = 0, bottom = 0 },
}

function InvenSimulatorUI:SkinFrame(frame, bgR, bgG, bgB, bgA, borderR, borderG, borderB, borderA)
	if not frame then return end
	frame:SetBackdrop(flatBackdrop)
	frame:SetBackdropColor(bgR or 0.118, bgG or 0.133, bgB or 0.165, bgA or 0.96)
	frame:SetBackdropBorderColor(borderR or 0.22, borderG or 0.25, borderB or 0.31, borderA or 1)
end

function InvenSimulatorUI:SkinButton(btn, accentR, accentG, accentB)
	if not btn then return end
	self:SkinFrame(btn, 0.165, 0.184, 0.227, 1, 0.25, 0.28, 0.35, 1)
	if btn:GetNormalTexture() then btn:SetNormalTexture("") end
	if btn:GetPushedTexture() then btn:SetPushedTexture("") end
	if btn:GetDisabledTexture() then btn:SetDisabledTexture("") end
	if btn:GetHighlightTexture() then
		local hl = btn:GetHighlightTexture()
		hl:SetTexture("Interface\\Buttons\\WHITE8X8")
		hl:SetVertexColor(1, 1, 1, 0.08)
	end
	local fs = btn:GetFontString()
	if fs then
		fs:SetFontObject(GameFontHighlightSmall)
		fs:SetTextColor(0.92, 0.94, 0.98)
	end
	if accentR and not btn.accentBar then
		local bar = btn:CreateTexture(nil, "OVERLAY")
		bar:SetTexture("Interface\\Buttons\\WHITE8X8")
		bar:SetVertexColor(accentR, accentG, accentB, 1)
		bar:SetWidth(3)
		bar:SetPoint("TOPLEFT", 1, -1)
		bar:SetPoint("BOTTOMLEFT", 1, 1)
		btn.accentBar = bar
	end
	btn:HookScript("OnEnter", function(self)
		if self:IsEnabled() == 1 then self:SetBackdropBorderColor(0.94, 0.72, 0.04, 1) end
	end)
	btn:HookScript("OnLeave", function(self)
		self:SetBackdropBorderColor(0.25, 0.28, 0.35, 1)
	end)
end

function InvenSimulatorUI:HasTradeSkill(skill)
	if not skill then return true end
	if not self.db or type(self.db.tradeSkill) ~= "table" then return nil end
	return (self.db.tradeSkill[skill] or self.db.tradeSkill[1] == skill or self.db.tradeSkill[2] == skill) and true or nil
end

function InvenSimulatorUI:ToggleTradeSkill(skill)
	if not skill or skill == "없음" or not self.db then return end
	if type(self.db.tradeSkill) ~= "table" then self.db.tradeSkill = {} end
	if self.db.tradeSkill[1] or self.db.tradeSkill[2] then
		local s1, s2 = self.db.tradeSkill[1], self.db.tradeSkill[2]
		self.db.tradeSkill[1], self.db.tradeSkill[2] = nil, nil
		if s1 and s1 ~= "" and s1 ~= "없음" then self.db.tradeSkill[s1] = true end
		if s2 and s2 ~= "" and s2 ~= "없음" then self.db.tradeSkill[s2] = true end
	end
	self.db.tradeSkill[skill] = not self.db.tradeSkill[skill] and true or nil
	if self.tradeSkillButton then
		local cnt = 0
		for _, v in pairs(self.db.tradeSkill) do if v then cnt = cnt + 1 end end
		self.tradeSkillButton:SetText(cnt > 0 and ("전문기술 ("..cnt..")") or "전문기술 (없음)")
	end
	for i = 1, 19 do
		if self.db.items[i] then self:SetItem(i, self.db.items[i]) end
	end
	self:ScanItem()
	if self.itemListFrame and self.itemListFrame:IsShown() then
		self:OpenItemList(self.itemListFrame.openSlotID)
	end
end
function InvenSimulatorUI:SkinScrollBar(scrollFrame)
	if not scrollFrame then return end
	local name = scrollFrame:GetName()
	local sb = name and _G[name.."ScrollBar"] or scrollFrame.ScrollBar
	if not sb then return end

	sb:ClearAllPoints()
	sb:SetPoint("TOPRIGHT", scrollFrame, "TOPRIGHT", 14, -14)
	sb:SetPoint("BOTTOMRIGHT", scrollFrame, "BOTTOMRIGHT", 14, 14)
	sb:SetWidth(12)

	-- 스크롤 트랙 어두운 배경
	local track = sb:CreateTexture(nil, "BACKGROUND")
	track:SetTexture("Interface\\Buttons\\WHITE8X8")
	track:SetVertexColor(0.08, 0.09, 0.11, 0.95)
	track:SetAllPoints(sb)

	-- 썸(드래그 막대) 플랫 스킨
	local thumb = sb:GetThumbTexture()
	if thumb then
		thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
		thumb:SetVertexColor(0.32, 0.36, 0.44, 1)
		thumb:SetWidth(10)
	end

	-- 상/하 버튼 플랫 다크 스킨
	local upBtn = name and _G[name.."ScrollBarScrollUpButton"]
	local downBtn = name and _G[name.."ScrollBarScrollDownButton"]
	for idx, btn in ipairs({ upBtn, downBtn }) do
		if btn then
			btn:SetWidth(12)
			btn:SetHeight(12)
			self:SkinFrame(btn, 0.16, 0.18, 0.22, 1, 0.25, 0.28, 0.35, 1)
			if btn:GetNormalTexture() then btn:GetNormalTexture():SetTexture("") end
			if btn:GetPushedTexture() then btn:GetPushedTexture():SetTexture("") end
			if btn:GetDisabledTexture() then btn:GetDisabledTexture():SetTexture("") end
			local arrow = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
			arrow:SetPoint("CENTER", 0, 0)
			arrow:SetText(idx == 1 and "▲" or "▼")
		end
	end
end
function InvenSimulatorUI:Refresh()
	if self.Reflash then self:Reflash() end
end
