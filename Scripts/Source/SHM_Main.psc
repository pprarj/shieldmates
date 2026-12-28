Scriptname SHM_Main extends Quest
{Shieldmates: the claimed keys, the selection actions, the outline on the
selected ally, the group board, the mouse over it and the TrueHUD mark. The
selection itself lives in Lodestone, so any mod can read or change it.}

;--------------------------------------------------------------
; Settings
;--------------------------------------------------------------

; Reach of "mark the ally under the crosshair", in game units.
Float Property AimDistance = 2000.0 Auto

; DirectInput scan codes, -1 for no key. What is held with each one is further
; down. Change them with ChangeKey(), never by writing them.
Int Property KeyPosition1 = 2 Auto
Int Property KeyPosition2 = 3 Auto
Int Property KeyPosition3 = 4 Auto
Int Property KeyPosition4 = 5 Auto
Int Property KeyCycle = 6 Auto
Int Property KeyMostHurt = 7 Auto
Int Property KeyAimed = 8 Auto
Int Property KeyClear = 11 Auto
; Switches the group board off and back on.
Int Property KeyBoard = 9 Auto
; Turns the free mouse over the board on and off.
Int Property KeyMouse = 35 Auto

; What is held with each key: 1 Shift, 2 Ctrl and 4 Alt, added together, and 0
; for a key used alone. Setup() fills them in the first time it runs, on a new
; game and on a save from before they existed.
Int Property ModifiersPosition1 Auto
Int Property ModifiersPosition2 Auto
Int Property ModifiersPosition3 Auto
Int Property ModifiersPosition4 Auto
Int Property ModifiersCycle Auto
Int Property ModifiersMostHurt Auto
Int Property ModifiersAimed Auto
Int Property ModifiersClear Auto
Int Property ModifiersBoard Auto
Int Property ModifiersMouse Auto

; Outline drawn on the selected ally.
EffectShader Property OutlineShader Auto

; Call RefreshOutline() after changing this.
Bool Property OutlineEnabled = True Auto

; The group board. Position is in pixels of a 1080 line screen, scale in percent
; and the color (0xRRGGBB) is the one of the outline. Call RefreshBoard() after
; changing any of these.
Int Property BoardX = 28 Auto
Int Property BoardY = 28 Auto
Int Property BoardScale = 100 Auto
Int Property HighlightColor = 0x5AC8FF Auto
; Who draws the board: 0 whoever is there, a web page first; 1 Magelight UI or
; Prisma UI; 2 SKSE Menu Framework. Change it with SetBoardRenderer().
Int Property BoardRenderer = 0 Auto
; Farther than this, in game units, a row is dimmed.
Int Property FarDistance = 2000 Auto
; Show the board only while the player or a group member is in combat. Call
; RefreshBoard() after changing it.
Bool Property BoardCombatOnly = False Auto

; True when the active effects were taken off the board. It says off and not on so
; that a save from before it existed shows them. Call RefreshBoard() after
; changing it.
Bool Property BoardEffectsOff Auto

; True when the face of each of the first four allies takes the place of the number
; in the large rows. It needs Live Portraits and a board that can show one (Magelight
; UI or SKSE Menu Framework): without either, the numbers stay. On from the start.
; Call RefreshBoard() and RefreshHideOwn() after changing it.
Bool Property PortraitsOn = True Auto

; True when the player wants to SEE the portraits Live Portraits draws by itself. It
; says show and not hide so that a save from before it existed hides them, like a new
; game. It only counts while PortraitsOn does and the board can show a face. Call
; RefreshHideOwn() after changing it.
Bool Property ShowLivePortraits Auto

; What was last asked of Live Portraits through Lodestone. A load forgets it.
Bool HideAsked
Bool DialogueOpen
String SelectedSent

; With TrueHUD installed, paint the health bar of the selected ally with
; HighlightColor. Call RefreshTrueHUD() after changing either one.
Bool Property TrueHUDEnabled = True Auto

; With True Directional Movement installed, locking the camera on an ally
; selects them.
Bool Property FollowTDMLock = True Auto

; Count summoned and reanimated actors as group members. Lodestone keeps this
; switch in the save; this is what the menu shows.
Bool Property IncludeSummons = False Auto

;--------------------------------------------------------------
; State
;--------------------------------------------------------------

; The ally the outline belongs to now. Read it, do not write it.
Actor Property OutlinedActor Auto Hidden

; True while the board is on screen. Read it, do not write it.
Bool Property BoardShown Auto Hidden

; True after the board was switched off; ToggleBoard() flips it. It is kept in
; the save. Read it, do not write it.
Bool Property BoardOff Auto Hidden

; Who draws the board now: 1 a web page, 2 SKSE Menu Framework, and 0 when what
; BoardRenderer asks for is not installed. Read it, do not write it.
Int Property BoardEngine Auto Hidden

; Why the board is not on screen: "toggle", "menu", "empty" or "combat", and ""
; while it is shown. Compare ignoring case. Read it, do not write it.
String Property BoardHiddenBy Auto Hidden

Bool SetupPending
; False until the modifiers were given their first values. It has no value of its
; own here, so it is False in a save that never had it.
Bool ModifiersReady
Bool OutlineBusy
Bool OutlineDirty
Bool OutlineForce
; What was last seen of the outlined ally, to notice when it has to be redrawn.
Bool OutlineLoaded
Cell OutlineCell

; Who draws has to be chosen again, by the next pass and by nobody else.
Bool BoardRestart
Bool MenusReady
; Ticks still owed while the page loads, or while a restored group shows up.
Int BoardWait
; Turns that send everything, not only the status.
Int BoardFull
Bool BoardBusy
Bool BoardDirty
; Hidden only because nobody is fighting: nothing announces a fight, so look.
Bool BoardAwaitsCombat

; What the drawn board was last given: twelve numbers per position, in the order
; of DrawKeys. A place that empties keeps its numbers while it fades.
String[] DrawKeys
Float[] DrawValues
String[] DrawNames
; Places taken by somebody else, whose bars must not slide from the old numbers.
Bool[] DrawJump

; The active effects last sent, eight per position, good and then bad.
Int[] EffectsSent
; The drawn board has sixteen places for a picture in each row, the last eight for
; the bad ones. One that is not lit fades or has faded, and keeps its picture.
Int[] EffectKinds
Bool[] EffectLit
Float[] EffectPlaces

; The first four positions: who a portrait was asked for, the text that answered it
; for a drawn board, and what the board was last given (the face, or "" for the number).
Actor[] PortraitActors
String[] PortraitDraw
String[] PortraitSent

; The menus that pause the game or cover the screen, and which are open.
String[] MenuNames
Bool[] MenuOpen

;--------------------------------------------------------------
; Setup
;--------------------------------------------------------------

Event OnInit()
	SetupPending = True
	; Only here: a save that already has its settings keeps them. This event can
	; come twice, and by then the modifiers have their values.
	If !ModifiersReady
		FillModifiers()
		LoadSettings(False)
	EndIf
	Setup()
	; A new game drops the claims made while it was still starting.
	RegisterForSingleUpdate(5.0)
EndEvent

Event OnUpdate()
	If SetupPending
		SetupPending = False
		; A new game drops this one from Lodestone too.
		If IncludeSummons && LodestoneReady()
			Lodestone.GroupSetIncludeSummons(True)
		EndIf
		Setup()
	Else
		UpdateBoard()
		If OutlinedActor != None
			RefreshOutline()
		Else
			Schedule()
		EndIf
	EndIf
EndEvent

; One update registration serves the board (0.5 s), the wait for a fight and the
; outline watch (1 s): a second registration would only replace the first.
Function Schedule()
	If SetupPending
		Return
	EndIf
	If BoardShown || BoardWait > 0
		RegisterForSingleUpdate(0.5)
	ElseIf BoardAwaitsCombat || OutlinedActor != None || OpenMenuName() != ""
		; A mark left by a menu is asked about again until the engine agrees.
		RegisterForSingleUpdate(1.0)
	EndIf
EndFunction

; Called at start and again after every load: claims, event registrations and
; the TDM switch do not survive a load.
Function Setup()
	If !ModifiersReady
		FillModifiers()
	EndIf
	; What was asked of Live Portraits ends at a load: ask again.
	HideAsked = False
	SelectedSent = ""
	If !LodestoneReady()
		Log("setup result=unavailable lodestone=" + Lodestone.GetVersion())
		Return
	EndIf
	; One event name per combination of modifiers: the event only brings the key.
	Int modifiers = 1
	While modifiers < 8
		RegisterForModEvent(ChordEvent(modifiers), "OnChord")
		modifiers += 1
	EndWhile
	Int keyIndex = 0
	While keyIndex < 10
		TakeKey(GetKey(keyIndex), GetModifiers(keyIndex))
		keyIndex += 1
	EndWhile
	RegisterForModEvent("SHM_Cursor", "OnCursor")
	RegisterForModEvent("SHM_RowClick", "OnRowClick")
	Lodestone.RegisterForGroupSelection(Self)
	RefreshTDM()
	RefreshTrueHUD()
	SetupBoard()
	; A load restores the selection without an event: draw it again.
	OutlineForce = True
	RefreshOutline()
