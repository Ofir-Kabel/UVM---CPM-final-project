# ========================================================
# Coverage Report Generation Script (Merged Results)
# ========================================================

set SIM_DIR "."
set MERGED_FILE "merged_results.ucdb"

puts "--- INFO: Starting Coverage Report Generation ---"

# 1. בדיקה אם קובץ המיזוג קיים
if {![file exists $MERGED_FILE]} {
    puts "--- ERROR: $MERGED_FILE not found! Run merge_all first. ---"
    return
}

# 2. יצירת דוח HTML (תצוגת טבלאות אינטראקטיביות בדפדפן)
puts "--- INFO: Generating HTML Report... ---"
vcover report -html -output coverage_html_report -details -annotations -codeAll $MERGED_FILE

# 3. יצירת דוח CSV (לפתיחה ב-Excel כטבלה)
puts "--- INFO: Exporting to CSV (Excel format)... ---"
vcover report -details -cvg -codeAll -csv -output coverage_results.csv $MERGED_FILE

# 4. הדפסת סיכום מפורט לטרמינל
puts "--- INFO: Summary of Code and Functional Coverage: ---"
# שימוש ב-codeAll ללא רווח כדי למנוע את השגיאה הקודמת
vcover report -summary -details -codeAll $MERGED_FILE

# 5. פירוט ספציפי של ה-Crossים ב-Subscriber
puts "\n--- INFO: Detailed Cross Coverage Analysis: ---"
vcover report -details -cvg -output detailed_cross_coverage.txt $MERGED_FILE

puts "--- DONE! ---"
puts "1. View HTML report: coverage_html_report/index.html"
puts "2. View CSV table: coverage_results.csv"
puts "3. View detailed text: detailed_cross_coverage.txt"