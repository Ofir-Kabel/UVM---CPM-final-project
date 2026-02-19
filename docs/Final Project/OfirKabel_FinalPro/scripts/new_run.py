import os
import subprocess
import sys
import argparse
import shutil
import re
from pathlib import Path

# ==========================================
# 1. Dependency Solver Class
# ==========================================
class DependencySolver:
    def __init__(self, directory):
        self.directory = directory
        self.files = [f for f in os.listdir(directory) if f.endswith((".sv", ".svh"))]
        self.class_defs = {}   
        self.dependencies = {} 
        
    def parse_files(self):
        class_def_pattern = re.compile(r'^\s*class\s+(\w+)', re.MULTILINE | re.IGNORECASE)
        self.file_contents = {}
        for f in self.files:
            path = os.path.join(self.directory, f)
            self.dependencies[f] = set()
            try:
                with open(path, 'r', encoding='utf-8', errors='ignore') as file:
                    content = file.read()
                    self.file_contents[f] = content
                    matches = class_def_pattern.findall(content)
                    for class_name in matches:
                        self.class_defs[class_name] = f
            except Exception: pass

    def resolve_usage(self):
        extends_pattern = re.compile(r'class\s+\w+\s+extends\s+([\w:]+)', re.IGNORECASE)
        for f in self.files:
            content = self.file_contents.get(f, "")
            extends_matches = extends_pattern.findall(content)
            for parent_full in extends_matches:
                parent_name = parent_full.split("::")[-1]
                if parent_name in self.class_defs:
                    parent_file = self.class_defs[parent_name]
                    if parent_file != f:
                        self.dependencies[f].add(parent_file)
            for class_name, def_file in self.class_defs.items():
                if def_file == f: continue
                usage_pattern = re.compile(
                    r'\b' + re.escape(class_name) + r'\b\s*\w+\s*;' 
                    r'|\b' + re.escape(class_name) + r'\b\s*::'      
                    r'|\#\s*\(\s*\b' + re.escape(class_name) + r'\b\s*\)' 
                    , re.MULTILINE
                )
                if usage_pattern.search(content):
                    self.dependencies[f].add(def_file)

    def sort_files(self):
        sorted_files = []
        visited = set()
        temp_mark = set()
        def visit(node):
            if node in visited: return
            if node in temp_mark:
                raise ValueError(f"Cycle detected in dependency graph involving {node}")
            temp_mark.add(node)
            parents = self.dependencies.get(node, set())
            for parent in parents:
                visit(parent)
            temp_mark.remove(node)
            visited.add(node)
            sorted_files.append(node)
        for f in sorted(self.files):
            visit(f)
        return sorted_files

# ==========================================
# 2. Generator Functions
# ==========================================

def create_package_list(pkg_dir, list_file):
    if not os.path.exists(pkg_dir):
        if os.path.exists(list_file): os.remove(list_file)
        return []
    files = [f for f in os.listdir(pkg_dir) if f.endswith(".sv")]
    if not files: return []
    pkg_names = []
    pkg_pattern = re.compile(r'^\s*package\s+(\w+);', re.MULTILINE | re.IGNORECASE)
    print(f"--- Generating File List: {os.path.basename(list_file)} ---")
    with open(list_file, "w") as f_list:
        f_list.write("// AUTO GENERATED package list\n")
        for pkg_file in files:
            full_path = os.path.join(pkg_dir, pkg_file).replace("\\", "/")
            f_list.write(f'{full_path}\n')
            try:
                with open(full_path, 'r', encoding='utf-8') as pf:
                    match = pkg_pattern.search(pf.read())
                    if match:
                        pkg_names.append(match.group(1))
                        print(f"  > Found package: {match.group(1)}")
                    else:
                        pkg_names.append(os.path.splitext(pkg_file)[0])
            except Exception: pass
    return pkg_names

