-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/languages/bricks_gangs/polish.lua
BRICKS_SERVER.Func.AddLanguageStrings( "polish", {
    ["gang"] = "Gang",
    ["gangNew"] = "Nowy Gang",
    ["gangRequestCooldown"] = "Poczekaj prosze, zanim złożysz prośbe o nowy gang!",
    ["gangRequestDataCooldown"] = "Poczekaj prosze, zanim złożysz prośbe o informacje o kolejnym gangu!",
    ["gangNewUpgrade"] = "Nowe ulepszenie",
    ["gangUpgradeTierEdit"] = "%s - Tier %d",
    ["gangNewAchievement"] = "Nowe osiągnięcie",
    ["gangNewTerritory"] = "Nowe terytorium",
    ["gangRewardTime"] = "Czas nagrody",
    ["gangRewardTimeQuery"] = "Jak często okupujący gang powinien dostawać nagrody?",
    ["gangRewards"] = "Nagrody",
    ["gangNewLeaderboard"] = "Nowa tablica wyników",
    ["gangRankQuery"] = "Jaką range chciałbyś im ustawić?",
    ["gangPlayerAlreadyRank"] = "Gracz ma obecnie tą range!",
    ["gangInvalidRank"] = "Niepoprawna ranga.",
    ["gangKick"] = "Kick",
    ["gangKickConfirm"] = "Jesteś pewien ,że chcesz wyrzucić członka?",
    ["gangSetOwner"] = "Ustaw właściciela",
 
    ["gangInbox"] = "GANG INBOX",
    ["gangNoNotifications"] = "Nie masz żadnych powiadomień!",
    ["gangTimeAgo"] = "%s temu",
    ["gangNotification"] = "Powiadomienia odnośnie gangu",
    ["gangNotificationHeader"] = "Jaki ma być nagłówek powiadomienia?",
    ["gangAdminNotification"] = "Powiadomienia admina",
    ["gangNotificationBody"] = "Jaka ma być treść powiadomienia?",
    ["gangAdminNotificationSent"] = "Wyślij powiadomienie admina gangu do %s!",
 
    ["gangVariables"] = "Zmienne gangu",
    ["gangUpgrades"] = "Ulepszenia gangu",
    ["gangAchievements"] = "Osiągnięcia gangu",
    ["gangTerritories"] = "Terytoria gangu",
    ["gangLeaderboards"] = "Wynik gangu",
 
    ["gangClaimedAchievement"] = "Pomyślnie odebrano nagrody za osiągnięcie!",
    ["gangAlreadyAssociation"] = "Twój gang ma już tego typu powiązania z innym gangiem!",
    ["gangAlreadySentAssociation"] = "Twój gang już im wysłał zaproszenie do sojuszu!",
    ["gangAssociationSent"] = "Oferta sojuszu wysłana!",
    ["gangAssociationAccepted"] = "Zaakceptowano oferte soujusz!",
    ["gangNoAssociation"] = "Twój gang nie ma żadnego powiązanai z tym gangiem!",
    ["gangAssociationDissolved"] = "Sojusz zerwano!",
 
    ["gangOwner"] = "Właściciel",
    ["gangOfficer"] = "Officer",
    ["gangMember"] = "Członek",
 
    ["gangCannotDeposit"] = "Nie możesz zdepozytować tej broni!",
    ["gangStorageFull"] = "Magazyn twojego gangu jest pełny!",
    ["gangDepositedItem"] = "You have deposited an item into your gang's storage!",
    ["gangDroppedItem"] = "Wyrzucono 1 przedmiot z magazynu gangu.",
    ["gangUsedItem"] = "Użyto 1 przedmiotu z magazynu gangu.",
    ["gangCantUse"] = "Nie możesz tego użyć!",
 
    ["gangKicked"] = "Zostałeś wykopany z gangu %s!",
    ["gangAlreadyIn"] = "Już jesteś w gangu!",
    ["gangNameLength"] = "Nazwagangu nie może być dłuższa niż %d liter!",
    ["gangIconLength"] = "Ikona gangu URL nie może być dłuższy %d liter!",
    ["gangCreatedFor"] = "Twój nowy gang został stworzony na %s!",
    ["gangCreated"] = "Twój nowy gang został stworzony!",
    ["gangCreationNoMoney"] = "Nie masz wystarczjąco pieniędzy, potrzebujesz %s!",
    ["gangWaitBeforeSaving"] = "Prosze poczekaj %d zanim zapiszesz swoje zmiany!",
    ["gangRolesUpdated"] = "	Role w gangu zuaktualizowane!",
    ["gangCannotTarget"] = "You cannot target this player!",
    ["gangRankNotExists"] = "Ta ranga nie istnieje!",
    ["gangCantPromote"] = "	Nie możesz awansować kogoś z wyższą rangą niż twoją!",
    ["gangRankSet"] = "Ranga ustawiona!",
    ["gangRankSetFail"] = "Niepowodzenie w ustawianiu rangi!",
    ["gangSettingsUpdated"] = "Ustawienia gangu zaktualizowane!",
    ["gangPlayerKicked"] = "Wyrzucono %s z twojego gangu!",
    ["gangPlayerKickError"] = "Bład przy wyrzucaniu członka gangu!",
    ["gangWaitBeforeInvite"] = "Prosze poczekaj 5 sekund zanim zaprosisz kolejną osobe!",
    ["gangPlayerOffline"] = "Ten gracz nie jest już online!",
    ["gangPlayerAlreadyInvited"] = "Ten gracz już został zaproszony!",
    ["gangPlayerInvited"] = "Zaprosiłeś %s do swojego gangu!",
    ["gangInviteReceived"] = "Zostałeś zaproszony do gangu %s! wpisz !gang aby zaakceptować.",
    ["gangLeaveCurrent"] = "Musisz pierw opuścić swój gang!",
    ["gangReachedMemberLimit"] = "Gang osiągnąl maksymalną liczbe członków!",
    ["gangJoined"] = "Pomyślnie dołączono %s!",
    ["gangNotEnoughMoney"] = "Nie masz wystarczająco pieniędzy!",
    ["gangDepositedMoney"] = "Pomyślnie wpłacomo %s do twojego gangu!",
    ["gangWithdrewMoney"] = "Pomyślnie wypłacono %s z twojego gangu!",
    ["gangDisbanded"] = "	Pomyśłnie rozwiązano %s!",
    ["gangOwnershipTransfered"] = "Zmieniono posiadacza gangu z %s na %s!",
    ["gangLeft"] = "Odeszłeś od %s!",
 
    ["gangTerritoryCaptured"] = "Twój gang zajął %s terytorium!",
    ["gangIncorrectLevel"] = "Twój gang nie jest na wystarczającym poziomie by kupić to ulepszenie!",
    ["gangIncorrectGroup"] = "Nie jesteś uprawnioną grupą by kupić to ulepszenie!",
    ["gangUpgradeBought"] = "Ulepszenie zakupione za %s!",
    ["gangNotEnoughFunds"] = "Twój gang nie ma wystarczająco pieniędzy by kupić to ulepzenie!",
 
    ["gangAddAchievement"] = "Dodaj osiągnięcie",
    ["gangNewAchievementType"] = "Jaki powinien być typ nowego osiągnięcia?",
    ["gangAddLeaderboard"] = "Dodaj ranking",
    ["gangNewLeaderboardType"] = "Jaki powinien być nowy typ tabeli wyników?",
    ["gangAddTerritory"] = "Dodaj terytorium",
    ["gangAddTier"] = "Dodaj poziom",
    ["gangTierX"] = "Poziom %d",
    ["gangNewUpgradeType"] = "Jaki powinien byc nowy typ ulepszenia?",
    ["gangNewUpgradeDesc"] = "Opis nowego ulepszenia.",
 
    ["gangDepositMenu"] = "Menu wpłat gangu",
    ["gangDepositInventoryQuery"] = "Czy chcesz zdepozytować %s z twojego ekwipunku?",
    ["gangDepositPlayerQuery"] = "Czy chcesz zdepozytować %s z wyposażenia?",
    ["gangNoDepositItems"] = "Nie masz żadnych itemów które możesz zdepozytować!",
 
    ["gangMenu"] = "Menu gangu",
    ["gangNone"] = "Brak gangu",
    ["gangID"] = "ID: %d",
    ["gangDashboard"] = "Dashboard",
    ["gangMembers"] = "Członkowie",
    ["gangStorage"] = "Magazyn",
    ["gangUpgrades"] = "Ulepszenia",
    ["gangBalance"] = "Środki",
    ["gangAchievements"] = "Osiągnięcia",
    ["gangAssociations"] = "Sojusze",
    ["gangLeaderboards"] = "Tablica wyników",
    ["gangTerritories"] = "Terytorium",
    ["gangRanks"] = "Rangi",
    ["gangCreate"] = "Stwóz gang",
    ["gangProgress"] = "Progres: %s",
 
    ["gangNoneFound"] = "Nie znaleziono gangów pasujących do Twojego wyszukiwania.",
    ["gangMemberCount"] = "%d/%d członków",
    ["gangFailedToLoad"] = "Niepowodzenie w wczytywaniu danych!",
    ["gangSetRank"] = "Ustaw range",
    ["gangDissolveAssociation"] = "Czy chciałbyś rozwiązać to stowarzyszenie?",
    ["gangAssociationStatus"] = "Status: %s",
    ["gangNeutral"] = "Neutral",
    ["gangCreateString"] = "Stwórz gang po %s",
    ["gangName"] = "Nazwa gangu:",
    ["gangIcon"] = "Icon URL:",
 
    ["gangInformation"] = "INFORMACJE GANGU",
    ["gangChat"] = "CHAT GANGU",
    ["gangMessage"] = "Wiadomości gangu",
    ["gangActions"] = "Akcje gangu",
    ["gangDepositMoney"] = "Wpłać pieniądze",
    ["gangDepositMoneyQuery"] = "Ile chciałbyś wpłacić?",
    ["gangDepositMoneyLess"] = "Nie możesz zdepozytować mniej niż %s!",
    ["gangDepositMoneyMuch"] = "Środki twojego gangu nie pokryją tego, musisz ulepszyć środki gangu!",
    ["gangWithdrawMoney"] = "Wypłać pieniądze",
    ["gangWithdrawMoneyQuery"] = "Ile chciałbyś wypłacić?",
    ["gangWithdrawMoneyLess"] = "Nie możesz wypłacić mniej niż %s!",
    ["gangWithdrawMoneyMuch"] = "Twój gang nie ma wystarczających funduszy!",
    ["gangInvitePlayer"] = "Zaproś gracza",
    ["gangInvitePlayerQuery"] = "Jakiego gracza chciałbyś zaprosić?",
    ["gangDisband"] = "Rozwiąż gang",
    ["gangDisbandQuery"] = "Usunięcie gangu jest pernamentne, wpisz %s aby go usunąć.",
    ["gangTransfer"] = "Zamień włąściciela",
    ["gangTransferQuery"] = "Komu chciałbyś przekazać opieke nad gangiem?",
    ["gangLeave"] = "Opuść gang",
    ["gangLeaveQuery"] = "Jetseś pewny ,że chcesz opuścić gang?",
    ["gangMemberUpper"] = "CZŁONKOWIE GANGU",
    ["gangHighestRank"] = "Najwyższa ranga",
    ["gangLowestRank"] = "Najniższa ranga",
 
    ["gangUnsavedChanges"] = "Uwaga! Masz niezapisane zmiany.",
    ["gangSaveChanges"] = "Zapisz zmiany",
    ["gangReset"] = "Reset",
    ["gangRanksUpper"] = "RANGI GANGU",
    ["gangNewRank"] = "Rangi gangu",
    ["gangRankName"] = "Nazwa rangi",
    ["gangRankColor"] = "Rank Color",
    ["gangClearPerms"] = "Wyczyść uprawnienia",
    ["gangDeleteRank"] = "Usuń range",
    ["gangDeleteRankQuery"] = "Jesteś pewien że chcesz usunąć tą range?",
 
    ["gangStorageUpper"] = "MAGAZYN GANGU",
    ["gangStorageProgress"] = "Miejsce %d/%d",
    ["gangClaimed"] = "odebrane",
    ["gangUnclaimed"] = "nieodebrane",
    ["gangClaimedAgo"] = "Odebrane %s temu",
    ["gangRewardsEvery"] = "Biorąc pod uwagę każdy %s",
    ["gangBuyUpgrade"] = "Czy chcesz kupić to ulepszenie za %s?",
    ["gangUpgradeTier"] = "Ulepsz poziom %d/%d",
    ["gangCurrent"] = "Obecne: %s",
    ["gangNext"] = "Następny poziom: %s",
 
    ["gangTerritoryUpper"] = "TERYTORIUM",
    ["gangCaptured"] = "ZAJĘTY",
    ["gangTerritoryAlready"] = "Twój gang już zajął te terytorium!",
    ["gangCaptureFail"] = "Odsunąłeś się za daleko lub zginąłeś, złajmowanie nie powiodło się!",
    ["gangTerritoryPlaced"] = "Terytorium zostało wyznaczone.",
    ["gangInvalidTerritory"] = "Niewłaściwy teren, wybierz właściwy teren na menu narzędzi.",
    ["gangTerritoryRemoved"] = "Terytorium usunięte.",
    ["gangTerritoryRemoveFail"] = "Możesz używać tego narzędzia by usuwać/tworzyć an terytoria.",
    ["gangTerritoryDesc"] = "Tworzy i usuwa terytoria na serwerach Bricks, LeftClick - ustaw, RightClick - usuń.",
    ["gangTerritory"] = "Terytoria",
    ["gangTerritoryPlacer"] = "Ustawiacz terytoriów",
    ["gangTerritoryDescSmall"] = "Umieszcza i usuwa terytoria z Brick's Server.",
    ["gangTerritoryInstructions"] = "LeftClick - umieść, RightClick - usuń.",
 
    ["gangSettings"] = "Ustawa",
    ["gangManagement"] = "Zarządzanie",
    ["gangChatLower"] = "Czat gangu",
    ["gangDepositItems"] = "Wpłać przedmioty",
    ["gangWithdrawItems"] = "wypłać przedmioty",
    ["gangViewStorage"] = "Zobacz magazyn",
    ["gangEditRoles"] = "Edytuj role",
    ["gangEditSettings"] = "Edytuj ustawienia",
    ["gangInvitePlayers"] = "Zaproś graczy",
    ["gangKickPlayers"] = "Wyrzuć graczy",
    ["gangChangeRank"] = "Zmień range graczy",
    ["gangPurchaseUpgrades"] = "Kup ulepszenie",
    ["gangAcceptDeclineInbox"] = "Akceptuj/odrzuć powiadomienia w skrzynce",
    ["gangAssociationSend"] = "Wyślij propozycje sojuszu",
    ["gangAssociationAccept"] = "Akceptuj ",
    ["gangSendChatMessages"] = "Wyślij wiadomość głosową",
    ["gangMaxMembers"] = "Max Members",
    ["gangMaxBalance"] = "Max Balance",
    ["gangStorageSlots"] = "Sloty w magazynie",
    ["gangXSlots"] = "%d Slotów",
    ["gangSlots"] = "Sloty",
    ["gangIncreasedHealth"] = "Zwiększone życie",
    ["gangExtraHealth"] = "Dodatkowe życie",
    ["gangXHP"] = "+%d HP",
    ["gangIncreasedArmor"] = "Zwiększony pancerz",
    ["gangXAP"] = "+%d AP",
    ["gangExtraArmor"] = "Dodatkowy pancerz",
    ["gangIncreasedSalary"] = "Increased Salary",
    ["gangExtraSalary"] = "Extra Salary",
    ["gangPermWeapon"] = "Pernamenta broń",
    ["gangWeapon"] = "Broń",
    ["gangBalanceFull"] = "Środki Gangu",
    ["gangMembersFull"] = "Członkowie Gangu",
    ["gangStorageFull"] = "Magazyn Gangu",
    ["gangItems"] = "Przedmioty",
    ["gangItem"] = "Przedmiot",
    ["gangLevel"] = "Poziom Gangu",
    ["gangInvite"] = "Zaproszenia gangu",
    ["gangInviteReceivedInbox"] = "Zostałeś zaproszony do gangu %s!",
    ["gangAssociationInvite"] = "Zaproszenie do sojuszu",
    ["gangAssociationInviteInbox"] = "Gang %s zaproponował sojusz '%s' z twoim gangiem!",
    ["gangAssociationCreated"] = "Sojusz stworzony",
    ["gangAssociationCreatedInbox"] = "Twój gang ma teraz sojusz '%s' z gangiem %s!",
    ["gangAssociationDissolved"] = "sojusz rozwiązany",
    ["gangAssociationDissolvedInbox"] = "Twój sojusz z gangiem %s został rozwiązany!",
    ["gangInboxAchievement"] = "Gang Achievement",
    ["gangInboxAchievementCompleted"] = "Twój gang zdobył '%s' osiągnięcie!",
    ["gangInboxAchievementCompletedReward"] = "Twój gang zdobył '%s' osiągnięcie, nagrody: %s!",
    ["gangExperienceFull"] = "Doświadczenie gangu",
    ["gangJobWhitelist"] = "Lista prac",
    ["gangJobs"] = "Prace",
    ["gangJobsSelect"] = "Wybierz drużyny, na których znajdują się gracze na białej liście.",
    ["gangStorageItems"] = "Przedmioty w magazynie",
    ["gangAllyRequest"] = "Czy na pewno chcesz poprosić o sojusz z tym gangiem?",
    ["gangWarRequest"] = "Czy napewno chcesz zacząć wojne z tym gangiem?",
    ["gangSetLevel"] = "Ustaw poziom",
    ["gangSetLevelQuery"] = "Jaki powinien być nowy poziom gangu?",
    ["gangSetLevelMsg"] = "Ustawiono poziom gangu z %s to %d!",
    ["gangAddExperience"] = "Dodaj XP",
    ["gangAddExperienceQuery"] = "How much experience would you like to add to the gang?",
    ["gangAddExperienceMsg"] = "Pomyśłnie dodano %s punktó XP do gangu %s!",
    ["gangSetBalance"] = "Ustaw środki",
    ["gangSetBalanceQuery"] = "Jakie powiiny być środki gangu?",
    ["gangSetBalanceMsg"] = "Zmieniono środki gangu z %s na %s!",
    ["gangAddBalance"] = "Dodaj środki",
    ["gangAddBalanceQuery"] = "Ile pieniędzy chciałeś dodać gangowi?",
    ["gangAddBalanceMsg"] = "Dodano %s pieniędzy do środków gangu %s!",
    ["gangViewMembers"] = "Zobacz członków",
    ["gangCantKickOwner"] = "Nie możesz wyrzucić właściciela gangu!",
    ["gangKickSuccessAdmin"] = "Pomyślnie wykopano członka gangu!",
    ["gangKickFailAdmin"] = "Niepowodzenie wyrzucania członka z gangu!",
    ["gangSetRankSuccessAdmin"] = "Ustawiono range członkowi gangu!",
    ["gangSetRankFailAdmin"] = "Nieudało się ustawić rangi członkowi gangu!",
    ["gangMemberAlreadyOwner"] = "Ten członek jest już włąścicielem gangu!",
    ["gangNotMember"] = "Ten gracz nie jest członkiem tego gangu!",
    ["gangOwnershipTransferedAdmin"] = "Pomyśłnie zmieniono właściciela gangu!",
    ["gangDeleteAdminQuery"] = "Usunięcia gangu nie można cofnąć, wpisz %s aby go usunąć.",
    ["gangDeleteSuccessAdmin"] = "Pomyślnie usunięto gang %s!",
    ["gangMenuBind"] = "Gang Menu Bind",
} )
