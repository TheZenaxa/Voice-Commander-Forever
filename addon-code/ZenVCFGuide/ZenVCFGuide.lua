-- ZenVCFGuide: a short in-game guide to VCF and VCFI (Voice Commander Forever), by TheZenaxa. Copyright (c) TheZenaxa, all rights reserved.
-- It only shows text. It saves nothing, sends nothing, changes nothing in the game and needs nothing else. Type /vcfguide (or /vcfhelp).
-- The programs it describes are a separate free download, found on this add-on's CurseForge page; no web address is shown in the game.
-- Its code is plain and fully visible, as Blizzard's add-on policy asks.

local NAME = "ZenVCFGuide"

local L = {}

L.enUS = {
    title = "VCF Guide",
    prev = "Back", next = "Next", close = "Close",
    page = "Page %d of %d",
    pages = {
        { "What VCF is",
          "VCF (Voice Commander Forever) and VCFI (the international edition) are free programs for Windows that listen to your voice and press the game's keys for you.\n\nVCF listens in English. VCFI listens in French, German, Spanish, Chinese and Japanese too.\n\nThis guide is a short reminder inside the game. The programs themselves are a separate download: get them from this add-on's CurseForge page." },
        { "First steps",
          "1. Install the program and run its set-up. It walks you through everything.\n\n2. Start the game and log in to your character.\n\n3. RELOAD your character (type /reload) so the program can see it. The program can do the reloads for you.\n\n4. Turn the microphone on in the program's MIC IS box, then say your wake phrase. It starts as \"voice on\".\n\n5. Say a spell name or a command." },
        { "Commands worth trying",
          "\"start move\": an outline goes onto the first thing in an open window (a vendor, your bags, mail, the quest log). Then \"move down\", \"select\", and \"stop move\" when you are done.\n\n\"go to\": a lighted path to a bank, an inn, a trainer or a person.\n\n\"read quest\": the quest is read aloud.\n\n\"friend\" and \"foe\": target the nearest friend or enemy. \"loot\" loots.\n\n\"voice off\": puts it to sleep." },
        { "If it does not answer",
          "The MIC IS box says ASLEEP: say your wake phrase.\n\nNothing happens in the game: click on the game window so it is in front.\n\nYou learned a new spell: reload twice, so it gets its key.\n\nNo voice command works: tick the VCF (or VCFI) Helper in the game's AddOns list on the character screen.\n\nThe program's FAQ has much more: click FAQ on the MIC IS box." },
    },
    statusTitle = "What this game has right now",
    helperLoaded = "%s is loaded (version %s).",
    helperMissing = "%s is not loaded.",
    nothing = "Neither the VCF Helper nor the VCFI Helper is loaded, so voice commands will not work yet. If you have the program, tick its Helper in the AddOns list and reload. If you do not, it is a free download: see this add-on's CurseForge page.",
    something = "A helper is loaded. Make sure the program's MIC IS box is running and the microphone is on.",
}

