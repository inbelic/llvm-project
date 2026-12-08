// RUN: %clang_cc1 -fnative-half-type -fnative-int16-type -triple dxil-pc-shadermodel6.3-library -finclude-default-header -x hlsl -verify=expected,dxil -o - %s
// RUN: %clang_cc1 -fnative-half-type -fnative-int16-type -triple spirv-pc-vulkan1.3-library -finclude-default-header -x hlsl -verify=expected,spirv -o - %s

// SV_VertexID accepts 16- and 32-bit unsigned scalars (plus single-element
// vector, array, and matrix shapes on DXIL).

[shader("vertex")]
float bad_type_float(float id : SV_VertexID) : A {
// expected-error@-1 {{semantic 'SV_VertexID' must be a scalar of 16 or 32 bit unsigned integer type (was 'float')}}
  return id;
}

[shader("vertex")]
uint3 bad_type_vector(uint3 id : SV_VertexID) : A {
// expected-error@-1 {{semantic 'SV_VertexID' must be a scalar of 16 or 32 bit unsigned integer type (was 'uint3' (aka 'vector<uint, 3>'))}}
  return id;
}

[shader("vertex")]
uint bad_type_size(uint64_t id : SV_VertexID) : A {
// expected-error@-1 {{semantic 'SV_VertexID' must be a scalar of 16 or 32 bit unsigned integer type (was 'uint64_t' (aka 'unsigned long'))}}
  return (uint)id;
}

[shader("vertex")]
float bad_type_bool(bool id : SV_VertexID) : A {
// expected-error@-1 {{semantic 'SV_VertexID' must be a scalar of 16 or 32 bit unsigned integer type (was 'bool')}}
  return id;
}

[shader("vertex")]
int bad_type_signed(int id : SV_VertexID) : A {
// expected-error@-1 {{semantic 'SV_VertexID' must be a scalar of 16 or 32 bit unsigned integer type (was 'int')}}
  return id;
}

[shader("vertex")]
int16_t bad_type_signed16(int16_t id : SV_VertexID) : A {
// expected-error@-1 {{semantic 'SV_VertexID' must be a scalar of 16 or 32 bit unsigned integer type (was 'int16_t' (aka 'short'))}}
  return id;
}

[shader("vertex")]
uint32_t ok_unsigned(uint32_t id : SV_VertexID) : A {
  return id;
}

[shader("vertex")]
uint16_t ok_16bit(uint16_t id : SV_VertexID) : A {
  return id;
}

[shader("vertex")]
uint ok_vector_one(uint1 id : SV_VertexID) : A {
// spirv-error@-1 {{semantic 'SV_VertexID' must be a scalar of 16 or 32 bit unsigned integer type (was 'uint1' (aka 'vector<uint, 1>'))}}
  return id.x;
}

[shader("vertex")]
uint ok_array_one(uint id[1] : SV_VertexID) : A {
// spirv-error@-1 {{semantic 'SV_VertexID' must be a scalar of 16 or 32 bit unsigned integer type (was 'uint[1]' (aka 'unsigned int[1]'))}}
  return id[0];
}

[shader("vertex")]
uint ok_matrix_one(uint1x1 id : SV_VertexID) : A {
// spirv-error@-1 {{semantic 'SV_VertexID' must be a scalar of 16 or 32 bit unsigned integer type (was 'uint1x1' (aka 'matrix<uint, 1, 1>'))}}
  return 0;
}
