// RUN: %clang_cc1 -triple dxil-pc-shadermodel6.3-library -fnative-half-type -finclude-default-header -x hlsl -fsyntax-only -verify=expected,dxil %s
// RUN: %clang_cc1 -triple spirv-pc-vulkan1.3-library -fnative-half-type -finclude-default-header -x hlsl -fsyntax-only -verify=expected,spirv %s

// Invalid types of SV_Target: each render target must be a scalar or vector of
// up to four 16- or 32-bit numeric components (or bool on DXIL), multi-row
// matrices are disallowed, and an array must not overlap another SV_Target. The
// valid cases are covered by target.types.hlsl.

[shader("pixel")]
bool4 boolean() : SV_Target { return 0; }
// spirv-error@-1 {{semantic 'SV_Target' must be a scalar or vector of up to 4 components of 16 or 32 bit numeric type (was 'bool4' (aka 'vector<bool, 4>'))}}

[shader("pixel")]
float4x1 single_row_col_major() : SV_Target { return 0; }
// spirv-error@-1 {{semantic 'SV_Target' must be a scalar or vector of up to 4 components of 16 or 32 bit numeric type (was 'float4x1' (aka 'matrix<float, 4, 1>'))}}

[shader("pixel")]
row_major float1x4 single_row_row_major() : SV_Target { return 0; }
// spirv-error@-1 {{semantic 'SV_Target' must be a scalar or vector of up to 4 components of 16 or 32 bit numeric type (was 'float1x4 __attribute__((row_major))')}}

[shader("pixel")]
float2x4 matrix() : SV_Target { return 0; }
// dxil-error@-1 {{semantic 'SV_Target' can have at most 1 row (was 4)}}
// spirv-error@-2 {{semantic 'SV_Target' must be a scalar or vector of up to 4 components of 16 or 32 bit numeric type (was 'float2x4' (aka 'matrix<float, 2, 4>'))}}

[shader("pixel")]
float1x4 col_major_four_rows() : SV_Target { return 0; }
// dxil-error@-1 {{semantic 'SV_Target' can have at most 1 row (was 4)}}
// spirv-error@-2 {{semantic 'SV_Target' must be a scalar or vector of up to 4 components of 16 or 32 bit numeric type (was 'float1x4' (aka 'matrix<float, 1, 4>'))}}

[shader("pixel")]
row_major float4x1 row_major_four_rows() : SV_Target { return 0; }
// dxil-error@-1 {{semantic 'SV_Target' can have at most 1 row (was 4)}}
// spirv-error@-2 {{semantic 'SV_Target' must be a scalar or vector of up to 4 components of 16 or 32 bit numeric type (was 'float4x1 __attribute__((row_major))')}}

[shader("pixel")]
double4 float64() : SV_Target { return 0; }
// dxil-error@-1 {{semantic 'SV_Target' must be a scalar or vector of up to 4 components of 16 or 32 bit numeric or bool type (was 'double4' (aka 'vector<double, 4>'))}}
// spirv-error@-2 {{semantic 'SV_Target' must be a scalar or vector of up to 4 components of 16 or 32 bit numeric type (was 'double4' (aka 'vector<double, 4>'))}}

[shader("pixel")]
uint64_t int64() : SV_Target { return 0; }
// dxil-error@-1 {{semantic 'SV_Target' must be a scalar or vector of up to 4 components of 16 or 32 bit numeric or bool type (was 'uint64_t' (aka 'unsigned long'))}}
// spirv-error@-2 {{semantic 'SV_Target' must be a scalar or vector of up to 4 components of 16 or 32 bit numeric type (was 'uint64_t' (aka 'unsigned long'))}}

[shader("pixel")]
vector<float, 5> too_wide() : SV_Target { return 0; }
// dxil-error@-1 {{semantic 'SV_Target' must be a scalar or vector of up to 4 components of 16 or 32 bit numeric or bool type (was 'vector<float, 5>' (vector of 5 'float' values))}}
// spirv-error@-2 {{semantic 'SV_Target' must be a scalar or vector of up to 4 components of 16 or 32 bit numeric type (was 'vector<float, 5>' (vector of 5 'float' values))}}

// An array uses the render targets of all its elements, so they must not
// overlap with another SV_Target.
struct Overlap {
  float4 Layers[2] : SV_Target0;
// expected-note@-1 {{previous use is here}}
  float4 Color : SV_Target1;
// expected-error@-1 {{semantic index overlap SV_Target1}}
// expected-note@-2 {{'Color' used here}}
};

[shader("pixel")]
Overlap overlap() { return (Overlap)0; }
