# knox_policeitems

A comprehensive police items system for FiveM servers using ESX framework and ox_inventory.

## Features

- **Placeable Police Items**: Deploy various police items (spikestrips, barriers, road cones) directly from your inventory
- **Spikestrips System**: Automatically punctures vehicle tires when vehicles drive over them
- **Interactive Props**: Pick up deployed items using ox_target
- **Progress Bars & Animations**: Realistic placement and pickup animations
- **Token System**: Anti-cheat protection for item returns

## Requirements

- [es_extended](https://github.com/esx-framework/esx-legacy)
- [ox_inventory](https://github.com/overextended/ox_inventory)
- [ox_target](https://github.com/overextended/ox_target)
- [ox_lib](https://github.com/overextended/ox_lib)

## Installation

1. Download and place the resource in your `resources` folder
2. Add the items to your `ox_inventory` items file (see `install/ox_inventory_items.lua`)
3. Add the resource to your `server.cfg`:
   ```
   ensure knox_policeitems
   ```
4. Restart your server

## Configuration

Edit `config/config.lua` to customize police items:

```lua
Config.PoliceItems = {
    { item = 'spikestrips', label = 'Spikestrips', prop = 'p_ld_stinger_s', progressBar = 'Placing spikestrips...' },
    { item = 'barrier', label = 'Barrier', prop = 'prop_barrier_work05', progressBar = 'Placing barrier...' },
    { item = 'roadcone', label = 'Road Cone', prop = 'prop_roadcone02a', progressBar = 'Placing road cone...' },
}
```

### Configuration Options

- **item**: The item name in your inventory
- **label**: Display name for the item
- **prop**: GTA V prop model name
- **progressBar**: Text displayed during placement

## Usage

### Placing Items

1. Open your inventory (ox_inventory)
2. Use the police item (spikestrips, barrier, or road cone)
3. Wait for the progress bar to complete
4. The item will spawn in front of you

### Picking Up Items

1. Look at the deployed prop
2. Use ox_target to interact with it
3. Select "Pick up" option
4. Wait for the progress bar to complete
5. The item will be returned to your inventory

### Spikestrips

- Automatically punctures all vehicle tires when a vehicle drives over them
- Works repeatedly - vehicles can be punctured multiple times
- Tires are completely destroyed (rims only) with sound effects
- Works for all vehicles in the game

## Features Explained

### Token System

The resource includes an anti-cheat token system that:
- Generates unique session tokens for each player
- Validates item returns on the server
- Prevents exploitation of the item return system
- Automatically drops players attempting to bypass security

### Spikestrips Mechanics

- Detects vehicles within 2.5 meters of the spikestrips
- Requires vehicle speed > 0.5 m/s to activate
- Punctures all 8 possible wheel positions (0-7)
- Plays tire burst sound effect
- Can be used multiple times (1 second cooldown per vehicle)

## File Structure

```
knox_policeitems/
├── client/
│   └── client.lua          # Client-side logic
├── server/
│   └── server.lua           # Server-side logic
├── config/
│   └── config.lua          # Configuration file
├── install/
│   └── ox_inventory_items.lua  # ox_inventory items
├── fxmanifest.lua          # Resource manifest
└── README.md               # This file
```

## Support

For issues, suggestions, or contributions, please contact the resource author.

## License

This resource is provided as-is. Use at your own risk.