EndFunction

Function RefreshTDM()
	; Without True Directional Movement there is nothing to switch on.
	If Lodestone.GroupTDMAvailable()
		Lodestone.GroupSetFollowTDMLock(FollowTDMLock)
		If FollowTDMLock
			Log("tdm follow=on")
		Else
			Log("tdm follow=off")
		EndIf
	EndIf
EndFunction

;--------------------------------------------------------------
; Keys. Actions 0 to 3 are positions 1 to 4, then 4 cycle,
; 5 most hurt, 6 aimed, 7 clear, 8 the board switch and 9 the
; mouse. With a modifier the combination is claimed and nobody
; else gets it; a key used alone is shared with everybody.
;--------------------------------------------------------------

Int Function GetKey(Int aiAction)
	If aiAction == 0
		Return KeyPosition1
	ElseIf aiAction == 1
		Return KeyPosition2
	ElseIf aiAction == 2
		Return KeyPosition3
	ElseIf aiAction == 3
		Return KeyPosition4
	ElseIf aiAction == 4
		Return KeyCycle
	ElseIf aiAction == 5
		Return KeyMostHurt
	ElseIf aiAction == 6
		Return KeyAimed
	ElseIf aiAction == 7
		Return KeyClear
	ElseIf aiAction == 8
		Return KeyBoard
	ElseIf aiAction == 9
		Return KeyMouse
	EndIf
	Return -1
EndFunction

Function StoreKey(Int aiAction, Int aiKey)
	If aiAction == 0
		KeyPosition1 = aiKey
	ElseIf aiAction == 1
		KeyPosition2 = aiKey
	ElseIf aiAction == 2
		KeyPosition3 = aiKey
	ElseIf aiAction == 3
		KeyPosition4 = aiKey
	ElseIf aiAction == 4
		KeyCycle = aiKey
	ElseIf aiAction == 5
		KeyMostHurt = aiKey
	ElseIf aiAction == 6
		KeyAimed = aiKey
	ElseIf aiAction == 7
		KeyClear = aiKey
	ElseIf aiAction == 8
		KeyBoard = aiKey
	ElseIf aiAction == 9
		KeyMouse = aiKey
	EndIf
EndFunction

Int Function GetModifiers(Int aiAction)
	If aiAction == 0
		Return ModifiersPosition1
	ElseIf aiAction == 1
		Return ModifiersPosition2
	ElseIf aiAction == 2
		Return ModifiersPosition3
	ElseIf aiAction == 3
		Return ModifiersPosition4
	ElseIf aiAction == 4
		Return ModifiersCycle
	ElseIf aiAction == 5
		Return ModifiersMostHurt
	ElseIf aiAction == 6
		Return ModifiersAimed
	ElseIf aiAction == 7
		Return ModifiersClear
	ElseIf aiAction == 8
		Return ModifiersBoard
	ElseIf aiAction == 9
		Return ModifiersMouse
	EndIf
	Return 0
EndFunction

Function StoreModifiers(Int aiAction, Int aiModifiers)
	If aiAction == 0
		ModifiersPosition1 = aiModifiers
	ElseIf aiAction == 1
		ModifiersPosition2 = aiModifiers
	ElseIf aiAction == 2
		ModifiersPosition3 = aiModifiers
	ElseIf aiAction == 3
		ModifiersPosition4 = aiModifiers
	ElseIf aiAction == 4
		ModifiersCycle = aiModifiers
	ElseIf aiAction == 5
		ModifiersMostHurt = aiModifiers
	ElseIf aiAction == 6
		ModifiersAimed = aiModifiers
	ElseIf aiAction == 7
		ModifiersClear = aiModifiers
	ElseIf aiAction == 8
		ModifiersBoard = aiModifiers
	ElseIf aiAction == 9
		ModifiersMouse = aiModifiers
	EndIf
EndFunction

; Shift with every key and nothing with the mouse one, which is also how the
; keys worked before the modifiers could be changed.
Int Function DefaultModifiers(Int aiAction)
	If aiAction == 9
		Return 0
	EndIf
	Return 1
EndFunction

Function FillModifiers()
	Int keyIndex = 0
	While keyIndex < 10
		StoreModifiers(keyIndex, DefaultModifiers(keyIndex))
		keyIndex += 1
	EndWhile
	ModifiersReady = True
	Log("modifiers=filled")
EndFunction

; The action, other than aiExcept, that has this key with exactly these
; modifiers, or -1.
Int Function FindKeyAction(Int aiKey, Int aiModifiers, Int aiExcept = -1)
	If aiKey <= 0
		Return -1
	EndIf
	Int keyIndex = 0
	While keyIndex < 10
		If keyIndex != aiExcept && GetKey(keyIndex) == aiKey && GetModifiers(keyIndex) == aiModifiers
			Return keyIndex
		EndIf
		keyIndex += 1
	EndWhile
	Return -1
EndFunction

; Gives the old combination back before taking the new one. A negative answer is
; a refusal: the old one is taken again and stays.
Int Function ChangeKey(Int aiAction, Int aiKey, Int aiModifiers)
	Int oldKey = GetKey(aiAction)
	Int oldModifiers = GetModifiers(aiAction)
	LeaveKey(oldKey, oldModifiers)
	Int result = TakeKey(aiKey, aiModifiers)
	If result < 0
		TakeKey(oldKey, oldModifiers)
		Return result
	EndIf
	StoreKey(aiAction, aiKey)
	StoreModifiers(aiAction, aiModifiers)
	Return result
EndFunction

; 0 or 1: the key is ours, or there is none to take. Negative: refused.
Int Function TakeKey(Int aiKey, Int aiModifiers)
	If aiKey <= 0
		Return 0
	ElseIf aiModifiers == 0
		Return ListenKey(aiKey)
	EndIf
	Return Claim(aiKey, aiModifiers)
EndFunction

Function LeaveKey(Int aiKey, Int aiModifiers)
	If aiKey <= 0
		Return
	ElseIf aiModifiers == 0
		UnregisterForKey(aiKey)
	Else
		Lodestone.ReleaseChord(aiKey, aiModifiers, ChordEvent(aiModifiers))
	EndIf
	Log("release key=" + aiKey + " modifiers=" + aiModifiers)
EndFunction

String Function ChordEvent(Int aiModifiers)
	Return "SHM_Chord" + aiModifiers
EndFunction

Int Function Claim(Int aiKey, Int aiModifiers)
	Int result = Lodestone.ClaimChord(aiKey, aiModifiers, ChordEvent(aiModifiers))
	String text = "claim key=" + aiKey + " modifiers=" + aiModifiers + " result=" + result
	If result < 0
		text += " owner=" + Lodestone.GetChordOwner(aiKey, aiModifiers)
	EndIf
	Log(text)
	Return result
EndFunction

; A claim needs a modifier, so a key used alone is only listened to and the game
; still gets it. Refused with -1: Ctrl, Shift and Alt, and everything that is not
; on the keyboard, as a claim refuses them.
Int Function ListenKey(Int aiKey)
	If !KeyUsable(aiKey)
		Return -1
	EndIf
	RegisterForKey(aiKey)
	Log("listen key=" + aiKey)
	Return 0
EndFunction

Bool Function KeyUsable(Int aiKey)
	Return aiKey <= 255 && aiKey != 29 && aiKey != 157 && aiKey != 42 && aiKey != 54 && aiKey != 56 && aiKey != 184
EndFunction

Bool Function LodestoneReady()
	Return Lodestone.GetVersion() >= 1085000
EndFunction

; Saves remember this name: it must not change.
Event OnChord(String asEventName, String asPhase, Float afKey, Form akSender)
	If asPhase != "down"
		Return
	EndIf
	; What follows "SHM_Chord" is the modifiers.
	Int modifiers = StringUtil.Substring(asEventName, 9) as Int
	RunAction(FindKeyAction(afKey as Int, modifiers), "chord")
EndEvent

; Only the keys used alone. They come through with a menu open or while a name is
; being typed too, where a claimed combination does not.
Event OnKeyDown(Int aiKeyCode)
	Int keyIndex = FindKeyAction(aiKeyCode, 0)
	; The mouse looks at the menus by itself.
	If keyIndex != 9 && (Utility.IsInMenuMode() || UI.IsTextInputEnabled())
		Return
	EndIf
	RunAction(keyIndex, "key")
EndEvent

