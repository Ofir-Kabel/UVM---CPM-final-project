# ===========================
# QuestaSim Compile Script (Final with RAL Package)
# ===========================

# --- הגדרת נתיבים ---
variable PACKAGES_LAB ../design/packages
variable INTERFACES_LAB ../design/interfaces
variable RTL_LAB ../design/rtl
variable RAL_LAB ../design/RAL
variable VERIFICATION_LAB ../design/verification
variable TB_LAB ../design/tb
variable SIM_LAB ../sim

# --- קריאת שם הטסט ---
set fp [open "$SIM_LAB/.current_test" r]
set TEST_NAME [gets $fp]
close $fp

puts "\n--- INFO: Compiling $TEST_NAME ---\n"

# --- יצירת ספריות ---
if {![file exists $SIM_LAB/work]} { vlib $SIM_LAB/work }
if {![file exists $SIM_LAB/design_work]} { vlib $SIM_LAB/design_work }

vmap work $SIM_LAB/work 
vmap design_work $SIM_LAB/design_work 

# ==========================================
# 1. Packages
# ==========================================
puts "--- Compiling Packages ---"
if {[file exists $PACKAGES_LAB/packages.f]} {
    vlog -sv -work design_work +incdir+$PACKAGES_LAB +incdir+$VERIFICATION_LAB -f $PACKAGES_LAB/packages.f
} else {
    puts "--- WARNING: No packages.f found ---"
}

# ==========================================
# 2. Interfaces
# ==========================================
puts "--- Compiling Interfaces ---"
if {[file exists $INTERFACES_LAB/interfaces.f]} {
    vlog -sv -work design_work +incdir+$INTERFACES_LAB +incdir+$PACKAGES_LAB -f $INTERFACES_LAB/interfaces.f
} else {
    puts "--- WARNING: No interfaces.f found ---"
}

# ==========================================
# 3. RTL
# ==========================================
puts "--- Compiling RTL ---"
if {[file exists $RTL_LAB/rtl_list.f]} {
    vlog -sv -work design_work +incdir+$RTL_LAB +incdir+$PACKAGES_LAB -f $RTL_LAB/rtl_list.f
} else {
    puts "--- WARNING: No RTL file list found ---"
}

# ==========================================
# 3.5 RAL (Register Abstraction Layer)
# ==========================================
puts "--- Compiling RAL Package ---"
# אנחנו מקמפלים את הפקג' ral_pkg.sv שנוצר ע"י run.py
if {[file exists $RAL_LAB/ral_pkg.sv]} {
    vlog -sv -work design_work +incdir+$RAL_LAB +incdir+$PACKAGES_LAB $RAL_LAB/ral_pkg.sv
} else {
    puts "--- WARNING: ral_pkg.sv not found at $RAL_LAB ---"
}

# ==========================================
# 4. Verification Package
# ==========================================
puts "--- Compiling Verification Package ---"
# ral_pkg כבר מקומפל וזמין ב-design_work
vlog -sv -work work -L design_work +incdir+$VERIFICATION_LAB +incdir+$PACKAGES_LAB +incdir+$RAL_LAB $VERIFICATION_LAB/class_pkg.sv

# ==========================================
# 5. Top Testbench
# ==========================================
# ==========================================
# 5. Top Testbench
# ==========================================
puts "--- Compiling Top Level ---"
vlog -sv -work work -L design_work +incdir+$TB_LAB +incdir+$PACKAGES_LAB +incdir+$VERIFICATION_LAB $TB_LAB/${TEST_NAME}.sv

quit -force
