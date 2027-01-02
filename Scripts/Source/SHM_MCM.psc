Scriptname SHM_MCM extends SKI_ConfigBase
{Shieldmates: the settings menu. The values live in SHM_Main, which applies
them again after every load; this script only shows and changes them.}

SHM_Main Property Main Auto

; Option ids of the page on screen; -1 where the page has no such option.
Int[] KeyOptions
Int[] ModifierOptions
Int[] MemberOptions
Int[] ManageOptions
Actor[] Listed
; Reserved for old saves. Never assigned a control.
Int OptionFamily
Int OptionPrevious
Int OptionNext
Int IgnoredStart
Bool Restoring
Int OptionSummons
Int OptionTDM
Int OptionShow
Int OptionCombat
Int OptionEffects
Int OptionPositions
Int OptionPortraits
Int OptionHideOwn
Int OptionOutline
Int OptionTrueHUD
Int OptionStyle
Int OptionSide
Int OptionX
Int OptionY
Int OptionScale
Int OptionRenderer
Int OptionNoBoard
Int OptionSave
Int OptionLoad

Int Function GetVersion()
	Return 3
EndFunction

Event OnConfigInit()
	ModName = "Shieldmates"
	SetPages()
EndEvent

; The list of pages is kept in the save, so an older save has the older list.
Event OnVersionUpdate(Int aiVersion)
	SetPages()
EndEvent

Function SetPages()
	Pages = new String[5]
	Pages[0] = "$SHM_PageSelection"
	Pages[1] = "$SHM_PageKeys"
	Pages[2] = "$SHM_PageBoard"
	Pages[3] = "$SHM_PageGroup"
	Pages[4] = "$SHM_PageIgnored"
EndFunction

;--------------------------------------------------------------
; Pages
;--------------------------------------------------------------

Event OnConfigClose()
	Listed = new Actor[16]
	IgnoredStart = 0
EndEvent

Event OnPageReset(String asPage)
	ForgetOptions()
	SetCursorFillMode(TOP_TO_BOTTOM)
	If !Main.LodestoneReady()
		AddTextOption("$SHM_Unavailable", "", OPTION_FLAG_DISABLED)
		Return
	EndIf
	If asPage == "$SHM_PageKeys"
		KeysOptions()
	ElseIf asPage == "$SHM_PageBoard"
		BoardOptions()
	ElseIf asPage == "$SHM_PageGroup"
		GroupOptions()
	ElseIf asPage == "$SHM_PageIgnored"
		IgnoredOptions()
	Else
		SelectionOptions()
	EndIf
EndEvent

Function ForgetOptions()
	KeyOptions = new Int[10]
	ModifierOptions = new Int[10]
	MemberOptions = new Int[8]
	Int index = 0
	While index < 10
		KeyOptions[index] = -1
		ModifierOptions[index] = -1
		index += 1
	EndWhile
	index = 0
	While index < 8
		MemberOptions[index] = -1
		index += 1
	EndWhile
	Listed = new Actor[16]
	Restoring = False
	ManageOptions = new Int[16]
	index = 0
	While index < 16
		ManageOptions[index] = -1
		index += 1
	EndWhile
	OptionFamily = -1
	OptionPrevious = -1
	OptionNext = -1
	OptionSummons = -1
	OptionTDM = -1
	OptionShow = -1
	OptionCombat = -1
	OptionPositions = -1
	OptionEffects = -1
	OptionPortraits = -1
	OptionHideOwn = -1
	OptionOutline = -1
	OptionTrueHUD = -1
	OptionStyle = -1
	OptionSide = -1
	OptionX = -1
	OptionY = -1
	OptionScale = -1
	OptionRenderer = -1
	OptionNoBoard = -1
	OptionSave = -1
	OptionLoad = -1
EndFunction

Function SelectionOptions()
	AddHeaderOption("$SHM_HeaderGroup")
	OptionSummons = AddToggleOption("$SHM_Summons", Main.IncludeSummons)
	OptionTDM = AddToggleOption("$SHM_TDM", Main.FollowTDMLock, FlagFor(Lodestone.GroupTDMAvailable()))

	SetCursorPosition(1)
	AddHeaderOption("$SHM_HeaderMarks")
	OptionOutline = AddToggleOption("$SHM_Outline", Main.OutlineEnabled)
	OptionTrueHUD = AddToggleOption("$SHM_TrueHUD", Main.TrueHUDEnabled, FlagFor(Lodestone.GroupTrueHUDAvailable()))

	; The fifth row, under both: even places on the left, odd ones on the right.
	Int flag = FlagFor(Main.SettingsAvailable())
	SetCursorPosition(8)
	AddHeaderOption("$SHM_HeaderSettings")
	OptionSave = AddTextOption("$SHM_Save", "", flag)
	SetCursorPosition(11)
	OptionLoad = AddTextOption("$SHM_Load", "", flag)
EndFunction