Function RunAction(Int aiAction, String asVia)
	If aiAction < 0
		Return
	ElseIf aiAction < 4
		; The same key again clears the selection, as a click on the row does.
		SelectPosition(aiAction + 1, True, asVia)
	ElseIf aiAction == 4
		CycleSelection(asVia)
	ElseIf aiAction == 5
		SelectMostHurt(asVia)
	ElseIf aiAction == 6
		ToggleAimed(asVia)
	ElseIf aiAction == 7
		ClearSelection(asVia)
	ElseIf aiAction == 8
		ToggleBoard(asVia)
	ElseIf aiAction == 9
		ToggleMouse(asVia)
	EndIf
EndFunction

;--------------------------------------------------------------
; Saved settings: one file for every character, written and read
; by the settings menu and read once by a new game. It needs
; PapyrusUtil, by either of the names its versions go by.
;--------------------------------------------------------------

Bool Function SettingsAvailable()
	Return SKSE.GetPluginVersion("PapyrusUtil") >= 0 || SKSE.GetPluginVersion("papyrusutil plugin") >= 0
EndFunction

Bool Function SaveSettings()
	If !SettingsAvailable()
		Log("settings save=unavailable")
		Return False
	EndIf
	Int keyIndex = 0
	While keyIndex < 10
		SHM_Settings.Write("key_" + ActionName(keyIndex), GetKey(keyIndex))
		SHM_Settings.Write("modifiers_" + ActionName(keyIndex), GetModifiers(keyIndex))
		keyIndex += 1
	EndWhile
	SHM_Settings.Write("summons", IncludeSummons as Int)
	SHM_Settings.Write("tdm", FollowTDMLock as Int)
	SHM_Settings.Write("outline", OutlineEnabled as Int)
	SHM_Settings.Write("truehud", TrueHUDEnabled as Int)
	SHM_Settings.Write("board_off", BoardOff as Int)
	SHM_Settings.Write("combat_only", BoardCombatOnly as Int)
	SHM_Settings.Write("effects_off", BoardEffectsOff as Int)
	SHM_Settings.Write("portraits", PortraitsOn as Int)
	SHM_Settings.Write("hide_portraits", (!ShowLivePortraits) as Int)
	SHM_Settings.Write("renderer", BoardRenderer)
	SHM_Settings.Write("x", BoardX)
	SHM_Settings.Write("y", BoardY)
	SHM_Settings.Write("scale", BoardScale)
	If !SHM_Settings.Commit()
		Log("settings save=failed")
		Return False
	EndIf
	Log("settings save=ok")
	Return True
EndFunction

; How many keys stayed as they were because the saved ones could not be used, or
; -1 when there is no file. abApply is for the settings menu: a new game only
; stores the values, and Setup() applies them.
Int Function LoadSettings(Bool abApply)
	String origin = " from=newgame"
	If abApply
		origin = " from=menu"
	EndIf
	If !SettingsAvailable()
		Log("settings load=unavailable kept=0" + origin)
		Return -1
	EndIf
	If !SHM_Settings.Exists()
		Log("settings load=none kept=0" + origin)
		Return -1
	EndIf
	IncludeSummons = SavedSwitch("summons", IncludeSummons)
	FollowTDMLock = SavedSwitch("tdm", FollowTDMLock)
	OutlineEnabled = SavedSwitch("outline", OutlineEnabled)
	TrueHUDEnabled = SavedSwitch("truehud", TrueHUDEnabled)
	BoardOff = SavedSwitch("board_off", BoardOff)
	BoardCombatOnly = SavedSwitch("combat_only", BoardCombatOnly)
	BoardEffectsOff = SavedSwitch("effects_off", BoardEffectsOff)
	PortraitsOn = SavedSwitch("portraits", PortraitsOn)
	ShowLivePortraits = !SavedSwitch("hide_portraits", !ShowLivePortraits)
	BoardX = SavedNumber("x", BoardX, 0, 1900)
	BoardY = SavedNumber("y", BoardY, 0, 1000)
	BoardScale = SavedNumber("scale", BoardScale, 50, 200)
	Int oldRenderer = BoardRenderer
	BoardRenderer = SavedNumber("renderer", BoardRenderer, 0, 2)
	Int keptCount = LoadKeys(abApply)
	If LodestoneReady()
		Lodestone.GroupSetIncludeSummons(IncludeSummons)
	EndIf
	If abApply
		RefreshTDM()
		RefreshTrueHUD()
		RefreshOutline()
		RefreshHideOwn()
		If BoardRenderer != oldRenderer
			RestartBoard()
		Else
			RefreshBoard()
		EndIf
	EndIf
	Log("settings load=ok kept=" + keptCount + origin)
	Return keptCount
EndFunction

; The file can be edited by hand, so a value may be missing or out of range.
Bool Function SavedSwitch(String asName, Bool abCurrent)
	If !SHM_Settings.Has(asName)
		Return abCurrent
	EndIf
	Return SHM_Settings.Read(asName) != 0
EndFunction

Int Function SavedNumber(String asName, Int aiCurrent, Int aiMin, Int aiMax)
	If !SHM_Settings.Has(asName)
		Return aiCurrent
	EndIf
	Int value = SHM_Settings.Read(asName)
	If value < aiMin
		Return aiMin
	ElseIf value > aiMax
		Return aiMax
	EndIf
	Return value
EndFunction

; The ten keys at once, since one by one two of them could never trade places.
; An action whose saved combination cannot be used keeps the one it has; returns
; how many did.
Int Function LoadKeys(Bool abTake)
	Int[] oldKeys = new Int[10]
	Int[] oldModifiers = new Int[10]
	Int[] newKeys = new Int[10]
	Int[] newModifiers = new Int[10]
	Bool[] kept = new Bool[10]
	Int keyIndex = 0
	While keyIndex < 10
		oldKeys[keyIndex] = GetKey(keyIndex)
		oldModifiers[keyIndex] = GetModifiers(keyIndex)
		If HasSavedKey(ActionName(keyIndex))
			newKeys[keyIndex] = SHM_Settings.Read("key_" + ActionName(keyIndex))
			newModifiers[keyIndex] = SHM_Settings.Read("modifiers_" + ActionName(keyIndex))
		Else
			newKeys[keyIndex] = oldKeys[keyIndex]
			newModifiers[keyIndex] = oldModifiers[keyIndex]
			kept[keyIndex] = True
		EndIf
		keyIndex += 1
	EndWhile
	SettleKeys(newKeys, newModifiers, oldKeys, oldModifiers, kept)
	If abTake
		SwapKeys(newKeys, newModifiers, oldKeys, oldModifiers, kept)
	EndIf
	Int keptCount = 0
	keyIndex = 0
	While keyIndex < 10
		StoreKey(keyIndex, newKeys[keyIndex])
		StoreModifiers(keyIndex, newModifiers[keyIndex])
		If kept[keyIndex]
			keptCount += 1
		EndIf
		keyIndex += 1
	EndWhile
	Return keptCount
EndFunction

; Both halves are there and could be chosen in the settings menu, where the
; modifiers go from none to Ctrl + Alt, 0 to 6.
Bool Function HasSavedKey(String asAction)
	If !SHM_Settings.Has("key_" + asAction) || !SHM_Settings.Has("modifiers_" + asAction)
		Return False
	EndIf
	Int modifiers = SHM_Settings.Read("modifiers_" + asAction)
	Return modifiers >= 0 && modifiers <= 6 && KeyUsable(SHM_Settings.Read("key_" + asAction))
EndFunction

; Two actions cannot answer to one combination. The later one goes back to what it
; had, or the first when the later one never moved. That can meet a third action,
; so it starts over until nobody has to go back.
Function SettleKeys(Int[] aiKeys, Int[] aiModifiers, Int[] aiOldKeys, Int[] aiOldModifiers, Bool[] abKept)
	Int first = 0
	While first < 9
		Int back = -1
		Int second = first + 1
		While second < 10 && back < 0
			If aiKeys[first] > 0 && aiKeys[first] == aiKeys[second] && aiModifiers[first] == aiModifiers[second]
				If aiKeys[second] != aiOldKeys[second] || aiModifiers[second] != aiOldModifiers[second]
					back = second
				ElseIf aiKeys[first] != aiOldKeys[first] || aiModifiers[first] != aiOldModifiers[first]
					back = first
				EndIf
			EndIf
			second += 1
		EndWhile
		If back >= 0
			aiKeys[back] = aiOldKeys[back]
			aiModifiers[back] = aiOldModifiers[back]
			abKept[back] = True
			first = 0
		Else
			first += 1
		EndIf
	EndWhile
EndFunction

