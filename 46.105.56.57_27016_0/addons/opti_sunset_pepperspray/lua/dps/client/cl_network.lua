-- oink.industries
-- lua source: addons/opti_sunset_pepperspray/lua/dps/client/cl_network.lua
-- When a player use the pepperspray
net.Receive("DPS:ActionsSWEP", function()

    local iAction = net.ReadUInt(8)
    if iAction == 1 then
        
        local eWeapon = net.ReadEntity()
		if IsValid(eWeapon) and eWeapon:GetClass()== "dps_weapon" then
			eWeapon.SmokeTimer = CurTime() - 5
			eWeapon:EffectThinkSmoke()
		end	

    elseif iAction == 2 then

        local pTarget = net.ReadEntity()
        if not IsValid(pTarget) then return end

        pTarget:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_RANGE_FRENZY, true)		
		
		if pTarget == LocalPlayer() then

			LocalPlayer().bStunShit = false
			LocalPlayer().iSens = LocalPlayer().iSens or 0
			LocalPlayer().iRelation = math.Clamp((LocalPlayer().iRelation or 0) + 330.33,0,1)
			LocalPlayer().iAlpha = math.Clamp( (LocalPlayer().iAlpha or 0)+333,0,100)
			LocalPlayer().iBloom = 0

			timer.Create('DPS:ScreenGood', 3, 1, DPS.MakeScreenNice)

		end
			
		timer.Create('ShittyFuckFuckStun2gavno',0.33,3,function()
            if not IsValid(pTarget) then return end
			pTarget:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD, ACT_GMOD_GESTURE_RANGE_FRENZY, true)		
		end)
        
		timer.Create('ShittyFuckFuckStun3gavno',1,1,function()
			if not IsValid(pTarget) then return end
			pTarget:AnimRestartGesture(GESTURE_SLOT_ATTACK_AND_RELOAD,ACT_HL2MP_WALK_ZOMBIE_01, true)	
		end)

    end

end)