; Each key on the left, and what is held with it beside it.
Function KeysOptions()
	SetCursorFillMode(LEFT_TO_RIGHT)
	AddHeaderOption("$SHM_HeaderPositionKeys")
	AddHeaderOption("$SHM_HeaderModifiers")
	Int keyIndex = 0
	While keyIndex < 10
		If keyIndex == 4
			AddHeaderOption("$SHM_HeaderActionKeys")
			AddHeaderOption("$SHM_HeaderModifiers")
		EndIf
		KeyOptions[keyIndex] = AddKeyMapOption(KeyLabel(keyIndex), Main.GetKey(keyIndex), OPTION_FLAG_WITH_UNMAP)
		ModifierOptions[keyIndex] = AddMenuOption("$SHM_Modifier", ModifierLabel(Main.GetModifiers(keyIndex)))
		keyIndex += 1
	EndWhile
EndFunction

Function BoardOptions()
	AddHeaderOption("$SHM_HeaderBoard")
	OptionShow = AddToggleOption("$SHM_Show", !Main.BoardOff)
	OptionCombat = AddToggleOption("$SHM_CombatOnly", Main.BoardCombatOnly)
	OptionStyle = AddMenuOption("$SHM_Style", StyleLabel(Main.BoardStyle))
	OptionPositions = AddToggleOption("$SHM_Positions", Main.BoardPositions)
	OptionEffects = AddToggleOption("$SHM_Effects", !Main.BoardEffectsOff)
	; Off, and dimmed, where nobody can make a portrait.
	OptionPortraits = AddToggleOption("$SHM_Portraits", Main.PortraitsOn && Lodestone.LivePortraitAvailable(), FlagFor(Lodestone.LivePortraitAvailable()))
	; Off, and dimmed, where there is nothing of theirs to hide or ours are not shown.
	OptionHideOwn = AddToggleOption("$SHM_HideOwn", !Main.ShowLivePortraits && Main.PortraitsOn && Lodestone.LivePortraitAvailable(), FlagFor(Main.PortraitsOn && Lodestone.LivePortraitAvailable()))

	SetCursorPosition(1)
	AddHeaderOption("$SHM_HeaderPlace")
	OptionSide = AddToggleOption("$SHM_Side", Main.BoardSideBySide)
	If Main.BoardSideBySide
		OptionX = AddSliderOption("$SHM_SideX", Main.BoardSideX, "{0}")
		OptionY = AddSliderOption("$SHM_SideUp", Main.BoardSideUp, "{0}")
	Else
		OptionX = AddSliderOption("$SHM_PosX", Main.BoardX, "{0}")
		OptionY = AddSliderOption("$SHM_PosY", Main.BoardY, "{0}")
	EndIf
	OptionScale = AddSliderOption("$SHM_Scale", Main.BoardScale, "{0}%")
	OptionRenderer = AddMenuOption("$SHM_Renderer", RendererLabel(Main.BoardRenderer))
	If Main.BoardEngine == 0
		OptionNoBoard = AddTextOption("$SHM_NoBoard", "", OPTION_FLAG_DISABLED)
	EndIf
EndFunction

Function GroupOptions()
	Listed = Lodestone.GroupGetMembers()
	AddHeaderOption("$SHM_HeaderFirstFour")
	Int position = 0
	While position < 8
		If position == 4
			SetCursorPosition(1)
			AddHeaderOption("$SHM_HeaderLastFour")
		EndIf
		Actor member = None
		If position < Listed.Length
			member = Listed[position]
		EndIf
		If member != None
			MemberOptions[position] = AddMenuOption(PositionLabel(position), member.GetDisplayName())
		Else
			MemberOptions[position] = AddMenuOption(PositionLabel(position), "$SHM_Free", OPTION_FLAG_DISABLED)
		EndIf
		position += 1
	EndWhile
	SetCursorPosition(10)
	If !Main.GroupFiltersAvailable()
		AddTextOption("$SHM_FilterMissing", "", OPTION_FLAG_DISABLED)
		Return
	EndIf
	SetCursorPosition(12)
	AddHeaderOption("$SHM_IgnoreHere")
	position = 0
	While position < 16 && position < Listed.Length
		If position == 8
			SetCursorPosition(13)
			AddHeaderOption("$SHM_Others")
		EndIf
		If Listed[position] != None
			ManageOptions[position] = AddTextOption("" + (position + 1) + ". " + Listed[position].GetDisplayName(), "$SHM_Ignore")
		EndIf
		position += 1
	EndWhile
EndFunction