L.frFR = {
    title = "Guide VCF",
    prev = "Retour", next = "Suivant", close = "Fermer",
    page = "Page %d sur %d",
    pages = {
        { "Ce qu'est VCF",
          "VCF (Voice Commander Forever) et VCFI (l'édition internationale) sont des programmes gratuits pour Windows qui écoutent votre voix et appuient sur les touches du jeu à votre place.\n\nVCF écoute en anglais. VCFI écoute aussi en français, allemand, espagnol, chinois et japonais.\n\nCe guide est un court rappel dans le jeu. Les programmes eux-mêmes sont un téléchargement séparé : trouvez-les sur la page CurseForge de cet add-on." },
        { "Premiers pas",
          "1. Installez le programme et lancez sa configuration. Elle vous guide pas à pas.\n\n2. Lancez le jeu et connectez-vous à votre personnage.\n\n3. Rechargez votre personnage (tapez /reload) pour que le programme le voie. Le programme peut faire les rechargements pour vous.\n\n4. Activez le micro dans la fenêtre MIC IS du programme, puis dites votre phrase de réveil. Au départ, c'est \"voice on\".\n\n5. Dites le nom d'un sort ou une commande." },
        { "Commandes à essayer",
          "\"start move\" : un contour se place sur la première chose d'une fenêtre ouverte (un marchand, vos sacs, le courrier, le journal de quêtes). Puis \"move down\", \"select\", et \"stop move\" quand vous avez fini.\n\n\"go to\" : un chemin lumineux vers une banque, une auberge, un instructeur ou une personne.\n\n\"read quest\" : la quête est lue à voix haute.\n\n\"friend\" et \"foe\" : ciblent l'ami ou l'ennemi le plus proche. \"loot\" ramasse le butin.\n\n\"voice off\" : le met en veille." },
        { "S'il ne répond pas",
          "La fenêtre MIC IS indique ASLEEP : dites votre phrase de réveil.\n\nRien ne se passe dans le jeu : cliquez sur la fenêtre du jeu pour qu'elle soit au premier plan.\n\nVous avez appris un nouveau sort : rechargez deux fois, pour qu'il reçoive sa touche.\n\nAucune commande vocale ne marche : cochez le Helper de VCF (ou VCFI) dans la liste des add-ons du jeu, sur l'écran des personnages.\n\nLa FAQ du programme en dit beaucoup plus : cliquez sur FAQ dans la fenêtre MIC IS." },
    },
    statusTitle = "Ce que ce jeu a en ce moment",
    helperLoaded = "%s est chargé (version %s).",
    helperMissing = "%s n'est pas chargé.",
    nothing = "Ni le Helper de VCF ni celui de VCFI n'est chargé, donc les commandes vocales ne marcheront pas encore. Si vous avez le programme, cochez son Helper dans la liste des add-ons et rechargez. Sinon, c'est un téléchargement gratuit : voir la page CurseForge de cet add-on.",
    something = "Un helper est chargé. Vérifiez que la fenêtre MIC IS du programme est lancée et que le micro est activé.",
}

L.deDE = {
    title = "VCF-Anleitung",
    prev = "Zurück", next = "Weiter", close = "Schließen",
    page = "Seite %d von %d",
    pages = {
        { "Was VCF ist",
          "VCF (Voice Commander Forever) und VCFI (die internationale Ausgabe) sind kostenlose Programme für Windows, die auf deine Stimme hören und für dich die Tasten des Spiels drücken.\n\nVCF hört auf Englisch. VCFI hört auch auf Französisch, Deutsch, Spanisch, Chinesisch und Japanisch.\n\nDiese Anleitung ist eine kurze Erinnerung im Spiel. Die Programme selbst sind ein eigener Download: Du findest sie auf der CurseForge-Seite dieses Add-ons." },
        { "Erste Schritte",
          "1. Installiere das Programm und starte seine Einrichtung. Sie führt dich durch alles.\n\n2. Starte das Spiel und melde dich bei deinem Charakter an.\n\n3. Lade deinen Charakter neu (tippe /reload), damit das Programm ihn sehen kann. Das Programm kann die Neuladungen für dich machen.\n\n4. Schalte das Mikrofon im MIC-IS-Fenster des Programms ein und sag deine Weckphrase. Sie lautet zu Beginn \"voice on\".\n\n5. Sag einen Zaubernamen oder einen Befehl." },
        { "Befehle zum Ausprobieren",
          "\"start move\": Eine Umrandung setzt sich auf das erste Ding in einem offenen Fenster (ein Händler, deine Taschen, die Post, das Questlog). Dann \"move down\", \"select\" und \"stop move\", wenn du fertig bist.\n\n\"go to\": ein leuchtender Weg zu einer Bank, einem Gasthaus, einem Lehrer oder einer Person.\n\n\"read quest\": Die Quest wird vorgelesen.\n\n\"friend\" und \"foe\": visieren den nächsten Freund oder Feind an. \"loot\" plündert.\n\n\"voice off\": legt es schlafen." },
        { "Wenn es nicht antwortet",
          "Das MIC-IS-Fenster zeigt ASLEEP: Sag deine Weckphrase.\n\nIm Spiel passiert nichts: Klicke auf das Spielfenster, damit es im Vordergrund ist.\n\nDu hast einen neuen Zauber gelernt: Lade zweimal neu, damit er seine Taste bekommt.\n\nKein Sprachbefehl funktioniert: Hake den Helper von VCF (oder VCFI) in der Add-on-Liste des Spiels auf dem Charakterbildschirm an.\n\nDie FAQ des Programms hat viel mehr: Klicke im MIC-IS-Fenster auf FAQ." },
    },
    statusTitle = "Was dieses Spiel gerade hat",
    helperLoaded = "%s ist geladen (Version %s).",
    helperMissing = "%s ist nicht geladen.",
    nothing = "Weder der VCF-Helper noch der VCFI-Helper ist geladen, Sprachbefehle funktionieren also noch nicht. Wenn du das Programm hast, hake seinen Helper in der Add-on-Liste an und lade neu. Wenn nicht: Es ist ein kostenloser Download, siehe die CurseForge-Seite dieses Add-ons.",
    something = "Ein Helper ist geladen. Achte darauf, dass das MIC-IS-Fenster des Programms läuft und das Mikrofon an ist.",
}