; Gives the old ten back and takes the new ten. One that is refused goes back to
; what it had, and the ten are taken again, since another may have been given that.
Function SwapKeys(Int[] aiKeys, Int[] aiModifiers, Int[] aiOldKeys, Int[] aiOldModifiers, Bool[] abKept)
	Bool[] taken = new Bool[10]
	Int keyIndex = 0
	While keyIndex < 10
		LeaveKey(aiOldKeys[keyIndex], aiOldModifiers[keyIndex])
		keyIndex += 1
	EndWhile
	Bool refused = True
	While refused
		refused = False
		keyIndex = 0
		While keyIndex < 10
			taken[keyIndex] = TakeKey(aiKeys[keyIndex], aiModifiers[keyIndex]) >= 0
			If !taken[keyIndex] && (aiKeys[keyIndex] != aiOldKeys[keyIndex] || aiModifiers[keyIndex] != aiOldModifiers[keyIndex])
				aiKeys[keyIndex] = aiOldKeys[keyIndex]
				aiModifiers[keyIndex] = aiOldModifiers[keyIndex]
				abKept[keyIndex] = True
				refused = True
			EndIf
			keyIndex += 1
		EndWhile
		If refused
			keyIndex = 0
			While keyIndex < 10
				If taken[keyIndex]
					LeaveKey(aiKeys[keyIndex], aiModifiers[keyIndex])
				EndIf
				keyIndex += 1
			EndWhile
			SettleKeys(aiKeys, aiModifiers, aiOldKeys, aiOldModifiers, abKept)
		EndIf
	EndWhile
EndFunction

; The name of an action in the file. Files already written have these.
String Function ActionName(Int aiAction)
	If aiAction < 4
		Return "position" + (aiAction + 1)
	ElseIf aiAction == 4
		Return "cycle"
	ElseIf aiAction == 5
		Return "most_hurt"
	ElseIf aiAction == 6
		Return "aimed"
	ElseIf aiAction == 7
		Return "clear"
	ElseIf aiAction == 8
		Return "board"
	EndIf
	Return "mouse"
EndFunction

;--------------------------------------------------------------
; Actions. Each one works without any key, returns True when it
; wrote the selection or the board switch, and logs one line.
; asVia says in that line what asked for it: key, chord, click,
; or nothing for another script or the settings menu.
;--------------------------------------------------------------

; aiPosition is 1 to 8; Lodestone counts positions from 0. With abToggle, the
; ally who is already selected is cleared instead, as a click on the board does.
Bool Function SelectPosition(Int aiPosition, Bool abToggle = False, String asVia = "")
	String label = "position" + aiPosition
	If !LodestoneReady()
		Return Report(label, "unavailable", False, asVia)
	EndIf
	If aiPosition < 1 || aiPosition > 8
		Return Report(label, "invalid", False, asVia)
	EndIf
	Actor[] members = Lodestone.GroupGetMembers()
	If members.Length < aiPosition
		Return Report(label, "empty", False, asVia)
	EndIf
	Actor member = members[aiPosition - 1]
	If member == None
		Return Report(label, "empty", False, asVia)
	EndIf
	If abToggle && member == Lodestone.GroupGetSelected()
		Lodestone.GroupClearSelected("SHMPosition")
		Return Report(label, "cleared", True, asVia)
	EndIf
	Return Pick(member, label, "SHMPosition", asVia)
EndFunction

; Where akWho stands in akList, or -1. The list has empty places, and the Find of
; the engine cannot be trusted to walk past one.
Int Function PositionOf(Actor[] akList, Actor akWho)
	If akWho == None
		Return -1
	EndIf
	Int index = 0
	While index < akList.Length
		If akList[index] == akWho
			Return index
		EndIf
		index += 1
	EndWhile
	Return -1
EndFunction

; Next occupied position after the selected one, wrapping around.
Bool Function CycleSelection(String asVia = "")
	If !LodestoneReady()
		Return Report("cycle", "unavailable", False, asVia)
	EndIf
	Actor[] members = Lodestone.GroupGetMembers()
	Int count = members.Length
	If count == 0
		Return Report("cycle", "none", False, asVia)
	EndIf
	Actor current = Lodestone.GroupGetSelected()
	Int start = -1
	If current != None
		start = PositionOf(members, current)
	EndIf
	Int step = 1
	While step <= count
		Actor member = members[(start + step) % count]
		If member != None
			Return Pick(member, "cycle", "SHMCycle", asVia)
		EndIf
		step += 1
	EndWhile
	Return Report("cycle", "none", False, asVia)
EndFunction

; A downed or bleeding out ally first, otherwise the lowest health fraction.
; Ties go to the lower position. Nobody below full health: nothing changes.
Bool Function SelectMostHurt(String asVia = "")
	If !LodestoneReady()
		Return Report("mosthurt", "unavailable", False, asVia)
	EndIf
	Actor[] members = Lodestone.GroupGetMembers()
	Float[] status = Lodestone.GroupGetStatus()
	If members.Length < 16 || status.Length < 80
		Return Report("mosthurt", "unavailable", False, asVia)
	EndIf
	Int best = -1
	Bool bestDown = False
	Float bestHealth = 0.0
	Int position = 0
	While position < 16
		Int slot = position * 5
		Int flags = status[slot + 3] as Int
		; Occupied, and a distance of -1 means another cell or worldspace.
		If Math.LogicalAnd(flags, 1) != 0 && status[slot + 4] >= 0.0
			Float health = status[slot]
			Bool down = Math.LogicalAnd(flags, 6) != 0
			Bool better = False
			If down
				better = !bestDown || health < bestHealth
			ElseIf !bestDown && health < 0.999
				better = best < 0 || health < bestHealth
			EndIf
			If better
				best = position
				bestDown = down
				bestHealth = health
			EndIf
		EndIf
		position += 1
	EndWhile
	If best < 0
		Return Report("mosthurt", "none", False, asVia)
	EndIf
	Actor member = members[best]
	If member == None
		Return Report("mosthurt", "none", False, asVia)
	EndIf
	Return Pick(member, "mosthurt", "SHMMostHurt", asVia)
EndFunction

; Selects the ally under the crosshair; on the selected one it clears instead.
Bool Function ToggleAimed(String asVia = "")
	If !LodestoneReady()
		Return Report("aimed", "unavailable", False, asVia)
	EndIf
	Actor aimed = Lodestone.GroupGetAimed(AimDistance)
	If aimed == None
		Return Report("aimed", "none", False, asVia)
	EndIf
	If aimed == Lodestone.GroupGetSelected()
		Lodestone.GroupClearSelected("SHMAimed")
		Return Report("aimed", "cleared", True, asVia)
	EndIf
	Return Pick(aimed, "aimed", "SHMAimed", asVia)
EndFunction

Bool Function ClearSelection(String asVia = "")
	If !LodestoneReady()
		Return Report("clear", "unavailable", False, asVia)
	EndIf
	If Lodestone.GroupGetSelected() == None
		Return Report("clear", "none", False, asVia)
	EndIf
	Lodestone.GroupClearSelected("SHMClear")
	Return Report("clear", "cleared", True, asVia)
EndFunction

; Switches the board off, or back on. Being on does not override the other
; reasons to hide it.
Bool Function ToggleBoard(String asVia = "")
	BoardOff = !BoardOff
	If BoardOff
		Report("board", "off", True, asVia)
	Else
		Report("board", "on", True, asVia)
	EndIf
	RefreshBoard()
	Return True
EndFunction

;--------------------------------------------------------------
; Mouse. Everything that turns it on, turns it off or answers a
; click is in this section. Lodestone knows whether it is on, so
; no flag is kept here and nothing can be left over by a load.
;--------------------------------------------------------------

; Turns the mouse on over the board, or off. True when it did. It stays off with
; the board hidden or empty and with a menu open.
Bool Function ToggleMouse(String asVia = "")
	If !LodestoneReady()
		Return Report("mouse", "unavailable", False, asVia)
	EndIf
	If Lodestone.HudCursorEnd("SHM_Cursor")
		Return Report("mouse", "off", True, asVia)
	EndIf
	ConfirmMenus()
	If !BoardShown || MenuOpen.Find(True) >= 0
		Return Report("mouse", "noboard", False, asVia)
	EndIf
	If BoardEngine == 1
		; The page tells which row was clicked; registering again takes no more room.
		Lodestone.WebUIRegisterListener("SHM_Board", "SHM_RowClick", "SHM_RowClick")
	EndIf
	Int result = Lodestone.HudCursorBegin("SHM_Cursor", PanelName())
	If result < 0
		Return Report("mouse", "refused" + result, False, asVia)
	EndIf
	Return Report("mouse", "on", True, asVia)
EndFunction

; "click:row3" from the drawn board. "began" and "ended:..." need no answer.
Event OnCursor(String asEventName, String asWhat, Float afUnused, Form akSender)
	If StringUtil.Substring(asWhat, 0, 9) == "click:row"
		SelectPosition(StringUtil.Substring(asWhat, 9) as Int, True, "click")
	EndIf
EndEvent

