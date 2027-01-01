# UPDATES, newest first

What changed in each release of VCF and VCFI (and the voice language test), newest at the top, with the date and time it was published.
Download the newest setup from the front page.

---

## VCF 0.10.541 / VCFI 0.10.517: GO TO leads you right away, all on land

Published 2026-12-31 22:47 US Mountain Standard Time

**GO TO leads you right away (both)**
- When the shortest way had a drop or a swim, GO TO opened a list and asked "the way with a drop, or all on land?", and no path was lit until you answered. That question is gone.
- GO TO now takes the way all on land whenever it knows one. It uses a drop or a swim only when it knows no other walked way, and then it says so.
- This also goes for directions from a guard.

**The map that comes with VCF and VCFI (both)** has the newest walks, up to the evening of 31 December.

**Helper add-ons:** VCF 376, VCFI 285. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `E2867CC9DFC61A28180FB5FD4CCD0305E2C31C628DFFED4BF72FAA5392057F1C`
- VCFI.SETUP.exe: `A820A989687C95AF3ED7E84CDEA949A723867884C9D850665FD174AA52124F27`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.540 / VCFI 0.10.516: GO TO learns three times as much of a map

Published 2026-12-30 10:51 US Mountain Standard Time

**GO TO learns three times as much of a map (both)**
- GO TO keeps up to 120,000 walked points for each map. It was 40,000, and a very well walked map could fill up without a word: new paths there were no longer learned.
- GO TO now tells you, on the screen and aloud, when a map is nearly full, and again when it is full. A full map still leads you.
- What is learned stays exactly as you walked it. A map that fills up makes the game's saved file bigger, so a reload takes a little longer.

**GO TO's search is lighter (both)**
- While you were led and learned new steps, the game could stop for a moment every 10 seconds, most of all in a big city. That work is now done in small slices.
- Choosing a place far away on a very large map can still take a moment.

**The map that comes with VCF and VCFI (both)** has the newest walks, up to the night of 30 December.

**Helper add-ons:** VCF 375, VCFI 284. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `ED5EF1F15897EBE1414D13BF8A98E06D6DBB04F7484F26CEDBC6832FD8CF8E6C`
- VCFI.SETUP.exe: `6CFA4184F6276D88FC54AC38B3660436F7BCAE091D6CCFB7E89B8FD3B5138B80`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.539 / VCFI 0.10.515: a leftover MapWise path is gone

Published 2026-12-28 00:36 US Mountain Standard Time

**GO TO: a leftover MapWise path is gone (both)**
- When MapWise started a GO TO trip and GO TO took it over, MapWise's path could stay on the minimap, even after you arrived. Now it goes away when GO TO takes over, and when the trip ends or you turn it off.
- MapWise's map pin could stay too, also after a reload. That is fixed as well. A pin you placed yourself still comes back.
- A pin already left behind by an earlier version has to be taken off by you, on the big map.
- This is only for players who use the MapWise add-on.

**The map that comes with VCF and VCFI (both)** has the newest walks, up to the evening of 27 December.

**Helper add-ons:** VCF 374, VCFI 283. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `0F3B4BA8DF7CAE2035B79E7F313567E64FA822427AE6EAF00203FE1C8061EBBA`
- VCFI.SETUP.exe: `20551ED865DC9F94C01C1B2958AED9397A4EEDAEEB6B5E79D3A820611C73662E`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.538 / VCFI 0.10.514: Search in GO TO shows every match, nearest first

Published 2026-12-27 22:40 US Mountain Standard Time

**GO TO: Search shows every match, nearest first (both)**
- Before, Search showed one of each kind per map, the first one learned, which could be far away. Now it shows each one, with its name and, when known, its town.
- The map you are on comes first, then other zones on the same continent, nearest to farthest. Other continents come last, by name.

**GO TO lists the trainers and services MapWise knows (both)**
- With the MapWise add-on installed and on, GO TO's lists and Search also show trainers and services you have not met yet. What you have learned yourself comes first in the lists. Without MapWise these extra lines are not there.
- The hint on those lines says "Hooks into MapWise".

**Helper add-ons:** VCF 373, VCFI 282. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `A9FCA25BFA9A8E9940516085DEC9AE52807F6867679879E626663ACE21FE10AE`
- VCFI.SETUP.exe: `02893C22AAC444C42DEEFBCA8AF8C915BE117047FF105E2C45B0E4B35F8D8B3C`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.536 / VCFI 0.10.512: GO TO freezes fixed

Published 2026-12-27 22:14 US Mountain Standard Time

**GO TO freezes fixed (both). Please update if you use GO TO**
- On the way to a place GO TO had no walked path to, the game could freeze for 1 to 3 seconds, about every 10 seconds. The search that caused it is now too short to notice.
- While MapWise leads you, GO TO only checks whether it knows a walked way yet.

**GO TO learns your steps in a fight too (both)**
- Steps walked during a fight were lost, which cut the path you were walking into pieces.

**The map that comes with VCF and VCFI (both)** has the newest walks, up to the evening of 27 December.

**Helper add-ons:** VCF 371, VCFI 280. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `55FC282DC246925D808D83039AD281A897ED3F9E906F19E706AA790D63F01FD2`
- VCFI.SETUP.exe: `47A4B07343D66A99AD8C0D063CA324256EC47183ADC9EF2B20BB354346C42640`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.535 / VCFI 0.10.511: the big tooltip box follows what you point at

Published 2026-12-27 14:44 US Mountain Standard Time

**The big tooltip box (both)**
- The game keeps some tooltip text hidden from add-ons. The box could get stuck on the tooltip before it when that happened. It now shows such text once and follows what you point at.
- Hidden text cannot be read aloud. The rest of that tooltip is read as before.

**The map that comes with VCF and VCFI (both)** has the newest walks, up to 27 December.

**Helper add-ons:** VCF 370, VCFI 279. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `DDDB870A1A328E9BC18E16DBD3871C7F5087DC1C3151B0656CEC3B6D4BD774EF`
- VCFI.SETUP.exe: `11132FE1622EBF0F26D868555A954B20085A1636844DB62D59851F40CD8E9A7C`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.534 / VCFI 0.10.510: GO TO's tooltip box filled in for every line

Published 2026-12-27 12:35 US Mountain Standard Time

**GO TO's tooltip box (both)**
- In Search, FIND PERSON and the other lists of people, the tooltip box stayed empty. It now says the name of the line and what "select" does.

**The closed beta's game folder is left alone (both)**
- VCF and VCFI no longer put their helper add-on in the old beta folder, or read characters from it.

**Helper add-ons:** VCF 369, VCFI 278. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `E7980F5292D5271B487CCCAC1A7AE3862620C78C841B3BD8C6719BF7458AC7AB`
- VCFI.SETUP.exe: `7BB226AC32CECE00876A9AC30A37E80C783DE197C188FB458885931CAACDFE3B`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.532 / VCFI 0.10.508: the right pet abilities for hunters and warlocks

Published 2026-12-27 01:59 US Mountain Standard Time

**Hunter and warlock pets (both)**
- If you play both a hunter and a warlock, a demon's spells could end up in the hunter's list, and an animal's in the warlock's. Now hunters get animal pet abilities, and warlocks get demon ones.
- Wrong ones already in a list are taken off, and their hidden keys are free again. This happens for each character after you log in on it and reload twice.
- Abilities from an earlier pet of the right kind stay.

**Clearer help (both)**
- FAQ, "A command does nothing when I say it": it now says to look on the second side of Action Bar 1, and which slots work in controller mode.
- The GLOSSARY and the Control Panel say the same.

**Helper add-ons:** VCF 368, VCFI 277. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `A02E5A41EB76436EA5B2DB74C8EDC2F22912ABA7B6D64E2FA6F6D7E459C55FB5`
- VCFI.SETUP.exe: `4BD56087BAA4C75A44FE87386349D77D71A4FDF0277EE513324EFB86DCB2116C`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.530 / VCFI 0.10.506: FISH fixed, and LOOT, SHOP and CATCH with keyboard and mouse

Published 2026-12-27 01:04 US Mountain Standard Time

**FISH fixed (both)**
- In the last version (VCF 0.10.527, VCFI 0.10.503) "fish" could stop casting for some characters. If you fish by voice, please update.
- "Fish" now casts from the action bar button Fishing is on, also a side bar button without a key. Two places do not work: the second page of the main action bar, and the controller's own pages.
- The second "Fishing" row the last version could make is taken out.

**LOOT, SHOP, CATCH and gathering with keyboard and mouse (both)**
- These need the game's Enable Interact Key option. VCF now keeps it on, and tells you when it had to turn it on.
- The game's message that asks you to assign an Interact Key is hidden, so a key you use is not overwritten by accident. VCF has its own hidden key for it.
- Both have a tick box in the Control Panel, under INTERACT KEY.
- If an Interact Key was assigned over one of your keys while the new helper was running, SCAN AND REPAIR tells you what that key did before and offers to put it back.

**The map that comes with VCF and VCFI (both)** has the newest walks, up to 27 December.

**Helper add-ons:** VCF 367, VCFI 276. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `836DE90EBFCCBB5FB3EB199427A100AFF8126F77921C298EC82946B565D5027A`
- VCFI.SETUP.exe: `D76F29262695603FA6502028B8AF2F1DB09F627F4AB325CA0E2AA829D1588BB2`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.527 / VCFI 0.10.503: GO TO freeze fixed, and FISH on for every character

Published 2026-12-26 23:36 US Mountain Standard Time

**GO TO freeze fixed (both)**
- With the MapWise add-on on, the first "go to" after a login or /RELOAD could freeze the game for about 4 seconds. It came in with Dungeon Loot (VCF 0.10.525, VCFI 0.10.501). If you use MapWise, please update.
- GO TO now opens without looking up any loot. A dungeon's loot is looked up when you choose that dungeon, and all of them one at a time when you choose Search.

**FISH is on for every character (both)**
- "Fish" is on from the start. It works once Fishing is on an action bar slot with a key and you have done /RELOAD twice after putting it there.
- Until then, saying "fish" shows that reminder in the tooltip area.

**The map that comes with VCF and VCFI (both)** has the newest walks, up to 26 December.

**Helper add-ons:** VCF 365, VCFI 274. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `E55DB48435C9EFC3365972F7302D268A11C5A5C2348C971BBEB7D7091CB61597`
- VCFI.SETUP.exe: `F8354E1F8472539BB64DA78A53853A7E822CE05301EC858692C236B976485963`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.526 / VCFI 0.10.502: what a trainer's spell needs, in the tooltip area

Published 2026-12-26 21:34 US Mountain Standard Time

**What a trainer's spell needs, in the tooltip area (both)**
- At a class or profession trainer, the tooltip area now lists the level a spell needs, any other spell or skill it needs, and its price.
- It shows when you move through the trainer's list by voice, and when you point at a spell with the mouse or the controller.
- What you do not have yet is in red.
- With tooltips read aloud turned on, these lines are read to you too.

**The map that comes with VCF and VCFI (both)** has the newest walks, up to 26 December.

**Helper add-ons:** VCF 364, VCFI 273. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `DA9EFA0542889B00560F6035CA0316836F019FF268F09F807D14938A3C17683D`
- VCFI.SETUP.exe: `3144DF83789B229D8F38BEC2B6301337D1AB5BD07DE0D127716A0BDE4F541951`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.525 / VCFI 0.10.501: Dungeon Loot in GO TO, and dungeon entrances that ask first

Published 2026-12-25 00:58 US Mountain Standard Time

**Dungeon Loot (both) - new in the GO TO menu**
- Hooks into MapWise: with the MapWise add-on installed and turned on, "Dungeon Loot" is in the GO TO menu. Choose a dungeon, then a boss, and move through what that boss drops.
- The tooltip area shows the game's own tooltip for each item, with what you are wearing beside it. With tooltips read aloud turned on, each item is read to you as you move.
- Quest rewards that depend on a boss are in that boss's list and say "quest reward", for the dungeons where MapWise has the quests.
- A vendor inside a dungeon is listed after the bosses and says "vendor".
- Search finds an item, a boss, a vendor or a dungeon by name. Spell it on the letter pad, or say "dictation" and speak it.
- The list stays open until you close it. Escape closes it.

**Dungeon Entrances asks first (both)**
- Choose a dungeon, and the tooltip area says where its entrance is and asks "Lead you there?" Yes leads you there. No closes the list, for when you only wanted to know where it is. No answer for 25 seconds counts as No.
- Out in the wild MapWise leads you to the entrance. Without MapWise, the game's own map pin marks it.

**GO TO answers where you look (both)**
- GO TO's answers now show in the tooltip area for 8 seconds, or until something else shows there. The messages box still has them too.

**The map that comes with VCF and VCFI (both)** has the newest walks, up to 25 December.

**Helper add-ons:** VCF 363, VCFI 272. After updating, start VCF or VCFI, log in, and reload twice.

