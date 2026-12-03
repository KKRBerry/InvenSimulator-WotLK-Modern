local _G = _G
local pairs = _G.pairs
local ipairs = _G.ipairs
local unpack = _G.unpack
local tinsert = _G.table.insert
local GetItemInfo = _G.GetItemInfo
local GetItemIcon = _G.GetItemIcon

local itemIndex, name, rariry, level, subType, equipLoc, idx
local nameTable, rariryTable, levelTable, subTypeTable, iconTable = {}, {}, {}, {}, {}
local sortOrder = { ["모두"] = 0, ["판금"] = 1, ["사슬"] = 2, ["가죽"] = 3, ["천"] = 4, ["양손 도검류"] = 5, ["양손 둔기류"] = 6, ["양손 도끼류"] = 7, ["장창류"] = 8, ["지팡이류"] = 9, ["한손 도검류"] = 10, ["한손 둔기류"] = 11, ["한손 도끼류"] = 12, ["단검류"] = 13, ["장착 무기류"] = 14, ["방패"] = 15, ["총기류"] = 16, ["활류"] = 17, ["석궁류"] = 18, ["투척 무기류"] = 19, ["마법봉류"] = 20, ["우상"] = 21, ["토템"] = 22, ["성서"] = 23, ["인장"] = 24, ["기타"] = 25, ["퀘스트"] = 26 }
local sortOrderStat = { ["모두"] = 0, ["힘"] = 1, ["민첩성"] = 2, ["체력"] = 3, ["지능"] = 4, ["정신력"] = 5, ["생명력"] = 6, ["마나"] = 7, ["전투력"] = 10, ["근접 전투력"] = 11, ["원거리 전투력"] = 12, ["변신 상태 전투력"] = 13, ["주문력"] = 14, ["공격력 증가"] = 15, ["치유량 증가"] = 16, ["치명타 및 주문 극대화 적중도"] = 20, ["원거리 치명타 적중도"] = 21, ["근접 치명타 적중도"] = 22, ["주문 극대화 적중도"] = 23, ["가속도"] = 24, ["근접 가속도"] = 25, ["원거리 가속도"] = 26, ["주문 가속도"] = 27, ["적중도"] = 28, ["근접 적중도"] = 29, ["원거리 적중도"] = 30, ["주문 적중도"] = 31, ["숙련도"] = 32, ["방어구 관통력"] = 33, ["주문 관통력"] = 34, ["방어도"] = 35, ["탄력도"] = 36, ["회피 숙련도"] = 37, ["공격 회피 숙련도"] = 38, ["근접 공격 회피 숙련도"] = 39, ["원거리 공격 회피 숙련도"] = 40, ["주문 공격 회피 숙련도"] = 41, ["무기 막기 숙련도"] = 42, ["방어 숙련도"] = 43, ["방패 막기 숙련도"] = 44, ["방패 피해 방어량"] = 45, ["치명타 회피 숙련도"] = 46, ["근접 치명타 회피 숙련도"] = 47, ["원거리 치명타 회피 숙련도"] = 48, ["주문 치명타 회피 숙련도"] = 49, ["생명력 회복량"] = 50, ["마나 회복량"] = 51, ["5초당 생명력 회복량"] = 52, ["5초당 마나 회복량"] = 53, ["5초당 분노 회복량"] = 54, ["5초당 기력 회복량"] = 55, ["5초당 룬 회복량"] = 56, ["5초당 룬 마력 회복량"] = 57, ["5초당 집중 회복량"] = 58, ["5초당 만족도 회복량"] = 59, ["비전 저항력"] = 60, ["화염 저항력"] = 61, ["자연 저항력"] = 62, ["냉기 저항력"] = 63, ["암흑 저항력"] = 64, ["신성 저항력"] = 65, ["비전"] = 66, ["화염"] = 67, ["자연"] = 68, ["냉기"] = 69, ["암흑"] = 70, ["신성"] = 71, ["얼개 보석 홈"] = 80, ["붉은색 보석 홈"] = 81, ["노란색 보석 홈"] = 82, ["푸른색 보석 홈"] = 83, ["다색 보석 홈"] = 84 }

