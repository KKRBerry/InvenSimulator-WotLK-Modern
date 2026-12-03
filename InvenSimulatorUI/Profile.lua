local _G = _G
local type = _G.type
local pairs = _G.pairs
local ipairs = _G.ipairs
local tinsert = _G.table.insert
local saveValues = { "race", "class", "items", "itemsQuality", "ammo", "tradeSkill", "talents", "glyphs", "buffs", "stance" }

InvenSimulatorPresetDB = InvenSimulatorPresetDB or {}

local LDM = LibStub("LibDropMenu-2.0")

local saveMenu = { type = "group", args = {} }
local listMenu = { type = "group", args = {} }
LDM:RegisterMenu("InvenSimulatorProfileSaveMenu", saveMenu)
LDM:RegisterMenu("InvenSimulatorProfileListMenu", listMenu)

local function getProfileData(name)
	if not name then return nil end
	if InvenSimulatorCharDB and InvenSimulatorCharDB.profiles and InvenSimulatorCharDB.profiles[name] then
		return InvenSimulatorCharDB.profiles[name]
	end
	if InvenSimulatorPresetDB and InvenSimulatorPresetDB[name] then
		return InvenSimulatorPresetDB[name]
	end
	return nil
end

local function showPopup(confirmType, profileName)
	if confirmType == "SAVE" then
		StaticPopupDialogs["INVEN_SIMULATOR_CONFIRM_PROFILE"].text = "정말 %s에 저장하시겠습니까?"
	elseif confirmType == "SAVEAS" then
		StaticPopupDialogs["INVEN_SIMULATOR_CONFIRM_PROFILE"].text = "%s|1은;는; 이미 존재하는 프로필입니다. 덮어쓰시겠습니까?"
	elseif confirmType == "LOAD" then
		StaticPopupDialogs["INVEN_SIMULATOR_CONFIRM_PROFILE"].text = "정말 %s|1을;를; 불러오시겠습니까?"
	elseif confirmType == "DELETE" then
		StaticPopupDialogs["INVEN_SIMULATOR_CONFIRM_PROFILE"].text = "정말 %s|1을;를; 삭제하시겠습니까?"
	else
		return
	end
	local dialog = StaticPopup_Show("INVEN_SIMULATOR_CONFIRM_PROFILE", profileName)
	if dialog then
		dialog.confirmType, dialog.profileName = confirmType, profileName
	end
end

saveMenu.args.save = {
	type = "execute", name = "프로필 저장하기", desc = "현재 세팅을 현재 프로필에 덮어씁니다.", order = 10,
	func = function()
		showPopup("SAVE", InvenSimulatorCharDB.profile)
		LDM:CloseMenu(1)
	end,
	hidden = function() return not InvenSimulatorCharDB.profile end,
}

saveMenu.args.saveas = {
	type = "text", name = "다른 이름으로 프로필 저장하기", order = 20,
	desc = "현재 세팅을 새 이름의 프로필로 저장합니다. 이름 입력 후 엔터키를 누르세요.",
	get = function() return "" end,
	set = function(new)
		new = new and new:trim()
		if new and new ~= "" then
			if InvenSimulatorCharDB.profiles[new] then
				showPopup("SAVEAS", new)
			else
				showPopup("SAVE", new)
			end
		end
		LDM:CloseMenu(1)
	end,
}

local deleteValidate = {}
saveMenu.args.delete = {
	type = "text", name = "프로필 지우기", desc = "선택한 프로필을 삭제합니다.", order = 30, validate = deleteValidate,
	hidden = function()
		for k in pairs(deleteValidate) do deleteValidate[k] = nil end
		for name in pairs(InvenSimulatorCharDB.profiles) do tinsert(deleteValidate, name) end
		sort(deleteValidate)
		return #deleteValidate == 0
	end,
	set = function(name)
		showPopup("DELETE", name)
		LDM:CloseMenu(1)
	end,
}

function InvenSimulatorUI:OpenProfileMenu(button)
	if LDM:IsOpen("InvenSimulatorProfileSaveMenu") then
		LDM:CloseMenu(1)
	else
		LDM:OpenMenu("InvenSimulatorProfileSaveMenu", "TOPLEFT", button, "BOTTOMLEFT", 0, 0)
	end
end

