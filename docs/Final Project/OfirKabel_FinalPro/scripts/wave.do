onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -group InputInterface /tb_top/in_if/clk
add wave -noupdate -group InputInterface /tb_top/in_if/rst
add wave -noupdate -group InputInterface /tb_top/in_if/in_valid
add wave -noupdate -group InputInterface /tb_top/in_if/in_ready
add wave -noupdate -group InputInterface /tb_top/in_if/in_id
add wave -noupdate -group InputInterface /tb_top/in_if/in_opcode
add wave -noupdate -group InputInterface /tb_top/in_if/in_payload
add wave -noupdate -group InputInterface -divider cnt
add wave -noupdate -group InputInterface /uvm_root/uvm_test_top/env/m_scoreboard/my_count_in
add wave -noupdate -group InputInterface /uvm_root/uvm_test_top/env/m_scoreboard/my_dropped
add wave -noupdate -expand -group OutputInterface /tb_top/out_if/clk
add wave -noupdate -expand -group OutputInterface /tb_top/out_if/rst
add wave -noupdate -expand -group OutputInterface /tb_top/out_if/out_valid
add wave -noupdate -expand -group OutputInterface /tb_top/out_if/out_ready
add wave -noupdate -expand -group OutputInterface /tb_top/out_if/out_id
add wave -noupdate -expand -group OutputInterface /tb_top/out_if/out_opcode
add wave -noupdate -expand -group OutputInterface /tb_top/out_if/out_payload
add wave -noupdate -expand -group OutputInterface -divider cnt
add wave -noupdate -expand -group OutputInterface /uvm_root/uvm_test_top/env/m_out_agent/m_driver/latency_out
add wave -noupdate -expand -group OutputInterface /uvm_root/uvm_test_top/env/m_scoreboard/my_count_out
add wave -noupdate -group RegInterface /tb_top/reg_if/clk
add wave -noupdate -group RegInterface /tb_top/reg_if/req
add wave -noupdate -group RegInterface /tb_top/reg_if/gnt
add wave -noupdate -group RegInterface /tb_top/reg_if/write_en
add wave -noupdate -group RegInterface /tb_top/reg_if/addr
add wave -noupdate -group RegInterface /tb_top/reg_if/wdata
add wave -noupdate -group RegInterface /tb_top/reg_if/rdata
add wave -noupdate -expand -group REF_MOD /uvm_root/uvm_test_top/env/m_ref_model/exp_txn.in_id
add wave -noupdate -expand -group REF_MOD /uvm_root/uvm_test_top/env/m_ref_model/exp_txn.in_opcode
add wave -noupdate -expand -group REF_MOD /uvm_root/uvm_test_top/env/m_ref_model/exp_txn.in_payload
add wave -noupdate -expand -group REF_MOD /uvm_root/uvm_test_top/env/m_ref_model/exp_txn.delay_cycles
add wave -noupdate -expand -group REF_MOD -divider mirorring
add wave -noupdate -expand -group REF_MOD -group mirror /uvm_root/uvm_test_top/env/m_ref_model/cfg_mask
add wave -noupdate -expand -group REF_MOD -group mirror /uvm_root/uvm_test_top/env/m_ref_model/cfg_drop_opcode
add wave -noupdate -expand -group REF_MOD -group mirror /uvm_root/uvm_test_top/env/m_ref_model/cfg_drop_en
add wave -noupdate -expand -group REF_MOD -group mirror /uvm_root/uvm_test_top/env/m_ref_model/cfg_mode
add wave -noupdate -expand -group REF_MOD -group mirror /uvm_root/uvm_test_top/env/m_ref_model/cfg_add_const
add wave -noupdate -expand -group SCB /uvm_root/uvm_test_top/env/m_scoreboard/actual_trans.in_id
add wave -noupdate -expand -group SCB /uvm_root/uvm_test_top/env/m_scoreboard/actual_trans.in_opcode
add wave -noupdate -expand -group SCB /uvm_root/uvm_test_top/env/m_scoreboard/actual_trans.in_payload
add wave -noupdate -expand -group SCB /uvm_root/uvm_test_top/env/m_scoreboard/actual_trans.delay_cycles
add wave -noupdate -divider matching
add wave -noupdate /uvm_root/uvm_test_top/env/m_scoreboard/packets_mismatched
add wave -noupdate /uvm_root/uvm_test_top/env/m_scoreboard/packets_matched
TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {745 ns} 0}
quietly wave cursor active 1
configure wave -namecolwidth 150
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 1
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {2086 ns} {2538 ns}
