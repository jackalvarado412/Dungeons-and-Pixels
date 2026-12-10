shader_type canvas_item;

uniform vec4 glow_color : source_color = vec4(0.65, 0.20, 1.0, 1.0);
uniform float glow_strength : hint_range(0.0, 1.5) = 0.20;

const float SPRITE_SCALE = 1.18;

void fragment() {

    // Compensar la ampliación del sprite de brillo.
    float margen = (1.0 - 1.0 / SPRITE_SCALE) * 0.5;

    vec2 uv = (UV - vec2(margen)) / (1.0 - 2.0 * margen);

    // Alpha original del objeto.
    float alpha_original = 0.0;

    if (uv.x >= 0.0 && uv.x <= 1.0 &&
        uv.y >= 0.0 && uv.y <= 1.0) {
        alpha_original = texture(TEXTURE, uv).a;
    }

    vec2 pixel = TEXTURE_PIXEL_SIZE;

    float anillo_1 = 0.0;
    float anillo_2 = 0.0;
    float anillo_3 = 0.0;

    // Detectar píxeles cercanos al contorno.
    for (int x = -1; x <= 1; x++) {
        for (int y = -1; y <= 1; y++) {

            if (x == 0 && y == 0) {
                continue;
            }

            vec2 direccion = vec2(float(x), float(y));

            vec2 uv_1 = uv + direccion * pixel;
            vec2 uv_2 = uv + direccion * pixel * 2.0;
            vec2 uv_3 = uv + direccion * pixel * 3.0;

            // Comprobar límites de cada muestra.
            float valido_1 = step(0.0, uv_1.x) * step(uv_1.x, 1.0)
                           * step(0.0, uv_1.y) * step(uv_1.y, 1.0);

            float valido_2 = step(0.0, uv_2.x) * step(uv_2.x, 1.0)
                           * step(0.0, uv_2.y) * step(uv_2.y, 1.0);

            float valido_3 = step(0.0, uv_3.x) * step(uv_3.x, 1.0)
                           * step(0.0, uv_3.y) * step(uv_3.y, 1.0);

            anillo_1 = max(anillo_1, texture(TEXTURE, clamp(uv_1, vec2(0.0), vec2(1.0))).a * valido_1);

            anillo_2 = max(anillo_2, texture(TEXTURE, clamp(uv_2, vec2(0.0), vec2(1.0))).a * valido_2);

            anillo_3 = max(anillo_3, texture(TEXTURE, clamp(uv_3, vec2(0.0), vec2(1.0))).a * valido_3);
        }
    }

    // Construcción del degradado.
    float degradado = max(
        anillo_1,
        max(anillo_2 * 0.55, anillo_3 * 0.22)
    );

    // Evitar cubrir el interior del objeto.
    float contorno = degradado * (1.0 - alpha_original);

    float intensidad = contorno * glow_strength;

    COLOR = vec4(
        glow_color.rgb,
        intensidad * glow_color.a
    );
}