L.esES = {
    title = "Guía de VCF",
    prev = "Atrás", next = "Siguiente", close = "Cerrar",
    page = "Página %d de %d",
    pages = {
        { "Qué es VCF",
          "VCF (Voice Commander Forever) y VCFI (la edición internacional) son programas gratuitos para Windows que escuchan tu voz y pulsan por ti las teclas del juego.\n\nVCF escucha en inglés. VCFI escucha también en francés, alemán, español, chino y japonés.\n\nEsta guía es un breve recordatorio dentro del juego. Los programas son una descarga aparte: encuéntralos en la página de CurseForge de este addon." },
        { "Primeros pasos",
          "1. Instala el programa y ejecuta su configuración. Te guía en todo.\n\n2. Inicia el juego y entra con tu personaje.\n\n3. Recarga tu personaje (escribe /reload) para que el programa lo vea. El programa puede hacer las recargas por ti.\n\n4. Activa el micrófono en la ventana MIC IS del programa y di tu frase de activación. Al principio es \"voice on\".\n\n5. Di el nombre de un hechizo o un comando." },
        { "Comandos para probar",
          "\"start move\": un contorno se coloca en la primera cosa de una ventana abierta (un vendedor, tus bolsas, el correo, el registro de misiones). Luego \"move down\", \"select\" y \"stop move\" al terminar.\n\n\"go to\": un camino iluminado a un banco, una posada, un instructor o una persona.\n\n\"read quest\": se lee la misión en voz alta.\n\n\"friend\" y \"foe\": fijan como objetivo al amigo o enemigo más cercano. \"loot\" saquea.\n\n\"voice off\": lo duerme." },
        { "Si no responde",
          "La ventana MIC IS dice ASLEEP: di tu frase de activación.\n\nNo pasa nada en el juego: haz clic en la ventana del juego para que esté al frente.\n\nAprendiste un hechizo nuevo: recarga dos veces, para que reciba su tecla.\n\nNingún comando de voz funciona: marca el Helper de VCF (o VCFI) en la lista de addons del juego, en la pantalla de personajes.\n\nLas FAQ del programa dicen mucho más: haz clic en FAQ en la ventana MIC IS." },
    },
    statusTitle = "Lo que tiene este juego ahora",
    helperLoaded = "%s está cargado (versión %s).",
    helperMissing = "%s no está cargado.",
    nothing = "No está cargado ni el Helper de VCF ni el de VCFI, así que los comandos de voz aún no funcionarán. Si tienes el programa, marca su Helper en la lista de addons y recarga. Si no, es una descarga gratuita: mira la página de CurseForge de este addon.",
    something = "Hay un helper cargado. Comprueba que la ventana MIC IS del programa está en marcha y que el micrófono está activado.",
}
L.esMX = L.esES

