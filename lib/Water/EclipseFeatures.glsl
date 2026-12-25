#ifndef ECLIPSE_FEATURES_GLSL
#define ECLIPSE_FEATURES_GLSL

// Re-implemented Eclipse-inspired feature helpers for DERCODE/Vitrail.
// These functions are original compatibility code, not a copy of Eclipse source.

float eclipseHash21(vec2 position) {
    vec2 value = fract(position * vec2(123.34, 456.21));
    value += dot(value, value + 45.32);
    return fract(value.x * value.y);
}

vec3 eclipsePlayerRippleNormal(vec2 worldPosition, vec3 cameraPosition, vec3 previousCameraPosition) {
    vec2 playerPosition = cameraPosition.xz;
    vec2 movement = cameraPosition.xz - previousCameraPosition.xz;
    float movementSpeed = length(movement);
    vec2 radialPosition = worldPosition - playerPosition;
    float distanceFromPlayer = length(radialPosition);

    float radius = 0.55 + movementSpeed * 1.8;
    float phase = distanceFromPlayer * 10.0 - frameTimeCounter * (4.0 + movementSpeed * 3.0);
    float ring = sin(phase) * exp(-distanceFromPlayer * 2.0) *
                 smoothstep(radius + 2.4, radius, distanceFromPlayer);

    vec2 direction = normalize(radialPosition + vec2(1e-4));
    float directional = 0.7 + 0.3 * dot(direction, normalize(movement + vec2(1e-4)));
    vec2 normal2D = direction * ring * (0.08 + movementSpeed * 0.18) * directional;
    return normalize(vec3(normal2D.x, 1.0, normal2D.y));
}

float eclipseWaterFoam(float foamValue, vec2 derivativeCoord) {
    float foamAA = max(length(fwidth(vec2(derivativeCoord))), 0.002);
    float foamEdge = smoothstep(0.28 - foamAA, 0.68 + foamAA, foamValue);
    float noise = eclipseHash21(floor(derivativeCoord * 18.0));
    return clamp(foamEdge * (0.78 + noise * 0.22), 0.0, 1.0);
}

float eclipseSoftCaustics(vec3 worldPosition, vec3 sunDirection, float waterDepth) {
    vec3 projected = worldPosition + sunDirection * max(waterDepth, 0.0);
    vec2 position = projected.xz;
    float time = frameTimeCounter * 0.8;
    float a = sin(position.x * 0.48 + time);
    float b = sin(position.y * 0.41 - time * 0.82);
    float c = sin((position.x + position.y) * 0.23 + time * 1.17);
    float crest = max(a * b + c * 0.35, 0.0);
    return crest * exp(-waterDepth * 0.075);
}

vec3 eclipseSubsurfaceWater(
    vec3 normal,
    vec3 viewDirection,
    vec3 sunDirection,
    vec3 scatterColor,
    float waveEnergy
) {
    float backLight = pow(max(dot(-normal, sunDirection), 0.0), 2.5);
    float rim = pow(1.0 - max(dot(normal, viewDirection), 0.0), 3.0);
    return scatterColor * (backLight * 0.15 + rim * 0.08 + waveEnergy * 0.05);
}

vec3 eclipseRefractionOffset(vec3 normal, vec3 viewDirection, float screenDistance) {
    float facing = 1.0 - max(dot(normal, -viewDirection), 0.0);
    vec2 offset = normal.xz * (0.003 + facing * 0.006);
    offset *= 1.0 + min(screenDistance / 96.0, 1.0);
    return vec3(offset, 0.0);
}

float eclipseRainbowIntensity(vec3 worldDirection, vec3 sunDirection, float wetness) {
    float antiSun = dot(normalize(worldDirection), normalize(-sunDirection));
    float rainbowBand = 1.0 - abs(antiSun - 0.62);
    return wetness * smoothstep(0.00, 0.09, rainbowBand) * smoothstep(0.18, 0.08, rainbowBand);
}

vec3 eclipseRainbowSpectrum(float angle) {
    vec3 color;
    color.r = 0.5 + 0.5 * cos(6.2831853 * (angle + 0.00));
    color.g = 0.5 + 0.5 * cos(6.2831853 * (angle + 0.33));
    color.b = 0.5 + 0.5 * cos(6.2831853 * (angle + 0.67));
    return pow(max(color, 0.0), vec3(1.5));
}

float eclipseMoonOcclusion(vec3 worldDirection, vec3 sunDirection, float sunAngle, float eclipseStrength) {
    if (eclipseStrength <= 0.001) {
        return 1.0;
    }
    float alignment = 1.0 - abs(dot(normalize(worldDirection), normalize(sunDirection)));
    float moonOrbit = smoothstep(0.018, 0.002, alignment);
    float daylight = smoothstep(0.2, 0.05, sunAngle);
    return mix(1.0, moonOrbit * eclipseStrength, daylight);
}

#endif
