-- oink.industries
-- lua source: addons/gms_famille_bricks-gangs/lua/bricks_server/languages/bricks_gangs/french.lua
BRICKS_SERVER.Func.AddLanguageStrings( "french", {
    ["gang"] = "Famille",
    ["gangNew"] = "Nouveau Famille",
    ["gangRequestCooldown"] = "Veuillez patienter avant de refaire une demande!",
    ["gangRequestDataCooldown"] = "Veuillez patienter avant de refaire une demande!",
    ["gangNewUpgrade"] = "Nouvelle Amélioration",
    ["gangUpgradeTierEdit"] = "%s - Tier %d",
    ["gangNewAchievement"] = "Nouveau Succès",
    ["gangNewTerritory"] = "Nouveau Territoire",
    ["gangRewardTime"] = "Cooldown des récompenses",
    ["gangRewardTimeQuery"] = "À quelle fréquence la famille occupant doit-il recevoir des récompenses ?",
    ["gangRewards"] = "Récompenses",
    ["gangNewLeaderboard"] = "Nouveau Classement",
    ["gangRankQuery"] = "Quel rang souhaitez-vous lui attribuer ?",
    ["gangPlayerAlreadyRank"] = "Le joueur est déjà de ce rang !",
    ["gangInvalidRank"] = "Rang invalide.",
    ["gangKick"] = "Kick",
    ["gangKickConfirm"] = "Êtes-vous sûr de vouloir virer ce membre ?",
    ["gangSetOwner"] = "Mettre chef",

    ["gangInbox"] = "Boite de réception de la famille",
    ["gangNoNotifications"] = "Vous n'avez pas de notification",
    ["gangTimeAgo"] = "il y a %s secondes",
    ["gangNotification"] = "Notification de la famille",
    ["gangNotificationHeader"] = "Que voudriez-vous que l'en-tête de la notification soit?",
    ["gangAdminNotification"] = "Admin Notification",
    ["gangNotificationBody"] = "Que souhaitez-vous que le contenu principal de la notification soit?",
    ["gangAdminNotificationSent"] = "Vous avez envoyer une notification à %s!",

    ["gangVariables"] = "Variable de la famille",
    ["gangUpgrades"] = "Amélioration de la famille",
    ["gangAchievements"] = "Succès de la famille",
    ["gangTerritories"] = "Territoires de la famille",
    ["gangLeaderboards"] = "Classement des familles",

    ["gangClaimedAchievement"] = "Vous avez réclamer les récompenses avec succès!",
    ["gangAlreadyAssociation"] = "Votre famille est déjà en guerre avec cette famille!",
    ["gangAlreadySentAssociation"] = "Votre famille a déjà envoyé une déclaration de guerre!",
    ["gangAssociationSent"] = "Déclaration de guerre envoyée!",
    ["gangAssociationAccepted"] = "Guerre acceptée!",
    ["gangNoAssociation"] = "Votre famille n'est pas en guerre avec cette famille!",
    ["gangAssociationDissolved"] = "Guerre terminée!",

    ["gangOwner"] = "Chef",
    ["gangOfficer"] = "Officier",
    ["gangMember"] = "Membre",

    ["gangCannotDeposit"] = "Vous ne pouvez pas déposer cette arme!",
    ["gangStorageFullError"] = "L'entrepôt de votre famille est plein!",
    ["gangDepositedItem"] = "Vous avez déposez un item dans l'entrepôt de la famille!",
    ["gangDroppedItem"] = "Vous avez sortit un objet de l'entrepôt de la famille.",
    ["gangUsedItem"] = "Vous avez utiliez un objet depuis l'entrepôt de la famille.",
    ["gangCantUse"] = "Vous ne pouvez pas l'utilisez!",

    ["gangKicked"] = "Vous avez été viré de la famille %s!",
    ["gangAlreadyIn"] = "Vous êtes déjà dans une famille!",
    ["gangNameLength"] = "Le nom de la famille ne peut être plus long que %d caractères!",
    ["gangIconLength"] = "L'URL de l'icône de la famille ne peut pas être plus longue que %d caractères!",
    ["gangCreatedFor"] = "Votre nouveau famille a été créé pour %s!",
    ["gangCreated"] = "Votre nouveau famille a été créé!",
    ["gangCreationNoMoney"] = "Vous n'avez pas assez d'argent, vous avez besoin de %s!",
    ["gangCreationNoSunCoins"] = "Vous n'avez pas assez de Suncoins, il vous en faut %s!",
    ["gangCreatedSunCoins"] = "Votre nouvelle famille a été créée pour %s Suncoins!",
    ["gangMemberSlotBought"] = "Vous avez acheté une place de membre pour %s Suncoins!",
    ["gangMemberSlotNoSunCoins"] = "Vous n'avez pas assez de Suncoins, il vous en faut %s!",
    ["gangMemberSlotMax"] = "Votre famille a déjà atteint le maximum de %s membres!",
    ["gangRankLimitLocked"] = "Votre famille n'a pas débloqué assez de rangs ! Achetez-en dans l'onglet Améliorations.",
    ["gangShopUpgradeMax"] = "Cette amélioration est déjà au maximum!",
    ["gangCraftNoBank"] = "La banque de votre famille n'a pas assez de fonds pour fabriquer cette arme!",
    ["gangCraftInvalid"] = "Cette arme n'est pas disponible.",
    ["gangCraftDone"] = "Vous avez fabriqué : %s pour %s (banque de la famille)!",
    ["gangCraftLocked"] = "Cette arme doit d'abord être débloquée par votre famille!",
    ["gangCraftAlreadyUnlocked"] = "Cette arme est déjà débloquée pour votre famille.",
    ["gangCraftUnlockNoSunCoins"] = "Il vous faut %s Suncoins pour débloquer cette arme!",
    ["gangCraftUnlocked"] = "Arme débloquée pour la famille : %s (%s Suncoins)!",
    ["gangCarLocked"] = "Cette voiture doit d'abord être débloquée par votre famille!",
    ["gangCarAlreadyUnlocked"] = "Cette voiture est déjà débloquée pour votre famille.",
    ["gangCarUnlockNoSunCoins"] = "Il vous faut %s Suncoins pour débloquer cette voiture!",
    ["gangCarUnlocked"] = "Voiture débloquée pour la famille : %s (%s Suncoins)!",
    ["gangCarNoBank"] = "La banque de votre famille n'a pas assez de fonds pour faire apparaître cette voiture!",
    ["gangCarInvalid"] = "Cette voiture n'est pas disponible sur le serveur.",
    ["gangCarNoNPC"] = "Approchez-vous du PNJ Garage pour faire apparaître une voiture.",
    ["gangCarBlocked"] = "L'emplacement devant le garage est obstrué, dégagez la zone!",
    ["gangCarSpawned"] = "Voiture sortie du garage : %s (%s depuis la banque de la famille)!",
    ["gangCarAlreadyOne"] = "Tu as déjà une voiture sortie du garage. Supprime-la d'abord (au PNJ Garage)!",
    ["gangCarRemovedMine"] = "Ta voiture a été supprimée. Tu peux en faire sortir une autre.",
    ["gangAnnounceCooldown"] = "Patientez avant de refaire une annonce!",
    ["gangBoostNoSunCoins"] = "Il vous faut %s Suncoins pour activer le boost de famille!",
    ["gangBoostActivated"] = "Boost de famille activé : x2 XP et x2 récompenses de territoire!",
    ["gangBoostMemberNotify"] = "%s a activé un boost de famille : x2 XP et x2 récompenses de territoire!",
    ["gangNotInGang"] = "Vous n'êtes membre d'aucune famille!",
    ["gangNoPermission"] = "Vous n'avez pas la permission nécessaire!",
    ["gangZoneCorner1"] = "Premier coin de la zone placé. Clique le coin opposé pour créer la zone.",
    ["gangZoneSaved"] = "Zone créée : %s!",
    ["gangZoneCleared"] = "Zone supprimée : %s.",
    ["gangZoneNoTerritory"] = "Sélectionne d'abord un territoire dans les options de l'outil.",
    ["gangZoneNoneHere"] = "Aucune zone ici. Vise à l'intérieur d'une zone pour la supprimer.",
    ["gangZoneToolName"] = "Nom de la zone",
    ["gangZoneNamePlaceholder"] = "Nom du territoire à créer...",
    ["gangZoneToolInstructions"] = "Tape un nom, puis clique 2 coins pour créer la zone. Clic droit dans une zone pour la supprimer.",
    ["gangGaragePlaced"] = "PNJ Garage n°%s placé. Clic droit pour définir le point d'apparition.",
    ["gangGarageSpawnSet"] = "Point d'apparition défini pour le garage n°%s.",
    ["gangGarageRemoved"] = "Garage n°%s supprimé.",
    ["gangGarageNone"] = "Aucun garage à proximité. Place-en un d'abord (clic gauche).",
    ["gangGarageNoneClose"] = "Aucun garage proche à supprimer.",
    ["gangFlagsCleared"] = "%d ancien(s) drapeau(x) de territoire supprimé(s).",
    ["gangZoneOwnerNone"] = "Zone libre",
    ["gangZoneCapturing"] = "Capture en cours",
    ["gangShopUpgradeNoSunCoins"] = "Vous n'avez pas assez de Suncoins, il vous en faut %s!",
    ["gangShopUpgradeBought"] = "Amélioration '%s' achetée avec succès!",
    ["gangWaitBeforeSaving"] = "Veuillez patienter %d quelques secondes avant de sauvegarder à nouveau vos modifications !",
    ["gangRolesUpdated"] = "Rôles de la famille mis à jour!",
    ["gangCannotTarget"] = "Vous ne pouvez pas cibler ce joueur!",
    ["gangRankNotExists"] = "Ce rang n'existe pas !",
    ["gangCantPromote"] = "Vous ne pouvez pas promouvoir quelqu'un à un rang supérieur ou égal au vôtre !",
    ["gangRankSet"] = "Rang attribué avec succès !",
    ["gangRankSetFail"] = "Impossible de fixer le rang !",
    ["gangSettingsUpdated"] = "Paramètres de la familles mis à jour !",
    ["gangPlayerKicked"] = "Vous avez viré avec succès  %s de votre famille !",
    ["gangPlayerKickError"] = "Erreur lors du renvoi du membre de la famille!",
    ["gangWaitBeforeInvite"] = "Veuillez attendre 5 secondes avant d'inviter un autre joueur !",
    ["gangPlayerOffline"] = "Ce joueur n'est plus en ligne !",
    ["gangPlayerAlreadyInvited"] = "Ce joueur a déjà été invité !",
    ["gangPlayerInvited"] = "Vous avez invité  %s dans votre famille !",
    ["gangInviteReceived"] = "Vous avez été invité à rejoindre la famille %s ! Tapez !famille pour accepter.",
    ["gangLeaveCurrent"] = "Vous devez d'abord quitter votre famille actuel !",
    ["gangReachedMemberLimit"] = "La famille a atteint sa limite de membres !",
    ["gangJoined"] = "Vous avez rejoint avec succèsle famille %s!",
    ["gangNotEnoughMoney"] = "Vous n'avez pas assez d'argent !",
    ["gangDepositedMoney"] = "Vous avez réussi à déposer %s dans votre famille !",
    ["gangWithdrewMoney"] = "Vous avez réussi à retirer  %s de votre famille !",
    ["gangDisbanded"] = "Vous avez dissous : %s!",
    ["gangOwnershipTransfered"] = "Transfert de la propriété de %s à %s réussi !",
    ["gangLeft"] = "Vous avez quitté le famille : %s!",

    ["gangTerritoryCaptured"] = "Votre famille a conquis le territoire suivant : %s!",
    ["gangTerritoryAbandoned"] = "Territoire perdu (abandonné, plus aucun membre sur place) : %s.",
    ["gangIncorrectLevel"] = "Votre famille n'est pas le bon niveau pour acheter cette amélioration !",
    ["gangIncorrectGroup"] = "Vous n'êtes pas dans le bon groupe pour acheter cette amélioration !",
    ["gangUpgradeBought"] = "Amélioration achetée pour %s!",
    ["gangNotEnoughFunds"] = "Votre famille n'a pas assez de fonds pour acheter cette amélioration !",

    ["gangAddAchievement"] = "Ajouter un succès",
    ["gangNewAchievementType"] = "Quel doit être le type de ce nouveau succès ?",
    ["gangAddLeaderboard"] = "Ajouter un classement",
    ["gangNewLeaderboardType"] = "Quel devrait être le type du nouveau classement ?",
    ["gangAddTerritory"] = "Ajouter un Territoire",
    ["gangAddTier"] = "Ajouter un Tier",
    ["gangTierX"] = "Tier %d",
    ["gangNewUpgradeType"] = "Quel devrait être le type de l'amélioration?",
    ["gangNewUpgradeDesc"] = "Description de la nouvelle amélioration.",

    ["gangDepositMenu"] = "Famille - Menu de dépôt",
    ["gangDepositInventoryQuery"] = "Souhaitez-vous déposer %s de votre inventaire?",
    ["gangDepositPlayerQuery"] = "Vous voulez déposer %s depuis votre équipement?",
    ["gangNoDepositItems"] = "Vous n'avez aucun objet pouvant être déposé !",

    ["gangMenu"] = "Menu de famille",
    ["gangNone"] = "Aucune famille",
    ["gangID"] = "ID: %d",
    ["gangDashboard"] = "Accueil",
    ["gangMembers"] = "Membres",
    ["gangStorage"] = "Stockage",
    ["gangUpgrades"] = "AmÉliorations",
    ["gangBalance"] = "Banque",
    ["gangAchievements"] = "SuccÈs",
    ["gangAssociations"] = "Guerres",
    ["gangLeaderboards"] = "Classements",
    ["gangTerritories"] = "Territoires",
    ["gangRanks"] = "Rangs",
    ["gangCreate"] = "Créer",
    ["gangProgress"] = "Progression: %s",

    ["gangNoneFound"] = "Aucune famille n'a été trouvé correspondant à votre recherche.",
    ["gangMemberCount"] = "%d/%d Membres",
    ["gangFailedToLoad"] = "Échec du chargement des données sur la famille!",
    ["gangSetRank"] = "Modifier le rang",
    ["gangDissolveAssociation"] = "Souhaitez-vous cesser cette guerre?",
    ["gangAssociationStatus"] = "Status: %s",
    ["gangNeutral"] = "Neutre",
    ["gangCreateString"] = "Créer une famille pour %s",
    ["gangName"] = "Nom du Famille:",
    ["gangIcon"] = "Icon URL:",
    
    ["gangInformation"] = "INFORMATIONS DE LA FAMILLE",
    ["gangChat"] = "CHAT",
    ["gangMessage"] = "Message de la famille",
    ["gangActions"] = "ACTIONS",
    ["gangDepositMoney"] = "DÉposer de l'argent",
    ["gangDepositMoneyQuery"] = "Quel montant souhaitez-vous déposer ?",
    ["gangDepositMoneyLess"] = "Vous ne pouvez pas déposer moins de %s!",
    ["gangDepositMoneyMuch"] = "Votre compte de la famille ne peut pas contenir autant, vous devez améliorer votre stockage d'argent !",
    ["gangWithdrawMoney"] = "Retirer de l'argent",
    ["gangWithdrawMoneyQuery"] = "Quel montant souhaitez-vous retirer ?",
    ["gangWithdrawMoneyLess"] = "Vous ne pouvez pas retirer moins de %s!",
    ["gangWithdrawMoneyMuch"] = "Votre famille n'a pas assez de fonds!",
    ["gangInvitePlayer"] = "Inviter un joueur",
    ["gangInvitePlayerQuery"] = "Quel joueur souhaitez-vous inviter ?",
    ["gangDisband"] = "Dissoudre la famille",
    ["gangDisbandQuery"] = "La suppression de votre famille ne peut pas être annulée, tapez %s pour la supprimer.",
    ["gangTransfer"] = "Transfert de propriÉtÉ",
    ["gangTransferQuery"] = "À qui souhaitez-vous transférer la propriété de la famille?",
    ["gangLeave"] = "Quitter la famille",
    ["gangLeaveQuery"] = "Êtes-vous sûr de vouloir quitter cette famille ?",
    ["gangMemberUpper"] = "MEMBRES DE LA FAMILLE",
    ["gangHighestRank"] = "Rang le plus élevé",
    ["gangLowestRank"] = "Rang le plus bas",

    ["gangUnsavedChanges"] = "Attention ! Vous avez des modifications non sauvegardées.",
    ["gangSaveChanges"] = "Enregistrer les modifications",
    ["gangReset"] = "Reset",
    ["gangRanksUpper"] = "RANGS",
    ["gangNewRank"] = "Nouveau rang",
    ["gangRankName"] = "Nom du Rang",
    ["gangRankColor"] = "Couleur",
    ["gangClearPerms"] = "Nettoyer les permissions",
    ["gangDeleteRank"] = "Supprimer le rang",
    ["gangDeleteRankQuery"] = "Êtes-vous sûr de vouloir supprimer ce rang ?",

    ["gangStorageUpper"] = "STOCKAGE",
    ["gangStorageProgress"] = "Stockage %d/%d",
    ["gangClaimed"] = "Déjà Réclamé",
    ["gangUnclaimed"] = "Disponible",
    ["gangClaimedAgo"] = "Réclamé il y a %s secondes",
    ["gangRewardsEvery"] = "Donner toutes les %s secondes",
    ["gangBuyUpgrade"] = "Voulez-vous acheter cette amélioration pour %s?",
    ["gangUpgradeTier"] = "Tier d'amélioration %d/%d",
    ["gangCurrent"] = "Tier actuel: %s",
    ["gangNext"] = "Prochain tier: %s",

    ["gangTerritoryUpper"] = "TERRITOIRE",
    ["gangCaptured"] = "CAPTURÉ",
    ["gangTerritoryAlready"] = "Votre famille a déjà conquis ce territoire !",
    ["gangCaptureFail"] = "Vous vous êtes trop éloigné ou vous êtes mort, la capture a échoué !",
    ["gangTerritoryPlaced"] = "Territoire placé avec succès.",
    ["gangInvalidTerritory"] = "Territoire non valide, choisissez un territoire valide dans le menu outil.",
    ["gangTerritoryRemoved"] = "Territoire retiré avec succès.",
    ["gangTerritoryRemoveFail"] = "Vous ne pouvez utiliser cet outil que pour supprimer/créer un territoire.",
    ["gangTerritoryDesc"] = "Placer et retirer des territoires du serveur, Clic gauche - placer, Clic droit - retirer.",
    ["gangTerritory"] = "Territoire",
    ["gangTerritoryPlacer"] = "Outil de territoire",
    ["gangTerritoryDescSmall"] = "Placer et supprimer des territoires",
    ["gangTerritoryInstructions"] = "Clic gauche - placer, Clic droit - supprimer.",

    ["gangSettings"] = "ParamÈtres",
    ["gangManagement"] = "Gestion",
    ["gangChatLower"] = "Chat de la famille",
    ["gangDepositItems"] = "Déposer des objets",
    ["gangWithdrawItems"] = "Retirer des objets",
    ["gangViewStorage"] = "Voir le stockage",
    ["gangEditRoles"] = "Modifier les rôles",
    ["gangEditSettings"] = "Modifier les paramètres",
    ["gangInvitePlayers"] = "Inviter des joueurs",
    ["gangKickPlayers"] = "Exclure des joueurs",
    ["gangChangeRank"] = "Changer le rang des joueurs",
    ["gangPurchaseUpgrades"] = "Acheter des améliorations",
    ["gangAcceptDeclineInbox"] = "Accepter/décliner les notifications",
    ["gangAssociationSend"] = "Déclarer / cesser une guerre",
    ["gangAssociationAccept"] = "Accepter une guerre",
    ["gangSendChatMessages"] = "Envoyer un message dans le chat",
    ["gangMaxMembers"] = "Nombre de membres maximum",
    ["gangMaxBalance"] = "Argent maximum dans la banque",
    ["gangStorageSlots"] = "Slots de stockages",
    ["gangXSlots"] = "%d Slots",
    ["gangSlots"] = "Slots",
    ["gangIncreasedHealth"] = "Une santé accrue",
    ["gangExtraHealth"] = "Santé supplémentaire",
    ["gangXHP"] = "+%d HP",
    ["gangIncreasedArmor"] = "Un blindage renforcé",
    ["gangXAP"] = "+%d AP",
    ["gangExtraArmor"] = "Armure supplémentaire",
    ["gangIncreasedSalary"] = "Augmentation du salaire",
    ["gangExtraSalary"] = "Salaire supplémentaire",
    ["gangPermWeapon"] = "Arme permanente",
    ["gangWeapon"] = "Arme",
    ["gangBalanceFull"] = "Banque de la famille",
    ["gangMembersFull"] = "Membres de la famille",
    ["gangStorageFull"] = "Stockage de la famille",
    ["gangItems"] = "Items",
    ["gangItem"] = "Item",
    ["gangLevel"] = "Niveau de la famille",
    ["gangInvite"] = "Invitations",
    ["gangInviteReceivedInbox"] = "Vous avez été invité à rejoindre la famille %s !",
    ["gangAssociationInvite"] = "Déclarations de guerre",
    ["gangAssociationInviteInbox"] = "La famille %s vous a déclaré la guerre!",
    ["gangAssociationCreated"] = "Guerre déclarée",
    ["gangAssociationCreatedInbox"] = "Votre famille est maintenant en guerre avec la famille %s !",
    ["gangAssociationDissolved"] = "Guerre terminée",
    ["gangAssociationDissolvedInbox"] = "La guerre avec la famille %s est terminée!",
    ["gangInboxAchievement"] = "SuccÈs",
    ["gangInboxAchievementCompleted"] = " Votre famille a accomplis le succès '%s!",
    ["gangInboxAchievementCompletedReward"] = "Votre famille a accomplis le succès '%s', récompenses : %s!",
    ["gangExperienceFull"] = "Expérience de la Famille",
    ["gangJobWhitelist"] = "Job Whitelist",
    ["gangJobs"] = "Jobs",
    ["gangJobsSelect"] = "Sélectionnez les métiers dont les joueurs sont inscrits sur la whitelist.",
    ["gangStorageItems"] = "Objets de stockage",
    ["gangAllyRequest"] = "Êtes-vous sûr de vouloir demander à vous allier à cette famille?",
    ["gangWarRequest"] = "Êtes-vous sûr de vouloir demander une guerre avec cette famille?",
    ["gangSetLevel"] = "Set Level",
    ["gangSetLevelQuery"] = "Quel devrait être le nouveau niveau de la famille ?",
    ["gangSetLevelMsg"] = "Vous avez réussi à fixer le niveau de la famille %s à %d!",
    ["gangAddExperience"] = "Ajouter de l'expérience",
    ["gangAddExperienceQuery"] = "Combien d'expérience souhaitez-vous ajouter au famille?",
    ["gangAddExperienceMsg"] = "Vous avez ajouter %s  d'expérience au famille %s!",
    ["gangSetBalance"] = "Changer le solde ",
    ["gangSetBalanceQuery"] = "Quel devrait être le nouveau solde de la banque de la famille ??",
    ["gangSetBalanceMsg"] = "Vous avez réussi à mettre à jour le solde de %s de la famille %s!",
    ["gangAddBalance"] = "Ajouter de l'argent",
    ["gangAddBalanceQuery"] = "Combien d'argent souhaitez-vous ajouter au solde de la famille?",
    ["gangAddBalanceMsg"] = "Vous avez ajouté %s au solde de la famille %s!",
    ["gangViewMembers"] = "Voir les membres",
    ["gangCantKickOwner"] = "Vous ne pouvez pas donner exclure le propriétaire de la famille!",
    ["gangKickSuccessAdmin"] = "Vous avez exclus le membre de la famille!",
    ["gangKickFailAdmin"] = "Impossible d'exclure le membre de la famille!",
    ["gangSetRankSuccessAdmin"] = "Vous avez mis à jour le rang de ce membre!",
    ["gangSetRankFailAdmin"] = "Impossible de changer le rang de ce membre!",
    ["gangMemberAlreadyOwner"] = "Ce membre est déjà le propriétaire de cette famille!",
    ["gangNotMember"] = "Ce joueur n'est pas membre du famille!",
    ["gangOwnershipTransferedAdmin"] = "Vous avez transférer le rôle de chef de la famille!",
    ["gangDeleteAdminQuery"] = "La suppression d'une famille ne peut pas être annulée, tapez %s pour le supprimer.",
    ["gangDeleteSuccessAdmin"] = "Vous avez supprimer la famille %s!",
    ["gangMenuBind"] = "Touche pour le menu des familles",

    ["gangPurchasePrinters"] = "Acheter des printers",
    ["gangUpgradePrinters"] = "Améliorer des printers",
    ["gangPlacePrinters"] = "Placer des printers",

} )
