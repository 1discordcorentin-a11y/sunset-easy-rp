-- oink.industries
-- lua source: addons/opti_sunseteasy_quesjob/lua/mkquesjobs/shared/sh_functions.lua
-- Get a const from the table MKQuesJobs.Constants
function MKQuesJobs:GetConst(sCategoryName, sValueName)

    if not isstring(sCategoryName) then
        return false, error("sCategoryName is not valid string")
    end

    if not isstring(sValueName) then
        return false, error("sValueName is not valid string")
    end

    if not MKQuesJobs.Constants[sCategoryName] then
        return false, error("MKQuesJobs.Constants[sCategory] is not a valid category")
    end

    return MKQuesJobs.Constants[sCategoryName][sValueName]

end

-- Get a util used from the table MKQuesJobs.Utils
function MKQuesJobs:GetUtility(sUtilName)

    if not isstring(sUtilName) then
        return false, error("sUtilName is not valid string")
    end

    return MKQuesJobs:GetConst("xUtils", sUtilName)

end

-- Get a Material from the table MKQuesJobs.Constants
function MKQuesJobs:GetMaterial(sMaterialName)

    if not isstring(sMaterialName) then
        return false, error("sMaterialName is not valid string")
    end

    return MKQuesJobs.Constants["mMaterials"][sMaterialName or "cloak"]

end

-- Get a color from the table MKQuesJobs.Constants
function MKQuesJobs:GetColor(sColorName)

    if not isstring(sColorName) then
        return false, error("sColorName is not valid string")
    end

    return MKQuesJobs.Constants["cColors"][sColorName]

end

-- Find a job by his test name
function MKQuesJobs:FindTestByJobname(sJobName)

    if not isstring(sJobName) then
        return false, error("sJobName is not valid string")
    end

    -- OPTIMISATION (O3) : la table est déjà indexée par nom de job, accès direct O(1)
    -- au lieu de parcourir toute la table à chaque appel.
    return MKQuesJobs.Config.JobsNeedTest[sJobName] or false

end

-- Find a job ID by his name
function MKQuesJobs:FindJobIdByName(sJobName)

    if not isstring(sJobName) then
        return false, error("sJobName is not valid string")
    end

    for iJobId, tJobData in pairs(RPExtraTeams) do
        if tJobData.name == sJobName then return iJobId end
    end

    return false

end
