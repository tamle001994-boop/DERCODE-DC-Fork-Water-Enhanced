#ifndef END_ITERATION_32_GLSL
#define END_ITERATION_32_GLSL

// Procedural End black-hole effect for End Iteration 3.2.0.
// Original implementation; no external texture or asset is required.

float endIterationHash21(vec2 position) {
    vec2 value = fract(position * vec2(123.34, 456.21));
    value += dot(value, value + 45.32);
    return fract(value.x * value.y);
}

float endIterationNoise(vec2 position) {
    vec2 cell = floor(position);
    vec2 fraction = fract(position);
    fraction = fraction * fraction * (3.0 - 2.0 * fraction);
    float a = endIterationHash21(cell);
    float b = endIterationHash21(cell + vec2(1.0, 0.0));
    float c = endIterationHash21(cell + vec2(0.0, 1.0));
    float d = endIterationHash21(cell + vec2(1.0, 1.0));
    return mix(mix(a, b, fraction.x), mix(c, d, fraction.x), fraction.y);
}

vec3 endIterationSpectrum(float temperature) {
    vec3 hot = vec3(1.0, 0.23, 0.035);
    vec3 white = vec3(1.0, 0.82, 0.48);
    vec3 blue = vec3(0.30, 0.52, 1.00);
    return mix(hot, white, smoothstep(0.12, 0.68, temperature));
}

vec3 applyEndIteration32(vec2 texcoord, vec3 sceneColor, float sceneDepth) {
#if END_BLACK_HOLE_ENABLED == 0
    return sceneColor;
#else
    if (sceneDepth < 0.9999) {
        return sceneColor;
    }

    vec2 center = vec2(END_BLACK_HOLE_SCREEN_X, END_BLACK_HOLE_SCREEN_Y);
    vec2 centered = texcoord - center;
    centered.x *= viewWidth / viewHeight;

    float distanceFromCenter = length(centered);
    float horizonRadius = END_BLACK_HOLE_SIZE;
    float outerRadius = horizonRadius * 3.25;

    vec2 lensOffset = vec2(0.0);
#if END_GRAVITATIONAL_LENSING == 1
    if (distanceFromCenter > horizonRadius && distanceFromCenter < outerRadius) {
        float lensStrength = smoothstep(outerRadius, horizonRadius, distanceFromCenter);
        lensStrength *= lensStrength;
        lensOffset = normalize(centered + vec2(1e-6)) *
                     (-horizonRadius * horizonRadius * 0.12 / max(distanceFromCenter, 0.015)) *
                     lensStrength;
        lensOffset.x /= viewWidth / viewHeight;
    }
#endif

    vec2 distortedCoord = texcoord + lensOffset;
    vec3 lensedBackground = texture2D(colortex3, clamp(distortedCoord, vec2(0.001), vec2(0.999))).rgb;

    vec3 result = sceneColor;
    if (END_GRAVITATIONAL_LENSING == 1 && distanceFromCenter > horizonRadius && distanceFromCenter < outerRadius) {
        float lensMix = smoothstep(outerRadius, horizonRadius, distanceFromCenter) * 0.46;
        result = mix(result, lensedBackground, lensMix);
    }

    float diskAngle = END_DISK_ROTATION;
    float sine = sin(diskAngle);
    float cosine = cos(diskAngle);
    vec2 diskPoint = centered;
    diskPoint = vec2(
        diskPoint.x * cosine - diskPoint.y * sine,
        diskPoint.x * sine + diskPoint.y * cosine
    );

#if END_ACCRETION_DISK == 1
    float ellipseY = diskPoint.y / max(END_DISK_INCLINATION, 0.03);
    float diskRadius = length(vec2(diskPoint.x, ellipseY));
    float diskInner = horizonRadius * 1.18;
    float diskOuter = horizonRadius * 5.20;

    if (diskRadius > diskInner && diskRadius < diskOuter) {
        float radial = (diskOuter - diskRadius) / max(diskOuter - diskInner, 1e-4);
        float azimuth = atan(ellipseY, diskPoint.x);
        float time = frameTimeCounter * 0.38;
        float spiral = endIterationNoise(vec2(
            diskRadius * 54.0 - time * 4.0,
            azimuth * 8.0 + time
        ));
        float fine = endIterationNoise(vec2(
            diskRadius * 170.0 + time * 8.0,
            azimuth * 22.0 - time * 2.0
        ));
        float bands = 0.52 + 0.48 * sin(diskRadius * 190.0 - azimuth * 5.0 - time * 7.0);
        float diskMask = smoothstep(diskInner, diskInner + horizonRadius * 0.24, diskRadius) *
                         (1.0 - smoothstep(diskOuter - horizonRadius * 0.55, diskOuter, diskRadius));
        float doppler = 0.5 + 0.5 * sin(azimuth);
        float temperature = clamp(radial * 0.66 + doppler * 0.22 + spiral * 0.12, 0.0, 1.0);
        vec3 diskColor = endIterationSpectrum(temperature);
        diskColor *= (0.42 + 0.58 * spiral) * (0.58 + 0.42 * fine) * (0.78 + bands * 0.22);
        diskColor *= END_BLACK_HOLE_INTENSITY * diskMask;

        float verticalFade = 1.0 - smoothstep(0.0, END_DISK_INCLINATION * 2.8,
                                               abs(diskPoint.y));
        diskColor *= mix(1.0, verticalFade + 0.45, 0.35);

        result = max(result, diskColor);
    }
#endif

#if END_PHOTON_RING == 1
    float ringDistance = abs(distanceFromCenter - horizonRadius * 1.09);
    float photonRing = exp(-ringDistance * 85.0);
    float ringBand = smoothstep(horizonRadius * 0.72, horizonRadius * 1.05, distanceFromCenter) *
                     (1.0 - smoothstep(horizonRadius * 1.12, horizonRadius * 1.38, distanceFromCenter));
    vec3 ringColor = vec3(1.00, 0.82, 0.48) * photonRing * ringBand *
                     END_BLACK_HOLE_INTENSITY * 2.25;
    result = max(result, ringColor);
#endif

    float eventHorizon = smoothstep(horizonRadius + 0.002, horizonRadius - 0.002,
                                    distanceFromCenter);
    result = mix(result, vec3(0.002, 0.004, 0.012), eventHorizon);

    float halo = exp(-max(distanceFromCenter - horizonRadius, 0.0) * 17.0) *
                 smoothstep(outerRadius, horizonRadius, distanceFromCenter);
    result += vec3(0.08, 0.12, 0.20) * halo * END_BLACK_HOLE_INTENSITY * 0.35;

    float noise = endIterationHash21(gl_FragCoord.xy + frameTimeCounter) - 0.5;
    result += noise * 0.004 * halo;

    return max(result, vec3(0.0));
#endif
}

#endif
