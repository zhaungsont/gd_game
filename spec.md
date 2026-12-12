# Taipei zombie FPS and tower defense
## Gameplay specification · Draft 01

**Purpose.** Find out whether exploring Taipei, unlocking a neighborhood and seeing the resistance defend it makes the player want to head out again.

This document is the current reference for gameplay rules. It supersedes conflicting rules in [the concept notes](GAME_CONCEPT.md). **Locked** and **unlocked** are the only block states. The number of zombies on the street can change independently of access to facilities.

**How to read this draft.** Rules describe the agreed design. **Tentative** marks a direction still under consideration. **Examples** preserve content ideas without committing every example to the MVP. **Open** questions are grouped in [§12](#12-open-questions). The playtest prompts in §11 are suggestions for evaluating the experience.

## 1. Core experience and MVP boundary

The player is a Taiwanese man in his twenties moving through a realistic, continuous, first-person Taipei. The pace alternates between curiosity, danger, relief and the satisfaction of seeing a plan work. Movement should feel nimble, gunplay satisfying and exploration worthwhile even during quiet stretches. Players choose how much time to spend on local defense.

| MVP constraint | Specification |
| --- | --- |
| Playable area | 3–5 interconnected blocks in a continuous urban environment. |
| Approximate scale | Roughly 200 m × 200 m per block. Boundaries follow actual streets and buildings. Shapes and dimensions may vary. |
| Boundaries | No visible grid or dividing lines. The player and zombies can cross between blocks freely. A locked block is open to exploration. |
| Starting conditions | Every block starts locked and infested. No safehouse or associated rooftop farm is unlocked at the start. |
| Pacing | Players explore at their own pace. There are no scheduled zombie waves. |
| Scope | The map size is set. The exact location, content selection and which systems need to be present in the first playable version remain open. |

### The loop

1. **Explore.** Read the street, look for entrances, follow a sound, collect supplies or discover a shortcut.
2. **Reduce infestation.** Fight through a locked block. Use movement, the environment and available companions to deal with encounters. The player chooses when to push farther.
3. **Unlock.** When infestation falls to the threshold, the block unlocks. Its safehouse and associated facilities become available immediately.
4. **Regroup.** Save at the safehouse, adjust the loadout, prepare defenses, tend a rooftop plot if present or advance time using the bed.
5. **Choose how to leave the street.** Assign guards, deploy turrets, use both or leave without either. Stay to watch the resistance respond to incoming zombies, or continue exploring.
6. **Return on the player's terms.** Streets may become dangerous again. The player can still use unlocked facilities and move on without restoring the defenses.

## 2. Blocks, infestation and facilities

### Access rules

| Rule | Locked | Unlocked |
| --- | --- | --- |
| Walk streets and enter ordinary accessible buildings | Yes | Yes |
| Safehouse and associated facilities, including any rooftop farm | Unavailable | Permanently available in the current playthrough |
| Assign local NPC guards | No | Yes, throughout the block |
| Deploy stationary turrets | Limited by the current deployment allowance | No numerical cap. Building still costs materials. |
| Zombie movement across boundaries | Unrestricted | Unrestricted |
| Contribution to the unique block count | 0 | 1, regardless of local danger or defenders |

**B1. Unlock trigger.** A locked block unlocks when its degree of infestation falls to or below its threshold. The measure, threshold value and treatment of wandering or hidden zombies are open (Q01). There is no separate requirement to station guards or visit the safehouse before the unlock takes effect.

**B2. Permanence.** There is no transition back to locked during play. An increase in infestation, the loss of every defense or a decision to skip defense cannot revoke access, undo an upgrade or award the same unlock again. Loading an earlier save restores the state at the time of that save (§3).

**B3. Street activity.** Unlocking does not visually transform the streets. Local zombie respawning initially stops. Zombies can walk in from other blocks or arrive from predefined special spawn points. The earlier design allows local respawning to resume if resistance fails or is absent. The precise conditions remain open (Q02). Any such change affects street danger only.

**B4. Optional defense.** A defended neighborhood should usually handle incoming zombies on its own. Losing defenses should be uncommon where resistance is established. A player who enjoys more encounters can leave a block undefended without giving up its facilities. Routine intervention should rarely interrupt an outing.

## 3. Safehouses, saving and death

- **S1. Sanctuary.** Each block has a safehouse. Zombies can never enter a safehouse, including during pursuit or when the surrounding streets are heavily infested. This guarantee applies to the safehouse interior. Access to a rooftop farm does not imply the same protection.
- **S2. Services.** Any unlocked safehouse allows manual saving, fast travel to that safehouse, loadout management and construction of stationary turrets and robot dogs. Every safehouse has a bed that advances time to daylight or nightfall.
- **S3. Death.** When the player dies, all progress since the most recent save is lost. The player must load that save to continue. This covers gains and losses, including block unlocks, items collected or spent, deployments and NPC deaths since that save.
- **S4. Unlock versus save.** Unlocking a block grants access to saving there. No automatic save on unlock has been specified. A saved unlock survives a later reload of that save even if the resistance subsequently fails.

**Open first-session case (Q03).** All blocks begin locked. What happens on death before the player has ever saved? The first opportunity to build turrets and robot dogs also depends on unlocking a safehouse.

## 4. Player actions, loadouts and progression

### Movement and equipment

The player can sprint, crouch, jump, vault and climb over moderately sized obstacles. Sprinting consumes stamina. Crouching removes footstep noise, reduces the chance of being spotted and allows passage under some shutters.

| Category | Gameplay rule |
| --- | --- |
| Carried loadout | Switch between one longarm, one sidearm, one special weapon and multiple throwables. |
| Ownership | Finding a new gun adds it to the collection. At any unlocked safehouse, the player can select owned guns and apply owned attachments. |
| Variants | Distinct appearances and five comparison stats — damage, fire rate, handling, accuracy and capacity. |
| Ammo | Variants in a category share ammunition. For example, the AK-47 and M4A1 variants share the longarm pool. |
| Item examples | Special weapons include a flamethrower and RPG. Throwables include grenades and Molotov cocktails. |
| Customization | Silencer, stability upgrade, optics (1–2×, 3–5×, 7–10×), capacity upgrade, cosmetic skin, lightweight upgrade and flashlight for dark areas. |

### Progression targets (tentative)

Count distinct unlocked blocks. Each block can contribute once. Returning, defending it, losing defenses or sleeping never adds another point to the count. Health and stamina grow gradually. The exact steps and whether the short MVP reaches the full set of endpoints are open (Q06).

| Attribute | Starting value | Proposed endpoint |
| --- | ---: | ---: |
| Maximum health | 100 HP | 200 HP |
| Maximum stamina | 100 | 200 |
| Robot dogs deployed at once | 1 | 3 |
| Stationary turret allowance in locked areas | 1 | 3 |
| Material cost of resistance construction | 100% of base | 50% of base |

The last unlock leaves no locked blocks on the MVP map. When setting milestones, consider whether the player gets a chance to enjoy a higher locked-area allowance before then.

## 5. Resistance and companions

### Local defenses

Build stationary turrets and robot dogs at an unlocked safehouse and deploy them outside. Limits apply to deployed units. Gathering materials for defenses should fit naturally into exploration.

| Defense | Behavior | Constraints |
| --- | --- | --- |
| Stationary turret | Automatically engages the closest enemy. | Costs materials. Unlimited ammo, limited HP. Zombies can destroy it. The block rules in §2 determine the cap. No silencer option. |
| Robot dog | A four-legged mobile turret follows the player and engages zombies. | Costs materials. Unlimited ammo, limited HP. The team allowance in §4 applies across the outing. Eligible for team stealth. |
| Traps | Reward creative placement and give players more ways to influence encounters. | Cost materials. Specific types and effects are open. |
| Human guards | The player assigns rescued NPCs to positions in unlocked blocks, including reachable upper floors and rooftops. | Guards can be injured or killed, subject to the presence rule below. |

Guards chat in quiet periods, acknowledge the player, react to approaching zombies and return to their assigned positions after an encounter. Players should have time to observe the results of their layout.

### Human NPCs

- **Companion.** A friendly human travels with the player, can equip weapons, helps during encounters and crouches when the player does.
- **Presence rule.** Human NPCs have health bars. Zombies and environmental hazards can kill guards or companions only when the player is present to witness it. A defense can fail while the player is away without killing any human NPC. The exact meaning of present and what happens to those guards are open (Q07).
- **Recruitment (tentative).** The current preference is to meet and rescue recruits through authored missions. Random street recruitment remains undecided.
- **Team stealth.** When the traveling team has the silencer upgrade equipped throughout and is crouching, zombies ignore the human companion and accompanying robot dogs. The player can still be spotted. A companion's movement should not accidentally expose the player. Stationary turrets and local guards are outside this exception.

## 6. Zombies and encounters

Zombies are sluggish. They follow walkable routes around obstacles and up stairs, cannot climb and can hurl nearby objects. They pursue humans and attack defenses. They can cross block boundaries regardless of access status.

### Perception and pursuit

| Situation | Expected response |
| --- | --- |
| A valid target becomes visible | Sight takes priority over sound. The player, human companion, guards, other human NPCs, turrets and robot dogs have equal priority. Pursue the first valid target seen, subject to team stealth. |
| No target is visible and the zombie hears the player's footsteps | Pursue the player. Crouching eliminates footstep noise. |
| Nearby unsilenced gunfire, an explosion, a store alarm or the Jeep crash | Investigate the source if no higher-priority cue applies. |
| A silenced shot occurs | The shot itself never alerts zombies, even at close range. |
| The zombie loses track of the player | Pursuit eventually ends. Duration and rules for reacquiring a target remain open. |

### Appearance and possible drops

Most zombies look like everyday people in Taipei. Occupation, clothing and location give clues to possible loot. Drop rates remain open.

| Variant | Usual surroundings | Possible loot |
| --- | --- | --- |
| Police officer | Police stations and police vehicles | Guns and ammunition |
| Paramedic or nurse | Hospitals and ambulances | Medkits |
| Construction worker | Construction sites | Building materials |
| Helmeted delivery rider | Food delivery scooters | Food |
| Office worker | Office building entrances | Regular loot |
| Supermarket employee | Supermarkets | Regular loot |
| Street vendor | Traditional markets and night markets | Food |
| Convenience store employee | Convenience stores | Regular loot |

## 7. Loot, healing, farming and souvenirs

### Supplies

Store contents reflect the business. Searching a neighborhood should provide useful finds without turning material collection into repetitive work.

| Find | Purpose | Sources |
| --- | --- | --- |
| Food | Restores 15 HP per item. | Restaurants, cafés, supermarkets, harvests and certain zombie drops. |
| Medkit | Restores 75 HP. | Ambulances, pharmacies and occasional zombie drops. |
| Guns, attachments and ammunition | Expand the permanent collection and replenish category ammo pools. | Exploration and the applicable drops in §6. |
| Materials | Build turrets, robot dogs and traps. | Stores and occasional zombie drops. |
| Seeds | Establish renewable food or medicinal crops. | Seed shops (種子行), garden centers, flower market gardening stalls and rooftop garden supply shelves. |

**Scarcity.** As the number of distinct unlocked blocks rises, food and medkits spawn less often. Each block counts once. Sleeping, sightseeing, revisiting and changes to local resistance do not increase scarcity.

**Food variety.** All ordinary food has the same healing value. There is no hunger meter, nutrition tracking, spoilage or cooking requirement.

| Venue | Examples |
| --- | --- |
| Convenience store | 茶葉蛋、御飯糰、關東煮 |
| Breakfast shop | 蛋餅、蘿蔔糕、鐵板麵 |
| Night market | 鹽酥雞、地瓜球、臭豆腐 |
| Beverage shop | 珍珠奶茶、冬瓜茶 |
| Fruit stand | 芭樂、蓮霧、鳳梨、香蕉 |
| Bakery | 菠蘿麵包、蔥花麵包 |
| Local restaurant | 滷肉飯、牛肉麵、雞肉飯 |
| Supermarket | 乖乖-style snacks, instant noodles, canned food |

### Rooftop farming

Some blocks have designated planting sites, including rooftop farms. Unlocking the block makes those sites permanently available. Supply seeds once, then collect repeated harvests without routine upkeep. Mature crops wait indefinitely for the player. Ordinary crops supply food. Medicinal harvests restore HP, with the amount still open. An early farm provides a reliable source of healing as scavenging yields less.

### Souvenirs

Players can collect a set of distinctive Taiwanese decorative objects. The initial list includes a Taipei 101 miniature near the tower itself, a Tatung electric cooker (大同電鍋), blue-and-white slippers (藍白拖) and a Chiang Kai-shek Memorial Hall miniature (中正紀念堂). The list may expand. Which objects fit the chosen MVP location is open.

## 8. Taipei, traversal and the changing world

### Place, sound and time

Ordinary Taipei streets matter as much as landmarks. Aim for a grounded visual style, believable scale and room for understated humor. Distant emergency broadcasts are in Mandarin. The protagonist speaks Mandarin, Taiwanese or both. The creator may record his lines.

| Reference | Details to draw from |
| --- | --- |
| Location candidates | Taipei 101 and surrounding streets, Ximending (西門町), Gongguan (公館), MRT stations, night markets and everyday neighborhoods. |
| Streets and homes | Covered arcades (騎樓), metal window grilles (鐵窗), external air-conditioning units, sheet-metal rooftop additions (頂樓鐵皮屋違建), Taiwanese road signs, Traditional Chinese storefronts and campaign banners (競選布條). |
| Shops | 7-ELEVEN, FamilyMart (全家), PX Mart (全聯福利中心), breakfast shops, claw machine shops, lottery shops (彩券行) and traditional markets. |
| Transport | Taipei buses, YouBike stations, Taiwan Taxi (台灣大車隊) cabs, scooters and Gogoro electric scooters. |
| Neighborhood landmarks | Post offices, temples (寺廟) and Earth God shrines (土地公廟). |

A full day–night cycle changes the feel of familiar streets. Power outages leave some areas unlit at night. A flashlight helps players find their way. Weather changes and includes heavy rain, with water pouring off rooftops, rain drumming on metal awnings and shop lights reflecting on wet streets.

### Exploration and physical interactions

- **Entrances.** Make accessible doors, breakable windows and half-open rolling shutters (鐵捲門) visually recognizable. Players can walk in, climb through a broken window or crouch beneath a shutter. Some store windows trigger alarms that draw zombies.
- **Interiors.** Some locked ground-floor rooms contain zombies and loot. Destructible doors or locks provide entry. Stairs can connect upper floors and rooftops, which may also be reachable by zombies.
- **Shortcuts.** Some destructible chain-link gates reveal new routes between blocks. Selected collapses can eliminate zombies in the affected area and sometimes open a passage.
- **Physics.** Players can move and throw certain explosive game props, which can react to a later hit. Vehicles can explode from accumulated damage or a designated in-game weak point.
- **Fire.** Fire spreads and damages players and zombies. A burning zombie can ignite nearby scenery, other zombies, turrets, human NPCs and explosive props. The NPC presence rule still applies.

## 9. Encounter catalog

These are approved scene ideas. The MVP selection is open. A scene's listed time or condition is part of its identity. Repeat behavior is undecided.

| Scene | Player experience |
| --- | --- |
| One-way trip | A drop from a ladder or a collapsing entrance cuts off the way back. Find another exit, possibly separated from the companion. |
| Supermarket blackout | In PX Mart the refrigerators, music and lights cut out together. Emergency lights come on. Something falls from a shelf. The companion whispers 「欸……你有沒有聽到？」 |
| Military Jeep crash | A speeding Jeep hits a wall as the player arrives. The bang draws nearby zombies. Stay for valuable gear in the wreck or leave. |
| Midnight call | At one safehouse, a phone booth rings at midnight if the player is nearby. Answering reveals a mysterious voice. |
| 蝦皮取貨 | A humorous side errand to collect a Shopee parcel for a homebody who refuses to go outside. |
| 6 PM garbage truck | The familiar collection melody starts at 6 PM. Everyone gathered around the truck is a zombie. The music keeps playing. |
| Abandoned wedding banquet | An upstairs hall, untouched dishes, a sentimental Mandarin song and a wedding slideshow. Something moves behind the curtains as the photos keep changing. |

## 10. Example outing

The [30-minute Gongguan scene](GAME_CONCEPT.md#a-possible-30-minutes-in-gongguan) illustrates the desired rhythm. It starts after the first unlock and does not prescribe a playtime target or map location.

Leave a safehouse in the late afternoon, check the farm and pass two guards chatting. A side alley reveals a shortcut. Across the street, a supermarket draws the player inside. An encounter spills into a back stairwell and ends with a quiet view of Taipei 101. Later, after unlocking another block, the player can shelter under an awning and watch the guards deal with wandering zombies before heading out again.

## 11. Gameplay checks

### Expected outcomes

Use these examples to check the rules without committing to particular controls, screens or technology.

| Situation | Expected result |
| --- | --- |
| Start a new game and walk between two blocks. | Both are locked. Neither blocks movement. Neither safehouse grants services. |
| Infestation remains above the threshold, then falls exactly to it. | The block stays locked until the threshold is reached. At that point its safehouse and any associated farm become available together. The unique count rises by one. |
| Leave without assigning anyone, or lose every defender later. | The block stays unlocked. The farm, safehouse services and unlocked placement rules remain available. No repeat unlock or scarcity change occurs. |
| Flee into an unlocked safehouse while pursued. | No zombie follows inside, regardless of street conditions. |
| Save in A, unlock B, collect an item, then die before saving again. | Loading the last save restores A unlocked and B locked. The new item and B's contribution to the unique count are gone. |
| Unlock B, save in B, then lose defenses and die. | Loading the last save restores B unlocked and the defenses as they were when saved. |
| Deploy the current stationary allowance in a locked area, then unlock it. | The numerical cap there disappears. Material costs still apply. The separate robot dog limit does not disappear. |
| Leave a guard behind while the player is away from the neighborhood. | The guard cannot die out of the player's presence, even if the local defense fails. |
| The team meets the stealth conditions and a companion takes an exposed route. | Zombies ignore the companion and robot dogs. The player can still be spotted. |
| Leave a mature crop, sleep and return much later. | The harvest is still available. Time alone has not increased scarcity. |

### Suggested playtest prompts

1. **Curiosity.** Did you choose to follow a sound, inspect a shop or look for another way through? What caught your attention?
2. **Clarity.** Could you explain what caused the unlock, what became available and why there might still be zombies nearby?
3. **Defense.** Did you want to stay and watch your guards? If you chose to leave, did you feel free to keep exploring?
4. **Pacing.** Where did you feel pressured, relieved or bored? Did a return trip feel different from the first visit?
5. **Motivation.** After the first unlock, what made you want to enter the next block?

## 12. Open questions

Questions are grouped in suggested discussion order. None of the alternatives below are decided requirements.

### First pass — decisions that shape the first outing

| ID | Decision needed |
| --- | --- |
| Q01 · Infestation | What lowers infestation and what is the threshold? How do incoming zombies, zombies leaving a block, unopened interiors and time away affect partial progress? Can the player understand progress without hunting one hidden zombie? |
| Q02 · Returning danger | When can local spawning resume in an unlocked block? What distinguishes no guards by choice from a failed defense? What limits the frequency of incursions? What remains active when neighboring blocks are all unlocked? |
| Q03 · First life | Where does the player start, with what supplies and support? What happens if the player dies before the first save? How does the player learn where to save? |
| Q04 · Player feedback | How do players recognize a block, read infestation, know when they have unlocked facilities and find their way back without visible borders? How are health, stamina, inventory, companion status and saved progress communicated? |
| Q05 · MVP selection | Which 3–5 blocks, entrances, shortcuts and facilities are included? Which aspects of defense, companions, farming, time, weather and authored encounters are needed to judge the loop? What pace and level of challenge should the first two outings have? |
| Q06 · Progression | What changes at each unique unlock in a 3-, 4- or 5-block layout? Which endpoints fit the MVP? How steeply does food and medkit availability decline, and which sources are affected? Is a separate skill tree wanted? |

### Second pass — interactions and edge cases

| ID | Decision needed |
| --- | --- |
| Q07 · Humans | What counts as being present to witness a death? What happens to vulnerable guards when the player leaves or returns? Are injuries recoverable? How are recruits acquired, equipped, assigned, moved or replaced? How many companions can travel together and what commands are available? |
| Q08 · Defenses | Is the locked-area turret allowance shared or per block? What happens to that allowance when a block unlocks? Where can defenses be placed, retrieved or reassigned? How are construction costs set? Are repairs available? What trap types fit the experience? |
| Q09 · Saving and travel | Are there automatic saves, multiple slots or restrictions on manual saves? How do quitting and resuming work? Where can fast travel start and how much time does it consume? Can danger outside interrupt safehouse services? |
| Q10 · Movement and encounters | What makes movement feel nimble? Decide sprint duration, recovery, fall consequences, obstacle limits, injury feedback and difficulty. How long does pursuit last? How are simultaneous sightings, unreachable targets, companion separation and transitions into or out of team stealth handled? |
| Q11 · Inventory and loot | Which items are picked up automatically? What are carrying limits, duplicate rules, storage access, healing limits, regular loot, drop frequencies and restocking rules? How are owned items and loadout choices presented? |
| Q12 · Farming | Which sites and seeds exist, how many plots are available and what are growth time, yield and medicinal healing values? Can plants be replaced? What does sleeping do to growth? What happens if inventory is full? |
| Q13 · Time and persistence | How long are day and night? How often does it rain? What changes during sleep or absence? Which shortcuts, damage, fire effects, loot and event outcomes persist on revisits? Can timed events repeat or be missed? |
| Q14 · Presentation and discovery | Which cues distinguish usable entrances and interactable objects? How do audio, dialogue and visual feedback convey danger and quiet? How are souvenirs tracked or displayed? Which language or mix of languages does the protagonist use? |
