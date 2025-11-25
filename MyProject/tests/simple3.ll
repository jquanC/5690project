; ModuleID = '../tests/deep.ll'
source_filename = "../tests/deep_constraint_test.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local void @math_pure_path_test() #0 !dbg !13 {
entry:
  %start = alloca i32, align 4
  call void @llvm.dbg.declare(metadata ptr %start, metadata !17, metadata !DIExpression()), !dbg !19
  store volatile i32 100, ptr %start, align 4, !dbg !19
  %0 = load volatile i32, ptr %start, align 4, !dbg !20
  call void @llvm.dbg.value(metadata i32 %0, metadata !21, metadata !DIExpression()), !dbg !22
  %1 = load volatile i32, ptr %start, align 4, !dbg !23
  %div = sdiv i32 %1, 2, !dbg !24
  call void @llvm.dbg.value(metadata i32 %div, metadata !25, metadata !DIExpression()), !dbg !22
  call void @llvm.dbg.value(metadata i32 0, metadata !26, metadata !DIExpression()), !dbg !22
  call void @llvm.dbg.value(metadata i32 0, metadata !27, metadata !DIExpression()), !dbg !22
  call void @llvm.dbg.value(metadata i32 0, metadata !28, metadata !DIExpression()), !dbg !22
  call void @llvm.dbg.value(metadata ptr null, metadata !29, metadata !DIExpression()), !dbg !22
  %cmp = icmp sgt i32 %0, %div, !dbg !30
  br i1 %cmp, label %if.then, label %if.else, !dbg !32

if.then:                                          ; preds = %entry
  %sub = sub nsw i32 %0, %div, !dbg !33
  call void @llvm.dbg.value(metadata i32 %sub, metadata !26, metadata !DIExpression()), !dbg !22
  br label %if.end, !dbg !35

if.else:                                          ; preds = %entry
  %add = add nsw i32 %0, %div, !dbg !36
  call void @llvm.dbg.value(metadata i32 %add, metadata !26, metadata !DIExpression()), !dbg !22
  br label %if.end

if.end:                                           ; preds = %if.else, %if.then
  %c.0 = phi i32 [ %sub, %if.then ], [ %add, %if.else ], !dbg !38
  call void @llvm.dbg.value(metadata i32 %c.0, metadata !26, metadata !DIExpression()), !dbg !22
  %cmp1 = icmp eq i32 %c.0, 50, !dbg !39
  br i1 %cmp1, label %if.then2, label %if.else3, !dbg !41

if.then2:                                         ; preds = %if.end
  %mul = mul nsw i32 %c.0, 2, !dbg !42
  call void @llvm.dbg.value(metadata i32 %mul, metadata !27, metadata !DIExpression()), !dbg !22
  br label %if.end4, !dbg !44

if.else3:                                         ; preds = %if.end
  call void @llvm.dbg.value(metadata i32 0, metadata !27, metadata !DIExpression()), !dbg !22
  br label %if.end4

if.end4:                                          ; preds = %if.else3, %if.then2
  %d.0 = phi i32 [ %mul, %if.then2 ], [ 0, %if.else3 ], !dbg !45
  call void @llvm.dbg.value(metadata i32 %d.0, metadata !27, metadata !DIExpression()), !dbg !22
  %cmp5 = icmp eq i32 %d.0, %0, !dbg !46
  br i1 %cmp5, label %if.then6, label %if.end7, !dbg !48

if.then6:                                         ; preds = %if.end4
  %call = call noalias ptr @malloc(i64 noundef 4) #4, !dbg !49
  call void @llvm.dbg.value(metadata ptr %call, metadata !29, metadata !DIExpression()), !dbg !22
  br label %if.end7, !dbg !51

if.end7:                                          ; preds = %if.then6, %if.end4
  %ptr.0 = phi ptr [ %call, %if.then6 ], [ null, %if.end4 ], !dbg !22
  call void @llvm.dbg.value(metadata ptr %ptr.0, metadata !29, metadata !DIExpression()), !dbg !22
  %cmp8 = icmp sgt i32 %0, 0, !dbg !52
  br i1 %cmp8, label %if.then9, label %if.end11, !dbg !54

