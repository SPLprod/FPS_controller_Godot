# FPS controller Godot
## Version : 0.4

## Quick overview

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
    - Porting the `/Player_character_features` folder in your own personal project is heavily encouraged
___

### Changelog :

- Integration
    - Reworked tree structure
    - The player controller script is now divided in multiple scripts for better optimisation
        - camera_control
        - character_body_3d
        - debug
        - menu_manager
        - pause_menu_control
    - Every player features are self contained within `/Player_character_features` which includes :
        - Scripts
        - Player scene **(tree structure)**
    - Player parameters are more ui friendly for beginners and editable

- Debug
    - Added Noclip mode **("debug_noclip_mode" action / f3)**
    - Added object identification **("debug_object_identifier" action / MMB)**
  
  
![Display of the tree structure](./.thumbnail/V0.4_Tree.png)
![Display of the ui integration](./.thumbnail/V0.4_Ui.png)