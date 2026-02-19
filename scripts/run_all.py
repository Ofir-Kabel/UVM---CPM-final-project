import os
import subprocess
import time
import glob

# --- שלב 1: זיהוי מיקום הסקריפט ושינוי תיקיית העבודה ---
# מחלץ את הנתיב המלא לתיקייה שבה נמצא קובץ run_all.py הנוכחי
SCRIPT_PATH = os.path.dirname(os.path.abspath(__file__))
# משנה את תיקיית העבודה של הטרמינל לתיקיית ה-scripts
os.chdir(SCRIPT_PATH)

# --- שלב 2: הגדרת נתיבים יחסיים לתיקיית ה-scripts ---
SIM_DIR     = os.path.abspath("../sim")
VERIF_DIR   = os.path.abspath("../design/verification")
RUN_PY_PATH = "run.py" # נמצא באותה תיקייה (scripts)

def get_all_tests():
    """סורק את התיקייה ומחזיר רשימה של שמות טסטים שמתחילים ב-Test"""
    search_path = os.path.join(VERIF_DIR, "Test*.sv")
    test_files = glob.glob(search_path)
    
    # חילוץ שם הקובץ ללא סיומת
    tests = [os.path.basename(f).replace(".sv", "") for f in test_files]
    
    # החרגת TestBase אם קיים [cite: 17, 18]
    if "TestBase" in tests:
        tests.remove("TestBase")
    return tests

def run_command(cmd):
    print(f"--- Executing: {cmd} ---")
    # הרצה עם shell=True כדי לתמוך בפקודות vsim ו-python
    process = subprocess.Popen(cmd, shell=True)
    process.wait()

def main():
    start_time = time.time()
    
    print(f"--- Working Directory set to: {os.getcwd()} ---")
    
    # 1. זיהוי אוטומטי של הטסטים
    tests_to_run = get_all_tests()
    
    if not tests_to_run:
        print(f"--- ERROR: No files starting with 'Test' found in {VERIF_DIR}! ---")
        return

    print(f"--- Found {len(tests_to_run)} tests: {', '.join(tests_to_run)} ---")

    # 2. הרצת כל הטסטים בזה אחר זה [cite: 147, 149]
    for test in tests_to_run:
        print(f"\n================ STARTING TEST: {test} ================")
        # הרצה של run.py שנמצא באותה תיקייה
        run_command(f"python {RUN_PY_PATH} --test {test}")
    
    # 3. מיזוג כל קבצי ה-UCDB 
    print("\n================ MERGING COVERAGE RESULTS ================")
    run_command(f"python {RUN_PY_PATH} --merge_all")
    
    # 4. הפקת דוחות מפורטים (HTML + CSV) [cite: 164]
    print("\n================ GENERATING DETAILED REPORTS ================")
    if os.path.exists(SIM_DIR):
        os.chdir(SIM_DIR)
        # הפעלת קובץ ה-TCL שעדכנו קודם
        run_command("vsim -c -do ../scripts/coverage.tcl -quit")
    
    end_time = time.time()
    duration = round(end_time - start_time, 2)
    
    print(f"\n========================================================")
    print(f"  REGRESSION COMPLETED IN {duration} SECONDS")
    print(f"  Tests run: {', '.join(tests_to_run)}")
    print(f"  HTML Report: {os.path.join(SIM_DIR, 'coverage_html_report', 'index.html')}")
    print(f"  CSV Table: {os.path.join(SIM_DIR, 'coverage_results.csv')}")
    print(f"========================================================")

if __name__ == "__main__":
    main()
    