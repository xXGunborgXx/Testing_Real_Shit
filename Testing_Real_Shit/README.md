# QBCore Item Tester

A simple QBCore server-side test utility for validating `QBCore.Shared.Items` directly from in-game or txAdmin console.

This script was made to help identify item definition issues in `qb-core/shared/items.lua` without manually spawning and testing every item one by one.

It is especially useful for:
- custom server builds
- merged item files
- checking item formatting after edits
- tracking missing item images
- quickly testing paged batches of items
- helping new QBCore developers debug inventory issues faster

---

## Features

### 1. Dry-run item validation
Checks all items in `QBCore.Shared.Items` without actually giving them to a player.

It can detect:
- missing required fields
- invalid field types
- item key and item name mismatches
- missing inventory image files

### 2. Paged item spawning
Gives a player a page of items in batches, which is useful when inventory slots are limited.

### 3. Custom item list spawning
Lets you spawn a custom list of items with quantity limits.

### 4. txAdmin compatible
Commands can be run from:
- in-game
- txAdmin console

---

## Installation

Create a new resource folder, for example:

```text
resources/[local]/test_items
```

Add these files:
- `fxmanifest.lua`
- `server.lua`

Then add this line to your `server.cfg`:

```cfg
ensure test_items
```

Restart the server.

---

## Configuration

Inside `server.lua`, this value controls where item images are checked:

```lua
local INVENTORY_IMAGE_RESOURCE = 'qb-inventory'
```

Change it if your inventory images are stored in another resource.

---

## Commands

## 1. Dry-run validation

### In-game
```text
/testitemsim
```

### txAdmin console
```text
testitemsim
```

### What it does
This command checks every item in `QBCore.Shared.Items` and reports:
- missing required fields
- invalid field types
- mismatched item names
- missing image files

### Notes
This does **not** test whether the actual script or resource that uses the item works in-game.
It only validates the item definitions loaded by QBCore.

---

## 2. Give item page

### In-game
```text
/giveitempage [page] [amount]
```

Example:
```text
/giveitempage 1 1
```

This gives page 1 with quantity 1 per item.

### txAdmin console
```text
giveitempage [playerId] [page] [amount]
```

Example:
```text
giveitempage 1 2 5
```

This gives player ID `1`, page `2`, with quantity `5` per item.

### Notes
- up to 42 unique items per page
- max quantity per item: 100

---

## 3. Give custom item list

### In-game
```text
/giveitemlist item1:qty,item2:qty,item3:qty
```

Example:
```text
/giveitemlist water:10,bread:5,phone:1
```

### txAdmin console
```text
giveitemlist [playerId] item1:qty,item2:qty,item3:qty
```

Example:
```text
giveitemlist 1 water:10,bread:5,phone:1
```

### Notes
- max 42 unique items per command
- max quantity per item: 100

---

## What this script checks

The validator checks for these required fields:
- `name`
- `label`
- `weight`
- `type`
- `image`
- `unique`
- `useable`
- `shouldClose`
- `description`

It also checks:
- whether `name` matches the item key
- whether common field types are correct
- whether the image file exists in the configured inventory image resource

---

## What this script does NOT check

This script does not verify:
- whether a weapon or item resource is fully installed
- whether a custom weapon model exists
- whether the item is used by a crafting/job/shop script
- whether useable item logic works correctly
- whether the item behaves correctly in gameplay

This is an **item definition validator**, not a full gameplay validator.

---

## Typical use case

A recommended workflow:
1. Run `testitemsim`
2. Fix obvious item definition errors
3. Use `giveitempage` to test in batches
4. Use `giveitemlist` to test specific categories
5. Check txAdmin/server console for script-related errors

---

## Example use cases

### Validate all items
```text
testitemsim
```

### Give first batch of items to player 1
```text
giveitempage 1 1 1
```

### Give second batch with 10 quantity each
```text
giveitempage 1 2 10
```

### Give specific items
```text
giveitemlist 1 water:10,bread:5,phone:1
```

---

## Why this was made

Testing hundreds of QBCore items manually is slow and painful, especially for new developers working on:
- edited `items.lua` files
- merged resources
- large custom server builds
- inventory cleanup
- missing item image issues

This tool was made to save time and make item debugging easier.

---

## Compatibility

Designed for:
- QBCore-based servers
- txAdmin workflows
- servers using `QBCore.Shared.Items`

May require small edits for:
- custom inventory systems
- modified QBCore forks
- non-standard image locations

---

## Credits

Created by Gunborg with help from ChatGPT.

Shared publicly to help other QBCore / FiveM developers save time when testing and validating items.

---

## License

You may modify and use this script freely for your server or project.
