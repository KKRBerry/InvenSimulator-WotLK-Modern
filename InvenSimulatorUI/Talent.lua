local talent = CreateFrame("Frame", "InvenSimulatorTalentFrame", UIParent)
talent:Hide()
talent:SetToplevel(true)
talent:SetScript("OnShow", function(self) self:CreateFrame() end)
InvenSimulatorUI.talentFrame = talent

local _G = _G
local max = _G.max
local min = _G.min
local floor = _G.math.floor
local type = _G.type
local pairs = _G.pairs
local ipairs = _G.ipairs
local unpack = _G.unpack
local tonumber = _G.tonumber
local select = _G.select
local tinsert = _G.table.insert
local GetTalentTabInfo = _G.GetTalentTabInfo
local GetNumTalents = _G.GetNumTalents
local GetTalentInfo = _G.GetTalentInfo
local GetTalentPrereqs = _G.GetTalentPrereqs
local GetTalentLink = _G.GetTalentLink
local GetSpellInfo = _G.GetSpellInfo
local GetItemIcon = _G.GetItemIcon
local GetItemInfo = _G.GetItemInfo
local UnitClass = _G.UnitClass

local LDM = LibStub("LibDropMenu-2.0")
local talentLink = "|cff4e96f7|Htalent:%d:%d|h[%s]|h|r"

local BASE_W = 940
local BASE_H = 600
local ASPECT_RATIO = BASE_W / BASE_H

local function ApplyFlatPanel(f, bgR, bgG, bgB, bgA, brR, brG, brB)
	f:SetBackdrop({
		bgFile = "Interface\\Buttons\\WHITE8X8",
		edgeFile = "Interface\\Buttons\\WHITE8X8",
		edgeSize = 1,
		insets = { left = 0, right = 0, top = 0, bottom = 0 },
	})
	f:SetBackdropColor(bgR or 0.09, bgG or 0.11, bgB or 0.15, bgA or 0.97)
	f:SetBackdropBorderColor(brR or 0.24, brG or 0.29, brB or 0.37, 1)
end

local function ApplyFlatButton(btn, w, h, text)
	if w then btn:SetWidth(w) end
	if h then btn:SetHeight(h) end
	if text then btn:SetText(text) end
	for i = 1, select("#", btn:GetRegions()) do
		local r = select(i, btn:GetRegions())
		if r and r:GetObjectType() == "Texture" then
			r:SetTexture(nil)
			r:Hide()
		end
	end
	ApplyFlatPanel(btn, 0.15, 0.18, 0.24, 1, 0.28, 0.34, 0.44)
	local hl = btn:CreateTexture(nil, "HIGHLIGHT")
	hl:SetTexture("Interface\\Buttons\\WHITE8X8")
	hl:SetVertexColor(1, 1, 1, 0.12)
	hl:SetAllPoints()
	local fs = btn:GetFontString()
	if not fs then
		fs = btn:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		fs:SetPoint("CENTER")
		btn:SetFontString(fs)
	end
	fs:SetFont(STANDARD_TEXT_FONT, 11)
	fs:SetTextColor(0.92, 0.94, 0.98)
	if text then fs:SetText(text) end
	btn:HookScript("OnEnter", function(s)
		s:SetBackdropColor(0.21, 0.26, 0.36, 1)
		s:SetBackdropBorderColor(0.45, 0.65, 0.95, 1)
	end)
	btn:HookScript("OnLeave", function(s)
		s:SetBackdropColor(0.15, 0.18, 0.24, 1)
		s:SetBackdropBorderColor(0.28, 0.34, 0.44, 1)
	end)
end

-- 현재 선택된 시뮬레이션 직업의 특성 데이터 반환 (타 직업도 TalentData.lua 통해 100% 지원)
function talent:GetCurrentClassTree()
	local cls = InvenSimulatorUI.class or UnitClass("player")
	if InvenSimulatorUI.GetClassTalentTree then
		local tree = InvenSimulatorUI:GetClassTalentTree(cls)
		if tree then
			return {
				tabs = { tree[1], tree[2], tree[3] },
				trees = { tree[1] and tree[1].talents, tree[2] and tree[2].talents, tree[3] and tree[3].talents },
			}
		end
	end
	return nil
end

function talent:SyncTalentTabNames()
	local cData = self:GetCurrentClassTree()
	InvenSimulatorUI.talentTabNames = InvenSimulatorUI.talentTabNames or {}
	if cData and cData.tabs then
		for i = 1, 3 do
			InvenSimulatorUI.talentTabNames[i] = (cData.tabs[i] and cData.tabs[i].name) or GetTalentTabInfo(i) or ""
		end
	else
		for i = 1, 3 do
			InvenSimulatorUI.talentTabNames[i] = GetTalentTabInfo(i) or ""
		end
	end
end

local function talentButtonOnEnter(self)
	GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
	if self.spellID then
		local r = self.rank > 0 and self.rank or 1
		local sp = (self.ranks and self.ranks[r]) or self.spellID
		GameTooltip:SetHyperlink("spell:"..sp)
		if self.ranks and self.rank > 0 and self.rank < self.maxRank and self.ranks[self.rank + 1] then
			GameTooltip:AddLine(" ")
			GameTooltip:AddLine("다음 레벨:", 0.2, 1, 0.2)
			local nextTip = GetSpellDescription and GetSpellDescription(self.ranks[self.rank + 1])
			if nextTip and nextTip ~= "" then
				GameTooltip:AddLine(nextTip, 1, 0.82, 0, true)
			end
		end
	elseif self.talentID then
		GameTooltip:SetHyperlink(talentLink:format(self.talentID, self.rank - 1, self.name))
	end
	GameTooltip:Show()
end

