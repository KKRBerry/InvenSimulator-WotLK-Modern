local _G = _G
local ipairs = _G.ipairs
local pairs = _G.pairs
local tonumber = _G.tonumber
local tinsert = _G.table.insert
local tremove = _G.table.remove
local floor = _G.math.floor
local max = _G.math.max

local STAT_SPACING = 3
local LINE_STEP = 16

function InvenSimulatorUI:UpdateModernSetPanel()
	if not self.modernCenterPanel then return end
	local meta, red, yellow, blue, dragonEye = 0, 0, 0, 0, 0
	if type(self.gem) == "string" then
		meta = tonumber(self.gem:match("M(%d+)")) or 0
		red = tonumber(self.gem:match("R(%d+)")) or 0
		yellow = tonumber(self.gem:match("Y(%d+)")) or 0
		blue = tonumber(self.gem:match("B(%d+)")) or 0
	end
	if self.db and self.db.items then
		for slot = 1, 19 do
			local link = self.db.items[slot]
			if link then
				for idx = 1, 4 do
					local gemName = GetItemGem(link, idx)
					if gemName and gemName:find("용의 눈") then
						dragonEye = dragonEye + 1
					end
				end
			end
		end
	end
	self.modernGemText:SetFormattedText(
		"|cffffffff얼개:|r %d  |cffff5555붉은:|r %d  |cffffd100노란:|r %d  |cff4da6ff푸른:|r %d  |cffff80ff용눈:|r %d",
		meta, red, yellow, blue, dragonEye
	)

	if not self.setDetailList or #self.setDetailList == 0 then
		self.modernSetText:SetText("|cff888888착용 중인 세트 아이템이 없습니다.|r")
		if self.modernSetBonusText then self.modernSetBonusText:SetText("") end
		return
	end

	local pieceLines = {}
	local bonusLines = {}
	for _, s in ipairs(self.setDetailList) do
		tinsert(pieceLines, ("|cffffd100%s (%d/%d)|r"):format(s.name, s.cur, s.max))
		for _, p in ipairs(s.pieces) do
			if p.equipped then
				tinsert(pieceLines, (" |cfff8f8f2%s|r"):format(p.name))
			else
				tinsert(pieceLines, (" |cff777777%s|r"):format(p.name))
			end
		end
		tinsert(pieceLines, " ")
		for _, b in ipairs(s.bonuses) do
			if b.active then
				tinsert(bonusLines, ("|cff1eff00%s|r"):format(b.text))
			else
				tinsert(bonusLines, ("|cff777777%s|r"):format(b.text))
			end
		end
	end
	self.modernSetText:SetText(table.concat(pieceLines, "\n"))
	if self.modernSetBonusText then
		self.modernSetBonusText:SetText(table.concat(bonusLines, "\n"))
	end
end

function InvenSimulatorUI:CalcModernGearScore()
	if not self.db or not self.db.items then return 0 end
	local slotMod = {
		[1]=1.0, [2]=0.5625, [3]=0.75, [5]=1.0, [6]=0.75, [7]=1.0, [8]=0.75,
		[9]=0.5625, [10]=0.75, [11]=0.5625, [12]=0.5625, [13]=0.5625, [14]=0.5625,
		[15]=0.5625, [16]=1.0, [17]=1.0, [18]=0.3164
	}
	local total = 0
	for slot, modVal in pairs(slotMod) do
		local link = self.db.items[slot]
		if link then
			local _, _, quality, ilvl, _, _, _, _, equipLoc = GetItemInfo(link)
			if ilvl and ilvl > 0 then
				local qScale = (quality == 5 and 1.3) or (quality == 4 and 1.0) or (quality == 3 and 0.85) or 0.7
				local wMod = (slot == 16 and equipLoc == "INVTYPE_2HWEAPON" and not self.db.items[17]) and 2.0 or modVal
				total = total + (((ilvl - 91.45) / 0.65) * wMod * 1.8618 * qScale)
			end
		end
	end
	return floor(max(total, 0) + 0.5)
end