; "0" to "7" from the page.
Event OnRowClick(String asEventName, String asRow, Float afUnused, Form akSender)
	SelectPosition((asRow as Int) + 1, True, "click")
EndEvent

;--------------------------------------------------------------
; Outline
;--------------------------------------------------------------

; Sent by Lodestone whoever changed the selection, "TDM", "left" and "death"
; included.
Event OnGroupSelectionChanged(Actor akNew, Actor akOld, String asSource)
	Log("selection source=" + asSource)
	If BoardShown
		SendSelected()
	EndIf
	RefreshOutline()
EndEvent

; Puts the outline where the selection is. Safe to call at any time.
Function RefreshOutline()
	OutlineDirty = True
	If OutlineBusy
		Return
	EndIf
	OutlineBusy = True
	While OutlineDirty
		OutlineDirty = False
		UpdateOutline()
	EndWhile
	OutlineBusy = False
	; A shader is lost when the actor's 3D goes away and nothing announces its
	; return, so keep looking while somebody is outlined.
	Schedule()
EndFunction

; Redraws only when the ally changed, its 3D came back, the player changed cell
; or Setup asked for it. Always stops before playing, so it never stacks.
Function UpdateOutline()
	Actor wanted = None
	If OutlineEnabled && LodestoneReady()
		wanted = Lodestone.GroupGetSelected()
	EndIf
	Bool loaded = False
	Cell here = None
	If wanted != None
		loaded = wanted.Is3DLoaded()
		here = Game.GetPlayer().GetParentCell()
	EndIf
	Bool changed = wanted != OutlinedActor
	Bool redraw = OutlineForce || (loaded && !OutlineLoaded) || here != OutlineCell
	OutlineForce = False
	OutlineLoaded = loaded
	OutlineCell = here
	If !changed && !redraw
		Return
	EndIf
	Actor previous = OutlinedActor
	OutlinedActor = wanted
	If previous != None
		OutlineShader.Stop(previous)
		If changed
			Log("outline=off name=" + previous.GetDisplayName())
		EndIf
	EndIf
	If loaded
		OutlineShader.Stop(wanted)
		OutlineShader.Play(wanted, -1.0)
		Log("outline=on name=" + wanted.GetDisplayName())
	EndIf
EndFunction

;--------------------------------------------------------------
; Board
;--------------------------------------------------------------

; The panel outlives a load inside the same game session and is gone after a
; restart, so it is asked for again and sent everything every time.
Function SetupBoard()
	MenusReady = False
	RestartBoard()
EndFunction

; 0 to 2, see BoardRenderer. The old board goes away before the new one comes.
Function SetBoardRenderer(Int aiRenderer)
	BoardRenderer = aiRenderer
	RestartBoard()
EndFunction

Function RestartBoard()
	BoardRestart = True
	UpdateBoard()
EndFunction

; Only a pass calls this, so no other pass is half way through the old board.
Function StartBoard()
	ForgetPortraits()
	BoardShown = False
	BoardHiddenBy = ""
	BoardAwaitsCombat = False
	BoardWait = 0
	ChooseEngine()
	If BoardEngine == 0
		Log("board=unavailable renderer=" + BoardRenderer)
		Return
	EndIf
	Log("board engine=" + BoardEngine + " renderer=" + BoardRenderer)
	If !MenusReady
		SetupMenus()
		Lodestone.RegisterForGroupMembers(Self)
		MenusReady = True
	EndIf
	; Long enough for the page to load and for a restored group to show up.
	BoardWait = 20
EndFunction

; Sends the board what changed and shows or hides it. Safe to call at any time:
; an event that arrives during a pass asks for one more, so a menu that opens
; while the board is being shown still hides it.
Function UpdateBoard()
	BoardDirty = True
	If BoardBusy
		Return
	EndIf
	BoardBusy = True
	While BoardDirty
		BoardDirty = False
		BoardPass()
	EndWhile
	BoardBusy = False
	Schedule()
EndFunction

; Each reason to hide is checked on its own, so removing one of them never
; shows a board that another one still hides.
Function BoardPass()
	If BoardRestart
		BoardRestart = False
		StartBoard()
	EndIf
	; Whatever hides the board, the screen's own portraits follow the settings.
	RefreshHideOwn()
	If BoardEngine == 0
		Return
	EndIf
	BoardAwaitsCombat = False
	Int viewState = PanelState()
	If viewState < 1
		; -1 unknown (it could not be built), 0 still loading.
		BoardShown = False
		If BoardWait > 0
			BoardWait -= 1
			If BoardWait == 0
				Log("board=unavailable state=" + viewState)
			EndIf
		EndIf
		Return
	EndIf
	If BoardOff
		BoardWait = 0
		HideBoard(viewState, "toggle")
		Return
	EndIf
	; The engine says whether a menu is open: the events only warn.
	ConfirmMenus()
	String menuName = OpenMenuName()
	If menuName != ""
		HideBoard(viewState, "menu", menuName)
		Return
	EndIf
	Float[] status = Lodestone.GroupGetStatus()
	Bool occupied = False
	If status.Length >= 40
		occupied = HasMember(status)
	EndIf
	If !occupied
		HideBoard(viewState, "empty")
		Return
	EndIf
	If BoardCombatOnly && !AnyoneFighting(status)
		BoardWait = 0
		BoardAwaitsCombat = True
		HideBoard(viewState, "combat")
		Return
	EndIf
	BoardWait = 0
	If !BoardShown
		; A hidden view does not run its page: send everything on the next two
		; turns as well.
		BoardFull = 3
	EndIf
	Bool sendAll = BoardFull > 0
	If sendAll
		BoardFull -= 1
		SendConfig()
		SendNames()
		SendSelected()
	EndIf
	; Before the status, which settles who came in and who changed hands.
	SendEffects(status, sendAll)
	SendPortraits(status, sendAll)
	SendStatus(status)
	If !BoardShown
		BoardShown = ShowPanel()
		If BoardShown
			BoardHiddenBy = ""
			Log("board=shown")
		EndIf
	EndIf
EndFunction

Function HideBoard(Int aiViewState, String asReason, String asName = "")
	; A new page starts visible, so hide it even if this script never showed it.
	If BoardShown || aiViewState == 2
		HidePanel()
	EndIf
	BoardShown = False
	String hidden = asReason + asName
	If BoardHiddenBy != hidden
		BoardHiddenBy = hidden
		If asName != ""
			Log("board=hidden reason=" + asReason + " name=" + asName)
		Else
			Log("board=hidden reason=" + asReason)
		EndIf
	EndIf
	If BoardWait > 0
		BoardWait -= 1
	EndIf
EndFunction

; Sends everything again. For whoever changes a setting or moves a member.
Function RefreshBoard()
	If BoardEngine == 0
		Return
	EndIf
	BoardFull = 1
	If !BoardShown && BoardWait < 2
		BoardWait = 2
	EndIf
	UpdateBoard()
EndFunction

; Positions 1 to 8 are the ones the board draws.
Bool Function HasMember(Float[] afStatus)
	Int position = 0
	While position < 8
		If Math.LogicalAnd(afStatus[position * 5 + 3] as Int, 1) != 0
			Return True
		EndIf
		position += 1
	EndWhile
	Return False
EndFunction

; The player, or anybody in the group, at any position.
Bool Function AnyoneFighting(Float[] afStatus)
	If Game.GetPlayer().IsInCombat()
		Return True
	EndIf
	Int slot = 0
	While slot + 3 < afStatus.Length
		; 1 occupied and 8 in combat.
		If Math.LogicalAnd(afStatus[slot + 3] as Int, 9) == 9
			Return True
		EndIf
		slot += 5
	EndWhile
	Return False
EndFunction

;--------------------------------------------------------------
; Who draws. ChooseEngine() is the one place that decides, and
; nothing outside this section and the mouse talks to a renderer.
;--------------------------------------------------------------

; Takes the other board away first: it can be there from before a load too.
Function ChooseEngine()
	BoardEngine = 0
	If BoardRenderer != 2 && Lodestone.WebUIHasCapability("hud-view")
		BoardEngine = 1
	ElseIf BoardRenderer != 1 && Lodestone.HudDrawAvailable()
		BoardEngine = 2
	EndIf
	If BoardEngine != 1 && Lodestone.WebUIGetViewState("SHM_Board") >= 0
		Lodestone.WebUIDestroyView("SHM_Board")
	EndIf
	If BoardEngine != 2 && Lodestone.HudDrawGetState("SHM_BoardDrawn") >= 0
		Lodestone.HudDrawDestroy("SHM_BoardDrawn")
	EndIf
	Bool made = True
	If BoardEngine == 1
		made = Lodestone.WebUICreateHudView("SHM_Board", "Shieldmates/index.html")
	ElseIf BoardEngine == 2
		SetupDrawn()
		made = Lodestone.HudDrawCreate("SHM_BoardDrawn", "SKSE/Plugins/Shieldmates/board.json")
	EndIf
	If !made
		Log("board=failed engine=" + BoardEngine)
		BoardEngine = 0
	EndIf
