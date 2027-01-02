Scriptname SHM_Settings Hidden
{Shieldmates: optional data and the settings file. Nothing else here talks to PapyrusUtil, which is
optional: ask SHM_Main.SettingsAvailable() before calling any of these. The file
is Data/SKSE/Plugins/Shieldmates_User.json.}

String Function FileName() Global
	Return "../Shieldmates_User"
EndFunction

Bool Function Exists() Global
	Return JsonUtil.GetIntValue(FileName(), "shm_saved", 0) != 0
EndFunction

Bool Function Has(String asName) Global
	Return JsonUtil.HasIntValue(FileName(), "shm_" + asName)
EndFunction

Int Function Read(String asName) Global
	Return JsonUtil.GetIntValue(FileName(), "shm_" + asName, 0)
EndFunction

Function Write(String asName, Int aiValue) Global
	JsonUtil.SetIntValue(FileName(), "shm_" + asName, aiValue)
EndFunction

; Marks the file as complete and puts it on the disk. What is only written would
; be gone with the next load.
Bool Function Commit() Global
	; D093. Drop the obsolete key only on an explicit save, never on import.
	JsonUtil.UnsetIntValue(FileName(), "shm_family_off")
	Write("format", 1)
	Write("saved", 1)
	Return JsonUtil.Save(FileName())
EndFunction

; Beastmaster keeps its pet's progression on the actor and removes the key
; on release. A missing value must fall back to the actor's own level.
Int Function PetLevel(Actor akPet) Global
	Return StorageUtil.GetIntValue(akPet, "Beastmaster.level", 0)
EndFunction
