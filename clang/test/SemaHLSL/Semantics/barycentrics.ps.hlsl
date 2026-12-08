// RUN: %clang_cc1 -triple dxil-pc-shadermodel6.2-library -fnative-half-type -fnative-int16-type -finclude-default-header -fsyntax-only -verify=expected,dxil %s
// RUN: %clang_cc1 -triple spirv-pc-vulkan1.3-library -DSPIRV -fnative-half-type -fnative-int16-type -finclude-default-header -fsyntax-only -verify=expected,spirv %s

// Type, index and interpolation checks for SV_Barycentrics. These are
// independent of the shader stage and IO direction, which are covered by
// barycentrics.stages.hlsl.

[shader("pixel")]
float4 valid(float3 p : SV_Barycentrics0) : SV_Target {
  return float4(p, 1);
}
[shader("pixel")]
void affine(noperspective float3 p : sv_barycentrics) {}
[shader("pixel")]
void centroid_input(centroid float3 p : SV_Barycentrics) {}
[shader("pixel")]
void sample_input(sample noperspective float3 p : SV_Barycentrics) {}
[shader("pixel")]
void half_vector(half3 b : SV_Barycentrics) {}
[shader("pixel")]
void index_one(float3 b : SV_Barycentrics1) {}
[shader("pixel")]
void both_perspectives(float3 p : SV_Barycentrics0,
                       noperspective float3 q : SV_Barycentrics1) {}
[shader("pixel")]
void both_perspectives_reversed(noperspective sample float3 p : SV_Barycentrics0,
                                centroid float3 q : SV_Barycentrics1) {}

[shader("pixel")]
void shape_array_one(float3 b[1] : SV_Barycentrics) {}
// spirv-error@-1 {{semantic 'SV_Barycentrics' must be a vector of 3 components of 16 or 32 bit floating-point type}}
[shader("pixel")]
void shape_matrix(float3x1 b : SV_Barycentrics) {}
// spirv-error@-1 {{semantic 'SV_Barycentrics' must be a vector of 3 components of 16 or 32 bit floating-point type}}

[shader("pixel")]
void scalar(float b : SV_Barycentrics) {}
// expected-error@-1 {{semantic 'SV_Barycentrics' must be a vector of 3 components of 16 or 32 bit floating-point type}}
[shader("pixel")]
void short_vector(float2 b : SV_Barycentrics) {}
// expected-error@-1 {{semantic 'SV_Barycentrics' must be a vector of 3 components of 16 or 32 bit floating-point type}}
[shader("pixel")]
void long_vector(float4 b : SV_Barycentrics) {}
// expected-error@-1 {{semantic 'SV_Barycentrics' must be a vector of 3 components of 16 or 32 bit floating-point type}}
[shader("pixel")]
void double_vector(double3 b : SV_Barycentrics) {}
// expected-error@-1 {{semantic 'SV_Barycentrics' must be a vector of 3 components of 16 or 32 bit floating-point type}}
[shader("pixel")]
void integer_vector(uint3 b : SV_Barycentrics) {}
// expected-error@-1 {{semantic 'SV_Barycentrics' must be a vector of 3 components of 16 or 32 bit floating-point type}}
[shader("pixel")]
void matrix(float1x3 b : SV_Barycentrics) {}
// expected-error@-1 {{semantic 'SV_Barycentrics' must be a vector of 3 components of 16 or 32 bit floating-point type}}
// expected-error@-2 {{semantic 'SV_Barycentrics' can have at most 1 row (was 3)}}
[shader("pixel")]
void array(float3 b[2] : SV_Barycentrics) {}
// expected-error@-1 {{semantic 'SV_Barycentrics' must be a vector of 3 components of 16 or 32 bit floating-point type}}
// expected-error@-2 {{semantic 'SV_Barycentrics' can have at most 1 row (was 2)}}

[shader("pixel")]
void bad_index_two(float3 b : SV_Barycentrics2) {}
// expected-error@-1 {{semantic 'SV_Barycentrics' index 2 exceeds the maximum supported index 1}}

[shader("pixel")]
void duplicate_perspective(float3 p : SV_Barycentrics0, // expected-note {{previous use is here}}
                           centroid float3 q : SV_Barycentrics1) {}
// expected-error@-1 {{cannot have more than one perspective-correct 'SV_Barycentrics' input}}

[shader("pixel")]
void duplicate_noperspective(noperspective float3 p : SV_Barycentrics0, // expected-note {{previous use is here}}
                             noperspective sample float3 q : SV_Barycentrics1) {}
// expected-error@-1 {{cannot have more than one 'noperspective' 'SV_Barycentrics' input}}

struct TwoPerspective {
  linear float3 p : SV_Barycentrics0; // expected-note {{previous use is here}}
  centroid float3 q : SV_Barycentrics1;
  // expected-error@-1 {{cannot have more than one perspective-correct 'SV_Barycentrics' input}}
};
[shader("pixel")]
void duplicate_inherited_noperspective(noperspective TwoPerspective i) {}

[shader("pixel")]
void flat(nointerpolation float3 b : SV_Barycentrics) {} // expected-note {{conflicting attribute is here}}
// expected-error@-1 {{'nointerpolation' cannot be used on SV_Barycentrics}}

[shader("pixel")]
void same_index(float3 p : SV_Barycentrics, // expected-note {{previous use is here}}
                noperspective float3 q : SV_Barycentrics0) {} // expected-note {{'q' declared here}}
// expected-error@-1 {{semantic index overlap SV_Barycentrics0}}

struct Input {
  float3 b : SV_Barycentrics; // expected-note {{conflicting attribute is here}}
};
[shader("pixel")]
void inherited_flat(nointerpolation Input i) {}
// expected-error@-1 {{'nointerpolation' cannot be used on SV_Barycentrics}}

struct AffineInput {
  noperspective float3 b : SV_Barycentrics;
};
[shader("pixel")]
void inherited_affine(noperspective Input i) {}
[shader("pixel")]
void field_override(linear AffineInput i) {}

#ifdef SPIRV
[shader("pixel")]
float4 explicit_location(float3 b : SV_Barycentrics,
                         [[vk::location(3)]] float x : VALUE) : SV_Target {
  return float4(b, x);
}
#endif
