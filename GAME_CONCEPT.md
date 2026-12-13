# Game concept — Taipei zombie FPS and tower defense

*Creative direction for a 3D Godot game. See [the gameplay specification](spec.md) for rules, numbers, examples and open decisions.*

Play a Taiwanese man in his twenties exploring a detailed, realistic Taipei. Fight alongside a human companion, rescue survivors and reduce the infestation block by block. After unlocking a neighborhood, organize a local resistance and watch it defend the streets, or leave the area undefended and keep exploring.

## Taipei at street level

The player sees one continuous open world of streets, cars, scooters, shops, high-rises and roaming zombies. Blocks are a design tool. There are no visible dividing lines, and zombies can walk freely between blocks.

- **Places.** The streets around Taipei 101, Ximending (西門町), Gongguan (公館), an MRT station, a night market and everyday Taipei neighborhoods are all under consideration.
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

Weather changes as the player explores Taipei. During heavy rain, water pours from rooftop structures, rain drums on metal awnings and shop signs reflect on the wet pavement underfoot.

### Buildings and shortcuts

Some ground-floor stores are open to explore. Their contents reflect the kind of shop. Other ground-floor spaces have locked doors that can be opened through the game's lock or door destruction mechanics. Zombies and loot await inside.

Depending on the building, the player can open a door, break a window and climb through, or crouch under a half-open metal rolling shutter (鐵捲門). Breaking a window sets off an alarm in some stores, drawing nearby zombies to the shop.

Players should be able to tell at a glance which entrances they can use and how. The specific visual cues for doors, windows and shutters will be decided in a later design phase.

Some buildings have stairs to ordinary upper floors or rooftops where the player can assign guards or place turrets. Zombies cannot climb over obstacles, but they can walk up stairs and reach defenders above street level.

Some locked chain-link gates conceal routes between blocks. Destroying a gate opens the route, often rewarding curious players with a shortcut.

### Scripted events and side missions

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

The MVP explores a continuous stretch of Taipei spanning three to five adjoining blocks, each roughly 200 metres across and shaped by real streets and buildings. The question for a first playtest is whether an outing feels rewarding enough that the player wants to head out again.

Every block starts **locked** and infested. The player can already walk its streets. Stay in the block and bring its living zombie population down to a small fraction of its original size. Keep it low for a few seconds and the block becomes **unlocked**. A zombie that wanders away counts as leaving. An incoming one can interrupt the attempt. Players can earn the unlock without tracking down every last zombie.

Unlocking permanently opens the local safehouse and its associated facilities. Familiar streets look the same and can still be dangerous. Local respawns initially stop, but zombies can wander in or arrive from special spawn points. Even if all the defenders fall, the block stays unlocked. The player can leave it undefended and keep exploring.

### Safehouses and saving

Each block has a safehouse. Zombies can never enter or harm people using its facilities. Visit an unlocked safehouse to save, change equipment or build defenses. The player can fast travel there and use the bed to sleep until day or night. Any rooftop farm has a protected route from inside the safehouse and is just as safe as the rooms below.

Death means loading the last save and losing all unsaved progress, including any unsaved unlock. The opening stretch before the first save still needs a rule.

### Player progression (tentative)

Each new neighborhood unlock can increase health and sprint stamina, let the player deploy more robot dogs and more stationary turrets in locked areas, and reduce material costs. Every block counts once. The pace of these upgrades and whether to include a skill tree remain open.

### Human NPCs

**Recruitment is tentative.** The current idea is to meet and rescue people through missions. Random street recruitment remains undecided.

Human NPCs have health bars. Zombies and environmental hazards can kill a guard or companion only when the player is present to witness it. The exact meaning of being present is still open.

### Fortification and local resistance

A block's **fortification** consists of its assigned human guards and placed stationary turrets. Robot dogs and traveling human companions go with the player, so they contribute no fortification. Quiet moments belong here too. Guards chat, acknowledge the player, react to approaching zombies and return to their posts afterward.

Players can assign guards anywhere in unlocked blocks and decide how much to invest in each neighborhood. A well-defended street should usually take care of itself while the player watches. Repairs and guard healing remain open. Defending a neighborhood should never become a round of obligatory maintenance visits.

### Helicopter swarms

A helicopter passes overhead. The player cannot interact with it, but its arrival brings a swarm in from around the player's current block. Stronger fortification makes this event more likely, giving players a chance to see a layout they invested in handle a crowd.

After a swarm, several in-game days pass before the first chance of another. If a check fails, the next chance comes the following day, wherever the player is then. Only a successful event starts a fresh cooldown. The safehouse and its facilities remain safe throughout.

*For future brainstorming only.* Other city sounds, such as a public announcement, power returning to a shopping street or a disturbance at an MRT station, might someday draw a swarm. Only the helicopter is part of the current swarm design.

