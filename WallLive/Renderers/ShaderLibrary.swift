import Foundation

enum ShaderLibrary {
    static let vertexSource = """
    #include <metal_stdlib>
    using namespace metal;

    struct VertexOut {
        float4 position [[position]];
        float2 uv;
    };

    struct Uniforms {
        float time;
        float2 resolution;
    };

    constant float2 positions[4] = {
        float2(-1, -1),
        float2( 1, -1),
        float2(-1,  1),
        float2( 1,  1)
    };

    vertex VertexOut vertex_main(uint vid [[vertex_id]]) {
        VertexOut out;
        out.position = float4(positions[vid], 0, 1);
        out.uv = positions[vid] * 0.5 + 0.5;
        return out;
    }
    """

    static func source(for key: String) -> String? {
        shaders[key]
    }

    private static let shaders: [String: String] = [
        "plasma": """
        fragment float4 fragment_main(VertexOut in [[stage_in]],
                                       constant Uniforms &u [[buffer(0)]]) {
            float2 uv = in.uv * 2.0 - 1.0;
            uv.x *= u.resolution.x / u.resolution.y;
            float t = u.time * 0.4;

            float v = sin(uv.x * 3.0 + t);
            v += sin(uv.y * 3.0 + t * 0.7);
            v += sin((uv.x + uv.y) * 3.0 + t * 1.3);
            v += sin(length(uv) * 5.0 - t * 2.0);
            v *= 0.25;

            float3 col = float3(
                sin(v * 3.14159 + 0.0) * 0.5 + 0.5,
                sin(v * 3.14159 + 2.094) * 0.5 + 0.5,
                sin(v * 3.14159 + 4.189) * 0.5 + 0.5
            );
            return float4(col, 1.0);
        }
        """,

        "starfield": """
        float hash(float2 p) {
            return fract(sin(dot(p, float2(127.1, 311.7))) * 43758.5453);
        }

        fragment float4 fragment_main(VertexOut in [[stage_in]],
                                       constant Uniforms &u [[buffer(0)]]) {
            float2 uv = (in.uv * 2.0 - 1.0);
            uv.x *= u.resolution.x / u.resolution.y;
            float t = u.time * 0.05;

            float3 col = float3(0.0);
            for (int layer = 0; layer < 4; layer++) {
                float depth = float(layer + 1);
                float2 st = uv * (20.0 + depth * 15.0);
                st += float2(t * depth * 3.0, t * depth * 1.5);
                float2 cell = floor(st);
                float2 frac_st = fract(st);

                float h = hash(cell);
                if (h > 0.92) {
                    float2 center = float2(hash(cell + 0.5), hash(cell + 1.5));
                    float d = length(frac_st - center);
                    float brightness = smoothstep(0.05, 0.0, d);
                    brightness *= 0.5 + 0.5 * sin(u.time * (1.0 + h * 3.0));
                    float temp = h * 2.0;
                    float3 starCol = mix(float3(0.8, 0.85, 1.0), float3(1.0, 0.9, 0.7), temp - floor(temp));
                    col += starCol * brightness / depth;
                }
            }
            col += float3(0.01, 0.01, 0.03);
            return float4(col, 1.0);
        }
        """,

        "aurora": """
        fragment float4 fragment_main(VertexOut in [[stage_in]],
                                       constant Uniforms &u [[buffer(0)]]) {
            float2 uv = in.uv;
            uv.x *= u.resolution.x / u.resolution.y;
            float t = u.time * 0.15;

            float3 col = float3(0.02, 0.02, 0.05);

            for (int i = 0; i < 5; i++) {
                float fi = float(i);
                float offset = fi * 0.15;
                float wave = sin(uv.x * 2.5 + t + fi * 0.7) * 0.1;
                wave += sin(uv.x * 4.0 - t * 0.8 + fi) * 0.05;
                float y = 0.6 + offset + wave;
                float d = abs(uv.y - y);
                float glow = 0.008 / (d + 0.005);
                glow *= smoothstep(0.3, 0.0, d);

                float3 auroraCol;
                if (i < 2) {
                    auroraCol = float3(0.1, 0.9, 0.4);
                } else if (i < 4) {
                    auroraCol = float3(0.2, 0.5, 0.9);
                } else {
                    auroraCol = float3(0.6, 0.2, 0.8);
                }
                col += auroraCol * glow * 0.4;
            }
            return float4(col, 1.0);
        }
        """,

        "waves": """
        fragment float4 fragment_main(VertexOut in [[stage_in]],
                                       constant Uniforms &u [[buffer(0)]]) {
            float2 uv = in.uv;
            uv.x *= u.resolution.x / u.resolution.y;
            float t = u.time * 0.3;

            float3 col = float3(0.0);
            for (int i = 0; i < 8; i++) {
                float fi = float(i);
                float freq = 1.5 + fi * 0.5;
                float amp = 0.03 / (fi * 0.3 + 1.0);
                float phase = fi * 0.8;
                float wave = sin(uv.x * freq * 6.28318 + t * (1.0 + fi * 0.2) + phase) * amp;
                float y = 0.5 + wave + fi * 0.04 - 0.16;
                float d = abs(uv.y - y);
                float line = 0.003 / (d + 0.002);

                float hue = fi / 8.0 + t * 0.05;
                float3 c = float3(
                    sin(hue * 6.28318) * 0.5 + 0.5,
                    sin(hue * 6.28318 + 2.094) * 0.5 + 0.5,
                    sin(hue * 6.28318 + 4.189) * 0.5 + 0.5
                );
                col += c * line * 0.15;
            }
            return float4(col, 1.0);
        }
        """,

        "nebula": """
        float nebula_hash(float2 p) {
            float3 p3 = fract(float3(p.xyx) * 0.1031);
            p3 += dot(p3, p3.yzx + 33.33);
            return fract((p3.x + p3.y) * p3.z);
        }

        float nebula_noise(float2 p) {
            float2 i = floor(p);
            float2 f = fract(p);
            f = f * f * (3.0 - 2.0 * f);
            float a = nebula_hash(i);
            float b = nebula_hash(i + float2(1, 0));
            float c = nebula_hash(i + float2(0, 1));
            float d = nebula_hash(i + float2(1, 1));
            return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
        }

        float nebula_fbm(float2 p) {
            float v = 0.0;
            float a = 0.5;
            for (int i = 0; i < 5; i++) {
                v += a * nebula_noise(p);
                p *= 2.0;
                a *= 0.5;
            }
            return v;
        }

        fragment float4 fragment_main(VertexOut in [[stage_in]],
                                       constant Uniforms &u [[buffer(0)]]) {
            float2 uv = in.uv * 2.0 - 1.0;
            uv.x *= u.resolution.x / u.resolution.y;
            float t = u.time * 0.08;

            float n1 = nebula_fbm(uv * 2.0 + float2(t, t * 0.3));
            float n2 = nebula_fbm(uv * 3.0 - float2(t * 0.5, t * 0.7));
            float n3 = nebula_fbm(uv * 1.5 + float2(t * 0.2, -t * 0.4));

            float3 col = float3(0.02, 0.01, 0.04);
            col += float3(0.4, 0.1, 0.5) * n1 * 0.6;
            col += float3(0.1, 0.2, 0.6) * n2 * 0.5;
            col += float3(0.6, 0.15, 0.2) * n3 * 0.3;
            col *= 1.2;

            float stars = nebula_hash(floor(uv * 200.0));
            if (stars > 0.985) {
                col += float3(0.8) * (stars - 0.985) * 60.0;
            }
            return float4(col, 1.0);
        }
        """,

        "rain": """
        float rain_hash(float2 p) {
            return fract(sin(dot(p, float2(12.9898, 78.233))) * 43758.5453);
        }

        fragment float4 fragment_main(VertexOut in [[stage_in]],
                                       constant Uniforms &u [[buffer(0)]]) {
            float2 uv = in.uv;
            uv.x *= u.resolution.x / u.resolution.y;
            float t = u.time;

            float3 col = float3(0.03, 0.03, 0.06);

            for (int layer = 0; layer < 3; layer++) {
                float fl = float(layer);
                float scale = 15.0 + fl * 10.0;
                float speed = 1.5 + fl * 0.5;
                float2 st = uv * float2(scale, scale * 0.5);
                st.y += t * speed;

                float2 cell = floor(st);
                float2 f = fract(st);

                float h = rain_hash(cell);
                if (h > 0.7) {
                    float xOff = rain_hash(cell + 0.5) * 0.6 + 0.2;
                    float dx = abs(f.x - xOff);
                    float dropLen = 0.3 + h * 0.4;
                    float dy = f.y;

                    if (dx < 0.015 && dy < dropLen) {
                        float brightness = (1.0 - dy / dropLen);
                        brightness *= smoothstep(0.015, 0.005, dx);
                        float alpha = 0.3 / (fl + 1.0);
                        col += float3(0.4, 0.5, 0.7) * brightness * alpha;
                    }
                }
            }
            return float4(col, 1.0);
        }
        """
    ]
}
