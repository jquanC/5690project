#!/usr/bin/env python3
import os
import re
import subprocess
import sys
from pathlib import Path

# 创建输出目录
Path("z3-res").mkdir(exist_ok=True)

def parse_constraint_line(line):
    """
    将一行约束转换为 Z3 表达式字符串（Python 语法）
    输入示例: (( a = ( %a ) ) > ( b = ( %b ) ))
    输出示例: a > b
    """
    line = line.strip()
    if not line:
        return None

    # 处理取反
    negated = line.startswith('!')
    if negated:
        line = line[1:].strip()

    # # 移除外层括号
    # if line.startswith('((') and line.endswith('))'):
    #     line = line[2:-2].strip()

    # 替换 ( var = ( %var ) ) 为 var
    # 使用正则匹配变量模式
    def replace_var(match):
        var_name = match.group(1).strip()
        return var_name

    # 匹配 ( var = ( %var ) ) 或 ( %var ) 风格
    line = re.sub(r'\(\s*([a-zA-Z_][a-zA-Z0-9_]*)\s*=\s*\(\s*%[a-zA-Z_][a-zA-Z0-9_]*\s*\)\s*\)', r'\1', line)
    # 兼容单独的 ( %var ) 出现在嵌套表达式中（如 %final_key 在模运算中）
    line = re.sub(r'\(\s*%([a-zA-Z_][a-zA-Z0-9_]*)\s*\)', r'\1', line)

    # 处理模运算等表达式
    line = line.replace(' % ', ' % ')  # 保留模运算

    # 将关系运算符转换为 Python/Z3 支持的形式
    line = line.replace('==', '==')
    line = line.replace('!=', '!=')
    line = line.replace('>=', '>=')
    line = line.replace('<=', '<=')
    line = line.replace('>', '>')
    line = line.replace('<', '<')

    expr = line.strip()
    if negated:
        expr = f"z3.Not({expr})"
    return expr

def generate_z3_script(path_index, constraints):
    script_lines = []
    script_lines.append("import z3")
    script_lines.append("")
    
    # 收集所有变量名
    var_names = set()
    for c in constraints:
        # 提取标识符
        tokens = re.findall(r'[a-zA-Z_][a-zA-Z0-9_]*', c)
        for t in tokens:
            if t != 'z3' and t not in {'Not', 'And', 'Or'}:
                var_names.add(t)
    
    # 声明变量
    for var in sorted(var_names):
        script_lines.append(f"{var} = z3.Int('{var}')")
    script_lines.append("")

    # 构建约束列表
    script_lines.append("s = z3.Solver()")
    for c in constraints:
        script_lines.append(f"s.add({c})")
    script_lines.append("")

    # 求解并输出
    script_lines.append("if s.check() == z3.sat:")
    script_lines.append("    m = s.model()")
    script_lines.append("    print('SATISFIABLE')")
    script_lines.append("    # 输出模型（变量赋值）")
    script_lines.append("    result = {}")
    for var in sorted(var_names):
        script_lines.append(f"    result['{var}'] = m[{var}].as_long() if m[{var}] is not None else None")
    script_lines.append("    import json; print(json.dumps(result))")
    script_lines.append("else:")
    script_lines.append("    print('UNSATISFIABLE')")
    script_lines.append("")

    script_path = f"z3-res/z3_solve_path_{path_index}.py"
    with open(script_path, 'w') as f:
        f.write('\n'.join(script_lines))
    return script_path

def main():
    input_file = "constraints.txt"
    if not os.path.exists(input_file):
        print(f"Error: {input_file} not found.")
        sys.exit(1)

    with open(input_file, 'r') as f:
        lines = f.readlines()

    paths = []
    current_path = None
    current_constraints_raw = []

    for line in lines:
        line = line.strip()
        if line.startswith("Path"):
            if current_path is not None:
                paths.append((current_path, current_constraints_raw))
                current_constraints_raw = []
            # 解析 Path N:
            match = re.match(r'Path\s+(\d+):', line)
            if match:
                current_path = int(match.group(1))
            else:
                # 兼容无空格情况如 "Path0:"
                match = re.match(r'Path(\d+):', line)
                if match:
                    current_path = int(match.group(1))
                else:
                    print(f"Warning: unrecognized path line: {line}")
                    current_path = None
        elif line == "":
            continue
        else:
            if current_path is not None:
                current_constraints_raw.append(line)

    # Don't forget the last path
    if current_path is not None and current_constraints_raw:
        paths.append((current_path, current_constraints_raw))

    satisfiable_paths = []

    for path_id, raw_cons in paths:
        constraints = []
        for line in raw_cons:
            expr = parse_constraint_line(line)
            if expr:
                constraints.append(expr)
        if not constraints:
            continue

        script_path = generate_z3_script(path_id, constraints)
        # 执行生成的脚本
        result = subprocess.run([sys.executable, script_path], capture_output=True, text=True)
        output = result.stdout.strip()
        error = result.stderr.strip()
        if error:
            print(f"Error running {script_path}: {error}", file=sys.stderr)

        if output.startswith("SATISFIABLE"):
            try:
                model_str = output.split('\n', 1)[1]
                import json
                model = json.loads(model_str)
                satisfiable_paths.append((path_id, model))
            except Exception as e:
                print(f"Failed to parse model for path {path_id}: {e}", file=sys.stderr)
        # else: UNSAT, ignore

    # 输出结果
    if satisfiable_paths:
        print("=== SATISFIABLE PATHS ===")
        for path_id, model in satisfiable_paths:
            print(f"\nPath {path_id}:")
            for var, val in sorted(model.items()):
                print(f"  {var} = {val}")
    else:
        print("No path is satisfiable.")

if __name__ == "__main__":
    main()