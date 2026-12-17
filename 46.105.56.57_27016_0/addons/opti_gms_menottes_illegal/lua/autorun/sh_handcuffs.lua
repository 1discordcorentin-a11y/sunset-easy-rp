-- oink.industries
-- lua source: addons/opti_gms_menottes_illegal/lua/autorun/sh_handcuffs.lua
-------------------------------------
---------------- Cuffs --------------
-------------------------------------
-- Copyright (c) 2015 Nathan Healy --
-------- All rights reserved --------
-------------------------------------
-- sh_handcuffs.lua         SHARED --
--                                 --
-- Shared handcuff stuff.          --
-------------------------------------

AddCSLuaFile()

//
// Config
CUFFS_RESTRAINTS = CUFFS_RESTRAINTS or {}

// Teams (or DarkRP jobs) which cannot be restrained
CUFFS_RESTRAINTS.ImmuneTeams = {
    "TEAM_ADMIN",
    "TEAM_MOD",
    "TEAM_MODERATOR",
}
local ProtectedJobs = CUFFS_RESTRAINTS.ImmuneTeams

// Drag / corde : reglages du rappel quand un menotté est tiré.
CUFFS_RESTRAINTS.Drag = {
    SpeedPenalty = 0.6,  // vitesse du menotté (x0.6 = 60% de sa vitesse normale)
    Stiffness    = 6,    // raideur du rappel : plus haut = tire plus fort / plus tot
    MaxPull      = 260,  // vitesse de rappel max (anti-yank : evite l'a-coup au saut)
    Smooth       = 8,    // lissage du rappel : plus haut = plus reactif, plus bas = plus mou
    Slack        = 45,   // marge d'etirement (en unites) avant le blocage dur -> anti corde infinie
}

// Auto-demenottage staff via une touche.
CUFFS_RESTRAINTS.StaffUncuffKey = KEY_H // Touche pour se demenotter (voir les enums KEY_*)
CUFFS_RESTRAINTS.StaffUncuffRanks = {   // Rangs autorises (superadmin l'est toujours)
    ["superadmin"]       = true,
    ["responsablestaff"] = true,
}
// Renvoie true si le joueur a le droit de se demenotter lui-meme.
// Partage client/serveur : le client evite d'envoyer un net inutile, le
// serveur reverifie (jamais confiance au client).
function CUFFS_RESTRAINTS.CanStaffUncuff( ply )
    if not IsValid(ply) then return false end
    if ply:IsSuperAdmin() then return true end
    return CUFFS_RESTRAINTS.StaffUncuffRanks[ ply:GetUserGroup() ] == true
end

CUFFS_RESTRAINTS.Binds = {
    Gag = {
        KeyBind = "+attack",
        FallbackBindString = "[PRIMARY FIRE]",
        ActionString = "%s pour bailloner",
        ActionStringAlt = "%s pour retirer le baillon"
    },
    Blind = {
        KeyBind = "+attack2",
        FallbackBindString = "[SECONDARY FIRE]",
        ActionString = "%s pour masquer",
        ActionStringAlt = "%s pour retirer le masque"
    },
    Release = {
        KeyBind = "+use",
        FallbackBindString = "[USE]",
        ActionString = "%s pour libérer"
    },
    Drag = {
        KeyBind = "+reload",
        FallbackBindString = "[RELOAD]",
        ActionString = "%s pour tirer",
        ActionStringAlt = "%s pour arreter de tirer"
    },
    
    // This action uses an IN_ enum instead of a bind, KeyBind is only used for the UI prompt
    Tie = {
        KeyBind = "+use",
        KeyEnum = IN_USE,
        FallbackBindString = "[USE]",
        ActionString = "",
        ActionStringAlt = ""
    },
    
    // This action uses SWEP.PrimaryAttack instead of a bind, KeyBind is only used for the UI prompt
    Breakout = {
        KeyBind = "+attack",
        FallbackBindString = "[PRIMARY FIRE]",
        ActionString = "%s pour se débattre",
    },
}

