# QBCore Item Tester (`Testing_Real_Shit`)

[![FiveM](https://img.shields.io/badge/Platform-FiveM-orange.svg)](https://fivem.net/)
[![QBCore](https://img.shields.io/badge/Framework-QBCore-blue.svg)](https://qbcore.org/)
[![License: GPL-3.0](https://img.shields.io/badge/License-GPL--3.0-green.svg)](LICENSE)

**Testing_Real_Shit** (QBCore Item Tester) is a lightweight, server-side test utility for FiveM servers running the **QBCore** framework. It validates item definitions declared in `QBCore.Shared.Items` directly from in-game chat or the txAdmin server console, helping developers identify item schema errors, broken inventory image links, and missing attributes without manual in-game spawning.

---

## Key Features

1. **Dry-Run Item Schema Validation**:
   - Audits all items in `QBCore.Shared.Items` without modifying player inventory state.
   - Detects missing required fields (e.g., `name`, `label`, `weight`, `type`).
   - Identifies item key and `name` property mismatches.
   - Verifies field data types and formats.
2. **Inventory Image Link Audit**:
   - Checks whether corresponding PNG image files exist in your inventory resource (defaults to `qb-inventory`).
   - Outputs a summary of missing inventory icons.
3. **Paged & Batch Item Spawning**:
   - Allows spawning test items in controlled pages/batches when player inventory capacity is limited.
4. **Dual Execution Mode**:
   - Fully accessible in-game via chat slash commands (`/testitemsim`) for administrators.
   - Fully compatible with the **txAdmin console** (`testitemsim`) for headless server testing.

---

## Repository Structure

```text
Testing_Real_Shit/
├── LICENSE                 # GNU General Public License v3.0
├── README.md               # Main repository documentation
└── Testing_Real_Shit/      # FiveM Resource Folder
    ├── fxmanifest.lua      # FiveM resource manifest
    ├── server.lua          # Core server-side item validation logic
    └── README.md           # Inner resource documentation
```

---

## Installation & Setup

1. Copy or clone the resource folder into your FiveM server's resources directory:

   ```text
   resources/[scripts]/Testing_Real_Shit
   ```

2. Open your server's configuration file (`server.cfg`) and add:

   ```cfg
   ensure Testing_Real_Shit
   ```

3. Restart your server or run `refresh` and `ensure Testing_Real_Shit` from the txAdmin console.

---

## Configuration

In `Testing_Real_Shit/server.lua`, configure the target inventory resource name where item icons are located:

```lua
-- Target resource where item image assets are stored
local INVENTORY_IMAGE_RESOURCE = 'qb-inventory'
```

If your server uses a customized inventory resource (e.g., `lj-inventory`, `ps-inventory`), update `INVENTORY_IMAGE_RESOURCE` accordingly.

---

## Command Reference

### 1. Dry-Run Validation (`testitemsim`)

Runs a full audit of `QBCore.Shared.Items` and logs errors/warnings to the console or chat:

- **In-Game Chat Command**:
  ```text
  /testitemsim
  ```
- **txAdmin Server Console Command**:
  ```text
  testitemsim
  ```

#### What It Checks
- Missing required item attributes (`name`, `label`, `weight`, `type`, `image`).
- Mismatched item table keys versus declared `name` values.
- Non-existent inventory image files in `[INVENTORY_IMAGE_RESOURCE]/html/images/`.

---

## Requirements

- **FiveM Server**: FXServer artifact version 5848 or higher recommended.
- **QBCore Framework**: `qb-core` (or compatible fork).
- **Inventory Resource**: `qb-inventory` (or compatible inventory supporting `html/images/`).

---

## License

This project is licensed under the [GNU General Public License v3.0](LICENSE).