-- 우측 일체형 패널 (상단 바 바로 아래 -30부터 우측 끝 0, 하단 끝 0까지 여백 없이 밀착)
function InvenSimulatorUI:CreateModernRightPanel()
	if self.modernRightPanel then return end
	local rp = CreateFrame("Frame", nil, self)
	rp:SetPoint("TOPLEFT", self, "TOPLEFT", 734, -30)
	rp:SetPoint("BOTTOMRIGHT", self, "BOTTOMRIGHT", 0, 0)
	self:SkinFrame(rp, 0.135, 0.153, 0.192, 0.98, 0.22, 0.25, 0.31, 1)
	self.modernRightPanel = rp

	-- 상단 요약 영역 (라벨 좌측 정렬 + 수치 우측 끝 정렬)
	local sumBox = CreateFrame("Frame", nil, rp)
	sumBox:SetPoint("TOPLEFT", rp, "TOPLEFT", 0, 0)
	sumBox:SetPoint("TOPRIGHT", rp, "TOPRIGHT", 0, 0)
	sumBox:SetHeight(96)
	self:SkinFrame(sumBox, 0.118, 0.133, 0.165, 1, 0.22, 0.25, 0.31, 1)

	self.modernSummaryText = sumBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	self.modernSummaryText:SetPoint("TOPLEFT", sumBox, "TOPLEFT", 10, -8)
	self.modernSummaryText:SetPoint("BOTTOMRIGHT", sumBox, "BOTTOMRIGHT", -10, 8)
	self.modernSummaryText:SetJustifyH("LEFT")
	self.modernSummaryText:SetJustifyV("TOP")
	self.modernSummaryText:SetSpacing(STAT_SPACING)

	self.modernSummaryRight = sumBox:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
	self.modernSummaryRight:SetPoint("TOPLEFT", sumBox, "TOPLEFT", 10, -8)
	self.modernSummaryRight:SetPoint("BOTTOMRIGHT", sumBox, "BOTTOMRIGHT", -10, 8)
	self.modernSummaryRight:SetJustifyH("RIGHT")
	self.modernSummaryRight:SetJustifyV("TOP")
	self.modernSummaryRight:SetSpacing(STAT_SPACING)

	-- 스크롤 프레임 (아코디언 카드와 스크롤바 사이 여백 0)
	local sf = CreateFrame("ScrollFrame", "InvenSimulatorModernStatScroll", rp, "UIPanelScrollFrameTemplate")
	sf:SetPoint("TOPLEFT", sumBox, "BOTTOMLEFT", 0, 0)
	sf:SetPoint("BOTTOMRIGHT", rp, "BOTTOMRIGHT", -14, 1)
	if self.SkinScrollBar then
		self:SkinScrollBar(sf)
	end

	local content = CreateFrame("Frame", nil, sf)
	content:SetWidth(172)
	content:SetHeight(520)
	sf:SetScrollChild(content)
	self.modernStatContent = content
	self.modernCatFrames = {}

	self.db.statOrder = self.db.statOrder or { "기본 능력치", "근접", "원거리", "주문", "방어", "저항" }
	for i = #self.db.statOrder, 1, -1 do
		if self.db.statOrder[i] == "일반" then
			tremove(self.db.statOrder, i)
		end
	end
	self.db.statCollapsed = self.db.statCollapsed or {}

	for _, catName in ipairs(self.db.statOrder) do
		local cf = CreateFrame("Frame", nil, content)
		cf:SetWidth(172)
		cf:SetMovable(true)
		cf:EnableMouse(true)
		cf:RegisterForDrag("LeftButton")
		self:SkinFrame(cf, 0.118, 0.133, 0.165, 0.98, 0.20, 0.23, 0.29, 1)
		cf.catName = catName

		local hdr = CreateFrame("Button", nil, cf)
		hdr:SetPoint("TOPLEFT", 0, 0)
		hdr:SetPoint("TOPRIGHT", 0, 0)
		hdr:SetHeight(21)
		hdr:RegisterForDrag("LeftButton")
		self:SkinFrame(hdr, 0.17, 0.19, 0.24, 1, 0.22, 0.25, 0.31, 1)

		local title = hdr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		title:SetPoint("CENTER", 0, 0)
		hdr.title = title

		hdr:SetScript("OnClick", function()
			self.db.statCollapsed[catName] = not self.db.statCollapsed[catName]
			self:UpdateModernStats()
		end)
		hdr:SetScript("OnDragStart", function()
			cf.isDragging = true
			cf:StartMoving()
		end)
		hdr:SetScript("OnDragStop", function()
			cf:StopMovingOrSizing()
			cf.isDragging = nil
			table.sort(self.db.statOrder, function(a, b)
				local fa, fb = self.modernCatFrames[a], self.modernCatFrames[b]
				return (fa:GetTop() or 0) > (fb:GetTop() or 0)
			end)
			self:UpdateModernStats()
		end)

		local leftBody = cf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		leftBody:SetPoint("TOPLEFT", cf, "TOPLEFT", 8, -25)
		leftBody:SetPoint("TOPRIGHT", cf, "TOPRIGHT", -8, -25)
		leftBody:SetJustifyH("LEFT")
		leftBody:SetJustifyV("TOP")
		leftBody:SetSpacing(STAT_SPACING)

		local rightBody = cf:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		rightBody:SetPoint("TOPLEFT", cf, "TOPLEFT", 8, -25)
		rightBody:SetPoint("TOPRIGHT", cf, "TOPRIGHT", -8, -25)
		rightBody:SetJustifyH("RIGHT")
		rightBody:SetJustifyV("TOP")
		rightBody:SetSpacing(STAT_SPACING)

		cf.hdr = hdr
		cf.rows = {}
		cf.GetRow = function(self, idx)
			if not self.rows[idx] then
				local row = CreateFrame("Button", nil, self)
				row:SetHeight(LINE_STEP)
				row:SetPoint("TOPLEFT", self, "TOPLEFT", 6, -24 - (idx - 1) * LINE_STEP)
				row:SetPoint("TOPRIGHT", self, "TOPRIGHT", -6, -24 - (idx - 1) * LINE_STEP)
				local hl = row:CreateTexture(nil, "HIGHLIGHT")
				hl:SetTexture("Interface\\Buttons\\WHITE8X8")
				hl:SetVertexColor(1, 1, 1, 0.08)
				hl:SetAllPoints()
				row.left = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				row.left:SetPoint("LEFT", 2, 0)
				row.left:SetJustifyH("LEFT")
				row.right = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
				row.right:SetPoint("RIGHT", -2, 0)
				row.right:SetJustifyH("RIGHT")
				row:SetScript("OnEnter", function(btn)
					if btn.statName and InvenSimulatorUI.ShowStatTooltip then
						InvenSimulatorUI.ShowStatTooltip(btn)
					elseif btn.tooltipTitle then
						GameTooltip:SetOwner(btn, "ANCHOR_LEFT")
						GameTooltip:AddLine(btn.tooltipTitle, 1, 0.82, 0)
						if btn.tooltipText and btn.tooltipText ~= "" then
							GameTooltip:AddLine(btn.tooltipText, 1, 1, 1, true)
						end
						GameTooltip:Show()
					end
				end)
				row:SetScript("OnLeave", GameTooltip_Hide)
				self.rows[idx] = row
			end
			return self.rows[idx]
		end
		self.modernCatFrames[catName] = cf
	end
