; ModuleID = '../tests/leak_false_positive.ll'
source_filename = "../tests/leak_false_positive.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local void @run_check(i32 noundef %flag) #0 !dbg !13 {
entry:
  call void @llvm.dbg.value(metadata i32 %flag, metadata !17, metadata !DIExpression()), !dbg !18
  %call = call noalias ptr @malloc(i64 noundef 4) #4, !dbg !19
  call void @llvm.dbg.value(metadata ptr %call, metadata !20, metadata !DIExpression()), !dbg !18
  %cmp = icmp sgt i32 %flag, 10, !dbg !21
  br i1 %cmp, label %if.then, label %if.end3, !dbg !23

if.then:                                          ; preds = %entry
  %cmp1 = icmp slt i32 %flag, 5, !dbg !24
  br i1 %cmp1, label %if.then2, label %if.end, !dbg !27

if.then2:                                         ; preds = %if.then
  br label %return, !dbg !28

if.end:                                           ; preds = %if.then
  br label %if.end3, !dbg !30

if.end3:                                          ; preds = %if.end, %entry
  call void @free(ptr noundef %call) #5, !dbg !31
  br label %return, !dbg !32

return:                                           ; preds = %if.end3, %if.then2
  ret void, !dbg !32
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare void @llvm.dbg.declare(metadata, metadata, metadata) #1

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #2

; Function Attrs: nounwind
declare void @free(ptr noundef) #3

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !33 {
entry:
  %input = alloca i32, align 4
  call void @llvm.dbg.declare(metadata ptr %input, metadata !36, metadata !DIExpression()), !dbg !38
  store volatile i32 20, ptr %input, align 4, !dbg !38
  %0 = load volatile i32, ptr %input, align 4, !dbg !39
  call void @run_check(i32 noundef %0), !dbg !40
  ret i32 0, !dbg !41
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare void @llvm.dbg.value(metadata, metadata, metadata) #1

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind speculatable willreturn memory(none) }
attributes #2 = { nounwind allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nounwind allocsize(0) }
attributes #5 = { nounwind }

!llvm.dbg.cu = !{!0}
!llvm.module.flags = !{!5, !6, !7, !8, !9, !10, !11}
!llvm.ident = !{!12}

!0 = distinct !DICompileUnit(language: DW_LANG_C11, file: !1, producer: "clang version 16.0.4 (https://github.com/bjjwwang/LLVM-compile 2259018fffaba36b5e50dce52fb5aa97b417ce4f)", isOptimized: false, runtimeVersion: 0, emissionKind: FullDebug, retainedTypes: !2, splitDebugInlining: false, nameTableKind: None)
!1 = !DIFile(filename: "../tests/leak_false_positive.c", directory: "/home/lacie/project/5690Project/project/MyProject/build", checksumkind: CSK_MD5, checksum: "4511c2a4a99969b99f7902faec88c431")
!2 = !{!3}
!3 = !DIDerivedType(tag: DW_TAG_pointer_type, baseType: !4, size: 64)
!4 = !DIBasicType(name: "int", size: 32, encoding: DW_ATE_signed)
!5 = !{i32 7, !"Dwarf Version", i32 5}
!6 = !{i32 2, !"Debug Info Version", i32 3}
!7 = !{i32 1, !"wchar_size", i32 4}
!8 = !{i32 8, !"PIC Level", i32 2}
!9 = !{i32 7, !"PIE Level", i32 2}
!10 = !{i32 7, !"uwtable", i32 2}
!11 = !{i32 7, !"frame-pointer", i32 2}
!12 = !{!"clang version 16.0.4 (https://github.com/bjjwwang/LLVM-compile 2259018fffaba36b5e50dce52fb5aa97b417ce4f)"}
!13 = distinct !DISubprogram(name: "run_check", scope: !1, file: !1, line: 4, type: !14, scopeLine: 4, flags: DIFlagPrototyped, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !16)
!14 = !DISubroutineType(types: !15)
!15 = !{null, !4}
!16 = !{}
!17 = !DILocalVariable(name: "flag", arg: 1, scope: !13, file: !1, line: 4, type: !4)
!18 = !DILocation(line: 0, scope: !13)
!19 = !DILocation(line: 6, column: 23, scope: !13)
!20 = !DILocalVariable(name: "data", scope: !13, file: !1, line: 6, type: !3)
!21 = !DILocation(line: 9, column: 14, scope: !22)
!22 = distinct !DILexicalBlock(scope: !13, file: !1, line: 9, column: 9)
!23 = !DILocation(line: 9, column: 9, scope: !13)
!24 = !DILocation(line: 12, column: 18, scope: !25)
!25 = distinct !DILexicalBlock(scope: !26, file: !1, line: 12, column: 13)
!26 = distinct !DILexicalBlock(scope: !22, file: !1, line: 9, column: 20)
!27 = !DILocation(line: 12, column: 13, scope: !26)
!28 = !DILocation(line: 16, column: 13, scope: !29)
!29 = distinct !DILexicalBlock(scope: !25, file: !1, line: 12, column: 23)
!30 = !DILocation(line: 18, column: 5, scope: !26)
!31 = !DILocation(line: 21, column: 5, scope: !13)
!32 = !DILocation(line: 22, column: 1, scope: !13)
!33 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 24, type: !34, scopeLine: 24, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !16)
!34 = !DISubroutineType(types: !35)
!35 = !{!4}
!36 = !DILocalVariable(name: "input", scope: !33, file: !1, line: 25, type: !37)
!37 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !4)
!38 = !DILocation(line: 25, column: 18, scope: !33)
!39 = !DILocation(line: 26, column: 15, scope: !33)
!40 = !DILocation(line: 26, column: 5, scope: !33)
!41 = !DILocation(line: 27, column: 5, scope: !33)