local function talentButtonOnClick(self, button)
	if button == "LeftButton" then
		if IsShiftKeyDown() then
			ChatFrame1EditBox:Show()
			if self.spellID then
				local r = self.rank > 0 and self.rank or 1
				local sp = (self.ranks and self.ranks[r]) or self.spellID
				ChatFrame1EditBox:Insert(GetSpellLink(sp) or ("["..(self.name or "").."]"))
			elseif self.talentID then
				ChatFrame1EditBox:Insert(("|cff4e96f7|Htalent:%d:%d|h[%s]|h|r"):format(self.talentID, self.rank - 1, self.name))
			end
		elseif self.rank < self.maxRank then
			InvenSimulatorTalentFrame:LearnTalent(self, 1)
		end
	elseif self.rank > 0 then
		InvenSimulatorTalentFrame:LearnTalent(self, -1)
	end
	talentButtonOnEnter(self)
end

function talent:CreateTalentButton(colFrame, id)
	if colFrame.buttons[id] then return colFrame.buttons[id] end
	local btn = CreateFrame("Button", nil, colFrame.treeArea)
	colFrame.buttons[id] = btn
	btn:SetID(id)
	btn:SetWidth(30)
	btn:SetHeight(30)
	btn:SetScript("OnClick", talentButtonOnClick)
	btn:SetScript("OnEnter", talentButtonOnEnter)
	btn:SetScript("OnLeave", GameTooltip_Hide)
	btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	ApplyFlatPanel(btn, 0.05, 0.06, 0.08, 1, 0.32, 0.36, 0.44)

	local hl = btn:CreateTexture(nil, "HIGHLIGHT")
	hl:SetTexture("Interface\\Buttons\\WHITE8X8")
	hl:SetVertexColor(1, 1, 1, 0.15)
	hl:SetPoint("TOPLEFT", 1, -1)
	hl:SetPoint("BOTTOMRIGHT", -1, 1)

	btn.icon = btn:CreateTexture(nil, "ARTWORK")
	btn.icon:SetPoint("TOPLEFT", 1, -1)
	btn.icon:SetPoint("BOTTOMRIGHT", -1, 1)
	btn.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

	btn.rankBox = CreateFrame("Frame", nil, btn)
	btn.rankBox:SetWidth(24)
	btn.rankBox:SetHeight(13)
	btn.rankBox:SetPoint("BOTTOMRIGHT", 3, -3)
	btn.rankBox:SetFrameLevel(btn:GetFrameLevel() + 2)
	ApplyFlatPanel(btn.rankBox, 0.06, 0.07, 0.10, 0.95, 0.30, 0.35, 0.44)

	btn.rankText = btn.rankBox:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	btn.rankText:SetFont(STANDARD_TEXT_FONT, 9, "OUTLINE")
	btn.rankText:SetPoint("CENTER", 0, 0)

	return btn
end

local function createBranch(colFrame, coord)
	colFrame.numBranch = colFrame.numBranch + 1
	if not colFrame.branchs[colFrame.numBranch] then
		colFrame.branchs[colFrame.numBranch] = colFrame.treeArea:CreateTexture(nil, "BORDER", "TalentBranchTemplate")
	end
	local b = colFrame.branchs[colFrame.numBranch]
	b.coord = coord
	b:ClearAllPoints()
	b:Show()
	return b
end

local function createArrow(button, coord)
	button.arrow = button.arrow or button:CreateTexture(nil, "OVERLAY", "TalentArrowTemplate")
	button.arrow.coord = coord
	button.arrow:ClearAllPoints()
	if coord == "top" then
		button.arrow:SetPoint("CENTER", button, "TOP", 0, 2)
	elseif coord == "right" then
		button.arrow:SetPoint("CENTER", button, "RIGHT", 2, 0)
	else
		button.arrow:SetPoint("CENTER", button, "LEFT", -2, 0)
	end
	button.arrow:SetTexCoord(unpack(TALENT_ARROW_TEXTURECOORDS[coord][-1]))
	button.arrow:Show()
end

function talent:CreateBranch(colFrame, t, c, pt, pc)
	local targetName = colFrame.talentTierColumn[t] and colFrame.talentTierColumn[t][c]
	local parentName = colFrame.talentTierColumn[pt] and colFrame.talentTierColumn[pt][pc]
	if not targetName or not parentName then return end
	local targetBtn = colFrame.buttons[colFrame.talents[targetName]]
	local parentBtn = colFrame.buttons[colFrame.talents[parentName]]
	if not targetBtn or not parentBtn then return end
	local b, b1
	if t == pt and c > pc then
		createArrow(targetBtn, "left")
		b = createBranch(colFrame, "right")
		b:SetPoint("RIGHT", targetBtn, "LEFT")
		b:SetPoint("LEFT", parentBtn, "RIGHT")
		tinsert(targetBtn.lines, b)
	elseif t == pt and c < pc then
		createArrow(targetBtn, "right")
		b = createBranch(colFrame, "left")
		b:SetPoint("LEFT", targetBtn, "RIGHT")
		b:SetPoint("RIGHT", parentBtn, "LEFT")
		tinsert(targetBtn.lines, b)
	elseif c == pc and t > pt then
		createArrow(targetBtn, "top")
		b = createBranch(colFrame, "down")
		b:SetPoint("BOTTOM", targetBtn, "TOP")
		b:SetPoint("TOP", parentBtn, "BOTTOM")
		tinsert(targetBtn.lines, b)
	elseif t > pt and c < pc then
		createArrow(targetBtn, "top")
		b = createBranch(colFrame, "topleft")
		b:SetPoint("TOPLEFT", (c - 1) * 52 + 23, (1 - pt) * 44 - 16)
		tinsert(targetBtn.lines, b)
		b1 = createBranch(colFrame, "right")
		b1:SetPoint("RIGHT", parentBtn, "LEFT")
		b1:SetPoint("LEFT", b, "RIGHT", -2, 0)
		tinsert(targetBtn.lines, b1)
		b1 = createBranch(colFrame, "down")
		b1:SetPoint("BOTTOM", targetBtn, "TOP")
		b1:SetPoint("TOP", b, "BOTTOM", 0, 2)
		tinsert(targetBtn.lines, b1)
	elseif t > pt and c > pc then
		createArrow(targetBtn, "top")
		b = createBranch(colFrame, "topright")
		b:SetPoint("TOPLEFT", (c - 1) * 52 + 23, (1 - pt) * 44 - 16)
		tinsert(targetBtn.lines, b)
		b1 = createBranch(colFrame, "right")
		b1:SetPoint("LEFT", parentBtn, "RIGHT")
		b1:SetPoint("RIGHT", b, "LEFT", 2, 0)
		tinsert(targetBtn.lines, b1)
		b1 = createBranch(colFrame, "down")
		b1:SetPoint("BOTTOM", targetBtn, "TOP")
		b1:SetPoint("TOP", b, "BOTTOM", 0, 2)
		tinsert(targetBtn.lines, b1)
	end
