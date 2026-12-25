# Shader Thập Cẩm của hiiro_MC — Iteration 3.2.0

An installable Minecraft Java shaderpack named **Shader Thập Cẩm của hiiro_MC**. It combines the DERCODE base, Eclipse-inspired visual features and the End Iteration 3.2.0 black-hole environment, prepared for native Vulkan through [Vitrail Shaders](https://modrinth.com/mod/vitrail-shaders).

## Eclipse-inspired features

- Player and camera-movement wave interaction with physical foam edge filtering
- Derivative-aware water normals and foam anti-aliasing
- Enhanced caustics, water subsurface scattering and refraction
- Existing DERCODE PCF-screen-space shadows and volumetric lighting
- Existing DERCODE temporal anti-aliasing, aurora, clouds, rain and snow effects
- POTATO/LOW/MEDIUM/HIGH quality profiles that reduce shadow, fog and atmosphere cost first
- An edge-preserving FXAA pass plus normal-variance shimmer filtering for water and fine geometry
- Rainbow and eclipse helper functions for Vitrail/DERCODE-compatible shader stages
- **End Iteration 3.2.0:** procedural black hole, accretion disk, photon ring and gravitational lensing in the End

The Eclipse-specific source is original compatibility code in `lib/Water/EclipseFeatures.glsl`. It does not copy Eclipse source files or assets. Eclipse and Bliss are credited as visual and technical references.

## Download and install

1. Download `Shader-Thap-Cam-hiiro_MC-Iteration-3.2.0.zip` from the [Releases](https://github.com/tamle001994-boop/DERCODE-DC-Fork-Water-Enhanced/releases) page.
2. Put the ZIP, without extracting it, in `.minecraft/shaderpacks`.
3. For Vitrail, switch Minecraft 26.2/26.3 to the Vulkan backend and select the pack in Vitrail's settings screen.
4. OptiFine/Iris on the OpenGL backend is also supported by the underlying DERCODE shaderpack.

The water-foam enhancement uses DERCODE's optional Physics Oceans integration. Without Physics Oceans, the compatibility code uses the existing DERCODE wave and foam fallbacks. Vitrail translates the OptiFine-format pack and does not require the separate Vulkan shader files.

This is a community fork of DERCODE. Refer to the upstream project for its original notices and credits.

## Cross-host structure

See [CROSS_MOD_COMPATIBILITY.md](CROSS_MOD_COMPATIBILITY.md) for the
Vitrail/OptiFine/Iris compatibility contract and [build_shaderpack.py](build_shaderpack.py)
for the standard ZIP layout.
