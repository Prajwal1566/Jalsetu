(function () {
    "use strict";

    const host = document.getElementById("scene3d");
    const form = document.querySelector(".auth-form form");
    if (!host || !form) return;

    const reducedMotion = matchMedia("(prefers-reduced-motion: reduce)");
    const smallScreen = matchMedia("(max-width: 859px)");
    const lowPower = (navigator.hardwareConcurrency || 8) <= 4;
    const page = host.dataset.scene;
    let scene;
    let passwordTypingUntil = 0;

    configurePasswordFeedback();
    configureSubmit();
    form.addEventListener("input", (event) => {
        if (isPassword(event.target)) passwordTypingUntil = performance.now() + 650;
    });

    startScene();
    reducedMotion.addEventListener("change", restartScene);
    smallScreen.addEventListener("change", () => {
        if (!lowPower) restartScene();
    });
    window.addEventListener("pagehide", stopScene);
    window.addEventListener("pageshow", (event) => {
        if (event.persisted) startScene();
    });

    function isPassword(element) {
        return element === form.elements.password || element === form.elements.confirmPassword;
    }

    function configurePasswordFeedback() {
        const meterGroup = document.getElementById("password-meter");
        if (!meterGroup) return;

        const password = form.elements.password;
        const confirmation = form.elements.confirmPassword;
        const meter = document.getElementById("password-score");
        const strength = document.getElementById("password-strength");
        const match = document.getElementById("password-match");
        const descriptions = ["", "Weak", "Fair", "Good", "Strong"];

        function updateFeedback() {
            const value = password.value;
            const variety = [/\p{Ll}/u, /\p{Lu}/u, /\p{N}/u, /[^\p{L}\p{N}\s]/u]
                .filter((pattern) => pattern.test(value)).length;
            const score = value.length < 8 ? Number(value.length > 0)
                : Math.min(4, 1 + Number(value.length >= 12) + Number(variety >= 2) + Number(variety >= 3));
            const feedback = score ? "Password strength: " + descriptions[score] : "";
            const matches = value === confirmation.value;
            const matchFeedback = !confirmation.value ? "" : matches ? "Passwords match." : "Passwords do not match.";

            meterGroup.hidden = !value;
            meterGroup.dataset.strength = score < 3 ? "weak" : "good";
            meter.value = score;
            if (strength.textContent !== feedback) strength.textContent = feedback;
            match.dataset.match = matches ? "yes" : "no";
            if (match.textContent !== matchFeedback) match.textContent = matchFeedback;
        }

        password.addEventListener("input", updateFeedback);
        confirmation.addEventListener("input", updateFeedback);
        window.addEventListener("pageshow", updateFeedback);
        updateFeedback();
    }

    function configureSubmit() {
        const button = form.querySelector('button[type="submit"]');
        const label = button.textContent.trim();
        let submitting = false;
        let resuming = false;
        let delay;

        function reset() {
            clearTimeout(delay);
            submitting = false;
            resuming = false;
            button.disabled = false;
            button.classList.remove("is-submitting");
            button.textContent = label;
            form.removeAttribute("aria-busy");
        }

        form.addEventListener("submit", (event) => {
            if (event.defaultPrevented || resuming) return;
            if (submitting) {
                event.preventDefault();
                return;
            }

            submitting = true;
            button.disabled = true;
            button.classList.add("is-submitting");
            button.textContent = "Please wait…";
            form.setAttribute("aria-busy", "true");

            if (scene?.splash() && form.requestSubmit) {
                event.preventDefault();
                delay = setTimeout(() => {
                    resuming = true;
                    button.disabled = false;
                    form.requestSubmit(event.submitter || button);
                    if (submitting) button.disabled = true;
                    resuming = false;
                }, 220);
            }
        });

        form.addEventListener("invalid", () => {
            if (resuming) reset();
        }, true);
        window.addEventListener("pageshow", (event) => {
            if (event.persisted) reset();
        });
    }

    function stopScene() {
        const current = scene;
        scene = null;
        current?.dispose();
    }

    function restartScene() {
        stopScene();
        startScene();
    }

    function startScene() {
        if (scene || !window.THREE) return;
        try {
            scene = createWaterScene(window.THREE, lowPower || smallScreen.matches);
        } catch (error) {
            console.warn("JalSetu water scene could not start.", error);
        }
    }

    function createWaterScene(THREE, simple) {
        const still = reducedMotion.matches;
        const listeners = new AbortController();
        const options = { signal: listeners.signal };
        const materials = [];
        const geometries = [];
        const pointer = new THREE.Vector2();
        const size = new THREE.Vector2();
        let renderer;
        let resizeObserver;
        let intersectionObserver;
        let interaction;
        let frame;
        let lastTick;
        let time = 0;
        let burstAt = -10;
        let splash = 0;
        let visible = false;
        let hasFrame = false;
        let needsResize = true;
        let disposed = false;
        const hasError = page === "login" && form.parentElement.querySelector(".auth-alert[role='alert']")?.getClientRects().length > 0;

        function dispose() {
            disposed = true;
            cancelAnimationFrame(frame);
            listeners.abort();
            resizeObserver?.disconnect();
            intersectionObserver?.disconnect();
            geometries.forEach((geometry) => geometry.dispose());
            materials.forEach((material) => material.dispose());
            renderer?.dispose();
            renderer?.forceContextLoss();
            renderer?.domElement.remove();
            interaction?.remove();
            host.classList.remove("is-rendering");
        }

        try {
            renderer = new THREE.WebGLRenderer({
                alpha: true,
                antialias: !lowPower,
                powerPreference: "low-power",
                failIfMajorPerformanceCaveat: true
            });
            renderer.setClearColor(0x000000, 0);
            renderer.debug.onShaderError = () => { throw new Error("Water shader compilation failed."); };
            renderer.domElement.setAttribute("aria-hidden", "true");
            renderer.domElement.addEventListener("webglcontextlost", () => {
                if (!disposed) stopScene();
            }, options);

            const world = new THREE.Scene();
            const camera = new THREE.PerspectiveCamera(38, 1, .1, 30);
            camera.position.set(0, 1.23, simple ? 6.1 : 6.8);
            camera.lookAt(0, -.14, 0);

            const shape = new THREE.SphereGeometry(1, simple ? 28 : 64, simple ? 18 : 44);
            geometries.push(shape);
            const group = new THREE.Group();
            world.add(group);

            const water = createWaterMaterial(THREE, page === "forgot");
            materials.push(water);
            const orb = new THREE.Mesh(shape, water);
            orb.rotation.z = -.14;
            group.add(orb);
            const companions = createCompanions(THREE, simple, shape, group, materials);

            const floor = createRipplePlane(THREE);
            materials.push(floor.material);
            geometries.push(floor.geometry);
            world.add(floor);

            host.prepend(renderer.domElement);
            if (!still) {
                interaction = document.createElement("button");
                interaction.type = "button";
                interaction.className = "water-interaction";
                interaction.setAttribute("aria-label", "Make a ripple in the water");
                interaction.hidden = true;
                host.append(interaction);
                interaction.addEventListener("pointermove", (event) => {
                    const bounds = host.getBoundingClientRect();
                    pointer.set(
                        (event.clientX - bounds.left) / bounds.width * 2 - 1,
                        (event.clientY - bounds.top) / bounds.height * 2 - 1
                    );
                }, options);
                const clearPointer = () => pointer.set(0, 0);
                interaction.addEventListener("pointerleave", clearPointer, options);
                interaction.addEventListener("pointercancel", clearPointer, options);
                interaction.addEventListener("click", () => startBurst(.75), options);
            }

            function startBurst(strength) {
                if (still || !visible || document.hidden || !hasFrame || disposed) return false;
                burstAt = time;
                splash = strength;
                schedule();
                return true;
            }

            function schedule() {
                if (disposed || document.hidden || !visible || frame !== undefined || (still && !needsResize)) return;
                frame = requestAnimationFrame(draw);
            }

            function updateVisibility() {
                if (document.hidden || !visible) {
                    cancelAnimationFrame(frame);
                    frame = undefined;
                    lastTick = undefined;
                } else {
                    schedule();
                }
            }

            function draw(now) {
                frame = undefined;
                if (disposed || !visible || document.hidden) return;
                try {
                    if (needsResize) {
                        size.set(host.clientWidth, host.clientHeight);
                        if (!size.x || !size.y) return;
                        renderer.setPixelRatio(Math.min(devicePixelRatio || 1, simple ? 1.25 : 2));
                        renderer.setSize(size.x, size.y, false);
                        camera.aspect = size.x / size.y;
                        camera.fov = camera.aspect < .9 ? 42 : 38;
                        camera.updateProjectionMatrix();
                        needsResize = false;
                    }

                    const delta = lastTick === undefined || still ? 0 : Math.min((now - lastTick) / 1000, .05);
                    lastTick = now;
                    time += delta;
                    const age = time - burstAt;
                    const bounce = Math.sin(age * 18) * Math.exp(-age * 4.8) * splash;
                    const active = form.contains(document.activeElement) && document.activeElement.tagName === "INPUT";
                    const typing = active && isPassword(document.activeElement) && now < passwordTypingUntil;
                    const damp = (value, target) => THREE.MathUtils.damp(value, target, 7, delta);
                    const split = page === "register" && !still ? Math.pow(.5 - .5 * Math.cos(time * .85), 2.8) : 0;
                    const refill = page === "forgot" ? still ? .15 : -.58 + .59 * (1 - Math.cos(time * .72)) : 0;
                    const shake = hasError && !still ? Math.sin(time * 46) * Math.max(0, 1 - time / .46) * .14 : 0;

                    group.position.x = damp(group.position.x, typing ? -.16 : pointer.x * .14);
                    group.rotation.x = damp(group.rotation.x, pointer.y * .24);
                    group.rotation.y = damp(group.rotation.y, typing ? -.46 : pointer.x * .44);
                    orb.position.set(shake, .28 + Math.sin(time * 1.65) * .09 + bounce * .32, 0);
                    const radius = 1.08 + (active && !typing && !still ? .045 : 0) - (simple ? .16 : .34) * split;
                    const squash = radius * (1 + bounce * .18);
                    orb.scale.set(squash, radius * (1.04 - bounce * .28 + (simple ? .22 * split : 0)), squash);
                    water.uniforms.clock.value = time;
                    water.uniforms.fillLevel.value = refill;
                    water.uniforms.energy.value = damp(water.uniforms.energy.value, typing ? .7 : active ? 1.2 : 1);
                    water.uniforms.distortion.value = .054 + Math.abs(bounce) * .12 + (simple ? split * .09 : 0);
                    moveCompanions(companions, time, page, split, age, splash, shake);
                    floor.material.uniforms.clock.value = time;
                    floor.material.uniforms.pulseAge.value = age;
                    floor.material.uniforms.pulseStrength.value = splash;
                    renderer.render(world, camera);
                    if (!hasFrame) {
                        hasFrame = true;
                        host.classList.add("is-rendering");
                        if (interaction) interaction.hidden = false;
                    }
                    schedule();
                } catch (error) {
                    stopScene();
                    console.warn("JalSetu water scene paused after a rendering error.", error);
                }
            }

            resizeObserver = new ResizeObserver(() => {
                needsResize = true;
                schedule();
            });
            resizeObserver.observe(host);
            intersectionObserver = new IntersectionObserver(([entry]) => {
                visible = entry.isIntersecting;
                updateVisibility();
            });
            intersectionObserver.observe(host);
            document.addEventListener("visibilitychange", updateVisibility, options);
            schedule();
            return { dispose, splash: () => startBurst(1.35) };
        } catch (error) {
            dispose();
            throw error;
        }
    }

    function createCompanions(THREE, simple, shape, group, materials) {
        if (simple) return [];
        const material = createWaterMaterial(THREE, false);
        materials.push(material);
        return Array.from({ length: 2 }, () => {
            const drop = new THREE.Mesh(shape, material);
            group.add(drop);
            return drop;
        });
    }

    function moveCompanions(companions, time, page, split, age, splash, shake) {
        companions.forEach((drop, index) => {
            const side = index ? 1 : -1;
            const angle = time * .4 + (index ? .5 : Math.PI + .5);
            const spray = Math.sin(Math.min(age * 4, Math.PI)) * splash;
            const radius = page === "register" ? split * .52 : index ? .21 : .15;
            const x = page === "register" ? side * (.32 + 1.18 * split) : Math.cos(angle) * 1.58;
            const y = page === "register" ? .25 + side * split * .25 : .39 + Math.sin(angle) * .61;
            drop.material.uniforms.clock.value = time;
            drop.visible = page !== "register" || split > .07;
            drop.position.set(x + side * spray * .35 + shake, y + spray * .54, Math.sin(angle) * .49);
            drop.scale.set(radius, radius * 1.14, radius);
        });
    }

    function createWaterMaterial(THREE, fills) {
        return new THREE.ShaderMaterial({
            transparent: true,
            uniforms: {
                clock: { value: 0 },
                distortion: { value: .054 },
                energy: { value: 1 },
                fills: { value: fills ? 1 : 0 },
                fillLevel: { value: 0 }
            },
            vertexShader: `
                uniform float clock;
                uniform float distortion;
                varying vec3 surface;
                varying vec3 viewNormal;
                varying vec3 viewPosition;

                float hash(vec2 p) {
                    return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
                }

                float noise(vec2 p) {
                    vec2 cell = floor(p);
                    vec2 f = fract(p);
                    f = f * f * (3.0 - 2.0 * f);
                    return mix(mix(hash(cell), hash(cell + vec2(1, 0)), f.x),
                               mix(hash(cell + vec2(0, 1)), hash(cell + vec2(1, 1)), f.x), f.y);
                }

                vec3 displace(vec3 p) {
                    float t = clock * 1.2;
                    float wave = sin(dot(p, vec3(3.9, 3.2, 2.3)) + t)
                               * sin(dot(p, vec3(-3.4, 4.2, 2.6)) - t * .72);
                    wave += .57 * (noise(p.xy * 3.3 + p.z + vec2(t * .55, -t * .42)) - .5);
                    vec3 liquid = p * (1.0 + wave * distortion);
                    float tip = smoothstep(.17, 1.0, p.y);
                    liquid.xz *= 1.0 - .28 * tip;
                    liquid.y += .27 * tip;
                    return liquid;
                }

                void main() {
                    vec3 normalDirection = normalize(position);
                    vec3 axis = abs(normalDirection.y) < .94 ? vec3(0, 1, 0) : vec3(1, 0, 0);
                    vec3 tangent = normalize(cross(axis, normalDirection));
                    vec3 bitangent = cross(normalDirection, tangent);
                    vec3 displaced = displace(normalDirection);
                    vec3 alongU = displace(normalize(normalDirection + .014 * tangent)) - displaced;
                    vec3 alongV = displace(normalize(normalDirection + .014 * bitangent)) - displaced;
                    viewNormal = normalize(normalMatrix * cross(alongU, alongV));
                    surface = displaced;
                    vec4 mvPosition = modelViewMatrix * vec4(displaced, 1.0);
                    viewPosition = -mvPosition.xyz;
                    gl_Position = projectionMatrix * mvPosition;
                }`,
            fragmentShader: `
                uniform float clock;
                uniform float energy;
                uniform float fills;
                uniform float fillLevel;
                varying vec3 surface;
                varying vec3 viewNormal;
                varying vec3 viewPosition;

                float lightLobe(vec3 direction, vec3 aim, float softness) {
                    return pow(max(dot(direction, normalize(aim)), 0.0), softness);
                }

                void main() {
                    vec3 n = normalize(viewNormal);
                    vec3 view = normalize(viewPosition);
                    vec3 mirror = reflect(-view, n);
                    vec3 ray = refract(-view, n, 1.0 / 1.333);
                    float facing = clamp(dot(n, view), 0.0, 1.0);
                    float fresnel = pow(1.0 - facing, 2.85);
                    float window = lightLobe(mirror, vec3(-.64, .85, .6), 12.0)
                                 * (.25 + .75 * smoothstep(.02, .16, mirror.y));
                    float whiteGlint = lightLobe(mirror, vec3(-.66, .63, .4), 45.0);
                    float coolRim = lightLobe(mirror, vec3(-.73, .44, -.41), 5.0);
                    float warmRim = lightLobe(mirror, vec3(.80, -.46, -.26), 10.0);
                    float blueSweep = lightLobe(mirror, vec3(.55, -.82, .08), 9.0);
                    float edgeGlint = lightLobe(mirror, vec3(.92, .15, -.15), 27.0);
                    float lightThrough = lightLobe(ray, vec3(.1, -.6, -.87), 4.5);

                    vec2 bent = surface.xy + ray.xy * .57;
                    float pattern = sin(bent.x * 11.0 + sin(bent.y * 8.0 - clock * .9))
                                  * sin(bent.y * 12.0 - sin(bent.x * 6.5 + clock));
                    float caustic = pow(1.0 - abs(pattern), 10.0) * lightThrough
                                  * (1.0 - smoothstep(-.72, .02, surface.y));
                    vec2 throughFloor = (bent + vec2(.025, .93)) * vec2(.85, 2.4);
                    float reflectedRings = pow(.5 + .5 * cos(length(throughFloor) * 17.0 - clock * 2.1), 8.0)
                                         * (1.0 - smoothstep(-.55, .12, surface.y)) * facing;
                    float level = fillLevel + .048 * sin(surface.x * 7.0 + clock * 1.8)
                                            + .022 * sin(surface.z * 9.0 - clock);
                    float wet = (1.0 - smoothstep(level - .035, level + .035, surface.y)) * fills;
                    float meniscus = exp(-abs(surface.y - level) * 34.0) * fills;

                    vec3 color = vec3(.006, .038, .082) + vec3(.012, .24, .43) * lightThrough;
                    color = mix(color, vec3(.005, .16, .25) + color * .65, wet * .65);
                    color += vec3(.06, .53, .76) * (caustic * .48 + blueSweep * .39 + reflectedRings * .22);
                    color += vec3(.14, .59, .82) * (fresnel * .41 + coolRim * .24);
                    color += vec3(.8, .97, 1.0) * (window * .63 + whiteGlint * .85 + meniscus * .31 + edgeGlint * .57);
                    color += vec3(.85, .19, .075) * warmRim * (.12 + fresnel * .52);
                    gl_FragColor = vec4(color * energy, clamp(.36 + lightThrough * .24 + window * .33 + fresnel * .65 + wet * .20, 0.0, 1.0));
                    #include <colorspace_fragment>
                }`
        });
    }

    function createRipplePlane(THREE) {
        const geometry = new THREE.PlaneGeometry(6.6, 6.6);
        const material = new THREE.ShaderMaterial({
            transparent: true,
            depthWrite: false,
            uniforms: {
                clock: { value: 0 },
                pulseAge: { value: 10 },
                pulseStrength: { value: 0 }
            },
            vertexShader: `
                varying vec2 planePosition;
                void main() {
                    planePosition = position.xy;
                    gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
                }`,
            fragmentShader: `
                uniform float clock;
                uniform float pulseAge;
                uniform float pulseStrength;
                varying vec2 planePosition;

                void main() {
                    float r = length(planePosition);
                    float edge = 1.0 - smoothstep(.6, 2.88, r);
                    float rings = pow(.5 + .5 * cos(r * 14.0 - clock * 2.1), 14.0);
                    float burst = 0.0;
                    for (int i = 0; i < 3; i++) {
                        float age = pulseAge - float(i) * .13;
                        float radius = .24 + age * 2.55;
                        float distanceToRing = (r - radius) * 18.0;
                        float line = exp(-distanceToRing * distanceToRing);
                        burst += line * step(0.0, age) * exp(-max(0.0, age) * 2.2);
                    }
                    float shimmer = .65 + .35 * sin(planePosition.x * 2.5 + planePosition.y * 4.0 + clock * .8);
                    vec3 color = mix(vec3(.025, .24, .43), vec3(.18, .68, .86), min(1.0, burst));
                    gl_FragColor = vec4(color, min(.77, edge * (.12 + rings * .35 * shimmer) + burst * pulseStrength * .55));
                    #include <colorspace_fragment>
                }`
        });
        const mesh = new THREE.Mesh(geometry, material);
        mesh.rotation.x = -Math.PI / 2;
        mesh.position.y = -1.31;
        mesh.renderOrder = -1;
        return mesh;
    }
}());