local function SkinDarkDropdown(dd, width)
	UIDropDownMenu_SetWidth(dd, width)
	UIDropDownMenu_JustifyText(dd, "LEFT")
	local name = dd:GetName()
	for _, suffix in ipairs({ "Left", "Middle", "Right" }) do
		local tex = _G[name..suffix]
		if tex then tex:Hide() end
	end
	local bg = CreateFrame("Frame", nil, dd)
	bg:SetPoint("TOPLEFT", 16, -2)
	bg:SetPoint("BOTTOMRIGHT", -16, 6)
	bg:SetFrameLevel(dd:GetFrameLevel())
	InvenSimulatorUI:SkinFrame(bg, 0.08, 0.09, 0.12, 1, 0.25, 0.29, 0.36, 1)
	local btn = _G[name.."Button"]
	if btn then
		btn:ClearAllPoints()
		btn:SetPoint("RIGHT", bg, "RIGHT", -2, 0)
		btn:SetWidth(18)
		btn:SetHeight(18)
	end
	local txt = _G[name.."Text"]
	if txt then
		txt:ClearAllPoints()
		txt:SetPoint("LEFT", bg, "LEFT", 6, 0)
		txt:SetPoint("RIGHT", btn, "LEFT", -2, 0)
	end
end

function InvenSimulatorUI:OpenItemList(id)
	self:ScanItemCache()
	if self.itemDB[id] then
		self:CreateItemListFrame()
		self:ShowTop(self.itemListFrame)
		self.itemListFrame.openSlotID = id
		self.itemListFrame.icon:SetTexture(self.slots[id].backgroundTextureName:gsub(".blp", ""))
		self.itemListFrame.editBox:SetText(SEARCH)
		self.itemListFrame.editBox.search = nil
		self:FirstMakeItemList()
		UIDropDownMenu_Initialize(self.itemListFrame.filterDropdown, self.itemListFrame.filterDropdown.Initialize)
		self:MakeItemList()
	elseif self.itemListFrame then
		self.itemListFrame:Hide()
	end
end

function InvenSimulatorUI:ClearItemListData()
	for p in pairs(self.itemListFrame.data) do
		self.itemListFrame.data[p] = nil
		self.itemListFrame.list[p] = nil
	end
	for p in pairs(nameTable) do
		nameTable[p] = nil
		rariryTable[p] = nil
		levelTable[p] = nil
		subTypeTable[p] = nil
		iconTable[p] = nil
	end
	for p in pairs(self.itemListFrame.subTypes) do
		self.itemListFrame.subTypes[p] = nil
	end
	for p in pairs(self.itemListFrame.hasStats) do
		self.itemListFrame.hasStats[p] = nil
	end
	self.itemListFrame.scroll.bar:SetMinMaxValues(0, 0)
	self.itemListFrame.scroll.bar:SetValue(0)
	self.itemListFrame.scroll.offset = 0
end

