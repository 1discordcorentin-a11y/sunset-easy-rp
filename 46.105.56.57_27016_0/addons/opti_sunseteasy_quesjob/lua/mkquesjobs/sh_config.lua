-- oink.industries
-- lua source: addons/opti_sunseteasy_quesjob/lua/mkquesjobs/sh_config.lua
-- Time to wait before the player can retake the test (quiz) after FAILING it
MKQuesJobs.Config.RetakeTestTime = 30 * 60 -- 30 minutes

-- Note : une fois le test RÉUSSI, l'accès au métier est définitif (pas de durée de
-- validité). Le joueur n'a donc jamais besoin de repasser un test déjà validé.

-- Jobs who need to be taken a test (detect by category)
MKQuesJobs.Config.JobsNeedTest = {
    ["Policier"] = "police_quiz"
}

-- Questions for the quiz (test)
-- SECURITE : ce fichier est envoyé aux clients (AddCSLuaFile). Il ne contient donc
-- QUE le texte des questions/réponses, jamais quelle réponse est correcte.
-- Les bonnes réponses sont définies côté serveur uniquement dans server/sv_answers.lua.
-- "iSelectCount" = nombre de réponses à sélectionner (info d'UI, ne révèle pas lesquelles).
MKQuesJobs.Config.JobsQuiz = {

    ["police_quiz"] = {
        tQuesConfig = { -- List of questions available for the quiz

            {
                sQuesTitle = "Une personne est armée d'une AK47 mais ne représente aucun danger que faites vous dans cette situation ?",
                iSelectCount = 1,
                tAnswers = {
                    "Je lui tire dessus, car il représente une menace",
                    "Je lui demande de ranger son arme calmement",
                    "Je l'écrase avec mon véhicule",
                    "J'essaie de le neutraliser sans aucune sommation",
                },
            },
            {
                sQuesTitle = "Que faites-vous si vous assistez à un comportement suspect dans un lieu public ?",
                iSelectCount = 1,
                tAnswers = {
                    "Je l'ignore, cela ne me concerne pas",
                    "Je l'observe discrètement et informe mes collègues",
                    "Je l'interpelle immédiatement sans précaution",
                    "Je quitte la zone pour éviter tout problème",
                },
            },
            {
                sQuesTitle = "Vous recevez un appel signalant un véhicule volé, que faites-vous ?",
                iSelectCount = 1,
                tAnswers = {
                    "Je me rends sur place et demande des informations aux témoins",
                    "Je m'approche du véhicule sans appeler de renforts",
                    "Je ne fais rien, car ce n'est pas urgent",
                    "Je bloque toutes les routes sans enquête préalable",
                },
            },
            {
                sQuesTitle = "Vous êtes témoin d'une altercation entre deux personnes en pleine rue, comment réagissez-vous ?",
                iSelectCount = 1,
                tAnswers = {
                    "J'interviens calmement pour séparer les individus",
                    "Je les laisse se battre, ce n'est pas mon problème",
                    "Je demande à des passants de gérer la situation",
                    "Je sors mon arme pour les intimider",
                },
            },
            {
                sQuesTitle = "Vous êtes les premiers arrivé sur les lieux d'un braquage de banque que faites vous dans cette situation ?",
                iSelectCount = 1,
                tAnswers = {
                    "Je vais directement négocier avec les preneurs d'otages",
                    "Je fais le périmètre de sécurité et j'appelle mes collègues",
                    "J'interviens directement pour neutraliser les individus",
                    "Je fais comme si je n'avais rien vu",
                },
            },
            {
                sQuesTitle = "Quel type d'arme avez-vous le droit d'utiliser en tant que policier ?",
                iSelectCount = 1,
                tAnswers = {
                    "Toutes les armes",
                    "Seules les armes mises à ma disposition",
                    "Mes armes personnelles",
                    "Les armes du vendeur d'arme",
                },
            },
            {
                sQuesTitle = "Vous entendez des bruits suspects dans un appartement comment réagissez vous ?",
                iSelectCount = 1,
                tAnswers = {
                    "Je fais un mandat",
                    "Je rentre avec mes collègues",
                    "Je toque à la porte et demande si tout va bien",
                    "Je place un périmètre de sécurité",
                },
            },
            {
                sQuesTitle = "Un suspect vous propose de l'argent pour éviter une sanction comment réagissez vous ?",
                iSelectCount = 1,
                tAnswers = {
                    "J'accepte immédiatement",
                    "C'est totalement interdit, je refuse",
                    "Je prends l'argent et lui met une sanction",
                    "Je le tue",
                },
            },
            {
                sQuesTitle = "Dans quel cas pouvez-vous utiliser votre radio vocale ?",
                iSelectCount = 1,
                tAnswers = {
                    "Pour raconter ma vie",
                    "Pour chanter",
                    "Pour peter",
                    "Pour des informations importantes",
                },
            },
            {
                sQuesTitle = "Vous êtes face à deux individus armés possédant un otage que faites vous ?",
                iSelectCount = 1,
                tAnswers = {
                    "Je dialogue, j'appelle les collègues et je sécurise le périmètre",
                    "Je les laisse partir",
                    "Je tire sur les individus dès que j'en ai l'occasion",
                    "Je ne sais pas",
                },
            },

        },
        iPourcentToPass = 70 -- Pourcent to pass the test (like for 70%, 14/20)
    }

}

