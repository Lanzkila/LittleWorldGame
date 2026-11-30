# Little World branding

- `little_world_logo.webp` is the square standalone logo artwork.
- `little_world_title_screen.webp` is the first-pass 16:9 title-screen illustration used by the Godot intro scene.

The title-screen input is handled by `scripts/ui/intro.gd`, not by artwork hotspots: keyboard, mouse, controller and touchscreen input all open the existing island scene. The current splash art includes baked-in decorative lettering and version/copyright text; replace those with live UI overlays when the final title-screen design is produced.
