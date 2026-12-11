# Mythos Table

An online table for Call of Cthulhu–style investigations. The Keeper prepares scenes with a map and hidden
clues, then reveals each clue to the investigators who find it. Players join with an invite code and
explore one shared, live map: clue pins, tokens, table talk, and dice rolls.

This is the industrial rebuild of the capstone (the first build is
[TRPG-tabletop](https://github.com/XZhu52/TRPG-tabletop)): scaffolds, Devise, helper methods and partials,
Turbo broadcasts, ActionPolicy, and pull requests with CI.

## Try it

After `rake sample_data`, every account's password is `password`:

| Account | Plays |
|---|---|
| `alice@example.com` | Keeper of *The Lantern Street Affair* |
| `bob@example.com` | Harvey Walters (and Edith Marsh in *Fog over the Harbor*) |
| `carol@example.com` | Rose Delacroix |
| `dave@example.com` | Tom Brennan |
| `erin@example.com` | Keeper of *Fog over the Harbor* |

Open two browsers as Alice and Carol to watch reveals, chat, and tokens update live.

## Features

- **Campaigns and invite codes.** Whoever creates a campaign is its Keeper; players join with the code
  and a character name.
- **Scenes with maps.** Upload a map, link one, or draw one in the built-in map editor.
- **Clues revealed per player.** The Keeper clicks the map to place a clue, then reveals it to everyone,
  to chosen investigators, or to no one. Each player's clue log lists only what they have found.
- **Live table.** Pages re-render with Turbo morphing when anything changes, so each person still sees
  only their own clues. When the Keeper moves the table to another scene, players follow.
- **Chat and dice.** `.r 3d6+2`, `.rc Spot Hidden 60`, `.rc DEX`, and `.sc 1/1d6` (which lowers the SAN
  on your character sheet), rolled on the server.
- **Character sheets** with derived HP, MP, and SAN, opened as cards from the party list and chat.
- **Optional AI clue assistant** that turns pasted scenario text into suggested clues, using the Keeper's
  own OpenAI, Claude, or Gemini key (kept only in the browser).

## Setup

Uploads go to Cloudinary. Put your keys in `.env` (or Codespaces secrets):

```
CLOUDINARY_CLOUD_NAME=
CLOUDINARY_API_KEY=
CLOUDINARY_API_SECRET=
```

Without them, development stores uploads on local disk instead. Then:

```
bin/setup
rake sample_data
bin/dev
```

Run the tests with `bundle exec rspec`.

## Deploying

`render.yaml` deploys to Render's free tier with a Neon Postgres database (see
[Deploying a Rails App to Render](https://learn.firstdraft.com/lessons/215-rails-on-render)). Render asks
for `DATABASE_URL` (Neon's direct connection string) and the three Cloudinary values. With
`SEED_DEMO_DATA=true`, the first boot loads the sample campaign.

All files are covered by the MIT license, see [LICENSE.txt](LICENSE.txt).