if.then9:                                         ; preds = %if.end7
  %add10 = add nsw i32 %0, 10, !dbg !55
  call void @llvm.dbg.value(metadata i32 %add10, metadata !21, metadata !DIExpression()), !dbg !22
  br label %if.end11, !dbg !57

if.end11:                                         ; preds = %if.then9, %if.end7
  %a.0 = phi i32 [ %add10, %if.then9 ], [ %0, %if.end7 ], !dbg !22
  call void @llvm.dbg.value(metadata i32 %a.0, metadata !21, metadata !DIExpression()), !dbg !22
  %cmp12 = icmp slt i32 %d.0, %a.0, !dbg !58
  br i1 %cmp12, label %if.then13, label %if.else15, !dbg !60

if.then13:                                        ; preds = %if.end11
  %add14 = add nsw i32 %div, 60, !dbg !61
  call void @llvm.dbg.value(metadata i32 %add14, metadata !25, metadata !DIExpression()), !dbg !22
  br label %if.end16, !dbg !63

if.else15:                                        ; preds = %if.end11
  br label %if.end39, !dbg !64

if.end16:                                         ; preds = %if.then13
  %cmp17 = icmp eq i32 %a.0, %add14, !dbg !66
  br i1 %cmp17, label %if.then18, label %if.end20, !dbg !68

if.then18:                                        ; preds = %if.end16
  %add19 = add nsw i32 %c.0, 50, !dbg !69
  call void @llvm.dbg.value(metadata i32 %add19, metadata !26, metadata !DIExpression()), !dbg !22
  br label %if.end20, !dbg !71

if.end20:                                         ; preds = %if.then18, %if.end16
  %c.1 = phi i32 [ %add19, %if.then18 ], [ %c.0, %if.end16 ], !dbg !22
  call void @llvm.dbg.value(metadata i32 %c.1, metadata !26, metadata !DIExpression()), !dbg !22
  %cmp21 = icmp sge i32 %c.1, 100, !dbg !72
  br i1 %cmp21, label %if.then22, label %if.else25, !dbg !74

if.then22:                                        ; preds = %if.end20
  %add23 = add nsw i32 %a.0, %add14, !dbg !75
  %sub24 = sub nsw i32 %add23, %c.1, !dbg !77
  call void @llvm.dbg.value(metadata i32 %sub24, metadata !28, metadata !DIExpression()), !dbg !22
  br label %if.end26, !dbg !78

if.else25:                                        ; preds = %if.end20
  br label %if.end39, !dbg !79

if.end26:                                         ; preds = %if.then22
  %cmp27 = icmp sgt i32 %sub24, 100, !dbg !81
  br i1 %cmp27, label %if.then28, label %if.end30, !dbg !83

if.then28:                                        ; preds = %if.end26
  %div29 = sdiv i32 %sub24, 2, !dbg !84
  call void @llvm.dbg.value(metadata i32 %div29, metadata !28, metadata !DIExpression()), !dbg !22
  br label %if.end30, !dbg !86

if.end30:                                         ; preds = %if.then28, %if.end26
  %final_key.0 = phi i32 [ %div29, %if.then28 ], [ %sub24, %if.end26 ], !dbg !22
  call void @llvm.dbg.value(metadata i32 %final_key.0, metadata !28, metadata !DIExpression()), !dbg !22
  %rem = srem i32 %final_key.0, 2, !dbg !87
  %cmp31 = icmp eq i32 %rem, 0, !dbg !89
  br i1 %cmp31, label %if.then32, label %if.else34, !dbg !90

if.then32:                                        ; preds = %if.end30
  %add33 = add nsw i32 %final_key.0, 1, !dbg !91
  call void @llvm.dbg.value(metadata i32 %add33, metadata !28, metadata !DIExpression()), !dbg !22
  br label %if.end35, !dbg !93

if.else34:                                        ; preds = %if.end30
  br label %if.end39, !dbg !94

if.end35:                                         ; preds = %if.then32
  %cmp36 = icmp eq i32 %add33, 61, !dbg !96
  br i1 %cmp36, label %if.then37, label %if.else38, !dbg !98