**ZenMaps** (the dungeon maps add-on) has its own release: [ZenMaps 1.0.4](https://github.com/TheZenaxa/Voice-Commander-Forever/releases/tag/zenmaps-1.0.4).

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `BA3457A85C9EF6A23EDC1927CF7FA2E2E4E8864473BA3841955FBF5076FF6A72`
- VCFI.SETUP.exe: `4E0995627CD5504A8524F6A29D6F9589E5291C3B47F89CD901BA80ACAABD61DB`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## ZenMaps 1.0.4: a clearer map (in testing)

Published 2026-12-24 22:22 US Mountain Standard Time

ZenMaps 1.0.4, the dungeon maps add-on for WoW Forever. In testing. It works with VCF, with VCFI, and on its own.

**A clearer map**
- Red with corners is anything you fight. A square with a skull and a number is a boss. A square with an outline skull and a letter is an optional boss. A triangle is non boss enemies.
- Circles are everything else: the way in or out, stairs, tips, quests and jumps.
- The icons are borders now, so the map shows through better. The tips are small and filled.
- The route, the way out and the cave walls are thinner lines.
- The way out is a dashed lime line, on the maps where it is drawn.
- "?" is a quest to pick up. "Q" is something to find or do for a quest.
- Every name on the map, and every word in the icon meanings, has the color of its icon.

To update: close the game, unzip ZenMaps.zip, and put the ZenMaps folder in `World of Warcraft\_forever_\Interface\AddOns` over the old one. Then start the game.

Found an error on a map? Please email vcfireports@gmail.com and say which dungeon, floor and part.

**File fingerprint (SHA256)**
- ZenMaps.zip: `E7B501022CA66F2960290889A943AF2AE3F07CCEC06B7A84DAACEC49FCC82E06`

---

## ZenMaps 1.0.2: what the icons mean, right under the map (in testing)

Published 2026-12-24 19:07 US Mountain Standard Time

ZenMaps 1.0.2, the dungeon maps add-on for WoW Forever. In testing.

- **What the icons and lines mean is now written under the map**, from the start: the numbered skull is a boss, the triangle is enemies, and so on. The ICON MEANINGS button switches it on and off. A very small window leaves it out to make room for the map.

VCF and VCFI are the same as before. To update: close the game, unzip ZenMaps.zip, and put the ZenMaps folder in `World of Warcraft\_forever_\Interface\AddOns` over the old one.

Found an error on a map? Please email vcfireports@gmail.com and say which dungeon, floor and part.

**File fingerprint (SHA256)**
- ZenMaps.zip: `FA0D29C1913CEEBEA3C77211D1CA125DEAEB10D88CCB26CED67D666E52722E93`

---

## VCF 0.10.522 / VCFI 0.10.498: dungeon maps by voice (in testing), with the new add-on ZenMaps

Published 2026-12-24 18:46 US Mountain Standard Time

**Dungeon maps, by voice (both) - IN TESTING**
- They need the new add-on ZenMaps, a separate add-on that also works without VCF or VCFI. It has maps of 29 dungeons in WoW Forever, with the route drawn as a line with arrows. Get ZenMaps.zip below: close the game, unzip it, and put the ZenMaps folder in `World of Warcraft\_forever_\Interface\AddOns`. It is version 1.0.1.
- Say "dungeon map" to open or close it, and "next part" or "last part" to go along the route one part at a time. "move up", "move down", "move left" and "move right" look around, and "read quest" reads the words under the map aloud. VCFI has the new words in French, German, Spanish, Japanese and both kinds of Chinese.
- It is a static map. It does not show where you are, because the game does not tell add-ons that inside a dungeon. The words on the maps are in English.
- Two floors have no route yet: the last floor of Blackmaw Hold and the second floor of Shaper's Terrace.
- Found an error on a map? Please email vcfireports@gmail.com and say which dungeon, floor and part.

**GO TO menu (both)**
- "Dungeons" is now "Dungeon Entrances": it is for getting to the entrance (how far and which way), not for inside. "Dungeon Maps" comes right after it when ZenMaps is on.
- The FAQ said GO TO might lead and learn inside dungeons. It does not, and the FAQ now says so.

**Hidden keys (both)**
- All your characters now use the same small set of hidden keys for their own spells and items, which leaves more keys free for new words. The words all your characters share keep their keys.
- A hidden key is given back when its spell or item is used up, gone, or already on an action bar with a key of its own. An item with KEEP THIS even if empty ticked keeps its words and its key.
- SCAN AND REPAIR finds hidden keys that nothing uses and gives them back.
- The MIC IS box says how many hidden keys are free.

**The map that comes with VCF and VCFI (both)** has the newest walks, up to 24 December.

**Helper add-ons:** VCF 360, VCFI 269. After updating, start VCF or VCFI, log in, and reload twice. If you just added ZenMaps, start the game again first.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `6CED7FB83C10E3124A25955B4C1F31F83002876EDB276B6C2EEA4622D0755EB2`
- VCFI.SETUP.exe: `D2F00A8534F0DABDAC95597E95B513A1AF2F55C46E1BA8D42A8508681F518221`
- ZenMaps.zip: `DC2DC4E7747E53A137822B1B1409A6F659F5F429279F300144C4A45D91506B22`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.518 / VCFI 0.10.495: MapWise's empty page in controller mode is closed

Published 2026-12-23 13:04 US Mountain Standard Time

**GO TO with MapWise in controller mode (both)**
- In controller mode, MapWise's Route planner page could come up empty and cover the screen when GO TO asked MapWise for a route. VCF and VCFI now close that empty page and ask MapWise again, so it still leads you. A route you filled in on that page yourself is left open.
- Keyboard and mouse is unchanged.
- MapWise is still optional. Without it, GO TO leads on the paths it knows.

**The map that comes with VCF and VCFI (both)** has the newest walks, up to 23 December: more of Ironforge, and the first paths and people in Stormwind.

**FAQ (both):** the answer about MapWise no longer says that MapWise's window opens by itself. VCFI has it in French, German, Spanish and both kinds of Chinese.

**Helper add-ons:** VCF 358, VCFI 267. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `94E2682F1EC295C8C8C5CDE621791D5A9F172A16A01B2CBDB7F206C9AB85A731`
- VCFI.SETUP.exe: `6D85270C92837274187D8F08AD671C6A1DDF2F1905C306BC53A6A0B90C036CFF`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.517 / VCFI 0.10.494: a clearer GO TO menu, FIND PERSON, ENEMIES, and a letter pad you can click

Published 2026-12-22 17:23 US Mountain Standard Time

**The GO TO menu (both)**
- The list now opens with: Cancel, Search, World, I AM HERE (was Place), SAVE THIS LOCATION (was MARK MY SPOT), FIND PERSON (was Person), ENEMIES and Dungeons. World and I AM HERE have their own colors.
- **I AM HERE** opens in groups: Buildings (inn, bank, auction house, mailbox, flight master, and the repair person nearest the mailbox by the bank), Class masters, Trainers, Profession trainers, Others with a title, Creatures, and Everyone else. Your own saved locations are under My saved places.
- **World:** a zone you choose opens in the same groups, and a creature chosen there shows only that zone's spots.
- **FIND PERSON** finds everyone GO TO has learned, in every zone: by name, by title or by zone, or by a few letters of the name. Each line says who and where. Friendly ones have FRIENDLY at the end.
- **ENEMIES** is new: everyone you can attack, beasts and people, in the zone you are in, by zone, by type or by name. Foes are remembered for the Horde and the Alliance separately.

**The letter pad (both)**
- Its keys can now be clicked with the mouse, one click for each letter, in GO TO, at the Auction House, in mail and in trade. Voice works as before.

**Creatures by type (both)**
- Creatures are sorted by type the way they were before 0.10.516 / 0.10.493, with the fuller list, so more of them share a line again (Savannah Highmane under Lion, Kolkar Packhound under Hyena).

**The map that comes with VCF and VCFI (both)** has the newest walks, up to 22 December.

**VCFI:** the new menu, FAQ and glossary texts are in French, German, Spanish and both kinds of Chinese. They have not been checked by native speakers yet.

**Helper add-ons:** VCF 357, VCFI 266. After updating, start VCF or VCFI, log in, and reload twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `4B87ED1C182F6D85FC944B0E2D62FDA37814B90A0EB60B9ABCF77163853D358C`
- VCFI.SETUP.exe: `E4A4E34971E11F8DDF188DE91D0AACCA4BD50E5076BD637F8A68293C1F2A46D4`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.516 / VCFI 0.10.493: GO TO sorts creatures by its own plain words

Published 2026-12-22 11:15 US Mountain Standard Time

**GO TO's creatures (both)**
- The list that sorted creatures by type (Lion, Centaur and so on) has been replaced. The old one, in the releases from VCF 0.10.459 to 0.10.515 and VCFI 0.10.453 to 0.10.492, was made partly from CMaNGOS Classic-DB (GNU GPL version 3), with model data from wago.tools and file names from the wowdev listfile, and those releases did not credit them. Nothing of theirs is included now, and the credits in the FAQ and the third-party notices say so.
- Creatures of the same kind still share one line. It now goes by plain words in the name (Wolf, Bear, Spider) and a short list of its own for names that do not say it (Savannah: Lion; Kolkar: Centaur). A name that gives no hint keeps its own line, so some creatures that shared a line before now have their own. This works with the English names.
- Paths, towers, guards and turn tones are unchanged.

**FAQ (both)**
- "Why did GO TO forget the paths I walked?" now says that the map that comes with the program has walked paths.

**VCFI:** the changed texts are in French, German, Spanish and both kinds of Chinese. They have not been checked by native speakers yet.

**Helper add-ons:** VCF 355, VCFI 265. After updating, start VCF or VCFI, log in, and reload twice.

**Tested outside the game only:** the new way of sorting creatures, on a copy of a real saved map. The turn tones of the last release have not been tried in the game yet either.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `C456A5978354B8BE6DFAB1D0F72BBA915F7F648B92A4A59FC739B7DF1C351B24`
- VCFI.SETUP.exe: `CF255C8EF427113580C7165F30A18BE3CC66D656E037459A29503258D9E3F514`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.515 / VCFI 0.10.492: a turn tone when the path leaves you

Published 2026-12-22 01:08 US Mountain Standard Time

**GO TO's turn tones (both)**
- The turn tone now also plays when you pass a corner a few yards to one side of the path. Before, it only came when you walked within a yard and a half of the corner itself.
- If you keep going straight while the path leaves you, the tone comes from the side the path went to. This covers soft turns made of several small bends, which used to be silent.
- The tones are as before otherwise: one for a gentle turn, two for a sharp one, always from the side of the turn. You may hear a few more of them than before.

**The map that comes with VCF and VCFI (both)**
- Newest walks added around Orgrimmar and its zeppelin tower.

**VCFI:** the changed texts are in French, German, Spanish and both kinds of Chinese. They have not been checked by native speakers yet.

**Helper add-ons:** VCF 354, VCFI 264. After updating, start VCF or VCFI, log in, and reload twice.

**New since the last release: tried in the game with VCF, and working**
- GO TO from inside Orgrimmar, out through the gate and up the tower to the zeppelin master.
- A guard outside the gate marking the inn, and GO TO leading back in to it.
- The voice reload right after an update.

**Tested outside the game only:** the new turn tones (with the real steps of the walk where one was missing), and everything new in VCFI.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `D3EAFAE73ABD8014AF3F2C1172EFFA840700E9E4181CFC6C980E75CD28CFEF18`
- VCFI.SETUP.exe: `1462E92B1E374C55F100328461D52430A2357AC3AA45A2C3208A52823A541046`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.514 / VCFI 0.10.491: GO TO leads through the gate, up the zeppelin tower, and where a guard sends you

Published 2026-12-22 00:37 US Mountain Standard Time

**If you have 0.10.507 / 0.10.488, please update.** That version could draw GO TO's line across the open middle of a tower, or lead you to the ground under a flight platform.

**GO TO leads you whenever it knows a walked way (both)**
- A place on the other side of a city gate is now led in one go. Pick the zeppelin in Orgrimmar, and GO TO leads out through the gate, across to the tower and up it.
- It no longer stops because the game changes or drops the name of the area, for example inside a building.
- MapWise, if you have it, only gets the trips GO TO knows no walked way for.
- Ask a city guard for directions, and GO TO starts a path to the place the guard marks.

**Towers (both)**
- The map that comes with VCF and VCFI now has the floors of three towers: the flight towers in Thunder Bluff and Orgrimmar, and the zeppelin tower outside Orgrimmar. With SHOW IT ALL they are meant to work on your first trip.
- VCF and VCFI work out your floor from the people you come close to, the doors you pass, and how far you have turned. When they are not sure, they draw nothing until they are.
- A platform is kept apart from the ground under it, and "Destination reached" waits until you are on the right floor.
- GO TO never warns about falls or edges. Please watch your step.

**Paths and places (both)**
- On a street you have walked several times, GO TO takes the way you walk most, with its turns kept.
- New places: Main Gate in Orgrimmar and the door of the Zeppelin Tower. The zeppelin masters are in Orgrimmar's own list too.
- A mailbox is now enough for GO TO to learn paths around it. The road from a town to the city is kept once you have gone it fairly directly.
- Search is at the top of GO TO's lists, right under Back or Cancel.

**The voice reload (both)**
- "voice update reload" waits longer while the game saves, and says so when a reload did not go through.
- It should also work when Enter does not open the chat in your game, as long as the / key does.

**What it does not do yet**
- GO TO only knows ground that you or the author have walked. The rest is a straight guess, or MapWise leads if you have it.
- Paths are learned only in cities, towns and dungeons, plus that one road to the city.
- Bridges over a street and straight stairs that turn back over themselves are not told apart.

**VCFI:** the new texts are in French, German, Spanish and both kinds of Chinese. They have not been checked by native speakers yet. Some helper lines still show partly in English.

**Helper add-ons:** VCF 353, VCFI 263. After updating, start VCF or VCFI, log in, and reload twice.

**Tested in the game, with VCF:** Orgrimmar's flight tower up to the flight master, Thunder Bluff's flight tower, a guard's directions inside Orgrimmar, and the voice reload with its own key.
**Tested outside the game only:** the trip through the gate, the path up the zeppelin tower, a guard's mark on the other side of a gate, the road from a town to the city, the reload when Enter does not open the chat, and everything new in VCFI.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `0D86C369776BFD771C65273AAF41B65970D425F3AC7853944E3A7DD17A2C4E9D`
- VCFI.SETUP.exe: `A27CEF12FE7B75B7C2C9898E5FEFEB8774873DE9D2C967A9C97D98C6ECC60122`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.507 / VCFI 0.10.488: GO TO climbs towers, with arrowheads that show the way around

Published 2026-12-21 18:36 US Mountain Standard Time

**GO TO learns towers and spiral ramps (both)**
- The game does not give add-ons your height, so until now GO TO drew the path straight across a tower and could say "Destination reached" while you were a floor below the place. Now VCF and VCFI count your turns to tell the floors apart.
- Climb a tower once, starting outside at a door, and step out a little at each way out. Then use the flight master, or whoever is inside, so GO TO knows which floor they are on. The next time, GO TO leads you up the ramp and says "Destination reached" on the right floor.
- Where the path circles, the dashes turn into arrowheads that point the way to go around, in your own path colour. The minimap shows only the next half turn. If your own arrow hides them, zoom the minimap in.
- Jumping down inside a tower is remembered as a way down, never as a way up.
- A way out you have not used yet can still be part of a path. That piece is drawn in your guess colour until you have used it once.

**What it does not do yet**
- On your very first climb of a tower, "Destination reached" can still come one floor too low.
- The path and the messages do not say up or down inside a tower.
- Bridges over a street and straight stairs that turn back over themselves are not covered.
- Paths are learned only in cities, towns and dungeons, so a lone tower in the wild is not learned.
- Towers you walked before this version need one more climb. The map that comes with VCF and VCFI has no tower floors yet.

**The map that comes with VCF and VCFI (both)**
- Paths in Orgrimmar, Undercity, Thunder Bluff and Tirisfal Glades that were stored twice, side by side, are now one path.

**VCFI:** the new questions and answers are in French, German, Spanish and both kinds of Chinese. They have not been checked by native speakers yet.

**Helper add-ons:** VCF 347, VCFI 260. After updating, start VCF or VCFI, log in, and reload twice.

**Tested:** in the game with VCF, in Thunder Bluff's flight tower: learning the ramp, the arrowheads, and arriving at the flight master. Tested outside the game only: paths through a way out you have not used yet, Orgrimmar's tower, square towers, and everything new in VCFI.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `50E57CCFB1703D9D59772FEAE98C2F0FA65B2D4E980E9681494CAC8766B9C2CB`
- VCFI.SETUP.exe: `52225CA8D5087D401F1FCEF4D14497D388E99AEFF15AC125219486E153C3A598`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.504 / VCFI 0.10.487: dictation ends with one word, and Search lists the nearest first

Published 2026-12-21 15:30 US Mountain Standard Time

**Dictation is easier to finish (both)**
- Say "send" or "enter" by itself when you are done, or "cancel" to take back what you dictated. This works in chat, mail, the Auction House, GO TO's Search and when you name your own marker. "stop dictation" still works.
- Pressing Enter or Escape on the keyboard ends dictation too.
- Inside a longer sentence, those words are typed like any other word.
- When you whisper, spell the name first, say your message, then say "send".
- While dictation is on, a box at the bottom of the game screen says DICTATION IS ON and shows the words that end it. It stays until dictation has really ended. Clicks go through it to the game.

**GO TO's Search (both)**
- The nearest matches come first: the map you are on, then the rest of the continent, then what is across the sea.
- Spaces no longer matter: "flightmaster" finds the Flight Master.
- The search box always closes when dictation ends. Before, it could stay on the screen until you reloaded.
- The map that comes with VCF and VCFI grew: Ironforge and Dun Morogh are new.

**VCFI:** you end dictation in your own language: envoyer, valider, annuler (French); senden, eingeben, abbrechen (German); enviar, introducir, cancelar (Spanish); 发送, 输入, 取消 (Simplified Chinese); 發送, 輸入, 取消 (Traditional Chinese); 送信, 入力, キャンセル (Japanese). These words and the new text have not been checked by native speakers yet.

**Helper add-ons:** VCF 345, VCFI 259. After updating, start VCF or VCFI, log in, and reload twice.

**Tested:** in the game with VCF: Search by dictation finished with "send", the DICTATION IS ON box, and the packed saving of learned walkways from the last release. Tested outside the game only: "enter" and "cancel", the endings in mail and the Auction House, the nearest-first order, and everything new in VCFI. All 244 core commands still fire.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `6D690A3FAB1152DE4E845C88CF0370B364746E60C8CF997E54A12031427FC391`
- VCFI.SETUP.exe: `8C98D31045C1BBCF392A64D81FF7535721DF53F4F1549F904DB3D3504D54A6A6`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.498 / VCFI 0.10.484: your learned GO TO map stays safe, and starting areas are learned

Published 2026-12-21 13:57 US Mountain Standard Time

**Your learned GO TO map no longer outgrows the game (both)**
- The game refuses an add-on's saved file once it holds too many values. A very well explored map could reach that size; the game then started the file empty, and the learned walkways were lost. This happened to the author on 19 December.
- Walkways are now saved packed, a small part of the size limit, and read back exactly as they were. Nothing changes in how GO TO learns or leads.
- The first time you log out or reload with the new helper, your map is switched over for you.
- If the rest of the saved data ever gets large, a message tells you.
- If you go back to an older version after this update, it cannot read the packed walkways, so they seem to be missing. They are still in the file, and come back when you update again.

**GO TO (both)**
- Walkways are now learned within 150 yards of any trainer, vendor (General Supplies, Trade Supplies or any other) or repair it has learned, even where the game gives no area name, such as a starting area. Ways walked there before this update were not saved, so walk them once more.
- When MapWise started a trip and GO TO then found your own walked way, MapWise could still put its pin over the VCF MARKER. MapWise is now stopped at that moment. A trip you started in MapWise yourself is left alone.
- Two walked pieces that end within 2 yards of each other are joined, so your marker leads across a small break. Never across water or a drop. Longer gaps between towns are still for MapWise.
- The map that comes with VCF and VCFI grew.

**SCAN AND REPAIR (both)**
- A new character starts with only the built-in words. SCAN AND REPAIR now finds when a character is missing the words you chose for your other characters, and copies them. Words the character already has are not changed.
- When a potion, bandage, food, drink or mount command is switched off because there is none on your bars, the message now says so, and that it turns back on by itself.

**VCFI:** the new text is in French, German, Spanish and Chinese (Simplified and Traditional), not yet checked by native speakers.

**Helper add-ons:** VCF 341, VCFI 258. After updating, start VCF or VCFI, log in, and reload twice.

**Tested:** learning walkways in a starting area was tried in the game with VCF. The packed saving, the MapWise change, the joining and the new SCAN AND REPAIR checks were tested outside the game, the saving on copies of real saved maps (up to 77,867 walkway points, every one read back exactly); they have not been tried in the game yet. All 244 core commands still fire.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `52229895ADBE078773BC9BBC7D0B9D8A96C74FBF16749BB262C454E11531F19D`
- VCFI.SETUP.exe: `9407471404EBB250B8FF82EB938B05321A3DDE2DCFE6044FA4EFAB26B9B33A22`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.494 / VCFI 0.10.480: the UPDATE icon can download the update for you

Published 2026-12-17 16:58 US Mountain Standard Time

**The UPDATE icon can download the update for you (both)**
- Click the UPDATE VCF NET or UPDATE VCFI icon on your desktop. Only then does it check this download page for a newer version.
- When there is a newer version, a window shows it and what changed, with three choices: UPDATE NOW, OPEN THE DOWNLOAD PAGE, or CANCEL.
- UPDATE NOW downloads the setup file into your Downloads folder, checks its fingerprint (a damaged or changed file is refused), then installs it. Your settings and words are kept.
- When you already have the newest version, it says so, and there is nothing to download.
- Nothing is downloaded unless you click UPDATE NOW, and VCF and VCFI never check by themselves.
- Without the internet, it works as before: it runs a newer setup file it finds in your Downloads folder.
- This update itself still has to be installed the old way (download the setup file, then click the UPDATE icon). From the next update on, UPDATE NOW does it for you.
- The FAQ, the glossary and the privacy answer explain it, in every VCFI screen language too.

**Helper add-ons:** VCF 337, VCFI 254 (unchanged).

**Tested:** in a test copy of each program, the UPDATE window found the newest release, downloaded the real setup file and checked its fingerprint; the file matched the release exactly. All 244 core commands still fire, and VCFI's language test passes.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `0D6254EDA39B8A9F5BBB195D6971D12443807963619725781BF73F7C12B9E780`
- VCFI.SETUP.exe: `78BFDFBDDEE8AA40B46E70C52F6E1200F7B560B24D6169C0401560675E3E1AFF`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.493 / VCFI 0.10.479: more of VCFI's screens in your language

Published 2026-12-17 13:09 US Mountain Standard Time

**VCFI: more of the screen in your language**
- Some lines in LEARN MY WORDS still showed in English in French, German, Spanish and Chinese: the "Done" line after each word (with how many fingerprints were kept), several take lines, the quiet voice lines and two lines in YOUR RESULTS. They now show in your language.
- The same for messages in the Control Panel: switching a command on or off (for all characters or one), checking or unchecking every command in a group, and changing a command's key. Also the ALSO LISTEN FOR line under VOICE PROFILE and the line under the command list.
- Thanks to our German tester for spotting it.

**VCF:** no change; the VCF download is the same file as in 0.10.493.

**Helper add-ons:** VCF 337, VCFI 254 (unchanged).

**Tested:** the changed lines checked in German with the program's own translation rules; all 244 core commands still fire, and VCFI's language test passes.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `C8714201B21329F7E6CE4D49CC9A428E4B0F8017A285A730C35DE74ADA345849`
- VCFI.SETUP.exe: `84B51B4475393B2D692C93111C02D612374BE098543418E9620B472D56E9CBAF`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.493 / VCFI 0.10.478: the shared GO TO map now reaches your game

Published 2026-12-17 12:26 US Mountain Standard Time

**The shared GO TO map now reaches your game (both)**
- The GO TO map that comes with VCF and VCFI is updated with most releases, but until now it was only put into your game when the helper add-on itself had a new version. In 0.10.492 / 0.10.477 the helper did not change, so the new map stayed out of the game for anyone who already had that helper.
- Now, every time VCF or VCFI starts, it compares its shared map with the one in your game and copies the new one in when they differ. Then /RELOAD the game to use it.
- Only that one file is copied. Your own map, everything your game has learned as you walk, is kept in the game's own saved file and is never touched, and neither is your command list.

**Everything from 0.10.492 / 0.10.477 is included.**

**Helper add-ons:** VCF 337, VCFI 254 (unchanged).

**Tested:** in a copied game folder, an older shared map is replaced at start, a matching one is left alone, a newer helper keeps its own map, and the command list is never touched. All 244 core commands still fire, and VCFI's language test passes.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `C8714201B21329F7E6CE4D49CC9A428E4B0F8017A285A730C35DE74ADA345849`
- VCFI.SETUP.exe: `3BCD9BCA42B9A0AEF02978C9CD9F44E758EBDA313E58C43BCB19E636FDDA8565`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.492 / VCFI 0.10.477: LEARN MY WORDS shows what it needs, quiet voice repair, German fixes

Published 2026-12-17 12:15 US Mountain Standard Time

**LEARN MY WORDS shows what it needs (both)**
- LEARN MY WORDS only keeps how you say your words when LEARN MY VOICE and WORD FINGERPRINTS are both ticked, and both are off to start with. Its window now shows those two tick boxes at the top, linked to the same boxes in the Control Panel, and says plainly whether it can learn right now.
- RECORD MY VOICE is now marked as recommended for the best results. It is still optional and opt in only, and the only place recordings are kept, on your own PC.
- A new FAQ answer: "I did LEARN MY WORDS, but my words never show READY. Why?"

**Quiet voice repair (both)**
- SCAN AND REPAIR now finds quiet voice takes that were louder than your usual daytime commands, which would make LATE NIGHT MODE stricter. It drops only those takes and keeps the rest.
- FORGET MY QUIET VOICE (LAST RESORT), next to LEARNING MY QUIET VOICE in LEARN MY WORDS, clears only the quiet voice learning, after asking. Your daytime learning stays.

**voice shrink and voice expand (both)**
- Their description now says what they do: shrink the MIC IS box down to its title bar, and open it back to full size.

**VCFI**
- The Control Panel's list of groups on the left was still in English in every screen language. It now shows in French, German, Spanish and Chinese, including the ARRANGE, UP and DOWN buttons.
- German: "Bewegen starten / stoppen" are now "Bewegen beginnen / beenden", and "Gehen starten / stoppen" are now "Gehen beginnen / beenden", because the two words were too easy to mix up. If you typed your own words for these, yours are kept.
- Everything new above is in French, German, Spanish and Chinese. Thanks to our German tester for the feedback.

**Shared GO TO map:** updated.

**Helper add-ons:** VCF 337, VCFI 254 (unchanged).

**Tested:** all 244 core commands still fire, the SCAN AND REPAIR test passes in both, and VCFI's language test passes.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `375D9E11A5AC481CD639E264267C2B386A9F7FBB12FC75E135F05DE401806635`
- VCFI.SETUP.exe: `1F8652477CDFE480BFC2B0C05B1D49C903E6CEB9721168069360BBA4023B517F`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.491 / VCFI 0.10.476: the UPDATE icon shows how to update and opens the download page

Published 2026-12-15 16:08 US Mountain Standard Time

**The UPDATE icon helps you update (both)**
- The UPDATE icon runs the newest setup file already on your PC (in Downloads, or where you last ran the installer). It never downloads anything itself.
- When it finds no newer setup file, its box now shows three short steps, the download page's link, and buttons: OPEN THE DOWNLOAD PAGE (opens this page in your web browser), COPY THE LINK and OK.
- To update: 1. Open the download page. 2. Download the setup file into your Downloads folder. 3. Click the UPDATE icon.
- The FAQ answer "How do I update" has the same steps, and the glossary explains the UPDATE icon.

**VCFI:** the same, with the steps and buttons in French, German, Spanish and Chinese.

**Helper add-ons:** VCF 337, VCFI 254 (unchanged).

**Tested:** the new UPDATE box in the author's own setup. All 244 core commands still fire.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `7E73C7E8A59F6F13E88E3286F25E47276506E1C8709C3E5FDB61F7FA741C87B1`
- VCFI.SETUP.exe: `95918D816307B818F34ACA0EF5951F0AFE46B14866D6B1229E1AF1D02ECD5892`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.490 / VCFI 0.10.475: German Gegner for every enemy command

Published 2026-12-15 15:55 US Mountain Standard Time

**VCFI: German "Feind" is now "Gegner" everywhere**
- Target nearest enemy: **Gegner**. Last enemy: **letzter Gegner**. Previous enemy: **vorheriger Gegner**. They now match "Gegner suchen" and "nächster Gegner" from the last update, and none of them sounds like Freund.
- Your own words still win: if you typed your own words for one of these commands, they stay as they are.

**VCF** is unchanged: the same 0.10.490 as the last release.

**Helper add-ons:** VCF 337, VCFI 254 (unchanged).

**Tested:** all 244 core commands still fire. The new German words are **not tested by voice yet**.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `C701C8D7AA8769F98F6B9703E3818196C3EF70E674E26660F6752B58ED066EA5`
- VCFI.SETUP.exe: `6119C1F109D49863C3B0D20616DAE7564CD598644F24F369B9B7444B04B87797`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.490 / VCFI 0.10.474: better German default words

Published 2026-12-15 15:51 US Mountain Standard Time

**VCFI: better German default words** (from a German-speaking tester, thank you)
- Find foe and next foe: **Gegner suchen** and **nächster Gegner** (Feind sounded too much like Freund, so the friend and foe commands got mixed up).
- Healthstone: **Heilstein** (shorter than Gesundheitsstein).
- Voice shrink and voice expand: **Stimme einklappen** and **Stimme ausklappen**. They fold the MIC IS box down to its header bar and open it again; the old words read like making the voice quieter or louder.
- Your own words still win: if you typed your own words for one of these commands, they stay as they are. Otherwise the new words work as soon as you update.

**VCF** is unchanged: the same 0.10.490 as the last release.

**Helper add-ons:** VCF 337, VCFI 254 (unchanged).

**Tested:** all 244 core commands still fire. The new German words are **not tested by voice yet**.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `C701C8D7AA8769F98F6B9703E3818196C3EF70E674E26660F6752B58ED066EA5`
- VCFI.SETUP.exe: `8DD4AF5904413F4A1763E789A418C0981DCD38F7AE49E10BF9AD0EEF79D70C4E`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.490 / VCFI 0.10.473: FAQ: your own shortcuts and the shared map

Published 2026-12-15 11:14 US Mountain Standard Time

**FAQ (both)**
- "Does GO TO use the map that comes with VCF?" now also says: a shortcut you walk yourself is used whenever it is shorter than the shipped way, and a way you have walked 3 times is preferred. What you walk stays on your PC.
- That answer no longer says "Not tested in the game yet": the shared map is in use in the author's game.

**VCFI:** the same change in French, German, Spanish and Chinese.

**Helper add-ons:** VCF 337, VCFI 254 (unchanged).

**Tested:** all 244 core commands still fire.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `C701C8D7AA8769F98F6B9703E3818196C3EF70E674E26660F6752B58ED066EA5`
- VCFI.SETUP.exe: `71168CD1B82B021B645FF51861C21D88AA3517F3223F938B47516DE33C2A307F`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.489 / VCFI 0.10.472: SCAN AND REPAIR checks the marker size and MapWise route kind; FAQ up to date

Published 2026-12-15 11:03 US Mountain Standard Time

**SCAN AND REPAIR (both)**
- It now also checks the marker's size (SMALL, AVERAGE or LARGE) and the kind of MapWise route (ON FOOT, FREE ONLY or FASTEST). Only a value VCF cannot use is put right; your own valid choices stay as they are.

**FAQ (both)**
- The VCF MARKER answer is shorter and up to date: the marker works in WoW Forever, and MapWise shows its own markers only when it leads because GO TO does not know the way yet.
- The SCAN AND REPAIR answer lists what it checks for GO TO.

**VCFI:** the same changes, with the new text in French, German, Spanish and Chinese.

**Helper add-ons:** VCF 337, VCFI 254 (unchanged).

**Tested:** the SCAN AND REPAIR test in a throwaway folder on both (a bad marker size is put back to AVERAGE, a valid FASTEST route kind is kept, a second scan finds nothing). All 244 core commands still fire.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `B96F8DDDCF49AD739A65F0BC2F4BBE568D7A0666AD824105E17F4660FCB0F26D`
- VCFI.SETUP.exe: `22017E740A508E4562497420404D5F8253298F129AF34201A5C9E83A755A5A24`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.487 / VCFI 0.10.470: VCFI gets the marker fixes and LEARN MY QUIET VOICE

Published 2026-12-15 01:48 US Mountain Standard Time

**VCFI catches up with VCF 0.10.487**
- The VCFI MARKER: the same fixes that made the VCF MARKER show in WoW Forever. The game's pin is read back the way MapWise does, the distance is checked with the game's own world positions, and the pin goes back on until you arrive. For now, once per trip the VCFI messages box says how the marker is doing ("VCFI MARKER: ..."). This is temporary.
- LATE NIGHT MODE: LEARNING MY QUIET VOICE in LEARN MY WORDS, and your sleep phrase (voice off) at night when Windows was unsure but the second listener clearly heard it. Used only while LATE NIGHT MODE is ticked.
- FAQ, glossary and the new screen text in French, German, Spanish and Chinese (simplified and traditional). The VCFI MARKER lines in the game are in English for now.

**VCF** is unchanged: the same 0.10.487 as the last release.

**Helper add-ons:** VCF 337, VCFI 254.

**Tested:** the marker pretend-game tests and the start cue on the VCFI helper (all pass); the night voice off test on VCFI (all pass, none of 33 of the author's own other commands put it to sleep); the quiet voice test on VCFI: none of 73 recorded barks and mouth sounds got through, and LATE NIGHT MODE off is unchanged. All 244 core commands still fire. **VCFI is not tested in the game yet.**

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `A657D1B3A98D04EFA6AE5E524F5D46D702545F84F32B79A4D604C30CD3D2D6F0`
- VCFI.SETUP.exe: `ED068BAD3E893DA7EC1819303F386BD2ECE965FB3727198891E7BBE1B22BFC92`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.487 / VCFI 0.10.469: the VCF MARKER shows in WoW Forever, LEARN MY QUIET VOICE

Published 2026-12-15 01:21 US Mountain Standard Time

**VCF MARKER now shows in WoW Forever (VCF)**
- The marker never showed in Forever: VCF placed the game's pin, then read it back in a way Forever does not answer, thought it was gone, and took it away again. VCF now reads the pin back the way MapWise does, and the marker shows. Tested in the author's game.
- The same fix lets HOT AND COLD notice a pin you put on the map yourself.
- When the game says the pin's place on the screen is not valid, VCF now checks its distance against the game's own world positions, as MapWise does.
- For now, once per trip the VCF messages box says how the marker is doing ("VCF MARKER: pin placed ...", "shown on the screen"). This is temporary and goes in a later update.

**LATE NIGHT MODE (VCF)**
- LEARNING MY QUIET VOICE: a tick box in LEARN MY WORDS. Say your commands as quietly as you do at night, and VCF learns how quiet you are, the pitch of your quiet voice and how much voice each word has quietly. Used only while LATE NIGHT MODE is ticked; your daytime learning is not changed, and barks, mouth sounds and noise are still blocked.
- With LATE NIGHT MODE ticked, your sleep phrase (voice off) also goes through when Windows was unsure of it but the second listener clearly heard it. It never wakes VCF.
- At night the "ignored" line in the MIC IS box now also says why.

**VCFI** is unchanged: the same 0.10.469 as the last release. These changes come to VCFI next.

**Helper add-ons:** VCF 337, VCFI 253.

**Tested:** pretend-game tests for the marker (the old helper gives the exact line seen in the game, the new one keeps the pin) and the marker in the author's game; a test with the author's own recorded voice made night-quiet: none of 73 recorded barks and mouth sounds got through, and LATE NIGHT MODE off is unchanged. All 244 core commands still fire. LEARN MY QUIET VOICE and the night voice off are **not tested in the game yet**.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `A657D1B3A98D04EFA6AE5E524F5D46D702545F84F32B79A4D604C30CD3D2D6F0`
- VCFI.SETUP.exe: `84CEA1C4B75298520C09B9F611734DE1165977046D520EA22273BA8F85A60833`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.483 / VCFI 0.10.469: start cue for GO TO, marker size, marker pin fixes

Published 2026-12-15 00:16 US Mountain Standard Time

**GO TO: the start cue**
- At the start of a trip, if you are not facing the way, the turn ting plays at once from the side to turn to: one ting for a small turn, two for 60 degrees or more. Once you face along the path, ON THE RIGHT WAY plays. After that the tings work as before.

**VCF MARKER**
- Size by voice and on the MIC IS box: say marker small, marker average or marker large, or tick it on the MIC IS box. It changes at once and is kept.
- How the marker places the game's pin, copied from how MapWise does it: it no longer gives up when WoW Forever hides the in-game navigation setting, it finds a map that accepts the pin (a city's zone if the city refuses it), the pin is put back if the game removes it before you arrive, and a failed try is tried again after 2 seconds. VCF goes first; MapWise leads only where GO TO does not know the way. The pin is dropped at "Destination reached".
- **Known issue:** the marker is still not showing in our own game test. This is being worked on.

**Both:** the same changes in VCF and VCFI. FAQ, glossary and Control Panel text updated (VCFI in its languages).

**Helper add-ons:** VCF 334, VCFI 253.

**Tested:** pretend-game tests for the start cue and the pin (all pass in both), and the earlier ting tests give the same tings as before. All 244 core commands still fire. The start cue is **not tested in the game yet**.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `5208521414AF35BAB617387FC957EC6AC755B9F38AC77D4ED2A1EBAAC509DEC7`
- VCFI.SETUP.exe: `84CEA1C4B75298520C09B9F611734DE1165977046D520EA22273BA8F85A60833`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.479 / VCFI 0.10.467: the itinerary and MapWise lines in your language (VCFI)

Published 2026-12-14 21:28 US Mountain Standard Time

**VCFI: THE ITINERARY and the MapWise lines in your language**
- The in-game GO TO lines added in VCFI 0.10.466 are now in French, German, Spanish, Chinese (simplified and traditional) and Japanese: the trip steps ("go to the flight master in ...", "fly to ...", "in ..., go to ..."), "you are at the flight master", "you are in ...", the lines for a place across the sea, and the MapWise lines.
- "Destination reached" is now also read aloud in your language, not only shown.

**VCF** is unchanged: the same 0.10.479 as the last release.

**Helper add-ons:** VCF 330, VCFI 251.

**Tested:** a pretend-game trip in every language: the plan, the step at the flight master, landing, and a place across the sea, all in the right language, with English unchanged. All 241 core commands still fire. **Not tested in the game yet.**

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `A36140B28A732E498AA434104372A557BEE51F77B18BBD20500AC1CF26DF5700`
- VCFI.SETUP.exe: `81BC6828EF45457982711E18A01A5BF7E8C0DB26AC762358638563C3AE6175FB`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.479 / VCFI 0.10.466: THE ITINERARY, the VCF MARKER wedge, MapWise when GO TO has no path

Published 2026-12-14 21:00 US Mountain Standard Time

**GO TO: THE ITINERARY, for a place in another town (both)**
- When you choose a place in another town, GO TO works out from VCF's own map whether a flight, a boat or a zeppelin gets you there quicker than walking, and gives you the steps, for example: 1, go to the flight master in The Crossroads. 2, fly to Ratchet. 3, in Ratchet, go to Bank.
- The steps are said once and read aloud, and shown in the tooltip box for 15 seconds with the step you are on marked. Each step is said again as you reach it: at the flight master "fly to Ratchet", and when you land "you are in Ratchet". Then GO TO lights the path to the place.
- SHOW AS I GO uses only what that character found itself: nothing from your other characters, the map that comes with VCF, or MapWise.
- SHOW IT ALL uses every ride any of your characters took, with the map that comes with VCF. A flight is still only suggested between flight points that character knows.
- VCF learns a character's flight points when it opens a flight master's map, and learns a flight, boat or zeppelin when anyone takes it. A ride is only suggested when it saves at least a minute. The times it compares are rough guesses.
- Which ways a trip may use is your choice, in the Control Panel (Settings > Go to) and in Setup: ON FOOT (no flights, boats or zeppelins), FREE ONLY (boats, zeppelins and the tram, never a paid flight) or FASTEST (paid flights too). ON FOOT is ticked to start.
- New FAQ ("What is THE ITINERARY, for a place in another town?") and glossary entry (THE ITINERARY).

**GO TO: the VCF MARKER (both)**
- The ring on the game screen is replaced by a wedge, like a slice of pie, with its 45-degree tip pointing the way to go.
- Its own colour picker (separate from the path colour) and three sizes: SMALL, AVERAGE and LARGE.

**GO TO with MapWise, if you have it (both)**
- MAPWISE WHEN GO TO HAS NO PATH (ticked to start): when GO TO knows no walked way to a place yet, MapWise leads you there and the GO TO tings follow its line. GO TO keeps learning, and takes over with its own line as soon as it knows the way. If you stop MapWise or pick another route in it, VCF leaves it alone.
- MapWise follows your ON FOOT / FREE ONLY / FASTEST choice.
- MapWise is only used with SHOW IT ALL, never with SHOW AS I GO. It is never needed: without it GO TO works as before.

**Voice: "move up one", "move down one", "move left one" and "move right one" now each move one step (both).** Before, Windows could hear "move up one" as "move up twenty".

**Fixed:** unticking USE THE VCF MAP TOO on its own now reaches the game.

**The map that comes with VCF and VCFI** is remade from the author's latest play.

**VCFI:** all the new screen text is in French, German, Spanish and Chinese. The new in-game GO TO lines (the itinerary steps and the MapWise lines) are still in English.

**Helper add-ons:** VCF 330, VCFI 250.

**Tested:** pretend-game checks for the itinerary (Show as I Go never borrowing, unknown flight points left out, boats and zeppelins across the sea, each step as you reach it, saving a flight master's map), the MapWise hand-off with and without MapWise, and the marker's pointing, colours and sizes. All 241 core commands still fire. **Not tested in the game yet.**

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `A36140B28A732E498AA434104372A557BEE51F77B18BBD20500AC1CF26DF5700`
- VCFI.SETUP.exe: `30134A9973F5059F748C51EB805155AE3C942314F66DEBCA338FBFE6B77AA3F7`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.475 / VCFI 0.10.462: Show It All uses the map that comes with VCF too

Published 2026-12-14 15:52 US Mountain Standard Time

**GO TO: Show It All now uses the map that comes with VCF and VCFI too (both)**
- With Show It All, GO TO shows your own finds and the map that comes with VCF (or VCFI) together, so places, NPCs and walkways you have not found yet are filled in. Before, it was one or the other: your own learning, or (with learning unticked) the shipped map alone.
- Where both know the same place or NPC, your own wins.
- Your walkways and the shipped ones join wherever they meet within about a yard, so a path can start on your streets and carry on along the shipped ones.
- The shipped map is never written into your own saved map, and SHARE MY MAP never sends it back: your file holds only what you walked.
- The first time GO TO needs a town, the two are joined a little at a time so the game does not stutter. A big city takes about two seconds, and until then your own walkways are used. What you walk after that is added every 10 seconds.
- New tick box USE THE VCF MAP TOO (USE THE VCFI MAP TOO in VCFI), under Show It All in the Control Panel's Go to section, and a question in Setup under GO TO. Ticked to start, for all characters. Untick it to use only your own map.
- Show as I Go never uses it, nor does a character set to show only the places it found itself. With "Learn paths from my own exploration" unticked, GO TO still uses only the shipped map.
- The shipped map is made from the author's own play, grows with each release, and is not complete.
- FAQ ("Does GO TO use the map that comes with VCF?") and glossary lines added (SHOW IT ALL, SHOW AS I GO, USE THE VCF MAP TOO).

**VCFI also gets MARK MY SPOT and SHARE MY MAP** (from VCF 0.10.474): the coordinates saved with your marks, and the SHARE MY MAP tick box in its checkered frame, with the new text in French, German, Spanish and Chinese, and the in-game GO TO lines in Japanese too. Shared files go to the same address; the email text stays in English.

**Helper add-ons:** VCF 328, VCFI 248.

**Tested:** the join with the real shipped map and a copy of the author's own saved map: the author's saved map stayed exactly the same; a made-up new player's short walk joined onto the shipped walkways; their own place won over the shipped one; new walking was added; the tick box turns it off. No step of the join took more than about 5 ms. **Not tested in the game yet.**

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `E0C5A7CF716195E96EBBA8878E72955B6EB63068BA8636C9EAC8CA1F5B03C8B8`
- VCFI.SETUP.exe: `74A0EC2C0CA4D78DA2390182D8407AF9E938A19E20B8159F440ADB4D0E9D0CDB`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.474 and VCFI 0.10.460: MARK MY SPOT with map coordinates, SHARE MY MAP

Published 2026-12-14 15:18 US Mountain Standard Time

**MARK MY SPOT (VCF)**
- A new line near the top of the GO TO list: name the spot where you stand, by the letter pad or dictation. Handy for a quest giver out in the wilds that is not in any town.
- The zone, the area and the map coordinates are saved with each of your marks, for example "Mulgore, Bloodhoof Village, 46.2 58.7": the same numbers the minimap and coordinate add-ons show. They are shown beside the mark in the Place list, and said when you save it.
- MARK WHERE I STAND WITH MY OWN NAME is still at the bottom of the Place list too.

**SHARE MY MAP (VCF, new, off to start with)**
- A tick box on the MIC IS box, in a checkered frame so it stands out, and the same tick box in the Control Panel's Go to section.
- Ticked, VCF makes one file of what GO TO learned (walkways, places, NPCs and creatures), opens your email to vcfireports@gmail.com with the subject filled in, and opens the folder with the file picked. Drag the file into the email and press Send. Windows cannot attach it by itself, and VCF never sends anything on its own.
- Never in the file: your own marks, other players, flights, your character names, your account name or your voice.
- You may write a name in the email to be credited with. A name may be left out if it could be offensive or disturbing, or would break Blizzard's rules for add-ons.
- Every file is checked before anything goes into the map that comes with VCF. A walkway is added only where someone else has walked it too, so one wrong file cannot change the map.
- FAQ ("How can I help build the GO TO map?") and glossary lines added.

**Helper add-ons:** VCF 327, VCFI 246 (unchanged).

**Tested:** the share file made from a copy of the author's own map (an exact copy of the map parts, with a test mark left out); the checking with made-up files (two people agreeing, one alone, impossible jumps, a made-up place name); the tick box and its frame on screen. **Not tested in the game yet**, and not yet with a real player's file.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `1E4CC7098DFD229B88F2677BB5CF47CD84E6B8A2721565136E6194F9F58C7CB8`
- VCFI.SETUP.exe: `CABF779B58DC36E07EFF292E85A1DB87C771FD3F7E649983572F68F84A464176`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.472 and VCFI 0.10.460: LATE NIGHT MODE, box size at once, SCAN AND REPAIR for GO TO

Published 2026-12-14 05:30 US Mountain Standard Time

**LATE NIGHT MODE (new, off to start with)**
- A tick box on the MIC IS box, for when you speak more quietly than usual, late at night for example. The same tick box is in the Control Panel (Settings > Listening) and in setup; all three always show the same.
- Off: VCF hears and blocks exactly as before. Nothing changes.
- On: the automatic volume may go up to 48 times instead of 16, and a quiet command goes through when its pitch is your own voice, even if the second listener heard nothing. VCF follows your quieter voice within a few commands. Background noise, barks and mouth sounds are still blocked.
- It needs LEARN MY VOICE (your pitch) and the second listener. FAQ and glossary lines added.

**Box big / box average / box small change the open box at once**
- Changing the box size now redraws any open VCF box straight away (the flight list, quests, the spellbook, a copied tooltip and the rest), so no ESCAPE is needed first.

**Smaller only in Edit Layout** (from VCF 0.10.471 and VCFI 0.10.459, which were not put on GitHub)
- "Smaller" works only while Edit Layout is on. Before, it could shrink the tooltip box when it was heard by mistake.

**GO TO tings with MapWise: no tings without a line**
- MapWise keeps its route after its own navigation is stopped or paused, but then draws no line. The tings that follow MapWise's route now stay quiet then, as the FAQ says. ARRIVED still plays when MapWise says you got there.

**SCAN AND REPAIR covers GO TO**
- It now checks that the helper in each game folder is the one this VCF has, with all of its tings sound files, and puts it in again if not.
- It checks the GO TO settings (the tings' octave, speed and volume, and the colours of the path, the guessed parts, THE HOP and the hot and cold dot). Only a value VCF cannot use is put right; your own choices stay as they are.

**Helper add-ons:** VCF 326, VCFI 246.

**Tested:** LATE NIGHT MODE with the author's own recorded takes made as quiet as a late night, and their recorded barks and mouth sounds just as quiet (none got through); off was checked to change nothing. Box size changes and the MapWise tings in a pretend game. SCAN AND REPAIR on a copy of a game folder with an old helper and missing tings. **Not tested in the game yet.**

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `FB65F6F0114E5B99569030C50EF27655205F5B0DFE2BD97E620C7276C2B78F27`
- VCFI.SETUP.exe: `CABF779B58DC36E07EFF292E85A1DB87C771FD3F7E649983572F68F84A464176`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.470 and VCFI 0.10.458: one ting for a lean, two for a corner

Published 2026-12-12 11:43 US Mountain Standard Time

**GO TO TINGS: a lean or a corner**
- TURN NOW now tells you how sharp the turn is. One ting from that side is a gentle turn (a lean, under 60 degrees). Two quick tings from that side is a corner (60 degrees or more), where you turn hard.
- Left and right both work this way, and so do the tings that follow MapWise's route. Your octave, speed and volume apply to both.
- FAQ, glossary and settings text updated, in VCFI in French, German, Spanish and Chinese too.

**VCF no longer closes when a save is busy**
- After a reload VCF can save a character twice within a second. If Windows still held the file, VCF closed. Now it waits a moment and tries again, and if the file stays busy it notes that in its log and keeps running. (Also in VCF 0.10.469 and VCFI 0.10.457, which were not put on GitHub.)

**Helper add-ons:** VCF 324, VCFI 244.

**Tested in a pretend game:** one ting for 40 and 50 degree turns, two for 70, 90 and 120 degrees, left and right. **Not tested in the game yet.**

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `79FAC0A3E1ACBC7511F57371684BC1DE530ED33E6032AC9994D936103946FCA0`
- VCFI.SETUP.exe: `36584DE3B08C8B1C118B18C7C49524BFA45CB969D9E56F62D89576482DE65BD7`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.468 and VCFI 0.10.456: GO TO follows the lines you walk, in VCFI too

Published 2026-12-11 12:43 US Mountain Standard Time

**GO TO follows the lines you walk**
- GO TO now learns your walks as exact lines, a point about every yard, instead of squares. Two streets side by side never join, so a maze stays a maze.
- A line is only learned where you really moved. Pushing against a wall or a pole adds nothing.
- Lines are learned only inside towns and dungeons, so the saved file stops growing once your towns are walked.
- The path is chosen again every yard you move, so it keeps up at any speed, mounted or in travel form.
- A way you have walked 3 times is SETTLED: GO TO uses it over anything walked only once or twice. Walking within 2 yards of the line you are on counts as that same line. Old lines are kept, never deleted, but they lose to settled ways.
- When your walked ways do not join up, GO TO leads along them as far as they go and crosses only the shortest unwalked gap between them (30 yards at most), drawn in the guess colour. Inside one walked way nothing is ever crossed.
- ONE SHARED MAP: every character uses the same learned map. With Show As I Go, a character only sees the parts it has walked itself. Older saved files that kept a copy per character are turned into the shared map by themselves.
- Battlemasters now count for a town, as do inns, banks, flight masters (bat handlers, wind riders, gryphon and hippogryph masters), trainers, auctioneers, repair NPCs and weapon masters.

**Seeing and hearing the path**
- TURN NOW now plays at the corner.
- The minimap path lines are half as thick, and the dashes march steadily toward the place.
- THE GLOW: a ring on the game screen at the next corner of the path, at MapWise's distances (the next real corner at least 12 yards ahead, else 45 yards ahead on a straight). If MapWise is leading you, it keeps the ring.
- THE HOP: when another walked way close by is much shorter, it is drawn too, in its own colour (pick it in the Control Panel and in Setup). It may cross a wall, so it is only shown: the tings and the distance follow the safe way.

**Your own marks out in the wilds** (also in VCF 0.10.468, but missing from its note)
- HOT AND COLD: a cowbell in your headphones leads you to one of your own marks where GO TO draws no path, and to the game's own map pin. It starts within 400 yards and clanks faster the closer you get, from the left, ahead or the right, and goes deeper when you head the wrong way. One dot on the minimap for your mark, in its own colour. Its own tick box, on to start.
- PLOT ON THE MAP: once you have chosen a place or a mark, the first GO TO list can put the game's own map pin there.

**Tested in the game:** the left, right and ahead tings, and paths in Orgrimmar. **Not tested in the game yet:** the glow, the hop, settled ways, crossing gaps, hot and cold, and plotting on the map. VCFI as a whole is not tested in the game yet.

**FAQ and Glossary** are updated for all of this, in VCF and in VCFI. The new lines GO TO shows inside the game are in English in VCFI for now.

After installing: /reload twice.

**Helper add-ons:** VCF 323, VCFI 243. Their code is in the add-on-code folder of this page.

**Credits.** When MapWise (by MaeX78, CurseForge project 1727454) is installed and turned on, GO TO reads its route and its list of dungeon entrances in the player's own game; no MapWise code or data is included. GO TO was first inspired by MapWise's lighted routes, and the glow's distances follow MapWise's. GO TO can also read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `C04A06EB43754C499C5F4640F161F0407177FC539FB43F064E2003DECD1CB1D1`
- VCFI.SETUP.exe: `9D82E463851496C1F075F69A1F17A68F9636A8390C60ED2CEED91DF57A489E75`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.468: GO TO follows the lines you walk, settled ways, gaps, the glow and the hop

Published 2026-12-11 12:26 US Mountain Standard Time

**GO TO follows the lines you walk**
- GO TO now learns your walks as exact lines, a point about every yard, instead of squares. Two streets side by side never join, so a maze stays a maze.
- A line is only learned where you really moved. Pushing against a wall or a pole adds nothing.
- Lines are learned only inside towns and dungeons, so the saved file stops growing once your towns are walked.
- The path is chosen again every yard you move, so it keeps up at any speed, mounted or in travel form.
- A way you have walked 3 times is SETTLED: GO TO uses it over anything walked only once or twice. Walking within 2 yards of the line you are on counts as that same line. Old lines are kept, never deleted, but they lose to settled ways.
- When your walked ways do not join up, GO TO leads along them as far as they go and crosses only the shortest unwalked gap between them (30 yards at most), drawn in the guess colour. Inside one walked way nothing is ever crossed.
- ONE SHARED MAP: every character uses the same learned map. With Show As I Go, a character only sees the parts it has walked itself. Older saved files that kept a copy per character are turned into the shared map by themselves.
- Battlemasters now count for a town, as do inns, banks, flight masters (bat handlers, wind riders, gryphon and hippogryph masters), trainers, auctioneers, repair NPCs and weapon masters.

**Seeing and hearing the path**
- TURN NOW now plays at the corner.
- The minimap path lines are half as thick, and the dashes march steadily toward the place.
- THE GLOW: a ring on the game screen at the next corner of the path, at MapWise's distances (the next real corner at least 12 yards ahead, else 45 yards ahead on a straight). If MapWise is leading you, it keeps the ring.
- THE HOP: when another walked way close by is much shorter, it is drawn too, in its own colour (pick it in the Control Panel and in Setup). It may cross a wall, so it is only shown: the tings and the distance follow the safe way.

**Tested in the game:** the left, right and ahead tings, and paths in Orgrimmar. **Not tested in the game yet:** the glow, the hop, settled ways and crossing gaps.

**FAQ and Glossary** are updated for all of this.

After installing: /reload twice.

**Helper add-ons:** VCF 323, VCFI 242. Their code is in the add-on-code folder of this page.

**Credits.** When MapWise (by MaeX78, CurseForge project 1727454) is installed and turned on, GO TO reads its route and its list of dungeon entrances in the player's own game; no MapWise code or data is included. GO TO was first inspired by MapWise's lighted routes, and the glow's distances follow MapWise's. GO TO can also read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `C04A06EB43754C499C5F4640F161F0407177FC539FB43F064E2003DECD1CB1D1`
- VCFI.SETUP.exe: `3D88A8EB513EA00C723493E079AD62B51282D1A1621A8C6948FA75105203EE20`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.461 and VCFI 0.10.455: GO TO is now for towns and dungeons, with tings for MapWise

Published 2026-12-09 23:30 US Mountain Standard Time

**GO TO is now for towns and dungeons**
- MapWise, in my opinion, is the best for long haul travel and quest help indication. GO TO is meant to be easy-to-use pathing in towns, plus audio cues for MapWise, fingers crossed, to make it even more accessible, if you choose to have the MapWise add-on installed and turned on too.
- GO TO works without MapWise. Without it, you just get no pathing out of town.
- A town is a capital city or a dungeon (the whole map), or a named area where you have learned an inn, a bank, a flight master (bat handlers count), a class or profession trainer, an auctioneer, a repair NPC or a weapon master. Examples are The Crossroads, Brill and Razor Hill. GO TO learns walkways and draws the path only inside towns.
- A place in another town: GO TO tells you which town it is in, and the path lights up by itself when you walk into that town.
- Out in the wilds, GO TO tells you how far away a place is and which way, with no path.

**Removed**
- On foot / Public transport, leading you from map to map, and the straight-line warning. Planning over flights, zeppelins and boats is gone too. Everything you learned before is kept in your saved file, nothing is deleted.

**New**
- MARK WHERE I STAND WITH MY OWN NAME, in the Place list: spell the name on the letter pad or use dictation. It shows in Place and in Search.
- DUNGEONS, in the first GO TO list: the dungeons you know and where their entrances are (how far and which way). With Show It All and MapWise, every dungeon MapWise knows is listed too.
- Inside a dungeon, the way out and each boss are learned by themselves and shown on the minimap and in the Place list.
- TINGS WITH MAPWISE (on to start, just under GO TO TINGS): the GO TO tings follow the route line MapWise draws on the minimap, not its markers on the screen, while MapWise leads you. Not during flights, zeppelins or boats.
- Creatures are still learned everywhere. The Bestiary says where they are, with no path.

**Not tested in the game yet:** the MapWise tings, and the path inside dungeons (it needs the game to give your position there).

**FAQ and Glossary** are updated for all of this, and VCFI has them in your language.

After installing: /reload twice.

**Helper add-ons:** VCF 315, VCFI 242. Their code is in the add-on-code folder of this page.

**Credits.** When MapWise (by MaeX78, CurseForge project 1727454) is installed and turned on, GO TO reads its route and its list of dungeon entrances in the player's own game; no MapWise code or data is included. GO TO was first inspired by MapWise's lighted routes. GO TO can also read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `C206621D55912CD66DE913333434B102B603F79B3BF813A3128FE74676562E3F`
- VCFI.SETUP.exe: `3D88A8EB513EA00C723493E079AD62B51282D1A1621A8C6948FA75105203EE20`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.460 and VCFI 0.10.454: fewer commands you never said, Back keeps your place, the click box at the top

Published 2026-12-09 19:04 US Mountain Standard Time

**Fewer commands you never said**
- When Windows hears a command but is under 90% sure, and the WORD FINGERPRINTS match the sound to a different command, the command is now sent only if the second listener hears it too. In testing, talk about the GO TO list was heard as "get that" and "place bot", and those closed the list.
- In the author's log this check would have stopped 17 commands that were never said, and let through both real commands in the same situation. Only these doubtful commands wait for the second listener, about a third of a second; every other command works as before.
- It needs WORD FINGERPRINTS and the second listener switched on. Without the second listener, commands go through as before.
- Commands heard 90% sure or more are not changed by this.

**GO TO: Back returns to where you were**
- Back now returns to the page and line you chose from, even several lists deep. Before, it went to the start of the list, and some lists are long.

**CLICK ON THE GAME SCREEN at the top**
- The box that says CLICK ON THE GAME SCREEN now sits at the top of the game window instead of the middle, same size, so you can still see the screen while typing in another window.

**Glossary and the WORD FINGERPRINTS tick box** now describe the doubtful command check, in both, and VCFI has them in your language.

After installing: /reload twice.

**Helper add-ons:** VCF 314, VCFI 241. Their code is in the add-on-code folder of this page.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `9E1516E9A45B4CDC845A447BFE31E992BAED39AE9517F66F789E1429FFAB59B7`
- VCFI.SETUP.exe: `C9D9F76A2EBC52A746ACF40059D1CA85770D343E8202CFC9827F02F93C72ADB0`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.459 and VCFI 0.10.453: creatures grouped by type, tings match the minimap, no blocks in a fight

Published 2026-12-09 18:21 US Mountain Standard Time

**GO TO: creatures grouped by what they are**
- In GO TO's Place list, creatures of the same type now share one line: Greater, Ornery and Fleeting Plainstrider are all under Plainstrider, and Savannah Highmane and Savannah Huntress are under Lion.
- The type comes from what the creature is in the game data, not from a guess at its name. Every Kolkar is under Centaur, and the Kolkar Packhound is under Hyena.
- Choose the type, and each spot starts with its kind: "Ornery, level 17, The Barrens, 340 yards".
- A type shows once you have seen two kinds of it. The list knows the creatures of the original game by their English names.

**GO TO: a warning on a straight line**
- When GO TO knows no walked way to a place yet, it says so as the path starts: "no walked way is known yet: this is a straight line, and it can cross dangerous ground".

**GO TO TINGS**
- TURN NOW now comes from the same side the lighted path turns on the minimap. Before, coming in at an angle could give a ting from the wrong side.
- TURN NOW plays half a second before the turn (about 3.5 yards at a run). Before, it was a quarter second.
- On a straight line, when GO TO does not know the way yet, the tings stay quiet. ARRIVED and "Destination reached" still play.

**Fixed: blocked in a fight**
- The helper no longer asks the game how close a creature is during combat. The game forbids that in a fight, and it caused "blocked" messages.

**FAQ, glossary and Setup** are updated for all of this, in both, and VCFI has them in your language.

After installing: /reload twice.

**Helper add-ons:** VCF 313, VCFI 240. Their code is in the add-on-code folder of this page.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `977C7AE017AB9119EEAE210732D372664F53F2218B26B0490CA4B9685A0ADD80`
- VCFI.SETUP.exe: `43F33792D21F112A96B1FC4DCE96F977E1B9D49CE46B090116ACF7C56FD5F729`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.458 and VCFI 0.10.452: GO TO creature spots with levels, 100 yards to find a path, dungeon maps

Published 2026-12-09 17:03 US Mountain Standard Time

**GO TO: creatures to hunt, with their levels and where they are seen**
- Choose Place in GO TO and the creatures seen in that zone are listed with their levels, for example "Plainstrider, level 3 to 5, 4 spots".
- Choose one and a second list shows every spot where it has been seen, in every zone, with the level and the town: the zone you are in first, nearest first, with the yards.
- Choose a spot and the path stops about 40 yards short, saying "Plainstrider seen here", so you are about in range of a ranged attack without running into them. A herd can spread out, so some may be closer.
- Sightings less than 100 yards apart count as one spot. Each creature keeps up to 10 spots in each zone; an 11th replaces the oldest.
- A creature far above your level shows a skull in the game. GO TO keeps the level of the character who saw the skull ("skull when seen at level 12"). Once any of your characters sees its real level, that level shows for everyone, and a lower character seeing the skull later never changes it back.
- Creatures learned before this version have only their last spot and no level. New sightings fill in as you play.

**GO TO: finding the way back to a path**
- Out in the wilds, GO TO now looks about 100 yards around you for a walked way to start on (it was 16 yards), so a player who has run off to hunt is led back along a real path instead of a straight line.

**GO TO: dungeons (not tested yet)**
- Dungeon maps are now learned and led like any zone, each floor its own map. It only works if the game gives your position inside the dungeon, and that has not been tested yet.

**GO TO: the map that comes with VCF and VCFI**
- It now includes the creatures and NPCs list. Before, only an older list was copied into it.
- The helper now records each zone's real size once. From the next releases on, the shipped map is tidied zone by zone: loops walked while searching and second lanes beside a road are taken out wherever a shorter known way joins the same ends. The only way to anywhere always stays, and your own saved map is never changed. In this release no zone is tidied yet, because no sizes were recorded before it.

**VCFI: screens in your language**
- 51 FAQ answers that showed in English are translated again, and so are the new GO TO lines in the game, the new FAQ answers and glossary entry, a few setup and test window lines, and 85 command names in the Control Panel.

**FAQ and glossary:** four new GO TO answers (creatures, skulls, 100 yards, the tidied map) and the glossary entry GO TO CREATURE SPOTS, in both.

After installing: /reload twice.

**Helper add-ons:** VCF 310, VCFI 237. Their code is in the add-on-code folder of this page.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `665D01579D8B250411E78DEBF184C23970513114245E7540862CFED738430156`
- VCFI.SETUP.exe: `3E7745D319D905B11687E9C9F614943A545D35832322AE7746338AA1AEB81443`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash "<path to the file>"`

---

## VCF 0.10.457 and VCFI 0.10.451: Japanese players read English in the game

Published 2026-12-09 16:07 US Mountain Standard Time

**VCFI 0.10.451: Japanese players read English in the game**
- There is no Japanese version of the game, so Japanese players read it in English. Everything they read from VCFI in the game now stays English too, and only what they say is Japanese.
- The tick box "the box under the outline and the VCFI chat lines in the language I speak" no longer shows when the speaking language is Japanese, and Japanese is never sent to the game, even if the box was ticked before. An English game may not be able to draw Japanese letters, and an empty box where instructions should be helps no one.
- French, German, Spanish and Chinese keep the tick box.
- The FAQ answer "In which language does the helper write in the game?" says this, in every screen language.
- VCF is unchanged: 0.10.457 is still the current one.

After installing: /reload twice.

**Helper add-ons:** VCF 308, VCFI 235 (unchanged). Their code is in the add-on-code folder of this page.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `DE8AAEDF8B987B5721628B7DE25FF1298FE84A379672CC198BB017175C62D0BC`
- VCFI.SETUP.exe: `1690B01AEE0B26D1C6D8389B8A951529F89D013EAFFE75F0E80DCA04AADEBFDD`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

---

## VCF 0.10.457 and VCFI 0.10.450: the new GO TO lines in your language

Published 2026-12-09 15:58 US Mountain Standard Time

**VCFI 0.10.450: the new GO TO lines in your language**
- The GO TO lines added in VCFI 0.10.449 showed in English in the game. They are now in French, German, Spanish, Simplified Chinese, Traditional Chinese and Japanese: the PARTY OR RAID, FRIENDS and GUILD MATES sections, THE WAY WITH A DROP (or A SWIM) and ALL ON LAND, the flight, zeppelin and boat lines ("Take the flight to ..."), the trip plan, and the yards line.
- The services at the top of a place's list show their type in your language and are sorted by those words.
- VCF is unchanged: 0.10.457 is still the current one. Everything new in VCF 0.10.457 and VCFI 0.10.449 is in the release notes below this one.

After installing: /reload twice.

**Helper add-ons:** VCF 308, VCFI 235. Their code is in the add-on-code folder of this page.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `DE8AAEDF8B987B5721628B7DE25FF1298FE84A379672CC198BB017175C62D0BC`
- VCFI.SETUP.exe: `917FDA80055ED475A64EAE31512BFA243D178075F52D4CB6AFF6B006504B6A10`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

---

## VCF 0.10.457 and VCFI 0.10.449: GO TO keeps learning, better paths, flights and boats, the new place list

Published 2026-12-09 15:48 US Mountain Standard Time

**GO TO, in both VCF and VCFI**
- **It keeps learning.** A big zone like The Barrens or Durotar could fill up at 8,000 learned spots, and after that nothing new you walked was kept. Each zone now holds up to 60,000. Flights, zeppelins and boats can hold 1,000 links, one place name up to 50 spots (the oldest goes first), and a trip is planned over up to about 2,100 stops.
- **Better paths.** GO TO only leads along ways your characters have walked or swum themselves, and takes the SHORTEST of them, so the paths get better as you play. A ledge you fell or jumped down is a way down only. When the best way has a drop or a swim and an all-on-land way is known too, the list asks: THE WAY WITH A DROP (or A SWIM) or ALL ON LAND, each with its length.
- **Flights, zeppelins and boats.** Each one you take is kept as a link between its two stops, and works both ways. PUBLIC TRANSPORT plans the whole trip over the links you know, one after another, and says which one to take at each stop.
- **Turn signals.** TURN COMING UP is gone: in twisty places the turn ahead kept changing. TURN NOW plays right at the turn, not before it, so you do not turn into a rail, a tree or a boulder. ON THE RIGHT WAY, WRONG WAY and ARRIVED are as before. The spoken line now says only the place and the yards.
- **The list of a place,** each row with its town: first the services that place has (inn, mailbox, auction house, bank, flight masters, trainers, repairs and tradesfolk), alphabetical by type, then name, then town. Then the creatures, then the named NPCs, each alphabetical.
- **PARTY OR RAID, FRIENDS and GUILD MATES** are their own sections, to find them in a crowd. They are kept only while you play: a reload or logout clears them, and they are never saved.
- **A smaller saved file.** Once, at the first login with this version, the helper removes saved friend and guild mate spots, places it once learned from other players' pets ("Name's Pet"), and pet and totem names. Your NPCs, places and paths stay.
- **The map that comes with VCF and VCFI** (for players who untick "Learn paths from my own exploration") is refreshed, with flight, zeppelin and boat links.
- The FAQ and glossary say all of this.

After installing: /reload twice.

**Helper add-ons:** VCF 308, VCFI 234. Their code is in the add-on-code folder of this page.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `DE8AAEDF8B987B5721628B7DE25FF1298FE84A379672CC198BB017175C62D0BC`
- VCFI.SETUP.exe: `D3C88D06026444078A0F15E5CA681CCF5E7ADB7747678523E127520DB89FD5BB`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

---

## VCF 0.10.449 and VCFI 0.10.448: clean virus scans for both

Published 2026-12-08 21:22 US Mountain Standard Time

**VCF 0.10.449: a cleaner virus scan, nothing else changed**
- The VCF 0.10.448 installer got 6 of 68 on VirusTotal. Five of those were one scanner (BitDefender, which Arcabit, Emsisoft, GData and VIPRE also use) making a guess from patterns ("Heur", short for heuristic); the sixth was CTX. None named any real malware.
- The cause was the order the files are packed in the installer. VCF now packs them in the same order VCFI already did. The program, its files and the helper add-on are exactly as in 0.10.448.
- VCFI is unchanged: 0.10.448 is still the current one.
- Everything new in 0.10.448 (JUST FOR FUN CHALLENGE & EXPERIMENT, LEARNING MY PET, faster LOOT, and more) is in the 0.10.448 release notes below this one.

**Virus scans (VirusTotal)**
- VCF.NET.SETUP.exe (0.10.449): 0 of 67 security vendors flagged it (one more, Rising, timed out). https://www.virustotal.com/gui/file/01826d55f90c4ed1f2c2c0e003529bebf7f8206f028c9ad3e58ad049fed242b5
- VCFI.SETUP.exe (0.10.448): 0 of 68 security vendors flagged it. https://www.virustotal.com/gui/file/4eef0a2b3f1a608bae66f5fe24ad4a07dd378ab56d6faa5d3364d3054149ee52

**Helper add-ons:** VCF 301, VCFI 233 (unchanged). Their code is in the add-on-code folder of this page.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.


**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `01826D55F90C4ED1F2C2C0E003529BEBF7F8206F028C9AD3E58AD049FED242B5`
- VCFI.SETUP.exe: `4EEF0A2B3F1A608BAE66F5FE24AD4A07DD378AB56D6FAA5D3364D3054149EE52`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

---

## VCF 0.10.448 and VCFI 0.10.448: JUST FOR FUN CHALLENGE & EXPERIMENT (more voices, even your pet)

Published 2026-12-08 18:14 US Mountain Standard Time

**JUST FOR FUN CHALLENGE & EXPERIMENT: more than one voice, or your pet, on one character**
- Up to 4 voices can command one character from one PC and one microphone, for example a couple, a small group, or a family and their dog.
- It may not work well. Every extra voice lets more unwanted sounds through, and a dog seldom barks the same way twice. It is a challenge and an experiment, just for fun.
- **Another person:** in the Control Panel, under VOICE PROFILE, click NEW VOICE PROFILE and give it their name. With that profile in use, they do LEARN MY WORDS. Pick your own profile again, then tick ALSO LISTEN FOR next to their name (up to 3).
- **Your pet:**
  1. Open LEARN MY WORDS.
  2. Tick LEARNING MY PET.
  3. Pick the command (type it in LEARN ONE), and your pet barks for it 6 times. You do not click while it barks; each sound is one take.
  4. Your pet stays blocked, as always, until you want to play with it: then tick ALSO LISTEN FOR next to your pet under VOICE PROFILE. Untick it and your pet is blocked again. Its learned barks stay saved for next time.
- For a pet, what words Windows thought it heard does not matter: the command is the one whose takes the sound is nearest to.
- A sound nearer your own words than your pet's takes counts as you. Only your own voice learns as you play.
- Your recorded DOG BARKS & OTHER UNWANTED NOISES are never removed by any of this. Your pet's command barks may be there too; they are set aside only for your pet, and only while it is ticked.
- Checked outside the game with real recorded barks: with the pet unticked, none got through; ticked, most of its barks became its command, and the person's own commands went through as often as without it. Not yet tried in the game.

**Other changes since 0.10.444**
- **LOOT goes at once, like JUMP.** In background noise the one-sound check was stopping LOOT while fishing. Both are time critical, so they no longer wait for the second listener.
- **JUMP and LOOT are not held up by the mouth sound check** unless there is almost no voice in them at all.
- **Fewer near copies of noises.** Once 30 of a kind are kept (barks, or mouth sounds), a new one that is nearly the same as one already kept is not saved, because it teaches nothing new. Any that sound different are still saved.
- **Trainer tooltips** in the mirrored tooltip now show the level a skill needs and its cost, in words.
- VCFI: some FAQ answers showed in English; they are now in every language VCFI has.
- FAQ and glossary updated. VCFI has all of this, with the new screen text in French, German, Spanish and Chinese.

**Helper add-ons:** VCF 301, VCFI 233. Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.


**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `3F01E29189D6B5C286354F924A23811E9BA4D2BEC6F1BB342DF4E776036A3B44`
- VCFI.SETUP.exe: `4EEF0A2B3F1A608BAE66F5FE24AD4A07DD378AB56D6FAA5D3364D3054149EE52`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

---

## VCF 0.10.444 and VCFI 0.10.444: GO TO TINGS

Published 2026-12-08 15:22 US Mountain Standard Time

**GO TO TINGS: sounds that tell you where to turn**
- While GO TO leads you, sounds in your headphones tell you where to turn, from the side of the turn. Left and right only.
- TURN COMING UP: three rising tings, about a second before the turn, at your own speed (walking, running or riding).
- TURN NOW: one higher ting at the turn.
- ON THE RIGHT WAY: a happy chord from the middle, once you are heading along the path again.
- WRONG WAY: a deep tone while you head away from the path.
- ARRIVED: a short fanfare, then "Destination reached" as before.
- Small bends and zigzags make no sound.
- On to start with. It has its own tick box, GO TO TINGS, in the Control Panel, Settings, Go to, and in Setup under GO TO.
- Choose the octave (LOWER OCTAVE, MIDDLE OCTAVE or HIGHER OCTAVE), the speed (NORMAL SPEED, FASTER or FASTEST: only the timing gets quicker, the notes stay the same) and the volume (QUIETER and LOUDER, 10% to 150%). Each change plays the tings on your PC so you can hear it.
- The game uses a change after a /reload.
- **The first time:** start VCF (or VCFI) so it puts the new helper in the game, then close the game and start it again once, so the game finds the ting files.
- The tings play on the game's Sound Effects channel, so its effects volume matters too. Best with headphones.

- FAQ and glossary updated. VCFI has all of this, with the new screen text in French, German, Spanish and Chinese.
- These changes were checked outside the game, not yet in it.

**Helper add-ons:** VCF 300, VCFI 232. Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `A448DAFDCB7C1AD4F042602D26F2F2FEF5011F84E4B3218DC01EC3BA105DE1BA`
- VCFI.SETUP.exe: `70D47BF449D1220629112A7510E7EC2A4B62932F551B031B98290671CB86281D`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.443 and VCFI 0.10.443 (Learning My Voice: READY per word and your trouble words)

Published 2026-12-08 13:09 US Mountain Standard Time

**Learning My Voice: a new tab in the Control Panel**
- See how far VCF has learned YOUR voice, word by word. Each word shows READY (VCF knows how you say it: your word fingerprints picked it at least 29 of the last 30 times you used it in play), LEARNING (for example LEARNING 18 OF 22), or NOT LEARNED (no fingerprints yet).
- The first time, it fills in from the last 14 days of your logs, so you do not start from zero.
- This shows what VCF has learned. It does not change what VCF does.
- The same counts are in LEARN MY WORDS, next to each word you type in. LEARN ALL now skips READY words, so your time goes on the words that still need it.
- Needs WORD FINGERPRINTS ticked (FULL FEATURES ticks it).

**Your trouble words**
- YOUR TROUBLE WORDS lists the words that gave trouble in the last 14 days, worst first, READY words included: words VCF stopped and you had to say again within a few seconds, and words your fingerprints often did not pick.
- Quick repeats of a word that went through (such as autorun) never count, and nothing said while dictating counts.
- LEARN MY TROUBLE WORDS learns them all, worst first. Or click one word to learn just that one. Learning a word again starts its count again.
- On the Learning My Voice tab and in LEARN MY WORDS. LEARN MY WORDS, RECORD MY VOICE and the tick boxes are on the new tab too, and stay on the Listening tab as before.

**RECORD MY VOICE**
- DOG BARKS is now called DOG BARKS & OTHER UNWANTED NOISES. Anything you record there is used the same way: a command that sounds more like your recording than like your own voice saying it is not sent. Recordings you already made keep working.

- FAQ and glossary updated. VCFI has all of this, with the new screen text in French, German, Spanish and Chinese.
- These changes were checked outside the game, not yet in it.

**Helper add-ons:** VCF 299, VCFI 231 (unchanged). Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `99CD410CE4A6BFC090034FDCD3489EA3050219D89587A0795249B52646258881`
- VCFI.SETUP.exe: `1EFB9B8FF0D5F505B4ED12184402E4A1A700548CF3D1382FBF810EB5EEDA961C`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.440 and VCFI 0.10.440 (loot is no longer dropped as a mouth sound)

Published 2026-12-08 03:40 US Mountain Standard Time

**Loot**
- A clear "loot" could be dropped when it sounded closer to your recorded mouth sounds than to your own takes of it. Now, when the second listener hears "loot" itself, it goes through. This applies to every command, not just loot, and only when you use RECORD MY VOICE.
- The second listener sometimes writes "loot" as "glute"; that now counts as loot, as "lute" already did.
- Your recorded mouth sounds are still stopped (all 20 in the test).

**GO TO (VCF)**
- GO TO now also accepts "go two" and "go too" as "go to". VCFI already had this.

- These changes were checked outside the game, not yet in it.

**Helper add-ons:** VCF 299, VCFI 231 (unchanged). Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `71B2F41DFFB3D4A73AB6421264C763BED369E66462E4E439708112F06836E484`
- VCFI.SETUP.exe: `D22B598E4224E275097B39026A50000850F6FE3DF0B7F09EC9E845BB7B11B57D`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.439 and VCFI 0.10.439 (VCFI catches up)

Published 2026-12-08 03:31 US Mountain Standard Time

**VCFI catches up with VCF**
Everything VCF gained since 0.10.424 is now in VCFI too:
- The loudness floor that follows your voice, so quiet background talk does not set off GO TO, assist or foe.
- Voice profiles, one per person, mic or headset, with NEW VOICE PROFILE and START FRESH.
- FULL FEATURES: one tick box for every listening check, in the Control Panel and in setup.
- WORD FINGERPRINTS: LEARN MY WORDS has you say each word 6 times, with LEARN ONE, LEARN ALL and LEARN MY FIGHT WORDS.
- The finer vowel check.
- RECORD MY VOICE: optional, opt in only. The recordings stay on your PC, and SAVE A REPORT never includes your voice.
- The mouth sound check, so a bite, a chew or a sip does not press a command.
- GO TO opens only when the second listener hears "go to" too, and shows one line per learned spot, nearest first.
- Jump goes at once, without the one-sound wait.
- Pet Attack on hunters and warlocks, with two phrases in every language (for example "pet attack" and "sic em" in English, "familier attaque" and "à l'attaque" in French).
- The new screen text is in French, German, Spanish and Chinese. A few log lines stay in English.

**Limits, said plainly**
- In Chinese and Japanese, the mouth sound check's "other words" stop and GO TO's second-listener check are off for now, because the second listener can write the same word in a different script and would block real commands.
- GO TO now also accepts "go two" and "go too" as "go to" in VCFI. VCF gets the same fix in its next build.
- These changes were checked outside the game, not yet in play with VCFI.

**Helper add-ons:** VCF 299, VCFI 231. Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `6CE8ED18C38E8B0057618B39FB500E9B294C9563947EDF80FFB7693E54546F59`
- VCFI.SETUP.exe: `8CACA05D4E6E5D2C036AE15219392ACBA89E57DBB98613A16DB79F22509855F1`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.439 and VCFI 0.10.423

Published 2026-12-07 23:00 US Mountain Standard Time

**Fewer commands set off by noise and talk**
- A loudness floor that follows your voice: a phrase far quieter than your recent commands does nothing unless the second listener hears the same words. This stops GO TO, assist and foe being set off by background sound.
- Mouth sound check: a command with almost no voice in it, like a bite, a chew or a sip, goes through only when the second listener hears words in it that are like the command. "Okay" no longer presses Attack.
- GO TO opens only when the second listener hears "go to" too, so talk no longer opens the list.
- Jump goes at once, without the one-sound wait, because it is used while moving.

**Your own voice**
- Voice profiles: one per person, mic or headset, with NEW VOICE PROFILE and START FRESH.
- FULL FEATURES: one tick box for every listening check, in the Control Panel and in setup. Ticking a box also ticks what it needs. LEARN MY VOICE is now a choice.
- WORD FINGERPRINTS: LEARN MY WORDS has you say each word 6 times and keeps every take, with LEARN ONE, LEARN ALL and LEARN MY FIGHT WORDS. Words you never did there learn from play too.
- TEST MY WORDS starts with your most used words, and every word it hears correctly teaches the loudness floor.
- The vowel check is finer, and was scaled on real recordings so no more of your own words are stopped.
- RECORD MY VOICE: optional, opt in only. You choose your own words; DOG BARKS and MOUTH SOUNDS keep noises around you. Those recorded noises then stop commands. The recordings stay on your PC, and VCF records only while that window is open. SAVE A REPORT never includes your voice.

**Pets**
- On hunters and warlocks the pet's Attack is now Pet Attack, with the words "pet attack" and "sic em". "Attack" stays your own Attack.

**GO TO**
- A place you learned in more than one spot, like a Hunter Trainer in two towns, now shows one line per spot, nearest first, and leads to exactly the one you choose.
- The shared GO TO map is refreshed.

- The FAQ and glossary say so.
- The newest three changes (jump, the mouth sound check's words, GO TO spots) were checked outside the game, not yet in it.

**Helper add-ons:** VCF 299, VCFI 230. Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `6CE8ED18C38E8B0057618B39FB500E9B294C9563947EDF80FFB7693E54546F59`
- VCFI.SETUP.exe: `D714BF298DBB050622824702A537171D978A838ABC6E83D68C1446FD9BF729A4`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.423 and VCFI 0.10.423 (the hearthstone follows your Hearthstone; eat, drink and potion use whatever is in their slot)

Published 2026-12-05 21:43 US Mountain Standard Time

**The hearthstone follows your Hearthstone**
- The hearthstone word now presses whichever action bar slot your Hearthstone is in, wherever you move it. It no longer says "the hearthstone slot is empty" when the stone sits in another slot.
- With the Hearthstone on no bar at all, the word uses it straight from your bags.
- Its outline on the bars moves with it.
- A Healthstone, or anything else, is never taken for it: the helper knows the Hearthstone by its item number.

**Eat, drink and potion use whatever is in their slot**
- Saying eat, drink or potion presses that slot whatever is in it, any food, drink or kind of potion. Before, the helper sometimes did not recognise what was there and pressed nothing.
- An empty slot still says so. Bandage and mount still check what is in their slot.

**One-sound words in your own voice**
- A one-sound word (drink, eat, loot, foe, self...) needs the second listener to hear it too. When the second listener hears nothing at all but the pitch is your voice, the word now goes through. Before, "drink" was often stopped this way.
- When the second listener hears other words, or the sound is not a voice, the word is still stopped.

- The FAQ, glossary and Control Panel say so. In VCFI the new text is in French, German, Spanish and Chinese (not checked by native speakers).
- Checked outside the game, not yet tried in it.

**Helper add-ons:** VCF 298, VCFI 230. Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `7C3BDDCAFFCD2B92EA2B9F414BECAD0298883A60A2EFD520993C456F48B3388A`
- VCFI.SETUP.exe: `D714BF298DBB050622824702A537171D978A838ABC6E83D68C1446FD9BF729A4`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.422 and VCFI 0.10.422 (VCFI catches up: voice on and voice off need the second listener too)

Published 2026-12-05 11:01 US Mountain Standard Time

**Voice on and voice off need the second listener too (VCFI catches up)**
- Your wake and sleep phrases now go through only when the second listener hears those words too. Background sounds had been waking the mic and putting it to sleep by themselves.
- On from the start, to preserve accuracy. Each costs about a third of a second. The tick box is in the Control Panel, Settings > Listening, under the one-sound words box. It needs Second chance ticked; without the second listener, the phrases work as before.
- If the second listener hears your other phrase instead, nothing happens. VCFI compares with your own wake and sleep phrases, in the language you play in.
- The new text is in French, German, Spanish and Chinese (not checked by native speakers), with a new FAQ answer, "VCFI went to sleep (or woke up) by itself.", and a new glossary word, Wake and sleep check.
- Checked outside the game, not yet tried in it.

**Helper add-ons:** VCF 297, VCFI 229. Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `04F9C2D5D70D9403C686BE3A88D4DCF25111B302316BD5488F3B39095B41B26C`
- VCFI.SETUP.exe: `8780B16C157756F686A535C328F007A78A9328BD08FE38C680E60FC1A343D744`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.422 (voice on and voice off need the second listener too); VCFI stays 0.10.421

Published 2026-12-05 10:48 US Mountain Standard Time

**VCFI is not updated in this release.** Its files here are the same VCFI 0.10.421 as before. VCFI gets this change next.

**Voice on and voice off need the second listener too (VCF)**
- Your wake and sleep phrases (voice on, voice off) now go through only when the second listener hears those words too. Background sounds had been waking VCF and putting it to sleep by themselves.
- On from the start, to preserve accuracy. Each costs about a third of a second. The tick box is in the Control Panel, Settings > Listening, under the one-sound words box. It needs Second chance ticked; without the second listener, the phrases work as before.
- If the second listener hears your other phrase instead (voice off when Windows heard voice on), nothing happens.
- Checked outside the game with spoken test phrases, noise and other words; not yet tried with a real voice in play.

**Also:** the FAQ answer about the colour of the path now mentions the colour for the guessed parts; a new FAQ answer, "VCF went to sleep (or woke up) by itself."; a new glossary word, Wake and sleep check; the GO TO map that comes with VCF grew.

**Helper add-ons:** VCF 297, VCFI 229. Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `04F9C2D5D70D9403C686BE3A88D4DCF25111B302316BD5488F3B39095B41B26C`
- VCFI.SETUP.exe: `B4E642DE8BE64E60E9FE6C0BE320F9147BFCFDD12A9C64BC102DBD3A3A76154D`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.421 and VCFI 0.10.421 (VCFI catches up: GO TO shows walked and guessed parts of the path in different colours)

Published 2026-12-04 17:03 US Mountain Standard Time

**GO TO: walked and guessed parts of the path (VCFI catches up)**
- GO TO now draws the parts of the lighted path you have walked before in the path colour, and the guessed parts (straight lines where you have not walked yet) in a colour of their own, so you can tell which parts are known and which are exploring.
- Choose the guessed colour in the Control Panel, just under the GO TO path colour, or in Setup under GO TO. It starts at #da8436. Reload in the game after changing it.
- Only the drawing changed. The way GO TO picks its route is the same. The more you walk a way, the more of it turns from guessed to walked.
- Climbing, going down and drop warnings keep their own colours.
- The new text is in French, German, Spanish and Chinese (not checked by native speakers). The FAQ answer about the path colour mentions the new colour.
- The GO TO map that comes with VCFI now matches VCF's.
- Checked outside the game, not yet tried in it.

**Helper add-ons:** VCF 297, VCFI 229. Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `2AF227CAAACBBF39E32D6CA46AB6056875B706093CA3B76DF9FEB411FC529656`
- VCFI.SETUP.exe: `B4E642DE8BE64E60E9FE6C0BE320F9147BFCFDD12A9C64BC102DBD3A3A76154D`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.421 (GO TO shows walked and guessed parts of the path in different colours); VCFI stays 0.10.420

Published 2026-12-04 16:46 US Mountain Standard Time

**VCFI is not updated in this release.** Its files here are the same VCFI 0.10.420 as before. VCFI gets this change next.

**GO TO: walked and guessed parts of the path (VCF)**
- GO TO now draws the parts of the lighted path you have walked before in the path colour, and the guessed parts (straight lines where you have not walked yet) in a colour of their own, so you can tell which parts are known and which are exploring.
- Choose the guessed colour in the Control Panel, just under the GO TO path colour, or in Setup under GO TO. It starts at #da8436. Reload in the game after changing it.
- Only the drawing changed. The way GO TO picks its route is the same. The more you walk a way, the more of it turns from guessed to walked.
- Climbing, going down and drop warnings keep their own colours.

**Helper add-ons:** VCF 297, VCFI 228. Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `2AF227CAAACBBF39E32D6CA46AB6056875B706093CA3B76DF9FEB411FC529656`
- VCFI.SETUP.exe: `AC556F422E850A69E410A88C87939E6AA952611664A3D9FF60C6CF99BD3D6367`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.420 and VCFI 0.10.420 (VCFI catches up: more accurate listening, new-character reloads, tooltip box starts big, quest page buttons)

Published 2026-12-03 00:40 US Mountain Standard Time

**VCFI now has everything VCF got from 0.10.394 to 0.10.420.** Checked outside the game; not yet tried in the game with VCFI.

**More accurate: the second listener (VCFI)**
- Second chance now starts ON, and the Whisper speech model (the many-language one) now comes inside the installer (about 148 MB larger). This is done to preserve accuracy.
- One-sound words like loot and foe go through only when the second listener agrees, so background noise and barking dogs are less likely to fire them.
- Untick Second chance for about a third of a second more speed.

**New characters (VCFI)**
- The installer has a BEFORE YOU PLAY page: turn on the game's Text to Speech before you enter the game, then reload twice after the zone introduction.
- A new character gets a box in the game asking for reload 1 of 2, then reload 2 of 2, with first steps, after the game's opening scenes. In VCFI it shows the player's own command words and the spoken words for reload in the game's language.
- Reading tooltips aloud, and reading ore and herbs aloud, now start ON for new players. Existing settings are not changed.
- Setup's last page and the installer's last page say to reload twice.

**CLICK ON THE GAME SCREEN, the tooltip box, the quest log, screen readers (VCFI)**
- The box that says to click on the game screen when the game is not in front.
- The tooltip box starts at box big; white titles and a Say line on every outlined thing.
- START MOVE works on a quest's own page (Back, Abandon, Share, Track).
- Colour pickers, the command list, WHAT WAS HEARD and KEY TEST have names a screen reader can read.

**Also:** a new Previous Friend command, the GO TO map that comes with the helper grew, and the new screen and helper text is in French, German, Spanish and Chinese (the helper's in-game lines in Japanese too).

**Helper add-ons:** VCF 296, VCFI 228. Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `D284C6856123F4496D504BAB1DF8ED43B61A05F3340D0D13CC97B819F6F1B21B`
- VCFI.SETUP.exe: `AC556F422E850A69E410A88C87939E6AA952611664A3D9FF60C6CF99BD3D6367`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.420 (more accurate listening, new-character reloads, tooltip box starts big, quest page buttons); VCFI stays 0.10.393

Published 2026-12-03 00:21 US Mountain Standard Time

**VCFI is not updated in this release.** Its files here are the same VCFI 0.10.393 as before. VCFI gets these changes next.

**More accurate: the second listener (VCF)**
- Second chance now starts ON, and the Whisper speech model now comes inside the installer (about 148 MB larger). This is done to preserve accuracy.
- One-sound words like loot and foe go through only when the second listener agrees, so background noise and barking dogs are less likely to fire them.
- Untick Second chance for about a third of a second more speed.

**New characters (VCF)**
- The installer has a BEFORE YOU PLAY page: turn on the game's Text to Speech before you enter the game (if the SPOKEN add-on is on, its voices are used where it has them), then reload twice after the zone introduction.
- A new character gets a box in the game asking for reload 1 of 2, then reload 2 of 2, with first steps. It waits until the game's opening scenes and voiced lore have finished.
- Reading the outlined thing's tooltip aloud, reading other tooltips aloud, and reading ore and herbs aloud now start ON for new players. The FAQ says how to turn each one off. Existing settings are not changed.
- Setup's last page and the installer's last page now say to reload twice.
- Tried in the game: the first-login box and both reloads.

**CLICK ON THE GAME SCREEN (VCF)**
- When the game is not the window in front and VCF is listening, VCF draws a box over the game telling you to click on the game screen. It only tells; it never takes the mouse or keyboard. It goes away when the game is in front. Seen in the game.

**The tooltip box (VCF)**
- It now starts at box big. Say "box average" or "box small" to change it.
- Every title in the box is white, and every outlined thing has a Say line telling you what to say. No grey text.

**The quest log (VCF)**
- On a quest's own page (Back, Abandon, Share, Track), START MOVE now works and outlines each button; SELECT presses it. Before, it said there were no quests. Tried in the game: it works.
- On the list of quests, the tooltip box now says you can also say abandon quest, share quest or link quest right there.

**Screen readers (VCF)**
- Colour pickers, the command list, the WHAT WAS HEARD list and the KEY TEST button now have names a screen reader can read. Checked with Windows' own accessibility reading, not yet with a screen reader in use.

**Also:** a short word is heard a little sooner, the FAQ has more glossary links, and the GO TO map that comes with the helper grew.

**Helper add-ons:** VCF 296, VCFI 227. Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `D284C6856123F4496D504BAB1DF8ED43B61A05F3340D0D13CC97B819F6F1B21B`
- VCFI.SETUP.exe: `A4C833FF3638267E7569D7B247FB3C3E0332121E222C4AAF2FA6B6676855C530`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.393 and VCFI 0.10.393 (a quest reward can be chosen by voice; the talk command is removed)

Published 2026-12-02 18:49 US Mountain Standard Time

**Fixed: choosing a quest reward (VCF and VCFI)**
- When a quest offers several rewards, saying "select" on the one you moved to now picks it in the game, and "complete" hands the quest in with that reward. Before, the outline moved but the game did not register the choice, and it said "You must choose a reward."
- Tried in the game with VCF: it works. VCFI has the same change, checked outside the game only.

**Removed: the "talk" command (VCF and VCFI)**
- The word "talk" is no longer a command. A short word like it can be set off by room noise. "Loot" and "shop" stay, and they press the same game key.
- A character that already has a sheet keeps an old "talk" entry that is simply not used any more. A few lines of help text may still say to say "talk": say "loot" or "shop" instead.

**Also:** the GO TO map that comes with the helper grew.

**Helper add-ons:** VCF 282, VCFI 227. Their code is in the add-on-code folder of this page.


**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `0CB941CB292EDDEEE7FC9350D89FDBB8B5AA3E232E82A6962768238C7A31E9B0`
- VCFI.SETUP.exe: `A4C833FF3638267E7569D7B247FB3C3E0332121E222C4AAF2FA6B6676855C530`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.391 and VCFI 0.10.391 (talking to an NPC can no longer raise the tooltip error)

Published 2026-12-02 03:07 US Mountain Standard Time

**Fixed ahead of time: talking to an NPC (VCF and VCFI)**
- When you talk to an NPC, GO TO reads their title (for example "Flight Master") to learn where they stand. Like the target in 0.10.390, it did this by filling a hidden tooltip of its own, which could raise the same "secret number value" Lua error. It now reads the title as plain text from the game. GO TO learns the same things as before.
- Neither helper fills a hidden tooltip with a person or creature anywhere any more.
- Checked outside the game (both helpers load with the same Lua version the game uses, and titles are read correctly). Not yet tried in the game.

**Helper add-ons:** VCF 281, VCFI 226. Their code is in the add-on-code folder of this page.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `3250C515BE822259938886D1FFE3DCE6E422AA72AF865C74A8553EA80AAD3623`
- VCFI.SETUP.exe: `AEB7EA87ABBF4B6BE28F7D6D39BBC9BCF046C8F723653E7BD1A09DA090F23937`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.390 and VCFI 0.10.390 (target buzz and Lua errors fixed, VCFI Helper loads again)

Published 2026-12-02 03:00 US Mountain Standard Time

**Fixed: a buzzing sound and a flood of Lua errors while something is targeted (VCF and VCFI)**
- About once a second, the GO TO feature reads the title of what is near you (for example "<Flight Master>") so it can learn where people are. It did this by filling a hidden tooltip of its own with your target. That hidden tooltip has a health bar, and the game does not let add-on code fill a target's health in, so the game raised an error every second while you had a target ("attempt to compare local 'value' (a secret number value, while execution tainted by ...)"). For the author this was heard as a buzzing sound that stopped when the target was cleared, and after enough errors the game offered to disable add-ons.
- The title is now read as plain text from the game, with no hidden tooltip and no health bar. GO TO learns the same things as before.
- The big tooltip copy no longer asks to be told about changes inside the game's own target tooltip. It still copies your target's tooltip when it appears.
- Confirmed in the game by the author for VCF: the buzzing stopped and no new errors were written down. VCFI has the same change, not yet tried in the game.

**Fixed: the VCFI Helper did not load (VCFI only)**
- Since 0.10.384 the VCFI Helper add-on was one name over a limit of the game's Lua language (at most 200 top-level names in one file), so the game very likely refused to load it at all, and VCFI voice commands that need the helper did nothing. Two lines now keep a counter inside the add-on's own table instead; it behaves the same and the file loads cleanly when checked with the same Lua version the game uses. If you use VCFI and voice commands did not work since 0.10.384, please update and reload twice.

**Helper add-ons:** VCF 280, VCFI 225. Their code is in the add-on-code folder of this page.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `40C3EABD67BE4BFDCA532323E67D1C4DB44185BA7F2A97035A6030720B9223D5`
- VCFI.SETUP.exe: `BF94B895CBAA6E14ABDEE0CD4172F1F7F57BD0E0BD515E2A3A35052EA05971FE`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.389 and VCFI 0.10.389 (the small in-game VCF Guide add-on)

Published 2026-12-01 01:42 US Mountain Standard Time

**A small in-game guide: VCF Guide (VCF and VCFI)**
- A new, separate add-on, ZenVCFGuide ("VCF Guide"), is put into the game's AddOns folder together with the helper, if it is not there yet. Type /vcfguide (or /vcfhelp) in the game for a short guide: what VCF is, the first steps, the commands worth trying first, and what to do if it does not answer. A last page checks whether the VCF Helper or VCFI Helper is loaded.
- It is text only. It saves nothing, changes nothing, needs nothing and shows no web address. In English, French, German, Spanish, Chinese and Japanese (the translations are the author's own and not yet checked by native speakers).
- VCF and VCFI never write into it afterwards, and never replace a copy that is already there, so an update from CurseForge (where it is being submitted) cannot clash with them. The game must be restarted once to find a new add-on; /reload is not enough.
- Its code is in the add-on-code folder of this page.

**Helper add-ons:** unchanged (VCF 278, VCFI 224).

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `9A8EF4FB6E02A2FF3392CBDD0FE71A77BD788B581E70F62C3F8BD2B05681D4DD`
- VCFI.SETUP.exe: `9ED79E8254563F043E973843BFFDD412BE2E028DF6015FFC23F52FB9F82BB8BD`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.388 and VCFI 0.10.388 (set-up made easier: do the reloads for me, ready check, update link)

Published 2026-12-01 00:34 US Mountain Standard Time

**Setup made easier (VCF and VCFI)**
- **Do the reloads for me.** A button in Setup and a clickable "NEXT" line on the MIC IS box. It brings the game to the front, reloads, waits for the game to save and brings your character in; if the program needs the hidden keys it asks you once on the screen, waits for the game to finish loading, and does the second reload itself. A first-time player no longer has to count reloads. It needs the game running with a character logged in, and it has not yet been tried by anyone but the author.
- **Is everything ready?** A new Setup page that checks: the game is found, the helper add-on is in the game and up to date, a character is included, the game has loaded the newest helper, and the hidden keys are on. Each line says OK or NOT YET, and the helper line has a button that fixes it.
- **A short game-keys page.** The first page of Setup is five short numbered lines instead of five long paragraphs. The long version stays in the FAQ.
- **DO THIS NOW: reload after you log in.** The installer's last screen (in bold), the READ ME FIRST file, the Setup, and a notice in the game's big tooltip place (for a character VCF has not seen yet, for two minutes) all say to RELOAD after logging in, so VCF can see the character and put its name on the MIC IS box. Type /RELOAD in the chat box, or say "voice update reload" then "yes do that", or click the /RELOAD button on the MIC IS box.
- **How to update, upfront.** A "Check for updates (GitHub)" button and a one-line how-to on the MIC IS box under the author's links, a HOW TO UPDATE block at the top of the READ ME FIRST file, and the same three steps on Setup's last page.

**Credits**
- The credits now say that an early working copy of the add-on code (a commit labelled 0.10.354) briefly included NPC data made from Questie. It was never in any release or installer, it was removed in 0.10.355, and nothing of Questie's is included now.

**VCFI:** all the new text is in French, German, Spanish and Chinese (my own translations, not yet checked by native speakers).

**Helper add-ons:** VCF 278, VCFI 224. After installing, /RELOAD twice (or use the new button).

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `5036158DC172DF3C7E169B441E42A1160DDBE5E3CB190515DE10765DC9A5332B`
- VCFI.SETUP.exe: `1E2FF98EDCB0391F5984F3C1710B76D940C04B690A248AB8ADCEDD3A25422642`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `260574E3F1174C09EA6653E83DAE65B16B764B50DE4CBF57E49C751C7538B095`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `A6B2079F76A96C7F117512CC4E9CD3A690DA4111366A368039CB73D41E3F192F`

**Virus scans (VirusTotal)**
- VCF.NET.SETUP.exe: 0 of 65 security vendors flagged it. https://www.virustotal.com/gui/file/5036158dc172df3c7e169b441e42a1160ddbe5e3cb190515de10765dc9a5332b
- VCFI.SETUP.exe: 0 of 66 security vendors flagged it. https://www.virustotal.com/gui/file/1e2ff98edcb0391f5984f3c1710b76d940c04b690a248ab8adcedd3a25422642

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.385 and VCFI 0.10.385 (set-up questionnaire, VCFI screens in your language)

Published 2026-11-30 23:48 US Mountain Standard Time

**A set-up questionnaire (VCF and VCFI)**
- A hold-your-hand part at the end of the first-run Setup, for people who find menus hard or do not feel comfortable switching things on. One plain question per screen, with Yes, No, Skip this one and Skip the rest.
- Yes or No is an answer and takes effect. Skip changes nothing, so a person who runs the Setup again keeps what they already chose.
- Each question shows what is set right now. When a Yes needs something else (the speech model download for dictation, or the hidden keys for emotes), it says so and asks "Want to enable that?"; Yes does it right there.
- It asks about: typing by voice (dictation), SPOKEN voices for reading quests, brief tooltips and reading the tooltip aloud, naming ore, herbs and other things in front of you (and reading them aloud), GO TO (what to show, Questie if it is installed, learning as you play, the path colour, the glow size on your arrow), and emotes by voice, with a separate Yes or No for the friendly, reaction, fun and taunting kinds.
- The voice learning step now reminds the player to watch for READY and has a button to turn the voice check ON.
- Everything it sets is also in the Control Panel, and the last screen says so. Skipping the whole questionnaire leaves every setting at its default.

**VCFI: more of the screens in your language**
- The GO TO, dictation and older FAQ answers, the resource groups, the voice check lines and the new questionnaire are now in French, German, Spanish and Chinese. The price, level and coin words the helper shows in tooltips are translated too (and Japanese in the helper).
- The word lists and the translations are the author's own and have not been checked by native speakers, so some wording may need correcting. Please tell us which.

**Helper add-ons:** VCF 277, VCFI 223. After installing, /RELOAD twice.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `9A4A40DF6A29CD6E03BA243B17875D5C1E2A6064CF3389C6F1808176D2AE30B9`
- VCFI.SETUP.exe: `97248C5748BB6F98000698D9C49FBD7401FC1C1A5FB27FF5E3B3DF925C61E08B`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `FE2D56344334F55C584E54BBF71858A185ECB0198783D23971AC9DC276855E8A`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `F43EA404D6270A504FDC3F99AD4E7DB2F1FCC5BB41D8E8FBEEBC2E6E7293C2D3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.384 and VCFI 0.10.384 (tooltip prices and quest levels, no flicker, grouped resource names)

Published 2026-11-30 22:55 US Mountain Standard Time

**Tooltips**
- A quest in the quest log shows its level, like the log's own list: [15] Quest Name. With MOVE the box also has a Level line.
- A vendor item's tooltip shows its price (gold, silver, copper, or the items it costs), with or without MOVE.
- In the Auction House, a hovered item shows the lowest price the game has already loaded for it. VCF sends no searches and buys or bids on nothing.
- The big tooltip box now has a solid background and sits on top, and it no longer flickers when the game hides and shows its own tooltip many times a second (seen in the Auction House).
- The game's "Equipped" comparison boxes are copied beside the big box too, built the same way.

**Buying**
- At a vendor, "select" no longer buys at once. It asks first ("buy X for Y?") and buys when you say select or buy that again within 30 seconds, the same as "buy that".

**Things named in front of you (ore, herbs, chests and more)**
- The list in the Control Panel is sorted into groups: ore and herbs, chests and crates, services (mailbox, barber, portals), things to read, quest objects and other things you can use, and chairs, furniture and scenery.
- Each group has a tick box for the whole group, and each name keeps its own tick box and sound.
- Names sort themselves. A "Move..." button on each name moves it to another group, and "Back to automatic" lets go of it.

**Also**
- The FAQ section about a separate fog and brightness add-on was removed: VCF and VCFI do not use it and are not affected by it.
- VCFI: new screen text from this release shows in English for now.
- Helper add-ons: VCF 276, VCFI 222. After installing, /RELOAD twice.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `A4BB9832D446B9974DC4BE688C23CA05759914AF696AEB8A3FB3003B0423C6F6`
- VCFI.SETUP.exe: `E22427ED3016EB4C4DFE8BE19420F17F8210A7204C23885D9D2A9E530D6359C6`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `FE2D56344334F55C584E54BBF71858A185ECB0198783D23971AC9DC276855E8A`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `F43EA404D6270A504FDC3F99AD4E7DB2F1FCC5BB41D8E8FBEEBC2E6E7293C2D3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.370 and VCFI 0.10.370 (VCFI dictation words in your own language)

Published 2026-11-30 19:11 US Mountain Standard Time

**VCFI: dictation in your own language**
- In a mail or Auction House box, erase, erase one word and clear now work in French, German, Spanish, Chinese (Simplified and Traditional) and Japanese, using the words each language really uses.
- Spoken punctuation (period, comma, question mark, exclamation point, colon, semicolon, open and close quotes) is typed with each language's own marks: French « », German „ “, Chinese and Japanese full-width marks.
- The hints in the dictation box are translated with the same words.
- Tried on sample phrases only, not with real speech. The word lists are the author's own translations and have not been checked by native speakers, so some words may need correcting. Tell us which.

**VCF**
- No change to what VCF does. It is rebuilt only so both numbers match (helper add-on 265).

**Helper add-ons:** VCF 265, VCFI 221 (their text file gained the new hint lines). After installing, /RELOAD twice.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `1647411791B54031C86562613E72ACB1DFFA6051331932363BB45AEC72365722`
- VCFI.SETUP.exe: `4D3204ED1D1F3AF977CD6FE40DE1E055B5C2F0E46CA15419B7CAD38FC06A0A28`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `FE2D56344334F55C584E54BBF71858A185ECB0198783D23971AC9DC276855E8A`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `F43EA404D6270A504FDC3F99AD4E7DB2F1FCC5BB41D8E8FBEEBC2E6E7293C2D3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.369 and VCFI 0.10.369 (GO TO tab, Show as I Go / Show It All, optional Questie fill-in, VCFI caught up)

Published 2026-11-30 18:05 US Mountain Standard Time

**GO TO (EXPERIMENTAL), now in both programs**
- GO TO has a tab of its own in the Control Panel (Settings, Go to). It holds every choice that touches GO TO; the arrow glow, the facing line, the go to command and the read-aloud choices are also offered there, each linked to where it already lives, so changing one changes the other.
- A choice for each character, for THAT character only: Show as I Go (this character's go to shows only what it found itself) or Show It All (everything the account's characters found, and Questie for the rest when it is installed). Every character adds what it finds to one pool for the account.
- Questie is only a fallback and is only read, in the player's own game, when it is installed; VCF and VCFI copy none of its data and change nothing of Questie's or of another add-on that uses it. One lighted path is drawn at a time.
- It works in any zone or town and says the area you are in (The Crossroads, not just The Barrens). A place in another zone, or a long way off in the same zone, asks On foot or Public transport and says how far, which way and what it is near.
- A place list starts with Bank, Inn, Mailbox, Repair, the trainers, then your friends, your guild mates and the other NPCs. A GO TO button on the MIC IS box (also when shrunk), the mouse wheel, one click to highlight and a second to choose, arrow keys, Enter and Escape; Cancel is the top row.

**Also**
- Dictation in mail and Auction House boxes: erase word, spoken punctuation, a big tooltip box with hints, "box big / box average / box small" are not typed, "dictation stop" (English).
- SCAN AND REPAIR finds core commands switched off for one character but on for another; WHAT CHANGED.txt records any command switched off without a click.
- The yes/no boxes say how to give the other answer. The arrow glow can be full, half or quarter size.
- New FAQ entries for GO TO and a FAQ section on fog, night brightness and sound (the author's own ZenSight add-on, which is not part of VCF or VCFI).
- Helper add-ons: VCF 265, VCFI 221. After installing, /RELOAD twice.

**VCFI notes.** The short screen texts of the new GO TO tab are translated in French, German, Spanish and Chinese; the new FAQ entries and some new helper lines are still in English. The spoken erase, clear and punctuation words are English only.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installers.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `78834a10d80bee88d2ff4ef79c59c6bbffbc2ce1ec2e45d366af572baffb250a`
- VCFI.SETUP.exe: `b6d318e39db4bdaf2bb372374df03822d62baf3b8dd14eb4ae3fb38cf11b8f7b`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.362 (GO TO choices have their own section in the Control Panel; VCFI stays 0.10.341)

Published 2026-11-30 16:55 US Mountain Standard Time

- The GO TO choices now have their own section in the Control Panel: Settings, In the game, GO TO. (They were hidden under the Tooltips settings in the Audio tab.) The section holds: go to on or off, learn paths from my own exploration, the path colour, the per-character choice Show as I Go or Show It All, and use pathing even for unknown areas.
- Everything else is as in 0.10.361: Show as I Go and Show It All are for THIS character only; every character adds what it finds to one pool for the account; Questie is only read, only when installed, and only as a fallback; one lighted path at a time.
- The FAQ names the new place of the GO TO choices.
- Helper add-on: VCF 264 (unchanged). After installing, /RELOAD twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `722808a62804e634d2b2a326b674745715637ba411e6f0d160eae6032c095fc1`
- VCFI.SETUP.exe: `d46da45f957130fc5583fc3589d04a24709e0eec347348d213f3e46eb9d367ea`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.361 (GO TO: Show as I Go or Show It All, optional Questie fill-in; VCFI stays 0.10.341)

Published 2026-11-30 16:46 US Mountain Standard Time

- GO TO (EXPERIMENTAL) has a new choice for each character, in the Control Panel under GO TO (pick the character at the top first). It is for THAT character only and changes no other character:
  - Show as I Go: this character's go to shows only the places and NPCs this character has found itself, as it explores.
  - Show It All: this character's go to shows everything the account's characters have found and, when the Questie add-on is installed, fills in the places nobody has found yet from Questie.
- Everything every character finds goes into one pool for the account, so a character set to Show It All can use what the others found. Nobody keeps their finds to themselves; Show as I Go only decides what a character shows.
- Questie is only a fallback and is only read, in the player's own game, when it is installed: VCF keeps learning your own places, NPCs and walkways, and a place you have been to is always your own. VCF copies no Questie data and changes nothing of Questie's or of another add-on that uses it. The list says "from Questie" beside those places.
- Only one lighted path is ever drawn: your own learned route when VCF has one, otherwise a straight line to the spot.
- SCAN AND REPAIR, WHAT CHANGED.txt, the GO TO button and mouse and keyboard use, and the dictation improvements are all as in 0.10.355.
- New FAQ entries for Show as I Go and Show It All and for using Questie; the credits and notices name Questie and MapWise.
- Helper add-on: VCF 264. After installing, /RELOAD twice.

**Credits.** GO TO can read the QuestieDB add-on and Questie (GNU GPL version 3, by Muehe, Logon, TheCrux (BreakBB), Drejjmit, Dyaxler, Cheeq, TechnoHunter, Yttrium and the many other Questie contributors) in the player's own game when it is installed; no part of it is included in VCF. GO TO was also inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used. See THIRD-PARTY-NOTICES in the installer.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `df6ebdb3a124f2143ef60249bfa22576eeb8ca13ba4859b432537fe641cc1a63`
- VCFI.SETUP.exe: `d46da45f957130fc5583fc3589d04a24709e0eec347348d213f3e46eb9d367ea`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.355 (GO TO from your own exploration, keyboard and mouse, dictation punctuation; VCFI stays 0.10.341)

Published 2026-11-30 15:52 US Mountain Standard Time

- GO TO (EXPERIMENTAL) works outside the big cities now: any zone or town is a place it knows, and a small town lists only what is known there. It learns from your own exploration: the places you use, the NPCs you come near and target, and the walkways you walk. It does not use any other add-on's data.
- A GO TO place list starts with Bank, Inn, Mailbox, Repair, the class trainers and the profession trainers, then your friends, your guild mates and the other NPCs. Players who are not friends or guild mates, and pets and companions, are never added.
- A place in another zone asks: On foot or Public transport.
- GO TO has a Cancel row, closes itself after 25 seconds, and steps aside when a game window opens, so it can no longer take your "select".
- GO TO for keyboard and mouse: a GO TO button on the MIC IS box (also when it is shrunk, with its own click area), the mouse wheel, one click to highlight and a second to choose, Up and Down arrows (hold to keep scrolling), Enter and Escape.
- The map that comes with VCF (used when you untick "Learn paths from my own exploration") is TheZenaxa's own exploration, and grows with each release.
- You can choose the colour of the lighted path, and the size of the glow on your arrow (full, half or quarter), in the Control Panel.
- Dictation in mail and Auction House boxes: "erase word" takes off only the last word, spoken punctuation (period, comma, question mark, exclamation point, colon, quotes) is typed, the tooltip box starts big and lists the words to use, "box big / box average / box small" are no longer typed, and "dictation stop" also ends dictation.
- The game's yes/no boxes now say, on each button, how to give the other answer.
- SCAN AND REPAIR also finds core commands switched off for one character but on for another, and switches them on. When VCF switches a command off without a click, it writes WHAT CHANGED.txt in its data folder and says so in the messages box.
- New FAQ section and guide page for GO TO.
- Helper add-on: VCF 260. After installing, /RELOAD twice.

GO TO was inspired by MapWise (version 3.0.11) by MaeX78; no MapWise code or data is used.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `17228155074a9cb4aa69c8ccdd9d5f0f16b7146be060218f7e77dccd489a845f`
- VCFI.SETUP.exe: `d46da45f957130fc5583fc3589d04a24709e0eec347348d213f3e46eb9d367ea`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.341 and VCFI 0.10.341 (GO TO map: first Thunder Bluff walkways)

Published 2026-11-25 16:32 US Mountain Standard Time

- GO TO (EXPERIMENTAL): the map that comes with VCF and VCFI now has its first walkways: Thunder Bluff, including the spiral tower up to the flight master. Players who untick "Learn paths from my own exploration" use it. It grows with each release.
- If GO TO causes any trouble, turn it off in the Control Panel: untick "Go to and the lighted path".
- Helper add-ons: VCF 248, VCFI 220. After installing, /RELOAD twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `4ec6a0fdd2dae836df076460bcc08ee2c23479884bb27a4a6bba4d1e868cf82d`
- VCFI.SETUP.exe: `d46da45f957130fc5583fc3589d04a24709e0eec347348d213f3e46eb9d367ea`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.340 and VCFI 0.10.340 (GO TO says Destination reached)

Published 2026-11-25 16:29 US Mountain Standard Time

- GO TO (EXPERIMENTAL): when you reach the place, it says "Destination reached" with the place's name in the VCF messages box and reads it aloud, then turns the path off. In VCFI it is in your language.
- If GO TO causes any trouble, turn it off in the Control Panel: untick "Go to and the lighted path".
- Helper add-ons: VCF 247, VCFI 219. After installing, /RELOAD twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `89daa577c08994649cc134c1896f6225c3c56ddadce683f6e660b80faf114bea`
- VCFI.SETUP.exe: `4eda934e5c76b0390ddda71bb307e6c6476193c448b652f5f375021591d2c411`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.339 and VCFI 0.10.339 (GO TO in VCFI too, EXPERIMENTAL; numbers match again)

Published 2026-11-25 16:09 US Mountain Standard Time

- VCFI 0.10.329 to 0.10.338: NUMBER SKIPPED WITH INTENTION, so VCF and VCFI carry the same number again.
- VCFI now has GO TO and the lighted path (EXPERIMENTAL), in every language, with everything VCF has: the World, Place, Person and Search list, learning as you play, the per-character choice of your own map or the one that comes with VCF, and the drop warnings. **If it causes any trouble, turn it off in the Control Panel: untick "Go to and the lighted path".**
- Credits: with thanks to MapWise (version 3.0.11) by MaeX78, whose lighted routes on the minimap inspired our own version with a twist. No MapWise code or data is used.
- VCFI's helper add-on is now 218, VCF's is 246. After installing, /RELOAD twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `7e49d3b1aacf154f1210277bdc5f8612c2606967f7c2a04480edaaee5ee4cc2f`
- VCFI.SETUP.exe: `5fc6eff7b5064ebdbc38e8deecb05d63fb81131444154227ded8db4ec0d69273`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.338 and VCFI 0.10.328 (GO TO and the lighted path, EXPERIMENTAL)

Published 2026-11-25 15:55 US Mountain Standard Time

**GO TO and the lighted path (EXPERIMENTAL)**
- Say "go to" for a list: World, Place, Person, Search. Move and select as usual. Search takes the letter pad or dictation, and part of a name is enough.
- Choosing a place lights a path on the minimap (and the big map) from your arrow to it, in the six capitals. The messages box says how far, which way next, and warns of a drop ahead.
- It learns as you play: the places you use, the NPCs near you, the areas and the walkways you walk. Where nothing is learned yet the path is a straight line, replaced as you walk.
- Each character chooses: learn its own map ("Learn paths from my own exploration"), or use the map that comes with VCF.
- **If it causes any trouble, turn it off in the Control Panel: untick "Go to and the lighted path".** Then the helper does nothing at all for it.

**Also in this release**
- After "no" on the game's yes/no box, the outline goes back where it was.
- Auction rows say: select to highlight it, then buy that.
- "Say ..." lines are not read aloud unless you tick "Also read the Say lines aloud".
- Quiet places for names read aloud, and the names choices are no longer indented ("Read every name, everywhere" is last and overrides the rest).

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `cdc22715487a00cd1897dc29f4b7b852f9e6b8eef34681f21051ece3e5d4d7da`
- VCFI.SETUP.exe: `dc9fe61b0a21a6c82f7a7881678285be376983a30c33d57dc54ef7c19d5ddd7c`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.328 and VCFI 0.10.328 (VCFI catches up, numbers match again)

Published 2026-11-25 14:35 US Mountain Standard Time

- VCFI 0.10.320 to 0.10.327: NUMBER SKIPPED WITH INTENTION, so VCF and VCFI carry the same number again.
- VCFI now has everything VCF gained today: dictation into mail and Auction House boxes with the words shown in the tooltip box, spelling, erase and clear, the dictation key, numbers on the letter pads, the "Say ..." lines kept in Brief Mode (not read aloud unless ticked), mail items taken by select, the Auction House buy that shortcut and the outline back after no, quiet places for names read aloud, and the clearer names choices.
- The new screen text and helper lines are translated. VCFI's helper add-on is now version 217. After installing, /RELOAD twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `692d299b51bc095c14ff0936054fa08713a724ed89a57e2ed8b104cddeec12cb`
- VCFI.SETUP.exe: `dc9fe61b0a21a6c82f7a7881678285be376983a30c33d57dc54ef7c19d5ddd7c`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.328 and VCFI 0.10.319 (clearer names choices)

Published 2026-11-25 14:10 US Mountain Standard Time

VCF only. VCFI stays 0.10.319.

- The Control Panel's names choices are no longer indented under one box. "Read every name, everywhere" is now last, on its own, and says it ignores all the choices above (quiet places too). Untick it to use the quiet places.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `692d299b51bc095c14ff0936054fa08713a724ed89a57e2ed8b104cddeec12cb`
- VCFI.SETUP.exe: `3f18ee77ea12031bdfa15894c86ec417a992f9d0dd2251f1b5555409175c1699`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.327 and VCFI 0.10.319 (dictation into boxes, Say lines, quiet places)

Published 2026-11-25 14:00 US Mountain Standard Time

- Dictation into mail and Auction House boxes now works, and the tooltip box shows the words as they are typed.
- While dictating: a letter said by itself spells; letters said at a steady pace join into one word, a long pause starts a new word, and "space" types a space. "erase" takes off the last thing said, "clear" empties the box. In a box, number words become numbers and punctuation is left out.
- A dictation key you choose in the Control Panel starts and stops dictation. It is only for dictation and never changes push to talk.
- The letter pads have a 123 key for numbers and a Letters key back.
- Tooltips: the "Say ..." lines now show in Brief Mode too. They are not read aloud unless you tick "Also read the Say lines aloud".
- Mail: an opened mail puts the outline on its item; "select" or "get that" takes it.
- Auction House: an auction row says "select to highlight it, then buy that". "move right" from a row goes to Buyout. After "no" on the game's box, the outline goes back where it was.
- Quiet places: a list of cities and hubs (ticked to start: the six capitals, The Crossroads, Booty Bay, Gadgetzan, Ratchet) where other players' names are not read aloud. NPCs, friends and guildmates still are. "All names, always" now starts off.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `765faeab49200cf7ac8a8a410853914740e819bfcdeb1b81ae19c51be16c16e5`
- VCFI.SETUP.exe: `3f18ee77ea12031bdfa15894c86ec417a992f9d0dd2251f1b5555409175c1699`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.319 and VCFI 0.10.319 (VCFI catches up, numbers match again)

Published 2026-11-25 01:04 US Mountain Standard Time

VCFI catches up with VCF. Both are now 0.10.319. VCF itself has not changed since 0.10.319.

- VCFI 0.10.302 to 0.10.318: NUMBER SKIPPED WITH INTENTION, so VCF and VCFI carry the same number again.
- VCFI now has everything VCF gained from 0.10.302 to 0.10.319: the reorganised Control Panel, Auction House selling, taking gear off by select, the character window's six tabs, spending talent points, TOOLTIPS: BRIEF MODE with your words in tooltips, the facing line, the one-word Minimap, read tooltip, the vowel check learning from your repeats, and the tidier MIC IS box.
- The new screen text and helper lines are in French, German, Spanish and Chinese, and the helper lines in Japanese.
- VCFI's helper add-on is now version 216. After installing, /RELOAD twice.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `c400a6529ea14b1657b442c1780e25376e2b36bf62f085e2ade4aaa8ba8bdbcb`
- VCFI.SETUP.exe: `3f18ee77ea12031bdfa15894c86ec417a992f9d0dd2251f1b5555409175c1699`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

Check a download in PowerShell: `Get-FileHash <file>`

---

## VCF 0.10.319 and VCFI 0.10.301 (reload reminder for brief mode)

Published 2026-11-24 22:28 US Mountain Standard Time

VCF only. The return point stays VCF 0.10.318 and VCFI 0.10.301.

- After you tick or untick TOOLTIPS: BRIEF MODE, the MIC IS box reminds you, in bold, to /RELOAD once.

**File fingerprints (SHA256)**
- VCF.NET.SETUP.exe: `c400a6529ea14b1657b442c1780e25376e2b36bf62f085e2ade4aaa8ba8bdbcb`
- VCFI.SETUP.exe: `54f260e8d8d7c3ca5c1fe3f0736f1c5f26a695d6963c1897e6cc4b18a36e3a5c`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

---

## VCF 0.10.318 and VCFI 0.10.301 (RETURN POINT: tidier MIC IS box, cleanup)

Published 2026-11-24 22:08 US Mountain Standard Time

This release changes VCF only. VCFI stays at 0.10.301.

**The MIC IS box, tidier (VCF)**
- KEY TEST, KEY CLEANUP and FIND COIN PURSE, the tools you need least often, now share one line of smaller buttons. RENAME AN ITEM, SCAN AND REPAIR and NEW SPELLS stay full size. The box is two lines shorter.

**Cleanup (VCF)**
- Parts nothing used any more are removed from the helper add-on and the program: the old "minimap in" and "minimap out" (the one-key "minimap" replaced them), the game-sound preview that never worked (PLAY stays greyed for game sounds), and fallbacks and notes used only while getting the character window's tabs to work. Old notes are cleared from the add-on's saved data at your next login.
- Nothing you use changes.


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `9a7995c2e66b34f62bbaaafddaacd31fac612dfce6c4c1e045cac60f66d85497`
- VCFI.SETUP.exe: `54f260e8d8d7c3ca5c1fe3f0736f1c5f26a695d6963c1897e6cc4b18a36e3a5c`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

**Virus scans (VirusTotal)**
No security vendor flagged either installer.
- VCF: https://www.virustotal.com/gui/file/9a7995c2e66b34f62bbaaafddaacd31fac612dfce6c4c1e045cac60f66d85497
- VCFI: https://www.virustotal.com/gui/file/54f260e8d8d7c3ca5c1fe3f0736f1c5f26a695d6963c1897e6cc4b18a36e3a5c

---

## VCF 0.10.316 and VCFI 0.10.301 (tooltips brief mode, your words in tooltips)

Published 2026-11-24 21:57 US Mountain Standard Time

This release changes VCF only. VCFI stays at 0.10.301.

**TOOLTIPS: BRIEF MODE (new, VCF)**
- A tick box on the MIC IS box. The same switch is in the Control Panel (Settings > Audio > TOOLTIPS: BRIEF MODE); ticking one ticks the other.
- On: every tooltip is read aloud by its title only, and the outline's box and an action bar button's tooltip show only the title, with your words for it underneath.
- Off: tooltips are shown and read in full.
- The Control Panel section TOOLTIPS READ ALOUD is now called TOOLTIPS: BRIEF MODE; reading aloud is described inside it.

**Your words in tooltips (new, VCF)**
- Under the title of any spell or item you have a voice command for, your own words for it, for example Say "stone claw". Never read aloud.
- Pick their colour in Settings > Colours > YOUR WORDS IN TOOLTIPS.

**The mouse tooltip copy (VCF)**
- VCF's own copy of the tooltip now shows at every tooltip size, also near the action bars. While it shows, the game's own tooltip is made see-through, and it comes back as soon as VCF's copy goes.

**Docs**
- FAQ and glossary brought up to date: Select, Start move, Move my box (move focus), Minimap, Tooltips: brief mode.


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `c3abcd33089b93e67ef02f52988d702f7a8016d8d86c5ea1a9e6a1e49c73f40c`
- VCFI.SETUP.exe: `54f260e8d8d7c3ca5c1fe3f0736f1c5f26a695d6963c1897e6cc4b18a36e3a5c`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

---

## VCF 0.10.314 and VCFI 0.10.301 (the character window's six tabs by voice)

Published 2026-11-24 21:23 US Mountain Standard Time

This release changes VCF only. VCFI stays at 0.10.301.

**The character window's six tabs, by voice (VCF)**
- MOVE now reaches the column of tabs at the right of the character window: Character, Reputation, Skills, Player vs. Player, Currency and Statistics.
- "move right" from the right-hand gear slots reaches them. "move focus" goes there too when your bags are closed; with your bags open it goes to your bags. From the tabs, "move focus" goes back to your gear.
- "select" opens a tab, the same way a mouse click does. Tested in the game on all six.
- Moving inside those panels (the currency list and the others) is not built yet.

**FAQ**
- "Can I take gear off and put it on by voice?" now explains the six tabs and "move focus".


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `cabde8bac66baad8313d45f8a6e0b0f50fba6f5b9ccc5a04ab3988e1ad1968dd`
- VCFI.SETUP.exe: `54f260e8d8d7c3ca5c1fe3f0736f1c5f26a695d6963c1897e6cc4b18a36e3a5c`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

---

## VCF 0.10.309 and VCFI 0.10.301 (spending talent points by voice)

Published 2026-11-24 18:48 US Mountain Standard Time

This release changes VCF only. VCFI stays at 0.10.301.

**Spending talent points by voice (VCF)**
- With the talents open, "start move" says how many unspent talents you have.
- "select" on a talent adds a point: it is marked, not learned yet, and VCF says the new rank.
- Apply Changes is now reached by MOVE: "move down" past the bottom of a tree, then "select" learns the points. Nothing is learned before that, so a wrong pick costs nothing.
- Not yet tested in the game (it needs a free talent point).

**FAQ**
- "Can MOVE go into the talents?" now explains spending a point.


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `1c19ae4042e704d6866f5fb32053f249ababbd42d8023dcbb0acc948067a19aa`
- VCFI.SETUP.exe: `54f260e8d8d7c3ca5c1fe3f0736f1c5f26a695d6963c1897e6cc4b18a36e3a5c`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

---

## VCF 0.10.308 and VCFI 0.10.301 (Auction House selling, character window tabs, gear off by select, vowel check learns)

Published 2026-11-24 18:42 US Mountain Standard Time

This release changes VCF only. VCFI stays at 0.10.301.

**Selling at the Auction House by voice (VCF)**
- MOVE now reaches the Buy, Sell and Auctions tabs: "move down" past the end of a list lands on the first tab, "move left / right" goes along them, "select" opens one.
- The Sell screen is its own line: the item to sell, the quantity, the price (gold, then silver) and Post. "select" on a box opens the number pad.
- With the Auction House open, move to an item in your bags and say "select": it goes on the Sell screen, as a right-click does. Nothing is posted until you move to Post and say "select".

**The character window (VCF)**
- "select" on a worn slot takes it off into your bags (the backpack first). Not in combat; nothing is taken off when your bags are full. Putting gear on stays "use that" and your yes.
- MOVE now reaches the small tabs at the top (Character Stats, Titles, Equipment Manager) and the column of tabs outside the window's right edge (Reputation and the others). "select" opens one, and the outline stays on that column.

**The vowel check (VCF)**
- It stops fewer of your own words: when it stops a command and you say it again within 8 seconds and it goes through, it learns the stopped one too. It also remembers your last 10 ways of saying each command instead of 5. Its limit is unchanged, so the talk it rightly stops stays stopped.

**FAQ**
- Can I sell at the Auction House by voice?
- Can I take gear off and put it on by voice?


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `d4f42a1116e2bb42550abf4fdeb13bf2f8277505417fafa818ad0e742a10f6b4`
- VCFI.SETUP.exe: `54f260e8d8d7c3ca5c1fe3f0736f1c5f26a695d6963c1897e6cc4b18a36e3a5c`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

---

## VCF 0.10.303 and VCFI 0.10.301 (facing line, one-key minimap, arrow glow on the maps fixed)

Published 2026-11-24 17:43 US Mountain Standard Time

This release changes VCF only. VCFI stays at 0.10.301.

**The facing line (new, VCF)**
- Short dashes move out from your arrow the way you are facing, on the minimap and on the map (the quest log map too), whether or not your minimap turns with you.
- Pick its colour from a set list (lime green, pink, neon blue, teal, orange, black), its length (short, medium, long), and an optional soft pulse: slow, medium or fast (about 3 times a second at most, a fade, never a hard flash). Off until you pick a colour.
- In dungeons and raids the game does not tell add-ons which way you face, so the line hides there. The glow on your arrow on the minimap still shows.
- The photosensitive seizure warning in the installer agreement, the panel and the FAQ now covers the line's pulse too.

**The glow on your arrow (fixed, VCF)**
- The glow now shows on the map and the quest log map. It was drawn underneath the map's own layers before.

**Minimap (changed, VCF)**
- One command, "minimap", on one key: if the minimap is zoomed in at all it goes all the way out, otherwise all the way in. It replaces "minimap in", "minimap out" and their steps.


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `aa44bd46ccbe2d4dc07dc5e1da4d5a4d0d1b93c29177fe819ae869ed223aa542`
- VCFI.SETUP.exe: `54f260e8d8d7c3ca5c1fe3f0736f1c5f26a695d6963c1897e6cc4b18a36e3a5c`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

---

## VCF 0.10.301 and VCFI 0.10.301 (arrow glow, reorganised Control Panel, sounds for ore and herbs)

Published 2026-11-24 16:07 US Mountain Standard Time

**Health and safety**
- The installer agreement now has a photosensitive seizure warning: the glow on your arrow can pulse, the pulse is off unless you switch it on, and you can switch it off at any time. The same warning sits beside the setting and in the FAQ.

**Your arrow on the maps (new)**
- A glow in a colour you pick on your arrow on the minimap and on the map (the quest log map too), so it is easy to find. Optional soft pulse: slow, medium or fast (about 3 times a second at most, a fade, never a hard flash). Off and colourless until you choose.

**The Control Panel, reorganised (VCF; VCFI next)**
- It opens with the middle empty. Pick a group on the left to see its commands; click it again to clear.
- Main groups open into smaller tabs (Professions, Emotes, your character's groups, and Interaction, now split into nine). Each main tab and each smaller tab has its own Check all / Uncheck all.
- ARRANGE moves the groups and the smaller tabs UP and DOWN (one order for all your characters).
- A path line ("Commands > Interaction > Buying and selling") shows where you are; click a part to go back.
- Settings sit in tabs: Listening, Audio, In the game, Colours, My commands, Characters, Help. What was heard stays in front.
- A command whose name also appears in another group says where.
- The /RELOAD and Open the control panel buttons on the MIC IS box have a bold outline that pulses gently; their colour can be picked (white on dark to start).
- The character list's Update and Bring in buttons are gone: VCF reads every save by itself.
- Drop-downs no longer change their choice when you scroll the page over them.

**Ore, herbs and other things in front of you**
- Each name can have a sound: a game sound (including a murloc), a Windows sound, or your own file. "Do Not Play Sound Cues Here" for silence on one name.
- Game sounds play on your game's Sound Effects volume; Windows and your own sounds are made at a safe level and each has its own volume slider.
- PLAY previews Windows and your own sounds on your PC. Game sounds cannot be previewed, but they work in the game after a /reload (FAQ).
- The list only offers game sounds your game has.

**Reading aloud**
- The READ button beside the outline's tooltip is dark with a pale orange outline, smaller, and shows the words "read tooltip" (VCF), now also a spoken word.
- "messages read" no longer reads the outline's position ("1 of 58").
- "read quest" stops SPOKEN at once, whatever started it (a zone introduction too).

**Keys and voice**
- "minimap in" and "minimap out" (VCF), with one, two and three for a little, halfway and all the way.
- Shift+F4 is now allowed as a key (F4 with Alt or Ctrl stays blocked).
- SCAN AND REPAIR knows the newer parts: a key you chose that VCF also uses, two dedicated slots on one bar slot, a missing sound file, a stale "keep on a hidden key" tick.

**FAQ**
- When did this project begin? The Voice Commander project began on 6 March 2026.


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `b10fc906370ab9a36b47c449948ffa3336cef63d2644c7084812aa451b841891`
- VCFI.SETUP.exe: `54f260e8d8d7c3ca5c1fe3f0736f1c5f26a695d6963c1897e6cc4b18a36e3a5c`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

**Virus scans (VirusTotal)**
No security vendor flagged either installer.
- VCF: https://www.virustotal.com/gui/file/b10fc906370ab9a36b47c449948ffa3336cef63d2644c7084812aa451b841891
- VCFI: https://www.virustotal.com/gui/file/54f260e8d8d7c3ca5c1fe3f0736f1c5f26a695d6963c1897e6cc4b18a36e3a5c

---

## VCF 0.10.287 and VCFI 0.10.289 (RETURN POINT; sounds for ore, herbs and more)

Published 2026-11-24 09:45 US Mountain Standard Time

**RETURN POINT: if a later version gives you trouble, come back to this one.** Download the two files below, run the setup, and your settings are kept.


**Sounds for ore, herbs and other things in front of you**
- Control Panel, ORE, HERBS AND OTHER THINGS IN FRONT OF YOU: beside each name, a sound played with its cue. Choose one of the game's own sounds, a Windows sound from your PC, or your own sound file (.wav or .mp3). Every name starts on "No sound".
- PLAY beside it plays a Windows sound or your own on your PC, so you can hear it before choosing. The game's own sounds play only in the game.
- After choosing, you hear it once in the game: after /RELOAD twice for a game sound. A Windows sound or your own file is copied into the helper add-on's folder, and the game only finds a new file after you close it and start it again.
- One set of sounds for all your characters.


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `fb35646157d7ce6d742d42ea9f5d29aa1ab69b7e2c7bcda89912f8abd65dc4e5`
- VCFI.SETUP.exe: `5a4e6ccb5179a0e2c685a2c7c26597750bc599fae0decb786d491b0e80a50f5d`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

---

## VCF 0.10.286 and VCFI 0.10.288 (ore and herbs in front of you, names on tooltips)

Published 2026-11-24 09:38 US Mountain Standard Time

**Ore, herbs and other things in front of you**
- When the game's soft targeting picks up something you can use in front of you, such as an ore vein, a herb or a chest, VCF names it in the messages box ("Copper Vein ahead"), once. It reaches as far as the game's own interact range (about 10 yards) and needs the game's Interact with key press on. Not while fishing.
- Control Panel, ORE, HERBS AND OTHER THINGS IN FRONT OF YOU: a switch (starts on), and "Read them aloud too" (starts off).
- Every name it has said is listed there with its own tick box, so you can untick what you do not want named (a mailbox, a herb you no longer gather). New names start ticked.
- The list can be one for all your characters (the start) or each character's own, so each one discovers its own. Switching gives every character a copy of the shared list.

**Names on tooltips**
- Under TOOLTIPS READ ALOUD, a choice of whose names are read on the tooltips of players and NPCs: all names, always (the start, as before), or only NPC names, names on your friends list, your guildmates, and all names except in major cities. Anyone else's tooltip is not read. Nothing is stored: each tooltip is checked as it shows.


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `21ad84300f8cf0de6ff909aff216049f7494e449ccd0d32b67b46395e1a72898`
- VCFI.SETUP.exe: `7faade24a0fa46f2a5b81d3615b9a147a1ce5d076826a4a6c3d9d20b0489c171`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

---

## VCF 0.10.283 and VCFI 0.10.285 (choose a free key, RENAME on a hidden key)

Published 2026-11-24 02:15 US Mountain Standard Time

**Choosing a free key**
- Clicking a command's key button in the Control Panel now opens a list of free keys, simplest first. "Press a key instead" still works the old way, and right-click still lets you type a key's name.
- ADD YOUR OWN COMMAND has a CHOOSE A FREE KEY button.
- Free means no VCF command uses it, on any of your characters, and your game's Key Bindings have not set it. The keys of the first three action bars, the pet bar and the stance bar are never offered, used or not. Neither are Alt with an F key, Alt+Z and Alt+R (screen overlays use them).
- A key you choose leaves the list, and VCF never hands it out as a hidden key.
- After choosing, set the same key in the game's Key Bindings for what it should do.

**RENAME: keep an item on a hidden key**
- Each item has a "Keep on a hidden key, not on a bar" tick box. It starts unticked.
- Ticked, the item gets a hidden key after /RELOAD twice, if there is room, and comes off the bar slot VCF had put it on. A slot you filled yourself is never touched.
- If there is no room, the messages box says "No room for (the item) on a hidden key. Remove a command you don't use to make room." and the item stays on its bar.


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `551fd261f76392d529611329bb927d8c982bb77e3505641d119c09fb251550c3`
- VCFI.SETUP.exe: `208aa68dabced3139bbc4f73812d8dc777d77d59a7ea54ac2936d59f28c62628`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

---

## VCF 0.10.281 and VCFI 0.10.283 (shared keys, dedicated slots, tooltips read aloud)

Published 2026-11-24 01:37 US Mountain Standard Time

**Shared keys (every class)**
- Abilities that can never be used at the same moment now share one key: stances, forms and stealth, pet abilities, a friend or enemy target, and abilities for in or out of combat. This frees keys for new words.
- Shoot Bow, Shoot Gun, Shoot Crossbow and Throw share one key, chosen by the ranged weapon you have on. Each keeps its own words.
- Each character's sheet has a tick box to switch it off. It starts on.

**Dedicated slots**
- Eat, drink, potion, bandage, hearthstone and mount each have a slot on your action bars, which you choose in the Control Panel for each character. Each one is its own choice: where the game first puts it, off, a bar you are not using, or any bar and slot.
- The word presses that slot only when the right thing is in it. If the slot is empty or holds something else, the messages box says so.
- Each slot has its own outline, always shown, and a faint picture of what goes there while it is empty.
- One switch turns them all off. It starts on.
- New FAQ section: DEDICATED SLOTS.

**RENAME**
- Renamed items now go on a free action bar slot (bar 8 first, from the back), on bars you have switched on, your own bars last.
- The list shows only things you would use from a bar: weapons, shields and held items, trinkets, tabards, ammo, shirts, quest items. Armour is never listed.
- If there is no free key, VCF says so instead of staying silent.

**Reading aloud**
- "read quest" and "read text" use the SPOKEN add-on's voice when it has one for that quest. If SPOKEN cannot read it, the game's own voice reads it.
- With the outline on a quest log line, "read quest" reads that quest.
- With nothing open, "read quest" reads the outline's tooltip.
- New in the Control Panel: TOOLTIPS READ ALOUD. Two boxes (the outline's tooltip, every other tooltip), a speed and a wait. "At once" reads a new tooltip the moment it shows. Action bar tooltips read only their name. Bag items read their stack size. The same words are never read twice in a row.
- A pale orange READ button beside the outline's tooltip reads it once.

**Tooltips**
- Shop items show their price, with "Say buy that twice to buy it".
- Hint lines are pink, info lines teal, "Already known" red.

**FAQ**
- Keyboard and mouse: turning on "Interact with key press" in the game's Options lets you use mailboxes and fishing bobbers by voice.
- New: "Can two abilities share one key?"


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `a4ca511d79cb3263b5521576a96c21f6080846e148139abaf5ada2f8cd673313`
- VCFI.SETUP.exe: `d0f4b04ecb19844eebdb590a49239fd4bbd0eda71f26dbe9d707ac1996f2ab6d`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

---

## VCF 0.10.267 and VCFI 0.10.269 (characters by ID, reading aloud, quest progress, more keys)

Published 2026-11-23 15:45 US Mountain Standard Time

**Characters by their ID**
- Since Blizzard's hotfix of 20 November, the game no longer tells add-ons the realm's name. VCF could then keep two saves for one character, keep asking for two reloads, and not switch to that character's profile. Every character is now filed by its own game ID, and VCF uses only the newest save of each. Players still see names.
- The mail lists (your characters, saved names) now go by the realm number in each character's ID, so they work again. Names you saved before are carried over.

**Reading aloud**
- "read text" now also reads the panel that opens when you click a corpse, a plaque, a book or a sign, every page.
- The messages box has A- and A+ buttons for its text size (remembered), or say "messages text smaller" and "messages text bigger".
- READ on the messages box, or saying "messages read", reads the newest message once in the game's own voice. It never reads by itself.

**Quest progress**
- Every quest progress line the game shows (like "Kobold Candle: 6/10") also goes into the messages box, in its own colour, picked in the Control Panel. It still shows in the middle of the screen as before.
- Tick "read progress" on the messages box, or say "progress read", to hear each one read aloud as it comes in. Say it again, or untick it, to stop. Works with keyboard and mouse and in controller mode.

**Keys**
- "messages size" shrinks the messages box or opens it again (it replaces "messages small" and "messages big"; the - and + buttons are unchanged).
- Sit, sit down and stand use the game's own sit-or-stand.
- Camera up and lower camera 1 to 3 use one key each way, with the same words and the same distances as before.
- Keys given up by commands that were combined now go back to the pool for new words, instead of staying with each character.

**Hearing**
- When the vowel check stops a word, a second listen now lets more of your own words through (not yet checked over a full play session).

**FAQ**
- New: "Should I play with keyboard and mouse, or in controller mode?"


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `7357611b41a6de00ebcaacd99fa3b3b49cfe7b3a396df2858bb431dd947c6239`
- VCFI.SETUP.exe: `d632e928aca4fdc418e0e4c07d9f67d2d0a0bee0b9ded27b389300fc4e797dd2`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

---

## VCF 0.10.257 and VCFI 0.10.257 (messages box, MOVE in character pane, spellbook and talents)

Published 2026-11-18 23:04 US Mountain Standard Time

**VCF's own messages box**
- VCF's tips, hints and announcements now show in their own box in the game, not in the chat.
- It starts in the middle of the screen. Drag it by its top to move it, drag its bottom-right corner to size it, or move and size it in edit layout.
- "messages small" (or its - button) shrinks it to one line; "messages big" (or +) opens it again.
- Scroll it with the mouse wheel, its UP and DOWN buttons, or by saying "messages up" and "messages down" (two thirds of the box at a time).

**MOVE in more windows**
- Character pane: move between your worn slots; each shows what you wear there. "move my box" goes between your bags and the character pane.
- Spellbook: move between the spells, each with the game's own tooltip. "move my box" goes to the tabs along the top; "select" opens a tab or turns the page. Read only.
- Talents: move across the three trees; each talent shows its name, rank and what it does. "move my box" goes to the Primary and Secondary tabs. Read only.

**Mail**
- The tooltip on a letter in the inbox shows again, with its hint ("select" to open it). It did not show before.
- An open letter's tooltip says to "move down" to reach its money and items.
- "read text" (the same command as "read quest") reads an open letter aloud with the game's own text-to-speech; for an auction house letter it reads the sale.
- The inbox's Open All, Prev and Next page buttons are in the MOVE list; "select" presses them.

**Coin purse**
- FIND COIN PURSE on the MIC IS box, or saying "where's my purse", puts the coin purse back in the middle of the screen. In controller mode the game puts its own things in the lower corners, so a purse placed there can be hidden.

**Hearing**
- When Windows is unsure and the second listen hears something very close to what Windows guessed ("coinverse" for "coin purse"), and not close to any of your other commands, the command now goes through. VCFI: English, French, German and Spanish.

**Fixed**
- In controller mode the game could show "ZenVCExport has been blocked from an action only available to the Blizzard UI" after using MOVE on the talents or the spellbook. The helper now never touches a window the game keeps out of add-ons' reach.

**FAQ**
- How to switch on dictation (Control Panel, right side, under THE MICROPHONE).
- With keyboard and mouse, "catch" and "loot" cannot reel in a fish, and a mailbox has to be opened with the mouse; voice works once it is open.
- New answers for the messages box, the coin purse, and MOVE in the character pane, spellbook and talents.


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `b8e7001ce5d338e3440ab4c97e9df39b6befdbbb31aa237e62e2da6404d027fe`
- VCFI.SETUP.exe: `ffc683ba4e713dbd7d2d12466488f58320729fd58de32bb628da212f5797421e`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

**Virus scans (VirusTotal)**
- VCF.NET.SETUP.exe: no security vendor flagged it. https://www.virustotal.com/gui/file/b8e7001ce5d338e3440ab4c97e9df39b6befdbbb31aa237e62e2da6404d027fe
- VCFI.SETUP.exe: no security vendor flagged it. https://www.virustotal.com/gui/file/ffc683ba4e713dbd7d2d12466488f58320729fd58de32bb628da212f5797421e

---

## VCF 0.10.246 and VCFI 0.10.246 (new FAQ, quest hints, voice expand from the taskbar)

Published 2026-11-18 14:09 US Mountain Standard Time

**A new FAQ**
- Rewritten in the order a new player meets things: the MIC IS box, reloading twice, your first quest step by step, the Control Panel, then everything else.
- It explains that VCF has two parts, VCF (the MIC IS box) and the VCF Helper add-on, which must be ticked on in the game's AddOns list.
- What counts as a reload: two whole reloads, in the game, one after the other.
- Each answer can end with **See also** buttons that open the glossary at that word.
- New in the glossary: "Assigned words". Changes to your words take effect after your next /RELOAD.

**Quest hints**
- When a quest page opens, the chat shows what to say, in that character's own words: accept the quest, go on, or hand it in ("select" may work there too).

**MIC IS box**
- "voice expand" brings the MIC IS box back from the taskbar without leaving the game.

**In the game's AddOns list**
- The VCF Helper's description now lists what it does today.


**File fingerprints (SHA256)**
To check a download is exactly the file published here: in Windows PowerShell, type `Get-FileHash` and a space, drag the downloaded file onto the window, press Enter, and compare the Hash with the line below.
- VCF.NET.SETUP.exe: `2e319fbfe4f2007aab0790c09f73278798e91a20bec365fe1b96bbbf0dd2ec91`
- VCFI.SETUP.exe: `ae66de3c440843557fe9004f00aea57b014485a2ed6bff4109485514e0466414`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCF.NET.txt: `fe2d56344334f55c584e54bbf71858a185ecb0198783d23971ac9dc276855e8a`
- READ.ME.FIRST.-.HOW.TO.INSTALL.VCFI.txt: `f43ea404d6270a504fdc3f99ad4e7db2f1fcc5bb41d8e8fbeebc2e6e7293c2d3`

**Virus scans (VirusTotal)**
- VCF.NET.SETUP.exe: no security vendor flagged it. https://www.virustotal.com/gui/file/2e319fbfe4f2007aab0790c09f73278798e91a20bec365fe1b96bbbf0dd2ec91
- VCFI.SETUP.exe: no security vendor flagged it. https://www.virustotal.com/gui/file/ae66de3c440843557fe9004f00aea57b014485a2ed6bff4109485514e0466414

---

## VCF 0.10.242 and VCFI 0.10.242 (move your bags, each on its own)

Published 2026-11-17 23:48 US Mountain Standard Time

**Move your bags**
- Press on a bag's frame (its title or edge, not an item) and drag: that bag moves and opens there from then on. Each bag keeps its own spot, by bag slot, so a bigger or smaller bag in the same slot opens in the same place.
- Bags you never moved stay where the game puts them.
- By voice: say edit layout; each open bag is a piece of its own. Normal size puts a bag back where the game puts it, and cancel editing undoes your changes.
- In combat, bags open in the game's own place (the game does not allow moving them then).

---

## VCF 0.10.240 and VCFI 0.10.240 (coin purse, comma keys fixed)

Published 2026-11-17 22:39 US Mountain Standard Time

**Coin purse (new)**
- Say **coin purse** to show or hide a box with your coin in big text: each amount in its own coin colour with the coin's picture, spaced apart. Gold shows once you have some.
- Drag it with the mouse, or say edit layout: it is one of the pieces you can move and size by voice. Where you put it, and whether it is on, are remembered.

**Keys with punctuation**
- A voice key that ends in a comma (such as Ctrl+Shift+,) is now sent whole. Before, it was cut off and did nothing (camera "click in" was one of these). Every punctuation key was checked the same way.

**Second chance**
- When the second listener hears a command's words run together ("coinbox" for "coin box"), it now counts.

---

## VCF 0.10.235 and VCFI 0.10.235 (FAQ search, MIC IS box glossary, tooltip box at the bottom)

Published 2026-11-17 21:27 US Mountain Standard Time

**FAQ search**
- The FAQ has a search box at the top. Type a few words in your own way ("fishing key", "mic does not hear me", "controler"); small words, word endings and small typos do not matter.
- The questions that fit best show first, closed: click one to open its answer. Matching glossary terms show too. Clear the box (or press Escape) to see the whole FAQ.

**Glossary**
- Every control on the MIC IS box now has a short entry: the character and microphone pickers, turning the mic on or off, how the mic starts, the control panel, RENAME AN ITEM, KEY CLEANUP, KEY TEST, SCAN AND REPAIR, shrinking the window, text size, FAQ / HOW TO and the links.

**Tooltip box (mouse-over)**
- With the small or average box, the copy of the game's tooltip is not shown when the game's own tooltip is down by the action bars.
- With the big box it shows there too, and moves to the side (never up) only if the two would overlap.

---

## VCF 0.10.231 and VCFI 0.10.231 (professions by voice, create, item numbers, key test cancel)

Published 2026-11-17 20:31 US Mountain Standard Time

**Professions**
- Select on a profession's tab down the side of the professions window now opens that profession.
- As the outline moves through the recipes, the game's own recipe page in the middle follows it.
- New voice command **create** (Interaction): on a recipe page it presses the game's own Create button once. If the game cannot make it, VCF says to check the reagents, the tools and the forge or anvil.

**Items and keys**
- Weapons, trinkets, off hands and shields, and any item with an apostrophe in its name (like Outrunner's Shield), are now put on by the item's own number, so the game always finds them. You still see and say the name.
- Anything on both the main action bar and a side bar now uses the side bar's key. The main bar changes with a stance or form, so its key could press an empty slot (War Stomp on a warrior).

**KEY TEST**
- A test that stopped part way can now be cancelled: click KEY TEST and choose CANCEL THE TEST. It ends for good and VCF does the two reloads, so your voice keys come back.

**Tooltip box**
- The lower-middle tooltip box now also shows what the game's own tooltip shows when you point at something with the mouse or the controller, at your tooltip size.

**FAQ**
- New: step by step for switching between keyboard and mouse and a controller.

---

## VCF 0.10.218 and VCFI 0.10.218 (rename list cleans itself, KEEP THIS, chat check)

Published 2026-11-17 00:55 US Mountain Standard Time

**Rename an item**
- Items you no longer carry now leave the list by themselves at the next reload, with their words and key.
- New tick in RENAME AN ITEM: **KEEP THIS even if empty**, on every "use" item. Tick it for potions, food or drinks you restock: they keep their words when you run out and get their key back when you carry them again.
- An item whose key the game no longer binds now gets a fresh key by itself at every reload. SCAN AND REPAIR also lists and fixes these.
- Items like a fishing pole now get their own key (before, any item whose name began with a profession's name was treated like the profession itself).

**Chat**
- A chat command ("chat say", "chat party" ...) now opens the chat box only when VCF's second listener hears the same words too, so noise in the room no longer opens the chat box and starts dictation by mistake.

---

## VCF 0.10.212 and VCFI 0.10.212 (need, greed, pass: IN TESTING)

Published 2026-11-16 19:08 US Mountain Standard Time

**NEED / GREED / PASS: IN TESTING.** This update's new part has not been tried in a real loot roll yet. Please report anything that does not work to vcfireports@gmail.com.


**New (in testing)**
- **Loot rolls by voice:** when the game shows a group loot roll, the outline goes on its Need, Greed and Pass buttons, and each line names its words. "select" presses the outlined button, "move right" goes along.
- "roll need" and "roll pass" press the game's button straight away. "roll greed" asks yes or no first.
- If the item binds when picked up, the game asks once more: answer with "yes select" or "no don't".

Everything else is as in 0.10.211.

---

## VCF 0.10.211 and VCFI 0.10.211 (quest options, yes select, saved names, move that twice)

Published 2026-11-16 17:22 US Mountain Standard Time

**New**
- **Quest options:** on a quest's open page in the quest log, say "options" (like Y on a controller). The game's own menu for that quest opens; move up or down, then "select". "abandon quest", "share quest" and "link quest" put the outline straight on that line.
- **The game's yes/no boxes** (such as "Abandon this quest?"): the outline goes on its buttons and each line names its words. "select" presses the outlined button, "move right" goes to the other. New first words "yes select" and "no don't" press the game's button straight away; "tick yes" and "tick no" still work.
- **Mail, who to send to:** on the To line, "select" offers Type a name, Your characters or Saved names. After you type a name you can choose "Save and select" or "Save". Saved names keeps your names per realm, with "Remove a name" at the end. (The game does not let add-ons read the names in your friends list, so this replaces a friends list.)
- **Mail and trade, putting items in:** "move that" on an item in your bags, then "move that" again, puts it in the first empty slot of the letter or of your side of the trade. Hints on the mail page say so.
- **Outline colour:** "THE OUTLINE IN THE GAME" in the Control Panel picks the outline's colour. Warning colours for use and destroy stay as they are.
- **SAVE A REPORT:** after SCAN AND REPAIR repairs something, VCF asks whether to save a report file in Documents, REPORTS FOR VCF, to email to the author if you like. Nothing is sent.

**Changed**
- After picking a turn-in from an NPC's quest list, "move right" goes straight to the rewards.
- In mail, the item cards close when you switch between the Inbox and Send Mail pages.

**Not yet tested in the game:** the trade window, sharing a quest, removing a saved name, SAVE A REPORT and the outline colour. A game yes/no box does not close by itself after a while yet. Please report anything that does not work to vcfireports@gmail.com.

---

## VCF 0.10.198 and VCFI 0.10.198 (NEW SPELLS, trainer buying, chat colour)

Published 2026-11-16 13:16 US Mountain Standard Time

**New**
- **NEW SPELLS:** say "new spells", or click NEW SPELLS on the MIC IS box. VCF asks first, then puts your spells that are on no bar onto a spare action bar, each with its own key: an empty bar, or the bar NEW SPELLS filled before. Nothing already on your bars is used or replaced. VCF then asks /RELOAD NOW? and /COMPLETE RELOAD.
- **Buying at a trainer by voice:** "buy that" puts the outline on a spell you can afford and asks before training. If a spell cannot be trained yet, chat says the game's own reason (for example the level it needs, or not enough money). The game's own highlight follows the outline.
- **Unlearn a profession (experimental):** say "unlearn profession" on its Unlearn line. VCF asks first, then the game asks too: "accept unlearn" or "decline unlearn".
- **VCF HELPER TEXT IN THE GAME'S CHAT:** a colour picker at the top of the colours in the Control Panel for VCF's lines in the game's chat box. With no colour chosen, nothing changes. It shows after /RELOAD twice.
- **SCAN AND REPAIR** on the MIC IS box: looks for what stops voice keys from working, shows what it found, and asks before repairing.

**Changed**
- A key test whose result looks wrong is no longer saved.
- Moving the outline on the professions overview, and choosing quest rewards, cover more windows (experimental).
- When the game blocks an action, more detail is written down so it can be fixed.
- The FAQ has a NEW SPELLS section, and a note: movement is best handled by keyboard and mouse or controller, typing may be quicker on a keyboard, voice commands work once you are logged in, and some actions may still need physical input.

**Not yet tested in the game:** NEW SPELLS, the trainer changes, the chat colour and unlearning. Please report anything that does not work to vcfireports@gmail.com.

---

## VCF 0.10.187 and VCFI 0.10.187 (trainers: the whole list)

Published 2026-11-12 01:14 US Mountain Standard Time

### Trainers: the whole list

- At a trainer, **"move down"** now scrolls the trainer's list to skills further down, so the outline and the box under it reach every skill, not only the ones showing in the window.

Everything else is as in 0.10.186 (trainers by voice; professions by voice, EXPERIMENTAL). The game's add-on that comes with VCF and VCFI is now version 131, and its code is on this page in addon-code.

After installing, reload the game twice.

---

## VCF 0.10.186 and VCFI 0.10.186 (trainers by voice; professions, experimental)

Published 2026-11-12 00:41 US Mountain Standard Time

### Trainers by voice (new)

- At a trainer, say **"start move"**: the outline goes into the trainer's list. **"move up"** and **"move down"** walk it; section lines show + or -, and **"select"** opens or closes them.
- The box under the outline shows the skill's tooltip and cost, and whether you can train it, already know it, or cannot yet.
- **"select"** shows the skill. **"buy"** asks first, and a second **"buy"** trains it.
- Tested in the game.

### Professions by voice (new, EXPERIMENTAL)

- With your professions window open, say **"start move"**: the outline goes into the recipe list. **"move up"** and **"move down"** walk the recipes and section lines (+ or -); the list scrolls by itself.
- The box under the outline shows what the recipe makes, what it needs and how many of each you have, and how many you can make.
- **"select"** chooses the recipe, or opens and closes a section. **"move my box"** goes to the profession tabs down the side, and back.
- Crafting (the Create button) is not done by voice yet. Not tested in the game yet.

### The guide

- New chapters: MOVE (windows by voice, the map and quest log) and READ QUEST. Open it from the FAQ (OPEN THE GUIDE), or with THE GUIDE button on this page.

The game's add-on that comes with VCF and VCFI is now version 130, and its code is on this page in addon-code.

After installing, reload the game twice.

---

## VCF 0.10.184 and VCFI 0.10.184 (the illustrated guide)

Published 2026-11-11 21:33 US Mountain Standard Time

### The guide, with pictures (new)

- A guide that reads like a book, one page at a time, with real pictures from VCF and from the game: the MIC IS box, changing your words, your own commands, reloading after new spells, /zenvc bars, EXPORT and IMPORT, voice expand, voice shrink and voice disable, getting back into the game, and where VCF's messages show.
- In VCF and VCFI: the **OPEN THE GUIDE** button at the top of the FAQ opens it. It is installed with the program, so it works without internet.
- On the web, before installing: the **THE GUIDE** button on this page.
- The guide is in English for now.

Everything else is as in 0.10.183. The game's add-on stays version 127.

After installing, reload the game twice.

---

## VCF 0.10.183 and VCFI 0.10.183 (hints in your own words; VCFI helper in your game's language)

Published 2026-11-11 21:07 US Mountain Standard Time

### Hints in your own words (VCF and VCFI)

- Every hint the helper shows in the game now says the words YOU use for each command, from your Control Panel. Change a word, reload the game, and the hints follow. Players change their wording all the time, so the hints keep up.

### The quest log's zone lines

- The zone lines in the quest log (like Thunder Bluff + or Warrior -) are now in the list when you move through it. **"select"** on one opens or closes it, like the + and - in the game.

### VCFI: the helper speaks your game's language

- The box under the outline and VCFI's lines in chat now follow your game's language: French, German, Spanish and Chinese games get them in that language; other games get English.
- A new switch on the MIC IS box and in the Control Panel shows them in the language you speak instead (for example Japanese on an English game). It is off until you tick it. Japanese on an English game is not tested yet.

The game's add-on that comes with VCF and VCFI is now version 127, and its code is on this page in addon-code.

After installing, reload the game twice.

---

## VCF 0.10.180 and VCFI 0.10.180 (the map and quest log by voice)

Published 2026-11-11 20:21 US Mountain Standard Time

### The map and its quest log by voice (new)

- Open the map with the quest log beside it and say **"start move"**: the outline goes on the first quest in the quest log. **"move up"** and **"move down"** walk the quests; the list scrolls to keep the outlined quest in view. **"select"** opens it.
- **"move my box"** switches to the map's quest markers, a list like the flight master's, and back again, staying on the same quest. On the map, **"select"** shows that quest.
- The box in the lower middle of the screen shows the quest's name, its objectives (with what is done) and what to say next.
- Tested in the game with VCF.

### An NPC's list of quests (fixed)

- When an NPC offers several quests, **"select"** and **"accept"** now open the quest the controller has highlighted (or the first one), and **"start move"** walks the list.

### Smaller changes

- **Hints in your own words:** the map and flight master hints say the words you chose in your Control Panel (more hints will follow).
- **Free keys:** under KEY CLEANUP on the MIC IS box: "Free keys: about N (estimated; KEY CLEANUP can change this)".
- **A switched-off command:** when the second chance clearly hears a command you have switched off, the MIC IS box says so. Windows often hears a switched-on command instead, so if a chat refuses to open, check in your Control Panel that it is switched on.

The game's add-on that comes with VCF and VCFI is now version 124, and its code is on this page in addon-code.

After installing, reload the game twice.

---

## VCF 0.10.176 and VCFI 0.10.176 (read quest aloud by voice)

Published 2026-11-11 17:32 US Mountain Standard Time

### Read quest (new, VCF and VCFI)

- Say **"read quest"** and the helper reads aloud what is open: the quest window's page (its title, then its text and objectives, or the progress or completion text), what someone says when you talk to them, or, with nothing open, the quest picked in your quest log.
- Say **"read quest"** again to stop.
- It uses **WoW's own text-to-speech**, with the voice, speed and volume you chose in the game's options (Accessibility, Text to Speech). Nothing to download, and nothing new on screen.
- It **never starts reading by itself**: only when you say it.
- Our own code, written from Blizzard's own functions, so another add-on's update cannot break it.
- VCFI: the word is in all six languages, and the game's text is read in your game's language, in a voice for it if Windows has one.
- Tested in the game with VCF. VCFI's reading is not tested in the game yet.

### Also in this release

- Limited editing by voice (from 0.10.175) and the public add-on code: **addon-code** on this page now holds add-on version 121, the same files as in these downloads.

The game's add-on that comes with VCF and VCFI is now version 121.

After installing, reload the game twice.

---

## VCF 0.10.175 and VCFI 0.10.175 (limited editing by voice, experimental; add-on code public)

Published 2026-11-11 16:52 US Mountain Standard Time

### Limited editing: move and size pieces of the screen by voice (new, EXPERIMENTAL, VCF and VCFI)

- Say **"edit layout"** (out of combat, with the game's own Edit Mode window closed). The first piece of the screen gets the outline, and chat names it.
- **"next piece"** / **"previous piece"** move the outline between pieces. Only pieces really on screen are offered: keyboard and mouse mode shows more pieces than the gamepad UI.
- **"move up 5"**, **"move left 10"** and the other moves shift the piece (one step is 5 pixels). **"bigger"**, **"smaller"** and **"normal size"** change its size.
- **"done editing"** keeps the changes; **"cancel editing"** puts everything back as it was. Entering combat ends editing by itself.
- **Why "limited":** only a piece's place and its size can be changed by voice. Text size, vertical or horizontal, the number of buttons and the other Edit Mode settings stay in the game's own Edit Mode.
- **Safe by design:** the helper never moves the game's frames itself and never opens the game's Edit Mode window. It changes the layout and the game places its own frames. The game's own layouts cannot be changed, so the first change makes a copy named "Voice Commander" and says so; you can switch back in the game's Edit Mode at any time.
- **One new key only:** "edit layout". The other words borrow keys that already exist and do no harm if said outside editing.
- VCFI: the eight new commands have their words in all six languages, and the screens are translated.

### The helper add-on's code is public

- Both helper add-ons (VCF Helper and VCFI Helper) can now be read on this page in **addon-code**, before installing, as Blizzard's add-on policy asks. They are the same files as in these downloads (add-on version 120). Copyright TheZenaxa, all rights reserved: readable, not free to copy.
- The add-on's first lines now say what it really does.

### Credits

- Limited editing changes the game's Edit Mode layout in the way shown by Improved Forever by markgravity (MIT), and parts of its add-on code follow Improved Forever's; its license is in the add-on and in THIRD-PARTY-NOTICES. The method is also that of LibEditModeOverride by plusmouse (MIT); none of its code is used. See Credits in the FAQ.

The game's add-on that comes with VCF and VCFI is now version 120.

After installing, reload the game twice.

---

## VCF 0.10.172 and VCFI 0.10.172 (matching numbers; VCFI dictation, experimental)

Published 2026-11-11 15:39 US Mountain Standard Time

### The version numbers now match (skipped on purpose)

- From now on VCF and VCFI share one version number. **VCFI jumps from 0.1.56 to 0.10.172: the numbers 0.1.57 to 0.10.171 were skipped on purpose**, so VCFI's number matches VCF's. Nothing is missing.
- VCF 0.10.172 is VCF 0.10.171 with corrected license notices (below); nothing else in VCF changed.

### VCFI: dictation into chat (new, EXPERIMENTAL)

- Made for speech in the language VCFI listens in (English, French, German, Spanish, Japanese or Chinese) while playing World of Warcraft: Forever: typing your own chat messages, mail and Auction House searches by voice. **So far tested only in English.**
- **Optional, off until you switch it on** in the Control Panel. **It requires downloading the Whisper speech model to your PC** (about 148 MB, once, from the whisper.cpp project; VCFI uses Whisper's many-language model). VCFI asks before downloading. No account or sign-in is needed.
- **Nothing is sent off your PC by the program.** Whisper runs only on your PC; nothing you say is sent anywhere.
- Say your words for **"dictation"** (the game's current chat channel) or the chat channel words (chat say, chat yell, chat party, chat guild, chat reply, chat whisper and the others), speak your message, then **"send chat"** to send it or **"close chat"** to throw it away. The FAQ and glossary show the words in your language.
- **"chat whisper"** goes to your player target with their exact name; with no player targeted, the letter pad opens to spell the name.
- **Mail and the Auction House:** select a box (the letter pad opens), say "dictation" and speak, then "stop dictation", then "send mail" or "search now".
- A slider sets how long a pause ends a dictated sentence, for slower speakers. It only applies while dictating.
- **If the download fails:** the model comes from huggingface.co, which is blocked in some countries and regions (mainland China is one) and on some school, work or public networks. VCFI works as before without dictation; the FAQ explains this.

### VCFI: second chance (new, EXPERIMENTAL)

- When Windows is too unsure of a command, Whisper listens to the same words again, and if it clearly heard one of your commands, VCFI does it, about a third of a second later. Commands Windows is sure of are never slowed down. Same download, same rule: off until you switch it on.

### VCFI: your log, your choice

- The log on your PC lists the commands heard and the messages you dictate, to help find problems. It never leaves your PC.
- In the Control Panel, choose how long to keep it: never delete (the default), 1, 3, 7, 14 or 30 days. **DELETE THE LOG NOW** deletes it all at once, after asking.

### Credits and license notices (VCF and VCFI)

- Whisper speech model by OpenAI (MIT), run with whisper.cpp by the ggml authors (MIT) and Whisper.net by Sandro Hanea (MIT). See Credits in the FAQ.
- The THIRD-PARTY-NOTICES file installed with each program now also lists whisper.cpp and the Whisper model with their full license texts, and Whisper.net is correctly shown as MIT.

VCFI's add-on is now version 118, the same as VCF's.

After installing, reload the game twice.

---

## VCF 0.10.171 (VCFI 0.1.56 unchanged): dictation, experimental

Published 2026-11-11 15:23 US Mountain Standard Time

### Dictation into chat (new, EXPERIMENTAL)

- Made and tested for English speech while playing World of Warcraft: Forever: typing your own chat messages, mail and Auction House searches by voice.
- **Optional, off until you switch it on** in the Control Panel. **It requires downloading the Whisper speech model to your PC** (about 148 MB, once, from the whisper.cpp project). VCF asks before downloading.
- **Nothing is sent off your PC by the program.** Whisper runs only on your PC; nothing you say is sent anywhere.
- Say **"dictation"** (the game's current chat channel) or **"chat say", "chat yell", "chat party", "chat guild", "chat reply", "chat whisper"** and the other "chat" words, speak your message, then **"send chat"** to send it or **"close chat"** to throw it away.
- **"chat whisper"** goes to your player target with their exact name; with no player targeted, the letter pad opens to spell the name.
- **Mail and the Auction House:** select a box (the letter pad opens), say **"dictation"** and speak, then **"stop dictation"**, then "send mail" or "search now".
- A slider sets how long a pause ends a dictated sentence, for slower speakers. It only applies while dictating.
- The chat commands' words are now "chat ..." on every character (older sheets that still had the old words, like "say" or "party", are moved over; words you chose yourself are kept).

### Second chance (new, EXPERIMENTAL)

- When Windows is too unsure of a command, Whisper listens to the same words again, and if it clearly heard one of your commands, VCF does it, about a third of a second later. Commands Windows is sure of are never slowed down. Same download, same switch rules: off until you switch it on.

### Your log, your choice

- The log on your PC lists the commands heard and the messages you dictate, to help find problems. It never leaves your PC.
- In the Control Panel, choose how long to keep it: never delete (the default), 1, 3, 7, 14 or 30 days. **DELETE THE LOG NOW** deletes it all at once, after asking.

### Credits

- Whisper speech model by OpenAI (MIT), run with whisper.cpp by the ggml authors (MIT) and Whisper.net by Sandro Hanea (MIT). See Credits in the FAQ.

The game's add-on that comes with VCF is now version 118.

After installing, reload the game twice.

---

## VCFI 0.1.56 (VCF 0.10.167 unchanged)

Published 2026-11-11 01:14 US Mountain Standard Time

VCFI now has everything from VCF 0.10.167:

### Hearing you better

- **Blunt background noise (new, on):** while nobody is talking, VCFI learns what your background sounds like (a fan, music, a hum) and takes some of it out of each phrase before Windows listens. It only works when the background is noisy; in a quiet room your voice is left exactly as it is. Tick box under the volume in the Control Panel.
- **Vowel check (new, off until you switch it on):** checks that the vowels you said match the command Windows heard, and ignores the command when they clearly do not. It learns how YOU say your vowel sounds and each phrase, from TEST MY WORDS and from play.

### Voice check, improved

- The voice check now looks at the **pitch** of your voice only, learned from how you really talk in play.
- **My lowest note:** pick your lowest note (C2 to C4) under the voice check. Nothing at or above it is ever ignored as too low.

### Know when a check is ready

- The voice check and the vowel check both learn while they are OFF and show their own record in the Control Panel. When a check has proved itself, the MIC IS box says **READY PITCH** or **READY FORMANTS**: then tick it on.
- Nothing is recorded: only numbers about your voice are kept, on your PC.

### Only in VCFI

- The new screen text is in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet. The voice and vowel checks work in every language VCFI listens in.

### Credits

- The voice check is based on VIRTY-VOX by TheZenaxa. Noise blunting and the vowel check are written for VCFI from published methods (see Credits in the FAQ).

After installing, reload the game twice.

---

## VCF 0.10.167 (VCFI 0.1.55 unchanged)

Published 2026-11-11 01:08 US Mountain Standard Time

### Hearing you better

- **Blunt background noise (new, on):** while nobody is talking, VCF learns what your background sounds like (a fan, music, a hum) and takes some of it out of each phrase before Windows listens. In a test with heavy noise, Windows heard 72 of 120 words right with it, against 38 without. It only works when the background is noisy; in a quiet room your voice is left exactly as it is. Tick box under the volume in the Control Panel.
- **Vowel check (new, off until you switch it on):** checks that the vowels you said match the command Windows heard, and ignores the command when they clearly do not. It learns how YOU say your vowel sounds and each phrase, from TEST MY WORDS and from play.

### Voice check, improved

- The voice check now looks at the **pitch** of your voice only (how high or low it is), learned from how you really talk in play. Your own words are no longer ignored because of the word you said.
- **My lowest note:** pick your lowest note (C2 to C4) under the voice check. Nothing at or above it is ever ignored as too low; a throat clear or a rumble below it is.

### Know when a check is ready

- The voice check and the vowel check both learn while they are OFF. Under their tick boxes each shows its own record ("in your last 50 commands it would have stopped 1"). When a check has proved itself, the MIC IS box says **READY PITCH** or **READY FORMANTS**: then tick it on.
- Nothing is recorded: only numbers about your voice are kept, on your PC.

### Credits

- The voice check is based on VIRTY-VOX by TheZenaxa. Noise blunting and the vowel check are written for VCF from published methods (see Credits in the FAQ).

After installing, reload the game twice.

---

## VCF 0.10.160 and VCFI 0.1.55

Published 2026-11-10 19:19 US Mountain Standard Time

### Move by more than one space

- **move up / down / left / right** with a number from two to twenty moves the outline that many spaces at once: "move down five", "move right twenty". They use the keys you already have, so no new keys are needed. Under Interaction in the Control Panel, and in the glossary.

### Voice check (new)

- VCF and VCFI can learn your voice, and then ignore voices that are not yours: a stream, a TV, or someone else in the room.
- It learns your voice in **TEST MY WORDS**: the words it hears correctly teach it your voice, and 10 are enough. Each person teaches it their own voice. Nothing is recorded: only a few numbers about your voice are kept, on your PC.
- Switch it on or off with the tick box under TEST MY WORDS in the Control Panel. Turn it off if it ever ignores your own words (for example when another voice in the room sounds very like yours).
- The voice check is based on VIRTY-VOX by TheZenaxa (see Credits in the FAQ).

### Key test

- The result now just says how many keys work and that there is nothing to do, for example "KEY TEST DONE: 204 of 214 keys work. VCF skips the other 10. Nothing to do."

### Only in VCFI

- The move words have numbers in each spoken language (for example "vers le bas cinq", "nach rechts zwanzig", "向左十七"), and the new screen text is in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet.

The game's add-on that comes with VCF and VCFI is now version 117 in both.

After installing, reload the game twice.

---

## VCF 0.10.156 and VCFI 0.1.54

Published 2026-11-10 18:04 US Mountain Standard Time

### More keys

- 34 more key combinations for the hidden keys (Alt+Shift and Ctrl+Shift with Home, End, Page Up, Page Down, Insert, Delete, Backspace, minus, equals, the arrow keys, and Ctrl+Shift with punctuation). No key you already have moves.
- A key you set in the game's own Key Bindings always wins: if it was one of the program's hidden keys, the program gives its command another key and says so.

### No more "keys you cannot touch"

- No game key is off limits. The program reads your keys at every double reload and follows them. If an action it needs (Jump, Autorun, Attack Target, Target Nearest Enemy, Interact) has no key at all, it gives it a hidden key of its own.
- Drink and Eat use the last two slots of your main action bar (the - and = keys on a new character, where the game puts your water and food). Whatever you put in that slot is what the words use.
- The setup guide's first page: switch on all of the game's action bars (you can keep them hidden), set each to the most slots it allows, and a tip for controller players.

### KEY TEST (on the MIC IS box)

- Finds key combinations that never reach the game on your computer, and the program stops using them. Click KEY TEST, reload twice, click KEY TEST again, then click the game: it starts 10 seconds later. The button shows where the test stands. If it stops, click it again and it carries on where it stopped. Only a finished test counts.

### KEY CLEANUP, OOPS! and FREE KEY ON CLEANUP

- KEY CLEANUP (MIC IS box) frees keys still held for commands that were removed, and keys of commands that are switched off AND ticked FREE KEY ON CLEANUP in the Control Panel. Switched off alone keeps its key. It shows the list and changes nothing until you say yes. OOPS! (next to import and export) puts the last cleanup back.
- A command you delete gives its key back by itself at the next double reload.

### Removed

- The quiet NPC switch is taken out: it did not help and it used a key. Say **friend** first, then **talk** or **shop**.

Guild bank: still pending testing.

The game's add-on that comes with VCF and VCFI is now version 116 in both.

After installing, reload the game twice.

---

## VCF 0.10.149 and VCFI 0.1.47

Published 2026-11-10 00:07 US Mountain Standard Time

### New in both: follow, walk and snap cam

- **start walk:** follows the friendly player you have targeted (say **friend** first to target the nearest one). **stop walk** stops following with one tiny step.
- **walk one** (or just **walk**), **walk two** and **walk three:** walk forward a few steps, twice as far, and twice that again.
- **snap cam:** puts the camera straight back behind your character, for example after a turn. Your zoom stays as it is.
- All of these are under Movement in the Control Panel, and in the glossary.

### FAQ

- New: an NPC that does not answer talk or shop (say **friend** first), following another player and walking, and snap cam.
- Fishing: once you have interacted with something else, you need to say **fish** and press X on the controller again before fishing, catching or looting works as normal (added in the user's own words).

### Only in VCFI

- The new commands have words in each spoken language (for example "commencer marche", "Gehen stoppen", "caminar tres", "镜头复位"), and the new screen text is in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet.

The game's add-on that comes with VCF and VCFI is now version 111 in both.

After installing, reload the game twice.

---

## VCF 0.10.144 and VCFI 0.1.46

Published 2026-11-09 22:42 US Mountain Standard Time

### An NPC does not answer talk or shop?

Assuming your MIC is ON and hearing your voice: face the NPC and say the words for **Target Nearest Friendly** first ("friend" in English), then say **talk** or **shop** again. Touching the controller stick works too. This tip is in the READ ME FIRST of both programs. VCFI's READ ME FIRST lists the words in each language.

### Tidier add-on

- The notes the game's add-on kept while things were being tested (mail, bank, Auction House, flight map, camera, move that, get that, and the controller button record) are gone, now that these work. The add-on also clears them from its saved file the next time you log in. The notes for the guild bank, trade and quest rewards stay until those are tested.

### New in VCFI 0.1.46

- Before **shop**, **talk** and **en pee see**, VCFI briefly lets the game pick NPCs for keyboard keys too, then sets it back after 3 seconds (as VCF 0.10.143).

The game's add-on that comes with VCF and VCFI is now version 110 in both.

After installing, reload the game twice.

---

## VCF 0.10.143 (VCFI 0.1.45 unchanged)

Published 2026-11-09 22:37 US Mountain Standard Time

### An NPC does not answer talk or shop?

Assuming your MIC is ON and hearing your voice: face the NPC and say **friend** first (Target Nearest Friendly), then say **talk** or **shop** again. Touching the controller stick works too.

The game picks the NPC in front of you only after a real touch of the controller. Targeting the NPC by voice gets around that. This tip is now in the READ ME FIRST.

### Also

- Before **shop**, **talk** and **en pee see**, VCF briefly lets the game pick NPCs for keyboard keys too (the game's SoftTargetInteract setting goes from 1 to 3), then sets it back to 1 after 3 seconds, and again when you log out. Loot, mining, skinning, herbalism and fishing are not touched.

After installing, reload the game twice.

The game's add-on that comes with VCF is now version 109.

---

## VCF 0.10.142 and VCFI 0.1.45

Published 2026-11-09 21:54 US Mountain Standard Time

### New in both

- **Camera up / lower camera (1 to 3):** tilts the camera a little up or down. "camera up one" is the smallest nudge, "two" twice that, "three" twice that again. "lower camera one" to "three" go the other way.
- **Choosing a quest reward:** when a quest offers a choice, say **start move**, move to the reward, **select** it, then **complete**. With nothing to choose, select and complete work as before.
- **The glossary** now lists the window commands (start move, select, enter, buy, take off, finish trade, send mail, get that, move that, tick yes and tick no, camera up and more), each with where to find it in the Control Panel.

### New in VCFI 0.1.45

VCFI now has everything that came to VCF from 0.10.127 to 0.10.142:
- Trade, mail (inbox, "get that", sending), the bank, "move that", and the guild bank (PENDING TESTING).
- Answering the game's question boxes ("tick yes" / "tick no" in English). Every VCFI question box shows the words that answer it.
- "move start" as well as "start move" (English).
- For testing, the game's add-on keeps a short note of your controller button presses next to its voice key presses. It stays on your computer and nothing is uploaded. It will be taken out when testing is done.

Only in VCFI:
- The new commands have words in each spoken language (for example "finir échange", "Post senden", "cámara arriba uno", "回答是"), and the new screen text is shown in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet.

The game's add-on that comes with VCF and VCFI is now version 108 in both.

After installing, reload the game twice.

---

## VCF 0.10.138 (VCFI 0.1.43 unchanged)

Published 2026-11-09 21:11 US Mountain Standard Time

### New: the bank by voice

- At the bank, say **start move** (or **move start**). The outline goes over the bank's slots, its tabs and its buttons, such as Purchase and the bag slots. The tooltip box shows each one.
- **select** on a tab opens it, and on a button presses it. When you buy a bank slot, the game asks its own question first.
- **move my box** goes between the bank and your bags.

### New: "move that"

- Say **move that** on an item to pick it up. Move to where it should go and say **move that** again to put it down. On another item, the two swap places.
- It works in your bags for sorting, and between the bank and your bags.
- **stop move** while you are holding an item puts it back where it was.

### New: the guild bank (PENDING TESTING)

- It works like the bank: **start move**, the tabs and buttons, and **move that** between the guild bank and your bags.
- It has not been tested in the game yet.

### Answering the game's questions

- **tick yes** and **tick no** answer the question box the game shows: an invite, buying a bank slot, or anything else it asks. They replace "accept invite" and "decline invite".
- **tick yes** asks yes or no in VCF first. **tick no** answers straight away.
- Every VCF question box now says the words that answer it: **yes do that** or **no do not**.

### Also

- Mail: the item count and the money in the mail summary now read correctly.
- For testing, the game's add-on keeps a short note of your controller button presses next to its voice key presses. It stays on your computer and nothing is uploaded. It will be taken out when testing is done.

After installing, reload the game twice.

The game's add-on that comes with VCF is now version 105.

---

## VCF 0.10.131 (VCFI 0.1.43 unchanged)

Published 2026-11-09 19:56 US Mountain Standard Time

### New: mail by voice

- At a mailbox, say **start move** (or **move start**) to begin. Nothing appears until you do.
- **Your inbox:** move up and down through your mail. The tooltip box shows who it is from, the subject, money, items and the days left. Say **select** to open a mail; the box shows the letter.
- **get that** takes the outlined item or money into your bags. Mail that is cash on delivery is not taken by voice.
- **Sending:** select the Send Mail tab. On the To box, **select** gives a list: Type a name (the on-screen letter pad) first, then your characters. Move through it and say **enter** to choose. The Subject and letter use the letter pad, the money boxes the number pad. **move my box** goes to your bags, where **use that** attaches an item.
- **send mail**, said once, shows the whole mail in the box; said again within 30 seconds it sends it.

### New: trade by voice

- After a trade opens, say **start move**. The box shows who the trade is with and both sides of it.
- **use that** in your bags puts an item in the trade. **select** on your gold, silver or copper opens the number pad.
- **finish trade**, said once, shows what you give and what you get; said again within 30 seconds it accepts. If either side changes the trade in between, nothing is accepted and the new terms are shown.
- Trade has not been tested with another player yet.

### Also

- **move start** now works as well as **start move**, everywhere.
- While the outline is in the mailbox or a trade, the game's typing cursor is kept out of their boxes, so your voice commands are not typed into them.

After installing, reload the game twice.

The game's add-on that comes with VCF is now version 99.

---

## VCF 0.10.126 and VCFI 0.1.43

Published 2026-11-09 17:19 US Mountain Standard Time

### New in VCFI 0.1.43

VCFI now has what came to VCF in 0.10.126:

- **An on-screen keypad** for the Auction House search box and quantity boxes: say select on the box, move over the keys, and say enter (in your language) to press one. Numbers for quantities; letters in keyboard order, with a key that switches to A B C order. Done closes it. Nothing is typed on your keyboard, so no letter can open a game window by accident.
- **Buying with "buy that":** at a vendor, say it once to see what would be bought (the outline changes colour), and again to buy. In the Auction House it presses the game's own Buy Now or Buyout button. The buying screen's buttons can now be outlined.

Only in VCFI:
- The new "enter" has its own words in each spoken language (for example "valider" in French), and its name is shown in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet. The keypad's own keys are letters and numbers, the same in every language.

VCF is the same as 0.10.126. The game's add-on that comes with VCF and VCFI is now version 94 in both.

After installing, use Update and reload the game twice: "enter" gets its key on the second reload.

---

## VCF 0.10.126 (VCFI 0.1.42 unchanged)

Published 2026-11-09 17:17 US Mountain Standard Time

### New: an on-screen keypad for the Auction House

- With the outline on the search box, or on a quantity box when buying, say **select** and a keypad appears.
- **Numbers** (for quantities): 1 2 3 / 4 5 6 / 7 8 9 / Backspace 0 Done.
- **Letters** (for the search box): in keyboard order (Q W E R T Y...) with Space, Backspace and Done. The last key switches to A B C order and back; your choice is remembered.
- **move up / down / left / right** go over the keys; say **enter** to press the outlined key. The tooltip box shows the key and what you have typed so far.
- **Done** closes the keypad and puts the outline back on the box. Then say **search now** to search.
- Each key goes straight into that one box. Nothing is typed on your keyboard, so no letter can open a game window by accident.

### Buying with "buy that"

- **At a vendor:** the first "buy that" changes the outline's colour and says what would be bought; say **buy that** again within 30 seconds to buy it. Moving the outline or waiting cancels. This works like "use that" in your bags.
- **In the Auction House:** "buy that" presses the game's own Buy Now or Buyout button for the auction or quantity on screen; the game's own check comes after.
- **move right** from the Auction House lists now reaches the buying screen's buttons (Buy Now, Buyout, Bid, Cancel). The box shows each name, and "(not available now)" when it is greyed out.

After installing, use Update and reload the game twice: "enter" gets its key on the second reload.

The game's add-on that comes with VCF is now version 94.

---

## VCF 0.10.122 and VCFI 0.1.42

Published 2026-11-09 16:08 US Mountain Standard Time

### New: fly from a flight master by voice

- At a flight master with the flight map open, **start move** puts the outline on the places you can fly to, A to Z. **move up / down** go through them.
- The box (lower middle, like the other tooltips) shows the place's name and the cost.
- **take off** flies there. VCF asks yes or no first: say "yes do that" or press X to fly, "no do not" or B to stay. Select and accept do not fly you, so nothing takes off without a yes.
- If you do not have the coin, the game simply says so and nothing happens.

### Important fix: a key that came before game crashes

- Five game crashes each began in the exact second "move right" was pressed, which used Alt+Ctrl+Shift+PageDown. That key is never used again; "move right" gets another key. Since the change: no crash.
- Use Update and reload the game twice so the new key reaches the game.

### Also

- The add-on keeps fewer notes: the ones that had answered their questions (turn timing, Auction House survey, login timing, comparison, loot) are removed.

Only in VCFI:
- "take off" has its own words in each spoken language (for example "décoller" in French), and the new question box is shown in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet.

The game's add-on that comes with VCF and VCFI is now version 90 in both.

---

## VCF 0.10.116 and VCFI 0.1.41

Published 2026-11-09 14:58 US Mountain Standard Time

### New in VCFI 0.1.41

VCFI now has what came to VCF in 0.10.116:

- **The Auction House by voice:** start move, move up / down / left / right through the categories, results and search row, select (or accept) to open a category or an item, go back to return, search now to press Search, and scrolling past the rows on screen with move down and move up. The box shows each item's tooltip with the comparison, the lowest auction price and how many are available, and on a single auction its own price.
- **Invites:** accept invite and decline invite also answer a guild invite. Accept invite asks yes or no first.
- These only work while the Auction House is open; everywhere else the commands work as before.

Only in VCFI:
- "Search now" has its own words in each spoken language (for example "chercher maintenant" in French), and the new question box and name are shown in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet.

VCF is the same as 0.10.116. The game's add-on that comes with VCF and VCFI is now version 86 in both.

After installing, use Update and reload the game twice: "search now" gets its key on the second reload.

---

## VCF 0.10.116 and VCFI 0.1.40

Published 2026-11-09 14:54 US Mountain Standard Time

### New: the Auction House by voice

- **start move** with the Auction House open puts the outline on the first category. **move up / down** go through a list, **move left / right** go between the category list and the results.
- **move up** from the top of a list reaches the search row: Favourites, Search box, Filter and Search.
- **select** (or **accept**) on a category opens it; on an item it opens that item's list of single auctions. **go back** (your Back command) returns to the results.
- **search now** presses the Search button directly, wherever the outline is.
- **Scrolling:** on the last row you can see, **move down** scrolls the list; on the top row, **move up** scrolls back.
- **The box shows each item's tooltip** with the comparison to what you are wearing, the **lowest auction price** and how many are available. On a single auction it also shows **that auction's own price**, bid and quantity.
- All of this only works while the Auction House is open. Everywhere else, accept, select, back and the move commands work exactly as before.
- Typing in the search box and buying by voice come later.

### Invites

- **accept invite** and **decline invite** now also answer a **guild** invite (its own window, with Join Guild and Decline Invitation).
- **accept invite** asks yes or no first, for party and guild invites alike. Say "yes do that" or press X to accept. **decline invite** goes straight through.

### Also

- The add-on's description in the game's AddOns list now says everything it does.
- The add-on keeps a few small read-only notes (how far turns go, what the Auction House window holds, and how long its own work takes at login: about 40 milliseconds). They only read and change nothing.

After installing, use Update and reload the game twice: "search now" gets its key on the second reload.

The game's add-on that comes with VCF is now version 86. VCFI's add-on is version 76 (description only).

---

## VCF 0.10.104 and VCFI 0.1.39

Published 2026-11-09 11:27 US Mountain Standard Time

### New: turn your character by voice

- **"go left"** turns your character left one step and **"go right"** turns right one step. One step is 30 degrees, like one hour on a clock face.
- **Add a number for more steps,** up to six: "go left three" is a quarter turn, and "go left six" turns you to face the other way.
- It uses the game's own Turn Left and Turn Right, held for exactly the time the turn takes. The steps were measured in the game: six steps come out at 177 to 183 degrees.
- Together with Autorun, this lets you move around without a controller or mouse.
- In the Control Panel the commands are Turn Left 1 to 6 and Turn Right 1 to 6, in the Movement group. Like every command, their words can be changed, and each one keeps its own number of steps.
- The Glossary explains it under "Go left / go right (1 to 6)".

Also: the game's add-on keeps a small read-only note of how far each turn went, so the steps can be checked. It only reads which way you face and changes nothing.

Only in VCFI:
- The turn words are in each spoken language (for example "pivot gauche" and "pivot droite" in French), and the new names and Glossary entry are shown in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet.

After installing, use Update and reload the game twice: the turn keys reach the game on the second reload.

The game's add-on that comes with VCF and VCFI is now version 75.

---

## VCF 0.10.97 and VCFI 0.1.38

Published 2026-11-09 10:35 US Mountain Standard Time

### New: zoom the camera by voice

- **"click in"** zooms the camera in one step and **"click out"** zooms it out one step, like one notch of the mouse wheel.
- **Add a number for more steps,** up to ten: "click in five" zooms in five steps, "click out ten" zooms out ten.
- It uses the game's own camera zoom, so it works wherever your mouse pointer is. At the game's closest or farthest zoom, extra steps simply do nothing.
- In the Control Panel the commands are Zoom In and Zoom Out (and Zoom In 2 to 10, Zoom Out 2 to 10), in the Movement group. Like every command, their words can be changed, and each one keeps its own number of steps.
- The Glossary explains it under "Click in / click out (1 to 10)".

Only in VCFI:
- The zoom words are in each spoken language (for example "clic avant" and "clic arrière" in French), and the new names and Glossary entry are shown in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet.

After installing, use Update and reload the game twice: the zoom keys reach the game on the second reload.

The game's add-on that comes with VCF and VCFI is still version 74.

---

## VCF 0.10.92 and VCFI 0.1.37

Published 2026-11-09 10:04 US Mountain Standard Time

### More hidden keys

- **VCF and VCFI had run out of hidden keys for some characters.** New commands, such as an item given words in RENAME AN ITEM, then got no key, and saying their words did nothing (the log said "no key for it in the game yet").
- **45 new key combinations are added:** Alt+Shift with a letter, a number, or one of [ ] ; ' , . / \ `. All 45 were tested in the game first, and all arrived.
- They are handed out only after the keys already in use, so every key you already have stays the same.
- Nothing in the game or on your keyboard uses these combinations by default. If you bound one of them yourself, VCF will not take it.

After installing, use Update and reload the game twice: new keys reach the game on the second reload.

The game's add-on that comes with VCF and VCFI is still version 74.

---

## VCF 0.10.91 and VCFI 0.1.36

Published 2026-11-09 09:37 US Mountain Standard Time

### Important fix: voice commands pressing the wrong things

If your voice commands suddenly opened the wrong windows or did nothing, while plain ones like sit still worked, this is the fix. Please update.

- **What happened:** saying "use that" on a bag item made the game block the add-on. The add-on then switched all its hidden keys off, and they stayed off through restarts and logins. Commands on the game's own keys kept working; everything on a hidden key did not.
- **Fixed:** "use that" now uses the item the way the game allows, like your own macro. A blocked action no longer switches your voice keys off. If your keys were switched off, they come back on the first time you log in with this version.
- "Use that" cannot pick a new bag item during combat; the game does not allow that for any add-on. For something you need mid-fight, such as a healing potion, give it words in RENAME AN ITEM, which works in combat.

### Importing a shared profile

- An import can no longer switch off the Interaction and Movement commands (looting, talking, the window and bag commands, jump, sit, autorun). It can still switch them on and change their words.
- Everything else, such as emotes and chat, still follows the shared profile, off included.
- The import question says so.

Only in VCFI:
- The new import question is shown in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet.

The game's add-on that comes with VCF and VCFI is now version 74. After installing, restart the game once.

---

## VCF 0.10.89 and VCFI 0.1.34

Published 2026-11-07 16:45 US Mountain Standard Time

### New in VCF 0.10.89 and VCFI 0.1.34

- **The Glossary has a new group, WINDOWS BY VOICE,** so you know what to say: start move and stop move, move up, down, left and right, move my box, move page right and move page left, box small, box average and box big, use that and destroy that, and yes do that and no do not.

Only in VCFI:
- The new group is shown in French, German, Spanish and Chinese (Simplified and Traditional), with the words you say in each language. These have not been checked by native speakers yet.

The game's add-on that comes with VCF and VCFI is still version 73.

---

## VCF 0.10.88 and VCFI 0.1.33

Published 2026-11-07 16:38 US Mountain Standard Time

### New in VCFI 0.1.33

VCFI now has the comparison that came to VCF in 0.10.88:

- When the outlined item at a vendor or in your bags is something you can wear or wield, what you have on in that slot shows in its own box, next to the outlined item's tooltip in the lower middle of the screen.
- Rings, trinkets and one-hand weapons show both items you have on.
- Nothing worn in that slot, or an item you cannot wear: no comparison box.
- The boxes follow the tooltip's three sizes, stay on the screen, and keep clear of the vendor window and your bags. When a row does not fit, the comparison boxes stack above.
- It works with the game in any language VCFI supports: it uses the game's own names for the slots.

After installing, reload the game once.

VCF is the same as 0.10.88. The game's add-on that comes with VCF and VCFI is now version 73 in both.

---

## VCF 0.10.88 (VCFI 0.1.32 unchanged)

Published 2026-11-07 16:35 US Mountain Standard Time

### New in VCF 0.10.88

**Comparison with what you have on**
- When the outlined item at a vendor or in your bags is something you can wear or wield, what you have on in that slot now shows in its own box, next to the outlined item's tooltip in the lower middle of the screen.
- Rings, trinkets and one-hand weapons show both items you have on.
- Nothing worn in that slot, or an item you cannot wear: no comparison box.
- The boxes follow "box small", "box average" and "box big", stay on the screen, and keep clear of the vendor window and your bags. When a row does not fit, the comparison boxes stack above.
- The game's own "if you replace this item" summary is not shown in these boxes.

After installing, reload the game once.

The game's add-on that comes with VCF is now version 73. VCFI still uses version 71. This change is not in VCFI yet.

---

## VCF 0.10.86 and VCFI 0.1.32

Published 2026-11-07 15:47 US Mountain Standard Time

### New in VCFI 0.1.32

VCFI now has everything that came to VCF in 0.10.86:

- "start move" puts an outline on the open vendor, your bags or a talk window. Move up, down, left and right move it. "stop move" takes it off, and it switches itself off when its window closes.
- "move page right" and "move page left" turn the vendor's pages.
- The outlined item's tooltip shows in the lower middle of the screen. "box small", "box average" and "box big" set its size.
- "use that" and "destroy that" on the outlined bag item ask first. Answer with X or B, or say "yes do that" or "no do not". Those two answers work for any VCFI question box.
- Switch Side is now called Move My Box.

The words above are the English ones. In French, German, Spanish, Japanese and Chinese, VCFI listens for that language's own words, which show in the control panel. The screens are translated too. Native speakers have not checked these translations yet.

New default words only apply where you have not chosen your own; your own words are kept. After installing, reload the game twice: the new commands get their hidden keys on the second reload.

VCF is the same as 0.10.86. The game's add-on that comes with VCF and VCFI is now version 71 in both.

---

## VCF 0.10.86 (VCFI 0.1.31 unchanged)

Published 2026-11-07 15:32 US Mountain Standard Time

### New in VCF 0.10.86

**Moving through bags, vendors and talk windows by voice**
- "start move" puts an outline on the open vendor, your bags or a talk window. Move up, down, left and right move it. "stop move" takes it off.
- The outline switches itself off when its window closes.
- "move page right" and "move page left" turn the vendor's pages. The outline goes back to the first item on the new page.
- Switch Side is now called Move My Box, with the default words "move my box".

**A tooltip for the outlined item**
- The outlined item's tooltip shows in the lower middle of the screen, clear of the game's own controller tooltip. (The comparison with what you have on came in 0.10.88.)
- "box small", "box average" and "box big" make it half size, normal or twice the size. The size is remembered.

**Use or destroy the outlined bag item**
- Say "use that" or "destroy that". The outline turns teal for use or red for destroy, and VCF asks first.
- Answer with X (yes) or B (no) on the controller, or say "yes do that" or "no do not".
- It cancels by itself after 30 seconds or when the outline moves. Use does nothing while a vendor is open, so nothing is sold by mistake.
- "yes do that" and "no do not" answer any VCF question box, not only this one.

**Fixed**
- The game's "blocked from an action only available to the Blizzard UI" box, which could not be closed, no longer appears when moving through windows or turning vendor pages. The spellbook is no longer part of start move.

New default words only apply where you have not chosen your own; your own words are kept. After installing, reload the game twice: the new commands get their hidden keys on the second reload.

The game's add-on that comes with VCF is now version 71. VCFI still uses version 60. These changes are not in VCFI yet.

---

## VCF 0.10.71 and VCFI 0.1.31

Published 2026-11-06 19:46 US Mountain Standard Time

### New in VCF 0.10.71 and VCFI 0.1.31

- **A new FAQ entry (known issue):** "while fishing, the X to interact is not shown on the bobber." If the X disappears, try moving the camera a bit. If the X isn't showing on the bobber although it is in plain sight, use X on your controller to reel in one cast; the X should then appear for the casts after that.

Everything from 0.10.70 / 0.1.30 is included (grey gear in RENAME AN ITEM, the Hide junk items tick box, items that are ignored, destroyed or sold give up their key, Accept takes loot).

Only in VCFI:
- The new FAQ entry is shown in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet.

The game's add-on that comes with VCF and VCFI is still version 60.

---

## VCF 0.10.70 and VCFI 0.1.30

Published 2026-11-06 19:38 US Mountain Standard Time

### New in VCF 0.10.70 and VCFI 0.1.30

- **RENAME AN ITEM finds grey (junk) weapons and armour.** Grey items you can wear or wield, such as a starting axe, are on the list now, so you can give them your own words and equip them by voice. They are marked "junk".
- **"Hide junk items (grey)"**: a new tick box in RENAME AN ITEM. It is off unless you tick it.
- **An item on the rename list gives up its key when it is ignored, destroyed or sold.** Its words stay. Saying them while you no longer have the item gives an "out of" note and presses nothing. When you carry the item again, it gets a key again at the next update.

Also from 0.10.67 / 0.1.27: when a loot window stays open, saying "accept" takes everything in it.

The game's add-on that comes with VCF and VCFI is now version 60. Open VCF or VCFI first, then start the game (or /reload once if the game is already open) so it loads. After giving an item new words, /reload twice so it gets its key.

Only in VCFI:
- The new tick box is shown in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet.

---

## VCF 0.10.67 and VCFI 0.1.27

Published 2026-11-06 17:54 US Mountain Standard Time

### New in VCF 0.10.67 and VCFI 0.1.27

- **Accept takes the loot.** Sometimes the game leaves the loot window open even with Auto Loot turned on in WoW's settings. When a loot window is open, saying "accept" now takes every item in it. With no loot window, Accept works on quest windows as before.

The game's add-on that comes with VCF and VCFI is now version 59. Open VCF or VCFI first, then start the game (or /reload once if the game is already open) so it loads.

---

## VCF 0.10.66 and VCFI 0.1.26

Published 2026-11-06 17:11 US Mountain Standard Time

### Fixed in VCF 0.10.66 and VCFI 0.1.26

- **Fishing: the bobber is easier to keep.** While your line is out, the helper add-on widens the game's interact range to 30, so the bobber keeps its interact prompt, then puts your own setting back. It only recognised one Fishing spell before, so on most characters it never did this. It now recognises every Fishing rank.
- **Loot, Catch and the other Interact commands** use a key without Shift (also in 0.10.64 / 0.1.24). In WoW, holding Shift while looting flips your Auto Loot setting.
- The helper add-on now quietly notes each loot window (whether the game auto-looted, which keys were held), so a loot problem can be explained. It changes nothing in the game.

After updating: open VCF or VCFI, then start the game so the new add-on (version 58) loads, and /reload twice. If Loot still opens the loot window instead of autolooting, while Auto Loot is turned on in WoW's settings, close the game and start it again once; the game can keep the old Interact key until a restart.

---

## VCF 0.10.64 and VCFI 0.1.24

Published 2026-11-06 16:38 US Mountain Standard Time

### Fixed in VCF 0.10.64 and VCFI 0.1.24

- **Loot (and Catch, Skin, Talk and the other commands that use the game's Interact) no longer use a key with Shift in it.** In WoW, holding Shift while looting flips your Auto Loot setting, so Loot sometimes opened the loot window even with Auto Loot on (for example on a fishing catch). Loot now follows your Auto Loot setting exactly.
- After updating: /reload in the game twice. If Loot still opens the loot window, close the game and start it again once; the game can keep the old Interact key until a restart.

### Fixed in VCFI 0.1.24 only

- **Autorun works again in VCFI.** The autorun change in 0.1.22 used a name VCFI's add-on does not know, so autorun did nothing. It now has its own hidden key, as intended.
- The protection added in 0.1.21 that stops a hidden key's name from ever being typed into chat now works in VCFI too.

The game's add-on that comes with VCF and VCFI is still version 56.

---

## VCF 0.10.63 and VCFI 0.1.23

Published 2026-11-06 16:07 US Mountain Standard Time

### New in VCF 0.10.63 and VCFI 0.1.23

- **A new FAQ entry:** "Accept (or another voice command) does nothing." If ACCEPT doesn't work, make sure the Num Lock key on the keyboard is shown to be ON. Some hidden keys are on the number pad, and they only work while Num Lock is on.

Also included from 0.10.62 / 0.1.22: autorun no longer presses Num Lock. It has its own hidden key. After updating, /reload in the game twice so autorun gets it.

Only in VCFI:
- The new FAQ entry is shown in French, German, Spanish and Chinese (Simplified and Traditional). These have not been checked by native speakers yet.

The game's add-on that comes with VCF and VCFI is still version 56.

---

## VCF 0.10.62 and VCFI 0.1.22

Published 2026-11-06 15:57 US Mountain Standard Time

### Fixed in VCF 0.10.62 and VCFI 0.1.22

- **Autorun no longer presses Num Lock.** WoW's default key for autorun is Num Lock, and pressing it switches Num Lock off for the whole computer. With Num Lock off, the game reads numpad keys as other keys, so several voice commands that use them (such as accepting a quest) stopped working. Autorun now has its own hidden key, which the game's autorun is bound to directly. This happens for every character the next time you open VCF or VCFI.
- VCF and VCFI never use Num Lock, Caps Lock or Scroll Lock as a command's key.

If accept or another command stopped working after you said "autorun", click on your desktop (not the game) and press Num Lock once so its light is on.

After updating, /reload in the game twice so autorun gets its new key.

The game's add-on that comes with VCF and VCFI is still version 56.

---

## VCF 0.10.61 and VCFI 0.1.21

Published 2026-11-05 21:21 US Mountain Standard Time

### New in VCF 0.10.61 and VCFI 0.1.21

- **Words already in use.** If a newer command comes with words you already use for a command that does something different (for example "heal" on a spell and on an item), your command keeps your words. The newer one gets no words, and its words box says PHRASE "HEAL" IS IN USE, REWORD THIS ONE OR THE OTHER ONE until you reword one of the two. Similar words, like "pee one heal" and "pee two heal", are never affected.
- **Commands that do the same thing can share words.** For example, Attack Target and the Attack in your spellbook are the same action, so you can give Attack Target the words "attack target, attack foe" even if "attack foe" is already on Attack. Saying the words does it once, never twice.
- **Attack uses the game's key.** The Attack in your spellbook now uses the key the game gives Attack Target (T by default), not the action bar slot it sits in. This happens for every character the next time VCF reads it from the game.
- **Hunters:** your pet's Attack command no longer takes your own Attack key. It uses the pet's own key again.
- If one copy of the same command is on one of VCF's hidden keys and the other on a key the game gave it, your words go to the game's key and the hidden-key copy is removed, which frees that hidden key.
- **Superfood:** an item that is food and drink in one now gets the words "superfood". You can rename it in RENAME AN ITEM or in the Control Panel.
- VCF never types its own hidden-key names into the game's chat. If a hidden key isn't ready yet, the command is skipped and the log says why.
- **Two new FAQ entries:** what the IN USE notice means, and what to do if Loot, Catch or another Interact command stops working after switching controller mode (restart the game).

Only in VCFI:
- The new texts are shown in French, German, Spanish and Chinese (Simplified and Traditional). Superfood is "superaliment", "Superfood", "superalimento" and 超级食物 / 超級食物. These have not been checked by native speakers yet.

The game's add-on that comes with VCF and VCFI is still version 56.

---

## VCF 0.10.58 and VCFI 0.1.18

Published 2026-11-05 20:16 US Mountain Standard Time

### New in VCF 0.10.58

- **Ignoring a named item now frees its key.** In RENAME AN ITEM, ticking Ignore on an item you gave words to also removes those words and frees its key, so items you no longer use don't use up keys.

### New in VCFI 0.1.18

VCFI gets RENAME AN ITEM (as in VCF 0.10.56 and 0.10.58):

- A new **RENAME AN ITEM** button in the MIC IS box. Click it: VCFI reloads the game for you, then opens the Control Panel with a list of the items your character carries that can be used or worn (armor, weapons, trinkets, food, drink).
- Type your own words next to an item and press Enter. Saying them puts the item on (armor, weapons, trinkets) or uses it (food, drink). For example, give your weapon a name and say it to swap weapons.
- Tick **Ignore** beside an item you never want to see on the list; its words are removed and its key is freed. **Show ignored items** brings one back.
- New words work after your next /reload. Closing the Control Panel ends renaming; click RENAME AN ITEM again to rename more.
- If you say an item's words when you no longer have it, VCFI writes "out of" that item in its log and sends nothing.
- Each character has its own list. Your item words are not given to other characters through shared profiles; only importing a shared profile back onto the same character brings them back.

Only in VCFI:
- The RENAME AN ITEM button, window and messages are shown in French, German, Spanish and Chinese (Simplified and Traditional). With English chosen, VCFI looks the same as VCF. These texts have not been checked by native speakers yet.

The game's add-on that comes with VCF and VCFI is version 56. Open VCF or VCFI, then restart the game, so it loads.

---

## VCF 0.10.56 and VCFI 0.1.17

Published 2026-11-05 18:02 US Mountain Standard Time

### New in VCF 0.10.56

**RENAME AN ITEM: your own words for your items**
- A new **RENAME AN ITEM** button in the MIC IS box. Click it: VCF reloads the game for you, then opens the Control Panel with a list of the items your character carries that can be used or worn (armor, weapons, trinkets, food, drink).
- Type your own words next to an item and press Enter. Saying them puts the item on (armor, weapons, trinkets) or uses it (food, drink). For example, give your weapon a name and say it to swap weapons.
- Tick **Ignore** beside an item you never want to see on the list. **Show ignored items** brings one back.
- New words work after your next /reload.
- Closing the Control Panel ends renaming. Click RENAME AN ITEM again to rename more.
- If you say an item's words when you no longer have it, VCF writes "out of" that item in its log and sends nothing.
- Each character has its own list. Your item words are not given to other characters through shared profiles; only importing a shared profile back onto the same character brings them back.

The game's add-on that comes with VCF is now version 56. Open VCF, then restart the game, so it loads.

---

## VCF 0.10.55 and VCFI 0.1.17

Published 2026-11-05 17:12 US Mountain Standard Time

### New in VCF 0.10.55

**The game's own preset keys, by voice**
Each of these presses the game's own key for it, so it follows you if you change that key in the game:
- "attack target" (T), "last enemy" (G), "previous enemy" (Shift+Tab), "target pet" (Shift+F1)
- "open all bags" (Shift+B), "autorun" (Num Lock), "sheathe weapon" (Z)
- "professions" (K), "reputation" (U), "pee vee pee" for PvP (H), "group finder" (I), "pet journal" (Shift+I), "nameplates" (V)

**Fixes**
- Find Friend and Next Friend now start on Ctrl+Tab, and Guild Window on J: the game's own keys. (Characters VCF already knew were not affected.)
- Legacy gets its key Y as soon as VCF opens, on characters that had the old Achievements with no key.

**FAQ**
- New entry: "Fishing won't work by voice. What can I do?" Fishing by voice has been tested and works through a bar slot that /zenvc bars places.

### New in VCFI 0.1.17

VCFI gets the same as VCF 0.10.55 (with /zenvci in the FAQ).

Only in VCFI:
- The new commands' words in your language, for example French "attaquer cible", German "Ziel angreifen", Spanish "atacar objetivo", Japanese "ターゲットを攻撃", Chinese "攻击目标" / "攻擊目標". Their names on the screen and the new FAQ entry are translated too.
- These words have not been checked by native speakers yet. You can change any of them in the Control Panel.

---

## VCF 0.10.53 and VCFI 0.1.16

Published 2026-11-05 16:19 US Mountain Standard Time

### New in VCF 0.10.53

- **Legacy replaces Achievements.** WoW Forever has no achievements: the Legacy System takes their place. Say "legacy" to open the Legacy panel. It uses your game's own Legacy key (Y unless you changed it).
- **Riding is hidden until learned**, like Archaeology. Riding is a skill with nothing to use. Getting on and off a mount is done by using the mount itself, which will show with your items once you have one.

### New in VCFI 0.1.16

VCFI gets the same as VCF 0.10.53:

- **Legacy replaces Achievements.** Say the word for Legacy in your language to open the Legacy panel, with your game's own Legacy key (Y unless you changed it).
- **Riding is hidden until learned**, like Archaeology.

Only in VCFI:

- The spoken word for Legacy: French "héritage", German "Vermächtnis", Spanish "legado", Japanese "レガシー", Chinese (Simplified) "传承", Chinese (Traditional) "傳承". The command's name is shown the same way on the screen. These words have not been checked by native speakers yet; you can change them in the Control Panel.

---

## VCF 0.10.52 and VCFI 0.1.15

Published 2026-11-05 15:52 US Mountain Standard Time

### New in VCF 0.10.52

**Profession abilities on your bars (ALPHA TESTING)**
- Cooking, First Aid, Basic Campfire, Smelting and the crafting windows are now found from your game, even though they are not in the spellbook.
- They show in their own group, "Professions (ALPHA TESTING)". That label goes away once they are proven.
- They only work from an action bar slot with a key. Type /zenvc bars in the game's chat to see where they would go, then /zenvc bars yes to place them, then /reload twice.
- Fishing is not part of this test: it keeps its own Professions group and works as before, from a keyboard bar slot with a key.

**FAQ**
- New entries explain the /zenvc bars, /zenvc bars yes and /zenvc undo lines that sometimes show in the game's chat, and whether /zenvc bars yes is an alternative to reloading twice.

### New in VCFI 0.1.15

VCFI gets everything VCF got today (VCF 0.10.51 and 0.10.52):

**Your spells come from your own spellbook**
- VCFI now takes every class spell from your character's real WoW Forever spellbook. The old built-in class lists (written for a different version of WoW) are gone, so the list only shows what your character can really use.
- Words you gave to a spell are kept.
- Passive spells and racials (always on, nothing to press) no longer get a key. The game itself says which ones are passive.
- Active racials such as Walk on Air, Skysight and Shatter Curse are now in the list.

**Grouped the way the game does it**
- Spells are grouped like your spellbook: General, one group per talent tree, Talents, and Items.
- Your character's name is in the group, for example "Warrior Gallagar · Spellbook: Arms".
- A Hunter's or Warlock's pet commands sit next to the pet's own abilities.

**Updates itself when you reload**
- Learn a new spell, then /reload twice and keep playing. VCFI picks up your character's new spells, talents and items by itself. VCFI never reloads your game on its own.
- The line under the buttons now counts your character's spells and items, and how many are new.

**Food, drink and potions**
- Food and drink get short words: "eat bread", "eat jerky", "drink water".
- Health potions: "drink aitch pee" or "drink health pot". Mana potions: "drink em pee", "drink mah nah pot" or "drink man nah pot".
- Food or drink you no longer carry is switched off and gives up its key, so it never presses a slot that now holds something else.

**Interact (loot, talk, shop, gathering)**
- VCFI keeps its own Interact key. If you give Interact a key of your own in the game, VCFI adds it as a second key. Only one is ever sent.

**Profession abilities on your bars (ALPHA TESTING)**
- Cooking, First Aid, Basic Campfire, Smelting and the crafting windows are found from your game and shown in "Professions (ALPHA TESTING)". Use /zenvci bars, then /zenvci bars yes, then /reload twice. Fishing works as before.

**Other**
- Close All is removed. It had no key in the game. Say "go back" to close a window.
- Your character's race now comes from the game.
- New FAQ entries about /zenvci bars, /zenvci bars yes and /zenvci undo.

Only in VCFI:

**Your language**
- The new group names, messages and FAQ entries are shown in French, German, Spanish and Chinese (Simplified and Traditional). With English chosen, VCFI looks the same as VCF.
- Food, drink and potion words follow the language VCFI listens in:
  - French: "manger pain", "boire eau", "boire potion de soins", "boire potion de mana"
  - German: "Brot essen", "Wasser trinken", "Heiltrank trinken", "Manatrank trinken"
  - Spanish: "comer pan", "beber agua", "beber poción de salud", "beber poción de maná"
  - Chinese (Simplified): "吃" or "喝" with the item's name, "喝治疗药水", "喝法力药水"
  - Chinese (Traditional): "吃" or "喝" with the item's name, "喝治療藥水", "喝法力藥水"
  - Japanese: the item's name stays its words.
- These words have not been checked by native speakers yet. You can change any of them in the Control Panel.

---

## VCF 0.10.51 and VCFI 0.1.13

Published 2026-11-05 15:11 US Mountain Standard Time

New in VCF:

**Your spells come from your own spellbook**
- VCF now takes every class spell from your character's real WoW Forever spellbook. The old built-in class lists (written for a different version of WoW) are gone, so the list only shows what your character can really use.
- Words you gave to a spell are kept.
- Passive spells and racials (always on, nothing to press) no longer get a key. The game itself says which ones are passive.
- Active racials such as Walk on Air, Skysight and Shatter Curse are now in the list.

**Grouped the way the game does it**
- Spells are grouped like your spellbook: General, one group per talent tree, Talents, and Items.
- Your character's name is in the group, for example "Warrior Gallagar · Spellbook: Arms".
- A Hunter's or Warlock's pet commands sit next to the pet's own abilities.

**Updates itself when you reload**
- Learn a new spell, then /reload twice and keep playing. VCF picks up your character's new spells, talents and items by itself. VCF never reloads your game on its own.
- The line under the buttons now counts your character's spells and items, and how many are new.

**Food, drink and potions**
- Food and drink get short words: "eat bread", "eat jerky", "drink water".
- Health potions: "drink aitch pee" or "drink health pot". Mana potions: "drink em pee", "drink mah nah pot" or "drink man nah pot".
- Food or drink you no longer carry is switched off and gives up its key, so it never presses a slot that now holds something else.

**Interact (loot, talk, shop, gathering)**
- VCF keeps its own Interact key. If you give Interact a key of your own in the game, VCF adds it as a second key. Only one is ever sent.

**Other**
- Close All is removed. It had no key in the game. Say "go back" to close a window.
- Your character's race now comes from the game.

---

## VCF 0.10.45 and VCFI 0.1.13

Published 2026-11-04 23:36 US Mountain Standard Time

New in VCFI:

- **CLOSE CHAT** clears the text from the chat bar. Then press B on the controller, or say ESCAPE (the default word; use whatever word you've chosen if you changed it), to exit chat mode.
- **SEND CHAT** sends the text as chat from you.
- Both have spoken words in every VCFI language: French, German, Spanish, Japanese, and Chinese (Simplified and Traditional).
- The Glossary has entries for Close chat and Send chat, in each screen language.
- The Glossary is sorted by topic, then alphabetically within each topic, in your screen language.

---

## VCF 0.10.45 and VCFI 0.1.12

Published 2026-11-04 23:22 US Mountain Standard Time

New in VCF:

- The Glossary now has its own entries for **Close chat** and **Send chat**.
- The Glossary is sorted by topic, then alphabetically within each topic.

---

## VCF 0.10.44 and VCFI 0.1.12

Published 2026-11-04 20:40 US Mountain Standard Time

VCF 0.10.44. VCFI is unchanged at 0.1.12. VCF and VCFI are still in testing.

New in VCF:

- **CLOSE CHAT** clears the text from the chat bar. Then press B on the controller, or say ESCAPE (the default word; use whatever word you've chosen if you changed it), to exit chat mode.
- **SEND CHAT** sends the text as chat from you.

---

## VCF 0.10.43 and VCFI 0.1.12

Published 2026-11-04 16:58 US Mountain Standard Time

First release. VCF and VCFI are still in testing.

- **VCF 0.10.43:** English.
- **VCFI 0.1.12:** French, German, Spanish, Chinese (Simplified), Chinese (Traditional), Japanese and English.

---

## Voice Language Test 1.1.0

Published 2026-11-04 00:26 US Mountain Standard Time

The voice language test, version 1.1.0. Download VOICE.LANGUAGE.TEST.exe and its READ ME below, then run the exe. There is no installer and nothing is uploaded. It saves a report on your desktop, and your own list if you use TEST CUSTOM LIST. You choose whether to email your report to vcfireports@gmail.com.

New in 1.1.0:
- The license is shown first: click I AGREE to continue.
- Choose TEST VC WORDS (VCFI's own words) or TEST CUSTOM LIST to type and test your own words, one phrase per line.
- Your own list works like VCFI's words: 20 phrases or fewer are done in one go; a longer list stops after 20 and offers 10 more at a time. Testing every phrase still shows the thank-you screen.
- A Finish button on every phrase lets you stop early and save a report of what you have done.
- Your custom list is saved on your computer for next time, in %APPDATA%\Voice language test\custom list.txt (delete that folder to remove it).
- The report says which test you chose.
