// RUN: %clang_cc1 -triple dxil-pc-shadermodel6.1-pixel -finclude-default-header -emit-llvm -disable-llvm-passes -o - %s | FileCheck %s --check-prefix=DXIL
// RUN: %clang_cc1 -triple spirv-pc-vulkan1.3-pixel -finclude-default-header -emit-llvm -disable-llvm-passes -o - %s | FileCheck %s --check-prefix=SPIRV

// A pixel shader can declare up to two SV_Barycentrics inputs (semantic indices
// 0 and 1) when they differ in perspective interpolation mode.
float4 main(float3 persp : SV_Barycentrics0,
            noperspective sample float3 affine : SV_Barycentrics1) : SV_Target {
  return float4(persp + affine, 1);
}

// DXIL-LABEL: define void @main()
// DXIL: call <3 x float> @llvm.dx.load.input.v3f32(i32 0, i32 0, i8 0, i32 poison)
// DXIL: call <3 x float> @llvm.dx.load.input.v3f32(i32 1, i32 0, i8 0, i32 poison)
// DXIL-DAG: !{i32 0, !"SV_Barycentrics", i32 9, i32 28, ![[ZERO:[0-9]+]], i32 2, i32 1, i8 3, i32 -1, i8 -1, i8 0, i8 0, i32 0}
// DXIL-DAG: !{i32 1, !"SV_Barycentrics", i32 9, i32 28, ![[ONE:[0-9]+]], i32 7, i32 1, i8 3, i32 -1, i8 -1, i8 0, i8 0, i32 0}
// DXIL-DAG: ![[ZERO]] = !{i32 0}
// DXIL-DAG: ![[ONE]] = !{i32 1}

// SPIRV-DAG: @SV_Barycentrics = external hidden thread_local addrspace(7) externally_initialized constant <3 x float>, !spirv.Decorations ![[PERSP:[0-9]+]]
// SPIRV-DAG: @SV_Barycentrics.1 = external hidden thread_local addrspace(7) externally_initialized constant <3 x float>, !spirv.Decorations ![[AFFINE:[0-9]+]]
// SPIRV-LABEL: define void @main()
// SPIRV: load <3 x float>, ptr addrspace(7) @SV_Barycentrics
// SPIRV: load <3 x float>, ptr addrspace(7) @SV_Barycentrics.1
// SPIRV-DAG: ![[PERSP]] = !{![[PERSP_BUILTIN:[0-9]+]]}
// SPIRV-DAG: ![[PERSP_BUILTIN]] = !{i32 11, i32 5286}
// SPIRV-DAG: ![[AFFINE]] = !{![[AFFINE_BUILTIN:[0-9]+]], ![[SAMPLE:[0-9]+]]}
// SPIRV-DAG: ![[AFFINE_BUILTIN]] = !{i32 11, i32 5287}
// SPIRV-DAG: ![[SAMPLE]] = !{i32 17}
