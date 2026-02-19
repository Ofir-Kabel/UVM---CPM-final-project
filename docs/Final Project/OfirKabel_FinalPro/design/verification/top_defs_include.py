import os

# נתיב לתיקיית Verification
VERIF_DIR = os.path.join(os.path.dirname(__file__), "..", "design", "verification")
TARGET_LINE = '`include "top_defs.svh"'

print(f"--- Cleaning files in: {VERIF_DIR} ---")

for root, dirs, files in os.walk(VERIF_DIR):
    for file in files:
        if file.endswith(".sv") and file != "class_pkg.sv":
            path = os.path.join(root, file)
            try:
                with open(path, 'r') as f:
                    lines = f.readlines()
                
                # בדיקה אם השורה קיימת ומחיקתה
                new_lines = [line for line in lines if TARGET_LINE.strip() not in line.strip()]
                
                if len(lines) != len(new_lines):
                    with open(path, 'w') as f:
                        f.writelines(new_lines)
                    print(f"[CLEANED] {file}")
            except Exception as e:
                print(f"[ERROR] {file}: {e}")

print("--- Done ---")