L.zhCN = {
    title = "VCF 指南",
    prev = "上一页", next = "下一页", close = "关闭",
    page = "第 %d 页，共 %d 页",
    pages = {
        { "VCF 是什么",
          "VCF（Voice Commander Forever）和 VCFI（国际版）是免费的 Windows 程序，它们会听你的声音，并替你按下游戏中的按键。\n\nVCF 听英语。VCFI 还能听法语、德语、西班牙语、中文和日语。\n\n本指南是游戏内的简短提示。程序本身需要单独下载：请到本插件的 CurseForge 页面获取。" },
        { "第一步",
          "1. 安装程序并运行它的设置向导，它会带你完成所有步骤。\n\n2. 启动游戏并登录你的角色。\n\n3. 重载你的角色（输入 /reload），让程序能看到它。程序可以替你完成重载。\n\n4. 在程序的 MIC IS 窗口中打开麦克风，然后说出你的唤醒词。它一开始是“voice on”。\n\n5. 说出法术名称或命令。" },
        { "值得一试的命令",
          "“start move”：一个轮廓框会落在打开窗口中的第一个东西上（商人、背包、邮件、任务日志）。然后说“move down”、“select”，完成后说“stop move”。\n\n“go to”：通往银行、旅店、训练师或某个人的发光路径。\n\n“read quest”：朗读任务。\n\n“friend”和“foe”：选中最近的朋友或敌人。“loot”拾取战利品。\n\n“voice off”：让它休眠。" },
        { "如果它没有反应",
          "MIC IS 窗口显示 ASLEEP：说出你的唤醒词。\n\n游戏里没有任何反应：点击游戏窗口，让它位于前台。\n\n你学了新法术：重载两次，让它获得按键。\n\n没有任何语音命令起作用：在角色选择界面的插件列表中勾选 VCF（或 VCFI）的 Helper。\n\n程序的常见问题里有更多内容：点击 MIC IS 窗口上的 FAQ。" },
    },
    statusTitle = "这个游戏目前的情况",
    helperLoaded = "%s 已加载（版本 %s）。",
    helperMissing = "%s 未加载。",
    nothing = "VCF Helper 和 VCFI Helper 都没有加载，所以语音命令暂时不会起作用。如果你已有程序，请在插件列表中勾选它的 Helper 并重载。如果还没有，它是免费下载的：请看本插件的 CurseForge 页面。",
    something = "已加载一个 helper。请确认程序的 MIC IS 窗口正在运行，并且麦克风已开启。",
}

L.zhTW = {
    title = "VCF 指南",
    prev = "上一頁", next = "下一頁", close = "關閉",
    page = "第 %d 頁，共 %d 頁",
    pages = {
        { "VCF 是什麼",
          "VCF（Voice Commander Forever）和 VCFI（國際版）是免費的 Windows 程式，它們會聽你的聲音，並替你按下遊戲中的按鍵。\n\nVCF 聽英語。VCFI 還能聽法語、德語、西班牙語、中文和日語。\n\n本指南是遊戲內的簡短提示。程式本身需要另外下載：請到本插件的 CurseForge 頁面取得。" },
        { "第一步",
          "1. 安裝程式並執行它的設定精靈，它會帶你完成所有步驟。\n\n2. 啟動遊戲並登入你的角色。\n\n3. 重載你的角色（輸入 /reload），讓程式能看到它。程式可以替你完成重載。\n\n4. 在程式的 MIC IS 視窗中開啟麥克風，然後說出你的喚醒詞。它一開始是「voice on」。\n\n5. 說出法術名稱或指令。" },
        { "值得一試的指令",
          "「start move」：一個輪廓框會落在開啟視窗中的第一個東西上（商人、背包、郵件、任務日誌）。然後說「move down」、「select」，完成後說「stop move」。\n\n「go to」：通往銀行、旅店、訓練師或某個人的發光路徑。\n\n「read quest」：朗讀任務。\n\n「friend」和「foe」：選取最近的朋友或敵人。「loot」拾取戰利品。\n\n「voice off」：讓它休眠。" },
        { "如果它沒有反應",
          "MIC IS 視窗顯示 ASLEEP：說出你的喚醒詞。\n\n遊戲裡沒有任何反應：點擊遊戲視窗，讓它位於前景。\n\n你學了新法術：重載兩次，讓它獲得按鍵。\n\n沒有任何語音指令起作用：在角色選擇畫面的插件清單中勾選 VCF（或 VCFI）的 Helper。\n\n程式的常見問題裡有更多內容：點擊 MIC IS 視窗上的 FAQ。" },
    },
    statusTitle = "這個遊戲目前的情況",
    helperLoaded = "%s 已載入（版本 %s）。",
    helperMissing = "%s 未載入。",
    nothing = "VCF Helper 和 VCFI Helper 都沒有載入，所以語音指令暫時不會起作用。如果你已有程式，請在插件清單中勾選它的 Helper 並重載。如果還沒有，它是免費下載的：請看本插件的 CurseForge 頁面。",
    something = "已載入一個 helper。請確認程式的 MIC IS 視窗正在執行，並且麥克風已開啟。",
}

