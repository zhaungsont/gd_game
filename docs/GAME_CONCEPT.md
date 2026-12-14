# Game concept — Taipei zombie FPS and tower defense

*Creative direction for a 3D Godot game. See [the gameplay specification](spec.md) for rules, numbers, examples and open decisions.*

Play a Taiwanese man in his twenties exploring a detailed, realistic Taipei. Open up a neighborhood on foot, establish a local resistance if you want one, then see how it feels to come home through those same streets. The MVP asks whether that loop alone makes the next outing appealing.

## The four-block MVP

Start at a courtyard facing a breakfast shop in the smallest block. A prompt asks you to reduce the local infestation and unlock your first safehouse. From there, cross a boulevard to the traditional market, follow covered shopfronts to a supermarket or take the underground MRT passage to the station plaza.

| Northwest · C | Northeast · D |
| --- | --- |
| **Traditional market.** Striped awnings, seed stalls, a temple and the quieter MRT exit. | **Station district.** The busiest block, with a bus plaza, offices, hospital frontage and the main MRT entrance. |
| **Southwest · A** | **Southeast · B** |
| **Breakfast lane.** The starting courtyard, old walk-ups, scooters and a small shrine. | **Shopping street.** A continuous 騎樓, pharmacy, supermarket and rear delivery court. |