; Keep 16 references at most while the menu is open. Eight per column
; leave room for the heading and both buttons even with a full list.
Function IgnoredOptions()
	If !Main.GroupFiltersAvailable()
		AddTextOption("$SHM_FilterMissing", "", OPTION_FLAG_DISABLED)
		Return
	EndIf
	Actor[] ignored = Lodestone.GroupGetIgnored()
	Int count = ignored.Length
	If count == 0
		IgnoredStart = 0
		AddTextOption("$SHM_NoneIgnored", "", OPTION_FLAG_DISABLED)
		Return
	EndIf
	If IgnoredStart >= count
		Int last = count - 1
		IgnoredStart = (last / 16) * 16
	EndIf
	Restoring = True
	AddHeaderOption("$SHM_PageIgnored")
	SetCursorPosition(1)
	AddHeaderOption("" + (IgnoredStart + 1) + " - " + LastListed(count) + " / " + count)
	SetCursorPosition(2)
	Int index = 0
	While index < 16 && IgnoredStart + index < count
		If index == 8
			SetCursorPosition(3)
		EndIf
		Listed[index] = ignored[IgnoredStart + index]
		If Listed[index] != None
			ManageOptions[index] = AddTextOption("" + (IgnoredStart + index + 1) + ". " + Listed[index].GetDisplayName(), "$SHM_Restore")
		EndIf
		index += 1
	EndWhile
	If count > 16
		SetCursorPosition(18)
		OptionPrevious = AddTextOption("$SHM_Previous", "", FlagFor(IgnoredStart > 0))
		SetCursorPosition(19)
		OptionNext = AddTextOption("$SHM_Next", "", FlagFor(IgnoredStart + 16 < count))
	EndIf
EndFunction

Int Function LastListed(Int aiCount)
	If IgnoredStart + 16 < aiCount
		Return IgnoredStart + 16
	EndIf
	Return aiCount
EndFunction

; D093. An older stack can still call this with False.
Function SetFamily(Bool abFilter)
	Main.ApplyFamilyFilter()
EndFunction

; Index and name alone are not identities. The dialog can outlive a swap,
; a dismissal or even a different actor taking the same name and place.
Function ChangeMember(Int aiIndex)
	If aiIndex < 0 || aiIndex >= Listed.Length || !Main.GroupFiltersAvailable()
		Return
	EndIf
	Actor subject = Listed[aiIndex]
	If subject == None
		ForcePageReset()
		Return
	EndIf
	Bool restore = Restoring
	Int position = aiIndex
	String question = "$SHM_AskIgnore{" + subject.GetDisplayName() + "}"
	If restore
		position += IgnoredStart
		question = "$SHM_AskRestore{" + subject.GetDisplayName() + "}"
	EndIf
	If !ShowMessage(question, True, "$Yes", "$No")
		Return
	EndIf
	Bool same = False
	If restore
		same = SameMember(Lodestone.GroupGetIgnored(), position, subject)
	Else
		same = SameMember(Lodestone.GroupGetMembers(), position, subject)
	EndIf
	If !same
		ShowMessage("$SHM_Changed", False)
	ElseIf Lodestone.GroupSetIgnored(subject, !restore)
		Main.Log("group restore=" + restore + " position=" + (position + 1) + " done=True")
		Main.RefreshBoard()
	Else
		Main.Log("group restore=" + restore + " position=" + (position + 1) + " done=False")
		ShowMessage("$SHM_Refused", False)
	EndIf
	ForcePageReset()
EndFunction

; Do not cast None to an array while choosing a list. The saved menu
; reference must still occupy the same place when confirmation returns.
Bool Function SameMember(Actor[] akList, Int aiPosition, Actor akSubject)
	If akSubject == None || aiPosition < 0 || aiPosition >= akList.Length
		Return False
	EndIf
	Return akList[aiPosition] == akSubject
EndFunction

; The choices in the order they are listed, as Lodestone counts them: 1 Shift,
; 2 Ctrl and 4 Alt, added together.
Int[] Function ModifierChoices()
	Int[] choices = new Int[7]
	choices[0] = 0
	choices[1] = 1
	choices[2] = 2
	choices[3] = 4
	choices[4] = 3
	choices[5] = 5
	choices[6] = 6
	Return choices
EndFunction

String Function ModifierLabel(Int aiModifiers)
	If aiModifiers == 1
		Return "$SHM_ModifierShift"
	ElseIf aiModifiers == 2
		Return "$SHM_ModifierCtrl"
	ElseIf aiModifiers == 4
		Return "$SHM_ModifierAlt"
	ElseIf aiModifiers == 3
		Return "$SHM_ModifierShiftCtrl"
	ElseIf aiModifiers == 5
		Return "$SHM_ModifierShiftAlt"
	ElseIf aiModifiers == 6
		Return "$SHM_ModifierCtrlAlt"
	EndIf
	Return "$SHM_ModifierNone"
EndFunction

String Function RendererLabel(Int aiRenderer)
	If aiRenderer == 1
		Return "$SHM_RendererWeb"
	ElseIf aiRenderer == 2
		Return "$SHM_RendererSMF"
	EndIf
	Return "$SHM_RendererAuto"
EndFunction

Int Function FlagFor(Bool abAvailable)
	If abAvailable
		Return OPTION_FLAG_NONE
	EndIf
	Return OPTION_FLAG_DISABLED