def create_simple_filelist(directory, output_file):
    print(f"--- Checking {os.path.basename(directory)} ---")
    if not os.path.exists(directory):
        if os.path.exists(output_file): os.remove(output_file)
        return
    files = [f for f in os.listdir(directory) if f.endswith(".sv")]
    if not files: return
    print(f"  > Found {len(files)} files. Generating list.")
    with open(output_file, "w") as f:
        f.write("// AUTO GENERATED\n")
        for file in files:
            abs_path = os.path.join(directory, file).replace("\\", "/")
            f.write(f'{abs_path}\n') 

def create_ral_pkg(directory, output_file):
    print(f"--- Generating RAL Package: {os.path.basename(output_file)} ---")
    if not os.path.exists(directory):
        print("  > RAL directory not found.")
        return
    files = [f for f in os.listdir(directory) if f.endswith(".sv") and f != "ral_pkg.sv"]
    if not files: return
    files.sort()
    if "RegBlock.sv" in files:
        files.remove("RegBlock.sv")
        files.append("RegBlock.sv")
        print("  > Ensure RegBlock.sv is included last.")
    with open(output_file, "w") as f:
        f.write("package ral_pkg;\n\n")
        f.write('    `include "top_defs.svh"\n\n') 
        f.write("    // RAL Includes\n")
        for sv_file in files:
            f.write(f'    `include "{sv_file}"\n')
            print(f"  > Included: {sv_file}")
        f.write("\nendpackage\n")

def create_class_pkg(ver_dir, output_file, pkg_names):
    print(f"--- Generating {os.path.basename(output_file)} ---")
    solver = DependencySolver(ver_dir)
    solver.parse_files()
    solver.resolve_usage()
    sorted_files = solver.sort_files()
    with open(output_file, "w") as f:
        f.write("package class_pkg;\n\n")
        f.write('    `include "top_defs.svh"\n')
        f.write('    import ral_pkg::*;\n') 
        if pkg_names:
            f.write('    // Imported Packages\n')
            for pkg in pkg_names: f.write(f'    import {pkg}::*;\n')
        f.write("\n    // Includes (Sorted by Dependency)\n")
        for sv_file in sorted_files:
            if sv_file == os.path.basename(output_file): continue
            f.write(f'    `include "{sv_file}"\n')
            print(f"  > Added sorted class: {sv_file}")
        f.write("\nendpackage\n")

def run_shell_command(command, step_name):
    print(f"\n--- INFO: Starting Step: {step_name} ---")
    print(f"Executing: {command}")
    result = subprocess.run(command, shell=True)
    if result.returncode != 0:
        print(f"\n--- ERROR: Step '{step_name}' failed! ---")
        sys.exit(1)

# ==========================================
# 3. Main Execution
# ==========================================

