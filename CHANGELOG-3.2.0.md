# End Iteration 3.2.0

## Added

- Procedural End black hole with event horizon, lensing and photon ring
- Rotating accretion disk with Doppler shading and turbulent bands
- Configurable black-hole size, brightness, position, disk inclination and rotation
- End-only activation; terrain and normal End geometry remain untouched
- Eclipse-inspired player ripples and foam
- Weak-device quality profiles and edge-preserving FXAA

## Compatibility

- OptiFine or Iris on OpenGL
- Vitrail on Minecraft 26.2/26.3 Vulkan
- POTATO, LOW, MEDIUM and HIGH profiles

## 3.2.1 compatibility fix

- End overlay no longer samples scene depth or extra colour targets
- Removed `texture2D`, `gl_FragCoord` and extra texture reads from the End module
- Preserved accretion disk, photon ring and gravitational-lensing halo

## 3.2.2 cross-host structure

- Added explicit `dimension.properties` mappings
- Added an automated standard ZIP builder
- Removed required Iris/SSBO declarations
- End module now depends only on `texcoord`, scene color and frame time