EndFunction

String Function KeyLabel(Int aiAction)
	If aiAction == 0
		Return "$SHM_KeyPosition1"
	ElseIf aiAction == 1
		Return "$SHM_KeyPosition2"
	ElseIf aiAction == 2
		Return "$SHM_KeyPosition3"
	ElseIf aiAction == 3
		Return "$SHM_KeyPosition4"
	ElseIf aiAction == 4
		Return "$SHM_KeyCycle"
	ElseIf aiAction == 5
		Return "$SHM_KeyMostHurt"
	ElseIf aiAction == 6
		Return "$SHM_KeyAimed"
	ElseIf aiAction == 7
		Return "$SHM_KeyClear"
	ElseIf aiAction == 9
		Return "$SHM_KeyMouse"
	EndIf
	Return "$SHM_KeyBoard"
EndFunction

String Function PositionLabel(Int aiPosition)
	If aiPosition == 0
		Return "$SHM_Position1"
	ElseIf aiPosition == 1
		Return "$SHM_Position2"
	ElseIf aiPosition == 2
		Return "$SHM_Position3"
	ElseIf aiPosition == 3
		Return "$SHM_Position4"
	ElseIf aiPosition == 4
		Return "$SHM_Position5"
	ElseIf aiPosition == 5
		Return "$SHM_Position6"
	ElseIf aiPosition == 6
		Return "$SHM_Position7"
	EndIf
	Return "$SHM_Position8"
EndFunction

;--------------------------------------------------------------
; Toggles
;--------------------------------------------------------------

Event OnOptionSelect(Int aiOption)
	If aiOption == OptionSummons
		SetSummons(!Main.IncludeSummons)
	ElseIf aiOption == OptionTDM
		SetTDM(!Main.FollowTDMLock)
	ElseIf aiOption == OptionShow
		SetShow(Main.BoardOff)
	ElseIf aiOption == OptionCombat
		SetCombatOnly(!Main.BoardCombatOnly)
	ElseIf aiOption == OptionPositions
		SetPositions(!Main.BoardPositions)
	ElseIf aiOption == OptionEffects
		SetEffects(Main.BoardEffectsOff)
	ElseIf aiOption == OptionSide
		SetSide(!Main.BoardSideBySide)
	ElseIf aiOption == OptionPortraits
		SetPortraits(!Main.PortraitsOn)
	ElseIf aiOption == OptionHideOwn
		SetHideOwn(Main.ShowLivePortraits)
	ElseIf aiOption == OptionOutline
		SetOutline(!Main.OutlineEnabled)
	ElseIf aiOption == OptionTrueHUD
		SetTrueHUD(!Main.TrueHUDEnabled)
	ElseIf aiOption == OptionPrevious && IgnoredStart >= 16
		IgnoredStart -= 16
		ForcePageReset()
	ElseIf aiOption == OptionNext && IgnoredStart < 112
		IgnoredStart += 16
		ForcePageReset()
	ElseIf ManageOptions.Find(aiOption) >= 0
		ChangeMember(ManageOptions.Find(aiOption))
	ElseIf aiOption == OptionSave
		SaveSettings()
	ElseIf aiOption == OptionLoad
		LoadSettings()
	EndIf
EndEvent

Function SaveSettings()
	If Main.SaveSettings()
		ShowMessage("$SHM_MsgSaved", False)
	Else
		ShowMessage("$SHM_MsgSaveFailed", False)
	EndIf
EndFunction

Function LoadSettings()
	Int keptCount = Main.LoadSettings(True)
	If keptCount < 0
		ShowMessage("$SHM_MsgNoSettings", False)
		Return
	ElseIf keptCount == 0
		ShowMessage("$SHM_MsgLoaded", False)
	Else
		ShowMessage("$SHM_MsgLoadedKept{" + keptCount + "}", False)
	EndIf
	ForcePageReset()
EndFunction

Function SetSummons(Bool abValue)
	Main.IncludeSummons = abValue
	Lodestone.GroupSetIncludeSummons(abValue)
	Main.RefreshBoard()
	SetToggleOptionValue(OptionSummons, abValue)
	Main.Log("config summons=" + abValue)
EndFunction

Function SetTDM(Bool abValue)
	Main.FollowTDMLock = abValue
	Lodestone.GroupSetFollowTDMLock(abValue)
	SetToggleOptionValue(OptionTDM, abValue)
	Main.Log("config tdm=" + abValue)
EndFunction

Function SetShow(Bool abValue)
	If Main.BoardOff == abValue
		Main.ToggleBoard()
	EndIf
	SetToggleOptionValue(OptionShow, abValue)
EndFunction

Function SetCombatOnly(Bool abValue)
	Main.BoardCombatOnly = abValue
	Main.RefreshBoard()
	SetToggleOptionValue(OptionCombat, abValue)
	Main.Log("config combatonly=" + abValue)
EndFunction