CUFFS_RESTRAINTS.Strings = {
    Kidnapper = {
        WeaponRecharging = "Cooldown",
        KidnapInProgress = "Mennotage...",
        ReleaseInProgress = "Demenotage...",
    },
    Handcuffed = {
        BoundStandard = "Tes mains sont liées%s",
        BoundStrong = "Tes mains sont liées%s",
        BoundWeak = "Tes mains sont liéesd%s",
        BoundMaterialSturdy = " avec un matériau robuste",
        BoundMaterialFlimsy = " avec un matériau fragile",
        
        Blind = "On vous a bandé les yeux",
        Gagged = "Tu as été bâillonné",
        ChangeWeapon = "Passez à %s pour sortir",
        
        WeaponName = "Menotté",
    },
    Logs = {
        PlayerHandcuffedBy = "[CUFFS] {ply} has handcuffed {target} with {weapon}",
        AdminUncuff = "[CUFFS] Player '{name}' [{steamid}] used the /uncuff command.\n",
        StaffUncuff = "[CUFFS] Staff '{name}' [{steamid}] used the self-uncuff key.\n",
    },
    DarkRP = {
        WarrantBlocked = "You can't issue warrants while restrained!",
        JobBlocked = "Vous ne pouvez pas changer d’emploi en étant menotté !",
        NameBlocked = "You can't change your name while restrained!",
        CuffNeeded = "You must handcuff a suspect to arrest them!",
        PoliceCuffNeeded = "These are not police handcuffs! You must handcuff a suspect to arrest them.",
    }
}

// 
// Utility
local function GetTrace( ply )
    local tr = util.TraceLine( {start=ply:EyePos(), endpos=ply:EyePos()+(ply:GetAimVector()*100), filter=ply} )
    if IsValid(tr.Entity) and tr.Entity:IsPlayer() then
        local cuffed,wep = tr.Entity:IsHandcuffed()
        if cuffed then return tr,wep end
    end
end

//
// PLAYER extensions
local PLAYER = FindMetaTable( "Player" )
function PLAYER:IsHandcuffed()
    // Memoisation : une seule recherche GetWeapon par tick/frame et par joueur.
    // Indispensable car IsHandcuffed est appelee dans des hot paths (SetupMove,
    // PlayerCanHearPlayersVoice/SeePlayersChat, PostPlayerDraw...).
    if self._cuffsTick == CurTime() then
        local w = self._cuffsWep
        if w == false then return false end
        if IsValid(w) and w.IsHandcuffs then return true, w end
    end

    local wep = self:GetWeapon( "weapon_handcuffed" )
    self._cuffsTick = CurTime()
    if IsValid(wep) and wep.IsHandcuffs then
        self._cuffsWep = wep
        return true, wep
    end

    self._cuffsWep = false
    
    return false
end



// Server Think //
local ForceJump = {}
if SERVER then
    local NextTieHookCleanup = 0
    hook.Add( "Think", "Cuffs ForceJump CleanupTieHooks", function()
        for ply,v in pairs(ForceJump) do
            if not (IsValid(ply) and ply:OnGround()) then ForceJump[ply] = nil return end
            
            local tr = util.TraceLine( {start = ply:GetPos(), endpos = ply:GetPos()+Vector(0,0,20), filter = ply} )
            if tr.Hit then return end
            
            ply:SetPos(ply:GetPos()+Vector(0,0,5) )
            
            ForceJump[ply] = nil
        end
    end)
end

