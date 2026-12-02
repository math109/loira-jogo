// CG 7 — MÁSCARA DE GRADIENTE no retrato.
// O PNG já vem recortado, então só a base dissolve, para a figura entrar
// dentro da caixa de diálogo em vez de terminar num corte reto.
shader_type canvas_item;

uniform float escurecer : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec4 cor = texture(TEXTURE, UV);
	cor.a *= smoothstep(1.0, 0.80, UV.y);
	cor.rgb *= 1.0 - 0.55 * escurecer;
	COLOR = cor;
}