Function SetPositions(Bool abValue)
	Main.BoardPositions = abValue
	Main.RefreshBoard()
	SetToggleOptionValue(OptionPositions, abValue)
	Main.Log("config positions=" + abValue)
EndFunction

Function SetEffects(Bool abValue)
	Main.BoardEffectsOff = !abValue
	Main.RefreshBoard()
	SetToggleOptionValue(OptionEffects, abValue)
	Main.Log("config effects=" + abValue)
EndFunction

Function SetPortraits(Bool abValue)
	Main.PortraitsOn = abValue
	Main.RefreshBoard()
	Main.RefreshHideOwn()
	SetToggleOptionValue(OptionPortraits, abValue)
	; Their option follows this one: dimmed while ours are off.
	SetOptionFlags(OptionHideOwn, FlagFor(abValue && Lodestone.LivePortraitAvailable()))
	SetToggleOptionValue(OptionHideOwn, !Main.ShowLivePortraits && abValue && Lodestone.LivePortraitAvailable())
	Main.Log("config portraits=" + abValue)
EndFunction

Function SetHideOwn(Bool abValue)
	Main.ShowLivePortraits = !abValue
	Main.RefreshHideOwn()
	SetToggleOptionValue(OptionHideOwn, abValue)
	Main.Log("config hide-own=" + abValue)
EndFunction

Function SetOutline(Bool abValue)
	Main.OutlineEnabled = abValue
	Main.RefreshOutline()
	SetToggleOptionValue(OptionOutline, abValue)
	Main.Log("config outline=" + abValue)
EndFunction

Function SetTrueHUD(Bool abValue)
	Main.TrueHUDEnabled = abValue
	Main.RefreshTrueHUD()
	SetToggleOptionValue(OptionTrueHUD, abValue)
	Main.Log("config truehud=" + abValue)
EndFunction

;--------------------------------------------------------------
; Sliders
;--------------------------------------------------------------

Function SetSide(Bool abSide)
	If abSide != Main.BoardSideBySide
		Main.BoardSideBySide = abSide
		Main.RestartBoard()
		ForcePageReset()
		Main.Log("config board side=" + abSide)
	EndIf
EndFunction

Event OnOptionSliderOpen(Int aiOption)
	If aiOption == OptionX && Main.BoardSideBySide
		SliderDialog(Main.BoardSideX, 0, -900, 900, 4)
	ElseIf aiOption == OptionY && Main.BoardSideBySide
		SliderDialog(Main.BoardSideUp, 0, -110, 800, 2)
	ElseIf aiOption == OptionX
		SliderDialog(Main.BoardX, 28, 0, 1900, 4)
	ElseIf aiOption == OptionY
		SliderDialog(Main.BoardY, 28, 0, 1000, 4)
	ElseIf aiOption == OptionScale
		SliderDialog(Main.BoardScale, 100, 50, 200, 5)
	EndIf
EndEvent

Function SliderDialog(Int aiValue, Int aiDefault, Int aiMin, Int aiMax, Int aiStep)
	SetSliderDialogStartValue(aiValue)
	SetSliderDialogDefaultValue(aiDefault)
	SetSliderDialogRange(aiMin, aiMax)
	SetSliderDialogInterval(aiStep)
EndFunction

Event OnOptionSliderAccept(Int aiOption, Float afValue)
	SetSlider(aiOption, afValue as Int)
EndEvent

Function SetSlider(Int aiOption, Int aiValue)
	If aiOption == OptionX
		If Main.BoardSideBySide
			Main.BoardSideX = aiValue
		Else
			Main.BoardX = aiValue
		EndIf
		SetSliderOptionValue(aiOption, aiValue, "{0}")
	ElseIf aiOption == OptionY
		If Main.BoardSideBySide
			Main.BoardSideUp = aiValue
		Else
			Main.BoardY = aiValue
		EndIf
		SetSliderOptionValue(aiOption, aiValue, "{0}")
	ElseIf aiOption == OptionScale
		Main.BoardScale = aiValue
		SetSliderOptionValue(aiOption, aiValue, "{0}%")
	Else
		Return
	EndIf
	Main.RefreshBoard()
	If Main.BoardSideBySide
		Main.Log("config board side_x=" + Main.BoardSideX + " side_up=" + Main.BoardSideUp + " scale=" + Main.BoardScale)
	Else
		Main.Log("config board x=" + Main.BoardX + " y=" + Main.BoardY + " scale=" + Main.BoardScale)
	EndIf
EndFunction

;--------------------------------------------------------------
; Keys
;--------------------------------------------------------------

Event OnOptionKeyMapChange(Int aiOption, Int aiKeyCode, String asConflictControl, String asConflictName)
	Int keyIndex = KeyOptions.Find(aiOption)
	If keyIndex < 0
		Return
	EndIf
	String holder = asConflictControl
	If holder != "" && asConflictName != ""
		holder += " (" + asConflictName + ")"
	EndIf
	SetKey(aiOption, keyIndex, aiKeyCode, Main.GetModifiers(keyIndex), holder)