L.jaJP = {
    title = "VCF ガイド",
    prev = "戻る", next = "次へ", close = "閉じる",
    page = "%d / %d ページ",
    pages = {
        { "VCF とは",
          "VCF（Voice Commander Forever）と VCFI（国際版）は、あなたの声を聞いてゲームのキーを代わりに押してくれる、Windows 用の無料プログラムです。\n\nVCF は英語を聞き取ります。VCFI はフランス語、ドイツ語、スペイン語、中国語、日本語も聞き取ります。\n\nこのガイドはゲーム内の短いおさらいです。プログラム本体は別のダウンロードです。このアドオンの CurseForge ページで入手してください。" },
        { "最初の手順",
          "1. プログラムをインストールし、セットアップを実行します。すべて案内してくれます。\n\n2. ゲームを起動し、キャラクターでログインします。\n\n3. キャラクターをリロード（/reload と入力）して、プログラムに認識させます。リロードはプログラムが代わりに行うこともできます。\n\n4. プログラムの MIC IS ボックスでマイクをオンにして、起動フレーズを言います。最初は「voice on」です。\n\n5. 呪文の名前かコマンドを言います。" },
        { "試したいコマンド",
          "「start move」：開いているウィンドウの最初のものに枠が付きます（商人、バッグ、メール、クエストログ）。続けて「move down」「select」、終わったら「stop move」。\n\n「go to」：銀行、宿屋、トレーナー、人物まで光る道が案内します。\n\n「read quest」：クエストを読み上げます。\n\n「friend」「foe」：最も近い味方または敵をターゲットします。「loot」で戦利品を取ります。\n\n「voice off」：スリープさせます。" },
        { "反応しないとき",
          "MIC IS ボックスに ASLEEP と出ている：起動フレーズを言ってください。\n\nゲームで何も起きない：ゲームのウィンドウをクリックして前面に出してください。\n\n新しい呪文を覚えた：2 回リロードすると、キーが割り当てられます。\n\n音声コマンドがまったく効かない：キャラクター選択画面のアドオン一覧で、VCF（または VCFI）の Helper にチェックを入れてください。\n\nプログラムの FAQ にはもっと詳しく載っています。MIC IS ボックスの FAQ をクリックしてください。" },
    },
    statusTitle = "このゲームの現在の状態",
    helperLoaded = "%s は読み込まれています（バージョン %s）。",
    helperMissing = "%s は読み込まれていません。",
    nothing = "VCF Helper も VCFI Helper も読み込まれていないため、音声コマンドはまだ使えません。プログラムをお持ちなら、アドオン一覧でその Helper にチェックを入れてリロードしてください。お持ちでなければ無料でダウンロードできます。このアドオンの CurseForge ページをご覧ください。",
    something = "ヘルパーが読み込まれています。プログラムの MIC IS ボックスが動いていて、マイクがオンになっていることを確認してください。",
}

local S = L[GetLocale and GetLocale() or "enUS"] or L.enUS

local function loaded(name)
    if C_AddOns and C_AddOns.IsAddOnLoaded then return C_AddOns.IsAddOnLoaded(name) and true or false end
    if IsAddOnLoaded then return IsAddOnLoaded(name) and true or false end
    return false
end

local function version(name)
    local v
    if C_AddOns and C_AddOns.GetAddOnMetadata then v = C_AddOns.GetAddOnMetadata(name, "Version")
    elseif GetAddOnMetadata then v = GetAddOnMetadata(name, "Version") end
    return v or "?"
end

