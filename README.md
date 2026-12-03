# InvenSimulator-WotLK-Modern

WoW 3.3.5a (리치왕의 분노) 클라이언트용 **InvenSimulator** UI 및 기능 수정 버전

<img width="808" height="548" alt="스크린샷 2026-12-04 041916" src="https://github.com/user-attachments/assets/00348630-963b-48f8-b847-bde176ade3eb" />

* **와우헤드(Wowhead) 장비 플래너 스타일 인터페이스**:
* **실시간 종족·직업 전환 및 장비 필터링** 

---

## 💾 프리셋 추출 및 영구 저장 방법 (`Presets.lua`)

인게임에서 맞춘 세팅을 애드온 자체에 영구 저장해 두면, 다른 PC나 계정으로 애드온 폴더만 옮겨도 기본 프리셋으로 항상 표시됩니다.

### 1단계: 인게임에서 프로필 저장
1. 시뮬레이터에서 종족, 직업, 장비, 보석, 마부, 특성, 문양 등을 세팅합니다.
2. 상단의 **[프로필 저장] → [다른 이름으로 프로필 저장하기]**를 눌러 원하는 이름으로 저장합니다.
3. 채팅창에 **`/reload`**를 입력해 저장 데이터를 파일로 기록합니다.

### 2단계: 저장 파일(`SavedVariables`)에서 데이터 복사
아래 경로의 파일을 메모장 등으로 엽니다.
> `World of Warcraft\WTF\Account\<계정명>\<서버명>\<캐릭터명>\SavedVariables\InvenSimulatorUI.lua`

파일 내부의 `["profiles"] = { ... }` 안에 저장된 해당 프로필 블록을 복사합니다.

```lua
	["언데드사제"] = {
		["race"] = "언데드",
		["class"] = "사제",
		["items"] = {
			-- ...
		},
		-- ...
	}, -- <-- 마지막 쉼표(,)까지 함께 복사
```

### 3단계: `Presets.lua`에 붙여넣기
애드온 폴더(`Interface\AddOns\InvenSimulatorUI\Presets.lua`)를 열고 `InvenSimulatorPresetDB = { ... }` 중괄호 안에 복사한 내용을 붙여 넣습니다.

```lua
InvenSimulatorPresetDB = {
	["언데드사제"] = {
		-- 복사한 데이터 붙여넣기
	}, -- 각 프리셋 블록 끝마다 쉼표(,) 필수

	["인간성기사"] = {
		-- 다음 프리셋 추가 시 동일한 형식으로 이어서 작성
	},
}
```

> **참고**: `Presets.lua`에 등록된 프리셋은 상단 **[현재 프로필 ▼]** 목록에 `[기본] 프로필명`으로 표시되며, 불러온 뒤 수정해 다시 저장하면 개인 저장소(`SavedVariables`)에 별도 보관됩니다.
