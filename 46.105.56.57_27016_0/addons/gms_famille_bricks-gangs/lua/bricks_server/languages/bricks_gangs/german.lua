-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/languages/bricks_gangs/german.lua
BRICKS_SERVER.Func.AddLanguageStrings( "german", {
    ["gang"] = "Gang",
    ["gangNew"] = "Neue Gang",
    ["gangRequestCooldown"] = "Bitte warte, bevor du weitere Gangs anforderst!",
    ["gangRequestDataCooldown"] = "Bitte warte, bevor du Daten über eine andere Gang anforderst.",
    ["gangNewUpgrade"] = "Neue Verbesserung",
    ["gangUpgradeTierEdit"] = "%s - Stufe %d",
    ["gangNewAchievement"] = "Neuen Erfolg",
    ["gangNewTerritory"] = "Neues Gebiet",
    ["gangRewardTime"] = "Belohnungszeit",
    ["gangRewardTimeQuery"] = "Wie oft sollen Gangmitglieder Belohnungen erhalten?",
    ["gangRewards"] = "Belohnungen",
    ["gangNewLeaderboard"] = "Neue Bestenliste",
    ["gangRankQuery"] = "Auf welchen Rang möchtest du das setzen?",
    ["gangPlayerAlreadyRank"] = "Der Spieler hat schon diesen Rang.",
    ["gangInvalidRank"] = "Ungültiger Rang.",
    ["gangKick"] = "Rauswerfen",
    ["gangKickConfirm"] = "Bist du dir sicher, dass du diesen Spieler aus der Gang werfen möchtest?",
    ["gangSetOwner"] = "Leiter einstellen",

    ["gangInbox"] = "GANG-POSTEINGANG",
    ["gangNoNotifications"] = "Du hast keine Benachrichtigungen.",
    ["gangTimeAgo"] = "vor %s",
    ["gangNotification"] = "Gang Benachrichtigung",
    ["gangNotificationHeader"] = "Was soll der Titel der Benachrichtigung sein?",
    ["gangAdminNotification"] = "Admin-Benachrichtigung",
    ["gangNotificationBody"] = "Was soll der Inhalt der Benachrichtigung sein?",
    ["gangAdminNotificationSent"] = "Sende eine Admin-Benachrichtigung an %s!",

    ["gangVariables"] = "Gangvariablen",
    ["gangUpgrades"] = "Gangverbesserungen",
    ["gangAchievements"] = "Gangerfolge",
    ["gangTerritories"] = "Ganggebiete",
    ["gangLeaderboards"] = "Gang-Bestenlisten",

    ["gangClaimedAchievement"] = "Erfolgreich beanspruchte Belohnungen",
    ["gangAlreadyAssociation"] = "Deine Gang führt bereits eine Art dieser Diplomatie mit einer anderen Gang.",
    ["gangAlreadySentAssociation"] = "Deine Gang hat bereits eine Diplomatie-Anfrage an diese Gang versendet!",
    ["gangAssociationSent"] = "Diplomatie-Anfrage erfolgreich versendet.",
    ["gangAssociationAccepted"] = "Diplomatie-Anfrage angenommen.",
    ["gangNoAssociation"] = "Deine Gang führt keine Diplomatie mit dieser Gang.",
    ["gangAssociationDissolved"] = "Diplomatie aufgelöst!",

    ["gangOwner"] = "Besitzer",
    ["gangOfficer"] = "Offizier",
    ["gangMember"] = "Mitglied",

    ["gangCannotDeposit"] = "Du kannst diese Waffe nicht einlagern.",
    ["gangStorageFullError"] = "Dein Ganglager ist voll!",
    ["gangDepositedItem"] = "Du hast einen Gegenstand in das Lager deiner Gang eingezahlt.",
    ["gangDroppedItem"] = "Einen Gegenstand aus dem Lager der Gang fallen gelassen.",
    ["gangUsedItem"] = "Benutze einen Gegenstand aus dem Lager deiner Gang.",
    ["gangCantUse"] = "Du kannst das nicht benutzen!",

    ["gangKicked"] = "Du wurdest aus der Gang %s geworfen!",
    ["gangAlreadyIn"] = "Du bist bereits Mitglied einer Gang!",
    ["gangNameLength"] = "Der Gangname kann nicht länger als %d Zeichen sein!",
    ["gangIconLength"] = "Die URL des Ganglogos kann nicht länger als %d Zeichen sein!",
    ["gangCreatedFor"] = "Du hast eine neue Gang für %s erstellt!",
    ["gangCreated"] = "Deine neue Gang wurde erstellt.",
    ["gangCreationNoMoney"] = "Du hast nicht genügend Geld, du brauchst %s!",
    ["gangWaitBeforeSaving"] = "Bitte warte %d Sekunden warten, bevor du erneut Änderungen speicherst.",
    ["gangRolesUpdated"] = "Gangrollen aktualisiert!",
    ["gangCannotTarget"] = "Du kannst diesen Spieler nicht auswählen!",
    ["gangRankNotExists"] = "Dieser Rang existiert nicht.",
    ["gangCantPromote"] = "Du kannst niemanden in einen höheren oder gleichrangigen Rang befördern.",
    ["gangRankSet"] = "Der Rang wurde erfolgreich gesetzt.",
    ["gangRankSetFail"] = "Es gab einen Fehler bei der Rangvergabe.",
    ["gangSettingsUpdated"] = "Gangeinstellungen erfolgreich aktualisiert.",
    ["gangPlayerKicked"] = "Du hast den Spieler %s aus deiner Gang geworfen.",
    ["gangPlayerKickError"] = "Es gab einen Fehler beim Rauswurf aus der Gang.",
    ["gangWaitBeforeInvite"] = "Bitte warte 5 Sekunden, bevor du einen neuen Spieler einlädst.",
    ["gangPlayerOffline"] = "Dieser Spieler ist nicht länger online.",
    ["gangPlayerAlreadyInvited"] = "Dieser Spieler wurde bereits eingeladen.",
    ["gangPlayerInvited"] = "Du hast den Spieler %s in deine Gang eingeladen.",
    ["gangInviteReceived"] = "Du wurdest eingeladen, der Gang %s beizutreten! Schreibe !gang um beizutreten.",
    ["gangLeaveCurrent"] = "Du musst zuerst deine aktuelle Gang verlassen.",
    ["gangReachedMemberLimit"] = "Die Gang hat bereits ihr Mitgliederlimit erreicht.",
    ["gangJoined"] = "Du bist erfolgreich der Gang %s beizutreten!",
    ["gangNotEnoughMoney"] = "Du hast nicht genügend Geld dabei!",
    ["gangDepositedMoney"] = "Du hast %s in die Gang eingezahlt.",
    ["gangWithdrewMoney"] = "Du hast dir %s aus der Gang ausgezahlt.",
    ["gangDisbanded"] = "Du hast die Gang %s erfolgreich aufgelöst!",
    ["gangOwnershipTransfered"] = "Du hast die Besitztümerrechte der Gang %s auf %s übertragen!",
    ["gangLeft"] = "Du hast die Gang %s verlassen!",

    ["gangTerritoryCaptured"] = "Deine Gang hat das Gebiet %s erfolgreich eingenommen!",
    ["gangIncorrectLevel"] = "Deine Gang hat nicht die benötigte Stufe, um diese Verbesserung freizuschalten.",
    ["gangIncorrectGroup"] = "Du hast nicht den richtigen Rang, um die Verbesserung freizuschalten.",
    ["gangUpgradeBought"] = "Verbesserung für %s gekauft!",
    ["gangNotEnoughFunds"] = "Deine Gang hat nicht genügend Geld, um diese Verbesserung zu kaufen.",

    ["gangAddAchievement"] = "Erfolg hinzufügen",
    ["gangNewAchievementType"] = "Welche Art von Erfolg möchtest du hinzufügen?",
    ["gangAddLeaderboard"] = "Bestenliste hinzufügen",
    ["gangNewLeaderboardType"] = "Welche Art von Bestenliste möchtest du hinzufügen?",
    ["gangAddTerritory"] = "Gebiet hinzufügen",
    ["gangAddTier"] = "Stufe hinzufügen",
    ["gangTierX"] = "Stufe %d",
    ["gangNewUpgradeType"] = "Was soll die neue Verbesserung sein?",
    ["gangNewUpgradeDesc"] = "Beschreibung der neuen Verbesserung",

    ["gangDepositMenu"] = "Gang - Einzahlungsmenü",
    ["gangDepositInventoryQuery"] = "Möchtest du %s aus deinem Inventar einzahlen?",
    ["gangDepositPlayerQuery"] = "Möchtest du %s einzahlen?",
    ["gangNoDepositItems"] = "Du hast keinen Gegenstand, der eingezahlt werden kann.",

    ["gangMenu"] = "Gang Menü",
    ["gangNone"] = "Keine Gang",
    ["gangID"] = "ID: %d",
    ["gangDashboard"] = "Startseite",
    ["gangMembers"] = "Mitglieder",
    ["gangStorage"] = "Lager",
    ["gangUpgrades"] = "Verbesserungen",
    ["gangBalance"] = "Kontostand",
    ["gangAchievements"] = "Erfolge",
    ["gangAssociations"] = "Diplomatie",
    ["gangLeaderboards"] = "Bestenlisten",
    ["gangTerritories"] = "Gebiete",
    ["gangRanks"] = "Ränge",
    ["gangCreate"] = "Erstelle eine Gang",
    ["gangProgress"] = "Fortschritt: %s",

    ["gangNoneFound"] = "Es wurde keine Gang gefunden, die deiner Suchanfrage entspricht.",
    ["gangMemberCount"] = "%d/%d Mitglieder",
    ["gangFailedToLoad"] = "Es gab einen Fehler beim Laden der Gangdata!",
    ["gangSetRank"] = "Setze Rang",
    ["gangDissolveAssociation"] = "Möchtest du diese diplomatische Beziehung auflösen?",
    ["gangAssociationStatus"] = "Status: %s",
    ["gangNeutral"] = "Neutral",
    ["gangCreateString"] = "Erstelle eine Gang für %s",
    ["gangName"] = "Gangname:",
    ["gangIcon"] = "Logo URL:",
    
    ["gangInformation"] = "GANG INFORMATION",
    ["gangChat"] = "GANG CHAT",
    ["gangMessage"] = "Schreibe eine Nachricht",
    ["gangActions"] = "GANG AKTIONEN",
    ["gangDepositMoney"] = "Geld einzahlen",
    ["gangDepositMoneyQuery"] = "Wie viel Geld möchtest du einzahlen?",
    ["gangDepositMoneyLess"] = "Du kannst nicht weniger als %s einzahlen!",
    ["gangDepositMoneyMuch"] = "Dein Gangkonto kann die Summe nicht halten, du musst den maximalen Kontostand erhöhen!",
    ["gangWithdrawMoney"] = "Geld auszahlen",
    ["gangWithdrawMoneyQuery"] = "Wie viel Geld möchtest du auszahlen?",
    ["gangWithdrawMoneyLess"] = "Du kannst nicht weniger als %s auszahlen!",
    ["gangWithdrawMoneyMuch"] = "Deine Gang hat nicht genug Geld auf dem Konto!",
    ["gangInvitePlayer"] = "Spieler einladen",
    ["gangInvitePlayerQuery"] = "Welchen Spieler möchtest du in die Gang einladen?",
    ["gangDisband"] = "Gang auflösen",
    ["gangDisbandQuery"] = "Die Löschung einer Gang kann nicht widerrufen werden, gebe %s zur Bestätigung ein.",
    ["gangTransfer"] = "Eigentum übertragen",
    ["gangTransferQuery"] = "Wer soll der neue Eigentümer der Gang sein?",
    ["gangLeave"] = "Gang verlassen",
    ["gangLeaveQuery"] = "Bist du dir sicher, dass du diese Gang verlassen möchtest?",
    ["gangMemberUpper"] = "GANG MITGLIEDER",
    ["gangHighestRank"] = "Höchster Rang",
    ["gangLowestRank"] = "Niedrigster Rang",

    ["gangUnsavedChanges"] = "Warnung! Du hast ungespeicherte Änderungen vorgenommen.",
    ["gangSaveChanges"] = "Änderungen speichern",
    ["gangReset"] = "Zurücksetzen",
    ["gangRanksUpper"] = "GANGRÄNGE",
    ["gangNewRank"] = "Neuer Rang",
    ["gangRankName"] = "Rangname",
    ["gangRankColor"] = "Rangfarbe",
    ["gangClearPerms"] = "Berechtigungen löschen",
    ["gangDeleteRank"] = "Lösche Rang",
    ["gangDeleteRankQuery"] = "Bist du dir sicher, dass du diesen Rang entfernen möchtest?",

    ["gangStorageUpper"] = "GANGLAGER",
    ["gangStorageProgress"] = "Lagerbestand %d/%d",
    ["gangClaimed"] = "Erobert",
    ["gangUnclaimed"] = "Frei",
    ["gangClaimedAgo"] = "Vor %s erobert",
    ["gangRewardsEvery"] = "Alle %s vergeben",
    ["gangBuyUpgrade"] = "Möchtest du diese Verbesserung für %s kaufen?",
    ["gangUpgradeTier"] = "Verbesserungsstufe %d/%d",
    ["gangCurrent"] = "Aktuell: %s",
    ["gangNext"] = "Nächste Stufe: %s",

    ["gangTerritoryUpper"] = "GEBIETE",
    ["gangCaptured"] = "EROBERT",
    ["gangTerritoryAlready"] = "Deine Gang hat dieses Gebiet bereits erobert!",
    ["gangCaptureFail"] = "Du bist zu weit entfernt oder gestorben, Eroberung fehlgeschlagen!",
    ["gangTerritoryPlaced"] = "Gebiet erfolgreich platziert.",
    ["gangInvalidTerritory"] = "Ungültiges Gebiet, wähle ein gültiges Gebiet im Toolgun Menü.",
    ["gangTerritoryRemoved"] = "Gebiet erfolgreich entfernt.",
    ["gangTerritoryRemoveFail"] = "Du kannst dieses Tool nur zum Platzieren/Entfernen von Gebieten genutzt werden.",
    ["gangTerritoryDesc"] = "Entfernt und Platziert Gebiete von Bricks Servers, Linksklick - Platzieren, Rechtsklick - Entfernen.",
    ["gangTerritory"] = "Gebiet",
    ["gangTerritoryPlacer"] = "Gebieteplatzierer",
    ["gangTerritoryDescSmall"] = "Platziert und Entfernt Gebiete von Bricks Servers.",
    ["gangTerritoryInstructions"] = "Linksklick - Platzieren, Rechtsklick - Entfernen.",

    ["gangSettings"] = "Einstellungen",
    ["gangManagement"] = "Management",
    ["gangChatLower"] = "Gangchat",
    ["gangDepositItems"] = "Gegenstände einlagern",
    ["gangWithdrawItems"] = "Gegenstände auslagern",
    ["gangViewStorage"] = "Lagerbestand ansehen",
    ["gangEditRoles"] = "Gruppen bearbeiten",
    ["gangEditSettings"] = "Einstellungen bearbeiten",
    ["gangInvitePlayers"] = "Spieler einladen",
    ["gangKickPlayers"] = "Spieler rauswerfen",
    ["gangChangeRank"] = "Ändert den Rang eines Spielers",
    ["gangPurchaseUpgrades"] = "Kaufe Verbesserungen",
    ["gangAcceptDeclineInbox"] = "Posteingangs-Benachrichtigungen akzeptieren/ablehnen",
    ["gangAssociationSend"] = "Sende Diplomatieanfrage",
    ["gangAssociationAccept"] = "Akzeptiere Diplomatieeinladung",
    ["gangSendChatMessages"] = "Sende Chatnachrichten",
    ["gangMaxMembers"] = "Max Mitglieder",
    ["gangMaxBalance"] = "Max Kontostand",
    ["gangStorageSlots"] = "Lagerplätze",
    ["gangXSlots"] = "%d Plätze",
    ["gangSlots"] = "Plätze",
    ["gangIncreasedHealth"] = "Verbesserte Gesundheit",
    ["gangExtraHealth"] = "Extra Gesundheit",
    ["gangXHP"] = "+%d HP",
    ["gangIncreasedArmor"] = "Verbesserte Rüstung",
    ["gangXAP"] = "+%d AP",
    ["gangExtraArmor"] = "Extra Rüstung",
    ["gangIncreasedSalary"] = "Erhöhtes Gehalt",
    ["gangExtraSalary"] = "Extra Gehalt",
    ["gangPermWeapon"] = "Permanente Waffe",
    ["gangWeapon"] = "Waffen",
    ["gangBalanceFull"] = "Gang-Kontostand",
    ["gangMembersFull"] = "Gangmitglieder",
    ["gangStorageFull"] = "Ganglager",
    ["gangItems"] = "Gegenstände",
    ["gangItem"] = "Gegenstand",
    ["gangLevel"] = "Ganglevel",
    ["gangInvite"] = "Gangeinladung",
    ["gangInviteReceivedInbox"] = "Du wurdest eingeladen, der Gang %s beizutreten!",
    ["gangAssociationInvite"] = "Diplomatie-Anfrage",
    ["gangAssociationInviteInbox"] = "Die Gang %s hat angefragt, die Diplomatie mit eurer Gang auf '%s' zu setzen!",
    ["gangAssociationCreated"] = "Diplomatie gestartet",
    ["gangAssociationCreatedInbox"] = "Deine Gang führt nur die Diplomatieart '%s'mit der Gang %s!",
    ["gangAssociationDissolved"] = "Diplomatisches Verhältnis aufgelöst!",
    ["gangAssociationDissolvedInbox"] = "Euer diplomatisches Verhältnis mit der Gang %s wurde aufgelöst.",
    ["gangInboxAchievement"] = "Gangerfolg",
    ["gangInboxAchievementCompleted"] = "Deine Gang hat den Erfolg '%s' erreicht.",
    ["gangInboxAchievementCompletedReward"] = "Deine Gang hat den Erfolg '%s' abgeschlossen, Belohnung(en): %s!",
    ["gangExperienceFull"] = "Gangerfahrung",
    ["gangJobWhitelist"] = "Job Whitelist",
    ["gangJobs"] = "Jobs",
    ["gangJobsSelect"] = "Wähle die Teams aus, für welche die Spieler gewhitelistet werden.",
    ["gangStorageItems"] = "Lagere Gegenstände",
    ["gangAllyRequest"] = "Bist du dir sicher, dass du mit dieser Gang ein Bündnis anfragen möchtest?",
    ["gangWarRequest"] = "Bist du dir sicher, dass du mit dieser Gang Krieg führen möchtest?",
    ["gangSetLevel"] = "Setze Level",
    ["gangSetLevelQuery"] = "Was soll das neue Level der Gang sein?",
    ["gangSetLevelMsg"] = "Das Level der Gang %s wurde auf %d gesetzt!",
    ["gangAddExperience"] = "Füge Erfahrung hinzu",
    ["gangAddExperienceQuery"] = "Wie viel Erfahrung möchtest du dieser Gang hinzufügen?",
    ["gangAddExperienceMsg"] = "Du hast %s Erfahrungspunkte der Gang %s hinzugefügt!",
    ["gangSetBalance"] = "Setze Kontostand",
    ["gangSetBalanceQuery"] = "Was soll der neue Kontostand der Gang sein?",
    ["gangSetBalanceMsg"] = "Du hast den Kontostand der Gang %s auf %s gesetzt!",
    ["gangAddBalance"] = "Kontostand erhöhen",
    ["gangAddBalanceQuery"] = "Wie viel Geld möchtest du der Gang hinzufügen?",
    ["gangAddBalanceMsg"] = "Du hast %s dem Kontostand der Gang %s hinzugefügt!",
    ["gangViewMembers"] = "Mitglieder ansehen",
    ["gangCantKickOwner"] = "Du kannst den Besitzer der Gang nicht rauswerfen!",
    ["gangKickSuccessAdmin"] = "Du hast das Mitglied der Gang erfolgreich rausgeworfen.",
    ["gangKickFailAdmin"] = "Es gab einen Fehler beim Rauswurf des Gangmitglieds.",
    ["gangSetRankSuccessAdmin"] = "Den Rang des Gangmitglieds erfolgreich gesetzt.",
    ["gangSetRankFailAdmin"] = "Es gab einen Fehler beim Setzen des Rangs des Gangmitglieds.",
    ["gangMemberAlreadyOwner"] = "Dieser Spieler ist bereits der Besitzer der Gang.",
    ["gangNotMember"] = "Dieser Spieler ist nicht Mitglied der Gang.",
    ["gangOwnershipTransferedAdmin"] = "Besitztumsrechte der Gang erfolgreich übertragen.",
    ["gangDeleteAdminQuery"] = "Die Löschung einer Gang kann nicht widerrufen werden, gebe %s zur Bestätigung ein.",
    ["gangDeleteSuccessAdmin"] = "Du hast die Gang %s erfolgreich gelöscht!",
    ["gangMenuBind"] = "Gangmenü - Bind",

    ["gangTerritoryBeingCaptured"] = "Dein Ganggebiet %s wird gerade erobert!",
} )