local function statusText()
    local lines = {}
    local any = false
    for _, h in ipairs({ { "ZenVCExport", "VCF Helper" }, { "ZenVCIExport", "VCFI Helper" } }) do
        if loaded(h[1]) then any = true; lines[#lines + 1] = string.format(S.helperLoaded, h[2], version(h[1]))
        else lines[#lines + 1] = string.format(S.helperMissing, h[2]) end
    end
    lines[#lines + 1] = ""
    lines[#lines + 1] = any and S.something or S.nothing
    return table.concat(lines, "\n")
end

local f, titleFS, headFS, bodyFS, pageFS, prevB, nextB
local cur = 1

local function total() return #S.pages + 1 end   -- the text pages, then the live status page

local function show(i)
    cur = math.max(1, math.min(total(), i))
    if cur <= #S.pages then
        headFS:SetText(S.pages[cur][1]); bodyFS:SetText(S.pages[cur][2])
    else
        headFS:SetText(S.statusTitle); bodyFS:SetText(statusText())
    end
    pageFS:SetText(string.format(S.page, cur, total()))
    if prevB then prevB:SetEnabled(cur > 1) end
    if nextB then nextB:SetEnabled(cur < total()) end
end

local function build()
    f = CreateFrame("Frame", "ZenVCFGuideFrame", UIParent)
    f:SetSize(600, 470); f:SetPoint("CENTER"); f:SetFrameStrata("DIALOG"); f:SetClampedToScreen(true)
    f:EnableMouse(true); f:SetMovable(true); f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving); f:SetScript("OnDragStop", f.StopMovingOrSizing)
    local bg = f:CreateTexture(nil, "BACKGROUND"); bg:SetAllPoints(); bg:SetColorTexture(0.04, 0.05, 0.08, 1)
    for _, e in ipairs({ { "TOPLEFT", "TOPRIGHT", true }, { "BOTTOMLEFT", "BOTTOMRIGHT", true }, { "TOPLEFT", "BOTTOMLEFT", false }, { "TOPRIGHT", "BOTTOMRIGHT", false } }) do
        local t = f:CreateTexture(nil, "BORDER"); t:SetColorTexture(1, 0.6, 0.24, 1)
        t:SetPoint(e[1]); t:SetPoint(e[2])
        if e[3] then t:SetHeight(2) else t:SetWidth(2) end
    end
    titleFS = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge"); titleFS:SetPoint("TOPLEFT", 20, -16); titleFS:SetText(S.title)
    headFS = f:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    headFS:SetPoint("TOPLEFT", 20, -50); headFS:SetWidth(560); headFS:SetJustifyH("LEFT")
    bodyFS = f:CreateFontString(nil, "OVERLAY", "GameFontHighlightLarge")
    bodyFS:SetPoint("TOPLEFT", 20, -92); bodyFS:SetWidth(560); bodyFS:SetJustifyH("LEFT"); bodyFS:SetJustifyV("TOP"); bodyFS:SetSpacing(4)
    pageFS = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight"); pageFS:SetPoint("BOTTOM", 0, 22)
    prevB = CreateFrame("Button", nil, f, "UIPanelButtonTemplate"); prevB:SetSize(110, 28); prevB:SetPoint("BOTTOMLEFT", 20, 14); prevB:SetText(S.prev)
    prevB:SetScript("OnClick", function() show(cur - 1) end)
    nextB = CreateFrame("Button", nil, f, "UIPanelButtonTemplate"); nextB:SetSize(110, 28); nextB:SetPoint("BOTTOMLEFT", 140, 14); nextB:SetText(S.next)
    nextB:SetScript("OnClick", function() show(cur + 1) end)
    local closeB = CreateFrame("Button", nil, f, "UIPanelButtonTemplate"); closeB:SetSize(110, 28); closeB:SetPoint("BOTTOMRIGHT", -20, 14); closeB:SetText(S.close)
    closeB:SetScript("OnClick", function() f:Hide() end)
    if UISpecialFrames then table.insert(UISpecialFrames, "ZenVCFGuideFrame") end   -- Escape closes it
    f:Hide()
end

local function toggle()
    if not f then build() end
    if f:IsShown() then f:Hide() else show(1); f:Show() end
end

SLASH_ZENVCFGUIDE1 = "/vcfguide"
SLASH_ZENVCFGUIDE2 = "/vcfhelp"
SlashCmdList["ZENVCFGUIDE"] = toggle