function InvenSimulatorUI:OpenProfileListMenu(button)
	if LDM:IsOpen("InvenSimulatorProfileListMenu") then
		LDM:CloseMenu(1)
		return
	end
	for k in pairs(listMenu.args) do listMenu.args[k] = nil end
	local merged = {}
	if InvenSimulatorPresetDB then
		for name in pairs(InvenSimulatorPresetDB) do merged[name] = "PRESET" end
	end
	if self.db and self.db.profiles then
		for name in pairs(self.db.profiles) do merged[name] = "USER" end
	end
	local names = {}
	for name in pairs(merged) do tinsert(names, name) end
	sort(names)
	if #names == 0 then
		listMenu.args.empty = { type = "execute", name = "|cff888888저장된 프로필 없음|r", order = 1, disabled = true, func = function() end }
	else
		for idx, name in ipairs(names) do
			local label = (merged[name] == "PRESET" and not (self.db.profiles and self.db.profiles[name]))
				and ("|cff66ccff[기본]|r "..name) or name
			listMenu.args[idx] = {
				type = "execute",
				name = label,
				order = idx,
				icon = (self.db.profile == name) and "Interface\\Buttons\\UI-CheckBox-Check" or nil,
				func = function()
					showPopup("LOAD", name)
					LDM:CloseMenu(1)
				end,
			}
		end
	end
	LDM:OpenMenu("InvenSimulatorProfileListMenu", "TOPLEFT", button, "BOTTOMLEFT", 0, 0)
end

StaticPopupDialogs["INVEN_SIMULATOR_CONFIRM_PROFILE"] = {
	text = "", button1 = YES, button2 = NO, hideOnEscape = 1, timeout = 0, exclusive = 1, whileDead = 1,
	OnAccept = function(self)
		if self.confirmType == "SAVE" or self.confirmType == "SAVEAS" then
			InvenSimulatorUI:SaveProfile(self.profileName)
		elseif self.confirmType == "LOAD" then
			InvenSimulatorUI:LoadProfile(self.profileName)
		elseif self.confirmType == "DELETE" then
			InvenSimulatorUI:DeleteProfile(self.profileName)
		end
		InvenSimulatorUI:UpdateProfileName()
	end,
	OnCancel = function() end,
	OnHide = function(self)
		self.confirmType, self.profileName = nil, nil
	end,
}

function InvenSimulatorUI:UpdateProfileName()
	local label = self.db.profile and ("현재 프로필: "..self.db.profile.." ▼") or "현재 프로필: 없음 ▼"
	if self.profileListButton then
		self.profileListButton:SetText(label)
	elseif self.profileName then
		self.profileName:SetText(label)
	end
end

function InvenSimulatorUI:HasProfiles()
	for _ in pairs(self.db.profiles) do return true end
	if InvenSimulatorPresetDB then
		for _ in pairs(InvenSimulatorPresetDB) do return true end
	end
	return false
end

function InvenSimulatorUI:LoadProfile(name)
	local pData = getProfileData(name)
	if pData then
		if pData.race and pData.race ~= self.race then
			self:SetSimRace(pData.race)
		end
		if pData.class and pData.class ~= self.class then
			self:SetSimClass(pData.class)
		end
		for buff in pairs(InvenSimulatorUI.db.buffs) do
			self:SetEnableBuff(buff, nil)
		end
		for _, data in ipairs(saveValues) do
			if data ~= "race" and data ~= "class" then
				if type(pData[data]) == "table" then
					if type(self.db[data]) == "table" then
						for p in pairs(self.db[data]) do
							self.db[data][p] = nil
						end
					else
						self.db[data] = {}
					end
					for p, v in pairs(pData[data]) do
						self.db[data][p] = v
					end
				else
					self.db[data] = pData[data]
				end
			end
		end
		self.db.profile = name
		for i = 1, 19 do
			self:SetItem(i, self.db.items[i], nil, nil)
		end
		self:ModelUpdate()
		self:ScanItem()
		for buff, value in pairs(InvenSimulatorUI.db.buffs) do
			self:SetEnableBuff(buff, value)
		end
		if InvenSimulatorTalentFrame and InvenSimulatorTalentFrame.columns and InvenSimulatorTalentFrame.RefreshAllTrees then
			InvenSimulatorTalentFrame:RefreshAllTrees()
		end
		self:Calculate()
	end
end

function InvenSimulatorUI:SaveProfile(name)
	if name then
		self.db.profiles[name] = self.db.profiles[name] or {}
		self.db.profiles[name].race = self.race
		self.db.profiles[name].class = self.class
		for _, data in ipairs(saveValues) do
			if data ~= "race" and data ~= "class" then
				if type(self.db[data]) == "table" then
					if type(self.db.profiles[name][data]) == "table" then
						for p in pairs(self.db.profiles[name][data]) do
							self.db.profiles[name][data][p] = nil
						end
					else
						self.db.profiles[name][data] = {}
					end
					for p, v in pairs(self.db[data]) do
						self.db.profiles[name][data][p] = v
					end
				else
					self.db.profiles[name][data] = self.db[data]
				end
			end
		end
		self.db.profile = name
	end
end

function InvenSimulatorUI:DeleteProfile(name)
	if name and self.db.profiles[name] then
		self.db.profiles[name] = nil
		if self.db.profile == name then
			self.db.profile = nil
		end
	end
end