EndFunction

String Function PanelName()
	If BoardEngine == 2
		Return "SHM_BoardDrawn"
	EndIf
	Return "SHM_Board"
EndFunction

; -1 unknown, 0 not ready, 1 hidden, 2 on screen, for either of them.
Int Function PanelState()
	If BoardEngine == 2
		Return Lodestone.HudDrawGetState("SHM_BoardDrawn")
	EndIf
	Return Lodestone.WebUIGetViewState("SHM_Board")
EndFunction

Bool Function ShowPanel()
	If BoardEngine == 2
		Return Lodestone.HudDrawShow("SHM_BoardDrawn")
	EndIf
	Return Lodestone.WebUIShow("SHM_Board")
EndFunction

Function HidePanel()
	If BoardEngine == 2
		Lodestone.HudDrawHide("SHM_BoardDrawn")
	Else
		Lodestone.WebUIHide("SHM_Board")
	EndIf
EndFunction

Function SendConfig()
	If BoardEngine == 2
		SendDrawnConfig()
	Else
		SendPageConfig()
	EndIf
EndFunction

Function SendNames()
	If BoardEngine == 2
		SendDrawnNames()
	Else
		SendPageNames()
	EndIf
EndFunction

Function SendStatus(Float[] afStatus)
	If BoardEngine == 2
		SendDrawnStatus(afStatus)
	Else
		SendPageStatus(afStatus)
	EndIf
EndFunction

; Only what changed since the last time, unless everything is asked for.
Function SendEffects(Float[] afStatus, Bool abAll)
	Int[] effects = new Int[128]
	If !BoardEffectsOff
		effects = Lodestone.GroupGetEffects()
	EndIf
	If effects.Length < 64
		Return
	EndIf
	If EffectsSent.Length != 64
		EffectsSent = new Int[64]
	EndIf
	Bool anyChanged = abAll
	Int position = 0
	While position < 8
		Bool occupied = Math.LogicalAnd(afStatus[position * 5 + 3] as Int, 1) != 0
		Bool rowChanged = occupied && abAll
		Int slot = position * 8
		Int stop = slot + 8
		While slot < stop
			If occupied
				If effects[slot] != EffectsSent[slot]
					EffectsSent[slot] = effects[slot]
					rowChanged = True
				EndIf
			ElseIf abAll
				; A place that emptied keeps its pictures while it fades. This only
				; makes sure that whoever comes in next is sent.
				EffectsSent[slot] = -1
			EndIf
			slot += 1
		EndWhile
		If rowChanged
			anyChanged = True
			If BoardEngine == 2
				SendDrawnEffects(position)
			EndIf
		EndIf
		position += 1
	EndWhile
	If anyChanged && BoardEngine != 2
		SendPageEffects()
	EndIf
EndFunction

;--------------------------------------------------------------
; Portraits. Live Portraits makes the picture and Lodestone hands it
; over; there is no event when it is ready, so each pass asks again.
; Only the four large rows have one. Without one the row shows its number.
;--------------------------------------------------------------

; The faces can take the place of the numbers: the option is on and what draws
; the board can show one.
Bool Function PortraitsUsable()
	If !PortraitsOn || BoardEngine == 0
		Return False
	EndIf
	If BoardEngine == 2
		Return Lodestone.WebUIHasCapability("live-portrait")
	EndIf
	Return Lodestone.WebUIHasCapability("live-portrait-page")
EndFunction

; Hides the portraits Live Portraits draws by itself while ours are the ones in use,
; and gives them back when either option falls or the board cannot show a face (the
; Prisma UI). While a conversation is open they are given back, so the large one of
; the conversation shows, and hidden again when it closes; any other menu changes
; nothing, that would blink. True from Lodestone only means the request was noted.
Function RefreshHideOwn()
	If !LodestoneReady()
		Return
	EndIf
	Bool want = !ShowLivePortraits && PortraitsUsable() && !DialogueOpen
	If want == HideAsked
		Return
	EndIf
	HideAsked = want
	Bool noted = Lodestone.LivePortraitHideOwn("Shieldmates", want)
	Log("portraits hide-own=" + want + " noted=" + noted)
EndFunction

; A new board has nothing asked for, whoever drew the old one. Only a pass calls
; this, from StartBoard().
Function ForgetPortraits()
	Lodestone.LivePortraitRelease("SHM_Board", None)
	Lodestone.LivePortraitRelease("SHM_BoardDrawn", None)
	PortraitActors = new Actor[4]
	PortraitDraw = new String[4]
	PortraitSent = new String[4]
EndFunction

; Asks for the portraits of the first four, drops those nobody wants any more and
; sends the board the faces that are ready. Everything is sent again when abAll.
Function SendPortraits(Float[] afStatus, Bool abAll)
	Bool changed = abAll
	If PortraitActors.Length != 4
		PortraitActors = new Actor[4]
		PortraitDraw = new String[4]
		PortraitSent = new String[4]
		changed = True
	EndIf
	Bool usable = PortraitsUsable()
	Actor[] members = Lodestone.GroupGetMembers()
	Actor[] wanted = new Actor[4]
	Int position = 0
	While position < 4
		If usable && position < members.Length
			If Math.LogicalAnd(afStatus[position * 5 + 3] as Int, 1) != 0
				wanted[position] = members[position]
			EndIf
		EndIf
		position += 1
	EndWhile
	String view = PanelName()
	; Somebody who moved to another position is still wanted: release afterwards.
	position = 0
	While position < 4
		Actor before = PortraitActors[position]
		If before != None && PositionOf(wanted, before) < 0
			Lodestone.LivePortraitRelease(view, before)
		EndIf
		If before != wanted[position]
			PortraitDraw[position] = ""
		EndIf
		position += 1
	EndWhile
	String[] faces = new String[4]
	position = 0
	While position < 4
		PortraitActors[position] = wanted[position]
		If wanted[position] != None
			faces[position] = PortraitFace(view, wanted[position], position)
		EndIf
		If faces[position] != PortraitSent[position]
			PortraitSent[position] = faces[position]
			changed = True
		EndIf
		position += 1
	EndWhile
	If !changed
		Return
	EndIf
	If BoardEngine == 2
		SendDrawnPortraits(faces)
	Else
		SendPageFaces(faces)
	EndIf
EndFunction

; "" while the picture is not ready, and then the text for a drawn picture or the
; address for a page. Asking again is harmless, so it is done on every pass until
; it is ready: a load, or a board hidden for a few seconds, takes the request.
String Function PortraitFace(String asView, Actor akActor, Int aiPosition)
	Bool ready = Lodestone.LivePortraitIsReady(akActor)
	If !ready || PortraitDraw[aiPosition] == ""
		PortraitDraw[aiPosition] = Lodestone.LivePortraitRequest(asView, akActor, 64)
	EndIf
	If !ready
		Return ""
	EndIf
	If BoardEngine == 2
		Return PortraitDraw[aiPosition]
	EndIf
	Return Lodestone.LivePortraitGetUrl(akActor)
EndFunction

; The picture first, then the number that shows it: the diamond is put away only
; when there is a face to take its place.
Function SendDrawnPortraits(String[] asFaces)
	String[] pictureKeys = new String[4]
	String[] keys = new String[4]
	Float[] numbers = new Float[4]
	Int position = 0
	While position < 4
		pictureKeys[position] = "portrait" + (position + 1)
		keys[position] = "face" + (position + 1)
		If asFaces[position] != ""
			numbers[position] = 1.0
		EndIf
		position += 1
	EndWhile
	Lodestone.HudDrawSetTexts("SHM_BoardDrawn", pictureKeys, asFaces)
	Lodestone.HudDrawSetFloats("SHM_BoardDrawn", keys, numbers, !BoardShown)
EndFunction

; The page gets the four addresses and puts them in the picture of its rows.
Function SendPageFaces(String[] asFaces)
	String text = asFaces[0] + "\t" + asFaces[1] + "\t" + asFaces[2] + "\t" + asFaces[3]
	Lodestone.WebUICall("SHM_Board", "SHM_Portraits", text)
EndFunction

Function SendSelected()
	Int position = -1
	Actor selected = Lodestone.GroupGetSelected()
	String name = "none"
	If selected != None
		Actor[] members = Lodestone.GroupGetMembers()
		position = PositionOf(members, selected)
		name = selected.GetDisplayName()
	EndIf
	String sent = position + "|" + name
	If sent != SelectedSent
		SelectedSent = sent
		If selected != None && position < 0
			Log("board selected=-1 name=" + name + " missing")
		Else
			Log("board selected=" + position + " name=" + name)
		EndIf
	EndIf
	If BoardEngine == 2
		SendDrawnSelected(position)
	Else
		Lodestone.WebUICall("SHM_Board", "SHM_Selected", "" + position)
	EndIf
