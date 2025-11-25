; ModuleID = '../tests/deep_constraint_test.c'
source_filename = "../tests/deep_constraint_test.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind uwtable
define dso_local void @math_pure_path_test() #0 !dbg !13 {
entry:
  %start = alloca i32, align 4
  %a = alloca i32, align 4
  %b = alloca i32, align 4
  %c = alloca i32, align 4
  %d = alloca i32, align 4
  %final_key = alloca i32, align 4
  %ptr = alloca ptr, align 8
  %leak = alloca i32, align 4
  call void @llvm.dbg.declare(metadata ptr %start, metadata !17, metadata !DIExpression()), !dbg !19
  store volatile i32 100, ptr %start, align 4, !dbg !19
  call void @llvm.dbg.declare(metadata ptr %a, metadata !20, metadata !DIExpression()), !dbg !21
  %0 = load volatile i32, ptr %start, align 4, !dbg !22
  store i32 %0, ptr %a, align 4, !dbg !21
  call void @llvm.dbg.declare(metadata ptr %b, metadata !23, metadata !DIExpression()), !dbg !24
  %1 = load volatile i32, ptr %start, align 4, !dbg !25
  %div = sdiv i32 %1, 2, !dbg !26
  store i32 %div, ptr %b, align 4, !dbg !24
  call void @llvm.dbg.declare(metadata ptr %c, metadata !27, metadata !DIExpression()), !dbg !28
  store i32 0, ptr %c, align 4, !dbg !28
  call void @llvm.dbg.declare(metadata ptr %d, metadata !29, metadata !DIExpression()), !dbg !30
  store i32 0, ptr %d, align 4, !dbg !30
  call void @llvm.dbg.declare(metadata ptr %final_key, metadata !31, metadata !DIExpression()), !dbg !32
  store i32 0, ptr %final_key, align 4, !dbg !32
  call void @llvm.dbg.declare(metadata ptr %ptr, metadata !33, metadata !DIExpression()), !dbg !34
  store ptr null, ptr %ptr, align 8, !dbg !34
  %2 = load i32, ptr %a, align 4, !dbg !35
  %3 = load i32, ptr %b, align 4, !dbg !37
  %cmp = icmp sgt i32 %2, %3, !dbg !38
  br i1 %cmp, label %if.then, label %if.else, !dbg !39

if.then:                                          ; preds = %entry
  %4 = load i32, ptr %a, align 4, !dbg !40
  %5 = load i32, ptr %b, align 4, !dbg !42
  %sub = sub nsw i32 %4, %5, !dbg !43
  store i32 %sub, ptr %c, align 4, !dbg !44
  br label %if.end, !dbg !45

if.else:                                          ; preds = %entry
  %6 = load i32, ptr %a, align 4, !dbg !46
  %7 = load i32, ptr %b, align 4, !dbg !48
  %add = add nsw i32 %6, %7, !dbg !49
  store i32 %add, ptr %c, align 4, !dbg !50
  br label %if.end

if.end:                                           ; preds = %if.else, %if.then
  %8 = load i32, ptr %c, align 4, !dbg !51
  %cmp1 = icmp eq i32 %8, 50, !dbg !53
  br i1 %cmp1, label %if.then2, label %if.else3, !dbg !54

if.then2:                                         ; preds = %if.end
  %9 = load i32, ptr %c, align 4, !dbg !55
  %mul = mul nsw i32 %9, 2, !dbg !57
  store i32 %mul, ptr %d, align 4, !dbg !58
  br label %if.end4, !dbg !59

if.else3:                                         ; preds = %if.end
  store i32 0, ptr %d, align 4, !dbg !60
  br label %if.end4

if.end4:                                          ; preds = %if.else3, %if.then2
  %10 = load i32, ptr %d, align 4, !dbg !62
  %11 = load i32, ptr %a, align 4, !dbg !64
  %cmp5 = icmp eq i32 %10, %11, !dbg !65
  br i1 %cmp5, label %if.then6, label %if.end7, !dbg !66

if.then6:                                         ; preds = %if.end4
  %call = call noalias ptr @malloc(i64 noundef 4) #4, !dbg !67
  store ptr %call, ptr %ptr, align 8, !dbg !69
  br label %if.end7, !dbg !70

if.end7:                                          ; preds = %if.then6, %if.end4
  %12 = load i32, ptr %a, align 4, !dbg !71
  %cmp8 = icmp sgt i32 %12, 0, !dbg !73
  br i1 %cmp8, label %if.then9, label %if.end11, !dbg !74

if.then9:                                         ; preds = %if.end7
  %13 = load i32, ptr %a, align 4, !dbg !75
  %add10 = add nsw i32 %13, 10, !dbg !77
  store i32 %add10, ptr %a, align 4, !dbg !78
  br label %if.end11, !dbg !79

