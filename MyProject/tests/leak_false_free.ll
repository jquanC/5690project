; ModuleID = '../tests/leak_false_free.c'
source_filename = "../tests/leak_false_free.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main() #0 !dbg !13 {
entry:
  %retval = alloca i32, align 4
  %p = alloca ptr, align 8
  %q = alloca ptr, align 8
  %a = alloca i32, align 4
  store i32 0, ptr %retval, align 4
  call void @llvm.dbg.declare(metadata ptr %p, metadata !17, metadata !DIExpression()), !dbg !18
  %call = call noalias ptr @malloc(i64 noundef 4) #4, !dbg !19
  store ptr %call, ptr %p, align 8, !dbg !18
  call void @llvm.dbg.declare(metadata ptr %q, metadata !20, metadata !DIExpression()), !dbg !21
  %call1 = call noalias ptr @malloc(i64 noundef 4) #4, !dbg !22
  store ptr %call1, ptr %q, align 8, !dbg !21
  %0 = load ptr, ptr %p, align 8, !dbg !23
  call void @free(ptr noundef %0) #5, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %a, metadata !25, metadata !DIExpression()), !dbg !26
  store i32 0, ptr %a, align 4, !dbg !26
  %1 = load i32, ptr %a, align 4, !dbg !27
  %cmp = icmp sgt i32 %1, 0, !dbg !29
  br i1 %cmp, label %if.then, label %if.else, !dbg !30

if.then:                                          ; preds = %entry
  %2 = load ptr, ptr %q, align 8, !dbg !31
  call void @free(ptr noundef %2) #5, !dbg !33
  br label %if.end, !dbg !34

if.else:                                          ; preds = %entry
  br label %if.end

if.end:                                           ; preds = %if.else, %if.then
  ret i32 0, !dbg !35
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare void @llvm.dbg.declare(metadata, metadata, metadata) #1

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #2

; Function Attrs: nounwind
declare void @free(ptr noundef) #3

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
!1 = !DIFile(filename: "../tests/leak_false_free.c", directory: "/home/lacie/project/5690Project/project/MyProject/build", checksumkind: CSK_MD5, checksum: "c3b76799c552148c53da91ae71c95f70")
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
!13 = distinct !DISubprogram(name: "main", scope: !1, file: !1, line: 4, type: !14, scopeLine: 4, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !16)
!14 = !DISubroutineType(types: !15)
!15 = !{!4}
!16 = !{}
!17 = !DILocalVariable(name: "p", scope: !13, file: !1, line: 6, type: !3)
!18 = !DILocation(line: 6, column: 10, scope: !13)
!19 = !DILocation(line: 6, column: 20, scope: !13)
!20 = !DILocalVariable(name: "q", scope: !13, file: !1, line: 7, type: !3)
!21 = !DILocation(line: 7, column: 10, scope: !13)
!22 = !DILocation(line: 7, column: 20, scope: !13)
!23 = !DILocation(line: 8, column: 10, scope: !13)
!24 = !DILocation(line: 8, column: 5, scope: !13)
!25 = !DILocalVariable(name: "a", scope: !13, file: !1, line: 9, type: !4)
!26 = !DILocation(line: 9, column: 9, scope: !13)
!27 = !DILocation(line: 10, column: 9, scope: !28)
!28 = distinct !DILexicalBlock(scope: !13, file: !1, line: 10, column: 9)
!29 = !DILocation(line: 10, column: 11, scope: !28)
!30 = !DILocation(line: 10, column: 9, scope: !13)
!31 = !DILocation(line: 12, column: 14, scope: !32)
!32 = distinct !DILexicalBlock(scope: !28, file: !1, line: 10, column: 16)
!33 = !DILocation(line: 12, column: 9, scope: !32)
!34 = !DILocation(line: 13, column: 5, scope: !32)
!35 = !DILocation(line: 18, column: 5, scope: !13)
