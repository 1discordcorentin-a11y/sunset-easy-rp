-- oink.industries
-- lua source: addons/gms_escore2/lua/escore2/config/es2_languages.lua
local langs = {
	---------------
	--# ENGLISH #--
	---------------
	["en"] = {
		__name__ = "English", --name in game
		__code__ = "US", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		--IN GAME SETTINGS
		s_tab_general = "General",
			s_logo_url_name = "Logo url",
			s_logo_url_hint = "Url for image. Recommended size - 400x85 pixels",
			s_logo_w_name = "Logo width",
			s_logo_h_name = "Logo height",
			s_subtitle_name = "Subtitle",
			s_subtitle_hint = "Available fields: {online}, {ping}, {time}, {nick}, {usergroup}",
			s_sizew_name = "Width",
			s_timeformat_name = "Time format",
			s_24h_format = "24 hours",
			s_12h_format = "12 hours",
			s_togglemode_name = "Toggle mode",
			s_togglemode_desc = "Scoreboard will remain open until you press TAB again",
			s_multiopen_name = "Multiple open",
			s_multiopen_desc = "Allows multiple windows to be open at once in player panels, instead of just one",
			s_mouseinteraction_name = "Effect interaction",
			s_mouseinteraction_desc = "Mouse interaction with background particles. ~5-10 fps cost",
			s_default_sort_name = "Default sort",
			s_sort_direction_name = "Sort direction",
			s_merge_jobs_name = "Merge jobs",
			s_merge_jobs_desc = "Merge jobs into categories",
			s_interval_name = "Interval",
			s_rounding_name = "Rounding",
			s_animate_name = "Animation",
			s_draw_blur_name = "Blur background",
			s_admin_mod_name = "Admin Mod",
			s_admin_mod_desc = "Select the admin mod that is installed on your server",
			s_effect_name = "Background effect",


		s_tab_ranks = "Ranks",
			s_rank_name = "Rank",
			s_rank_desc = "Add new usergroup rank configuration",
			s_rank_hint = "Enter the exact name of the user group / SteamID here",
			form_rank_draw = "Show",
			form_rank_name = "Displayed name",
			form_rank_color1 = "Rank color 1",
			form_rank_color2 = "Rank color 2",
			form_rank_glow = "Glow effect",
			form_rank_admin_cmds = "Admin commands",

		s_tab_columns = "Columns",
			s_columns_desc = "This is a column slot. If you set None, the slot is considered empty and is not displayed in the menu. Note that some columns will not work on other game modes.",
			col_none = "None",
			col_nickname = "Nickname",
			col_job = "Job",
			col_role = "Role", -- "Job" column for TTT
			col_rank = "Rank",
			col_darkrpmoney = "Money",
			col_frags = "Kills",
			col_deaths = "Deaths",
			col_time = "Time",
			col_level = "Level",
			col_ttt_karma = "Karma",

		action_open_profile = "Open profile",
		action_unmute_cl = "Enable voice",
		action_mute_cl = "Disable voice",
		action_copy_profile = "Copy steam URL",
		action_goto = "Goto",
		action_bring = "Bring",
		action_return = "Return",
		action_freeze = "Freeze",
		action_unfreeze = "Unfreeze",
		action_copy_steamid = "Copy SteamID",
		action_copy_steamid64 = "Copy SteamID64",
		action_kick = "Kick",
		action_ban = "Ban",
		action_spectate = "Spectate",
		
		enter_duration = "Enter duration",
		enter_reason = "Enter reason",
		search_placeholder = "Nickname / SteamID",
		sort_ascending = "Ascending",
		sort_descending = "Descending",
		ping_postfix = "ms", --milliseconds
		copy_phrase = "Copy",
		--(DONT CHANGE %s - The value is added in place of %s) 
		--When a player has > 10000 money, the value is divided by 1000 and this format is used.
		money_format_k = "%sk", -- Money > 10.000
		money_format_m = "%sM",  -- Money > 1.000.000
		money_format_b = "%sB",  -- Money > 1.000.000.000
		you_format = "%s (You)",
		friend_format = "%s (Friend)",
		button_settings = "Open settings",
		button_search = "Search player",
		category_common = "Common",
		category_admin = "Admin",
		dots = "Dots", -- dots effect
		snow = "Snow",  -- snow effect
		none = "None",
	},

	---------------
	--# RUSSIAN #--
	---------------
	["ru"] = {
		__name__ = "Русский", --name in game
		__code__ = "RU", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		--IN GAME SETTINGS
		s_tab_general = "Основные",
			s_logo_url_name = "Ссылка на лого",
			s_logo_url_hint = "Ссылка на картинку. Рекомендованный размер - 400x85 пикселей",
			s_logo_w_name = "Ширина лого",
			s_logo_h_name = "Высота лого",
			s_subtitle_name = "Подзаголовок",
			s_subtitle_hint = "Доступные поля: {online}, {ping}, {time}, {nick}, {usergroup}",
			s_sizew_name = "Ширина",
			s_timeformat_name = "Формат времени",
			s_24h_format = "24-х часовой формат",
			s_12h_format = "12-и часовой формат",
			s_togglemode_name = "Переключаемый режим",
			s_togglemode_desc = "Панель будет открыта до тех пор, пока вы снова не нажмёте клавишу TAB",
			s_multiopen_name = "Несколько открытых",
			s_multiopen_desc = "Позволяет открывать сразу несколько окон у игроков, а не только одно",
			s_mouseinteraction_name = "Взаимодействие с эффектом",
			s_mouseinteraction_desc = "Взаимодействие мыши с эффектом на заднем плане. ~5-10 fps",
			s_default_sort_name = "Сортировка по умолчанию",
			s_sort_direction_name = "Направление сортировки",
			s_merge_jobs_name = "Объединять работы",
			s_merge_jobs_desc = "Объединять работы в категории",
			s_interval_name = "Интервал",
			s_rounding_name = "Закругление",
			s_animate_name = "Анимация",
			s_draw_blur_name = "Размытие фона",
			s_admin_mod_name = "Админ мод",
			s_admin_mod_desc = "Выберите админ мод, который установлен на вашем сервере",
			s_effect_name = "Эффект частиц",

		s_tab_ranks = "Ранги",
			s_rank_name = "Ранг",
			s_rank_desc = "Добавьте конфигурацию для нового ранга",
			s_rank_hint = "Введите точное название ранга / SteamID",
			form_rank_draw = "Показывать",
			form_rank_name = "Отображаемое имя",
			form_rank_color1 = "Цвет ранга 1",
			form_rank_color2 = "Цвет ранга 2",
			form_rank_glow = "Эффект свечения",
			form_rank_admin_cmds = "Админ команды",

		s_tab_columns = "Столбцы",
			s_columns_desc = "Это слот для столбца. Если вы выставляете Пусто, то слот считается пустым и не отображается в меню. Учитывайте, что некоторые столбцы не будут работать на других игровых режимах.",
			col_none = "Пусто",
			col_nickname = "Никнейм",
			col_job = "Работа",
			col_role = "Role", -- "Job" column for TTT
			col_rank = "Ранк",
			col_darkrpmoney = "Деньги",
			col_frags = "Убийства",
			col_deaths = "Смерти",
			col_time = "Время",
			col_level = "Уровень",
			col_ttt_karma = "Карма",

		action_open_profile = "Профиль",
		action_unmute_cl = "Звук вкл",
		action_mute_cl = "Звук выкл",
		action_copy_profile = "Профиль url",
		action_goto = "Телепорт",
		action_bring = "Тп к себе",
		action_return = "Вернуть",
		action_freeze = "Заморозить",
		action_unfreeze = "Разморозить",
		action_copy_steamid = "Скопировать SteamID",
		action_copy_steamid64 = "Скопировать SteamID64",
		action_kick = "Кик",
		action_ban = "Бан",
		action_spectate = "Следить",
		
		enter_duration = "Введите длительность",
		enter_reason = "Введите причину",
		search_placeholder = "Никнейм / SteamID",
		sort_ascending = "По возрастанию",
		sort_descending = "По убыванию",
		ping_postfix = "мс",
		copy_phrase = "Скопировать",
		--(DONT CHANGE %s - The value of money is added in place of %s) 
		--When a player has > 10000 money, the value is divided by 1000 and this format is used.
		money_format_k = "%s тыс", -- Money > 10.000
		money_format_m = "%s млн",  -- Money > 1.000.000
		money_format_b = "%s млрд",  -- Money > 1.000.000.000
		you_format = "%s (Вы)",
		friend_format = "%s (Друг)",
		button_settings = "Открыть настройки",
		button_search = "Поиск игрока",
		category_common = "Главное",
		category_admin = "Администратор",
		dots = "Точки", -- dots effect
		snow = "Снег",  -- snow effect
		none = "Ничего",
	},

	---------------
	--# TURKISH #--
	---------------
	--by https://www.gmodstore.com/users/ShaZzam
	["tr"] = {
		__name__ = "Türkçe", --oyundaki isim
		__code__ = "TR", --Dil kodu: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		--OYUN İÇİ AYARLAR
		s_tab_general = "Genel",
			s_logo_url_name = "Logo URL'si",
			s_logo_url_hint = "Resim URL'si. Önerilen boyut - 400x85 piksel",
			s_logo_w_name = "Logo genişliği",
			s_logo_h_name = "Logo yüksekliği",
			s_subtitle_name = "Alt başlık",
			s_subtitle_hint = "Kullanılabilir alanlar: {online}, {ping}, {time}, {nick}, {usergroup}",
			s_sizew_name = "Genişlik",
			s_timeformat_name = "Zaman formatı",
			s_24h_format = "24 saat",
			s_12h_format = "12 saat",
			s_togglemode_name = "Geçiş modu",
			s_togglemode_desc = "Skorbord, TAB tuşuna tekrar basana kadar açık kalır",
			s_multiopen_name = "Çoklu açma",
			s_multiopen_desc = "Oyuncu panellerinde birden fazla pencerenin aynı anda açık olmasına izin verir",
			s_mouseinteraction_name = "Efekt etkileşimi",
			s_mouseinteraction_desc = "Arka plan parçacıkları ile fare etkileşimi. ~5-10 fps maliyeti",
			s_default_sort_name = "Varsayılan sıralama",
			s_sort_direction_name = "Sıralama yönü",
			s_merge_jobs_name = "İşleri birleştir",
			s_merge_jobs_desc = "İşleri kategorilere birleştir",
			s_interval_name = "Aralık",
			s_rounding_name = "Yuvarlama",
			s_animate_name = "Animasyon",
			s_draw_blur_name = "Arka plan bulanıklığı",
			s_admin_mod_name = "Admin Modu",
			s_admin_mod_desc = "Sunucunuzda yüklü olan admin modunu seçin",
			s_effect_name = "Arka plan efekti",


		s_tab_ranks = "Rütbeler",
			s_rank_name = "Rütbe",
			s_rank_desc = "Yeni kullanıcı grubu rütbesi yapılandırması ekle",
			s_rank_hint = "Kullanıcı grubunun veya SteamID'nin tam adını buraya girin",
			form_rank_draw = "Göster",
			form_rank_name = "Görünen isim",
			form_rank_color1 = "Rütbe rengi 1",
			form_rank_color2 = "Rütbe rengi 2",
			form_rank_glow = "Parlama efekti",
			form_rank_admin_cmds = "Admin komutları",

		s_tab_columns = "Sütunlar",
			s_columns_desc = "Bu bir sütun slotudur. 'Hiçbiri' olarak ayarlarsanız, slot boş olarak kabul edilir ve menüde görüntülenmez. Bazı sütunlar diğer oyun modlarında çalışmaz.",
			col_none = "Hiçbiri",
			col_nickname = "Takma ad",
			col_job = "İş",
			col_role = "Role", -- "Job" column for TTT
			col_rank = "Rütbe",
			col_darkrpmoney = "Para",
			col_frags = "Öldürme",
			col_deaths = "Ölüm",
			col_time = "Zaman",
			col_level = "Seviye",
			col_ttt_karma = "Karma",

		action_open_profile = "Profili aç",
		action_unmute_cl = "Sesi etkinleştir",
		action_mute_cl = "Sesi devre dışı bırak",
		action_copy_profile = "Steam URL'sini kopyala",
		action_goto = "Git",
		action_bring = "Getir",
		action_return = "Geri dön",
		action_freeze = "Dondur",
		action_unfreeze = "Çöz",
		action_copy_steamid = "SteamID'yi kopyala",
		action_copy_steamid64 = "SteamID64'ü kopyala",
		action_kick = "Kick",
		action_ban = "Ban",
		action_spectate = "Spectate",
		
		enter_duration = "Enter duration",
		enter_reason = "Enter reason",
		search_placeholder = "Takma ad / SteamID",
		sort_ascending = "Artan",
		sort_descending = "Azalan",
		ping_postfix = "ms", --milisaniye
		copy_phrase = "Kopyala",
		--(%s'i DEĞİŞTİRME - Değer %s yerine eklenir)
		--Bir oyuncunun parası > 10000 olduğunda, değer 1000'e bölünür ve bu format kullanılır.
		money_format_k = "%sk", -- Money > 10.000
		money_format_m = "%sM",  -- Money > 1.000.000
		money_format_b = "%sB",  -- Money > 1.000.000.000
		you_format = "%s (Sen)",
		friend_format = "%s (Arkadaş)",
		button_settings = "Ayarları aç",
		button_search = "Oyuncu ara",
		category_common = "Genel",
		category_admin = "Admin",
		dots = "Nokta", -- nokta efekti
		snow = "Kar",  -- kar efekti
		none = "Hiçbiri",
	},

	---------------
	--# French #--
	---------------
	--by https://www.gmodstore.com/users/76561198851619334
	["fr"] = {
		__name__ = "French", --name in game
		__code__ = "FR", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		--IN GAME SETTINGS
		s_tab_general = "Général",
			s_logo_url_name = "Lien logo",
			s_logo_url_hint = "Lien de l'image. Taille recommandée - 400x85 pixels",
			s_logo_w_name = "Largeur logo",
			s_logo_h_name = "Hauteur logo",
			s_subtitle_name = "Sous-titre",
			s_subtitle_hint = "Champs disponible: {online}, {ping}, {time}, {nick}, {usergroup}",
			s_sizew_name = "Largeur",
			s_timeformat_name = "Format du temps",
			s_24h_format = "24 heures",
			s_12h_format = "12 heures",
			s_togglemode_name = "Mode actif",
			s_togglemode_desc = "Le panneau restera ouvert jusqu'à ce que vous appuyiez à nouveau sur la touche TAB",
			s_multiopen_name = "Ouverture multiple",
			s_multiopen_desc = "Autoriser l'ouverture de plusieurs fenêtres de joueurs en même temps,au lieu d'une seule",
			s_mouseinteraction_name = "Effect d'interaction",
			s_mouseinteraction_desc = "Interaction de la souris avec l'effet de fond. Perte de ~5-10 fps",
			s_default_sort_name = "Tri par défaut",
			s_sort_direction_name = "Direction de tri",
			s_merge_jobs_name = "Fusionner les emplois",
			s_merge_jobs_desc = "Fusionner les emplois dans les catégories",
			s_interval_name = "Intervale",
			s_rounding_name = "Arrondi",
			s_animate_name = "Animation",
			s_draw_blur_name = "Font flou",
			s_admin_mod_name = "Mode Admin",
			s_admin_mod_desc = "Choisissez le mode admin installé sur votre serveur",
			s_effect_name = "Effet de fond",


		s_tab_ranks = "Rangs",
			s_rank_name = "Rangs",
			s_rank_desc = "Ajouter une configuration pour un nouveau rang",
			s_rank_hint = "Entrer le nom exact du rang / SteamID",
			form_rank_draw = "Afficher",
			form_rank_name = "Nom affiché",
			form_rank_color1 = "Couleur rang 1",
			form_rank_color2 = "Couleur rang 2",
			form_rank_glow = "Effet lumineux",
			form_rank_admin_cmds = "Commandes Admin",

		s_tab_columns = "Colonnes",
			s_columns_desc = "Ceci est un emplacement pour une colonne. Si vous définissez Vide, l'emplacement est considéré comme vide et n'apparaît pas dans le menu. Notez que certaines colonnes ne fonctionneront pas sur d'autres modes de jeu.",
			col_none = "Vide",
			col_nickname = "Pseudo",
			col_job = "Métier",
			col_role = "Role", -- "Job" column for TTT
			col_rank = "Rang",
			col_darkrpmoney = "Argent",
			col_frags = "Tués",
			col_deaths = "Morts",
			col_time = "Temps",
			col_level = "Niveau",
			col_ttt_karma = "Karma",

		action_open_profile = "Ouvrir le profil",
		action_unmute_cl = "Activer la voix",
		action_mute_cl = "Désactiver la voix",
		action_copy_profile = "Copier le profil",
		action_goto = "Aller",
		action_bring = "Amener",
		action_return = "Retourner",
		action_freeze = "Geler",
		action_unfreeze = "Dégeler",
		action_copy_steamid = "Copier SteamID",
		action_copy_steamid64 = "Copier SteamID64",
		action_kick = "Kick",
		action_ban = "Ban",
		action_spectate = "Spectate",
		
		enter_duration = "Enter duration",
		enter_reason = "Enter reason",
		search_placeholder = "Pseudo / SteamID",
		sort_ascending = "Ascendant",
		sort_descending = "Descendant",
		ping_postfix = "ms", --milliseconds
		copy_phrase = "Copier",
		--(DONT CHANGE %s - The value is added in place of %s) 
		--When a player has > 10000 money, the value is divided by 1000 and this format is used.
		money_format_k = "%sk", -- Money > 10.000
		money_format_m = "%sM",  -- Money > 1.000.000
		money_format_b = "%sB",  -- Money > 1.000.000.000
		you_format = "%s (Vous)",
		friend_format = "%s (Ami)",
		button_settings = "Ouvrir les paramètres",
		button_search = "Chercher un joueur",
		category_common = "Commun",
		category_admin = "Admin",
		dots = "Points", -- dots effect
		snow = "Neige",  -- snow effect
		none = "Aucun",
	},

	--------------
	--# GERMAN #--
	--------------
	--by https://www.gmodstore.com/users/lumamarius
	["de"] = {
		__name__ = "German", --name in game
		__code__ = "DE", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		--IN GAME SETTINGS
		s_tab_general = "Allgemein",
			s_logo_url_name = "Link vom Logo",
			s_logo_url_hint = "Der Link von deinem Logo, Empfohlene Größe - 400x85 Pixel",
			s_logo_w_name = "Breite des Logos",
			s_logo_h_name = "Höhe des Logos",
			s_subtitle_name = "Untertitel",
			s_subtitle_hint = "Verfügbare Felder: {online}, {ping}, {time}, {nick}, {usergroup}",
			s_sizew_name = "Breite",
			s_timeformat_name = "Zeitformat",
			s_24h_format = "24 Stunden",
			s_12h_format = "12 Stunden",
			s_togglemode_name = "Modus umschalten",
			s_togglemode_desc = "Das Scoreboard bleibt geöffnet, bis du wieder TAB drückst.",
			s_multiopen_name = "Mehrere Fenster",
			s_multiopen_desc = "Ermöglicht das Öffnen mehrerer Fenster im Scoreboard.",
			s_mouseinteraction_name = "Effekt Interaktion",
			s_mouseinteraction_desc = "Maus-Interaktion mit den Hintergrundpartikeln. Verbraucht ungefähr 5-10 FPS.",
			s_default_sort_name = "Standard Sortierung",
			s_sort_direction_name = "Sortierung",
			s_merge_jobs_name = "Berufe zusammenfügen",
			s_merge_jobs_desc = "Füge Berufe in Kategorien zusammen.",
			s_interval_name = "Interval",
			s_rounding_name = "Rundung",
			s_animate_name = "Animation",
			s_draw_blur_name = "Hintergrund verwischen",
			s_admin_mod_name = "Administrationssystem",
			s_admin_mod_desc = "Wähle das System, welches auf deinem Server installiert ist.",
			s_effect_name = "Hintergrundeffekt",


		s_tab_ranks = "Ränge",
			s_rank_name = "Rang",
			s_rank_desc = "Füge eine neue Usergroup zum Scoreboard hinzu.",
			s_rank_hint = "Schreibe den EXAKTEN Namen der Usergroup / SteamID hier rein.",
			form_rank_draw = "Anzeigen",
			form_rank_name = "Anzeigename",
			form_rank_color1 = "Rangfarbe 1",
			form_rank_color2 = "Rangfarbe 2",
			form_rank_glow = "Leuchteffekt",
			form_rank_admin_cmds = "Adminbefehle",

		s_tab_columns = "Spalten",
			s_columns_desc = "Dies ist ein Spaltenplatz. Wenn du 'Keine' einstellst, gilt der Slot als leer und wird nicht im Menü angezeigt. Beachte, dass einige Spalten in anderen Spielmodi nicht funktionieren.",
			col_none = "Keine",
			col_nickname = "Nickname",
			col_job = "Job",
			col_role = "Role", -- "Job" column for TTT
			col_rank = "Rang",
			col_darkrpmoney = "Geld",
			col_frags = "Kills",
			col_deaths = "Tode",
			col_time = "Spielzeit",
			col_level = "Level",
			col_ttt_karma = "Karma",

		action_open_profile = "Profil öffnen",
		action_unmute_cl = "Unmuten",
		action_mute_cl = "Muten",
		action_copy_profile = "Steam Link kopieren",
		action_goto = "Goto",
		action_bring = "Bring",
		action_return = "Return",
		action_freeze = "Freeze",
		action_unfreeze = "Unfreeze",
		action_copy_steamid = "SteamID kopieren",
		action_copy_steamid64 = "SteamID64 kopieren",
		action_kick = "Kick",
		action_ban = "Ban",
		action_spectate = "Spectate",
		
		enter_duration = "Enter duration",
		enter_reason = "Enter reason",
		search_placeholder = "Nickname / SteamID",
		sort_ascending = "Aufsteigend",
		sort_descending = "Absteigend",
		ping_postfix = "ms", --milliseconds
		copy_phrase = "Kopieren",
		--(DONT CHANGE %s - The value is added in place of %s) 
		--When a player has > 10000 money, the value is divided by 1000 and this format is used.
		money_format_k = "%sk", -- Money > 10.000
		money_format_m = "%sM",  -- Money > 1.000.000
		money_format_b = "%sB",  -- Money > 1.000.000.000
		you_format = "%s (Du)",
		friend_format = "%s (Freund)",
		button_settings = "Einstellungen öffnen",
		button_search = "Spieler suchen",
		category_common = "Allgemein",
		category_admin = "Admin",
		dots = "Punkte",  -- dots effect
		snow = "Schnee",  -- snow effect
		none = "Keiner",  -- None effect
	},

	--------------
	--# POLISH #--
	--------------
	--by https://www.gmodstore.com/users/nafik
	["pl"] = {
        __name__ = "Polish", --name in game
        __code__ = "PL", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

        --IN GAME SETTINGS
        s_tab_general = "Generalne",
        s_logo_url_name = "URL loga",
        s_logo_url_hint = "Adres URL loga. Zalecany rozmiar - 400x85 px",
            s_logo_w_name = "Szerokość logo",
            s_logo_h_name = "Wysokość logo",
            s_subtitle_name = "Podtytuł",
            s_subtitle_hint = "Dostępne pola: {online}, {ping}, {time}, {nick}, {usergroup}",
            s_sizew_name = "Szerokość",
            s_timeformat_name = "Format czasu",
            s_24h_format = "24 godzinowy",
            s_12h_format = "12 godzinowy",
            s_togglemode_name = "Przełącz tryb",
            s_togglemode_desc = "Tablica pozostanie otwarta do momentu ponownego naciśnięcia klawisza TAB",
            s_multiopen_name = "Wielokrotne otwarcie",
            s_multiopen_desc = "Umożliwia jednoczesne otwieranie wielu okien, zamiast tylko jednego",
            s_mouseinteraction_name = "Interakcja z efektem",
            s_mouseinteraction_desc = "Interakcja myszy z efektem w tle. ~5-10 fps",
            s_default_sort_name = "Domyślne sortowanie",
            s_sort_direction_name = "Kierunek sortowania",
            s_merge_jobs_name = "Łączenie prac",
            s_merge_jobs_desc = "Łączenie graczy w kategorie, bazując na pracy",
            s_interval_name = "Interwał",
            s_rounding_name = "Zaokrąglenie",
            s_animate_name = "Animacja",
            s_draw_blur_name = "Rozmycie tła",
            s_admin_mod_name = "Admin mod",
            s_admin_mod_desc = "Wybierz Admin mod'a, który jest zainstalowany na serwerze",
            s_effect_name = "Efekt cząsteczkowy",


        s_tab_ranks = "Rangi",
            s_rank_name = "Ranga",
            s_rank_desc = "Dodaj nową konfigurację rangi grupy użytkowników",
            s_rank_hint = "Wprowadź tutaj dokładną nazwę grupy",
            form_rank_draw = "Pokaż",
            form_rank_name = "Wyświetlana nazwa",
            form_rank_color1 = "Kolor rangi 1",
            form_rank_color2 = "Kolor rangi 2",
            form_rank_glow = "Efekt świetlny",
            form_rank_admin_cmds = "Komendy admina",

        s_tab_columns = "Kolumny",
            s_columns_desc = "To jest slot kolumny. Jeśli ustawisz Nic, slot jest uważany za pusty i nie jest wyświetlany w menu. Należy pamiętać, że niektóre kolumny nie będą działać w innych trybach gry.",
            col_none = "Nic",
            col_nickname = "Nazwa",
            col_job = "Praca",
			col_role = "Role", -- "Job" column for TTT
            col_rank = "Ranga",
            col_darkrpmoney = "Pieniądze",
            col_frags = "Zabójstwa",
            col_deaths = "Śmierci",
            col_time = "Czas",
            col_level = "Poziom",
			col_ttt_karma = "Karma",

        action_open_profile = "Profil",
        action_unmute_cl = "Włącz głos",
        action_mute_cl = "Wyłącz głos",
        action_copy_profile = "URL profilu",
        action_goto = "Goto",
        action_bring = "Bring",
        action_return = "Return",
        action_freeze = "Freeze",
        action_unfreeze = "Unfreeze",
        action_copy_steamid = "Kopiuj SteamID",
        action_copy_steamid64 = "Kopiuj SteamID64",
		action_kick = "Kick",
		action_ban = "Ban",
		action_spectate = "Spectate",
		
		enter_duration = "Enter duration",
		enter_reason = "Enter reason",
        search_placeholder = "Nazwa / SteamID",
        sort_ascending = "Rosnąco",
        sort_descending = "Malejąco",
        ping_postfix = "ms", --milliseconds
        copy_phrase = "Kopiuj",
        --(DONT CHANGE %s - The value is added in place of %s) 
        --When a player has > 10000 money, the value is divided by 1000 and this format is used.
        money_format_k = "%sk", -- Money > 10.000
		money_format_m = "%sM",  -- Money > 1.000.000
		money_format_b = "%sB",  -- Money > 1.000.000.000
        you_format = "%s (Ty)",
        friend_format = "%s (Znajomy)",
        button_settings = "Otowórz ustawienia",
        button_search = "Wyszukaj gracza",
        category_common = "Ogólne",
        category_admin = "Administracyjne",
        dots = "Dots", -- dots effect
        snow = "Snow",  -- snow effect
        none = "None", 
	},

	----------------------------
    --# BRAZILIAN PORTUGUESE #--
    ----------------------------
    --by https://www.gmodstore.com/users/metzy
    ["pt-br"] = {
        __name__ = "Português", --name in game
        __code__ = "BR", --Language code: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2
 
        --IN GAME SETTINGS
        s_tab_general = "Geral",
        s_logo_url_name = "URL do logo",
        s_logo_url_hint = "URL da imagem. Tamanho recomendado - 400x85 pixels",
        s_logo_w_name = "Largura do logo",
        s_logo_h_name = "Altura do logo",
        s_subtitle_name = "Subtítulo",
        s_subtitle_hint = "Campos disponíveis: {online}, {ping}, {time}, {nick}, {usergroup}",
        s_sizew_name = "Largura",
        s_timeformat_name = "Formato de hora",
        s_24h_format = "24 horas",
        s_12h_format = "12 horas",
        s_togglemode_name = "Modo de alternância",
        s_togglemode_desc = "O placar permanecerá aberto até que você pressione TAB novamente",
        s_multiopen_name = "Múltiplas aberturas",
        s_multiopen_desc = "Permite abrir várias janelas ao mesmo tempo nos painéis de jogadores",
        s_mouseinteraction_name = "Interação com efeito",
        s_mouseinteraction_desc = "Interação do mouse com partículas de fundo. Custa cerca de 5-10 fps",
        s_default_sort_name = "Ordenação padrão",
        s_sort_direction_name = "Direção da ordenação",
        s_merge_jobs_name = "Agrupar cargos",
        s_merge_jobs_desc = "Agrupar cargos em categorias",
        s_interval_name = "Intervalo",
        s_rounding_name = "Arredondamento",
        s_animate_name = "Animação",
        s_draw_blur_name = "Desfoque de fundo",
        s_admin_mod_name = "Módulo de Administração",
        s_admin_mod_desc = "Selecione o módulo de administração instalado no seu servidor",
        s_effect_name = "Efeito de fundo",
 
 
        s_tab_ranks = "Cargos",
        s_rank_name = "Cargo",
        s_rank_desc = "Adicionar nova configuração de grupo de usuário",
        s_rank_hint = "Digite o nome exato do grupo de usuário / SteamID",
        form_rank_draw = "Exibir",
        form_rank_name = "Nome exibido",
        form_rank_color1 = "Cor do cargo 1",
        form_rank_color2 = "Cor do cargo 2",
        form_rank_glow = "Efeito de brilho",
        form_rank_admin_cmds = "Comandos de admin",
 
        s_tab_columns = "Colunas",
        s_columns_desc = "Este é um slot de coluna. Se definido como Nenhum, o slot é considerado vazio e não é exibido no menu. Algumas colunas podem não funcionar em outros modos de jogo.",
        col_none = "Nenhum",
        col_nickname = "Nome",
        col_job = "Trabalho",
        col_role = "Cargo", -- "Job" column for TTT
        col_rank = "Cargo",
        col_darkrpmoney = "Dinheiro",
        col_frags = "Abates",
        col_deaths = "Mortes",
        col_time = "Tempo",
        col_level = "Nível",
        col_ttt_karma = "Karma",
 
        action_open_profile = "Abrir perfil",
        action_unmute_cl = "Ativar voz",
        action_mute_cl = "Desativar voz",
        action_copy_profile = "Copiar URL Steam",
        action_goto = "Ir até",
        action_bring = "Trazer",
        action_return = "Retornar",
        action_freeze = "Congelar",
        action_unfreeze = "Descongelar",
        action_copy_steamid = "Copiar SteamID",
        action_copy_steamid64 = "Copiar SteamID64",
        action_kick = "Expulsar",
        action_ban = "Banir",
        action_spectate = "Espectar",
 
        enter_duration = "Digite a duração",
        enter_reason = "Digite o motivo",
        search_placeholder = "Nome / SteamID",
        sort_ascending = "Crescente",
        sort_descending = "Decrescente",
        ping_postfix = "ms", --milliseconds
        copy_phrase = "Copiar",
        --(DONT CHANGE %s - The value is added in place of %s) 
        --When a player has > 10000 money, the value is divided by 1000 and this format is used.
        money_format_k = "%smil", -- Money > 10.000
        money_format_m = "%smi", -- Money > 1.000.000
        money_format_b = "%sbi", -- Money > 1.000.000.000
        you_format = "%s (Você)",
        friend_format = "%s (Amigo)",
        button_settings = "Abrir configurações",
        button_search = "Pesquisar jogador",
        category_common = "Comum",
        category_admin = "Admin",
        dots = "Pontos", -- dots effect
        snow = "Neve", -- snow effect
        none = "Nenhum",
    },

	---------------
	--# Chinese #--
	---------------
	--by https://www.gmodstore.com/users/qwertyuiop
	["cn"] = { -- 游戏内语言代码
		__name__ = "Chinese", -- 游戏内显示的名称
		__code__ = "CN", -- 语言代码: https://en.wikipedia.org/wiki/ISO_3166-1_alpha-2

		-- 游戏内设置
		s_tab_general = "常规",
			s_logo_url_name = "Logo链接",
			s_logo_url_hint = "图片URL。推荐尺寸 - 400x85像素",
			s_logo_w_name = "Logo宽度",
			s_logo_h_name = "Logo高度",
			s_subtitle_name = "副标题",
			s_subtitle_hint = "可用字段: {online}, {ping}, {time}, {nick}, {usergroup}",
			s_sizew_name = "宽度",
			s_timeformat_name = "时间格式",
			s_24h_format = "24小时制",
			s_12h_format = "12小时制",
			s_togglemode_name = "切换模式",
			s_togglemode_desc = "记分牌将保持打开状态直到再次按下TAB键",
			s_multiopen_name = "多开窗口",
			s_multiopen_desc = "允许在玩家面板中同时打开多个窗口",
			s_mouseinteraction_name = "特效交互",
			s_mouseinteraction_desc = "允许鼠标与背景粒子交互。约消耗5-10帧",
			s_default_sort_name = "默认排序",
			s_sort_direction_name = "排序方向",
			s_merge_jobs_name = "合并职业",
			s_merge_jobs_desc = "将职业合并到分类中",
			s_interval_name = "间隔",
			s_rounding_name = "圆角",
			s_animate_name = "动画效果",
			s_draw_blur_name = "背景模糊",
			s_admin_mod_name = "管理插件",
			s_admin_mod_desc = "选择服务器安装的管理插件",
			s_effect_name = "背景特效",

		s_tab_ranks = "等级",
			s_rank_name = "等级",
			s_rank_desc = "添加新用户组等级配置",
			s_rank_hint = "在此输入用户组/SteamID的精确名称",
			form_rank_draw = "显示",
			form_rank_name = "显示名称",
			form_rank_color1 = "等级颜色1",
			form_rank_color2 = "等级颜色2",
			form_rank_glow = "发光效果",
			form_rank_admin_cmds = "管理员命令",

		s_tab_columns = "列设置",
			s_columns_desc = "这是列槽位。设为'无'时该槽位不显示。注意：部分列在其他游戏模式中可能无效。",
			col_none = "无",
			col_nickname = "昵称",
			col_job = "职业",
			col_role = "角色", -- TTT模式的"职业"列
			col_rank = "等级",
			col_darkrpmoney = "金钱",
			col_frags = "击杀",
			col_deaths = "死亡",
			col_time = "时间",
			col_level = "等级",
			col_ttt_karma = "人品值",

		action_open_profile = "打开资料",
		action_unmute_cl = "启用语音",
		action_mute_cl = "禁用语音",
		action_copy_profile = "复制Steam链接",
		action_goto = "传送至",
		action_bring = "传送过来",
		action_return = "返回",
		action_freeze = "冻结",
		action_unfreeze = "解冻",
		action_copy_steamid = "复制SteamID",
		action_copy_steamid64 = "复制SteamID64",
		action_kick = "踢出",
		action_ban = "封禁",
		action_spectate = "旁观",
		
		enter_duration = "输入时长",
		enter_reason = "输入原因",
		search_placeholder = "昵称 / SteamID",
		sort_ascending = "升序",
		sort_descending = "降序",
		ping_postfix = "ms", --毫秒
		copy_phrase = "复制",
		--(请勿修改 %s - 该值将替换%s位置) 
		--玩家金钱>10000时，除以1000并使用此格式
		money_format_k = "%s千", -- 金钱 > 10,000
		money_format_m = "%s百万",  -- 金钱 > 1,000,000
		money_format_b = "%s十亿",  -- 金钱 > 1,000,000,000
		you_format = "%s (你)",
		friend_format = "%s (好友)",
		button_settings = "打开设置",
		button_search = "搜索玩家",
		category_common = "常用",
		category_admin = "管理",
		dots = "点状", -- 点状特效
		snow = "雪花",  -- 雪特效
		none = "无",
	},

}

escore2.addon:RegisterLanguages(langs)

-- if GetConVar("gmod_language") not in languages table, sets this language
escore2.addon:SetDefaultLanguage("en")


--Dont edit this
if IsValid(escore2.bg) then --lua refresh
    escore2:Build()
end