EndEvent

; Tells other menus about the keys we use alone; a combination is nobody else's
; business. They show this text inside a sentence of theirs, where a translation
; key would stay raw.
String Function GetCustomControl(Int aiKeyCode)
	Int keyIndex = Main.FindKeyAction(aiKeyCode, 0)
	If keyIndex < 0
		Return ""
	ElseIf keyIndex < 4
		Return "Select position " + (keyIndex + 1)
	ElseIf keyIndex == 4
		Return "Select the next ally"
	ElseIf keyIndex == 5
		Return "Select the most hurt"
	ElseIf keyIndex == 6
		Return "Select the ally you aim at"
	ElseIf keyIndex == 7
		Return "Clear the selection"
	ElseIf keyIndex == 8
		Return "Show or hide the board"
	EndIf
	Return "Mouse over the board"
EndFunction

; asHolder is who else answers to the bare key, and it only matters to a key used
; alone: a combination is taken from everybody.
Function SetKey(Int aiOption, Int aiAction, Int aiKey, Int aiModifiers, String asHolder)
	If aiKey == Main.GetKey(aiAction) && aiModifiers == Main.GetModifiers(aiAction)
		Return
	EndIf
	Int other = Main.FindKeyAction(aiKey, aiModifiers, aiAction)
	If other >= 0
		ShowMessage("$SHM_MsgKeyTaken{" + KeyLabel(other) + "}", False)
		Return
	EndIf
	If aiKey > 0 && aiModifiers == 0 && asHolder != ""
		If !ShowMessage("$SHM_MsgKeyShared{" + asHolder + "}", True, "$Yes", "$No")
			Return
		EndIf
	EndIf
	Int result = Main.ChangeKey(aiAction, aiKey, aiModifiers)
	If result == -4
		ShowMessage("$SHM_MsgKeyOwned{" + Lodestone.GetChordOwner(aiKey, aiModifiers) + "}", False)
	ElseIf result == -1
		ShowMessage("$SHM_MsgKeyUnusable", False)
	ElseIf result < 0
		ShowMessage("$SHM_MsgKeyRefused{" + result + "}", False)
	Else
		SetKeyMapOptionValue(KeyOptions[aiAction], aiKey, True)
		SetMenuOptionValue(ModifierOptions[aiAction], ModifierLabel(aiModifiers))
		; The hint depends on there being a modifier.
		OnOptionHighlight(aiOption)
	EndIf
EndFunction

Function SetModifiers(Int aiOption, Int aiAction, Int aiModifiers)
	Int scanCode = Main.GetKey(aiAction)
	String holder = ""
	If scanCode > 0
		holder = Input.GetMappedControl(scanCode)
	EndIf
	SetKey(aiOption, aiAction, scanCode, aiModifiers, holder)
EndFunction

;--------------------------------------------------------------
; Lists: who draws the board, what is held with a key, and the
; order of the group
;--------------------------------------------------------------

String Function StyleLabel(Int aiStyle)
	If aiStyle == 1
		Return "$SHM_Banner"
	ElseIf aiStyle == 2
		Return "$SHM_Watch"
	EndIf
	Return "$SHM_Classic"
EndFunction

Function SetStyle(Int aiStyle)
	If aiStyle < 0 || aiStyle > 2 || aiStyle == Main.BoardStyle
		Return
	EndIf
	Main.BoardStyle = aiStyle
	Main.RestartBoard()
	SetMenuOptionValue(OptionStyle, StyleLabel(aiStyle))
	Main.Log("config board style=" + aiStyle)
EndFunction

Event OnOptionMenuOpen(Int aiOption)
	If aiOption == OptionStyle
		String[] styles = new String[3]
		styles[0] = StyleLabel(0)
		styles[1] = StyleLabel(1)
		styles[2] = StyleLabel(2)
		SetMenuDialogOptions(styles)
		SetMenuDialogStartIndex(Main.BoardStyle)
		SetMenuDialogDefaultIndex(0)
		Return
	EndIf
	If aiOption == OptionRenderer
		String[] renderers = new String[3]
		renderers[0] = RendererLabel(0)
		renderers[1] = RendererLabel(1)
		renderers[2] = RendererLabel(2)
		SetMenuDialogOptions(renderers)
		SetMenuDialogStartIndex(Main.BoardRenderer)
		SetMenuDialogDefaultIndex(0)
		Return
	EndIf
	Int keyIndex = ModifierOptions.Find(aiOption)
	If keyIndex >= 0
		ModifierDialog(keyIndex)
		Return
	EndIf
	Int position = MemberOptions.Find(aiOption)
	If position < 0
		Return
	EndIf
	String[] choices = new String[8]
	Int index = 0
	While index < 8
		choices[index] = PositionLabel(index)
		index += 1
	EndWhile
	SetMenuDialogOptions(choices)
	SetMenuDialogStartIndex(position)
	SetMenuDialogDefaultIndex(position)
