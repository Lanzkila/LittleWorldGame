# Little World branding

- `little_world_logo.webp` is the square standalone logo artwork.
- `little_world_title_screen.webp` is the first-pass 16:9 title-screen illustration used by the Godot intro scene.

The title-screen input is handled by `scripts/ui/intro.gd`: keyboard, mouse, controller and touchscreen input open `scenes/ui/main_menu.tscn`. The main menu reuses the same illustration and adds live Godot controls for New Game, Continue, Settings and Exit. The splash artwork still includes baked-in decorative lettering and a prompt; the final art pass can replace those with fully live UI.
