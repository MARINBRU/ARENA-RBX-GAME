# Cubebound

Cubebound is a Roblox programming puzzle game: write a sequence of commands to guide a cube across a grid, collect keys and coins, avoid hazards and voids, and reach the exit.

## Current slice: GUI foundation

The first slice is a Roact-powered game interface with:

- a mission header and coin counter;
- a sample 5×5 puzzle board with a cube, walls, voids, coins, a key, a trap, and an exit;
- a command palette for Move, Turn Left, Turn Right, and Jump;
- a program queue with remove, clear, and run controls.

The controls build and edit the command list. The Run button is deliberately a UI placeholder for now; puzzle execution and 3D gameplay will come in a later step.

## Roblox Studio sync

This repository is laid out for `default.project.json` and the GitHub Rojo Sync Studio plugin. Roact's runtime modules are vendored under `Packages/Roact` so the plugin can import them with the rest of the project.

1. Keep the GitHub repository public and install the GitHub Rojo Sync plugin in Studio.
2. Enable **Allow HTTP Requests** in the experience's Security settings.
3. In the plugin, paste this repository's GitHub URL, leave the branch blank to use GitHub's default branch, select `project.json` mapping, and pull.
4. Press Play to see the GUI. The client bootstrap is `src/StarterPlayer/StarterPlayerScripts/ByteboundClient/init.client.lua`.

If your place already contains imported Cubebound instances, enable **Replace existing on pull** before syncing to apply updates.