EndFunction

; The page. Everything sent to it is numbers and separators: the engine may
; change the case of a literal word.
Function SendPageConfig()
	String text = BoardX + "," + BoardY + "," + BoardScale + "," + HighlightColor + "," + FarDistance
	Lodestone.WebUICall("SHM_Board", "SHM_Config", text)
EndFunction

Function SendPageStatus(Float[] afStatus)
	String text = ""
	Int position = 0
	While position < 8
		Int slot = position * 5
		Int health = (afStatus[slot] * 100.0) as Int
		Int magicka = (afStatus[slot + 1] * 100.0) as Int
		Int stamina = (afStatus[slot + 2] * 100.0) as Int
		Int flags = afStatus[slot + 3] as Int
		Int distance = afStatus[slot + 4] as Int
		text += health + "," + magicka + "," + stamina + "," + flags + "," + distance + ";"
		position += 1
	EndWhile
	Lodestone.WebUICall("SHM_Board", "SHM_Status", text)
EndFunction

Function SendPageEffects()
	String text = ""
	Int slot = 0
	While slot < 64
		text += EffectsSent[slot]
		If slot % 8 == 7
			text += ";"
		Else
			text += ","
		EndIf
		slot += 1
	EndWhile
	Lodestone.WebUICall("SHM_Board", "SHM_Effects", text)
EndFunction

; Names are free text, so they are joined with a tab and lose any tab of theirs.
Function SendPageNames()
	Actor[] members = Lodestone.GroupGetMembers()
	String text = ""
	Int position = 0
	While position < 8
		If position > 0
			text += "\t"
		EndIf
		If position < members.Length
			Actor member = members[position]
			If member != None
				text += WithoutTabs(member.GetDisplayName())
			EndIf
		EndIf
		position += 1
	EndWhile
	Lodestone.WebUICall("SHM_Board", "SHM_Names", text)
EndFunction

String Function WithoutTabs(String asName)
	Int at = StringUtil.Find(asName, "\t")
	While at >= 0
		String head = ""
		If at > 0
			head = StringUtil.Substring(asName, 0, at)
		EndIf
		String tail = ""
		If at + 1 < StringUtil.GetLength(asName)
			tail = StringUtil.Substring(asName, at + 1)
		EndIf
		asName = head + " " + tail
		at = StringUtil.Find(asName, "\t")
	EndWhile
	Return asName
EndFunction

; The drawn board. What the page works out for itself - which rows are up, what
; is low, which icon wins - is worked out here, with the same rules.
Function SetupDrawn()
	String[] fields = new String[12]
	fields[0] = "y"
	fields[1] = "health"
	fields[2] = "trail"
	fields[3] = "magicka"
	fields[4] = "stamina"
	fields[5] = "marked"
	fields[6] = "state"
	fields[7] = "far"
	fields[8] = "icons"
	fields[9] = "low"
	fields[10] = "hurt"
	fields[11] = "shown"
	DrawKeys = new String[96]
	DrawValues = new Float[96]
	DrawNames = new String[8]
	DrawJump = new Bool[8]
	EffectKinds = new Int[128]
	EffectLit = new Bool[128]
	EffectPlaces = new Float[128]
	Int index = 0
	While index < 96
		DrawKeys[index] = fields[index % 12] + (index / 12 + 1)
		index += 1
	EndWhile
EndFunction

Function SendDrawnConfig()
	Float size = BoardScale / 100.0
	String[] keys = new String[3]
	Float[] numbers = new Float[3]
	keys[0] = "scale"
	numbers[0] = size
	; The layout grows with the scale and the distance from the corner must not.
	keys[1] = "left"
	numbers[1] = BoardX / size
	keys[2] = "top"
	numbers[2] = BoardY / size
	Lodestone.HudDrawSetFloats("SHM_BoardDrawn", keys, numbers, True)

	Int red = Math.LogicalAnd(Math.RightShift(HighlightColor, 16), 255)
	Int green = Math.LogicalAnd(Math.RightShift(HighlightColor, 8), 255)
	Int blue = Math.LogicalAnd(HighlightColor, 255)
	String tone = "#" + HexByte(red) + HexByte(green) + HexByte(blue)
	String[] names = new String[3]
	String[] texts = new String[3]
	names[0] = "tone"
	texts[0] = tone
	names[1] = "toneClear"
	texts[1] = tone + "00"
	; The number inside the filled diamond stays readable on a dark color.
	names[2] = "toneInk"
	If 0.299 * red + 0.587 * green + 0.114 * blue > 110.0
		texts[2] = "#06151D"
	Else
		texts[2] = "#FFFFFF"
	EndIf
	Lodestone.HudDrawSetTexts("SHM_BoardDrawn", names, texts)
EndFunction

String Function HexByte(Int aiValue)
	String digits = "0123456789ABCDEF"
	Return StringUtil.GetNthChar(digits, aiValue / 16) + StringUtil.GetNthChar(digits, aiValue % 16)
EndFunction

; A place that emptied keeps the name while it fades.
Function SendDrawnNames()
	Actor[] members = Lodestone.GroupGetMembers()
	String[] keys = new String[8]
	Int position = 0
	While position < 8
		keys[position] = "name" + (position + 1)
		If position < members.Length
			Actor member = members[position]
			If member != None
				String memberName = member.GetDisplayName()
				If memberName != DrawNames[position]
					DrawNames[position] = memberName
					DrawJump[position] = True
				EndIf
			EndIf
		EndIf
		position += 1
	EndWhile
	Lodestone.HudDrawSetTexts("SHM_BoardDrawn", keys, DrawNames)
EndFunction

Function SendDrawnStatus(Float[] afStatus)
	Float top = 0.0
	Int position = 0
	While position < 8
		Int slot = position * 5
		Int at = position * 12
		Int flags = afStatus[slot + 3] as Int
		If Math.LogicalAnd(flags, 1) == 0
			DrawValues[at + 11] = 0.0
		Else
			Bool jumps = DrawJump[position] || DrawValues[at + 11] == 0.0
			Int health = (afStatus[slot] * 100.0) as Int
			Bool low = health > 0 && health <= 25
			Bool far = afStatus[slot + 4] < 0.0 || afStatus[slot + 4] > FarDistance
			; One state at a time, the most urgent, so the name keeps its room.
			Int urgent = 0
			If Math.LogicalAnd(flags, 4) != 0
				urgent = 3
			ElseIf Math.LogicalAnd(flags, 2) != 0
				urgent = 2
			ElseIf Math.LogicalAnd(flags, 8) != 0
				urgent = 1
			EndIf
			DrawValues[at] = top
			DrawValues[at + 1] = Fraction(afStatus[slot])
			DrawValues[at + 2] = DrawValues[at + 1]
			DrawValues[at + 3] = Fraction(afStatus[slot + 1])
			DrawValues[at + 4] = Fraction(afStatus[slot + 2])
			DrawValues[at + 6] = urgent
			DrawValues[at + 7] = far as Float
			DrawValues[at + 8] = (far as Int) + ((urgent > 0) as Int)
			DrawValues[at + 9] = low as Float
			DrawValues[at + 10] = (low || urgent > 1) as Float
			If far
				DrawValues[at + 11] = 0.5
			Else
				DrawValues[at + 11] = 1.0
			EndIf
			If jumps && BoardShown
				PlaceRow(at)
			EndIf
			DrawJump[position] = False
			If position < 4
				top += 57.0
			Else
				top += 34.0
			EndIf
		EndIf
		position += 1
	EndWhile
	; Nothing moves on a board that is not on screen yet.
	Lodestone.HudDrawSetFloats("SHM_BoardDrawn", DrawKeys, DrawValues, !BoardShown)
EndFunction

