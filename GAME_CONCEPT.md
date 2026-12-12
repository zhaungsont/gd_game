# Game concept — Taipei zombie FPS and tower defense

*Early concept for a 3D Godot game. The main story, progression systems and MVP scope are still taking shape.*

Play a Taiwanese man in his twenties exploring a detailed, realistic Taipei. Fight alongside a human companion, rescue survivors and clear infested streets to advance the story. After clearing a neighborhood, organize a local resistance and watch it defend the streets, or leave the area undefended and keep exploring.

## Taipei at street level

The player sees one continuous open world of streets, cars, scooters, shops, high-rises and roaming zombies. Blocks are a design tool. There are no visible dividing lines, and zombies can walk freely between blocks.

- **Places.** The streets around Taipei 101, Ximending (西門町), Gongguan (公館), an MRT station, a night market and everyday Taipei neighborhoods are all under consideration.
- **Street details.** Covered pedestrian arcades (騎樓), Taiwanese road signs and storefronts with Traditional Chinese signs help the player feel present in Taipei.
- **Voices.** Distant emergency broadcasts play in Mandarin. The protagonist speaks Mandarin, Taiwanese or both. The creator may record his lines.
- **Tone.** The story is still open. Avoid a heavily serious or sad tone and avoid outright comedy.

### Buildings and shortcuts

Some ground-floor stores are open to explore. Their contents reflect the kind of shop. Other ground-floor spaces have locked doors that can be opened through the game's lock or door destruction mechanics. Zombies and loot await inside.

Some buildings have stairs to upper floors or rooftops where the player can assign guards or place turrets. Zombies cannot climb over obstacles, but they can walk up stairs and reach defenders above street level.

Some locked chain-link gates conceal routes between blocks. Destroying a gate opens the route, often rewarding curious players with a shortcut.

## Clearing a block and holding it

Every block starts infested. The player explores and clears streets at their own pace. There are no scheduled waves.

**Clearing a block permanently unlocks its safehouse. Keeping the streets clear is optional.** Players who enjoy tower defense can watch their arrangements work. Players who prefer more zombie encounters can skip placing defenders and continue the story.

| Block condition | What happens on the streets | Safehouse |
| --- | --- | --- |
| Uncleared | The block starts full of zombies. The player can deploy a limited number of turrets. | Locked |
| Cleared | Local zombie respawns stop. Zombies can still enter from elsewhere. The player can assign guards and place turrets throughout the block. | Unlocked for saving, fast travel, loadout management and building turrets and robot dogs |
| Overrun | Local zombie respawns resume. The player encounters more zombies here. | Stays unlocked with all its functions |

Clearing a block leaves the streets visually unchanged. The new activity comes from the resistance and the zombies it encounters. Clearing can also open access to interiors, rooftop farms and story locations.

### Human NPCs

**Recruitment is tentative.** The current idea is to meet and rescue people through missions. Random encounters with potential recruits on the street are outside this proposal.

**NPC deaths.** Human NPCs have health bars. Zombies and environmental hazards can kill them only when the player is present to witness it. This applies to the companion and guards, including during a block overrun. How the game determines whether the player is present is still open.

### Local resistance

The player can assign rescued human NPCs to guard positions anywhere in a cleared block, place turrets, or combine the two. Zombies can arrive from uncleared blocks or predefined special spawn points. They can destroy turrets. Guards follow the same rule for NPC deaths during these encounters.

Defenders should normally cope without the player returning. An occasional overrun gives the player more zombies to fight. It should be uncommon in defended blocks, and the player should feel free to move on without constant upkeep.

Guards chat during quiet periods, acknowledge the player, react when they notice approaching zombies and return to their assigned positions after an encounter.

The exact trigger for an overrun, including what happens when a player deliberately leaves a block undefended, is still open. Turret repairs and healing guards are also undecided.

## Defenses

The player builds turrets and robot dogs at an unlocked safehouse, then deploys them outside. The limits below apply to deployed units. Turrets, robot dogs and traps all cost materials. Gathering materials should fit naturally into exploration and avoid repetitive chores.

| Defense | Behavior | Limits |
| --- | --- | --- |
| Turret | Automatically fires at the closest enemy. | Unlimited ammunition, limited HP. No placement cap in cleared blocks. In uncleared areas the intended cap ranges from one to five, depending on skill points. |
| Robot dog | A four-legged mobile turret follows the player and shoots zombies. | One deployed at a time. Unlimited ammunition, limited HP. |
| Traps | Reward creative placement and give the player more ways to engage zombies. | Specific types and effects are undecided. |

