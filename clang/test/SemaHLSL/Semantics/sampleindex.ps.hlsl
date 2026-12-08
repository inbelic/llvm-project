// RUN: %clang_cc1 -triple dxil-pc-shadermodel6.2-library -fnative-half-type -fnative-int16-type -finclude-default-header -fsyntax-only -verify=expected,dxil %s
// RUN: %clang_cc1 -triple spirv-pc-vulkan1.3-library -fnative-half-type -fnative-int16-type -finclude-default-header -fsyntax-only -verify=expected,spirv %s

// Type, index and interpolation checks for SV_SampleIndex. These are
// independent of the shader stage and IO direction, which are covered by
// sampleindex.stages.hlsl.

[shader("pixel")]
void valid_uint(uint s : SV_SampleIndex) {}
[shader("pixel")]
void valid_index0(uint s : sv_sampleindex0) {}
[shader("pixel")]
void valid_flat(nointerpolation uint s : SV_SampleIndex) {}

// DXIL requires a 32-bit unsigned scalar. SPIR-V converts 16-bit unsigned
// integers from the 32-bit built-in.
[shader("pixel")]
void uint16(uint16_t s : SV_SampleIndex) {}
// dxil-error@-1 {{semantic 'SV_SampleIndex' must be a scalar of 32 bit unsigned integer type (was 'uint16_t' (aka 'unsigned short'))}}
[shader("pixel")]
void bad_int(int s : SV_SampleIndex) {}
// dxil-error@-1 {{semantic 'SV_SampleIndex' must be a scalar of 32 bit unsigned integer type (was 'int')}}
// spirv-error@-2 {{semantic 'SV_SampleIndex' must be a scalar of 16 or 32 bit unsigned integer type (was 'int')}}
[shader("pixel")]
void bad_int16(int16_t s : SV_SampleIndex) {}
// dxil-error@-1 {{semantic 'SV_SampleIndex' must be a scalar of 32 bit unsigned integer type (was 'int16_t' (aka 'short'))}}
// spirv-error@-2 {{semantic 'SV_SampleIndex' must be a scalar of 16 or 32 bit unsigned integer type (was 'int16_t' (aka 'short'))}}

struct Input {
  uint s : SV_SampleIndex;
};
[shader("pixel")]
void valid_struct(Input i) {}

[shader("pixel")]
void bad_float(float s : SV_SampleIndex) {}
// dxil-error@-1 {{semantic 'SV_SampleIndex' must be a scalar of 32 bit unsigned integer type (was 'float')}}
// spirv-error@-2 {{semantic 'SV_SampleIndex' must be a scalar of 16 or 32 bit unsigned integer type (was 'float')}}
[shader("pixel")]
void bad_bool(bool s : SV_SampleIndex) {}
// dxil-error@-1 {{semantic 'SV_SampleIndex' must be a scalar of 32 bit unsigned integer type (was 'bool')}}
// spirv-error@-2 {{semantic 'SV_SampleIndex' must be a scalar of 16 or 32 bit unsigned integer type (was 'bool')}}
[shader("pixel")]
void bad_int64(uint64_t s : SV_SampleIndex) {}
// dxil-error@-1 {{semantic 'SV_SampleIndex' must be a scalar of 32 bit unsigned integer type (was 'uint64_t' (aka 'unsigned long'))}}
// spirv-error@-2 {{semantic 'SV_SampleIndex' must be a scalar of 16 or 32 bit unsigned integer type (was 'uint64_t' (aka 'unsigned long'))}}
[shader("pixel")]
void bad_vector(uint1 s : SV_SampleIndex) {}
// dxil-error@-1 {{semantic 'SV_SampleIndex' must be a scalar of 32 bit unsigned integer type (was 'uint1' (aka 'vector<uint, 1>'))}}
// spirv-error@-2 {{semantic 'SV_SampleIndex' must be a scalar of 16 or 32 bit unsigned integer type (was 'uint1' (aka 'vector<uint, 1>'))}}
[shader("pixel")]
void bad_array(uint s[1] : SV_SampleIndex) {}
// dxil-error@-1 {{semantic 'SV_SampleIndex' must be a scalar of 32 bit unsigned integer type (was 'uint[1]'}}
// spirv-error@-2 {{semantic 'SV_SampleIndex' must be a scalar of 16 or 32 bit unsigned integer type (was 'uint[1]'}}
[shader("pixel")]
void bad_matrix(uint1x1 s : SV_SampleIndex) {}
// dxil-error@-1 {{semantic 'SV_SampleIndex' must be a scalar of 32 bit unsigned integer type (was 'uint1x1' (aka 'matrix<uint, 1, 1>'))}}
// spirv-error@-2 {{semantic 'SV_SampleIndex' must be a scalar of 16 or 32 bit unsigned integer type (was 'uint1x1' (aka 'matrix<uint, 1, 1>'))}}

[shader("pixel")]
void bad_index(uint s : SV_SampleIndex1) {}
// expected-error@-1 {{semantic 'SV_SampleIndex' does not allow indexing}}

[shader("pixel")]
void same_index(uint s : SV_SampleIndex, // expected-note {{previous use is here}}
                uint t : SV_SampleIndex0) {} // expected-note {{'t' declared here}}
// expected-error@-1 {{semantic index overlap SV_SampleIndex0}}

// Integer inputs can only use nointerpolation.
[shader("pixel")]
void bad_interpolation(sample uint s : SV_SampleIndex) {}
// expected-error@-1 {{interpolation modifiers other than 'nointerpolation' cannot be used with type 'uint' (aka 'unsigned int')}}
