# Anime Skin RNG for Roblox Studio

This project now includes:

- weighted anime skin rolls
- a horizontal card reel animation
- `ViewportFrame` previews for the result and reel cards
- persistent profile saving with `DataStoreService`
- equipment saved to the player profile
- profile lookup by `UserId`
- player-to-player trading
- duplicate shard rewards by rarity
- an Urahara shop
- a rotating timed event system
- a permanent JJK event shop
- admin chat commands
- background music playback
- an in-game update log UI

## Main files

- `src/ReplicatedStorage/AnimeSkinConfig.lua`
- `src/ReplicatedStorage/ShinigamiEventCharacters.lua`
- `src/ReplicatedStorage/EventConfig.lua`
- `src/ReplicatedStorage/ShopConfig.lua`
- `src/ReplicatedStorage/BgmConfig.lua`
- `src/ReplicatedStorage/UpdateLogConfig.lua`
- `src/ServerScriptService/AnimeSkinRollServer.server.lua`
- `src/StarterPlayer/StarterPlayerScripts/AnimeSkinRollClient.client.lua`

## Character config

Each character entry supports:

- `DisplayName`
- `ModelName`
- `Rarity`
- `Chance`
- `Quote`
- `IsRollable` optional

Example:

```lua
{
    DisplayName = "Limitless Sorcerer",
    ModelName = "LimitlessSorcerer",
    Rarity = "Epic",
    Chance = 7,
    Quote = "You are already too late.",
}
```

`IsRollable = false` keeps a character out of the normal roll pool. This is used for special shop characters like `SP`.

## Rarity colors

- `Common`: gray
- `Uncommon`: yellow-green
- `Rare`: blue
- `Epic`: purple
- `Legend`: gold
- `Mythic`: red
- `SP`: cyan

## Duplicate shard rewards

- `Common`: 10
- `Uncommon`: 20
- `Rare`: 25
- `Epic`: 50
- `Legend`: 75
- `Mythic`: 100
- `SP`: 125

## Shops

### Urahara Shop

- `Luck Potion 30m`: 500 shards
- `Luck Potion 1h`: 900 shards
- `Urahara Kisuke`: 5000 shards

### JJK Event Shop

- `Luck Potion 1h`: 50 JJK coins
- `Yuji Itadori`: 1000 JJK coins

## Event rules

### Shinigami Event

- starts after 5 minutes of server uptime
- lasts 10 minutes
- after it ends, it returns again 5 minutes later
- while active, the characters in `ShinigamiEventCharacters.lua` are added to the roll pool

### JJK Event Shop

- always active
- every roll gives `1` JJK coin
- every 5 minutes of playtime gives `50` JJK coins

## Profile features

- profile data is saved with `DataStoreService`
- equipped character is saved
- total rolls are saved
- currencies and potion counts are saved
- another player's profile can be checked by entering their `UserId`

## Trade

- players can send a trade request by `UserId`
- both sides can offer:
  - one character by clicking from the owned character list
  - shards
  - JJK coins
- both players must accept for the trade to complete

## Admin commands

Set admin users in `AnimeSkinConfig.lua` under `AdminUserIds`.

Commands are sent through chat:

- `!anime givechar <player> <ModelName> [amount]`
- `!anime givecurrency <player> <shards|jjk> <amount>`
- `!anime giveitem <player> <LuckPotion30m|LuckPotion1h> [amount]`
- `!anime startevent <EventId> [durationSeconds]`
- `!anime stopevent`
- `!anime message player <player> <text>`
- `!anime message server <text>`
- `!anime message game <text>`

## BGM

- tracks are configured in `BgmConfig.lua`
- the current setup auto-plays tracks in sequence on the client
- `Shinigami Event` can switch to its own event BGM while active
- replace the sample `SoundId` values with the audio you want to use

## Update log

- update entries are configured in `UpdateLogConfig.lua`
- the `UPDATES` tab shows the current version and major patch notes
- each entry can optionally set `AttachedCharacterModelName` to show a close-up character preview

## Studio setup

1. Put your models inside `ReplicatedStorage/AnimeSkinModels`
2. Make sure each `ModelName` in config matches a model in that folder
3. If you use Rojo, sync this workspace with `default.project.json`
4. If you test in Studio, enable API Services so `DataStoreService` can save

## Notes

- luck potions are purchasable and saved, but this version does not apply a luck buff effect yet
- `ShinigamiEventCharacters.lua` is a placeholder module so you can replace the event roll characters yourself