end

function talent:CreateFrame()
	if self.created then
		self:RefreshForClassChange()
		return
	end
	self.created = true

	self:SetFrameLevel(InvenSimulatorUI:GetFrameLevel() + 5)
	self.levelElements = {}
	self.columns = {}

	self:SetToplevel(true)
	self:EnableMouse(true)
	self:SetClampedToScreen(true)
	self:SetMovable(true)
	self:SetResizable(true)
	self:SetMinResize(752, 480)
	self:SetMaxResize(1410, 900)
	self:RegisterForDrag("LeftButton")
	self:SetScript("OnDragStart", self.StartMoving)
	self:SetScript("OnDragStop", function(s)
		s:StopMovingOrSizing()
		InvenSimulatorUI.db.talentPos[1], _, _, InvenSimulatorUI.db.talentPos[2], InvenSimulatorUI.db.talentPos[3] = s:GetPoint()
	end)

	local savedW = InvenSimulatorUI.db.talentWidth or BASE_W
	local savedH = floor(savedW / ASPECT_RATIO + 0.5)
	self:SetWidth(savedW)
	self:SetHeight(savedH)
	self:ClearAllPoints()
	self:SetPoint(unpack(InvenSimulatorUI.db.talentPos))

	ApplyFlatPanel(self, 0.08, 0.09, 0.12, 0.98, 0.24, 0.29, 0.38)

	self:SetScript("OnShow", function()
		PlaySound("igCharacterInfoOpen")
		self:RefreshForClassChange()
	end)
	self:SetScript("OnHide", function() PlaySound("igCharacterInfoClose") end)

	self.canvas = CreateFrame("Frame", nil, self)
	self.canvas:SetWidth(BASE_W)
	self.canvas:SetHeight(BASE_H)
	self.canvas:SetPoint("TOPLEFT", 0, 0)

	local updatingSize = false
	self:SetScript("OnSizeChanged", function(s, w, h)
		if updatingSize then return end
		updatingSize = true
		local targetH = floor(w / ASPECT_RATIO + 0.5)
		s:SetHeight(targetH)
		InvenSimulatorUI.db.talentWidth = w
		InvenSimulatorUI.db.talentHeight = targetH
		local scale = w / BASE_W
		s.canvas:SetScale(scale > 0 and scale or 1)
		updatingSize = false
	end)

	-- 상단 헤더 바
	self.header = CreateFrame("Frame", nil, self.canvas)
	self.header:SetHeight(30)
	self.header:SetPoint("TOPLEFT", 1, -1)
	self.header:SetPoint("TOPRIGHT", -1, -1)
	ApplyFlatPanel(self.header, 0.11, 0.13, 0.18, 1, 0.22, 0.26, 0.34)

	self.totalSummary = self.header:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	self.totalSummary:SetFont(STANDARD_TEXT_FONT, 11)
	self.totalSummary:SetPoint("CENTER", self.header, "CENTER", -40, 0)

	self.closeButton = CreateFrame("Button", nil, self.header)
	ApplyFlatButton(self.closeButton, 22, 20, "X")
	self.closeButton:SetPoint("RIGHT", -6, 0)
	self.closeButton:SetScript("OnClick", function() self:Hide() end)

	self.resetAll = CreateFrame("Button", nil, self.header)
	ApplyFlatButton(self.resetAll, 96, 21, "전체 특성 초기화")
	self.resetAll:SetPoint("RIGHT", self.closeButton, "LEFT", -8, 0)
	self.resetAll:SetScript("OnClick", function()
		for tKey in pairs(InvenSimulatorCharDB.talents) do
			InvenSimulatorCharDB.talents[tKey] = nil
		end
		InvenSimulatorUI:Calculate()
		self:RefreshAllTrees()
	end)

	self.copy = CreateFrame("Button", nil, self.header)
	ApplyFlatButton(self.copy, 108, 21, "현재 특성 가져오기")
	self.copy:SetPoint("RIGHT", self.resetAll, "LEFT", -6, 0)
	self.copy:SetScript("OnClick", function()
		if InvenSimulatorUI.class == UnitClass("player") then
			InvenSimulatorUI:CopyTalent()
			InvenSimulatorUI:Calculate()
			self:RefreshAllTrees()
		end
	end)

	-- 3개 특성 트리 컬럼 생성
	local colW = 228
	local colGap = 6
	for tabIdx = 1, 3 do
		local col = CreateFrame("Frame", "InvenSimulatorTalentCol"..tabIdx, self.canvas)
		self.columns[tabIdx] = col
		col.tabID = tabIdx
		col.buttons = {}
		col.talents = {}
		col.talentTierColumn = {}
		col.branchs = {}
		col.numBranch = 0

		col:SetWidth(colW)
		col:SetPoint("TOPLEFT", self.header, "BOTTOMLEFT", 8 + (tabIdx - 1) * (colW + colGap), -8)
		col:SetPoint("BOTTOM", self.canvas, "BOTTOM", 0, 14)
		ApplyFlatPanel(col, 0.06, 0.07, 0.10, 1, 0.22, 0.26, 0.34)

		col.hdr = CreateFrame("Frame", nil, col)
		col.hdr:SetHeight(28)
		col.hdr:SetPoint("TOPLEFT", 1, -1)
		col.hdr:SetPoint("TOPRIGHT", -1, -1)
		ApplyFlatPanel(col.hdr, 0.12, 0.14, 0.19, 1, 0.22, 0.26, 0.34)

		col.icon = col.hdr:CreateTexture(nil, "ARTWORK")
		col.icon:SetWidth(18)
		col.icon:SetHeight(18)
		col.icon:SetPoint("LEFT", 6, 0)
		col.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

		col.nameText = col.hdr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
		col.nameText:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
		col.nameText:SetPoint("LEFT", col.icon, "RIGHT", 5, 0)
		col.nameText:SetJustifyH("LEFT")

		col.resetBtn = CreateFrame("Button", nil, col.hdr)
		ApplyFlatButton(col.resetBtn, 40, 19, "초기화")
		col.resetBtn:SetPoint("RIGHT", -4, 0)
		col.resetBtn:SetScript("OnClick", function()
			self:SyncTalentTabNames()
			local prefix = "^"..(InvenSimulatorUI.talentTabNames[tabIdx] or "")..";"
			for tKey in pairs(InvenSimulatorCharDB.talents) do
				if tKey:find(prefix) then
					InvenSimulatorCharDB.talents[tKey] = nil
				end
			end
			InvenSimulatorUI:Calculate()
			self:RefreshAllTrees()
		end)

		col.maxAllBtn = CreateFrame("Button", nil, col.hdr)
		ApplyFlatButton(col.maxAllBtn, 50, 19, "전체찍기")
		col.maxAllBtn:SetPoint("RIGHT", col.resetBtn, "LEFT", -3, 0)
		col.maxAllBtn:SetScript("OnClick", function()
			self:SyncTalentTabNames()
			local tabPrefix = (InvenSimulatorUI.talentTabNames[tabIdx] or "")..";"
			local cData = self:GetCurrentClassTree()
			if cData and cData.trees and cData.trees[tabIdx] then
				for _, tInfo in ipairs(cData.trees[tabIdx]) do
					if not tInfo.inactive and tInfo.ranks and #tInfo.ranks > 0 then
						local tName = GetSpellInfo(tInfo.ranks[1])
						if tName then
							InvenSimulatorCharDB.talents[tabPrefix..tName] = #tInfo.ranks
						end
					end
				end
			else
				local numT = GetNumTalents(tabIdx)
				for i = 1, numT do
					local tName, _, _, _, _, maxR = GetTalentInfo(tabIdx, i)
					if tName and maxR and maxR > 0 then
						InvenSimulatorCharDB.talents[tabPrefix..tName] = maxR
					end
				end
			end
			InvenSimulatorUI:Calculate()
			self:RefreshAllTrees()
		end)

		col.treeArea = CreateFrame("Frame", nil, col)
		col.treeArea:SetPoint("TOPLEFT", col.hdr, "BOTTOMLEFT", 1, -1)
		col.treeArea:SetPoint("BOTTOMRIGHT", col, "BOTTOMRIGHT", -1, 1)

		col.bg = col.treeArea:CreateTexture(nil, "BACKGROUND")
		col.bg:SetAllPoints()
		col.bg:SetAlpha(0.24)
	end

	self:CreateGlyphPanel()

	self.resizer = CreateFrame("Button", nil, self)
	self.resizer:SetWidth(16)
	self.resizer:SetHeight(16)
	self.resizer:SetPoint("BOTTOMRIGHT", -2, 2)
	self.resizer:SetFrameLevel(self:GetFrameLevel() + 20)
	self.resizer.tex = self.resizer:CreateTexture(nil, "OVERLAY")
	self.resizer.tex:SetAllPoints()
	self.resizer.tex:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
	self.resizer:SetScript("OnEnter", function(s)
		s.tex:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
		GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
		GameTooltip:AddLine("드래그하여 비율 고정 창 크기 조절")
		GameTooltip:Show()
	end)
	self.resizer:SetScript("OnLeave", function(s)
		s.tex:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
		GameTooltip:Hide()
	end)
	self.resizer:SetScript("OnMouseDown", function(s, button)
		if button == "LeftButton" then
			s.tex:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
			self:StartSizing("BOTTOMRIGHT")
		end
	end)
	self.resizer:SetScript("OnMouseUp", function(s)
		s.tex:SetTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
		self:StopMovingOrSizing()
		InvenSimulatorUI.db.talentPos[1], _, _, InvenSimulatorUI.db.talentPos[2], InvenSimulatorUI.db.talentPos[3] = self:GetPoint()
	end)

	tinsert(UISpecialFrames, "InvenSimulatorTalentFrame")
	self:RefreshForClassChange()
	self.canvas:SetScale(savedW / BASE_W)
	InvenSimulatorUI:ShowTop(self)
