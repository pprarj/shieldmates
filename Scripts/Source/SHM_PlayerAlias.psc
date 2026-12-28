Scriptname SHM_PlayerAlias extends ReferenceAlias
{Shieldmates: sets the quest up again after every load.}

Event OnPlayerLoadGame()
	SHM_Main main = GetOwningQuest() as SHM_Main
	If main != None
		main.Setup()
	EndIf
EndEvent