EndEvent

Function ModifierDialog(Int aiAction)
	Int[] choices = ModifierChoices()
	String[] labels = new String[7]
	Int index = 0
	While index < 7
		labels[index] = ModifierLabel(choices[index])
		index += 1
	EndWhile
	SetMenuDialogOptions(labels)
	SetMenuDialogStartIndex(choices.Find(Main.GetModifiers(aiAction)))
	SetMenuDialogDefaultIndex(choices.Find(Main.DefaultModifiers(aiAction)))
EndFunction

Event OnOptionMenuAccept(Int aiOption, Int aiIndex)
	If aiOption == OptionStyle
		SetStyle(aiIndex)
		Return
	EndIf
	If aiOption == OptionRenderer
		SetRenderer(aiIndex)
		Return
	EndIf
	Int keyIndex = ModifierOptions.Find(aiOption)
	If keyIndex >= 0
		If aiIndex >= 0
			Int[] choices = ModifierChoices()
			SetModifiers(aiOption, keyIndex, choices[aiIndex])
		EndIf
		Return
	EndIf
	Int position = MemberOptions.Find(aiOption)
	If position < 0 || aiIndex < 0 || aiIndex == position
		Return
	EndIf
	Actor[] members = Lodestone.GroupGetMembers()
	If position >= members.Length || position >= Listed.Length || members[position] != Listed[position]
		ForcePageReset()
		Return
	EndIf
	Actor member = members[position]
	If member == None
		Return
	EndIf
	Bool moved = Lodestone.GroupMoveMember(member, aiIndex)
	Main.Log("config move from=" + (position + 1) + " to=" + (aiIndex + 1) + " done=" + moved)
	; No event announces a move.
	Main.RefreshBoard()
	ForcePageReset()
EndEvent

Function SetRenderer(Int aiRenderer)
	If aiRenderer < 0 || aiRenderer == Main.BoardRenderer
		Return
	EndIf
	Main.SetBoardRenderer(aiRenderer)
	Main.Log("config renderer=" + aiRenderer)
	; The line that says nothing can draw the board comes or goes.
	ForcePageReset()
EndFunction

;--------------------------------------------------------------
; Defaults and hints
;--------------------------------------------------------------

Event OnOptionDefault(Int aiOption)
	If aiOption == OptionSummons
		SetSummons(False)
	ElseIf aiOption == OptionTDM
		SetTDM(True)
	ElseIf aiOption == OptionShow
		SetShow(True)
	ElseIf aiOption == OptionCombat
		SetCombatOnly(False)
	ElseIf aiOption == OptionPositions
		SetPositions(False)
	ElseIf aiOption == OptionEffects
		SetEffects(True)
	ElseIf aiOption == OptionPortraits
		SetPortraits(True)
	ElseIf aiOption == OptionHideOwn
		SetHideOwn(True)
	ElseIf aiOption == OptionOutline
		SetOutline(True)
	ElseIf aiOption == OptionTrueHUD
		SetTrueHUD(True)
	ElseIf aiOption == OptionStyle
		SetStyle(0)
	ElseIf aiOption == OptionSide
		SetSide(False)
	ElseIf aiOption == OptionX || aiOption == OptionY
		If Main.BoardSideBySide
			SetSlider(aiOption, 0)
		Else
			SetSlider(aiOption, 28)
		EndIf
	ElseIf aiOption == OptionScale
		SetSlider(aiOption, 100)
	ElseIf aiOption == OptionRenderer
		SetRenderer(0)
	Else
		Int keyIndex = KeyOptions.Find(aiOption)
		If keyIndex >= 0
			Int scanCode = DefaultKey(keyIndex)
			SetKey(aiOption, keyIndex, scanCode, Main.GetModifiers(keyIndex), Input.GetMappedControl(scanCode))
			Return
		EndIf
		keyIndex = ModifierOptions.Find(aiOption)
		If keyIndex >= 0
			SetModifiers(aiOption, keyIndex, Main.DefaultModifiers(keyIndex))
		EndIf
	EndIf
EndEvent

Int Function DefaultKey(Int aiAction)
	If aiAction < 7
		; Keys 1 to 7.
		Return aiAction + 2
	ElseIf aiAction == 7
		; Key 0.
		Return 11
	ElseIf aiAction == 9
		; H.
		Return 35
	EndIf
	; Key 8.
	Return 9
EndFunction