end

function talent:RefreshForClassChange()
	self:SyncTalentTabNames()
	local cls = InvenSimulatorUI.class or UnitClass("player")
	if self.copy then
		if cls == UnitClass("player") then
			self.copy:Enable()
			self.copy:SetAlpha(1)
		else
			self.copy:Disable()
			self.copy:SetAlpha(0.45)
		end
	end
	if self.glyph then
		self:RebuildGlyphMenus()
		for i = 1, 6 do
			self:SetGlyph(i, InvenSimulatorUI.db.glyphs[i], true)
		end
		if self.glyph.copyAll then
			if cls == UnitClass("player") then
				self.glyph.copyAll:Enable()
				self.glyph.copyAll:SetAlpha(1)
			else
				self.glyph.copyAll:Disable()
				self.glyph.copyAll:SetAlpha(0.45)
			end
		end
	end
	self:RefreshAllTrees()
end

function talent:BuildTreeColumn(tabIdx)
	local col = self.columns[tabIdx]
	if not col then return end

	for p in pairs(col.talents) do col.talents[p] = nil end
	for p in pairs(col.talentTierColumn) do
		for v in pairs(col.talentTierColumn[p]) do
			col.talentTierColumn[p][v] = nil
		end
	end

	local cData = self:GetCurrentClassTree()
	local tabInfo = cData and cData.tabs and cData.tabs[tabIdx]
	local treeData = cData and cData.trees and cData.trees[tabIdx]

	if tabInfo and treeData then
		col.tabName = tabInfo.name or ""
		local firstIcon = "Interface\\Icons\\INV_Misc_QuestionMark"
		for _, tEntry in ipairs(treeData) do
			if not tEntry.inactive and tEntry.ranks and tEntry.ranks[1] then
				firstIcon = select(3, GetSpellInfo(tEntry.ranks[1])) or firstIcon
				break
			end
		end
		col.icon:SetTexture(firstIcon)
		if tabInfo.background then
			col.bg:SetTexture("Interface\\TalentFrame\\"..tabInfo.background.."-TopLeft")
		end

		local btnIdx = 0
		col.numBranch = 0
		local indexToBtnIdx = {}

		for rawIdx, tEntry in ipairs(treeData) do
			if not tEntry.inactive and tEntry.ranks and tEntry.ranks[1] then
				btnIdx = btnIdx + 1
				indexToBtnIdx[rawIdx] = btnIdx
				local btn = self:CreateTalentButton(col, btnIdx)
				local sp1 = tEntry.ranks[1]
				local name, _, icon = GetSpellInfo(sp1)
				name = name or ("특성 #"..sp1)
				local tier = tEntry.row
				local column = (tEntry.column or tEntry.col)
				local maxRank = #tEntry.ranks
				local rank = InvenSimulatorCharDB.talents[(InvenSimulatorUI.talentTabNames[tabIdx] or col.tabName)..";"..name] or 0

				btn.tabID = tabIdx
				btn.name = name
				btn.rank = rank
				btn.maxRank = maxRank
				btn.tier = tier
				btn.spellID = sp1
				btn.ranks = tEntry.ranks
				btn.talentID = nil
				btn.icon:SetTexture(icon or "Interface\\Icons\\INV_Misc_QuestionMark")
				btn:ClearAllPoints()
				btn:SetPoint("TOPLEFT", col.treeArea, "TOPLEFT", (column - 1) * 52 + 19, (1 - tier) * 44 - 16)
				btn:Show()

				col.talents[name] = btnIdx
				col.talentTierColumn[tier] = col.talentTierColumn[tier] or {}
				col.talentTierColumn[tier][column] = name

				if btn.lines then
					for p in pairs(btn.lines) do btn.lines[p] = nil end
				end
				if btn.arrow then btn.arrow:Hide() end
			end
		end

		-- 선행 특성 화살표 연결
		for rawIdx, tEntry in ipairs(treeData) do
			local bIdx = indexToBtnIdx[rawIdx]
			if bIdx and tEntry.req and treeData[tEntry.req] then
				local pEntry = treeData[tEntry.req]
				local btn = col.buttons[bIdx]
				btn.lines = btn.lines or {}
				btn.dep = indexToBtnIdx[tEntry.req]
				self:CreateBranch(col, tEntry.row, tEntry.column or tEntry.col, pEntry.row, pEntry.column or pEntry.col)
			elseif bIdx then
				col.buttons[bIdx].dep = nil
			end
		end

		col.numTalents = btnIdx
		for i = btnIdx + 1, #col.buttons do
			col.buttons[i]:Hide()
		end
		for i = col.numBranch + 1, #col.branchs do
			col.branchs[i]:Hide()
		end
	else
		-- 폴백: 기본 Blizzard API
		local tabName, tabIcon, _, background = GetTalentTabInfo(tabIdx)
		col.tabName = tabName or ""
		col.icon:SetTexture(tabIcon)
		if background then
			col.bg:SetTexture("Interface\\TalentFrame\\"..background.."-TopLeft")
		end

		local numTalents = GetNumTalents(tabIdx)
		col.numTalents = numTalents
		col.numBranch = 0

		for i = 1, numTalents do
			local btn = self:CreateTalentButton(col, i)
			local name, icon, tier, column, _, maxRank = GetTalentInfo(tabIdx, i)
			local ptier, pcolumn = GetTalentPrereqs(tabIdx, i)
			local rank = InvenSimulatorCharDB.talents[(InvenSimulatorUI.talentTabNames[tabIdx] or "")..";"..name] or 0

			btn.tabID = tabIdx
			btn.name = name
			btn.rank = rank
			btn.maxRank = maxRank
			btn.tier = tier
			btn.spellID = nil
			btn.ranks = nil
			btn.talentID = tonumber(GetTalentLink(tabIdx, i):match("talent:(%d+)"))
			btn.icon:SetTexture(icon)
			btn:ClearAllPoints()
			btn:SetPoint("TOPLEFT", col.treeArea, "TOPLEFT", (column - 1) * 52 + 19, (1 - tier) * 44 - 16)
			btn:Show()

			col.talents[name] = i
			col.talentTierColumn[tier] = col.talentTierColumn[tier] or {}
			col.talentTierColumn[tier][column] = name

			if btn.lines then
				for p in pairs(btn.lines) do btn.lines[p] = nil end
			end
			if btn.arrow then btn.arrow:Hide() end

			if ptier and col.talentTierColumn[ptier] and pcolumn and col.talentTierColumn[ptier][pcolumn] then
				btn.lines = btn.lines or {}
				btn.dep = col.talents[col.talentTierColumn[ptier][pcolumn]]
				self:CreateBranch(col, tier, column, ptier, pcolumn)
			else
				btn.dep = nil
			end
		end

		for i = numTalents + 1, #col.buttons do
			col.buttons[i]:Hide()
		end
		for i = col.numBranch + 1, #col.branchs do
			col.branchs[i]:Hide()
		end
	end
