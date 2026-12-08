; RUN: opt -disable-output -passes=print-dx-shader-flags %s 2>&1 | FileCheck %s

; Unallocated (NotPacked) elements do not occupy signature registers, so only
; the instructions that read them contribute type requirements, as in DXC. A
; 16-bit SV_StencilRef written with a 16-bit storeOutput would require
; low-precision support, while an unused 16-bit SV_StencilRef or SV_Barycentrics
; has no access instruction and does not. Allocated 16-bit signature elements
; still require low-precision support, including when they share a signature
; with an unallocated 16-bit element.

target triple = "dxil-pc-shadermodel6.2-library"

; CHECK: ; Shader Flags Value: 0x00400820
; CHECK: Function stencil_ref : 0x00000800
; CHECK: Function barycentrics : 0x00400000
; CHECK: Function arbitrary : 0x00000020
; CHECK: Function stencil_ref_and_arbitrary : 0x00000820
define void @stencil_ref() #0 {
entry:
  ret void
}
define void @barycentrics() #0 {
entry:
  ret void
}
define void @arbitrary() #0 {
entry:
  ret void
}
define void @stencil_ref_and_arbitrary() #0 {
entry:
  ret void
}
attributes #0 = { "hlsl.shader"="pixel" }

!dx.semantic.signatures = !{!0, !4, !7, !10}
!0 = !{ptr @stencil_ref, null, !1}
!1 = !{!2}
!2 = !{i32 0, !"SV_StencilRef", i32 3, i32 20, !3, i32 0, i32 1, i8 1, i32 -1, i8 -1, i8 0, i8 0, i32 0}
!3 = !{i32 0}
!4 = !{ptr @barycentrics, !5, null}
!5 = !{!6}
!6 = !{i32 0, !"SV_Barycentrics", i32 8, i32 28, !3, i32 2, i32 1, i8 3, i32 -1, i8 -1, i8 0, i8 0, i32 0}
!7 = !{ptr @arbitrary, !8, null}
!8 = !{!9}
!9 = !{i32 0, !"A", i32 3, i32 0, !3, i32 1, i32 1, i8 1, i32 0, i8 0, i8 0, i8 0, i32 0}
!10 = !{ptr @stencil_ref_and_arbitrary, !8, !1}