if __name__ == "__main__":
    try:
        os.chdir(os.path.dirname(os.path.abspath(__file__)))
        SCRIPTS_DIR = os.path.dirname(os.path.abspath(__file__))
        ROOT_DIR = os.path.abspath(os.path.join(SCRIPTS_DIR, ".."))
        
        DESIGN_DIR = os.path.join(ROOT_DIR, "design")
        PACKAGES_DIR = os.path.join(DESIGN_DIR, "packages")
        VERIFICATION_DIR = os.path.join(DESIGN_DIR, "verification")
        RTL_DIR = os.path.join(DESIGN_DIR, "rtl")
        INTERFACES_DIR = os.path.join(DESIGN_DIR, "interfaces") 
        RAL_DIR = os.path.join(DESIGN_DIR, "RAL")

        TB_DIR = os.path.join(DESIGN_DIR, "tb")
        SIM_DIR = os.path.join(ROOT_DIR, "sim")
        
        PACKAGES_LIST_FILE = os.path.join(PACKAGES_DIR, "packages.f")
        CLASS_PKG_FILE = os.path.join(VERIFICATION_DIR, "class_pkg.sv")
        RTL_LIST_FILE = os.path.join(RTL_DIR, "rtl_list.f")
        INTERFACES_LIST_FILE = os.path.join(INTERFACES_DIR, "interfaces.f")
        RAL_PKG_FILE = os.path.join(RAL_DIR, "ral_pkg.sv")
        
        CURRENT_TEST_FILE = os.path.join(SIM_DIR, ".current_test")

        if not os.path.exists(SIM_DIR): os.makedirs(SIM_DIR)
        
        parser = argparse.ArgumentParser()
        parser.add_argument('--gui', action='store_true')
        parser.add_argument('--seed', type=int, default=1)
        
        parser.add_argument('--test', type=str, default='TestBase', help='Name of the UVM Test Class')
        parser.add_argument('--top', type=str, default='tb_top', help='Name of the Top Level Module')
        
        # --- אפשרויות המיזוג החדשות ---
        parser.add_argument('--merge_all', action='store_true', help='Merge ALL .ucdb files in the sim folder')
        parser.add_argument('--merge', nargs='+', help='Merge specific list of test names (e.g. --merge Test1 Test2)')

        parser.add_argument(
            '--verbosity', 
            type=str, 
            default='UVM_MEDIUM',
            choices=['UVM_NONE', 'UVM_LOW', 'UVM_MEDIUM', 'UVM_HIGH', 'UVM_FULL', 'UVM_DEBUG']
        )
        
        args = parser.parse_args()

        # אם נבחרה אופציית מיזוג, אנחנו מדלגים על שלב הקומפילציה וההרצה!
        if args.merge_all or args.merge:
            print(f"\n--- Changing Directory to: {SIM_DIR} ---")
            os.chdir(SIM_DIR)
            
            merged_file = "merged_results.ucdb"
            files_to_merge = []

            # 1. איסוף קבצים למיזוג גורף
            if args.merge_all:
                print("--- INFO: Merging ALL .ucdb files ---")
                files_to_merge = [f for f in os.listdir(SIM_DIR) if f.endswith(".ucdb") and not f.startswith("merged")]
            
            # 2. איסוף קבצים ספציפיים
            elif args.merge:
                print(f"--- INFO: Merging specific files: {args.merge} ---")
                for name in args.merge:
                    # הוספת סיומת אם חסרה
                    fname = name if name.endswith(".ucdb") else f"{name}.ucdb"
                    # חיפוש חכם: אם הקובץ לא קיים, נסה למצוא קבצים שמתחילים בשם הזה (למשל TestStress_1)
                    if os.path.exists(fname):
                        files_to_merge.append(fname)
                    else:
                        # חיפוש חכם עבור "TestStress" -> ימצא את "TestStress_1.ucdb", "TestStress_2.ucdb" וכו'
                        matches = [f for f in os.listdir(SIM_DIR) if f.startswith(name) and f.endswith(".ucdb")]
                        if matches:
                            files_to_merge.extend(matches)
                        else:
                            print(f"WARNING: File {fname} not found (skipping)")

            # ביצוע המיזוג
            if not files_to_merge:
                print("--- WARNING: No valid .ucdb files found to merge ---")
            else:
                # הסרת כפילויות (למקרה שהמשתמש ביקש פעמיים)
                files_to_merge = list(set(files_to_merge))
                files_str = " ".join(files_to_merge)
                print(f"  > Merging {len(files_to_merge)} files: {files_str}")
                
                merge_cmd = f'vcover merge {merged_file} {files_str}'
                run_shell_command(merge_cmd, "Coverage Merge")
                
                print(f"--- SUCCESS: Merged coverage saved to {merged_file} ---")
                print(f"--- TIP: View with: vsim -viewcov {merged_file} ---")
            
            # יציאה מיידית אחרי מיזוג
            sys.exit(0)


        # ==========================================
        # Normal Simulation Flow (Compile & Run)
        # ==========================================

        print("\n=== STEP 1: Auto-Generating Compilation Files ===")
        pkg_names = create_package_list(PACKAGES_DIR, PACKAGES_LIST_FILE)
        create_simple_filelist(RTL_DIR, RTL_LIST_FILE)
        create_simple_filelist(INTERFACES_DIR, INTERFACES_LIST_FILE)
        
        create_ral_pkg(RAL_DIR, RAL_PKG_FILE)
        create_class_pkg(VERIFICATION_DIR, CLASS_PKG_FILE, pkg_names)

        with open(CURRENT_TEST_FILE, "w") as f: f.write(args.top)

        print("\n=== STEP 2: Cleaning ===")
        for d in [os.path.join(SIM_DIR, "work"), os.path.join(SIM_DIR, "design_work")]:
            if os.path.exists(d): shutil.rmtree(d)
        
        # מוחקים רק את הלוגים של הטסט הנוכחי (לא את ה-UCDB של אחרים!)
        for ext in [".log", ".wlf"]:
            path = os.path.join(SIM_DIR, f"{args.test}{ext}")
            if os.path.exists(path): os.remove(path)
        
        # את קובץ ה-UCDB של הטסט הנוכחי נמחוק כדי להבטיח שהוא חדש
        ucdb_file = f"{args.test}_{args.seed}.ucdb"
        if os.path.exists(os.path.join(SIM_DIR, ucdb_file)):
            os.remove(os.path.join(SIM_DIR, ucdb_file))

        print(f"\n--- Changing Directory to: {SIM_DIR} ---")
        os.chdir(SIM_DIR)

        CMD_COMPILE = f'vsim -c -do "{os.path.join(SCRIPTS_DIR, "compile.do")}"'
        run_shell_command(CMD_COMPILE, "Compilation")

        CMD_ELAB = f'vsim -c -do "{os.path.join(SCRIPTS_DIR, "elaborate.do")}"'
        run_shell_command(CMD_ELAB, "Elaboration")

        print(f"\n=== STEP 5: Running Simulation: {args.test} ===")
        log_file = f"{args.test}.log"
        wlf_file = f"{args.test}.wlf"
        
        cmd = (
            f'vsim -classdebug {args.top}_opt '
            f'-voptargs="+acc" '
            f'-sv_seed {args.seed} '
            f'-L design_work '
            f'+UVM_TESTNAME={args.test} '
            f'+UVM_VERBOSITY={args.verbosity} '
            f'+UVM_NO_RELNOTES +UVM_NO_WARNINGS '
            f'-coverage ' 
        )
        
        do_cmd_batch = f'coverage save -onexit {ucdb_file}; run -all; exit'

        if args.gui:
            wave_do_path = os.path.join(SCRIPTS_DIR, "wave.do").replace("\\", "/")
            run_do_path = os.path.join(SIM_DIR, "run_sim.do").replace("\\", "/")
            
            with open(run_do_path, "w") as f:
                f.write("onbreak {resume}\n")
                f.write("view wave\n")
                f.write("view structure\n")
                f.write("view signals\n")
                f.write("view coverage\n") 
                f.write("run 0\n")
                if os.path.exists(wave_do_path):
                    f.write(f"do {{{wave_do_path}}}\n")
                else:
                    f.write("add wave -r /*\n")
                f.write("update\n")
                f.write("run -all\n")

            print(f"--- INFO: Generated external run script: {run_do_path} ---")
            cmd += f' -gui -do "do {{{run_do_path}}}"'

        else:
            cmd += f' -c -logfile {log_file} -wlf {wlf_file} -do "{do_cmd_batch}"'

        run_shell_command(cmd, "Simulation")
        
        if not args.gui:
            print(f"\n--- SUCCESS: Log: {log_file} | Coverage: {ucdb_file} ---")

    except Exception as e:
        print(f"\n--- FATAL ERROR: {e} ---")
        sys.exit(1)