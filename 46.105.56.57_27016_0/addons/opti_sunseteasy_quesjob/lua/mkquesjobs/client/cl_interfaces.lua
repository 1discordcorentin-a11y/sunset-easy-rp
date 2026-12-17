-- oink.industries
-- lua source: addons/opti_sunseteasy_quesjob/lua/mkquesjobs/client/cl_interfaces.lua
-- Open the main menu
function MKQuesJobs:OpenMainMenu(sTestName, iStageQuestion, bNoAnim)

    if not isstring(sTestName) then return end
    if IsValid(self.vMainMenu) then self.vMainMenu:Remove() end

    iStageQuestion = iStageQuestion or 1
    bNoAnim = bNoAnim or false

    local tConfigTest = MKQuesJobs.Config.JobsQuiz[sTestName]
    local tQuesConfig = tConfigTest.tQuesConfig
    local tCurrentQues = tQuesConfig[iStageQuestion]
    local tQuesAnswers = tCurrentQues.tAnswers

    -- iSelectCount = nombre de réponses sélectionnables (envoyé par le serveur, ne
    -- révèle pas lesquelles sont correctes). Remplace l'ancien comptage des "true".
    local iTotalAnswers = tCurrentQues.iSelectCount or 1

    -- OPTIMISATION (O4) : polices et couleurs résolues UNE seule fois ici, puis
    -- réutilisées dans les Paint. Avant, MKQuesJobs:Font(...) était appelé à chaque
    -- frame (allocation de string via :format, voire Sunset:CreateFont à chaque frame).
    local fBold22 = MKQuesJobs:Font("Bold", 22)
    local fMedium22 = MKQuesJobs:Font("Medium", 22)

    local cWhite = color_white
    local cBg2 = MKQuesJobs:GetColor("blue_bg2")
    local cBg3 = MKQuesJobs:GetColor("blue_bg3")
    local cGreen2 = MKQuesJobs:GetColor("green_bg2")
    local cGreen4 = MKQuesJobs:GetColor("green_bg4")

    local sDescription = MKQuesJobs:AutoWrapText(("n°%i - %s"):format(iStageQuestion, tCurrentQues.sQuesTitle), RX(420), fBold22, 5)
    surface.SetFont(fBold22)
    local _, iTextHeight = surface.GetTextSize(sDescription)

    local vFrame = vgui.Create("Sunset:Frame")
    vFrame:SetSize(RX(600), RY(460 + (iTextHeight - RY(45))))
    vFrame:Center()
    vFrame:SetTitle("Test de connaissance")
    vFrame:MakePopup()
    vFrame:ShowCloseButton(true)

    vFrame:ActiveOpenAnim(not bNoAnim)
    vFrame:ActiveCloseAnim(true)

    self.vMainMenu = vFrame

    local vQuesPanel = vgui.Create("DPanel", vFrame)
    vQuesPanel:Dock(TOP)
    vQuesPanel:DockMargin(RX(15), RY(15), RX(15), 0)
    vQuesPanel:SetTall(iTextHeight + RY(35))
    function vQuesPanel:Paint(w, h)

        draw.RoundedBox(4, 0, 0, w, h, cBg2)
        draw.DrawText(sDescription, fBold22, RX(15), RY(15), cWhite, 0, 1)

    end

    local vScrollPanel = vgui.Create("DScrollPanel", vFrame)
    vScrollPanel:Dock(FILL)
    vScrollPanel:DockMargin(RX(15), RY(15), RX(15), RY(15))
    vScrollPanel:GetVBar():SetWide(0)

    local tSelectedAnswers = {}
    for iAnswerCount, sAnswerText in ipairs(tQuesAnswers) do

        local sQuesText = MKQuesJobs:AutoWrapText(("#%i - %s"):format(iAnswerCount, sAnswerText), RX(450), fMedium22, 5)

        surface.SetFont(fMedium22)
        local _, iQuesHeight = surface.GetTextSize(sQuesText)

        local vAnswerButton = vgui.Create("DButton", vScrollPanel)
        vAnswerButton:Dock(TOP)
        vAnswerButton:DockMargin(0, 0, 0, RY(8))
        vAnswerButton:SetTall(RY(25) + iQuesHeight)
        vAnswerButton:SetText("")
        vAnswerButton.iCountAnswer = iAnswerCount
        function vAnswerButton:Paint(w, h)

            local bIsSelected = (tSelectedAnswers[sAnswerText] or false)

            draw.RoundedBox(4, 0, 0, w, h, (bIsSelected and cBg3 or cBg2))
            draw.DrawText(sQuesText, ((self:IsHovered() or bIsSelected) and fBold22 or fMedium22), RX(15), RY(12), cWhite, 0, 1)

        end
        function vAnswerButton:DoClick()

            if tSelectedAnswers[sAnswerText] then
                tSelectedAnswers[sAnswerText] = nil
            else
                if table.Count(tSelectedAnswers) >= iTotalAnswers then return end
                tSelectedAnswers[sAnswerText] = true
            end

        end

    end

    local vConfirmButton = vgui.Create("DButton", vFrame)
    vConfirmButton:Dock(BOTTOM)
    vConfirmButton:DockMargin(RX(15), 0, RX(15), RY(15))
    vConfirmButton:SetTall(RY(40))
    vConfirmButton:SetText("")
    function vConfirmButton:Paint(w, h)

        draw.RoundedBox(4, 0, 0, w, h, (self:IsHovered() and cGreen4 or cGreen2))
        draw.SimpleText((#tQuesConfig == iStageQuestion and "Valider la réponse et finir le test" or ("Question suivante (%i/%i)"):format(iStageQuestion, #tQuesConfig)), fBold22, w/2, h/2, cWhite, 1, 1)

    end
    function vConfirmButton:DoClick()

        if table.Count(tSelectedAnswers) == 0 then
            return notification.AddLegacy("Vous devez sélectionner au moins une réponse.", 1, 5)
        end

        net.Start("MKQuesJobs:ActionsMenu")
            net.WriteUInt((#tQuesConfig == iStageQuestion and 2 or 1), 8)
            net.WriteString(sTestName)
            net.WriteUInt(iStageQuestion, 8)
            net.WriteUInt(table.Count(tSelectedAnswers), 8)
            for sAnswerText, bResult in pairs(tSelectedAnswers) do
                net.WriteString(sAnswerText)
            end

        net.SendToServer()

    end

end