end

function InvenSimulatorUI:UpdateModernStats()
	if not self.modernRightPanel then return end
	local t1 = InvenSimulatorTalentFrame and InvenSimulatorTalentFrame:GetSpentPoints(1) or 0
	local t2 = InvenSimulatorTalentFrame and InvenSimulatorTalentFrame:GetSpentPoints(2) or 0
	local t3 = InvenSimulatorTalentFrame and InvenSimulatorTalentFrame:GetSpentPoints(3) or 0
	local ilvl = floor((tonumber(self.specTable["평균 아이템 레벨"]) or 0) + 0.5)
	local gs = self:CalcModernGearScore()
	local hp = floor((tonumber(self.specTable["생명력"]) or 0) + 0.5)
	local mp = floor((tonumber(self.specTable["마나"]) or 0) + 0.5)

	self.modernSummaryText:SetText(
		"|cfff0b90b기어 스코어:|r\n|cfff0b90b아이템 레벨:|r\n|cff40ff40생명력:|r\n|cff4da6ff마나:|r\n|cfff0b90b특성:|r"
	)
	self.modernSummaryRight:SetFormattedText(
		"|cff00ff00%d|r\n|cffffffff%d|r\n|cffffffff%d|r\n|cffffffff%d|r\n|cffffffff%d / %d / %d|r",
		gs, ilvl, hp, mp, t1, t2, t3
	)

	local resistLookup = {}
	if self.resistFrame then
		for i = 1, 5 do
			local rf = self.resistFrame[i]
			if rf and rf.name then
				resistLookup[rf.name] = tonumber(rf.resist) or 0
			end
		end
	end
	local resistKeys = { "비전 저항", "화염 저항", "자연 저항", "냉기 저항", "암흑 저항" }

	local yOffset = 0
	for _, catName in ipairs(self.db.statOrder) do
		local cf = self.modernCatFrames[catName]
		if cf then
			local collapsed = self.db.statCollapsed[catName]
			cf.hdr.title:SetText((collapsed and "|cff888888▶ " or "|cfff0b90b▼ ")..catName.."|r")
			cf:ClearAllPoints()
			cf:SetPoint("TOPLEFT", self.modernStatContent, "TOPLEFT", 0, -yOffset)
			if collapsed then
				for _, r in ipairs(cf.rows) do r:Hide() end
				cf:SetHeight(21)
				yOffset = yOffset + 21
			else
				local rowCount = 0
				if catName == "저항" then
					for _, rKey in ipairs(resistKeys) do
						rowCount = rowCount + 1
						local row = cf:GetRow(rowCount)
						local val = tonumber(resistLookup[rKey] or self.specTable[rKey] or self.specTable[rKey.."력"] or 0) or 0
						row.left:SetText("|cffffd100"..rKey..":|r")
						row.right:SetFormattedText("|cffffffff%d|r", val)
						row.tooltipTitle = rKey.." "..val
						row.tooltipText = "80레벨 대상에게 해당 속성 마법 피해를 줄이거나 저항할 확률을 높입니다."
						row:Show()
					end
				else
					local stats = (self.statDetailList and self.statDetailList[catName]) or {}
					for _, statKey in ipairs(stats) do
						rowCount = rowCount + 1
						local row = cf:GetRow(rowCount)
						row.statName = statKey
						local label = (self.statReplaceValue and self.statReplaceValue[statKey]) or statKey
						local raw = self.specTable[statKey] or 0
						row.left:SetText("|cffffd100"..label..":|r")
						local valStr
						if statKey == "공격력" then
							local minD = self.specTable["주장비 최소 공격력"] or 0
							local maxD = self.specTable["주장비 최대 공격력"] or 0
							valStr = ("%d - %d"):format(minD, maxD)
						elseif statKey == "속도" then
							if self.specTable["보조장비 공격 속도"] then
								valStr = ("%.2f / %.2f"):format(self.specTable["주장비 공격 속도"] or 0, self.specTable["보조장비 공격 속도"])
							else
								valStr = ("%.2f"):format(self.specTable["주장비 공격 속도"] or 0)
							end
						elseif statKey == "원거리 공격력" then
							if self.specTable["원거리 장비 최소 공격력"] then
								valStr = ("%d - %d"):format(self.specTable["원거리 장비 최소 공격력"], self.specTable["원거리 장비 최대 공격력"] or 0)
							else
								valStr = "-"
							end
						elseif statKey == "원거리 속도" then
							if self.specTable["원거리 장비 공격 속도"] then
								valStr = ("%.2f"):format(self.specTable["원거리 장비 공격 속도"])
							else
								valStr = "-"
							end
						elseif statKey == "숙련" and self.specTable["숙련2"] then
							valStr = ("%d / %d"):format(self.specTable["숙련"] or 0, self.specTable["숙련2"])
						elseif type(raw) == "string" then
							valStr = raw
						else
							local pat = (self.statPattern and self.statPattern[statKey]) or "%d"
							valStr = pat:format(tonumber(raw) or 0)
						end
						row.right:SetText("|cffffffff"..valStr.."|r")
						row:Show()
					end
				end
				for i = rowCount + 1, #cf.rows do
					cf.rows[i]:Hide()
				end
				local h = 28 + (rowCount * LINE_STEP)
				cf:SetHeight(h)
				yOffset = yOffset + h
			end
		end
	end
	self.modernStatContent:SetHeight(max(yOffset, 490))
end

hooksecurefunc(InvenSimulatorUI, "CreateFrame", function(self)
	self:ApplyModernLayout()
	self:CreateModernRightPanel()
	self:UpdateModernSetPanel()
	self:UpdateModernStats()
end)

hooksecurefunc(InvenSimulatorUI, "UpdatePlayerHealthAndManaText", function(self)
	if self.UpdateSlotLabels then
		self:UpdateSlotLabels()
	end
	if self.LayoutModernBuffButtons then
		self:LayoutModernBuffButtons()
	end
	self:UpdateModernStats()
	self:UpdateModernSetPanel()
end)

hooksecurefunc(InvenSimulatorUI, "UpdateStatList", function(self)
self:UpdateModernStats()
end)
hooksecurefunc(InvenSimulatorUI, "UpdateClassBuffText", function(self)
	if self.LayoutModernBuffButtons then
		self:LayoutModernBuffButtons()
	end
end)
hooksecurefunc(InvenSimulatorUI, "ApplyBuff", function(self)
	if self.LayoutModernBuffButtons then
		self:LayoutModernBuffButtons()
	end
end)