The draft uses a fictional Taipei neighborhood. A central crossroads connects all four blocks. Dress the ground floors, connecting alleys and selected interiors well enough to judge atmosphere, scale and the pleasure of exploring. See the [street plan](spec.md#mvp-street-plan-draft).

## Taipei at street level

The player sees one continuous open world of streets, cars, scooters, shops, high-rises and roaming zombies. Blocks are a design tool. There are no visible dividing lines, and zombies can walk freely between blocks.

- **Wider location references.** The streets around Taipei 101, Ximending (西門町), Gongguan (公館), an MRT station, a night market and everyday Taipei neighborhoods are all under consideration.
- **Voices.** Distant emergency broadcasts play in Mandarin. The protagonist speaks Mandarin, Taiwanese or both. The creator may record his lines.
- **Tone.** The story is still open. Avoid a heavily serious or sad tone and avoid outright comedy.

### Everyday Taipei

| Part of the city | Details to look for |
| --- | --- |
| Sidewalks and homes | Covered pedestrian arcades (騎樓), apartment windows with metal grilles (鐵窗), exterior air-conditioning units and unauthorized sheet-metal rooftop additions (頂樓鐵皮屋違建) |
| Shops and markets | 7-ELEVEN, FamilyMart (全家), PX Mart (全聯福利中心), traditional breakfast shops, claw machine shops, lottery shops (彩券行) and traditional markets |
| Getting around | MRT stations, Taipei buses, YouBike stations, Taiwan Taxi (台灣大車隊) cabs, scooters and Gogoro electric scooters |
| Neighborhood landmarks | Post offices, temples (寺廟) and small Earth God shrines (土地公廟) |
| Signs and banners | Taiwanese road signs, Traditional Chinese storefront signs and political candidates' campaign banners (競選布條) |

### Day, night and weather

Taipei goes through a full day–night cycle. Power outages leave some streets and buildings unlit after dark. A place that felt familiar during the day can be unnerving to explore at night. Players caught outside after sunset can use a flashlight equipped on their gun to find their way home.

The draft gives daylight and night equal time, with a chance of rain at intervals throughout the day. During heavy rain, water pours from rooftop structures, rain drums on metal awnings and shop signs reflect on the wet pavement underfoot.

### Buildings and shortcuts

Some ground-floor stores are open to explore. Their contents reflect the kind of shop. Other ground-floor spaces have locked doors that can be opened through the game's lock or door destruction mechanics. Zombies and loot await inside.

Depending on the building, the player can open a door, break a window and climb through, or crouch under a half-open metal rolling shutter (鐵捲門). Breaking a window sets off an alarm in some stores, drawing nearby zombies to the shop.

Players should be able to tell at a glance which entrances they can use and how. The specific visual cues for doors, windows and shutters will be decided in a later design phase.

Some buildings have stairs to ordinary upper floors or rooftops where the player can assign guards or place turrets. Zombies cannot climb over obstacles, but they can walk up stairs and reach defenders above street level.

Some locked chain-link gates conceal routes between blocks. Destroying a gate opens the route, often rewarding curious players with a shortcut.

### Scripted events and side missions

These are ideas for the broader game. The MVP prioritizes the core loop. No rescue or recruitment mission is required to play it.

#### A one-way trip

In certain buildings, the way in becomes a one-way trip. The player might drop from the end of a ladder or see the entrance collapse behind them. Finding another exit becomes the immediate goal. In a more unsettling version, the event separates the player from their companion, leaving them to explore alone.

#### The supermarket blackout

The player and their companion enter a brightly lit PX Mart (全聯福利中心). Refrigerators hum beneath the soft store music. The lights, the music and the hum all cut out at once.

A few seconds pass before the emergency lights come on. Somewhere between the aisles, something falls off a shelf. The companion whispers.

> 「欸……你有沒有聽到？」

#### The military Jeep crash

Just as the player enters the area, a military Jeep slams into a wall at high speed. The bang draws a crowd of zombies already positioned nearby for this encounter. The player can stay, fend them off and collect valuable gear from the wreck, or walk away before the crowd closes in.

#### The midnight call

At one safehouse, a telephone booth rings at midnight if the player is nearby. If they pick up the receiver, a mysterious voice speaks from the other end of the line.

#### 蝦皮取貨 — A Shopee pickup

In this comedic side mission, a homebody who is out of work and school asks the player to pick up a Shopee parcel for him. Even in the middle of a zombie outbreak, he really doesn't want to leave home.

#### The 6 PM garbage truck

At 6 PM, a garbage truck starts playing its familiar collection melody. For a moment, it sounds as though someone is still making the evening rounds. Around the corner, a crowd has gathered by the truck. Every one of them is a zombie. The music keeps playing.

#### The abandoned wedding banquet

Upstairs in an ordinary building, a wedding slideshow plays on a projector. A sentimental Mandarin love song drifts across round tables covered with untouched dishes. Behind the curtains, something moves. The couple's photos keep changing on the screen.

## Unlocking a neighborhood

All four blocks start **locked** and infested, with starting populations set by their size. They might eventually scale with difficulty or player level. Streets stay open to everyone. Reduce the number of living zombies inside a block and keep it low for a few seconds while you are there. The block becomes **unlocked** without requiring a hunt for every last zombie.

An unlock lasts for the rest of that saved playthrough. Streets look the same and wandering zombies can still cross in. Losing every defender never revokes services. Sleeping brings still-locked blocks back up to their starting populations. Players can decide whether to keep exploring a partly finished block before resting.

### Safehouses, saving and navigation

Each safehouse and its facilities are completely safe from zombies. Use it to save manually in one of several slots, choose companions, prepare equipment, construct defenses, visit the rooftop farm or sleep until day or night. Interact with a temporary travel prop to reach another unlocked safehouse.

There are no automatic saves. Death rolls back all unsaved progress, including unlocks. Returning to the initial courtyard before the first save is the proposed fallback.

The test HUD favors information density. A safehouse icon stays over the entrance in an unlocked block, visible through buildings. An edge arrow can keep it readable when the player turns away. The prototype also exposes player stats, supplies, companions, defenses, world time, infestation and simulation activity. How to communicate block boundaries and the final visual style remain open.

### Progression

Each distinct unlock advances the player directly, without a separate skill tree. Maximum health and sprint stamina rise, additional robot dogs and stationary placements in locked areas become available, and construction costs fall. The exact steps are playtest values. Jumping, crouching, climbing, vaulting, stamina recovery and fall damage should make quick movement enjoyable while keeping a sense of height and weight.

### Human NPCs and traveling companions

Choose solo play, one human companion or a group of owned robot dogs up to the current allowance. Change the selection at any unlocked safehouse. Followers stay close and automatically engage nearby zombies. No commands or recruit management are needed. The larger idea of meeting survivors through missions can wait.

Human NPCs have health bars and gradually recover after five seconds without injury. All nearby actors behave normally, even out of sight. A nearby guard can die while the player looks away. Zombies and nonhuman AI never regenerate.

### Fortification and local resistance

Fortification consists of assigned human guards and placed stationary turrets. Each unlocked block holds up to 20 of each. They remain with that block until killed or destroyed. A traveling companion or robot dog never takes up a local position. Guards chat, acknowledge the player, respond to zombies and return to their posts.

The player can invest in a street or leave it undefended. A well-defended street should usually take care of itself while the player watches. Routine maintenance should rarely interrupt an outing.

### What happens when the player leaves

The active area follows the player across block boundaries. Distant encounters pause completely and resume in place when the player returns. A paused zombie still counts toward the population of its block. A distant guard retains their assignment. Crops, the world clock, timed loot and bed refills have separate rules.

Favor established open-world techniques. Flag costly exceptions early and try the busiest street from a rooftop in heavy rain. Distant characters may fade out while the skyline remains visible.

## Defenses

Build stationary turrets and robot dogs at an unlocked safehouse and deploy them outside. Use one pool of materials for construction, upgrades and repairs.

- **Stationary turrets** automatically engage the nearest zombie, have unlimited ammunition and limited HP. The locked-area allowance increases with progression. Unlocking raises the limit to 20.
- **Upgrades and repair.** The three stages belong to each placed turret. Upgrades increase game stats, while spending materials restores missing HP. Destruction leaves one third of the materials invested in construction and upgrades. See the [draft tuning](spec.md#stationary-turret-upgrades-and-salvage-draft).
- **Robot dogs** are four-legged mobile turrets with unlimited ammo and limited HP. They follow the player when selected.
- **Traps** remain a concept for creative placement. Their inclusion and effects are open.

## First-person action and loadouts

Aim for satisfying gunplay and nimble movement. The player can sprint, crouch, jump, vault and climb over moderately sized obstacles. The selected party helps with encounters.

### What the player can carry

The player can switch between one longarm, one sidearm, one special weapon and multiple throwables.

- **Collection.** Finding a new gun adds it permanently to the player's collection. At any unlocked safehouse, the player can swap among owned guns when configuring a loadout.
- **Variants.** Guns within a category differ in appearance and five stats — damage, fire rate, handling, accuracy and capacity.
- **Ammunition.** Variants in a category share an ammo type. For example, the AK-47 and M4A1 both draw from the same longarm ammo pool.
- **Special weapons.** Examples include a flamethrower and an RPG.
- **Throwables.** Examples include grenades and Molotov cocktails.
- **Attachments.** At a safehouse, the player can customize owned guns with a silencer, stability upgrade, optics (e.g. 1–2×, 3–5× or 7–10×), capacity upgrade, weapon skin or lightweight upgrade. Skins are cosmetic. A flashlight can also be equipped for exploring dark areas.

### Team stealth

The human companion crouches whenever the player crouches. Human companions and robot dogs can equip the silencer upgrade. Stationary turrets cannot.

When everyone in the traveling party has the silencer upgrade and the player crouches, zombies ignore the selected human companion or accompanying robot dogs. The player can still be spotted. This keeps an awkward route taken by a companion from spoiling the player's stealth.

## Zombie behavior

Zombies are slow. They navigate around obstacles, pursue the player, hurl nearby objects and attack defenses.

### Appearance, location and loot

Most zombies look like everyday people on the streets of Taipei. In certain locations, the player can recognize zombies by their former occupations and anticipate what they might drop.

| Zombie | Where they appear | Possible loot |
| --- | --- | --- |
| Police officer | Around police stations and police vehicles | Guns and ammunition |
| Paramedic or nurse | Near hospitals and ambulances | Medkits |
| Construction worker | At construction sites | Building materials |
| Helmeted food delivery rider | Around delivery scooters | Food |
| Office worker | In front of office buildings | Regular loot |
| Supermarket employee | Supermarkets | Regular loot |
| Street vendor | Traditional markets and night markets | Food |
| Convenience store employee | Convenience stores | Regular loot |

### Sight, sound and pursuit

The player, turrets, robot dogs, the companion and guards all have equal priority. This also applies to any other human NPCs. A zombie goes after the first valid target it sees. While team stealth is active, the traveling companions are excluded from this choice.

| Cue | Zombie response |
| --- | --- |
| Sees a valid target | Pursue or attack it. Sight takes priority over sound. |
| Hears the player's footsteps | If there is no visible target, pursue the player. Crouching eliminates footstep noise and reduces the chance of being spotted. |
| Hears unsilenced gunfire | Nearby zombies without a higher-priority cue move toward the source of the sound. |
| Hears an explosion, a store alarm or the Jeep crash | Move toward the sound. Sight still takes priority. |
| A silenced gun fires | The shot itself never alerts zombies, even at close range. |

A pursuing zombie eventually loses track of the player. The first trial uses the duration in the gameplay specification.

## Loot and reasons to explore

There is no carrying limit for collected resources. Equipped slots and deployed units still have limits. Items placed in the world at predefined locations remain until collected. Dropped loot lasts ten real-world minutes.

Shop type and zombie occupation give clues to the supplies a player might find.

| Loot | Purpose | Where to find it |
| --- | --- | --- |
| Food | Restores 15 HP per item. | Restaurants, cafés, supermarkets, farm harvests and drops from delivery riders and street vendors |
| Medkits | Restore 75 HP each. | Ambulances, pharmacies and occasional zombie drops, including from paramedics and nurses |
| Guns and attachments | Expand the choices available at safehouses. | Found while exploring. Police officer zombies can also drop guns. |
| Ammunition | Replenishes shared ammo pools. | Found while exploring. Law enforcement zombies sometimes drop ammo. |
| Materials | Build turrets and robot dogs, and upgrade or repair stationary turrets. | Stores and occasional zombie drops, including from construction workers |
| Seeds | Grow food and medicinal crops. | Seed shops (種子行), garden centers, gardening stalls at flower markets and supply shelves in rooftop gardens |

### Taiwanese food

Taiwanese snacks, fruit and meals all provide the same healing. There is no hunger meter, nutrition tracking, spoilage or cooking requirement.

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

### Rooftop farming and medicinal crops
Every safehouse has a protected rooftop farm reached only from inside. Its six planting spots each accept one seed, producing food or medicinal harvests. Plant once and return to collect repeated harvests.

Crops grow while the player explores other blocks or sleeps. A mature crop waits indefinitely, yielding one harvest when the player returns. The next growth cycle starts after collection.

**Food and medkit scarcity.** Food and medkits spawn less often as the player unlocks more distinct blocks. Each unlock counts once. Losing defenders has no effect on that count. Sleeping or spending time exploring also leaves it unchanged. An early rooftop farm gives the player a dependable source of healing as scavenged supplies dwindle.

### Souvenir collection

Players can search Taipei for distinctive Taiwanese decorative objects and collect the whole set. The initial list is open for expansion.

- A miniature Taipei 101 found near the tower itself
- A Tatung electric cooker (大同電鍋)
- A pair of blue-and-white slippers (藍白拖)
- A miniature Chiang Kai-shek Memorial Hall (中正紀念堂)

## Physics and destruction

Encourage players to experiment with objects and scenery.

- The player can pick up and throw the red propane bottle, jerry can and red oil barrel. The barrel can roll on its side. A shot or spreading fire gives the player a few seconds to react before the prop explodes. The blast scatters loose objects, throws zombies it kills and leaves a spreading fire behind, even on an empty street. Flames can set off more explosions.
- Fire spreads outward across the street, shop floors and furniture, even where there is nothing to interact with. Each patch burns for ten seconds and can hurt the player or ignite zombies and nearby props. A burning zombie carries fire as it moves, igniting nearby scenery, other zombies, turrets, human NPCs and explosive props.
- Cars can explode after enough damage or a hit on a designated in-game weak point.
- Destroying certain objects can trigger a larger collapse that eliminates all zombies in the affected area. Some collapses also open a new route.

## What to watch for during play

Can players read an entrance, recognize an unlock and find a familiar safehouse without visible block borders? Does investing in a street make it satisfying to revisit? The first outings should leave space for discovery, tension, relief and a quiet moment to watch the resistance at work. The [playtest prompts and open decisions](spec.md#11-gameplay-checks) cover the details, including what to measure in the diagnostic HUD.

## A possible 30 minutes in Gongguan

*Longer-term creative reference. The MVP uses the four fictional blocks above and excludes recruit management.*

You start at a safehouse in Gongguan in the late afternoon.

You check your equipment, collect some food from the rooftop garden and spend a moment watching your guards chatting downstairs.

You head out with your companion toward an unexplored commercial neighborhood.

Along the way, you notice a narrow alley you previously overlooked. You investigate it and discover a shortcut connecting two familiar streets.

Your companion comments on a restaurant they used to visit.

You hear activity inside an abandoned supermarket. You decide to explore it. Things go unexpectedly wrong, and suddenly you're scrambling through the aisles while the environment around you descends into chaos.

You escape through a back entrance and discover a staircase leading to a rooftop.

From there, you can see Taipei 101 in the distance, the neighborhood you've already secured and the streets you haven't explored yet.

You spot something interesting across the road and decide to investigate.

Twenty minutes later, you've rescued someone, unlocked a new safehouse and established a small resistance presence.

Before leaving, you stand underneath a shop awning as it begins to rain. Your guards encounter a group of wandering zombies. You watch them handle the situation independently.

You leave for your next destination.

## Future proposal — helicopter swarms

**Post-MVP only.** This proposal is parked until a later version. Nothing in the first playable loop depends on it.

The player hears rotors approaching before the helicopter comes into view overhead. They cannot interact with it. Then zombies start coming down streets from neighboring blocks. Even an undefended block has a small chance of a flyover. Stronger fortification increases the odds so players get to watch their own layout handle a crowd.

After a swarm, several in-game days pass before the next chance. The time of day varies, including on daily retries. Sleeping through a check never queues up encounters for the morning. The safehouse and its facilities remain safe throughout.

**Arrival draft.** If the player is deep inside the block, the approaching crowd can be heard before it comes into view. When the player approaches a connecting street, the crowd can enter from the neighboring block. A player who stays to watch from a rooftop should also see the encounter unfold. In that case, the first group can emerge around a nearby corner on the same route. Each arrival belongs to the original swarm.

*For future brainstorming only.* Other city sounds, such as a public announcement, power returning to a shopping street or a disturbance at an MRT station, might someday draw a swarm. Those alternatives also remain outside the MVP.

<details>
<summary>Archived playtest parameters for a future version</summary>

After a swarm, wait at least three full in-game days. Choose the first check on day 3, 4 or 5 at a random eligible time. Count locally assigned guards and intact stationary turrets in the player's current block, one per unit regardless of stage. Exclude traveling companions, dogs and traps. The draft odds per check are 5% with no defenders, 15% for 1–3, 30% for 4–7, 50% for 8–10 and 70% for 11 or more.

Retry failures the following day at a new random time. Sleep never queues missed encounters. On success the non-interactive helicopter passes overhead and a crowd approaches from neighboring streets. Each group arrives only once. Pause existing actors as usual if the player leaves. Keep the original destination fixed. Revisit scheduling, arrival boundaries and saving an event in progress only if this proposal returns.

</details>
