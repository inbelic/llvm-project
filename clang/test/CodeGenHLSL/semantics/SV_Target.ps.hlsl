// RUN: %clang_cc1 -triple spirv-pc-vulkan1.3-library -x hlsl -emit-llvm -finclude-default-header -disable-llvm-passes -o - %s | FileCheck %s --check-prefix=CHECK-SPIRV
// RUN: %clang_cc1 -triple dxil-pc-shadermodel6.3-library -x hlsl -emit-llvm -finclude-default-header -disable-llvm-passes -o - %s | FileCheck %s --check-prefix=CHECK-DXIL

// CHECK-SPIRV-DAG: @SV_Target0 = external hidden thread_local addrspace(8) global <4 x float>, !spirv.Decorations ![[#MD_2:]]
// CHECK-SPIRV-DAG: @SV_Target1 = external hidden thread_local addrspace(8) global <4 x i32>, !spirv.Decorations ![[#MD_INT:]]
// CHECK-SPIRV-DAG: @SV_Target2 = external hidden thread_local addrspace(8) global i32, !spirv.Decorations ![[#MD_UINT:]]

// CHECK-SPIRV-LABEL: define void @main() {{.*}} {
// CHECK-DXIL-LABEL: define void @main() {{.*}} {
[shader("pixel")]
float4 main(float4 p : SV_Position) : SV_Target {
  // CHECK-SPIRV: %[[RESULT:.*]] = call spir_func <4 x float> @_Z4mainDv4_f(<4 x float> %{{.*}})
  // CHECK-SPIRV:                 store <4 x float> %[[RESULT]], ptr addrspace(8) @SV_Target0, align 4

  // CHECK-DXIL: %[[INPUT:.*]] = call <4 x float> @llvm.dx.load.input.v4f32(i32 0, i32 0, i8 0, i32 poison)
  // CHECK-DXIL: %[[RESULT:.*]] = call <4 x float> @_Z4mainDv4_f(<4 x float> %[[INPUT]])
  // CHECK-DXIL:                 call void @llvm.dx.store.output.v4f32(i32 0, i32 0, i8 0, <4 x float> %[[RESULT]])
  return p;
}

struct IntTargets {
  int4 s : SV_Target1;
  uint u : SV_Target2;
};

// CHECK-SPIRV-LABEL: define void @int_targets() {{.*}} {
// CHECK-DXIL-LABEL: define void @int_targets() {{.*}} {
[shader("pixel")]
IntTargets int_targets() {
  // CHECK-SPIRV: store <4 x i32> %{{.*}}, ptr addrspace(8) @SV_Target1, align 4
  // CHECK-SPIRV: store i32 %{{.*}}, ptr addrspace(8) @SV_Target2, align 4

  // CHECK-DXIL: call void @llvm.dx.store.output.v4i32(i32 0, i32 0, i8 0, <4 x i32> %{{.*}})
  // CHECK-DXIL: call void @llvm.dx.store.output.i32(i32 1, i32 0, i8 0, i32 %{{.*}})
  return (IntTargets)0;
}

#ifndef __spirv__
// CHECK-DXIL-LABEL: define void @bool_target() {{.*}} {
[shader("pixel")]
bool2 bool_target() : SV_Target0 {
  // CHECK-DXIL: %[[ZEXT:.*]] = zext <2 x i1> %{{.*}} to <2 x i32>
  // CHECK-DXIL: call void @llvm.dx.store.output.v2i32(i32 0, i32 0, i8 0, <2 x i32> %[[ZEXT]])
  return true;
}

// CHECK-DXIL-LABEL: define void @matrix_target() {{.*}} {
[shader("pixel")]
float4x1 matrix_target() : SV_Target1 {
  // CHECK-DXIL: call void @llvm.dx.store.output.v4f32(i32 0, i32 0, i8 0, <4 x float> %{{.*}})
  return 0;
}
#endif

// CHECK-DXIL-DAG: !{i32 0, !"SV_Target", i32 4, i32 16, !{{[0-9]+}}, i32 0, i32 1, i8 4, i32 1, i8 0,
// CHECK-DXIL-DAG: !{i32 1, !"SV_Target", i32 5, i32 16, !{{[0-9]+}}, i32 0, i32 1, i8 1, i32 2, i8 0,
// CHECK-DXIL-DAG: !{i32 0, !"SV_Target", i32 5, i32 16, !{{[0-9]+}}, i32 0, i32 1, i8 2, i32 0, i8 0,

// CHECK-SPIRV-DAG: ![[#MD_2]] = !{![[#MD_3:]]}
// CHECK-SPIRV-DAG: ![[#MD_3]] = !{i32 30, i32 0}
// CHECK-SPIRV-DAG: ![[#MD_INT]] = !{![[#MD_INT_LOC:]]}
// CHECK-SPIRV-DAG: ![[#MD_INT_LOC]] = !{i32 30, i32 1}
// CHECK-SPIRV-DAG: ![[#MD_UINT]] = !{![[#MD_UINT_LOC:]]}
// CHECK-SPIRV-DAG: ![[#MD_UINT_LOC]] = !{i32 30, i32 2}
//                                           |       `-> Location index
//                                           `-> SPIR-V decoration 'Location'
