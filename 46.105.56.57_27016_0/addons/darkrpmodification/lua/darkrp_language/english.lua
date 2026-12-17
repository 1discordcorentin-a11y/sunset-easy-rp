-- oink.industries
-- lua source: addons/darkrpmodification/lua/darkrp_language/english.lua
--[[-----------------------------------------------------------------------
Fichier de langue de DarkRP (traduit en français)
---------------------------------------------------------------------------

Ce fichier contient tous les messages de DarkRP. À gauche du signe égal se trouve le nom
de la phrase : il ne faut JAMAIS le modifier. Seul le texte entre guillemets se traduit.

Les phrases sont enregistrées sous le code "en" (tout en bas du fichier) : c'est la langue
de secours de DarkRP. Tous les joueurs voient donc ces textes en français, quelle que soit
la langue de leur jeu (gmod_language).

= Règles à respecter =
- Garder les %s, %d et %% : ils sont remplacés par des noms, des montants ou des durées,
  et doivent rester dans le MÊME ORDRE qu'à l'origine.
- Garder les \n : ce sont des retours à la ligne.

= Attention =
Quand DarkRP est mis à jour, de nouvelles phrases peuvent apparaître : elles s'affichent
alors en anglais. Pour les lister, rejoignez le serveur, ouvrez la console et tapez :
    darkrp_getphrases "en"
puis copiez les phrases manquantes dans ce fichier et traduisez-les.
---------------------------------------------------------------------------]]