; Every picture of one row. One that stays keeps its place in the arrays and
; slides; one that comes in takes a dark place, which is moved before it lights
; up. In a row that comes in, or changes hands, nothing moves.
Function SendDrawnEffects(Int aiPosition)
	Int first = aiPosition * 16
	Bool jumps = !BoardShown || DrawJump[aiPosition] || DrawValues[aiPosition * 12 + 11] == 0.0
	String row = "x" + (aiPosition + 1)
	Float step = 22.0
	If aiPosition > 3
		step = 15.0
	EndIf
	Bool[] wasLit = new Bool[16]
	Int slot = 0
	While slot < 16
		wasLit[slot] = EffectLit[first + slot]
		EffectLit[first + slot] = False
		slot += 1
	EndWhile
	Int index = 0
	While index < 8
		Int kind = EffectsSent[aiPosition * 8 + index]
		If kind > 0
			slot = FindEffectSlot(first, (index / 4) * 8, kind, wasLit)
			EffectKinds[first + slot] = kind
			EffectLit[first + slot] = True
			EffectPlaces[first + slot] = 300.0 + (index % 4) * step
			If !wasLit[slot] && !jumps
				PlaceEffect("place" + slot + row, EffectPlaces[first + slot])
			EndIf
		EndIf
		index += 1
	EndWhile

	String[] pictureKeys = new String[16]
	String[] pictures = new String[16]
	String[] keys = new String[32]
	Float[] numbers = new Float[32]
	slot = 0
	While slot < 16
		pictureKeys[slot] = "effect" + slot + row
		If EffectKinds[first + slot] > 0
			pictures[slot] = "SKSE/Plugins/Shieldmates/effect-" + EffectKinds[first + slot] + ".svg"
		EndIf
		keys[slot] = "place" + slot + row
		numbers[slot] = EffectPlaces[first + slot]
		keys[slot + 16] = "lit" + slot + row
		numbers[slot + 16] = EffectLit[first + slot] as Float
		slot += 1
	EndWhile
	Lodestone.HudDrawSetTexts("SHM_BoardDrawn", pictureKeys, pictures)
	Lodestone.HudDrawSetFloats("SHM_BoardDrawn", keys, numbers, jumps)
EndFunction

; Where this effect was lit, or the first place that was dark. At most four are lit
; in a half of eight, so there always is one.
Int Function FindEffectSlot(Int aiFirst, Int aiHalf, Int aiKind, Bool[] abWasLit)
	Int free = -1
	Int slot = aiHalf
	While slot < aiHalf + 8
		If abWasLit[slot]
			If EffectKinds[aiFirst + slot] == aiKind
				Return slot
			EndIf
		ElseIf free < 0 && !EffectLit[aiFirst + slot]
			free = slot
		EndIf
		slot += 1
	EndWhile
	Return free
EndFunction

Function PlaceEffect(String asKey, Float afPlace)
	String[] keys = new String[1]
	Float[] numbers = new Float[1]
	keys[0] = asKey
	numbers[0] = afPlace
	Lodestone.HudDrawSetFloats("SHM_BoardDrawn", keys, numbers, True)
EndFunction

; A row that comes in, or changes hands, starts level and in its place: the
; first six numbers of a row are the ones that would travel.
Function PlaceRow(Int aiFirst)
	String[] keys = new String[6]
	Float[] numbers = new Float[6]
	Int index = 0
	While index < 6
		keys[index] = DrawKeys[aiFirst + index]
		numbers[index] = DrawValues[aiFirst + index]
		index += 1
	EndWhile
	Lodestone.HudDrawSetFloats("SHM_BoardDrawn", keys, numbers, True)
EndFunction

Float Function Fraction(Float afValue)
	If afValue < 0.0
		Return 0.0
	ElseIf afValue > 1.0
		Return 1.0
	EndIf
	Return afValue
EndFunction

; Only the marks are sent: a pass can be half way through the other numbers.
Function SendDrawnSelected(Int aiPosition)
	String[] keys = new String[8]
	Float[] marks = new Float[8]
	Int position = 0
	While position < 8
		Int at = position * 12 + 5
		keys[position] = DrawKeys[at]
		marks[position] = (position == aiPosition) as Float
		DrawValues[at] = marks[position]
		position += 1
	EndWhile
	If BoardShown
		Lodestone.HudDrawSetFloats("SHM_BoardDrawn", keys, marks)
	EndIf
EndFunction

;--------------------------------------------------------------
; Menus
;--------------------------------------------------------------

; Menu registrations do not survive a load, so they are made again and what is
; open is asked of the engine. CustomMenu is the one UIExtensions opens.
Function SetupMenus()
	MenuNames = new String[25]
	MenuNames[0] = "InventoryMenu"
	MenuNames[1] = "MagicMenu"
	MenuNames[2] = "ContainerMenu"
	MenuNames[3] = "BarterMenu"
	MenuNames[4] = "GiftMenu"
	MenuNames[5] = "TweenMenu"
	MenuNames[6] = "FavoritesMenu"
	MenuNames[7] = "Journal Menu"
	MenuNames[8] = "MapMenu"
	MenuNames[9] = "StatsMenu"
	MenuNames[10] = "LevelUp Menu"
	MenuNames[11] = "Book Menu"
	MenuNames[12] = "Lockpicking Menu"
	MenuNames[13] = "Sleep/Wait Menu"
	MenuNames[14] = "MessageBoxMenu"
	MenuNames[15] = "Console"
	MenuNames[16] = "Crafting Menu"
	MenuNames[17] = "Training Menu"
	MenuNames[18] = "Tutorial Menu"
	MenuNames[19] = "RaceSex Menu"
	MenuNames[20] = "Loading Menu"
	MenuNames[21] = "Main Menu"
	MenuNames[22] = "Credits Menu"
	MenuNames[23] = "Quantity Menu"
	MenuNames[24] = "CustomMenu"
	MenuOpen = new Bool[25]
	Int index = 0
	While index < 25
		RegisterForMenu(MenuNames[index])
		MenuOpen[index] = UI.IsMenuOpen(MenuNames[index])
		index += 1
	EndWhile
	RegisterForMenu("Dialogue Menu")
	DialogueOpen = UI.IsMenuOpen("Dialogue Menu")
EndFunction

; The events can come late or in the wrong order, and a mark would stay on a menu
; that is gone. Ask the engine again, only about the marked ones.
Function ConfirmMenus()
	If !MenusReady
		Return
	EndIf
	Int index = 0
	While index < 25
		If MenuOpen[index] && !UI.IsMenuOpen(MenuNames[index])
			MenuOpen[index] = False
			Log("menu=stale name=" + MenuNames[index])
		EndIf
		index += 1
	EndWhile
EndFunction

; The first menu marked as open, or "" when there is none.
String Function OpenMenuName()
	If !MenusReady
		Return ""
	EndIf
	Int index = MenuOpen.Find(True)
	If index < 0
		Return ""
	EndIf
	Return MenuNames[index]
EndFunction

Event OnMenuOpen(String asMenu)
	If asMenu == "Dialogue Menu"
		SetDialogue(True)
		Return
	EndIf
	SetMenu(asMenu, True)
EndEvent

Event OnMenuClose(String asMenu)
	If asMenu == "Dialogue Menu"
		SetDialogue(False)
		Return
	EndIf
	SetMenu(asMenu, False)
EndEvent

; The conversation is not in MenuNames: the board stays on screen in it.
Function SetDialogue(Bool abOpen)
	DialogueOpen = abOpen
	RefreshHideOwn()
EndFunction

Function SetMenu(String asMenu, Bool abOpen)
	Int index = MenuNames.Find(asMenu)
	If index >= 0
		; A close that comes while the engine still has the menu open (a late
		; one, from an earlier opening) leaves the mark: the pass asks again.
		MenuOpen[index] = abOpen || UI.IsMenuOpen(asMenu)
		UpdateBoard()
	EndIf
EndFunction

;--------------------------------------------------------------
; TrueHUD
;--------------------------------------------------------------

; Without TrueHUD there is nothing to mark and nothing to say.
Function RefreshTrueHUD()
	If !LodestoneReady()
		Return
	EndIf
	If !Lodestone.GroupTrueHUDAvailable()
		Return
	EndIf
	Lodestone.GroupSetTrueHUDMirror(TrueHUDEnabled, HighlightColor)
	If TrueHUDEnabled
		Log("truehud mirror=on color=" + HighlightColor)
	Else
		Log("truehud mirror=off")
	EndIf
EndFunction

Event OnGroupMemberJoined(Actor akMember, Int aiPosition)
	RefreshBoard()
EndEvent

Event OnGroupMemberLeft(Actor akMember, Int aiPosition)
	RefreshBoard()
EndEvent

;--------------------------------------------------------------
; Helpers
;--------------------------------------------------------------

Bool Function Pick(Actor akMember, String asAction, String asSource, String asVia)
	If Lodestone.GroupSetSelected(akMember, asSource)
		Return Report(asAction, "selected", True, asVia)
	EndIf
	Return Report(asAction, "refused", False, asVia)
EndFunction

; Logs the action with the name of whoever is selected afterwards.
Bool Function Report(String asAction, String asResult, Bool abWrote, String asVia)
	String selectedName = "none"
	If LodestoneReady()
		Actor selected = Lodestone.GroupGetSelected()
		If selected != None
			selectedName = selected.GetDisplayName()
		EndIf
	EndIf
	String text = "action=" + asAction + " result=" + asResult + " selected=" + selectedName
	If asVia != ""
		text += " via=" + asVia
	EndIf
	Log(text)
	Return abWrote
EndFunction

Function Log(String asLine)
	Debug.Trace("[SHM] " + asLine)
EndFunction