end

function talent:UpdateTreeColumnVisuals(tabIdx)
	local col = self.columns[tabIdx]
	if not col then return end
	local spent = self:GetSpentPoints(tabIdx)
	col.nameText:SetFormattedText("%s |cffffd200(%d)|r", col.tabName or "", spent)

	for i = 1, (col.numTalents or 0) do
		local btn = col.buttons[i]
		if btn and btn:IsShown() then
			if btn.rank == btn.maxRank then
				btn.icon:SetDesaturated(nil)
				btn:SetBackdropBorderColor(1, 0.82, 0, 1)
				btn.rankText:SetTextColor(1, 0.82, 0)
			elseif btn.rank > 0 then
				btn.icon:SetDesaturated(nil)
				btn:SetBackdropBorderColor(0.2, 0.9, 0.2, 1)
				btn.rankText:SetTextColor(0.2, 1, 0.2)
			else
				btn.icon:SetDesaturated(nil)
				btn:SetBackdropBorderColor(0.32, 0.36, 0.44, 1)
				btn.rankText:SetTextColor(0.85, 0.88, 0.94)
			end
			btn.rankText:SetFormattedText("%d/%d", btn.rank, btn.maxRank)

			if btn.arrow and btn.arrow:IsShown() then
				local branchState = (btn.rank > 0 or (btn.dep and col.buttons[btn.dep] and col.buttons[btn.dep].rank == col.buttons[btn.dep].maxRank)) and 1 or -1
				btn.arrow:SetTexCoord(unpack(TALENT_ARROW_TEXTURECOORDS[btn.arrow.coord][branchState]))
				if btn.lines then
					for _, texture in pairs(btn.lines) do
						texture:SetTexCoord(unpack(TALENT_BRANCH_TEXTURECOORDS[texture.coord][branchState]))
					end
				end
			end
		end
	end
