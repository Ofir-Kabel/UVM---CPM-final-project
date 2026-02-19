# ===========================
# QuestaSim Elaborate Script
# ===========================

# --- הגדרת משתנים ---
variable SIM_LAB ../sim

# --- קריאת שם הטסט שנבחר ---
set fp [open "$SIM_LAB/.current_test" r]
set TEST_NAME [gets $fp]
close $fp

puts "\n--- INFO: Elaborating testbench: $TEST_NAME ---\n"

# --- מיפוי הספריות ---
vmap work $SIM_LAB/work 
vmap design_work $SIM_LAB/design_work

# --- יצירת snapshot אופטימלי ---
vopt +acc=nprclp -fsmdebug -L design_work -o ${TEST_NAME}_opt work.${TEST_NAME}

quit -force