### What happens when the player leaves

Nearby streets stay active across block boundaries, including behind the player. Distant action pauses completely. Return to an unfinished encounter and it resumes where it stopped. The player never misses a distant fight or comes back to find a guard lost during their absence.

Blocks govern access and local resistance. The area of active play moves with the player and can cover parts of several blocks. The skyline can remain visible beyond it. Pausing a distant zombie leaves it in the population of its street. A distant guard still holds their assignment. How far activity extends, what happens at its edge and whether distant crops keep growing are still open.

## Defenses

The player builds stationary turrets and robot dogs at an unlocked safehouse, then deploys them outside. Turrets, dogs and traps cost materials. Gathering materials should fit naturally into exploration.

- **Stationary turrets** automatically engage the nearest zombie, have unlimited ammunition and can be destroyed. Placement is limited in locked areas and uncapped in unlocked areas.
- **Upgrades** belong to the individual placed turret. The draft gives each one three stages, with higher damage, fire rate and HP at each step. Destruction leaves a share of the materials invested in that turret. An upgraded turret still counts as one defender.
- **Robot dogs** are four-legged mobile turrets that follow the player. They have unlimited ammunition and limited HP.
- **Traps** reward creative placement. Their specific forms and effects are undecided.

## First-person action and loadouts

Aim for satisfying gunplay and nimble movement. The player can sprint, crouch, jump, vault and climb over moderately sized obstacles. A friendly human AI companion travels with the player, can equip weapons and helps clear zombies.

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

When the entire traveling team has silencers equipped and is crouching, zombies ignore the human companion and all accompanying robot dogs. The player can still be spotted. This keeps an awkward route taken by a companion from spoiling the player's stealth.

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

A pursuing zombie eventually loses track of the player. The length of time is undecided.

## Loot and reasons to explore

Exploring new areas advances the story and expands the player's collection of guns and attachments. Store type influences what the player finds.

| Loot | Purpose | Where to find it |
| --- | --- | --- |
| Food | Restores 15 HP per item. | Restaurants, cafés, supermarkets, farm harvests and drops from delivery riders and street vendors |
| Medkits | Restore 75 HP each. | Ambulances, pharmacies and occasional zombie drops, including from paramedics and nurses |
| Guns and attachments | Expand the choices available at safehouses. | Found while exploring. Police officer zombies can also drop guns. |
| Ammunition | Replenishes shared ammo pools. | Found while exploring. Law enforcement zombies sometimes drop ammo. |
| Materials | Used to build turrets, robot dogs and traps. | Stores and occasional zombie drops, including from construction workers |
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

Where a safehouse has a rooftop farm, the player plants in designated spots. Whether every safehouse should have a farm is open. Plant seeds once and return periodically to harvest the same plants. Food crops provide a renewable supply of food. Some seeds grow medicinal crops whose harvest restores HP.

Mature crops remain ready to harvest indefinitely. The player can collect them whenever they return.

**Food and medkit scarcity.** Food and medkits spawn less often as the player unlocks more distinct blocks. Each unlock counts once. Losing defenders has no effect on that count. Sleeping or spending time exploring also leaves it unchanged. An early rooftop farm gives the player a dependable source of healing as scavenged supplies dwindle.

### Souvenir collection

Players can search Taipei for distinctive Taiwanese decorative objects and collect the whole set. The initial list is open for expansion.

- A miniature Taipei 101 found near the tower itself
- A Tatung electric cooker (大同電鍋)
- A pair of blue-and-white slippers (藍白拖)
- A miniature Chiang Kai-shek Memorial Hall (中正紀念堂)

## Physics and destruction

Encourage players to experiment with objects and scenery.

- The player can pick up and throw explosive props such as gas canisters, then shoot them to trigger an explosion.
- Fire spreads and can burn the player and zombies. A burning zombie carries fire as it moves, igniting nearby scenery, other zombies, turrets, human NPCs and explosive props.
- Cars can explode after enough damage or a hit on a designated in-game weak point.
- Destroying certain objects can trigger a larger collapse that eliminates all zombies in the affected area. Some collapses also open a new route.

## What to watch for during play

Can players read an entrance, recognize an unlock and find a familiar safehouse without visible block borders? Does investing in a street make it satisfying to revisit? The first outings should leave space for discovery, tension, relief and a quiet moment to watch the resistance at work. The [playtest prompts and open decisions](spec.md#11-gameplay-checks) cover the details, including the balance between useful feedback and an unobstructed view of Taipei.

## A possible 30 minutes in Gongguan

*An imagined play session to revisit when thinking about the pace and feel of the game. The details in this scene are illustrative and remain open for discussion.*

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