if.end11:                                         ; preds = %if.then9, %if.end7
  %14 = load i32, ptr %d, align 4, !dbg !80
  %15 = load i32, ptr %a, align 4, !dbg !82
  %cmp12 = icmp slt i32 %14, %15, !dbg !83
  br i1 %cmp12, label %if.then13, label %if.else15, !dbg !84

if.then13:                                        ; preds = %if.end11
  %16 = load i32, ptr %b, align 4, !dbg !85
  %add14 = add nsw i32 %16, 60, !dbg !87
  store i32 %add14, ptr %b, align 4, !dbg !88
  br label %if.end16, !dbg !89

if.else15:                                        ; preds = %if.end11
  br label %if.end39, !dbg !90

if.end16:                                         ; preds = %if.then13
  %17 = load i32, ptr %a, align 4, !dbg !92
  %18 = load i32, ptr %b, align 4, !dbg !94
  %cmp17 = icmp eq i32 %17, %18, !dbg !95
  br i1 %cmp17, label %if.then18, label %if.end20, !dbg !96

if.then18:                                        ; preds = %if.end16
  %19 = load i32, ptr %c, align 4, !dbg !97
  %add19 = add nsw i32 %19, 50, !dbg !99
  store i32 %add19, ptr %c, align 4, !dbg !100
  br label %if.end20, !dbg !101

if.end20:                                         ; preds = %if.then18, %if.end16
  %20 = load i32, ptr %c, align 4, !dbg !102
  %cmp21 = icmp sge i32 %20, 100, !dbg !104
  br i1 %cmp21, label %if.then22, label %if.else25, !dbg !105

if.then22:                                        ; preds = %if.end20
  %21 = load i32, ptr %a, align 4, !dbg !106
  %22 = load i32, ptr %b, align 4, !dbg !108
  %add23 = add nsw i32 %21, %22, !dbg !109
  %23 = load i32, ptr %c, align 4, !dbg !110
  %sub24 = sub nsw i32 %add23, %23, !dbg !111
  store i32 %sub24, ptr %final_key, align 4, !dbg !112
  br label %if.end26, !dbg !113

if.else25:                                        ; preds = %if.end20
  br label %if.end39, !dbg !114

if.end26:                                         ; preds = %if.then22
  %24 = load i32, ptr %final_key, align 4, !dbg !116
  %cmp27 = icmp sgt i32 %24, 100, !dbg !118
  br i1 %cmp27, label %if.then28, label %if.end30, !dbg !119

if.then28:                                        ; preds = %if.end26
  %25 = load i32, ptr %final_key, align 4, !dbg !120
  %div29 = sdiv i32 %25, 2, !dbg !122
  store i32 %div29, ptr %final_key, align 4, !dbg !123
  br label %if.end30, !dbg !124

if.end30:                                         ; preds = %if.then28, %if.end26
  %26 = load i32, ptr %final_key, align 4, !dbg !125
  %rem = srem i32 %26, 2, !dbg !127
  %cmp31 = icmp eq i32 %rem, 0, !dbg !128
  br i1 %cmp31, label %if.then32, label %if.else34, !dbg !129

if.then32:                                        ; preds = %if.end30
  %27 = load i32, ptr %final_key, align 4, !dbg !130
  %add33 = add nsw i32 %27, 1, !dbg !132
  store i32 %add33, ptr %final_key, align 4, !dbg !133
  br label %if.end35, !dbg !134

if.else34:                                        ; preds = %if.end30
  br label %if.end39, !dbg !135

if.end35:                                         ; preds = %if.then32
  %28 = load i32, ptr %final_key, align 4, !dbg !137
  %cmp36 = icmp eq i32 %28, 61, !dbg !139
  br i1 %cmp36, label %if.then37, label %if.else38, !dbg !140

if.then37:                                        ; preds = %if.end35
  %29 = load ptr, ptr %ptr, align 8, !dbg !141
  call void @free(ptr noundef %29) #5, !dbg !143
  br label %if.end39, !dbg !144

if.else38:                                        ; preds = %if.end35
  call void @llvm.dbg.declare(metadata ptr %leak, metadata !145, metadata !DIExpression()), !dbg !147
  store i32 1, ptr %leak, align 4, !dbg !147
  br label %if.end39

