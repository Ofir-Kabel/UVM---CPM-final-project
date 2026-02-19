onbreak {resume}
onerror {resume}
view wave
run 0
do {c:/VerificationCourse/LabEX/FinalPro/FinalPro_Ex1/scripts/wave.do}
configure wave -signalnamewidth 1
update
stop
when -label auto_run { $now == 0 } { 
  echo "Auto-advancing in 30s if idle... (or type run -all now)"
  after 30000 { run -all }
}
echo '==============================================='
echo '--- Waves Loaded! Sim Paused at t=0ns (Objects Ready) ---'
echo '--- Hierarchy: /tb_top/env/scoreboard/expected_q[0] etc. ---'
echo '--- Type: run -all  (or step with run 100ns) to start ---'
echo '--- Or: quit to exit without running ---'
echo '==============================================='
echo "Current Time: $now ns"