//
// Override Movement
-- SUNSET PERF 24/09/2026 : ensemble des weapon_handcuffed existants (tenu par
-- weapon_handcuffed Initialize/OnRemove). Vide = personne n'est menotte : SetupMove
-- sort sans GetWeapon (appele par joueur et par commande).
CUFFS_RESTRAINTS.tCuffWeps = CUFFS_RESTRAINTS.tCuffWeps or {} -- table forte : nettoyee dans OnRemove
local tCuffWeps = CUFFS_RESTRAINTS.tCuffWeps
hook.Add( "SetupMove", "Cuffs Move Penalty", function(ply, mv, cmd)
    if next(tCuffWeps) == nil then return end -- SUNSET PERF 24/09/2026 : aucune menotte en jeu
    local cuffed, cuffs = ply:IsHandcuffed()
    if not (cuffed and IsValid(cuffs)) then return end
    
    if CurTime()<(ply.CuffsNextJumpTime or 0) then
        local buttons = mv:GetButtons()
        if bit.band( buttons, IN_JUMP )~=0 then
            mv:SetButtons( buttons-IN_JUMP )
        end
    end
    
    local cfg = CUFFS_RESTRAINTS.Drag

    mv:SetMaxClientSpeed( mv:GetMaxClientSpeed() * (cfg.SpeedPenalty or 0.6) )

    if cuffs:GetRopeLength()<=0 then return end // Pas de rappel force

    local kidnapper = cuffs:GetKidnapper()
    if not IsValid(kidnapper) then return end // Personne pour tirer
    if kidnapper==ply then return end

    local TargetPoint = (kidnapper:IsPlayer() and kidnapper:GetShootPos()) or kidnapper:GetPos()
    local ShootPos = ply:GetShootPos()
    local Distance = cuffs:GetRopeLength()

    local distFromTarget = ShootPos:Distance( TargetPoint )
    if distFromTarget<=Distance then return end // Dans la portee de la corde : aucune force

    if ply:InVehicle() then
        if SERVER and (distFromTarget>(Distance*3)) then
            ply:ExitVehicle()
        end

        return
    end

    // ---- Rappel doux facon corde elastique ------------------------------
    // Direction du joueur vers le kidnappeur, et de combien la corde depasse
    // sa longueur autorisee.
    local pullDir     = (TargetPoint - ShootPos):GetNormal()
    local overStretch = distFromTarget - Distance

    // Vitesse de rappel proportionnelle a l'etirement, mais PLAFONNEE :
    //  - marche normale -> petit rappel, la corde s'etire un peu (pas de mur sec).
    //  - tentative de fuite -> le rappel monte en douceur, jamais d'a-coup violent.
    //    C'est ce plafond (MaxPull) qui supprime le "yank" brutal au saut.
    local pullSpeed = math.Clamp( overStretch * cfg.Stiffness, 0, cfg.MaxPull )
    local desired   = pullDir * pullSpeed

    local vel = mv:GetVelocity()
    local t   = math.Clamp( FrameTime() * cfg.Smooth, 0, 1 )

    // Rappel horizontal lisse (Lerp = transition douce, pas de set brutal).
    vel.x = Lerp( t, vel.x, desired.x )
    vel.y = Lerp( t, vel.y, desired.y )

    // Rappel vertical : seulement pour aider a SUIVRE en hauteur (escaliers,
    // kidnappeur en hauteur), tres doux et plafonne. Sinon on laisse la gravite
    // agir pour ne pas aspirer le joueur en l'air.
    if overStretch > 60 and TargetPoint.z > ShootPos.z + 16 then
        vel.z = Lerp( t, vel.z, math.Clamp( desired.z, 0, 150 ) )
        if SERVER and ply:OnGround() then ForceJump[ply] = true end
    end

    mv:SetVelocity( vel )

    // ---- Garde-fou anti "corde infinie" --------------------------------
    // Le joueur ne peut JAMAIS s'eloigner de plus que (longueur + marge), meme
    // s'il pousse contre le rappel ou qu'il est en l'air. On le recadre
    // horizontalement sur la limite en conservant sa hauteur. Calcul identique
    // client/serveur -> pas d'erreur de prediction ni de tremblement.
    local flatToTarget = Vector( TargetPoint.x - ShootPos.x, TargetPoint.y - ShootPos.y, 0 )
    local flatDist     = flatToTarget:Length()
    local hardLimit    = Distance + cfg.Slack
    if flatDist > hardLimit then
        local boundary = Vector( TargetPoint.x, TargetPoint.y, 0 ) - (flatToTarget:GetNormal() * hardLimit)
        local origin   = mv:GetOrigin()
        origin.x = boundary.x
        origin.y = boundary.y
        mv:SetOrigin( origin )
    end
end)