local my_language = {
    -- Administration
    need_admin = "Vous devez être administrateur pour pouvoir : %s",
    need_sadmin = "Vous devez être super-administrateur pour pouvoir : %s",
    no_privilege = "Vous n'avez pas les droits nécessaires pour faire cette action.",
    no_jail_pos = "Aucune position de prison.",
    invalid_x = "%s invalides ! %s",

    -- Menu F1
    f1ChatCommandTitle = "Commandes du chat",
    f1Search = "Rechercher...",

    -- Argent
    price = "Prix : %s%d",
    priceTag = "Prix : %s",
    reset_money = "%s a remis à zéro l'argent de tous les joueurs !",
    has_given = "%s vous a donné %s",
    you_gave = "Vous avez donné à %s : %s",
    npc_killpay = "%s pour avoir tué un PNJ !",
    profit = "bénéfice",
    loss = "perte",
    Donate = "Donner",
    you_donated = "Vous avez donné %s à %s !",
    has_donated = "%s a fait un don de %s !",

    -- Compatibilité avec les anciennes versions
    deducted_x = "Débité : %s%d",
    need_x = "Il vous manque %s%d",

    deducted_money = "Débité : %s",
    need_money = "Il vous manque %s",

    payday_message = "Jour de paie ! Vous avez reçu %s !",
    payday_unemployed = "Vous n'avez reçu aucun salaire car vous êtes sans emploi !",
    payday_missed = "Paie manquée ! (Vous êtes en prison)",

    property_tax = "Taxe foncière ! %s",
    property_tax_cant_afford = "Vous n'avez pas pu payer vos impôts ! Vos propriétés vous ont été retirées !",
    taxday = "Jour des impôts ! %s%% de vos revenus ont été prélevés !",

    found_cheque = "Vous avez trouvé un chèque de %s%s à votre nom, signé par %s.",
    cheque_details = "Ce chèque est au nom de %s.",
    cheque_torn = "Vous avez déchiré le chèque.",
    cheque_pay = "Payer : %s",
    signed = "Signé : %s",

    found_cash = "Vous avez ramassé %s%d !", -- compatibilité avec les anciennes versions
    found_money = "Vous avez ramassé %s !",

    owner_poor = "Le propriétaire (%s) est trop pauvre pour financer cette vente !",

    -- Police
    Wanted_text = "Recherché !",
    wanted = "Recherché par la police !\nRaison : %s",
    youre_arrested = "Vous avez été arrêté. Temps restant : %d secondes !",
    youre_arrested_by = "Vous avez été arrêté par %s.",
    youre_unarrested_by = "Vous avez été libéré par %s.",
    hes_arrested = "%s a été arrêté pour %d secondes !",
    hes_unarrested = "%s est sorti de prison !",
    warrant_ordered = "%s a demandé un mandat de perquisition contre %s. Raison : %s",
    warrant_request = "%s demande un mandat de perquisition contre %s\nRaison : %s",
    warrant_request2 = "Demande de mandat de perquisition envoyée au maire %s !",
    warrant_approved = "Mandat de perquisition accordé contre %s !\nRaison : %s\nDemandé par : %s",
    warrant_approved2 = "Vous pouvez maintenant perquisitionner son domicile.",
    warrant_denied = "Le maire %s a refusé votre demande de mandat de perquisition.",
    warrant_expired = "Le mandat de perquisition contre %s a expiré !",
    warrant_required = "Il vous faut un mandat pour pouvoir ouvrir cette porte.",
    warrant_required_unfreeze = "Il vous faut un mandat pour pouvoir dégeler ce prop.",
    warrant_required_unweld = "Il vous faut un mandat pour pouvoir dessouder ce prop.",
    wanted_by_police = "%s est recherché par la police !\nRaison : %s\nDemandé par : %s",
    wanted_by_police_print = "%s a lancé un avis de recherche contre %s, raison : %s",
    wanted_expired = "%s n'est plus recherché par la police.",
    wanted_revoked = "%s n'est plus recherché par la police.\nAnnulé par : %s",
    cant_arrest_other_cp = "Vous ne pouvez pas arrêter un autre membre des forces de l'ordre !",
    must_be_wanted_for_arrest = "Le joueur doit être recherché pour pouvoir être arrêté.",
    cant_arrest_fadmin_jailed = "Vous ne pouvez pas arrêter un joueur emprisonné par un administrateur.",
    cant_arrest_no_jail_pos = "Impossible d'arrêter qui que ce soit : aucune position de prison n'est définie !",
    cant_arrest_spawning_players = "Vous ne pouvez pas arrêter un joueur qui vient d'apparaître.",

    suspect_doesnt_exist = "Le suspect n'existe pas.",
    actor_doesnt_exist = "L'auteur de l'action n'existe pas.",
    get_a_warrant = "obtenir un mandat",
    remove_a_warrant = "annuler un mandat",
    make_someone_wanted = "lancer un avis de recherche",
    remove_wanted_status = "annuler un avis de recherche",
    already_a_warrant = "Il y a déjà un mandat de perquisition contre ce suspect.",
    not_warranted = "Il n'y a aucun mandat de perquisition contre cette personne.",
    already_wanted = "Le suspect est déjà recherché.",
    not_wanted = "Le suspect n'est pas recherché.",
    need_to_be_cp = "Vous devez faire partie des forces de l'ordre.",
    suspect_must_be_alive_to_do_x = "Le suspect doit être en vie pour pouvoir : %s.",
    suspect_already_arrested = "Le suspect est déjà en prison.",

    -- Joueurs
    health = "Vie : %s",
    job = "Métier : %s",
    salary = "Salaire : %s%s",
    wallet = "Portefeuille : %s%s",
    weapon = "Arme : %s",
    kills = "Meurtres : %s",
    deaths = "Morts : %s",
    rpname_changed = "%s a changé son nom RP en : %s",
    disconnected_player = "Joueur déconnecté",
    player = "joueur",

    -- Métiers
    need_to_be_before = "Vous devez d'abord être %s pour pouvoir devenir %s",
    need_to_make_vote = "Vous devez lancer un vote pour devenir %s !",
    team_limit_reached = "Impossible de devenir %s : la limite est atteinte.",
    wants_to_be = "%s\nveut devenir\n%s",
    has_not_been_made_team = "%s n'est pas devenu %s !",
    job_has_become = "%s est devenu %s !",

    -- Catastrophes
    meteor_approaching = "ATTENTION : une pluie de météores approche !",
    meteor_passing = "La pluie de météores s'éloigne.",
    meteor_enabled = "Les pluies de météores sont maintenant activées.",
    meteor_disabled = "Les pluies de météores sont maintenant désactivées.",
    earthquake_report = "Tremblement de terre de magnitude %s Mw signalé",
    earthtremor_report = "Secousse sismique de magnitude %s Mw signalée",

    -- Clés, véhicules et portes
    keys_allowed_to_coown = "Vous pouvez devenir copropriétaire\n(Rechargez avec les clés ou appuyez sur F2 pour devenir copropriétaire)\n",
    keys_other_allowed = "Copropriétaires autorisés :",
    keys_allow_ownership = "(Rechargez avec les clés ou appuyez sur F2 pour autoriser l'achat)",
    keys_disallow_ownership = "(Rechargez avec les clés ou appuyez sur F2 pour interdire l'achat)",
    keys_owned_by = "Propriétaire :",
    keys_unowned = "Sans propriétaire\n(Rechargez avec les clés ou appuyez sur F2 pour l'acheter)",
    keys_everyone = "(Rechargez avec les clés ou appuyez sur F2 pour l'ouvrir à tout le monde)",
    door_unown_arrested = "Vous ne pouvez pas acheter ou vendre de propriété en étant arrêté !",
    door_unownable = "Cette porte ne peut être ni achetée ni vendue !",
    door_sold = "Vous l'avez vendue pour %s",
    door_already_owned = "Cette porte appartient déjà à quelqu'un !",
    door_cannot_afford = "Vous n'avez pas les moyens d'acheter cette porte !",
    door_hobo_unable = "Un clochard ne peut pas acheter de porte !",
    vehicle_cannot_afford = "Vous n'avez pas les moyens d'acheter ce véhicule !",
    door_bought = "Vous avez acheté cette porte pour %s%s",
    vehicle_bought = "Vous avez acheté ce véhicule pour %s%s",
    door_need_to_own = "Vous devez posséder cette porte pour pouvoir : %s",
    door_rem_owners_unownable = "Impossible de retirer des propriétaires : cette porte ne peut pas être achetée !",
    door_add_owners_unownable = "Impossible d'ajouter des propriétaires : cette porte ne peut pas être achetée !",
    rp_addowner_already_owns_door = "%s possède déjà cette porte (ou est déjà autorisé à la posséder) !",
    add_owner = "Ajouter un propriétaire",
    remove_owner = "Retirer un propriétaire",
    coown_x = "Devenir copropriétaire (%s)",
    allow_ownership = "Autoriser l'achat",
    disallow_ownership = "Interdire l'achat",
    edit_door_group = "Modifier le groupe de la porte",
    door_groups = "Groupes de portes",
    door_group_doesnt_exist = "Ce groupe de portes n'existe pas !",
    door_group_set = "Groupe de portes appliqué.",
    sold_x_doors_for_y = "Vous avez vendu %d portes pour %s%d !", -- compatibilité avec les anciennes versions
    sold_x_doors = "Vous avez vendu %d portes pour %s !",
    no_doors_owned = "Vous ne possédez aucune porte !",

    -- Entités
    drugs = "drogue",
    Drugs = "Drogue",
    drug_lab = "Laboratoire de drogue",
    gun_lab = "Fabrique d'armes",
    any_lab = "un laboratoire",
    gun = "arme",
    microwave = "Micro-ondes",
    food = "nourriture",
    Food = "Nourriture",
    money_printer = "Imprimante à billets",
    tip_jar = "Pot à pourboires",

    sign_this_letter = "Signer cette lettre",
    signed_yours = "Cordialement,",

    money_printer_exploded = "Votre imprimante à billets a explosé !",
    money_printer_overheating = "Votre imprimante à billets surchauffe !",

    contents = "Contenu : ",
    amount = "Quantité : ",

    picking_lock = "Crochetage en cours",

    cannot_pocket_x = "Vous ne pouvez pas mettre ceci dans votre poche !",
    cannot_pocket_gravgunned = "Vous ne pouvez pas mettre ceci dans votre poche : quelqu'un le tient avec le gravity gun.",
    object_too_heavy = "Cet objet est trop lourd.",
    pocket_full = "Votre poche est pleine !",
    pocket_no_items = "Votre poche est vide.",
    drop_item = "Lâcher l'objet",

    bonus_destroying_entity = "la destruction de cette entité illégale",

    switched_burst = "Mode de tir : rafale.",
    switched_fully_auto = "Mode de tir : automatique.",
    switched_semi_auto = "Mode de tir : semi-automatique.",

    keypad_checker_shoot_keypad = "Tirez sur un digicode pour voir ce qu'il contrôle.",
    keypad_checker_shoot_entity = "Tirez sur une entité pour voir quels digicodes y sont reliés",
    keypad_checker_click_to_clear = "Clic droit pour effacer.",
    keypad_checker_entering_right_pass = "Saisie du bon code",
    keypad_checker_entering_wrong_pass = "Saisie d'un mauvais code",
    keypad_checker_after_right_pass = "après la saisie du bon code",
    keypad_checker_after_wrong_pass = "après la saisie d'un mauvais code",
    keypad_checker_right_pass_entered = "Bon code saisi",
    keypad_checker_wrong_pass_entered = "Mauvais code saisi",
    keypad_checker_controls_x_entities = "Ce digicode contrôle %d entités",
    keypad_checker_controlled_by_x_keypads = "Cette entité est contrôlée par %d digicodes",
    keypad_on = "ACTIVÉ",
    keypad_off = "DÉSACTIVÉ",
    seconds = "secondes",

    persons_weapons = "Armes de %s :",
    returned_persons_weapons = "Les armes confisquées de %s lui ont été rendues.",
    no_weapons_confiscated = "Aucune arme n'a été confisquée à %s !",
    no_illegal_weapons = "%s n'avait aucune arme.",
    confiscated_these_weapons = "Armes confisquées :",
    checking_weapons = "Confiscation des armes",

    shipment_antispam_wait = "Veuillez patienter avant de faire apparaître une autre cargaison.",
    createshipment = "Créer une cargaison",
    splitshipment = "Diviser cette cargaison",
    shipment_cannot_split = "Impossible de diviser cette cargaison.",

    -- Discussion
    hear_noone = "Personne ne peut vous entendre (%s) !",
    hear_everyone = "Tout le monde peut vous entendre !",
    hear_certain_persons = "Joueurs qui peuvent vous entendre (%s) : ",

    whisper = "chuchotement",
    yell = "cri",
    broadcast = "[Annonce !]",
    radio = "radio",
    request = "(DEMANDE !)",
    group = "(groupe)",
    demote = "(RÉTROGRADATION)",
    ooc = "HRP",
    radio_x = "Radio %d",

    talk = "discussion",
    speak = "micro",

    speak_in_ooc = "HRP",
    perform_your_action = "action /me",
    talk_to_your_group = "groupe",

    channel_set_to_x = "Canal réglé sur %s !",
    channel = "canal",

    -- Notifications
    disabled = "%s est désactivé ! %s",
    gm_spawnvehicle = "faire apparaître des véhicules",
    gm_spawnsent = "faire apparaître des entités scriptées (SENT)",
    gm_spawnnpc = "faire apparaître des PNJ",
    see_settings = "Voir les paramètres de DarkRP.",
    limit = "Vous avez atteint la limite : %s !",
    have_to_wait = "Vous devez encore attendre %d secondes avant d'utiliser %s !",
    must_be_looking_at = "Vous devez viser : %s !",
    incorrect_job = "Vous n'avez pas le bon métier pour : %s",
    unavailable = "Indisponible : %s",
    unable = "Impossible : %s. %s",
    cant_afford = "Vous n'avez pas les moyens : %s",
    created_x = "%s a créé : %s",
    cleaned_up = "Vos %s ont été supprimés.",
    you_bought_x = "Vous avez acheté %s pour %s%d.", -- compatibilité avec les anciennes versions
    you_bought = "Vous avez acheté %s pour %s.",
    you_got_yourself = "Vous avez obtenu : %s.",
    you_received_x = "Vous avez reçu %s pour %s.",

    created_first_jailpos = "Vous avez créé la première position de prison !",
    added_jailpos = "Vous avez ajouté une position de prison !",
    reset_add_jailpos = "Vous avez supprimé toutes les positions de prison et en avez ajouté une nouvelle ici.",
    created_spawnpos = "Vous avez ajouté un point d'apparition pour %s.",
    updated_spawnpos = "Vous avez supprimé tous les points d'apparition de %s et en avez ajouté un nouveau ici.",
    remove_spawnpos = "Vous avez supprimé tous les points d'apparition de %s.",
    do_not_own_ent = "Cette entité ne vous appartient pas !",
    cannot_drop_weapon = "Impossible de lâcher cette arme !",
    job_switch = "Échange de métier réussi !",
    job_switch_question = "Échanger votre métier avec %s ?",
    job_switch_requested = "Demande d'échange de métier envoyée.",
    switch_jobs = "échanger de métier",

    cooks_only = "Réservé aux cuisiniers.",

    -- Divers
    unknown = "Inconnu",
    arguments = "Arguments",
    no_one = "personne",
    door = "porte",
    vehicle = "véhicule",
    door_or_vehicle = "une porte ou un véhicule",
    driver = "Conducteur : %s",
    name = "Nom : %s",
    locked = "Verrouillé.",
    unlocked = "Déverrouillé.",
    player_doesnt_exist = "Ce joueur n'existe pas.",
    job_doesnt_exist = "Ce métier n'existe pas !",
    must_be_alive_to_do_x = "Vous devez être en vie pour : %s.",
    banned_or_demoted = "Banni/rétrogradé",
    wait_with_that = "Attendez un peu avant de refaire ça.",
    could_not_find = "Introuvable : %s",
    f3tovote = "Appuyez sur F3 pour voter",
    listen_up = "Écoutez bien :", -- Dans rp_tell ou rp_tellall
    nlr = "Règle de la nouvelle vie : ne vous vengez pas de votre arrestation ou de votre mort.",
    reset_settings = "Vous avez réinitialisé tous les paramètres !",
    must_be_x = "Vous devez être %s pour pouvoir : %s.",
    agenda = "agenda",
    agenda_updated = "L'agenda a été mis à jour",
    job_set = "%s a changé son métier en « %s »",
    demote_vote = "rétrogradation",
    demoted = "%s a été rétrogradé",
    demoted_not = "%s n'a pas été rétrogradé",
    demote_vote_started = "%s a lancé un vote pour rétrograder %s",
    demote_vote_text = "Proposé à la rétrogradation :\n%s", -- '%s' est ici la raison
    cant_demote_self = "Vous ne pouvez pas vous rétrograder vous-même.",
    i_want_to_demote_you = "Je veux vous rétrograder. Raison : %s",
    tried_to_avoid_demotion = "Vous avez tenté d'échapper à la rétrogradation. C'est raté : vous avez été rétrogradé.", -- petit malin !
    lockdown_started = "Le maire a déclenché un couvre-feu, rentrez chez vous !",
    lockdown_ended = "Le couvre-feu est terminé",
    gunlicense_requested = "%s a demandé un permis de port d'arme à %s",
    gunlicense_granted = "%s a accordé un permis de port d'arme à %s",
    gunlicense_denied = "%s a refusé un permis de port d'arme à %s",
    gunlicense_question_text = "Accorder un permis de port d'arme à %s ?",
    gunlicense_remove_vote_text = "%s a lancé un vote pour retirer le permis de port d'arme de %s",
    gunlicense_remove_vote_text2 = "Retirer le permis de port d'arme :\n%s", -- %s est la raison
    gunlicense_removed = "Le permis de %s a été retiré !",
    gunlicense_not_removed = "Le permis de %s n'a pas été retiré !",
    vote_specify_reason = "Vous devez préciser une raison !",
    vote_started = "Le vote a été lancé",
    vote_alone = "Vous avez gagné le vote car vous êtes seul sur le serveur.",
    you_cannot_vote = "Vous ne pouvez pas voter !",
    x_cancelled_vote = "%s a annulé le dernier vote.",
    cant_cancel_vote = "Impossible d'annuler le dernier vote : il n'y en a aucun !",
    jail_punishment = "Sanction pour déconnexion ! En prison pour : %d secondes.",
    admin_only = "Réservé aux admins !", -- Avec /addjailpos
    chief_or = "Chef ou ",-- Avec /addjailpos
    frozen = "Gelé.",
    recipient = "destinataire",
    forbidden_name = "Nom interdit.",
    illegal_characters = "Caractères interdits.",
    too_long = "Trop long.",
    too_short = "Trop court.",

    dead_in_jail = "Vous restez mort jusqu'à la fin de votre peine de prison !",
    died_in_jail = "%s est mort en prison !",

    credits_for = "CRÉDITS DE %s\n",
    credits_see_console = "Les crédits de DarkRP ont été affichés dans la console.",

    rp_getvehicles = "Véhicules disponibles pour les véhicules personnalisés :",

    data_not_loaded_one = "Vos données ne sont pas encore chargées. Veuillez patienter.",
    data_not_loaded_two = "Si le problème persiste, reconnectez-vous ou contactez un administrateur.",

    cant_spawn_weapons = "Vous ne pouvez pas faire apparaître d'armes.",
    drive_disabled = "La conduite est désactivée pour le moment.",
    property_disabled = "Cette propriété est désactivée pour le moment.",

    not_allowed_to_purchase = "Vous n'avez pas le droit d'acheter cet objet.",

    rp_teamban_hint = "rp_teamban [nom/ID du joueur] [nom/ID du métier]. Interdit un métier à un joueur.",
    rp_teamunban_hint = "rp_teamunban [nom/ID du joueur] [nom/ID du métier]. Lève l'interdiction d'un métier pour un joueur.",
    x_teambanned_y_for_z = "%s a interdit à %s d'être %s pendant %s minutes.",
    x_teamunbanned_y = "%s a de nouveau autorisé %s à être %s.",

    -- Compatibilité avec les anciennes versions :
    you_set_x_salary_to_y = "Vous avez réglé le salaire de %s à %s%d.",
    x_set_your_salary_to_y = "%s a réglé votre salaire à %s%d.",
    you_set_x_money_to_y = "Vous avez réglé l'argent de %s à %s%d.",
    x_set_your_money_to_y = "%s a réglé votre argent à %s%d.",

    you_set_x_salary = "Vous avez réglé le salaire de %s à %s.",
    x_set_your_salary = "%s a réglé votre salaire à %s.",
    you_set_x_money = "Vous avez réglé l'argent de %s à %s.",
    x_set_your_money = "%s a réglé votre argent à %s.",
    you_set_x_name = "Vous avez renommé %s en %s",
    x_set_your_name = "%s vous a renommé en %s",

    someone_stole_steam_name = "Quelqu'un utilise déjà votre nom Steam comme nom RP : un « 1 » a été ajouté après votre nom.", -- Aïe
    already_taken = "Déjà pris.",

    job_doesnt_require_vote_currently = "Ce métier ne nécessite pas de vote pour le moment !",

    x_made_you_a_y = "%s vous a fait devenir %s !",

    cmd_cant_be_run_server_console = "Cette commande ne peut pas être lancée depuis la console du serveur.",

    -- Loterie
    lottery_started = "Une loterie commence ! Participer pour %s%d ?", -- compatibilité avec les anciennes versions
    lottery_has_started = "Une loterie commence ! Participer pour %s ?",
    lottery_entered = "Vous participez à la loterie pour %s",
    lottery_not_entered = "%s ne participe pas à la loterie",
    lottery_noone_entered = "Personne n'a participé à la loterie",
    lottery_won = "%s a gagné la loterie ! Gain : %s",
    lottery = "loterie",
    lottery_please_specify_an_entry_cost = "Indiquez un prix de participation (%s-%s)",
    too_few_players_for_lottery = "Pas assez de joueurs pour lancer une loterie. Il en faut au moins %d",
    lottery_ongoing = "Impossible de lancer une loterie : une loterie est déjà en cours",

    -- Animations
    custom_animation = "Animation personnalisée !",
    bow = "Saluer",
    sexy_dance = "Danse sexy",
    follow_me = "Suivez-moi !",
    laugh = "Rire",
    lion_pose = "Pose du lion",
    nonverbal_no = "Non de la tête",
    thumbs_up = "Pouce levé",
    wave = "Faire coucou",
    dance = "Danser",

    -- Faim
    starving = "Vous mourez de faim !",

    -- AFK
    afk_mode = "Mode AFK",
    unable_afk_spam_prevention = "Veuillez patienter avant de repasser AFK.",
    salary_frozen = "Votre salaire est suspendu.",
    salary_restored = "Bon retour, votre salaire est rétabli.",
    no_auto_demote = "Vous ne serez pas rétrogradé automatiquement.",
    youre_afk_demoted = "Vous avez été rétrogradé pour être resté AFK trop longtemps. La prochaine fois, utilisez /afk.",
    hes_afk_demoted = "%s a été rétrogradé pour être resté AFK trop longtemps.",
    afk_cmd_to_exit = "Tapez /afk pour quitter le mode AFK.",
    player_now_afk = "%s est maintenant AFK.",
    player_no_longer_afk = "%s n'est plus AFK.",

    -- Menu des contrats
    hit = "contrat",
    hitman = "Tueur à gages",
    current_hit = "Contrat : %s",
    cannot_request_hit = "Impossible de demander un contrat ! %s",
    hitmenu_request = "Demander",
    player_not_hitman = "Ce joueur n'est pas un tueur à gages !",
    distance_too_big = "Vous êtes trop loin.",
    hitman_no_suicide = "Le tueur à gages ne va pas se tuer lui-même.",
    hitman_no_self_order = "Un tueur à gages ne peut pas commander un contrat pour lui-même.",
    hitman_already_has_hit = "Le tueur à gages a déjà un contrat en cours.",
    price_too_low = "Prix trop bas !",
    hit_target_recently_killed_by_hit = "La cible a récemment été tuée lors d'un contrat,",
    customer_recently_bought_hit = "Le client a récemment demandé un contrat.",
    accept_hit_question = "Accepter le contrat de %s\nsur %s pour %s%d ?", -- compatibilité avec les anciennes versions
    accept_hit_request = "Accepter le contrat de %s\nsur %s pour %s ?",
    hit_requested = "Contrat demandé !",
    hit_aborted = "Contrat annulé ! %s",
    hit_accepted = "Contrat accepté !",
    hit_declined = "Le tueur à gages a refusé le contrat !",
    hitman_left_server = "Le tueur à gages a quitté le serveur !",
    customer_left_server = "Le client a quitté le serveur !",
    target_left_server = "La cible a quitté le serveur !",
    hit_price_set_to_x = "Prix du contrat fixé à %s%d.", -- compatibilité avec les anciennes versions
    hit_price_set = "Prix du contrat fixé à %s.",
    hit_complete = "Contrat de %s rempli !",
    hitman_died = "Le tueur à gages est mort !",
    target_died = "La cible est morte !",
    hitman_arrested = "Le tueur à gages a été arrêté !",
    hitman_changed_team = "Le tueur à gages a changé de métier !",
    x_had_hit_ordered_by_y = "%s avait un contrat en cours commandé par %s",
    place_a_hit = "commander un contrat !",
    hit_cancel = "annulation du contrat !",
    hit_cancelled = "Le contrat a été annulé !",
    no_active_hit = "Vous n'avez aucun contrat en cours !",

    -- Restrictions de vote
    hobos_no_rights = "Les clochards n'ont pas le droit de vote !",
    gangsters_cant_vote_for_government = "Les gangsters ne peuvent pas voter pour ce qui concerne le gouvernement !",
    government_cant_vote_for_gangsters = "Les membres du gouvernement ne peuvent pas voter pour ce qui concerne les gangsters !",

    -- Interfaces, et encore un peu de portes et de véhicules
    vote = "Vote",
    time = "Temps : %d",
    yes = "Oui",
    no = "Non",
    ok = "D'accord",
    cancel = "Annuler",
    add = "Ajouter",
    remove = "Retirer",
    none = "Aucun",

    x_options = "Options (%s)",
    sell_x = "Vendre (%s)",
    set_x_title = "Nommer (%s)",
    set_x_title_long = "Donner un nom à l'élément que vous visez (%s).",
    jobs = "Métiers",
    buy_x = "Acheter %s",

    -- Menu F4
    ammo = "munitions",
    weapon_ = "arme",
    no_extra_weapons = "Ce métier n'a aucune arme supplémentaire.",
    become_job = "Choisir ce métier",
    create_vote_for_job = "Lancer un vote",
    shipment = "cargaison",
    Shipments = "Cargaisons",
    shipments = "cargaisons",
    F4guns = "Armes",
    F4entities = "Divers",
    F4ammo = "Munitions",
    F4vehicles = "Véhicules",

    -- Onglet 1
    give_money = "Donner de l'argent au joueur que vous visez",
    drop_money = "Jeter de l'argent",
    change_name = "Changer votre nom RP",
    go_to_sleep = "Dormir / se réveiller",
    drop_weapon = "Lâcher l'arme en main",
    buy_health = "Acheter de la vie (%s)",
    request_gunlicense = "Demander un permis de port d'arme",
    demote_player_menu = "Rétrograder un joueur",

    searchwarrantbutton = "Lancer un avis de recherche",
    unwarrantbutton = "Annuler l'avis de recherche d'un joueur",
    noone_available = "Personne n'est disponible",
    request_warrant = "Demander un mandat de perquisition contre un joueur",
    make_wanted = "Lancer un avis de recherche",
    make_unwanted = "Annuler un avis de recherche",
    set_jailpos = "Définir la position de la prison",
    add_jailpos = "Ajouter une position de prison",

    set_custom_job = "Définir un métier personnalisé (Entrée pour valider)",

    set_agenda = "Définir l'agenda (Entrée pour valider)",

    initiate_lockdown = "Déclencher un couvre-feu",
    stop_lockdown = "Arrêter le couvre-feu",
    start_lottery = "Lancer une loterie",
    give_license_lookingat = "Donner un permis de port d'arme à <lookingat>",

    laws_of_the_land = "LOIS DE LA VILLE",
    law_added = "Loi ajoutée.",
    law_removed = "Loi retirée.",
    law_reset = "Lois réinitialisées.",
    law_too_short = "Loi trop courte.",
    laws_full = "Le tableau des lois est plein.",
    default_law_change_denied = "Vous n'avez pas le droit de modifier les lois par défaut.",

    -- Deuxième onglet
    job_name = "Nom : ",
    job_description = "Description : ",
    job_weapons = "Armes : ",

    -- Onglet des entités
    buy_a = "Acheter %s : %s",

    -- Onglet des armes sous permis
    license_tab = [[Armes sous permis

    Cochez les armes que l'on peut obtenir SANS permis !
    ]],
    license_tab_other_weapons = "Autres armes :",
}

-- Le code de langue est le plus souvent (mais pas toujours) un code à deux lettres.
-- "en" est la langue de secours de DarkRP : l'enregistrer ici affiche ces textes à tout
-- le monde, quelle que soit la langue du jeu. Le code doit être une valeur valide de gmod_language.
DarkRP.addLanguage("en", my_language)

