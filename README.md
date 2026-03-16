# FPS controller Godot
## Version : 0.3

## Quick view

- [About](#about)
- [Install](#how-to-install)
- [Changelog](#changelog-)

### About

This is a template for people seeking a first person controller with premade controls for easy use **(beginner friendly)**

The goal is to replicate the same feeling with Source games and Amnesia games

### How to install

1) Clone and/or download the repository in any directory
    - Extract if downloaded in .zip
2) Open the Godot engine
3) Click import and select this repository's folder
4) Feel free to use/edit this baseline for your own project
___

### Changelog :

- Physics
    - Updated hitbox shape to cylinder for better physic interactions
    - Player can no longer hold object on which they're standing on

- Movement
    - Updated walking speed while crouching (66% of normal speed)

- UI / UX
    - Made a working pause menu **(resume / quit)**

- Integration
    - Player character is now a standalone scene
    - Added exportable nodes for HUD

- Bugs fixes
    - Global variables correction
    - Corrected rotation angles for held object rotation
    - Fixed crouching clipping issues
  
  
![Display of the Pause Menu](./.thumbnail/V0.3.png)