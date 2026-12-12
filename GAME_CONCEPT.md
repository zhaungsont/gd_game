# Game concept — Taipei zombie FPS and tower defense

*Early concept for a 3D Godot game. The gameplay loop is still taking shape. The main story and MVP scope are undecided.*

Play a Taiwanese man in his twenties exploring detailed, realistic streets in Taipei. Fight through infested blocks in first person, then organize a local resistance in each block you clear. Part of the fun is being able to step back and watch the defenses you planned handle incoming zombies on their own.

## Block progression

Taipei's streets are divided into blocks. Every block starts infested. Clearing and defending blocks replaces the earlier idea of scheduled zombie waves.

### Clear a block

The player moves through the streets and fights the zombies occupying the block. A friendly human companion can help. Clearing the block unlocks its safehouse, where the player can save the game. It can also open access to a rooftop farm and locations tied to the story.

### Organize the local resistance

Once the block is clear, the player can assign human NPCs to guard positions anywhere within its boundaries, place automated turrets, or use both. The player chooses the layout and can stay to watch it work.

### Leave the block in capable hands

Zombies never respawn inside a cleared block. Zombies from other blocks can still enter, giving the local resistance something to defend against. Guards and turrets should handle most incursions without the player returning to intervene.

Clearing a block does not change the appearance of its streets. The difference comes from the defenders the player places, the activity they create and the spaces the player can now enter.

**Design goal.** Cleared blocks should stay active, clearing them should feel worthwhile, and maintaining earlier blocks should rarely interrupt exploration.

## Reasons to explore and clear more blocks

| Motivation | What the player gains |
| --- | --- |
| Advance the story | Continued exploration moves the main story forward. The plot is still open. |
| Expand the loadout | Find ammunition, new guns and attachments. |
| Build turrets | Collect construction resources. Gathering them should feel easy to fit into exploration and avoid repetitive chores. |
| Rescue people | Rescue human NPCs who can help later, including by guarding cleared blocks. |
| Recover health | Collect food and medkits. Both restore HP. |
| Grow food | Find seeds to establish a renewable food supply. |

## Farming

Some blocks have predefined planting sites, including rooftop farms. The player supplies seeds once, then can return periodically to collect more food from the same planting. The food supply is effectively unlimited over time.

Keep farming simple. Supplying seeds is the only input the plants need. What makes harvesting enjoyable is still open.

## First-person action

- **Gunplay and movement.** Aim for satisfying gunplay and nimble movement. Switch between a longarm, a sidearm and throwables. Jump, vault and climb over moderately sized obstacles.
- **Zombies.** Zombies move slowly and cannot climb. They use pathfinding to navigate toward the player. They attack the player, hurl nearby objects and try to tear down turrets.
- **Turrets.** Player-placed turrets fire automatically at zombies.
- **Companion.** A friendly human AI companion travels with the player, can equip weapons and helps clear zombies.

## Physics and destruction

Encourage players to experiment with objects and scenery.

- The player can pick up and throw explosive props such as gas canisters, then shoot them to trigger an explosion.
- Fire spreads, burns the player and zombies, and can trigger explosive props.
- Cars can explode after enough damage or a hit on a designated in-game weak point.
- Destroying certain objects can trigger a larger collapse that clears all zombies in the affected area. Some collapses also open a new route.

## Taipei, language and story

The goal is to make the player feel present on a real Taiwanese street. Everyday Taipei matters as much as its landmarks.

- **Locations under consideration** include Taipei 101 and its surrounding streets, Ximending (西門町), Gongguan (公館), an MRT station, a night market and other everyday Taipei settings.
- **Street details** include covered pedestrian arcades (騎樓), scooters, and road and shop signs in Traditional Chinese.
- **Sound and dialogue** include distant emergency broadcasts in Mandarin. The protagonist speaks Mandarin, Taiwanese or both. The creator may record his lines.
- **Tone** is undecided. Avoid a heavily serious or sad tone and avoid outright comedy.