function InvenSimulatorUI:FirstMakeItemList()
	self:ClearItemListData()
	idx = self.itemListFrame.openSlotID
	local seen = {}
	for _, list in pairs(self.itemDB) do
		if type(list) == "table" then
			for _, item in ipairs(list) do
				if not seen[item] then
					seen[item] = true
					if self:IsEquipItem("item:"..item) then
						name, _, rariry, level, _, _, subType, _, equipLoc = GetItemInfo(item)
						if name and self.slotsEquipLoc[idx] and self.slotsEquipLoc[idx][equipLoc] and self.itemSubTypes[subType] then
							nameTable[item], rariryTable[item], levelTable[item], subTypeTable[item], iconTable[item] = name, rariry, level, subType, GetItemIcon(item)
							self.itemListFrame.subTypes[subType] = true
							for p, v in pairs(self.itemDataByStat) do
								if v[item] then
									self.itemListFrame.hasStats[p] = true
								end
							end
							tinsert(self.itemListFrame.data, item)
						end
					end
				end
			end
		end
	end
	sort(self.itemListFrame.data, function(a, b)
		if rariryTable[a] > rariryTable[b] then
			return true
		elseif rariryTable[a] == rariryTable[b] then
			if levelTable[a] > levelTable[b] then
				return true
			elseif levelTable[a] == levelTable[b] then
				return nameTable[a] < nameTable[b]
			end
		end
		return false
	end)
	self.itemListFrame.filterDropdown.filter = nil
	for p in pairs(self.itemListFrame.filterDropdown.list) do
		self.itemListFrame.filterDropdown.list[p] = nil
	end
	for s in pairs(self.itemListFrame.subTypes) do
		tinsert(self.itemListFrame.filterDropdown.list, s)
	end
	if #self.itemListFrame.filterDropdown.list > 1 then
		sort(self.itemListFrame.filterDropdown.list, function(a, b)
			if sortOrder[a] and sortOrder[b] then
				return sortOrder[a] < sortOrder[b]
			elseif sortOrder[a] then
				return false
			elseif sortOrder[b] then
				return true
			else
				return a < b
			end
		end)
		tinsert(self.itemListFrame.filterDropdown.list, 1, "모두")
		if self.itemListFrame.subTypes[self.maxArmor] then
			self.itemListFrame.filterDropdown.filter = self.maxArmor
		else
			self.itemListFrame.filterDropdown.filter = "모두"
		end
	else
		self.itemListFrame.filterDropdown.filter = self.itemListFrame.filterDropdown.list[1]
	end
	UIDropDownMenu_Initialize(self.itemListFrame.filterDropdown, self.itemListFrame.filterDropdown.Initialize)
	UIDropDownMenu_SetSelectedValue(self.itemListFrame.filterDropdown, self.itemListFrame.filterDropdown.filter)
	for p in pairs(self.itemListFrame.statDropdown.list) do
		self.itemListFrame.statDropdown.list[p] = nil
	end
	for s in pairs(self.itemListFrame.hasStats) do
		tinsert(self.itemListFrame.statDropdown.list, s)
	end
	sort(self.itemListFrame.statDropdown.list, function(a, b)
		if sortOrderStat[a] and sortOrderStat[b] then
			return sortOrderStat[a] < sortOrderStat[b]
		elseif sortOrderStat[a] then
			return false
		elseif sortOrderStat[b] then
			return true
		else
			return a < b
		end
	end)
	tinsert(self.itemListFrame.statDropdown.list, 1, "모두")
	self.itemListFrame.statDropdown.filter = "모두"
	UIDropDownMenu_Initialize(self.itemListFrame.statDropdown, self.itemListFrame.statDropdown.Initialize)
	UIDropDownMenu_SetSelectedValue(self.itemListFrame.statDropdown, self.itemListFrame.statDropdown.filter)
end