end

function talent:RefreshAllTrees()
	self:SyncTalentTabNames()
	local p1 = self:GetSpentPoints(1)
	local p2 = self:GetSpentPoints(2)
	local p3 = self:GetSpentPoints(3)
	for i = 1, 3 do
		self:BuildTreeColumn(i)
		self:UpdateTreeColumnVisuals(i)
	end
	if self.totalSummary then
		self.totalSummary:SetFormattedText("투자 포인트: |cffffffff%d / %d / %d|r  (합계: |cff66ff99%d|r)", p1, p2, p3, p1 + p2 + p3)
	end
end

function talent:LearnTalent(button, add)
	local tabIdx = button.tabID
	local nextRank = button.rank + add
	if nextRank < 0 or nextRank > button.maxRank then return end

	self:SyncTalentTabNames()
	button.rank = nextRank
	local key = (InvenSimulatorUI.talentTabNames[tabIdx] or "")..";"..button.name
	InvenSimulatorCharDB.talents[key] = nextRank > 0 and nextRank or nil

	self:UpdateTreeColumnVisuals(tabIdx)
	local p1, p2, p3 = self:GetSpentPoints(1), self:GetSpentPoints(2), self:GetSpentPoints(3)
	if self.totalSummary then
		self.totalSummary:SetFormattedText("투자 포인트: |cffffffff%d / %d / %d|r  (합계: |cff66ff99%d|r)", p1, p2, p3, p1 + p2 + p3)
	end
	InvenSimulatorUI:Calculate()
end

function talent:GetSpentPoints(id)
	self:SyncTalentTabNames()
	local tName = InvenSimulatorUI.talentTabNames and InvenSimulatorUI.talentTabNames[id]
	if tName and tName ~= "" then
		local count = 0
		for p, v in pairs(InvenSimulatorCharDB.talents) do
			if p:find("^"..tName..";") then
				count = count + v
			end
		end
		return count
	else
		return 0
	end
end

function talent:GetTalentTabName(id)
	self:SyncTalentTabNames()
	return (InvenSimulatorUI.talentTabNames and InvenSimulatorUI.talentTabNames[id]) or GetTalentTabInfo(id) or ""
end

local majorGlyphMenu, minorGlyphMenu