if.then37:                                        ; preds = %if.end35
  call void @free(ptr noundef %ptr.0) #5, !dbg !99
  br label %if.end39, !dbg !101

if.else38:                                        ; preds = %if.end35
  call void @llvm.dbg.value(metadata i32 1, metadata !102, metadata !DIExpression()), !dbg !104
  br label %if.end39

if.end39:                                         ; preds = %if.else38, %if.then37, %if.else34, %if.else25, %if.else15
  ret void, !dbg !105
}

; Function Attrs: nocallback nofree nosync nounwind speculatable willreturn memory(none)
declare void @llvm.dbg.declare(metadata, metadata, metadata) #1

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #2

; Function Attrs: nounwind
declare void @free(ptr noundef) #3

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
!1 = !DIFile(filename: "../tests/deep_constraint_test.c", directory: "/home/lacie/project/5690Project/project/MyProject/build", checksumkind: CSK_MD5, checksum: "c736f2854a13f636baea742543b9ee6e")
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
!13 = distinct !DISubprogram(name: "math_pure_path_test", scope: !1, file: !1, line: 3, type: !14, scopeLine: 3, spFlags: DISPFlagDefinition, unit: !0, retainedNodes: !16)
!14 = !DISubroutineType(types: !15)
!15 = !{null}
!16 = !{}
!17 = !DILocalVariable(name: "start", scope: !13, file: !1, line: 6, type: !18)
!18 = !DIDerivedType(tag: DW_TAG_volatile_type, baseType: !4)
!19 = !DILocation(line: 6, column: 18, scope: !13)
!20 = !DILocation(line: 9, column: 13, scope: !13)
!21 = !DILocalVariable(name: "a", scope: !13, file: !1, line: 9, type: !4)
!22 = !DILocation(line: 0, scope: !13)
!23 = !DILocation(line: 10, column: 13, scope: !13)
!24 = !DILocation(line: 10, column: 19, scope: !13)
!25 = !DILocalVariable(name: "b", scope: !13, file: !1, line: 10, type: !4)
!26 = !DILocalVariable(name: "c", scope: !13, file: !1, line: 11, type: !4)
!27 = !DILocalVariable(name: "d", scope: !13, file: !1, line: 12, type: !4)
!28 = !DILocalVariable(name: "final_key", scope: !13, file: !1, line: 13, type: !4)
!29 = !DILocalVariable(name: "ptr", scope: !13, file: !1, line: 15, type: !3)
!30 = !DILocation(line: 22, column: 11, scope: !31)
!31 = distinct !DILexicalBlock(scope: !13, file: !1, line: 22, column: 9)
!32 = !DILocation(line: 22, column: 9, scope: !13)
!33 = !DILocation(line: 23, column: 15, scope: !34)
!34 = distinct !DILexicalBlock(scope: !31, file: !1, line: 22, column: 16)
!35 = !DILocation(line: 24, column: 5, scope: !34)
!36 = !DILocation(line: 25, column: 15, scope: !37)
!37 = distinct !DILexicalBlock(scope: !31, file: !1, line: 24, column: 12)
!38 = !DILocation(line: 0, scope: !31)
!39 = !DILocation(line: 29, column: 11, scope: !40)
!40 = distinct !DILexicalBlock(scope: !13, file: !1, line: 29, column: 9)
!41 = !DILocation(line: 29, column: 9, scope: !13)
!42 = !DILocation(line: 30, column: 15, scope: !43)
!43 = distinct !DILexicalBlock(scope: !40, file: !1, line: 29, column: 18)
!44 = !DILocation(line: 31, column: 5, scope: !43)
!45 = !DILocation(line: 0, scope: !40)
!46 = !DILocation(line: 37, column: 11, scope: !47)
!47 = distinct !DILexicalBlock(scope: !13, file: !1, line: 37, column: 9)
!48 = !DILocation(line: 37, column: 9, scope: !13)
!49 = !DILocation(line: 38, column: 21, scope: !50)
!50 = distinct !DILexicalBlock(scope: !47, file: !1, line: 37, column: 17)
!51 = !DILocation(line: 39, column: 5, scope: !50)
!52 = !DILocation(line: 47, column: 11, scope: !53)
!53 = distinct !DILexicalBlock(scope: !13, file: !1, line: 47, column: 9)
!54 = !DILocation(line: 47, column: 9, scope: !13)
!55 = !DILocation(line: 48, column: 15, scope: !56)
!56 = distinct !DILexicalBlock(scope: !53, file: !1, line: 47, column: 16)
!57 = !DILocation(line: 49, column: 5, scope: !56)
!58 = !DILocation(line: 52, column: 11, scope: !59)
!59 = distinct !DILexicalBlock(scope: !13, file: !1, line: 52, column: 9)
!60 = !DILocation(line: 52, column: 9, scope: !13)
!61 = !DILocation(line: 53, column: 15, scope: !62)
!62 = distinct !DILexicalBlock(scope: !59, file: !1, line: 52, column: 16)
!63 = !DILocation(line: 54, column: 5, scope: !62)
!64 = !DILocation(line: 56, column: 9, scope: !65)
!65 = distinct !DILexicalBlock(scope: !59, file: !1, line: 54, column: 12)
!66 = !DILocation(line: 60, column: 11, scope: !67)
!67 = distinct !DILexicalBlock(scope: !13, file: !1, line: 60, column: 9)
!68 = !DILocation(line: 60, column: 9, scope: !13)
!69 = !DILocation(line: 61, column: 15, scope: !70)
!70 = distinct !DILexicalBlock(scope: !67, file: !1, line: 60, column: 17)
!71 = !DILocation(line: 62, column: 5, scope: !70)
!72 = !DILocation(line: 65, column: 11, scope: !73)
!73 = distinct !DILexicalBlock(scope: !13, file: !1, line: 65, column: 9)
!74 = !DILocation(line: 65, column: 9, scope: !13)
!75 = !DILocation(line: 68, column: 24, scope: !76)
!76 = distinct !DILexicalBlock(scope: !73, file: !1, line: 65, column: 19)
!77 = !DILocation(line: 68, column: 29, scope: !76)
!78 = !DILocation(line: 69, column: 5, scope: !76)
!79 = !DILocation(line: 71, column: 9, scope: !80)
!80 = distinct !DILexicalBlock(scope: !73, file: !1, line: 69, column: 12)
!81 = !DILocation(line: 75, column: 19, scope: !82)
!82 = distinct !DILexicalBlock(scope: !13, file: !1, line: 75, column: 9)
!83 = !DILocation(line: 75, column: 9, scope: !13)
!84 = !DILocation(line: 76, column: 31, scope: !85)
!85 = distinct !DILexicalBlock(scope: !82, file: !1, line: 75, column: 26)
!86 = !DILocation(line: 77, column: 5, scope: !85)
!87 = !DILocation(line: 80, column: 19, scope: !88)
!88 = distinct !DILexicalBlock(scope: !13, file: !1, line: 80, column: 9)
!89 = !DILocation(line: 80, column: 23, scope: !88)
!90 = !DILocation(line: 80, column: 9, scope: !13)
!91 = !DILocation(line: 81, column: 31, scope: !92)
!92 = distinct !DILexicalBlock(scope: !88, file: !1, line: 80, column: 29)
!93 = !DILocation(line: 82, column: 5, scope: !92)
!94 = !DILocation(line: 84, column: 9, scope: !95)
!95 = distinct !DILexicalBlock(scope: !88, file: !1, line: 82, column: 12)
!96 = !DILocation(line: 93, column: 19, scope: !97)
!97 = distinct !DILexicalBlock(scope: !13, file: !1, line: 93, column: 9)
!98 = !DILocation(line: 93, column: 9, scope: !13)
!99 = !DILocation(line: 95, column: 9, scope: !100)
!100 = distinct !DILexicalBlock(scope: !97, file: !1, line: 93, column: 26)
!101 = !DILocation(line: 96, column: 5, scope: !100)
!102 = !DILocalVariable(name: "leak", scope: !103, file: !1, line: 100, type: !4)
!103 = distinct !DILexicalBlock(scope: !97, file: !1, line: 96, column: 12)
!104 = !DILocation(line: 0, scope: !103)
!105 = !DILocation(line: 102, column: 1, scope: !13)