local HitGroundSounds = {
    Sound("physics/body/body_medium_impact_soft1.wav"), Sound("physics/body/body_medium_impact_soft2.wav"),
    Sound("physics/body/body_medium_impact_soft3.wav"), Sound("physics/body/body_medium_impact_soft4.wav"),
    Sound("physics/body/body_medium_impact_soft5.wav"), Sound("physics/body/body_medium_impact_soft6.wav"),
    Sound("physics/body/body_medium_impact_soft7.wav"),
}
local HitGroundVoice = {
    Sound("vo/npc/male01/pain01.wav"), Sound("vo/npc/male01/pain02.wav"), Sound("vo/npc/male01/pain03.wav"), Sound("vo/npc/male01/pain04.wav"), 
}
hook.Add( "OnPlayerHitGround", "Cuffs PlayerHitGround", function( ply, _, _, speed )
    if not (IsValid(ply) and ply:IsHandcuffed()) then return end
    
    ply.CuffsNextJumpTime = CurTime() + 2
    if SERVER then
        sound.Play( table.Random(HitGroundSounds), ply:GetPos(), 75, 100, math.Clamp( (speed^2)/1000, 0, 0.5 ) )
    end
end)

//
// Vehicles
hook.Add( "CanPlayerEnterVehicle", "Cuffs PreventVehicle", function( ply )
    if ply:IsHandcuffed() and cvars.Bool("cuffs_restrictvehicle") then return false end
end)

//
// Internal Cuffs hooks
hook.Add( "CuffsCanHandcuff", "Cuff ProtectAdmin", function( ply, target )
    if IsValid(target) and target:IsPlayer() and ProtectedJobs then
        for i=1,#ProtectedJobs do
            if ProtectedJobs[i] and _G[ ProtectedJobs[i] ] and target:Team()==_G[ ProtectedJobs[i] ] then return false end
        end
    end
end)

