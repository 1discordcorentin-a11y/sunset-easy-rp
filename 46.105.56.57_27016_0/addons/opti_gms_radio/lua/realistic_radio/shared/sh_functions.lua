-- oink.industries
-- lua source: addons/opti_gms_radio/lua/realistic_radio/shared/sh_functions.lua
/*
    Addon id: 2bab5356-b4ae-4c4d-acb8-e199f204bd54
    Version: v1.3.8 (stable)
*/

--[[ Make sure sentence exist and also langage exist]]
function Realistic_Radio.GetSentence(string)
    local result = "Lang Problem"
    local sentence = istable(Realistic_Radio.Language[Realistic_Radio.Lang]) and Realistic_Radio.Language[Realistic_Radio.Lang][string] or "Lang Problem"
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 2160fe924f4748913cf5317785d7cd5562f6c181b614e41857fcbf9c8c03fdde
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 3638529714206fd31e200ece9c1de1801c0b5820211321d71fe94ae938b9f28a
                                                                                                                                                                                                                                                                                                                                                                                                                                                       -- 76561197987428962

    if istable(Realistic_Radio.Language[Realistic_Radio.Lang]) and isstring(sentence) then
        result = sentence
    elseif istable(Realistic_Radio.Language["en"]) and isstring(Realistic_Radio.Language["en"][sentence]) then
        result = Realistic_Radio.Language["en"][sentence]
    end
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 2160fe924f4748913cf5317785d7cd5562f6c181b614e41857fcbf9c8c03fdde */
                                                                                                                                                                                                                                                                                                                                                                                                                                                       /* 76561197987428962 */

    return result
end

