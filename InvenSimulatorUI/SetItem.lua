local _G = _G
local type = _G.type
local tonumber = _G.tonumber
local strtrim = _G.strtrim
local tinsert = _G.table.insert
local ipairs = _G.ipairs
local pairs = _G.pairs
local GetItemInfo = _G.GetItemInfo

local sets, set, piece, maxPiece
local setPiece, setMaxPiece = {}, {}

InvenSimulatorUI.setList = {}
InvenSimulatorUI.setDetailList = {}

local setScanTooltip = CreateFrame("GameTooltip", "InvenSimulatorSetScanTooltip", UIParent, "GameTooltipTemplate")
setScanTooltip:SetOwner(UIParent, "ANCHOR_NONE")

function InvenSimulatorUI:SaveSetInfo()
	for p in pairs(setPiece) do
		setPiece[p] = nil
		setMaxPiece[p] = nil
	end
	for p in pairs(self.setList) do
		self.setList[p] = nil
	end
	for p in pairs(self.setDetailList) do
		self.setDetailList[p] = nil
	end
	if type(self.set) == "string" then
		sets = { ("/"):split(self.set) }
		for _, s in ipairs(sets) do
			set, piece, maxPiece = s:match("(.+)_(%d+)_(%d+)")
			if set then
				tinsert(self.setList, set)
				setPiece[set] = tonumber(piece)
				setMaxPiece[set] = tonumber(maxPiece)
			end
		end
		sort(self.setList)
	end
	self:ScanSetDetails()
	if self.UpdateModernSetPanel then
		self:UpdateModernSetPanel()
	end
end

function InvenSimulatorUI:GetSetItemPiece(setName)
	return setPiece[setName] or 0, setMaxPiece[setName] or 0
end
-- SetItem.lua 상단 로컬 테이블 추가
local holyPalaT10Legs = { [50866] = true, [51166] = true, [51271] = true }

local function GetPieceSlot(pieceName)
	if pieceName:find("머리") or pieceName:find("투구") or pieceName:find("두건") or pieceName:find("면갑") or pieceName:find("왕관") then return 1 end
	if pieceName:find("어깨") or pieceName:find("견갑") then return 3 end
	if pieceName:find("가슴") or pieceName:find("튜닉") or pieceName:find("로브") or pieceName:find("갑옷") or pieceName:find("조끼") or pieceName:find("의복") or pieceName:find("예복") then return 5 end
	if pieceName:find("허리") or pieceName:find("요대") then return 6 end
	if pieceName:find("다리") or pieceName:find("경갑") or pieceName:find("바지") or pieceName:find("킬트") then return 7 end
	if pieceName:find("장화") or pieceName:find("발") or pieceName:find("디딤") then return 8 end
	if pieceName:find("손목") or pieceName:find("팔보호구") then return 9 end
	if pieceName:find("장갑") or pieceName:find("건틀릿") or pieceName:find("손보호대") then return 10 end
	return nil
end

function InvenSimulatorUI:ScanSetDetails()
	if not self.db or not self.db.items then return end
	local scannedSets = {}
	local slotSetName = {}

	for slot = 1, 19 do
		local link = self.db.items[slot]
		if link then
			setScanTooltip:SetOwner(UIParent, "ANCHOR_NONE")
			setScanTooltip:ClearLines()
			setScanTooltip:SetHyperlink(link)
			setScanTooltip:Show()
			for i = 2, setScanTooltip:NumLines() do
				local left = _G["InvenSimulatorSetScanTooltipTextLeft"..i]
				local rawText = left and left:GetText()
				if rawText then
					for _, line in ipairs({ ("\n"):split(rawText) }) do
						local clean = strtrim(line:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
						local sName = clean:match("^(.+)%s*%((%d+)/(%d+)%)$")
						if sName then
							slotSetName[slot] = strtrim(sName)
							break
						end
					end
				end
				if slotSetName[slot] then break end
			end
			setScanTooltip:Hide()
		end
	end

	for slot = 1, 19 do
		local link = self.db.items[slot]
		if link and slotSetName[slot] and not scannedSets[slotSetName[slot]] then
			setScanTooltip:SetOwner(UIParent, "ANCHOR_NONE")
			setScanTooltip:ClearLines()
			setScanTooltip:SetHyperlink(link)
			setScanTooltip:Show()
			local currentSet = nil
			local pieceIndex = 0
			local seenShoulder = false
			for i = 2, setScanTooltip:NumLines() do
				local left = _G["InvenSimulatorSetScanTooltipTextLeft"..i]
				local rawText = left and left:GetText()
				if rawText then
					for _, text in ipairs({ ("\n"):split(rawText) }) do
						local cleanText = strtrim(text:gsub("|c%x%x%x%x%x%x%x%x", ""):gsub("|r", ""))
						local sName, cur, maxP = cleanText:match("^(.+)%s*%((%d+)/(%d+)%)$")
						if sName then
							sName = strtrim(sName)
							scannedSets[sName] = true
							currentSet = {
								name = sName,
								cur = setPiece[sName] or tonumber(cur) or 0,
								max = setMaxPiece[sName] or tonumber(maxP) or 0,
								pieces = {},
								bonuses = {},
							}
							tinsert(self.setDetailList, currentSet)
							pieceIndex = 0
							seenShoulder = false
						elseif currentSet then
							local bonusReq = cleanText:match("%(?(%d+)%)?%s*세트")
							if bonusReq then
								currentSet.inBonuses = true
								bonusReq = tonumber(bonusReq)
								tinsert(currentSet.bonuses, {
									req = bonusReq,
									text = cleanText,
									active = (currentSet.cur >= bonusReq),
								})
							elseif cleanText:find("^내구도") or cleanText:find("^직업:") or cleanText:find("^최소 요구") or cleanText:find("^아이템 레벨") or cleanText:find("^판매 가격") or cleanText:find("^고유 아이템") then
								currentSet = nil
							elseif not currentSet.inBonuses and cleanText ~= "" then
								local pSlot = GetPieceSlot(cleanText)
								local isEq = false
								if pSlot == 3 and seenShoulder then
									local legLink = self.db.items[7]
									local legID = legLink and tonumber(tostring(legLink):match("item:(%d+)") or tostring(legLink):match("^(%d+)$"))
									isEq = (legID ~= nil and holyPalaT10Legs[legID] == true)
								else
									if pSlot == 3 then seenShoulder = true end
									isEq = (pSlot ~= nil and slotSetName[pSlot] == currentSet.name)
								end
								tinsert(currentSet.pieces, {
									name = cleanText,
									equipped = isEq,
								})
							end
						end
					end
				end
			end
			setScanTooltip:Hide()
		end
	end
end
