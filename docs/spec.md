# Taipei zombie FPS and tower defense
## Gameplay specification · Draft 04

**Purpose.** Find out whether exploring Taipei, unlocking a neighborhood and seeing the resistance defend it makes the player want to head out again.

This is the MVP gameplay reference. [GAME_CONCEPT.md](GAME_CONCEPT.md) holds the broader vision and future proposals. **Locked** and **unlocked** are the only block states. Access, local danger and simulation distance are independent.

**Reading guide.** The rules below are the current decisions. Numbers and layouts marked **Draft** are starting points for playtesting. The encounter catalog is a reference for future content selection. See [§11](#11-gameplay-checks) for expected outcomes and [§12](#12-open-questions) for unresolved decisions. Q numbers remain stable across revisions.

## 1. Core experience and MVP boundary

The player is a Taiwanese man in his twenties moving through a realistic, continuous, first-person Taipei. The pace alternates between curiosity, danger, relief and the satisfaction of seeing a plan work. Movement should feel nimble, gunplay satisfying and exploration worthwhile even during quiet stretches. Players choose how much time to spend on local defense.

**Four adjoining blocks, one continuous map.** Arrange the streets as a 2 × 2 neighborhood with a smaller southwest starting block. Use a fictional Taipei district with convincing street furniture and recognizable local architecture. Block edges follow streets and building plots. The player and zombies can cross freely. See §8 for the plan.

### First outing

1. Start at the fixed southwest courtyard in A, facing the breakfast shop and its covered arcade. All four blocks start locked. Prompt the player to reduce infestation in A and unlock its safehouse and facilities. The prompt guides the player without gating the other streets.
2. **Draft opening kit.** Start solo with full health and stamina, a basic sidearm, one ammo pickup's worth of reserve, two food items and one medkit. Place the first refill in the breakfast shop, visible from the courtyard. The small block should teach the loop without depending on services the player has yet to unlock.
3. Show the number of living zombies and the unlock target. When A reaches three or fewer for five continuous seconds with the player inside, announce the unlock and reveal the entrance marker. Prompt a manual save on the first visit.
4. At the safehouse, the player can save, change equipment, choose companions, build defenses, visit the farm, sleep or travel to another unlocked safehouse.
5. Let the player choose between establishing local resistance, observing it in action and heading out immediately. New streets offer supplies, permanent shortcuts and another unlock. Returning to a familiar street should reflect the player's decisions.

## 2. Blocks, infestation and facilities

| Rule | Locked | Unlocked |
| --- | --- | --- |
| Walk streets and enter ordinary accessible buildings | Yes | Yes |
| Safehouse, services and six-plot farm | Unavailable | Permanently available in this playthrough |
| Human guards | Cannot place | Up to 20 per block |
| Stationary turrets | Progression allowance of 1–3 (§4) | Up to 20 per block, separate from guards |
| Use of a safehouse bed anywhere | Restore local population to its target if below it | No population refill |
| Contribution to progression | 0 | 1, regardless of danger or defenses |

**B1. Population and threshold.** Give each block a fixed maximum local spawn count X of 30, 50 or 80 based on its size. The first population and bed refill target are X. X stays constant throughout the MVP. A later version may choose X based on difficulty or player level. There is no adaptive scaling now.

Count every living zombie physically inside the block, including interiors, arrivals and paused occupants. Count each zombie once. Crossing an edge transfers membership. The cap controls local spawning. A crowd walking in may take the count above X.

- While inside a locked block, keep the living count at or below 10% of X for **five continuous seconds**. The thresholds are 3, 5 and 8. Entering an already qualifying block starts the timer.
- Leaving the block or exceeding the threshold resets the timer. When it completes, unlock the block, all its facilities and its progression credit immediately. No separate visit or defense placement is required.

**B2. Permanence.** There is no transition back to locked during play. An increase in infestation, the loss of every defense or a decision to skip defense cannot revoke access, undo an upgrade or award the same unlock again. Loading an earlier save restores the state at the time of that save (§3).

**B3. Sleep refill.** On each completed use of a safehouse bed, apply one refill to every block still locked, including distant ones. Add the shortfall between X and the living count, down to a minimum of zero added. Keep survivors, including arrivals. Never remove excess wanderers. This one-time population adjustment requires no distant combat. An unlocked block gets no local refill even when every defender is gone. Cross-border movement continues wherever simulation is active.

**B4. Optional defense.** While nearby activity is running, a defended neighborhood should usually handle incoming zombies on its own. Losing defenses should be uncommon where resistance is established. A player who enjoys more encounters can leave a block undefended without giving up its facilities. Routine intervention should rarely interrupt an outing.

### Player-centered simulation

**A1. Separate boundaries.** A block defines access, infestation, guard assignments and placement rules. A separate area centered on the player controls which local activity runs. A nearby street in another block can be active while a distant corner of the current block is paused. Turning away from a street does not pause it.

**A2. Local encounters pause.** Outside the active area, freeze movement, damage, AI, local encounters, hazards and local recovery timers. Retain positions, assignments, upgrades and current health. Resume in place without simulating missed action. Inside the area, every AI runs normally even behind a wall or out of view. A human NPC can die without the player seeing it.

**A3. Global rules.** Pausing changes neither population nor placement counts. The world clock, crop maturity, dropped-item expiry and the explicit bed refill follow their own rules (§§3, 7–8). The traveling party accompanies the player.

**A4. Views and performance.** Keep the visible skyline independent of active character distance. For the MVP, fade distant actors before movement freezes. Favor established distance-based activation and navigation. Test a rooftop view in heavy rain as a busy street and its guards become active. Compare frame times, route updates and active counts. Flag expensive exceptions before introducing custom systems.

**Research context.** [Minecraft's simulation distance](https://learn.microsoft.com/en-us/minecraft/creator/documents/simulationrenderdistanceguide) illustrates pausing distant activity independently of drawing the world. [Epic's World Partition](https://dev.epicgames.com/documentation/en-us/unreal-engine/world-partition-in-unreal-engine) illustrates nearby cells following a player, with separate loaded and active states. These are precedents. The MVP has no prescribed cell size, radius or loading method.

## 3. Safehouses, saving and death

**S1. Sanctuary.** Each block has one safehouse. Zombies can never enter, harm occupants or interrupt services, even during pursuit. All four farms are accessible only through protected passages inside their respective safehouses.

**S2. Services.** Every unlocked safehouse provides manual saving, loadout and companion selection, construction, a bed, fast travel and access to its rooftop farm.

**S3. Manual saves only.** Offer multiple named or numbered slots. **Draft slot count.** Three slots, labeled with in-game day, time, safehouse and number of unlocks. Confirm before overwriting. Unlocking, sleeping, traveling, changing equipment and quitting never save automatically.

**S4. Death.** Lose all unsaved progress and load the latest manual save to continue. Restore the saved world and player together, including population, unlocks, active party, inventories, defenses and their positions and condition, farm state, time, weather, loot and remaining timer values. **Draft fallback before the first save.** Restart the initial courtyard setup, without silently creating a save. Keep this fallback visible in the debug HUD.

**S5. Fast travel.** Interact with a placeholder prop in the current safehouse to choose any other unlocked safehouse. Arrive inside the destination with the selected party. Show an empty destination list with an explanation if only one safehouse is unlocked. **Draft travel rules.** Travel does not advance time, refill populations or restore HP. Use a clearly labeled wall map as the temporary prop.

**S6. Bed.** Choose the next daylight or nightfall boundary (§8). Advance the world clock and crops and apply B3 once. A time skip alone spends no real-time item lifetime and does not simulate a fight in the skipped hours.

### MVP HUD and diagnostics (draft layout)

Prioritize legible simultaneous values over polish. Update the HUD live. Reserve the middle of the screen for aiming and short prompts. A compact toggle can hide diagnostic panels for screenshots.

| Screen region | Contents |
| --- | --- |
| Upper left | Current block ID and name, lock state, living count / X, required count, grace timer and reset reason, unique unlocks / 4, current objective. |
| Upper center | Heading, day, 24-hour time, weather, current safehouse direction and distance. |
| Upper right | Four-row block monitor with lock state, active and paused zombie counts, guards / 20, turrets / current cap and mature plots / 6. |
| Center | Reticle, interaction prompt, item cost or missing materials, damage feedback and safehouse icon. Keep labels offset from the reticle. |
| Lower left | HP and stamina with current / max, recovery delay, movement mode, speed, crouch, detection and nearby hazards. |
| Lower center | Equipped slot and item, loaded and reserve ammo, throwable counts, flashlight and team stealth state, food, medkits, seeds and materials. |
| Lower right | Companion selection and capacity, health of each follower, nearby guard HP and recovery delay, selected placement, stage, HP, price and remaining capacity. |
| Debug strip | FPS, frame time, player position, active area and actor counts, focused AI state, focused object timer, most recent save slot and unsaved changes. |

**Safehouse marker.** While the player is in an unlocked block, draw its safehouse icon at the screen position of the entrance, visible through buildings. Show it on entry or immediately on unlock. Replace or hide it when the player changes blocks. Locked blocks have no entrance marker. **Draft fallback.** When the anchor is off-screen or behind the player, clamp the icon to the screen edge with a directional arrow. Restore the exact projected position when the entrance comes back into view. Block boundary presentation remains deferred.

## 4. Player actions, loadouts and progression

### Movement and recovery (initial tuning draft)

Use real seconds of active play for action timings. The accelerated world clock is separate. These values are adjustable without changing the underlying abilities.

| Action | First playtest value |
| --- | --- |
| Crouch / walk / run / sprint | 1.6 / 2.8 / 6.0 / 9.0 m/s. Run is the default movement at full input. Crouching eliminates footstep noise and reduces visibility. |
| Acceleration / stopping | Reach running speed in 0.25 s. Stop from a run in 0.18 s on level ground. |
| Sprint stamina | Spend 12.5 points/s. At zero return to running. Allow sprint again at 20 points. |
| Stamina recovery | After 1 s without sprinting, regain 20 points/s to maximum. Starting pool gives 8 s of sprinting and refills from empty in 6 s including delay. |
| Jump | 1.0 m peak above takeoff. Allow 0.10 s input grace either side of a ledge or landing. |
| Vault / climb | Deferred. UE02 uses standard jumping and stairs. Revisit vaulting and climbing if a suitable stock option fits the character. |
| Fall damage | No loss through 3 m of vertical drop. Lose 10 HP per extra metre, rounded down to whole HP. A 5 m fall costs 20 HP. |
| Health | No passive player recovery. Food restores 15 HP, medkits 75 HP, capped at max. At zero HP apply S4. |
| Baseline zombie | 100 HP, 0.7 m/s idle walk, 1.4 m/s pursuit. First trial for losing track is 10 s without a new sighting or cue. |
| Human NPC | 100 HP. After 5 s without taking damage, restore 4 HP/s. Any damage resets the delay. Death ends recovery. |
| Companion behavior | Follow within roughly 2–4 m when traveling. First trial for automatic engagement is 15 m for human and robot companions. |

### Equipment

| Category | Gameplay rule |
| --- | --- |
| Carried loadout | Switch between one longarm, one sidearm, one special weapon and multiple throwables. |
| Ownership | Finding a new gun adds it to the collection. At any unlocked safehouse, the player can select owned guns and apply owned attachments. |
| Variants | Distinct appearances and five comparison stats — damage, fire rate, handling, accuracy and capacity. |
| Ammo | Variants in a category share ammunition. For example, the AK-47 and M4A1 variants share the longarm pool. |
| Item examples | Special weapons include a flamethrower and RPG. Throwables include grenades and Molotov cocktails. |
| Customization | Silencer, stability upgrade, optics (1–2×, 3–5×, 7–10×), capacity upgrade, cosmetic skin, lightweight upgrade and flashlight for dark areas. |

### Progression by unique unlocks

No skill tree. Each unlock counts once. **Draft milestones** interpolate the agreed targets across this map. The locked-area allowance is shown per locked block for the first playtest. It becomes irrelevant once all four are unlocked.

| Unlocked | Max HP | Max stamina | Dog limit | Stationary allowance per locked block | Construction cost |
| ---: | ---: | ---: | ---: | ---: | ---: |
| 0 | 100 | 100 | 1 | 1 | 100% |
| 1 | 125 | 125 | 1 | 1 | 90% |
| 2 | 150 | 150 | 2 | 2 | 75% |
| 3 | 175 | 175 | 3 | 3 | 60% |
| 4 | 200 | 200 | 3 | — | 50% |

The initial allowance confers no free items. Construction and party selection first become available at an unlocked safehouse. Unlocking a block replaces its previous limit with 20 and preserves existing placements.

## 5. Resistance and companions

### Local defenses and costs

**Fortification** means human guards assigned to a block and stationary turrets placed there. Count living guards by post and intact turrets by location, including paused units. The two limits are independent. Companions, dogs, traps and undeployed inventory consume neither limit.

| Unit | Placement and behavior | Persistence, cost and recovery |
| --- | --- | --- |
| Stationary turret | Build in any unlocked safehouse, deploy outside. Closest enemy, unlimited ammunition, no silencer. See §4 for locked blocks. Up to 20 per unlocked block. | Stays at the placed location until destroyed. Limited HP, no regeneration. Base price 30 materials. **Draft repair** costs 1 material per 10 missing HP or fraction, capped by max HP. |
| Human guard | Place at a chosen post anywhere accessible in an unlocked block, up to 20 there. Can use ordinary upper floors and rooftops. | Remains assigned until death. Human recovery applies. **Draft test provision.** Allow placement from a placeholder guard selector up to the cap, with no recruitment or materials cost. |
| Robot dog | Build in a safehouse. Select as a traveling companion there. Automatically engages nearby zombies. Unlimited ammo. | Separate party limit. No regeneration. **Draft price and durability** — 30 materials and 100 HP. |
| Human companion | Select one at a safehouse instead of dogs. Follows and engages nearby zombies. | Human recovery applies. Independent of guard capacity. |
| Traps | Concept for creative placement. Exact effects and MVP inclusion are open. | Material costs to decide if included. |

For the draft, calculate dog construction costs with the same progression discount as turrets. Placement number 21 of the same type in an unlocked block is rejected without spending materials. Losing a unit frees one place of that type. Switching blocks, sleeping, saving and traveling never dismiss placed units. Guards chat, acknowledge the player, react to nearby zombies and return to their posts.

### Stationary turret upgrades and salvage (draft)

Each placed turret has its own stage. Upgrades affect only that instance and never consume another slot. A build or upgrade costs the listed amount multiplied by the current construction factor in §4, rounded up to a whole material. Repair prices remain fixed for this trial.

| Stage | Step price | Cumulative base cost | Damage / hit | Fire rate / s | Max HP | Base salvage | Repair from 10 HP |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 1 · Build | 30 | 30 | 10 | 2 | 100 | 10 | 9 |
| 2 · Upgrade | 18 | 48 | 12 | 2.5 | 150 | 16 | 14 |
| 3 · Upgrade | 24 | 72 | 15 | 3 | 220 | 24 | 21 |

- **Repair interaction.** Show the cost before confirmation. Restore missing HP on an intact turret. A full-health unit costs nothing. If the player cannot afford the quoted repair, leave materials and HP unchanged. A 36 HP deficit costs 4 materials.
- **Upgrade.** Preserve the fraction of HP remaining. Upgrading from 50/100 gives 75/150. Robot dogs are outside this system.
- **Destruction.** Remove the unit and drop one third of actual cumulative construction and upgrade costs, rounded down once. Exclude repairs. At a steady 50% price the three steps cost 15, 9 and 12, giving 12 materials back at stage 3. The drop uses the ordinary expiry rule in §7.

### Party selection and NPC health

At any unlocked safehouse, select or deselect the active party. **Draft for testing.** Offer a preset human companion from the first unlock so selection can be tested without a recruitment system. Legal choices are solo, one human or one to the current maximum number of owned robot dogs. Never combine dogs with a human companion. A deselected follower stops accompanying the player and no longer occupies a traveling slot. No commands are planned.

- **Following.** Stay close and automatically engage zombies entering combat range. A human companion crouches when the player does. Use preset human equipment in the MVP. Recruitment, individual equipment management, reassignment and replacement are outside this version.
- **Team stealth.** When the player and all selected followers have the silencer upgrade and the player crouches, zombies ignore the traveling companion or dogs. The player remains detectable. Stationary turrets and local guards are outside this exception.
- **Damage.** Display human NPC health bars. Active NPCs can be injured and killed by zombies or hazards even out of sight. Surviving human NPCs begin slow regeneration after five continuous seconds without damage. Zombies, robot dogs and other nonhuman AI never regenerate HP. Manual turret repairs are separate.
- **Limits of simulation.** Apply A2 outside the active area. An inactive NPC resumes with the same HP and remaining recovery delay. Camera direction never grants invulnerability.

## 6. Zombies and encounters

Zombies are sluggish. They follow walkable routes around obstacles and up stairs, cannot climb and can hurl nearby objects. They pursue humans and attack defenses. They can cross block boundaries regardless of access status.

### Perception and pursuit

| Situation | Expected response |
| --- | --- |
| A valid target becomes visible | Sight takes priority over sound. The player, human companion, guards, other human NPCs, turrets and robot dogs have equal priority. Pursue the first valid target seen, subject to team stealth. |
| No target is visible and the zombie hears the player's footsteps | Pursue the player. Crouching eliminates footstep noise. |
| Nearby unsilenced gunfire, an explosion, a store alarm or the Jeep crash | Investigate the source if no higher-priority cue applies. |
| A silenced shot occurs | The shot itself never alerts zombies, even at close range. |
| The zombie loses track of the player | Pursuit eventually ends. Use the §4 trial duration. Rules for reacquiring a target remain open. |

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

### Collectible resources

**Inventory.** No carrying limit for the MVP. The equipment slots in §4, party limits and placement limits still apply. Use one shared construction material count to keep gathering simple. Store contents fit the business.

| Collectible | Use and unit | Typical source |
| --- | --- | --- |
| Food | 15 HP per item. | Restaurants, cafés, supermarkets, farms, delivery riders and vendors. |
| Medkits | 75 HP per kit. | Ambulances, pharmacies, paramedics, nurses and occasional other drops. |
| Materials | Build defenses and dogs, upgrade and repair stationary turrets. One integer balance. | Stores, construction workers, other zombie drops and turret salvage. |
| Food seeds | One seed plants one renewable food plot. | Seed shops (種子行), flower markets, garden centers or rooftop garden shelves. |
| Medicinal seeds | One seed plants one renewable healing plot. | Gardening supplies as above. |
| Medicinal harvest | Restores HP. Amount open. | Mature medicinal plot. |
| Ammunition | Replenishes the appropriate category pool. | World pickups and police officer drops. |
| Guns and attachments | Expand safehouse equipment choices. | Exploration. Police officer zombies may drop guns. |
| Throwables | Add to available carried items. | Pickup locations and quantities open. |
| Souvenirs | Add to the collection. | Local landmarks and homes. |

**Persistence.** Loot placed at predefined spots stays indefinitely until picked up. A dropped item, including salvage, lasts 10 real-world minutes. **Draft clock convention.** Use 600 seconds of unpaused real play, including time away from the street. Sleeping or fast travel never deducts the hours skipped in-game. Store remaining lifetime in the save. Menus that pause play and time outside the game spend none. Picking up an item ends the ground timer.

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

Every safehouse has one protected rooftop farm with six predefined slots, one seed per slot. The map has 24 slots across four farms. Plant once for repeated harvests. Growth follows world time even while away or sleeping. Mature harvests wait indefinitely without stacking. Harvesting starts the next cycle. Detailed crop balance is deferred.

### Souvenirs

Players can collect a set of distinctive Taiwanese decorative objects. The initial list includes a Taipei 101 miniature near the tower itself, a Tatung electric cooker (大同電鍋), blue-and-white slippers (藍白拖) and a Chiang Kai-shek Memorial Hall miniature (中正紀念堂). The list may expand. Which objects fit the chosen MVP location is open.

## 8. Taipei, traversal and the changing world

### MVP street plan (draft)

A fictional neighborhood with an older west side and a denser east side. North is up. Dimensions are approximate, measured between perimeter and street centerlines. Shift individual boundaries with plots where needed. The outer footprint is roughly 380 m × 380 m. The labels below are for design and diagnostics.

```text
                 WEST 160 m                EAST 220 m
          ┌───────────────────────┬──────────────────────────────┐
          │ C   MARKET            │ D   STATION                  │
          │ temple   H-C  stalls  │  offices  H-D     hospital   │
N 220 m   │ market hall   arcade  │  concourse    loading lane   │
          │ post office   MRT 2 ══╪══ MRT 1   bus plaza          │
          ╞═══════════════════════╬══════════════════════════════╡
          │ A   BREAKFAST LANE    │ B   SHOPPING STREET          │
S 160 m   │ H-A   shop   arcade   │ arcade   PX Mart   H-B       │
          │ START   alley  shrine │ YouBike   service court      │
          └───────────────────────┴──────────────────────────────┘
          H = safehouse     ═ between MRT exits = public passage
```

| Block | Approx. area dimensions | X | Unlock at | Anchor and building layout |
| --- | --- | ---: | ---: | --- |
| A · Southwest | 160 × 160 m | 30 | ≤3 | Low-rise 4–5 storey walk-ups around a small courtyard. H-A in the northwest apartment stairwell. A breakfast shop, convenience store and laundry lane lead to the central crossing. |
| B · Southeast | 220 × 160 m | 50 | ≤5 | Mixed-use apartments over shops, a PX Mart with two entrances, pharmacy and bakery. H-B in the east apartment lobby. A delivery court connects to the back lane. |
| C · Northwest | 160 × 220 m | 50 | ≤5 | A covered market hall, produce lanes, seed stall, small temple and post office. H-C above a row of shops, with a separate entrance. MRT exit 2 near the southeast corner. |
| D · Northeast | 220 × 220 m | 80 | ≤8 | Broad station plaza, office towers on podiums, hospital frontage and a construction lot. H-D in a mid-rise behind the plaza. MRT exit 1, bus stops and taxi rank face the main road. |

**Streets.** A four-lane east–west boulevard with a median, bus bays and zebra crossings separates north and south. A narrower north–south commercial street separates east and west. Put crossings at the central junction and each outer end. Each block has a secondary street loop and an alley through the middle. Use gates or shutters for optional shortcuts. Keep the main connections passable without opening a gate.

**MRT and vertical routes.** Link C and D with stairs into a short public concourse under the north–south street. Include tiled walls, exit numbers, wayfinding and a closed fare line. No train service is needed to test the shortcut. Split the passage at the street centerline for block membership. Ordinary stairs in B and D lead to accessible upper floors. Give each safehouse a separate internal stair to its protected farm.

**Street character.** Run continuous covered 騎樓 along the commercial frontage of A and B, turning north past the market stalls in C. Vary columns, recessed doors, painted tiles, hanging signs and the points where scooters narrow the walkway. Let the sound of rain change under cover. Keep a continuous walkable line through every arcade.

| Block | Small details and readable landmarks |
| --- | --- |
| A | A breakfast griddle, menu board, stools, blue slippers, 7-ELEVEN, scooters, 鐵窗, air conditioners and a 土地公廟. |
| B | Pharmacy cross, supermarket carts, claw machines, 彩券行, YouBike docks, delivery scooters and a half-open 鐵捲門 into the service court. |
| C | Striped awnings, produce crates, red temple lamps, traditional signs, a mail drop, election banners and corrugated rooftop additions. |
| D | MRT pylon, bus route panels, Taipei bus, yellow 台灣大車隊 taxis, Gogoro scooters, glass canopies, ambulance and office signage. |

Prioritize fully dressed ground floors along the routes above. Use simpler upper-floor façades elsewhere. Furnish the four safehouses, farms, selected accessible shops and concourse. Use visible interior detail at closed storefronts so the district still feels inhabited.

### Broader visual references

Ordinary Taipei streets matter as much as landmarks. Aim for a grounded visual style, believable scale and room for understated humor. Distant emergency broadcasts are in Mandarin. The protagonist speaks Mandarin, Taiwanese or both. The creator may record his lines.

| Reference | Details to draw from |
| --- | --- |
| Location candidates | Taipei 101 and surrounding streets, Ximending (西門町), Gongguan (公館), MRT stations, night markets and everyday neighborhoods. |
| Streets and homes | Covered arcades (騎樓), metal window grilles (鐵窗), external air-conditioning units, sheet-metal rooftop additions (頂樓鐵皮屋違建), Taiwanese road signs, Traditional Chinese storefronts and campaign banners (競選布條). |
| Shops | 7-ELEVEN, FamilyMart (全家), PX Mart (全聯福利中心), breakfast shops, claw machine shops, lottery shops (彩券行) and traditional markets. |
| Transport | Taipei buses, YouBike stations, Taiwan Taxi (台灣大車隊) cabs, scooters and Gogoro electric scooters. |
| Neighborhood landmarks | Post offices, temples (寺廟) and Earth God shrines (土地公廟). |

A full day–night cycle changes the feel of familiar streets. Power outages leave some areas unlit at night. A flashlight helps players find their way. Weather changes and includes heavy rain, with water pouring off rooftops, rain drumming on metal awnings and shop lights reflecting on wet streets.

### Clock and rain (first playtest proposal)

| Setting | Draft rule |
| --- | --- |
| World time | Start at 08:00 in dry weather. One full day takes 40 real minutes of unpaused play. One game hour takes 100 real seconds. |
| Daylight | 06:00–18:00, 20 real minutes. |
| Night | 18:00–06:00, 20 real minutes. Power outages leave some streets dark. Beds target the next 06:00 or 18:00. |
| Rain | Every three in-game hours from 09:00, while dry, roll a 30% chance of rain. A shower lasts 1–2 game hours. One third of showers are heavy. |
| Sleep and load | Advance through the weather schedule to the destination time. Save current weather, its end time and the next scheduled check. Reload restores these without a fresh roll. |

### Exploration and physical interactions

- **Entrances.** Make accessible doors, breakable windows and half-open rolling shutters (鐵捲門) visually recognizable. Players can walk in, climb through a broken window or crouch beneath a shutter. Some store windows trigger alarms that draw zombies.
- **Interiors.** Some locked ground-floor rooms contain zombies and loot. Destructible doors or locks provide entry. Zombies can use stairs to reach ordinary upper floors and rooftops. Safehouse facilities and rooftop farms remain protected (§3).
- **Shortcuts.** Some destructible chain-link gates reveal new routes between blocks. Selected collapses can eliminate zombies in the affected area and sometimes open a passage.
- **Physics.** Players can pick up and throw the red propane bottle, jerry can and single red oil barrel. The barrel can roll on its side. A shot or contact with spreading fire starts a visible burn, followed by a single explosion that consumes the prop. Repeated hits do not restart the delay. An ordinary drop or toss alone does not ignite it. **Draft timing.** Allow three active simulation seconds between ignition and explosion. The blast pushes loose props and can launch zombies it kills. Vehicles can explode from accumulated damage or a designated in-game weak point.
- **Fire.** Each explosive prop that bursts starts a spreading fire on the exposed surface at or below the blast, even when there is no other fuel nearby. Flames spread across ordinary scenery, including pavement, interior floors and furniture. A second explosive ignited by the fire follows the same countdown and starts its own fire when it bursts. A surface can burn without an interaction prompt. Burning surfaces hurt the player and can ignite zombies and nearby props. Solid barriers block spread through them. Burning zombies can ignite nearby scenery, other zombies, turrets, human NPCs and explosive props. **Draft timing.** Each newly ignited surface patch or ordinary object burns for 10 local simulation seconds. Explosive props use the shorter delay above. Further contact does not refresh a timer. A2 pauses both timers outside the active area. Safehouse protection blocks spread, ignition, damage and explosions inside the protected space.

## 9. Encounter catalog

The following scenes are creative references. Which, if any, to include beyond the core MVP loop remains open. Recurring behavior is undecided.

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

Start at H-A after saving. Take the covered walk east to the supermarket in B. Enter through the front or investigate the service court. Unlock B and save, then cross to the station in D. Use the MRT passage into C, visit the seed stall and decide whether to continue or return to A. Sleeping in A restores the populations of C and D if they remain locked. The player can see that consequence in the four-row HUD.

The [Gongguan scene](GAME_CONCEPT.md#a-possible-30-minutes-in-gongguan) is a separate creative reference for pacing. Rescue missions and a real-world district recreation are outside this MVP.

## 11. Gameplay checks

### Expected outcomes

| Situation | Expected result |
| --- | --- |
| New game | Spawn in A, all four blocks locked. The initial counts are 30, 50, 50 and 80. A's prompt asks for the first unlock. |
| In A, three zombies remain for four seconds, then a fourth enters. | Reset to zero. A full five seconds at three or fewer with the player inside unlocks A once. |
| Five zombies are near the player and one is paused in B. | Six are alive in B. Pausing never grants the unlock. |
| Exit an unlocked block for a locked one. | Remove the local marker. On returning, display it even through walls. Looking behind uses the edge indicator. |
| Sleep in A with 12 in locked B, 52 in locked C, 75 in locked D. | Add 38, 0 and 5 respectively. A receives none. All existing placements and unlocks persist. |
| Save in A, unlock B, sleep or travel, then die without saving. | Reload the last manual save. B is locked again. No intervening action produced a save. |
| Use the travel prop after unlocking two safehouses. | Only the other unlocked destination is selectable. Arrive inside safely with the selected party. |
| Stay on the rooftop farm while every defense falls. | Services, passage, farm and all six plots remain safe. Access never relocks. |
| Place 20 guards and 20 turrets in B. | Both counts can reach 20 independently. Reject a 21st of either type without spending. A loss opens one slot of that type. |
| Upgrade a placed turret, leave the block and return. | Its stage and post persist. At a deficit of 36 HP, repair costs four materials in the draft. |
| A stage 2 unit built at list price is destroyed. | Release its slot, drop 16 materials once and start the drop timer. |
| With one human selected, choose two dogs at the second unlock. | Replace the human with two owned dogs. Selecting solo removes both followers. No commands are required. |
| An active human NPC is hurt behind the player, then hurt again four seconds later. | Damage applies. Recovery delay restarts at the last hit. At seven seconds after that hit, an injured survivor has regained up to 8 HP at the draft rate. |
| A distant guard has two seconds left before recovery. | After reactivation two seconds remain. A damaged zombie or dog never regenerates. |
| Plant six seeds, attempt a seventh and sleep past several growth intervals. | Six occupied slots, no seventh planting, one mature yield per plot. Collection starts regrowth. |
| Leave fixed loot beside dropped loot for 600 unpaused real seconds. | The drop expires. The fixed loot remains. A bed time skip alone cannot expire the drop. |
| Trigger a single explosion on a bare road, then bring another fuel prop into the flames. | Fire spreads after the blast, damages anyone standing in it and ignites the new prop. Its explosion also starts a fire. The original patches keep their own expiry times. |
| Ignite an ordinary object beside a floor or pavement. | Flames reach the surrounding surface without further input. Each patch expires after its own 10 seconds. A solid wall blocks direct spread. |
| Test the propane bottle, jerry can and oil barrel separately with a hit and with contact with existing fire. | Either event starts the same visible countdown. A second hit does not extend it. The prop explodes once at three active seconds and disappears. Leaving the simulation area pauses the timer. |
| Sprint with 100 stamina, then release after eight seconds. | The bar empties, waits one second, then refills in five seconds. A 5 m fall removes 20 HP at the proposed values. |

### Suggested playtest prompts

1. **Curiosity.** Did you choose to follow a sound, inspect a shop or look for another way through? What caught your attention?
2. **Clarity.** Could you explain what caused the unlock, what became available and why there might still be zombies nearby?
3. **Defense.** Did you want to stay and watch your guards? If you chose to leave, did you feel free to keep exploring?
4. **Pacing.** Where did you feel pressured, relieved or bored? Did a return trip feel different from the first visit?
5. **Motivation.** After the first unlock, what made you want to enter the next block?

## 12. Open questions

Prior review IDs are retained for traceability. Settled decisions live in the sections above. This list records only what still needs a decision or playtest.

| ID | Remaining decision |
| --- | --- |
| Q01 · Infestation | Validate the fixed 30 / 50 / 80 caps and five-second grace period against walking routes and interior populations. |
| Q03 · First life | Confirm opening kit and the proposed return to the courtyard on death before any manual save. |
| Q04 · Player feedback | Test marker readability when behind the player or directly overhead. General block recognition is deferred. |
| Q05 · Map | Playtest routes, furnishings, travel times and the number of accessible interiors. Choose any optional encounter scenes later. |
| Q06 · Progression | Tune unlock milestones and the decline in food and medkit availability. Which loot sources are affected? |
| Q07 · Party | Validate automatic follow distance, engagement range, human recovery speed and handling of a lost companion without recruitment systems. |
| Q08 · Defenses | Validate the per-block interpretation of the locked allowance, guard placement placeholder, material prices, repair rounding, individual upgrades and salvage. Decide whether traps belong in the MVP. |
| Q09 · Saves and travel | Confirm slot count, overwrite flow, exit and resume behavior and the proposed zero-time travel rule. |
| Q10 · Movement | Tune §4 values. How should simultaneous sightings, unreachable targets, stealth transitions and companion separation feel? |
| Q11 · Inventory | Automatic pickup, duplicates, drop quantities, restocking and the clock convention for dropped items. |
| Q12 · Farming | Defer seed variety, growth intervals, yield, medicinal healing and replanting. |
| Q13 · World time | Test day and night length, rain cadence, fire durations across multiple ignitions, persistent damage, shortcuts and event repeats. |
| Q14 · Presentation and discovery | Open and deferred. Which visual cues, audio, language choices and collection displays best support exploration? |
| Q15 · Active area | Choose the simulation radius and transition buffer after testing. What must be ready on fast travel? How should interactions spanning the boundary behave? |