Event OnOptionHighlight(Int aiOption)
	If aiOption == OptionSummons
		SetInfoText("$SHM_HintSummons")
	ElseIf aiOption == OptionTDM
		If Lodestone.GroupTDMAvailable()
			SetInfoText("$SHM_HintTDM")
		Else
			SetInfoText("$SHM_HintTDMMissing")
		EndIf
	ElseIf aiOption == OptionShow
		SetInfoText("$SHM_HintShow")
	ElseIf aiOption == OptionCombat
		SetInfoText("$SHM_HintCombatOnly")
	ElseIf aiOption == OptionStyle
		SetInfoText("$SHM_HintStyle")
	ElseIf aiOption == OptionPositions
		SetInfoText("$SHM_HintPositions")
	ElseIf aiOption == OptionEffects
		If Main.BoardStyle > 0
			SetInfoText("$SHM_HintStyleEffects")
		ElseIf Main.BoardSideBySide
			SetInfoText("$SHM_HintSideEffects")
		Else
			SetInfoText("$SHM_HintEffects")
		EndIf
	ElseIf aiOption == OptionPortraits
		If Lodestone.LivePortraitAvailable()
			SetInfoText("$SHM_HintPortraits")
		Else
			SetInfoText("$SHM_HintPortraitsMissing")
		EndIf
	ElseIf aiOption == OptionHideOwn
		SetInfoText("$SHM_HintHideOwn")
	ElseIf aiOption == OptionOutline
		SetInfoText("$SHM_HintOutline")
	ElseIf aiOption == OptionTrueHUD
		If Lodestone.GroupTrueHUDAvailable()
			SetInfoText("$SHM_HintTrueHUD")
		Else
			SetInfoText("$SHM_HintTrueHUDMissing")
		EndIf
	ElseIf aiOption == OptionSave || aiOption == OptionLoad
		If !Main.SettingsAvailable()
			SetInfoText("$SHM_HintSettingsMissing")
		ElseIf aiOption == OptionSave
			SetInfoText("$SHM_HintSave")
		Else
			SetInfoText("$SHM_HintLoad")
		EndIf
	ElseIf aiOption == OptionSide
		SetInfoText("$SHM_HintSide")
	ElseIf aiOption == OptionX && Main.BoardSideBySide
		SetInfoText("$SHM_HintSideX")
	ElseIf aiOption == OptionY && Main.BoardSideBySide
		SetInfoText("$SHM_HintSideUp")
	ElseIf aiOption == OptionX
		SetInfoText("$SHM_HintPosX")
	ElseIf aiOption == OptionY
		SetInfoText("$SHM_HintPosY")
	ElseIf aiOption == OptionScale
		SetInfoText("$SHM_HintScale")
	ElseIf aiOption == OptionNoBoard || (aiOption == OptionRenderer && Main.BoardEngine == 0)
		SetInfoText("$SHM_HintNoBoard")
	ElseIf aiOption == OptionRenderer
		SetInfoText("$SHM_HintRenderer")
	ElseIf ManageOptions.Find(aiOption) >= 0
		If Restoring
			SetInfoText("$SHM_HintRestore")
		Else
			SetInfoText("$SHM_HintIgnore")
		EndIf
	ElseIf MemberOptions.Find(aiOption) >= 0
		SetInfoText("$SHM_HintMember")
	ElseIf KeyOptions.Find(aiOption) >= 0
		HighlightKey(KeyOptions.Find(aiOption))
	ElseIf ModifierOptions.Find(aiOption) >= 0
		If Main.GetModifiers(ModifierOptions.Find(aiOption)) == 0
			SetInfoText("$SHM_HintModifierNone")
		Else
			SetInfoText("$SHM_HintModifier")
		EndIf
	EndIf
EndEvent

Function HighlightKey(Int aiAction)
	If Main.GetModifiers(aiAction) == 0
		HighlightKeyAlone(aiAction)
		Return
	EndIf
	If aiAction < 4
		SetInfoText("$SHM_HintKeyPosition")
	ElseIf aiAction == 4
		SetInfoText("$SHM_HintKeyCycle")
	ElseIf aiAction == 5
		SetInfoText("$SHM_HintKeyMostHurt")
	ElseIf aiAction == 6
		SetInfoText("$SHM_HintKeyAimed")
	ElseIf aiAction == 7
		SetInfoText("$SHM_HintKeyClear")
	ElseIf aiAction == 8
		SetInfoText("$SHM_HintKeyBoard")
	Else
		SetInfoText("$SHM_HintKeyMouse")
	EndIf
EndFunction

; The same hints, with the warning that the key is shared.
Function HighlightKeyAlone(Int aiAction)
	If aiAction < 4
		SetInfoText("$SHM_HintKeyPositionAlone")
	ElseIf aiAction == 4
		SetInfoText("$SHM_HintKeyCycleAlone")
	ElseIf aiAction == 5
		SetInfoText("$SHM_HintKeyMostHurtAlone")
	ElseIf aiAction == 6
		SetInfoText("$SHM_HintKeyAimedAlone")
	ElseIf aiAction == 7
		SetInfoText("$SHM_HintKeyClearAlone")
	ElseIf aiAction == 8
		SetInfoText("$SHM_HintKeyBoardAlone")
	Else
		SetInfoText("$SHM_HintKeyMouseAlone")
	EndIf
EndFunction