function talent:RebuildGlyphMenus()
	if not self.glyph then return end
	local cls = InvenSimulatorUI.class or UnitClass("player")
	local majorGlyphList = InvenSimulatorUI.database.majorGlyphList[cls] or {}
	local minorGlyphList = InvenSimulatorUI.database.minorGlyphList[cls] or {}

	local function setGlyph(slot, id)
		InvenSimulatorTalentFrame:SetGlyph(slot, id)
		LDM:CloseMenu(1)
	end

	majorGlyphMenu = { type = "group", name = "주 문양", args = {} }
	for i, id in ipairs(majorGlyphList) do
		if self.glyph.itemToSpell[id] then
			majorGlyphMenu.args[i] = {
				type = "execute",
				order = i,
				name = GetSpellInfo(self.glyph.itemToSpell[id]),
				icon = GetItemIcon(id),
				link = "item:"..id,
				arg2 = self.glyph.itemToSpell[id],
				func = setGlyph,
			}
		end
	end
	majorGlyphMenu.args.none = { type = "execute", order = 100, name = "문양 제거", desc = "현재 문양을 제거합니다.", func = setGlyph }
	LDM:RegisterMenu("ItemItemCompare2MajorGlyph", majorGlyphMenu)

	minorGlyphMenu = { type = "group", name = "보조 문양", args = {} }
	for i, id in ipairs(minorGlyphList) do
		if self.glyph.itemToSpell[id] then
			minorGlyphMenu.args[i] = {
				type = "execute",
				order = i,
				name = GetSpellInfo(self.glyph.itemToSpell[id]),
				icon = GetItemIcon(id),
				link = "item:"..id,
				arg2 = self.glyph.itemToSpell[id],
				func = setGlyph,
			}
		end
	end
	minorGlyphMenu.args.none = { type = "execute", order = 100, name = "문양 제거", desc = "현재 문양을 제거합니다.", func = setGlyph }
	LDM:RegisterMenu("ItemItemCompare2MinorGlyph", minorGlyphMenu)
end

function talent:CreateGlyphPanel()
	self.glyph = CreateFrame("Frame", "InvenSimulatorGlyphFrame", self.canvas)
	self.glyph:SetPoint("TOPLEFT", self.columns[3], "TOPRIGHT", 8, 0)
	self.glyph:SetPoint("BOTTOMRIGHT", self.canvas, "BOTTOMRIGHT", -8, 14)
	ApplyFlatPanel(self.glyph, 0.06, 0.07, 0.10, 1, 0.22, 0.26, 0.34)

	self.glyph.hdr = CreateFrame("Frame", nil, self.glyph)
	self.glyph.hdr:SetHeight(28)
	self.glyph.hdr:SetPoint("TOPLEFT", 1, -1)
	self.glyph.hdr:SetPoint("TOPRIGHT", -1, -1)
	ApplyFlatPanel(self.glyph.hdr, 0.12, 0.14, 0.19, 1, 0.22, 0.26, 0.34)

	local gTitle = self.glyph.hdr:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	gTitle:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
	gTitle:SetPoint("LEFT", 8, 0)
	gTitle:SetText("|cff88ccff문양 설정|r")

	self.glyph.icons = InvenSimulatorUI.database.glyphIcons
	self.glyph.spellToItem = InvenSimulatorUI.database.glyphSpellToItem
	self.glyph.itemToSpell = InvenSimulatorUI.database.glyphItemToSpell
	self.glyph.buttons = {}

	local function buttonOnEnter(s)
		s:SetBackdropBorderColor(0.45, 0.65, 0.95, 1)
		GameTooltip:SetOwner(s, "ANCHOR_RIGHT")
		if s.link then
			if InvenSimulatorGlyphFrame.spellToItem[s.link] then
				GameTooltip:SetHyperlink("item:"..InvenSimulatorGlyphFrame.spellToItem[s.link])
			else
				GameTooltip:SetHyperlink("spell:"..s.link)
			end
		else
			GameTooltip:AddLine(s.isMajor and "주 문양 슬롯 (클릭하여 선택)" or "보조 문양 슬롯 (클릭하여 선택)")
		end
		GameTooltip:Show()
	end
	local function buttonOnLeave(s)
		s:SetBackdropBorderColor(0.24, 0.29, 0.38, 1)
		GameTooltip:Hide()
	end
	local function buttonOnClick(s)
		if IsShiftKeyDown() and s.link then
			LDM:CloseMenu(1)
			ChatFrame1EditBox:Show()
			ChatFrame1EditBox:Insert(select(2, GetItemInfo(InvenSimulatorGlyphFrame.spellToItem[s.link])) or "")
		elseif s.isMajor then
			if LDM:IsOpen("ItemItemCompare2MajorGlyph") then
				LDM:CloseMenu(1)
			else
				for p, menu in pairs(majorGlyphMenu.args) do
					menu.arg1 = s:GetID()
					if p ~= "none" and InvenSimulatorUI:HasGlyphs(menu.arg2) then
						menu.hidden = true
					else
						menu.hidden = nil
					end
				end
				LDM:OpenMenu("ItemItemCompare2MajorGlyph", "TOPRIGHT", s, "BOTTOMRIGHT")
			end
		else
			if LDM:IsOpen("ItemItemCompare2MinorGlyph") then
				LDM:CloseMenu(1)
			else
				for p, menu in pairs(minorGlyphMenu.args) do
					menu.arg1 = s:GetID()
					if p ~= "none" and InvenSimulatorUI:HasGlyphs(menu.arg2) then
						menu.hidden = true
					else
						menu.hidden = nil
					end
				end
				LDM:OpenMenu("ItemItemCompare2MinorGlyph", "TOPRIGHT", s, "BOTTOMRIGHT")
			end
		end
	end

	local majorHdr = self.glyph:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	majorHdr:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
	majorHdr:SetText("|cffffb347주 문양|r")
	majorHdr:SetPoint("TOPLEFT", self.glyph.hdr, "BOTTOMLEFT", 8, -10)

	local minorHdr = self.glyph:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	minorHdr:SetFont(STANDARD_TEXT_FONT, 11, "OUTLINE")
	minorHdr:SetText("|cff6bb5ff보조 문양|r")
	minorHdr:SetPoint("TOPLEFT", self.glyph.hdr, "BOTTOMLEFT", 8, -195)

	local majorOrder = { 1, 4, 6 }
	local minorOrder = { 2, 3, 5 }

	for i = 1, 6 do
		local btn = CreateFrame("Button", "InvenSimulatorGlyphFrameGlyph"..i, self.glyph)
		self.glyph.buttons[i] = btn
		btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
		btn:SetID(i)
		btn:SetHeight(44)
		ApplyFlatPanel(btn, 0.12, 0.14, 0.19, 1, 0.24, 0.29, 0.38)
		btn.isMajor = (i == 1 or i == 4 or i == 6)

		btn.iconTex = btn:CreateTexture(nil, "ARTWORK")
		btn.iconTex:SetWidth(28)
		btn.iconTex:SetHeight(28)
		btn.iconTex:SetPoint("LEFT", 6, 0)
		btn.iconTex:SetTexCoord(0.08, 0.92, 0.08, 0.92)

		btn.label = btn:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
		btn.label:SetFont(STANDARD_TEXT_FONT, 11)
		btn.label:SetPoint("LEFT", btn.iconTex, "RIGHT", 8, 0)
		btn.label:SetPoint("RIGHT", -6, 0)
		btn.label:SetJustifyH("LEFT")

		btn:SetScript("OnClick", buttonOnClick)
		btn:SetScript("OnEnter", buttonOnEnter)
		btn:SetScript("OnLeave", buttonOnLeave)
		self:SetGlyph(i, InvenSimulatorUI.db.glyphs[i], true)
	end

	for idx, slotID in ipairs(majorOrder) do
		local btn = self.glyph.buttons[slotID]
		btn:SetPoint("TOPLEFT", self.glyph.hdr, "BOTTOMLEFT", 6, -30 - (idx - 1) * 49)
		btn:SetPoint("RIGHT", -6, 0)
	end
	for idx, slotID in ipairs(minorOrder) do
		local btn = self.glyph.buttons[slotID]
		btn:SetPoint("TOPLEFT", self.glyph.hdr, "BOTTOMLEFT", 6, -215 - (idx - 1) * 49)
		btn:SetPoint("RIGHT", -6, 0)
	end

	self.glyph.clearMajor = CreateFrame("Button", "InvenSimulatorGlyphFrameClearMajor", self.glyph)
	ApplyFlatButton(self.glyph.clearMajor, 102, 22, "주 문양 제거")
	self.glyph.clearMajor:SetPoint("BOTTOMLEFT", 6, 36)
	self.glyph.clearMajor:SetScript("OnClick", function()
		for i = 1, 6 do
			if InvenSimulatorGlyphFrame.buttons[i].isMajor then
				InvenSimulatorTalentFrame:SetGlyph(i, nil, true)
			end
		end
		InvenSimulatorUI:Calculate()
	end)

	self.glyph.clearMinor = CreateFrame("Button", "InvenSimulatorGlyphFrameClearMinor", self.glyph)
	ApplyFlatButton(self.glyph.clearMinor, 102, 22, "보조 문양 제거")
	self.glyph.clearMinor:SetPoint("BOTTOMRIGHT", -6, 36)
	self.glyph.clearMinor:SetScript("OnClick", function()
		for i = 1, 6 do
			if not InvenSimulatorGlyphFrame.buttons[i].isMajor then
				InvenSimulatorTalentFrame:SetGlyph(i, nil, true)
			end
		end
		InvenSimulatorUI:Calculate()
	end)

	self.glyph.clearAll = CreateFrame("Button", "InvenSimulatorGlyphFrameClearAll", self.glyph)
	ApplyFlatButton(self.glyph.clearAll, 102, 22, "모든 문양 제거")
	self.glyph.clearAll:SetPoint("BOTTOMLEFT", 6, 8)
	self.glyph.clearAll:SetScript("OnClick", function()
		for i = 1, 6 do
			InvenSimulatorTalentFrame:SetGlyph(i, nil, true)
		end
		InvenSimulatorUI:Calculate()
	end)

	self.glyph.copyAll = CreateFrame("Button", "InvenSimulatorGlyphFrameCopyAll", self.glyph)
	ApplyFlatButton(self.glyph.copyAll, 102, 22, "현재 문양 복사")
	self.glyph.copyAll:SetPoint("BOTTOMRIGHT", -6, 8)
	self.glyph.copyAll:SetScript("OnClick", function()
		if InvenSimulatorUI.class == UnitClass("player") then
			InvenSimulatorUI:CopyGlyphs()
		end
	end)

	self:RebuildGlyphMenus()