if CLIENT then
    local CuffsTable = {}
    local function UpdateCuffsTable()
        // FindByClass est mis en cache par l'engine et ne renvoie que les
        // weapon_handcuffed (qui ont tous .IsHandcuffs), contrairement a
        // ents.GetAll() qui parcourt des milliers d'entites a chaque appel.
        CuffsTable = ents.FindByClass( "weapon_handcuffed" )
    end
    
    //
    // HUD
    local Col = {
        Text = Color(255,255,255), TextShadow=Color(0,0,0), Rope = Color(255,255,255),
        
        BoxOutline = Color(0,0,0), BoxBackground = Color(255,255,255,20), BoxLeft = Color(255,0,0), BoxRight = Color(0,255,0),
    }
    local matGrad = Material( "gui/gradient" )
    local NextCuffsTableUpdate = 0
    // SUNSET PERF 29/10/2026 : capture du 28/10 : 100 Ko/s de dechets pour ce HUD, qui tourne
    // a chaque image chez tous les joueurs non menottes : la trace recreait sa table d'entree et
    // sa table de resultat (et lisait EyePos 2 fois). Meme trace, tables reutilisees (output).
    local tPromptTr, tPromptRes = {}, {}
    tPromptTr.output = tPromptRes
    hook.Add( "HUDPaint", "Cuffs CuffedInteractPrompt", function()
        local ply = LocalPlayer()
        if ply:IsHandcuffed() then return end

        local w,h = (ScrW()/2), (ScrH()/2)
        local TextPos = h-40

        local vEye = ply:EyePos()
        tPromptTr.start, tPromptTr.endpos, tPromptTr.filter = vEye, vEye+(ply:GetAimVector()*100), ply
        tPromptRes.Hit, tPromptRes.Entity = nil, nil // jamais le resultat d'une trace precedente
        local tr = util.TraceLine( tPromptTr )
        if tr.Hit then
            if CurTime()>NextCuffsTableUpdate then
                UpdateCuffsTable()
                NextCuffsTableUpdate = CurTime()+5
            end
            
            for _,v in pairs(CuffsTable) do
                if IsValid(v) and v:GetKidnapper()==ply and v:GetRopeLength()>0 then
                    local actionStr = (IsValid(tr.Entity) and tr.Entity:IsPlayer()) and CUFFS_RESTRAINTS.Binds.Tie.ActionStringAlt or CUFFS_RESTRAINTS.Binds.Tie.ActionString
                    local str = string.format(actionStr,
                        (input.LookupBinding(CUFFS_RESTRAINTS.Binds.Tie.KeyBind) or CUFFS_RESTRAINTS.Binds.Tie.FallbackBindString):upper(),
                        (input.LookupBinding(CUFFS_RESTRAINTS.Binds.Gag.KeyBind) or CUFFS_RESTRAINTS.Binds.Gag.FallbackBindString):upper()
                    )
                    draw.SimpleText(str, "HandcuffsText", w+1, TextPos+1, Col.TextShadow, TEXT_ALIGN_CENTER)
                    draw.SimpleText(str, "HandcuffsText", w, TextPos, Col.Text, TEXT_ALIGN_CENTER)
                    TextPos = TextPos-30
                    
                    break
                end
            end
        end
        
        // Reutilise le trace deja effectue plus haut (meme start/endpos/filter)
        // au lieu d'appeler GetTrace() qui referait une util.TraceLine identique.
        local cuff
        if IsValid(tr.Entity) and tr.Entity:IsPlayer() then
            local cuffed, wep = tr.Entity:IsHandcuffed()
            if cuffed then cuff = wep end
        end
        if not IsValid(cuff) then
            return
        end
        
        
        surface.SetDrawColor( Col.BoxOutline )
        surface.DrawOutlinedRect( w-101, TextPos-1, 202, 22 )
        surface.SetDrawColor( Col.BoxBackground )
        surface.DrawRect( w-100, TextPos, 200, 20 )
        
        render.SetScissorRect( w-100, TextPos, (w-100)+((cuff:GetCuffBroken()/100)*200), TextPos+20, true )
            surface.SetDrawColor( Col.BoxRight )
            surface.DrawRect( w-100,TextPos, 200,20 )
            
            surface.SetMaterial( matGrad )
            surface.SetDrawColor( Col.BoxLeft )
            surface.DrawTexturedRect( w-100,TextPos, 200,20 )
        render.SetScissorRect( 0,0,0,0, false )
        TextPos = TextPos-25
        
        if IsValid(cuff:GetFriendBreaking()) then
            if cuff:GetFriendBreaking()==ply then
                draw.SimpleText(CUFFS_RESTRAINTS.Strings.Kidnapper.ReleaseInProgress, "HandcuffsText", w+1, TextPos+1, Col.TextShadow, TEXT_ALIGN_CENTER)
                draw.SimpleText(CUFFS_RESTRAINTS.Strings.Kidnapper.ReleaseInProgress, "HandcuffsText", w, TextPos, Col.Text, TEXT_ALIGN_CENTER)
                TextPos = TextPos-20
            end
        else
            local str = string.format(CUFFS_RESTRAINTS.Binds.Release.ActionString,
                    (input.LookupBinding(CUFFS_RESTRAINTS.Binds.Release.KeyBind) or CUFFS_RESTRAINTS.Binds.Release.FallbackBindString):upper())
            draw.SimpleText(str, "HandcuffsText", w+1, TextPos+1, Col.TextShadow, TEXT_ALIGN_CENTER)
            draw.SimpleText(str, "HandcuffsText", w, TextPos, Col.Text, TEXT_ALIGN_CENTER)
            TextPos = TextPos-20
        end
        
        if cuff:GetRopeLength()>0 then
            local dragBindName = (input.LookupBinding(CUFFS_RESTRAINTS.Binds.Drag.KeyBind) or CUFFS_RESTRAINTS.Binds.Drag.FallbackBindString):upper()
            if IsValid(cuff:GetKidnapper()) then
                if cuff:GetKidnapper()==ply then
                    local str = string.format(CUFFS_RESTRAINTS.Binds.Drag.ActionStringAlt, dragBindName)
                    draw.SimpleText(str, "HandcuffsText", w+1, TextPos+1, Col.TextShadow, TEXT_ALIGN_CENTER)
                    draw.SimpleText(str, "HandcuffsText", w, TextPos, Col.Text, TEXT_ALIGN_CENTER)
                    TextPos = TextPos-20
                end
            else
                local str = string.format(CUFFS_RESTRAINTS.Binds.Drag.ActionString, dragBindName)
                draw.SimpleText(str, "HandcuffsText", w+1, TextPos+1, Col.TextShadow, TEXT_ALIGN_CENTER)
                draw.SimpleText(str, "HandcuffsText", w, TextPos, Col.Text, TEXT_ALIGN_CENTER)
                TextPos = TextPos-20
            end
        end
        
        if cuff:GetCanBlind() then
            local actionStr = cuff:GetIsBlind() and CUFFS_RESTRAINTS.Binds.Blind.ActionStringAlt or CUFFS_RESTRAINTS.Binds.Blind.ActionString
            local str = string.format(actionStr,
                    (input.LookupBinding(CUFFS_RESTRAINTS.Binds.Blind.KeyBind) or CUFFS_RESTRAINTS.Binds.Blind.FallbackBindString):upper())
            draw.SimpleText(str, "HandcuffsText", w+1, TextPos+1, Col.TextShadow, TEXT_ALIGN_CENTER)
            draw.SimpleText(str, "HandcuffsText", w, TextPos, Col.Text, TEXT_ALIGN_CENTER)
            TextPos = TextPos-20
        end
        
        if cuff:GetCanGag() then
            local actionStr = cuff:GetIsGagged() and CUFFS_RESTRAINTS.Binds.Gag.ActionStringAlt or CUFFS_RESTRAINTS.Binds.Gag.ActionString
            local str = string.format(actionStr,
                    (input.LookupBinding(CUFFS_RESTRAINTS.Binds.Gag.KeyBind) or CUFFS_RESTRAINTS.Binds.Gag.FallbackBindString):upper())
            draw.SimpleText(str, "HandcuffsText", w+1, TextPos+1, Col.TextShadow, TEXT_ALIGN_CENTER)
            draw.SimpleText(str, "HandcuffsText", w, TextPos, Col.Text, TEXT_ALIGN_CENTER)
            TextPos = TextPos-20
        end
    end)
    
    //
    // Bind hooks
    hook.Add("PlayerBindPress", "Cuffs CuffedInteract", function(ply, bind, pressed)
        if ply~=LocalPlayer() then return end
        
        if bind:lower()==CUFFS_RESTRAINTS.Binds.Gag.KeyBind:lower() and pressed then
            if ply:KeyDown(CUFFS_RESTRAINTS.Binds.Tie.KeyEnum) then
                local isDragging = false
                for _,c in pairs(ents.FindByClass("weapon_handcuffed")) do
                    if c.GetRopeLength and c.GetKidnapper and c:GetRopeLength()>0 and c:GetKidnapper()==ply then
                        isDragging=true
                        break
                    end
                end
                if isDragging then
                    net.Start("Cuffs_TiePlayers") net.SendToServer()
                    return true
                end
            end
            local tr,cuffs = GetTrace( ply )
            if tr and cuffs:GetCanGag() then
                local wep = ply:GetActiveWeapon()
                if not (IsValid(wep) and (wep.IsDarkRPArrestStick or wep.IsDarkRPUnarrestStick)) then
                    net.Start( "Cuffs_GagPlayer" )
                        net.WriteEntity( tr.Entity )
                        net.WriteBit( not cuffs:GetIsGagged() )
                    net.SendToServer()
                    return true
                end
            end
        elseif bind:lower()==CUFFS_RESTRAINTS.Binds.Blind.KeyBind:lower() and pressed then
            local tr,cuffs = GetTrace( ply )
            if tr and cuffs:GetCanBlind() then
                net.Start( "Cuffs_BlindPlayer" )
                    net.WriteEntity( tr.Entity )
                    net.WriteBit( not cuffs:GetIsBlind() )
                net.SendToServer()
                return true
            end
        elseif bind:lower()==CUFFS_RESTRAINTS.Binds.Drag.KeyBind:lower() and pressed then
            local tr,cuffs = GetTrace( ply )
            if tr and cuffs:GetRopeLength()>0 then
                net.Start( "Cuffs_DragPlayer" )
                    net.WriteEntity( tr.Entity )
                    net.WriteBit( LocalPlayer()~=cuffs:GetKidnapper() )
                net.SendToServer()
                return true
            end
        elseif bind:lower()==CUFFS_RESTRAINTS.Binds.Release.KeyBind:lower() and pressed then
            local tr,cuffs = GetTrace( ply )
            if tr then
                net.Start( "Cuffs_FreePlayer" )
                    net.WriteEntity( tr.Entity )
                net.SendToServer()
                return true
            else
                local tr = util.TraceLine( {start=ply:EyePos(), endpos=ply:EyePos()+(ply:GetAimVector()*100), filter=ply} )
                if IsValid(tr.Entity) and tr.Entity:GetNWBool("Cuffs_TieHook") then
                    net.Start("Cuffs_UntiePlayers") net.SendToServer()
                end
            end
        end
    end)
    
    //
    // Auto-demenottage staff : appui sur la touche dediee.
    hook.Add( "PlayerButtonDown", "Cuffs StaffSelfUncuff", function( ply, key )
        if ply~=LocalPlayer() then return end
        if key~=CUFFS_RESTRAINTS.StaffUncuffKey then return end
        if not ply:IsHandcuffed() then return end
        if not CUFFS_RESTRAINTS.CanStaffUncuff( ply ) then return end // Le serveur reverifie

        net.Start( "Cuffs_SelfUncuff" )
        net.SendToServer()
    end)

    //
    // Render
    local DragBone = "ValveBiped.Bip01_R_Hand"
    local LeashBone = "ValveBiped.Bip01_Neck1"
    local LeashAltBone = "Neck"
    local LeashHolder = "ValveBiped.Bip01_R_Hand"
    local DefaultRope = Material("cable/rope")
    // [OPTIM] FindByClass scannait toutes les entites 2x par frame meme sans
    // aucun menotte (~0.18 ms/frame mesures). Cache rafraichi 2x/s : cout nul
    // quand personne n'est menotte, corde affichee en 0.5s max sinon.
    local cuffCache, cuffCacheExpire = {}, 0
    // SUNSET PERF 29/10/2026 : registre des menottes (weapon_handcuffed) connues du client,
    // tenu a jour a leur creation : DrawGag s'arrete tout de suite quand il n'y en a aucune.
    local tMenottes = {}
    for _, e in ipairs( ents.FindByClass( "weapon_handcuffed" ) ) do tMenottes[e] = true end
    hook.Add( "OnEntityCreated", "Cuffs RegistreMenottes", function( ent )
        if ent:GetClass() == "weapon_handcuffed" then tMenottes[ent] = true end
    end)
    hook.Add( "PostDrawOpaqueRenderables", "Cuffs DragRope", function()
        local now = RealTime()
        if now >= cuffCacheExpire then
            cuffCacheExpire = now + 0.5
            cuffCache = ents.FindByClass( "weapon_handcuffed" )
            for i=1,#cuffCache do tMenottes[cuffCache[i]] = true end // filet de securite
        end
        if #cuffCache == 0 then return end

        local allCuffs = cuffCache
        for i=1,#allCuffs do
            local cuff = allCuffs[i]
            if not (IsValid(cuff) and IsValid(cuff.Owner) and cuff.GetRopeLength and cuff:GetRopeLength()>0 and cuff.GetKidnapper and IsValid(cuff:GetKidnapper())) then continue end
            
            local kidnapper = cuff:GetKidnapper()
            local kidPos = (kidnapper:IsPlayer() and kidnapper:GetPos() + Vector(0,0,37)) or kidnapper:GetPos()
            
            local pos = cuff.Owner:GetPos()
            if cuff:GetIsLeash() then
                local bone = cuff.Owner:LookupBone( LeashBone )
                if not bone then
                    bone = cuff.Owner:LookupBone( LeashAltBone )
                end
                if bone then
                    pos = cuff.Owner:GetBonePosition( bone )
                    if (pos.x==0 and pos.y==0 and pos.z==0) then pos = cuff.Owner:GetPos() end
                end
                
                if kidnapper~=LocalPlayer() or (hook.Call("ShouldDrawLocalPlayer", GAMEMODE, LocalPlayer())) then // Looks weird first-person
                    local lBone = kidnapper:LookupBone(LeashHolder)
                    if lBone then
                        local newPos = kidnapper:GetBonePosition( lBone )
                        if newPos and (newPos.x~=0 and newPos.y~=0 and newPos.z~=0) then
                            kidPos = newPos
                        end
                    end
                end
            else
                local bone = cuff.Owner:LookupBone( DragBone )
                if bone then
                    pos = cuff.Owner:GetBonePosition( bone )
                    if (pos.x==0 and pos.y==0 and pos.z==0) then pos = cuff.Owner:GetPos() end
                end
            end
            
            if not cuff.RopeMat then cuff.RopeMat = DefaultRope end
            render.SetMaterial( cuff.RopeMat )
            render.DrawBeam( kidPos, pos, 0.7, 0, 5, Col.Rope )
            render.DrawBeam( pos, kidPos, -0.7, 0, 5, Col.Rope )
        end
    end)
    
    local HeadBone = "ValveBiped.Bip01_Head1"
    local RenderPos = {
        Blind = {Vector(3.5,3,2.6), Vector(3.8,4.8,0), Vector(3.5,3,-2.8), Vector(2.4,-2,-3.8), Vector(1.5,-4.5,0), Vector(2.4,-2,3.8)},
        Gag = {Vector(1.0,4.2,2), Vector(1.0,5.5,-0.1), Vector(1.0,4.5,-2), Vector(0,0,-3.4), Vector(-0.8,-3,0), Vector(0,0,3.4)},
    }
    local function menottesConnues()
        for e in pairs( tMenottes ) do
            if IsValid( e ) then return true end
            tMenottes[e] = nil // menottes supprimees : on les oublie
        end
        return false
    end
    hook.Add( "PostPlayerDraw", "Cuffs DrawGag", function( ply )
        // SUNSET PERF 29/10/2026 : capture du 28/10 : 0,032 ms par image (66 159 appels, un par
        // joueur dessine) pour un GetWeapon par joueur, alors que presque personne n'est menotte.
        // IsHandcuffed ne peut etre vrai que si des menottes existent cote client.
        if not menottesConnues() then return end
        if not IsValid(ply) then return end
        
        local cuffed, cuff = ply:IsHandcuffed()
        if not (cuffed and IsValid(cuff)) then return end
        
        render.SetMaterial( DefaultRope )
        if cuff:GetIsBlind() then
            local pos,ang
            local bone = cuff.Owner:LookupBone( HeadBone )
            if bone then
                pos, ang = cuff.Owner:GetBonePosition( bone )
            end
            if pos and ang then
                local firstpos = pos + (ang:Forward()*RenderPos.Blind[1].x) + (ang:Right()*RenderPos.Blind[1].y) + (ang:Up()*RenderPos.Blind[1].z)
                local lastpos = firstpos
                for i=2,#RenderPos.Blind do
                    local newPos = pos + (ang:Forward()*RenderPos.Blind[i].x) + (ang:Right()*RenderPos.Blind[i].y) + (ang:Up()*RenderPos.Blind[i].z)
                    render.DrawBeam( newPos, lastpos, 1.5, 0, 1, Col.Rope )
                    lastpos = newPos
                end
                render.DrawBeam( lastpos, firstpos, 1.5, 0, 1, Col.Rope )
            end
        end
        if cuff:GetIsGagged() then
            local pos,ang
            local bone = cuff.Owner:LookupBone( HeadBone )
            if bone then
                pos, ang = cuff.Owner:GetBonePosition( bone )
            end
            if pos and ang then
                local firstpos = pos + (ang:Forward()*RenderPos.Gag[1].x) + (ang:Right()*RenderPos.Gag[1].y) + (ang:Up()*RenderPos.Gag[1].z)
                local lastpos = firstpos
                for i=2,#RenderPos.Gag do
                    local newPos = pos + (ang:Forward()*RenderPos.Gag[i].x) + (ang:Right()*RenderPos.Gag[i].y) + (ang:Up()*RenderPos.Gag[i].z)
                    render.DrawBeam( newPos, lastpos, 1.5, 0, 1, Col.Rope )
                    lastpos = newPos
                end
                render.DrawBeam( lastpos, firstpos, 1.5, 0, 1, Col.Rope )
            end
        end
    end)
end

hook.Add( "PlayerSwitchWeapon", "Cuffs PreventWeaponSwitch", function( ply, oldWep )
    if IsValid(oldWep) and oldWep.IsHandcuffs then
        if not (oldWep.GetIsLeash and oldWep:GetIsLeash()) then return true end
    end
end)