function InvenSimulatorUI:MakeItemList(search, filter, statFilter)
	search = search or self.itemListFrame.editBox.search
	filter = filter or self.itemListFrame.filterDropdown.filter
	statFilter = statFilter or self.itemListFrame.statDropdown.filter
	if search == "" or search == SEARCH then search = nil end
	if filter == "모두" then filter = nil end
	if statFilter == "모두" then statFilter = nil end
	if self.itemListFrame.prevSearch ~= search or self.itemListFrame.prevFilter ~= filter or self.itemListFrame.prevStatFilter ~= statFilter then
		self.itemListFrame.prevSearch = search
		self.itemListFrame.prevFilter = filter
		self.itemListFrame.prevStatFilter = statFilter
		self.itemListFrame.scroll.bar:SetMinMaxValues(0, 0)
		self.itemListFrame.scroll.bar:SetValue(0)
		self.itemListFrame.scroll.offset = 0
	end
	for p in pairs(self.itemListFrame.list) do
		self.itemListFrame.list[p] = nil
	end
	for _, item in ipairs(self.itemListFrame.data) do
		if (search and nameTable[item]:find(search, 1, true)) or (not search) then
			if (filter and subTypeTable[item] == filter) or (not filter) then
				if (statFilter and self.itemDataByStat[statFilter] and self.itemDataByStat[statFilter][item]) or (not statFilter) then
					tinsert(self.itemListFrame.list, item)
				end
			end
		end
	end
	self.itemListFrame.title:SetFormattedText("%s (%d)", self.slots[self.itemListFrame.openSlotID].tooltipText, #self.itemListFrame.list)
	self:UpdateItemList()
end

function InvenSimulatorUI:UpdateItemList()
	self = InvenSimulatorUI
	FauxScrollFrame_Update(self.itemListFrame.scroll, #self.itemListFrame.list, 14, 20)
	for i, button in ipairs(self.itemListFrame.items) do
		itemIndex = i + self.itemListFrame.scroll.offset
		if self.itemListFrame.list[itemIndex] then
			button.itemID = self.itemListFrame.list[itemIndex]
			button:SetID(itemIndex)
			button:SetNormalTexture(iconTable[button.itemID])
			button:SetText(self.qualityColorHex[rariryTable[button.itemID]]..nameTable[button.itemID])
			button:Show()
		else
			button:Hide()
		end
	end
end

function InvenSimulatorUI:CreateItemListFrame()
	if not self.itemListFrame then
		local f = CreateFrame("Frame", "InvenSimulatorItemListFrame", UIParent)
		f.levelElements = {}
		f.data, f.list, f.subTypes, f.hasStats = {}, {}, {}, {}
		f:Hide()
		f:SetToplevel(true)
		f:EnableMouse(true)
		f:SetClampedToScreen(true)
		f:SetMovable(true)
		f:RegisterForDrag("LeftButton")
		f:SetScript("OnDragStart", f.StartMoving)
		f:SetScript("OnDragStop", function(self)
			self:StopMovingOrSizing()
			InvenSimulatorUI.db.itemListPos[1], _, _, InvenSimulatorUI.db.itemListPos[2], InvenSimulatorUI.db.itemListPos[3] = self:GetPoint()
		end)
		f:SetWidth(290)
		f:SetHeight(382)
		f:SetPoint(self.db.itemListPos[1], UIParent, self.db.itemListPos[1], self.db.itemListPos[2], self.db.itemListPos[3])
		self:SkinFrame(f, 0.118, 0.133, 0.165, 0.98, 0.24, 0.28, 0.35, 1)
		f:SetScript("OnShow", function() PlaySound("igCharacterInfoOpen") end)
		f:SetScript("OnHide", function()
			PlaySound("igCharacterInfoClose")
			InvenSimulatorUI:ClearItemListData()
		end)

		local topBar = CreateFrame("Frame", nil, f)
		topBar:SetHeight(28)
		topBar:SetPoint("TOPLEFT", 1, -1)
		topBar:SetPoint("TOPRIGHT", -1, -1)
		self:SkinFrame(topBar, 0.15, 0.17, 0.21, 1, 0.22, 0.25, 0.31, 1)

		f.icon = topBar:CreateTexture(nil, "ARTWORK")
		f.icon:SetWidth(20)
		f.icon:SetHeight(20)
		f.icon:SetPoint("LEFT", 8, 0)
		f.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)

		f.title = topBar:CreateFontString(nil, "OVERLAY", "GameFontNormal")
		f.title:SetPoint("LEFT", f.icon, "RIGHT", 8, 0)

		f.closeButton = CreateFrame("Button", nil, topBar)
		f.levelElements[f.closeButton] = 1
		f.closeButton:SetWidth(20)
		f.closeButton:SetHeight(20)
		f.closeButton:SetPoint("RIGHT", -5, 0)
		f.closeButton:SetText("X")
		self:SkinButton(f.closeButton)
		f.closeButton:SetScript("OnClick", function() f:Hide() end)

		f.editBox = CreateFrame("EditBox", "InvenSimulatorItemListFrameSearch", f)
		f.levelElements[f.editBox] = 1
		f.editBox.GetCleanText = function(self) return (self:GetText() or ""):trim() end
		f.editBox:SetAutoFocus(false)
		f.editBox:SetWidth(138)
		f.editBox:SetHeight(22)
		f.editBox:SetPoint("TOPLEFT", topBar, "BOTTOMLEFT", 8, -8)
		f.editBox:SetTextInsets(6, 6, 0, 0)
		self:SkinFrame(f.editBox, 0.07, 0.08, 0.11, 1, 0.25, 0.29, 0.36, 1)
		f.editBox:SetFontObject("ChatFontSmall")
		f.editBox:SetText(SEARCH)
		f.editBox:SetScript("OnEnterPressed", f.editBox.ClearFocus)
		f.editBox:SetScript("OnEscapePressed", f.editBox.ClearFocus)
		f.editBox:SetScript("OnEditFocusLost", function(self)
			self:HighlightText(0, 0)
			self:SetText(self:GetCleanText())
			if self:GetText() == "" then self:SetText(SEARCH) end
		end)
		f.editBox:SetScript("OnEditFocusGained", function(self)
			self:HighlightText()
			if self:GetCleanText() == SEARCH then self:SetText("") end
		end)
		f.editBox:SetScript("OnTextChanged", function(self)
			self.value = self:GetCleanText()
			if self.value == "" or self.value == SEARCH then
				self.search = nil
			else
				self.search = self.value
			end
			InvenSimulatorUI:MakeItemList()
		end)

		local dropdownFunc = function(self)
			self.owner.filter = self.value
			UIDropDownMenu_SetSelectedValue(self.owner, self.value)
			InvenSimulatorUI:MakeItemList()
			InvenSimulatorItemListFrameSearch:ClearFocus()
		end
		local dropdownInitialize = function(self)
			local info = UIDropDownMenu_CreateInfo()
			for _, text in ipairs(self.list) do
				info.text = text
				info.value = text
				info.func = self.func
				info.owner = UIDROPDOWNMENU_OPEN_MENU
				info.checked = self.filter == text and 1 or nil
				UIDropDownMenu_AddButton(info)
			end
		end

		f.filterDropdown = CreateFrame("Frame", "InvenSimulatorItemListFrameFilter", f, "UIDropDownMenuTemplate")
		f.levelElements[f.filterDropdown] = 1
		InvenSimulatorItemListFrameFilterButton:HookScript("OnClick", function() InvenSimulatorItemListFrameSearch:ClearFocus() end)
		f.filterDropdown.list = {}
		f.filterDropdown:SetID(1)
		f.filterDropdown:SetPoint("LEFT", f.editBox, "RIGHT", -10, -2)
		SkinDarkDropdown(f.filterDropdown, 108)
		f.filterDropdown.func = dropdownFunc
		f.filterDropdown.Initialize = dropdownInitialize

		f.refreshButton = CreateFrame("Button", "InvenSimulatorItemListFrameRefreshButton", f)
		f.levelElements[f.refreshButton] = 1
		f.refreshButton:SetWidth(74)
		f.refreshButton:SetHeight(22)
		f.refreshButton:SetText("아이템 갱신")
		f.refreshButton:SetPoint("TOPLEFT", f.editBox, "BOTTOMLEFT", 0, -6)
		self:SkinButton(f.refreshButton, 0.23, 0.51, 0.96)
		f.refreshButton:SetScript("OnClick", function()
			InvenSimulatorUI.hasItemData = nil
			InvenSimulatorUI:OpenItemList(InvenSimulatorUI.itemListFrame.openSlotID)
		end)

		f.statDropdown = CreateFrame("Frame", "InvenSimulatorItemListFrameStatFilter", f, "UIDropDownMenuTemplate")
		f.levelElements[f.statDropdown] = 2
		InvenSimulatorItemListFrameStatFilterButton:HookScript("OnClick", function() InvenSimulatorItemListFrameSearch:ClearFocus() end)
		f.statDropdown.list = {}
		f.statDropdown:SetID(2)
		f.statDropdown:SetPoint("LEFT", f.refreshButton, "RIGHT", -10, -2)
		SkinDarkDropdown(f.statDropdown, 172)
		f.statDropdown.func = dropdownFunc
		f.statDropdown.Initialize = dropdownInitialize

		local listBox = CreateFrame("Frame", nil, f)
		listBox:SetPoint("TOPLEFT", f.refreshButton, "BOTTOMLEFT", 0, -6)
		listBox:SetPoint("BOTTOMRIGHT", f, "BOTTOMRIGHT", -8, 8)
		self:SkinFrame(listBox, 0.08, 0.09, 0.12, 0.98, 0.22, 0.25, 0.31, 1)

		f.scroll = CreateFrame("ScrollFrame", "InvenItemComapre2ItemListFrameScroll", listBox, "ClassTrainerListScrollFrameTemplate")
		f.scroll:SetPoint("TOPLEFT", 4, -4)
		f.scroll:SetPoint("BOTTOMRIGHT", -18, 4)
		f.scroll.bar = InvenItemComapre2ItemListFrameScrollScrollBar
		if f.scroll.bar then
			for _, region in ipairs({ f.scroll:GetRegions() }) do
				if region and region:GetObjectType() == "Texture" then
					region:SetTexture(nil)
					region:Hide()
				end
			end
			for _, region in ipairs({ f.scroll.bar:GetRegions() }) do
				if region and region:GetObjectType() == "Texture" and region ~= f.scroll.bar:GetThumbTexture() then
					region:SetTexture(nil)
					region:Hide()
				end
			end
			f.scroll.bar:ClearAllPoints()
			f.scroll.bar:SetPoint("TOPLEFT", f.scroll, "TOPRIGHT", 4, 0)
			f.scroll.bar:SetPoint("BOTTOMLEFT", f.scroll, "BOTTOMRIGHT", 4, 0)
			f.scroll.bar:SetWidth(8)
			InvenSimulatorUI:SkinFrame(f.scroll.bar, 0.05, 0.06, 0.08, 0.9, 0.20, 0.24, 0.30, 1)
			local sbName = f.scroll.bar:GetName()
			local up = _G[sbName.."ScrollUpButton"]
			local dn = _G[sbName.."ScrollDownButton"]
			if up then up:Hide(); up:SetHeight(0.001) end
			if dn then dn:Hide(); dn:SetHeight(0.001) end
			local thumb = f.scroll.bar:GetThumbTexture()
			if thumb then
				thumb:SetTexture("Interface\\Buttons\\WHITE8X8")
				thumb:SetVertexColor(0.35, 0.42, 0.55, 1)
				thumb:SetWidth(6)
			end
		end

		f.items = {}
		local function buttonOnEnter(self)
			f.scroll.enter = self
			GameTooltip:SetOwner(self, "ANCHOR_RIGHT", 16, 0)
			GameTooltip:SetHyperlink("item:"..self.itemID)
			GameTooltip:Show()
		end
		local function buttonOnDoubleClick(self)
			ClearCursor()
			local link, _, _, _, _, _, _, equipLoc = select(2, GetItemInfo(self.itemID))
			InvenSimulatorUI:SlotHighlighUpdate(equipLoc, link)
			if InvenSimulatorUI:GetEquipableSlot(InvenSimulatorUI.itemListFrame.openSlotID) then
				InvenSimulatorUI:SetItem(InvenSimulatorUI.itemListFrame.openSlotID, link, nil, true)
				InvenSimulatorUI.itemListFrame:Hide()
				InvenSimulatorUI:ModelUpdate()
			end
			InvenSimulatorUI.isHighlightSlot = nil
			for i = 1, 19 do
				InvenSimulatorUI.slots[i]:UnlockHighlight()
			end
		end
		for i = 1, 14 do
			f.items[i] = CreateFrame("Button", "InvenSimulatorItemListFrameButton"..i, listBox)
			f.levelElements[f.items[i]] = 2
			f.items[i].buttonIndex = i
			f.items[i]:SetID(i)
			f.items[i]:SetWidth(246)
			f.items[i]:SetHeight(20)
			local hl = f.items[i]:CreateTexture(nil, "HIGHLIGHT")
			hl:SetTexture("Interface\\Buttons\\WHITE8X8")
			hl:SetVertexColor(0.25, 0.45, 0.78, 0.25)
			hl:SetAllPoints()
			f.items[i]:SetNormalTexture("Interface\\Icons\\Temp")
			f.items[i].normalTexture = f.items[i]:GetNormalTexture()
			f.items[i].normalTexture:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			f.items[i].normalTexture:SetWidth(18)
			f.items[i].normalTexture:SetHeight(18)
			f.items[i].normalTexture:ClearAllPoints()
			f.items[i].normalTexture:SetPoint("LEFT", f.items[i], "LEFT", 2, 0)
			f.items[i]:SetNormalFontObject("GameFontNormalSmall")
			f.items[i]:SetText("아이템")
			f.items[i].text = f.items[i]:GetFontString()
			f.items[i].text:ClearAllPoints()
			f.items[i].text:SetJustifyH("LEFT")
			f.items[i].text:SetWordWrap(false)
			f.items[i].text:SetPoint("LEFT", f.items[i].normalTexture, "RIGHT", 6, 0)
			f.items[i].text:SetPoint("RIGHT", f.items[i], "RIGHT", -2, 0)
			f.items[i]:SetScript("OnEnter", buttonOnEnter)
			f.items[i]:SetScript("OnLeave", GameTooltip_Hide)
			f.items[i]:SetScript("OnDoubleClick", buttonOnDoubleClick)
			if i == 1 then
				f.items[i]:SetPoint("TOPLEFT", f.scroll, "TOPLEFT", 0, 0)
			else
				f.items[i]:SetPoint("TOP", f.items[i - 1], "BOTTOM", 0, 0)
			end
		end
		f.scroll:SetScript("OnVerticalScroll", function(self, scroll)
			FauxScrollFrame_OnVerticalScroll(self, scroll, 20, InvenSimulatorUI.UpdateItemList)
			if self.enter then buttonOnEnter(self.enter) end
		end)
		self.itemListFrame = f
		tinsert(UISpecialFrames, "InvenSimulatorItemListFrame")
	end
end