end

function talent:SetGlyph(id, glyphID, skipCalculate)
	InvenSimulatorUI.db.glyphs[id] = glyphID
	if self.glyph and self.glyph.buttons[id] then
		local btn = self.glyph.buttons[id]
		btn.link = glyphID
		if glyphID == nil then
			btn.iconTex:SetTexture(btn.isMajor and "Interface\\Icons\\INV_Glyph_MajorWarrior" or "Interface\\Icons\\INV_Glyph_MinorWarrior")
			btn.iconTex:SetDesaturated(true)
			btn.iconTex:SetAlpha(0.45)
			btn.label:SetText(btn.isMajor and "|cff777e8c비어 있는 주 문양|r" or "|cff777e8c비어 있는 보조 문양|r")
		else
			local itemID = self.glyph.spellToItem and self.glyph.spellToItem[glyphID]
			local icon = (itemID and GetItemIcon(itemID)) or select(3, GetSpellInfo(glyphID)) or "Interface\\Icons\\INV_Misc_QuestionMark"
			local name = GetSpellInfo(glyphID) or "알 수 없는 문양"
			btn.iconTex:SetTexture(icon)
			btn.iconTex:SetDesaturated(nil)
			btn.iconTex:SetAlpha(1)
			btn.label:SetText("|cffeef3fc"..name.."|r")
		end
	end
	if not skipCalculate then
		InvenSimulatorUI:Calculate()
	end
end
