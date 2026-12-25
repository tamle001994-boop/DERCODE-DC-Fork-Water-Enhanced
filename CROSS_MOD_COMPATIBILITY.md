# Vitrail and cross-mod shader compatibility

This pack is written in the OptiFine/Iris shader-pack format. Vitrail translates
that format to Vulkan; OptiFine and Iris load the same source on OpenGL.

## Compatibility rules

- No OpenGL-only fixed-function calls are used in new modules.
- Mod-specific uniforms are not required. Distant Horizons is isolated by
  `DISTANT_HORIZONS` conditionals already present in the base pack.
- Iris capability declarations are not mandatory. The pack does not red-screen
  or replace the pipeline when a mod does not announce a capability.
- The root entry programs stay in conventional `world0`, `world1`, and
  `world-1` folders.
- `dimension.properties` explicitly maps Minecraft dimensions 0, -1 and 1.
- The End Iteration 3.2.1 module is a post-process overlay: it does not require
  extra scene samplers, storage buffers or a compute pass.
- POTATO and LOW profiles disable expensive volumetric, GI and shadow work before
  they are considered for a frame.

## Recommended Vitrail runtime

1. Use Minecraft 26.2 or 26.3.
2. Enable the Vulkan backend and restart.
3. Install Vitrail and Sodium/Chloride compatibility dependencies named by
   the Vitrail release you use.
4. Start with `POTATO` or `LOW`, then raise the profile only after the pack
   finishes compiling.

## Other shader hosts

The pack remains usable in OptiFine/Iris. Mod-specific effects behind
`DISTANT_HORIZONS` and existing shaderpack defines remain optional. If another
host changes sampler or uniform behaviour, compare against the compatibility
rules above instead of adding a host-specific header to every program.
