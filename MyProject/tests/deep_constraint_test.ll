; ModuleID = './tests/deep_constraint_test.c'
source_filename = "./tests/deep_constraint_test.c"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

; Function Attrs: noinline nounwind optnone uwtable
define dso_local void @math_pure_path_test() #0 {
entry:
  %start = alloca i32, align 4
  %a = alloca i32, align 4
  %b = alloca i32, align 4
  %c = alloca i32, align 4
  %d = alloca i32, align 4
  %final_key = alloca i32, align 4
  %ptr = alloca ptr, align 8
  %leak = alloca i32, align 4
  store i32 100, ptr %start, align 4
  %0 = load i32, ptr %start, align 4
  store i32 %0, ptr %a, align 4
  %1 = load i32, ptr %start, align 4
  %div = sdiv i32 %1, 2
  store i32 %div, ptr %b, align 4
  store i32 0, ptr %c, align 4
  store i32 0, ptr %d, align 4
  store i32 0, ptr %final_key, align 4
  store ptr null, ptr %ptr, align 8
  %2 = load i32, ptr %a, align 4
  %3 = load i32, ptr %b, align 4
  %cmp = icmp sgt i32 %2, %3
  br i1 %cmp, label %if.then, label %if.else

if.then:                                          ; preds = %entry
  %4 = load i32, ptr %a, align 4
  %5 = load i32, ptr %b, align 4
  %sub = sub nsw i32 %4, %5
  store i32 %sub, ptr %c, align 4
  br label %if.end

if.else:                                          ; preds = %entry
  %6 = load i32, ptr %a, align 4
  %7 = load i32, ptr %b, align 4
  %add = add nsw i32 %6, %7
  store i32 %add, ptr %c, align 4
  br label %if.end

if.end:                                           ; preds = %if.else, %if.then
  %8 = load i32, ptr %c, align 4
  %cmp1 = icmp eq i32 %8, 50
  br i1 %cmp1, label %if.then2, label %if.else3

if.then2:                                         ; preds = %if.end
  %9 = load i32, ptr %c, align 4
  %mul = mul nsw i32 %9, 2
  store i32 %mul, ptr %d, align 4
  br label %if.end4

if.else3:                                         ; preds = %if.end
  store i32 0, ptr %d, align 4
  br label %if.end4

if.end4:                                          ; preds = %if.else3, %if.then2
  %10 = load i32, ptr %d, align 4
  %11 = load i32, ptr %a, align 4
  %cmp5 = icmp eq i32 %10, %11
  br i1 %cmp5, label %if.then6, label %if.end7

if.then6:                                         ; preds = %if.end4
  %call = call noalias ptr @malloc(i64 noundef 4) #3
  store ptr %call, ptr %ptr, align 8
  br label %if.end7

if.end7:                                          ; preds = %if.then6, %if.end4
  %12 = load i32, ptr %a, align 4
  %cmp8 = icmp sgt i32 %12, 0
  br i1 %cmp8, label %if.then9, label %if.end11

if.then9:                                         ; preds = %if.end7
  %13 = load i32, ptr %a, align 4
  %add10 = add nsw i32 %13, 10
  store i32 %add10, ptr %a, align 4
  br label %if.end11

if.end11:                                         ; preds = %if.then9, %if.end7
  %14 = load i32, ptr %d, align 4
  %15 = load i32, ptr %a, align 4
  %cmp12 = icmp slt i32 %14, %15
  br i1 %cmp12, label %if.then13, label %if.else15

if.then13:                                        ; preds = %if.end11
  %16 = load i32, ptr %b, align 4
  %add14 = add nsw i32 %16, 60
  store i32 %add14, ptr %b, align 4
  br label %if.end16

if.else15:                                        ; preds = %if.end11
  br label %if.end39

if.end16:                                         ; preds = %if.then13
  %17 = load i32, ptr %a, align 4
  %18 = load i32, ptr %b, align 4
  %cmp17 = icmp eq i32 %17, %18
  br i1 %cmp17, label %if.then18, label %if.end20

if.then18:                                        ; preds = %if.end16
  %19 = load i32, ptr %c, align 4
  %add19 = add nsw i32 %19, 50
  store i32 %add19, ptr %c, align 4
  br label %if.end20

if.end20:                                         ; preds = %if.then18, %if.end16
  %20 = load i32, ptr %c, align 4
  %cmp21 = icmp sge i32 %20, 100
  br i1 %cmp21, label %if.then22, label %if.else25

if.then22:                                        ; preds = %if.end20
  %21 = load i32, ptr %a, align 4
  %22 = load i32, ptr %b, align 4
  %add23 = add nsw i32 %21, %22
  %23 = load i32, ptr %c, align 4
  %sub24 = sub nsw i32 %add23, %23
  store i32 %sub24, ptr %final_key, align 4
  br label %if.end26

if.else25:                                        ; preds = %if.end20
  br label %if.end39

if.end26:                                         ; preds = %if.then22
  %24 = load i32, ptr %final_key, align 4
  %cmp27 = icmp sgt i32 %24, 100
  br i1 %cmp27, label %if.then28, label %if.end30

if.then28:                                        ; preds = %if.end26
  %25 = load i32, ptr %final_key, align 4
  %div29 = sdiv i32 %25, 2
  store i32 %div29, ptr %final_key, align 4
  br label %if.end30

if.end30:                                         ; preds = %if.then28, %if.end26
  %26 = load i32, ptr %final_key, align 4
  %rem = srem i32 %26, 2
  %cmp31 = icmp eq i32 %rem, 0
  br i1 %cmp31, label %if.then32, label %if.else34

if.then32:                                        ; preds = %if.end30
  %27 = load i32, ptr %final_key, align 4
  %add33 = add nsw i32 %27, 1
  store i32 %add33, ptr %final_key, align 4
  br label %if.end35

if.else34:                                        ; preds = %if.end30
  br label %if.end39

if.end35:                                         ; preds = %if.then32
  %28 = load i32, ptr %final_key, align 4
  %cmp36 = icmp eq i32 %28, 61
  br i1 %cmp36, label %if.then37, label %if.else38

if.then37:                                        ; preds = %if.end35
  %29 = load ptr, ptr %ptr, align 8
  call void @free(ptr noundef %29) #4
  br label %if.end39

if.else38:                                        ; preds = %if.end35
  store i32 1, ptr %leak, align 4
  br label %if.end39

if.end39:                                         ; preds = %if.else15, %if.else25, %if.else34, %if.else38, %if.then37
  ret void
}

; Function Attrs: nounwind allocsize(0)
declare noalias ptr @malloc(i64 noundef) #1

; Function Attrs: nounwind
declare void @free(ptr noundef) #2

attributes #0 = { noinline nounwind optnone uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nounwind allocsize(0) "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #2 = { nounwind "frame-pointer"="all" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind allocsize(0) }
attributes #4 = { nounwind }

!llvm.module.flags = !{!0, !1, !2, !3, !4}
!llvm.ident = !{!5}

!0 = !{i32 1, !"wchar_size", i32 4}
!1 = !{i32 8, !"PIC Level", i32 2}
!2 = !{i32 7, !"PIE Level", i32 2}
!3 = !{i32 7, !"uwtable", i32 2}
!4 = !{i32 7, !"frame-pointer", i32 2}
!5 = !{!"clang version 16.0.4 (https://github.com/bjjwwang/LLVM-compile 2259018fffaba36b5e50dce52fb5aa97b417ce4f)"}