if.end39:                                         ; preds = %if.else15, %if.else25, %if.else34, %if.else38, %if.then37
  ret void, !dbg !148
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
!20 = !DILocalVariable(name: "a", scope: !13, file: !1, line: 9, type: !4)
!21 = !DILocation(line: 9, column: 9, scope: !13)
!22 = !DILocation(line: 9, column: 13, scope: !13)
!23 = !DILocalVariable(name: "b", scope: !13, file: !1, line: 10, type: !4)
!24 = !DILocation(line: 10, column: 9, scope: !13)
!25 = !DILocation(line: 10, column: 13, scope: !13)
!26 = !DILocation(line: 10, column: 19, scope: !13)
!27 = !DILocalVariable(name: "c", scope: !13, file: !1, line: 11, type: !4)
!28 = !DILocation(line: 11, column: 9, scope: !13)
!29 = !DILocalVariable(name: "d", scope: !13, file: !1, line: 12, type: !4)
!30 = !DILocation(line: 12, column: 9, scope: !13)
!31 = !DILocalVariable(name: "final_key", scope: !13, file: !1, line: 13, type: !4)
!32 = !DILocation(line: 13, column: 9, scope: !13)
!33 = !DILocalVariable(name: "ptr", scope: !13, file: !1, line: 15, type: !3)
!34 = !DILocation(line: 15, column: 10, scope: !13)
!35 = !DILocation(line: 22, column: 9, scope: !36)
!36 = distinct !DILexicalBlock(scope: !13, file: !1, line: 22, column: 9)
!37 = !DILocation(line: 22, column: 13, scope: !36)
!38 = !DILocation(line: 22, column: 11, scope: !36)
!39 = !DILocation(line: 22, column: 9, scope: !13)
!40 = !DILocation(line: 23, column: 13, scope: !41)
!41 = distinct !DILexicalBlock(scope: !36, file: !1, line: 22, column: 16)
!42 = !DILocation(line: 23, column: 17, scope: !41)
!43 = !DILocation(line: 23, column: 15, scope: !41)
!44 = !DILocation(line: 23, column: 11, scope: !41)
!45 = !DILocation(line: 24, column: 5, scope: !41)
!46 = !DILocation(line: 25, column: 13, scope: !47)
!47 = distinct !DILexicalBlock(scope: !36, file: !1, line: 24, column: 12)
!48 = !DILocation(line: 25, column: 17, scope: !47)
!49 = !DILocation(line: 25, column: 15, scope: !47)
!50 = !DILocation(line: 25, column: 11, scope: !47)
!51 = !DILocation(line: 29, column: 9, scope: !52)
!52 = distinct !DILexicalBlock(scope: !13, file: !1, line: 29, column: 9)
!53 = !DILocation(line: 29, column: 11, scope: !52)
!54 = !DILocation(line: 29, column: 9, scope: !13)
!55 = !DILocation(line: 30, column: 13, scope: !56)
!56 = distinct !DILexicalBlock(scope: !52, file: !1, line: 29, column: 18)
!57 = !DILocation(line: 30, column: 15, scope: !56)
!58 = !DILocation(line: 30, column: 11, scope: !56)
!59 = !DILocation(line: 31, column: 5, scope: !56)
!60 = !DILocation(line: 32, column: 11, scope: !61)
!61 = distinct !DILexicalBlock(scope: !52, file: !1, line: 31, column: 12)
!62 = !DILocation(line: 37, column: 9, scope: !63)
!63 = distinct !DILexicalBlock(scope: !13, file: !1, line: 37, column: 9)
!64 = !DILocation(line: 37, column: 14, scope: !63)
!65 = !DILocation(line: 37, column: 11, scope: !63)
!66 = !DILocation(line: 37, column: 9, scope: !13)
!67 = !DILocation(line: 38, column: 21, scope: !68)
!68 = distinct !DILexicalBlock(scope: !63, file: !1, line: 37, column: 17)
!69 = !DILocation(line: 38, column: 13, scope: !68)
!70 = !DILocation(line: 39, column: 5, scope: !68)
!71 = !DILocation(line: 47, column: 9, scope: !72)
!72 = distinct !DILexicalBlock(scope: !13, file: !1, line: 47, column: 9)
!73 = !DILocation(line: 47, column: 11, scope: !72)
!74 = !DILocation(line: 47, column: 9, scope: !13)
!75 = !DILocation(line: 48, column: 13, scope: !76)
!76 = distinct !DILexicalBlock(scope: !72, file: !1, line: 47, column: 16)
!77 = !DILocation(line: 48, column: 15, scope: !76)
!78 = !DILocation(line: 48, column: 11, scope: !76)
!79 = !DILocation(line: 49, column: 5, scope: !76)
!80 = !DILocation(line: 52, column: 9, scope: !81)
!81 = distinct !DILexicalBlock(scope: !13, file: !1, line: 52, column: 9)
!82 = !DILocation(line: 52, column: 13, scope: !81)
!83 = !DILocation(line: 52, column: 11, scope: !81)
!84 = !DILocation(line: 52, column: 9, scope: !13)
!85 = !DILocation(line: 53, column: 13, scope: !86)
!86 = distinct !DILexicalBlock(scope: !81, file: !1, line: 52, column: 16)
!87 = !DILocation(line: 53, column: 15, scope: !86)
!88 = !DILocation(line: 53, column: 11, scope: !86)
!89 = !DILocation(line: 54, column: 5, scope: !86)
!90 = !DILocation(line: 56, column: 9, scope: !91)
!91 = distinct !DILexicalBlock(scope: !81, file: !1, line: 54, column: 12)
!92 = !DILocation(line: 60, column: 9, scope: !93)
!93 = distinct !DILexicalBlock(scope: !13, file: !1, line: 60, column: 9)
!94 = !DILocation(line: 60, column: 14, scope: !93)
!95 = !DILocation(line: 60, column: 11, scope: !93)
!96 = !DILocation(line: 60, column: 9, scope: !13)
!97 = !DILocation(line: 61, column: 13, scope: !98)
!98 = distinct !DILexicalBlock(scope: !93, file: !1, line: 60, column: 17)
!99 = !DILocation(line: 61, column: 15, scope: !98)
!100 = !DILocation(line: 61, column: 11, scope: !98)
!101 = !DILocation(line: 62, column: 5, scope: !98)
!102 = !DILocation(line: 65, column: 9, scope: !103)
!103 = distinct !DILexicalBlock(scope: !13, file: !1, line: 65, column: 9)
!104 = !DILocation(line: 65, column: 11, scope: !103)
!105 = !DILocation(line: 65, column: 9, scope: !13)
!106 = !DILocation(line: 68, column: 22, scope: !107)
!107 = distinct !DILexicalBlock(scope: !103, file: !1, line: 65, column: 19)
!108 = !DILocation(line: 68, column: 26, scope: !107)
!109 = !DILocation(line: 68, column: 24, scope: !107)
!110 = !DILocation(line: 68, column: 31, scope: !107)
!111 = !DILocation(line: 68, column: 29, scope: !107)
!112 = !DILocation(line: 68, column: 19, scope: !107)
!113 = !DILocation(line: 69, column: 5, scope: !107)
!114 = !DILocation(line: 71, column: 9, scope: !115)
!115 = distinct !DILexicalBlock(scope: !103, file: !1, line: 69, column: 12)
!116 = !DILocation(line: 75, column: 9, scope: !117)
!117 = distinct !DILexicalBlock(scope: !13, file: !1, line: 75, column: 9)
!118 = !DILocation(line: 75, column: 19, scope: !117)
!119 = !DILocation(line: 75, column: 9, scope: !13)
!120 = !DILocation(line: 76, column: 21, scope: !121)
!121 = distinct !DILexicalBlock(scope: !117, file: !1, line: 75, column: 26)
!122 = !DILocation(line: 76, column: 31, scope: !121)
!123 = !DILocation(line: 76, column: 19, scope: !121)
!124 = !DILocation(line: 77, column: 5, scope: !121)
!125 = !DILocation(line: 80, column: 9, scope: !126)
!126 = distinct !DILexicalBlock(scope: !13, file: !1, line: 80, column: 9)
!127 = !DILocation(line: 80, column: 19, scope: !126)
!128 = !DILocation(line: 80, column: 23, scope: !126)
!129 = !DILocation(line: 80, column: 9, scope: !13)
!130 = !DILocation(line: 81, column: 21, scope: !131)
!131 = distinct !DILexicalBlock(scope: !126, file: !1, line: 80, column: 29)
!132 = !DILocation(line: 81, column: 31, scope: !131)
!133 = !DILocation(line: 81, column: 19, scope: !131)
!134 = !DILocation(line: 82, column: 5, scope: !131)
!135 = !DILocation(line: 84, column: 9, scope: !136)
!136 = distinct !DILexicalBlock(scope: !126, file: !1, line: 82, column: 12)
!137 = !DILocation(line: 93, column: 9, scope: !138)
!138 = distinct !DILexicalBlock(scope: !13, file: !1, line: 93, column: 9)
!139 = !DILocation(line: 93, column: 19, scope: !138)
!140 = !DILocation(line: 93, column: 9, scope: !13)
!141 = !DILocation(line: 95, column: 14, scope: !142)
!142 = distinct !DILexicalBlock(scope: !138, file: !1, line: 93, column: 26)
!143 = !DILocation(line: 95, column: 9, scope: !142)
!144 = !DILocation(line: 96, column: 5, scope: !142)
!145 = !DILocalVariable(name: "leak", scope: !146, file: !1, line: 100, type: !4)
!146 = distinct !DILexicalBlock(scope: !138, file: !1, line: 96, column: 12)
!147 = !DILocation(line: 100, column: 13, scope: !146)
!148 = !DILocation(line: 102, column: 1, scope: !13)