The skill tree and how skill points affect the turret limit are still under consideration.

## First-person action and loadouts

Aim for satisfying gunplay and nimble movement. The player can jump, vault and climb over moderately sized obstacles. A friendly human AI companion travels with the player, can equip weapons and helps clear zombies.

### What the player can carry

The player can switch between one longarm, one sidearm, one special weapon and multiple throwables.

- **Collection.** Finding a new gun adds it permanently to the player's collection. At any unlocked safehouse, the player can swap among owned guns when configuring a loadout.
- **Variants.** Guns within a category differ in appearance and five stats — damage, fire rate, handling, accuracy and capacity.
- **Ammunition.** Variants in a category share an ammo type. For example, the AK-47 and M4A1 both draw from the same longarm ammo pool.
- **Special weapons.** Examples include a flamethrower and an RPG.
- **Throwables.** Examples include grenades and Molotov cocktails.
- **Attachments.** At a safehouse, the player can customize owned guns with a silencer, stability upgrade, optics (e.g. 1–2×, 3–5× or 7–10×), capacity upgrade, weapon skin or lightweight upgrade. Skins are cosmetic.

## Zombie behavior

Zombies are slow. They navigate around obstacles, pursue the player, hurl nearby objects and attack defenses.

### Sight, sound and pursuit

The player, turrets, robot dogs, the companion and guards all have equal priority. This also applies to any other human NPCs. A zombie goes after the first valid target it sees.

| Cue | Zombie response |
| --- | --- |
| Sees a valid target | Pursue or attack it. Sight takes priority over sound. |
| Hears the player's footsteps | If there is no visible target, pursue the player. Crouching eliminates footstep noise and reduces the chance of being spotted. |
| Hears unsilenced gunfire | Nearby zombies without a higher-priority cue move toward the source of the sound. |
| Hears an explosion | The sound attracts zombies. Sight still takes priority. |
| A silenced gun fires | The shot itself never alerts zombies, even at close range. |

A pursuing zombie eventually loses track of the player. The length of time is undecided.

## Loot and reasons to explore

Exploring new areas advances the story and expands the player's collection of guns and attachments. Store type influences what the player finds.

| Loot | Purpose | Where to find it |
| --- | --- | --- |
| Food | Restores 15 HP per item. | Restaurants, cafés, supermarkets and farm harvests |
| Medkits | Restore 75 HP each. | Ambulances, pharmacies and occasional zombie drops |
| Guns and attachments | Expand the choices available at safehouses. | Found while exploring |
| Ammunition | Replenishes shared ammo pools. | Found while exploring. Law enforcement zombies sometimes drop ammo. |
| Materials | Used to build turrets, robot dogs and traps. | Stores and occasional zombie drops |
| Seeds | Establish a renewable food supply. | Seed shops (種子行), garden centers, gardening stalls at flower markets and supply shelves in rooftop gardens |

### Taiwanese food

Start with 100 maximum HP. Taiwanese snacks, fruit and meals all provide the same healing. There is no hunger meter, nutrition tracking, spoilage or cooking requirement.

| Location | Examples |
| --- | --- |
| Convenience store | 茶葉蛋、御飯糰、關東煮 |
| Breakfast shop | 蛋餅、蘿蔔糕、鐵板麵 |
| Night market | 鹽酥雞、地瓜球、臭豆腐 |
| Beverage shop | 珍珠奶茶、冬瓜茶 |
| Fruit stand | 芭樂、蓮霧、鳳梨、香蕉 |
| Bakery | 菠蘿麵包、蔥花麵包 |
| Local restaurant | 滷肉飯、牛肉麵、雞肉飯 |
| Supermarket | 乖乖-style snacks, instant noodles, canned food |

### Farming

Some blocks have predefined planting sites, including rooftop farms. Supply seeds once, then return periodically to harvest food from the same planting. The food supply is effectively unlimited over time. Keep planting simple. What makes the repeated harvests enjoyable is still open.

## Physics and destruction

Encourage players to experiment with objects and scenery.

- The player can pick up and throw explosive props such as gas canisters, then shoot them to trigger an explosion.
- Fire spreads and can burn the player and zombies. A burning zombie carries fire as it moves, igniting nearby scenery, other zombies, turrets, human NPCs and explosive props.
- Cars can explode after enough damage or a hit on a designated in-game weak point.
- Destroying certain objects can trigger a larger collapse that clears all zombies in the affected area. Some collapses also open a new route.
