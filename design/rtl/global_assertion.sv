// module global_assertion(
//     input logic clk,
//     input logic rst,
//      InputDriver,
//      OutputDriver,
//      RegBlock
// );


//     // =================================================================
//     // 1. Shadow Logic: מעקב אחרי הקונפיגורציה
//     // =================================================================
//     // אנחנו חייבים לדעת מה המצב של ה-DUT מבלי להציץ לתוכו
    
//     logic [31:0] shadow_mode_reg;
//     logic [31:0] shadow_drop_cfg_reg;

//     // כתובות הרגיסטרים (צריך להתאים ל-Address Map שלך)
//     localparam ADDR_MODE     = 32'h04; 
//     localparam ADDR_DROP_CFG = 32'h08;

//     // תהליך עדכון ה-Shadow Registers
//     always_ff @(posedge clk or posedge rst) begin
//         if (rst) begin
//             shadow_mode_reg     <= 0;
//             shadow_drop_cfg_reg <= 0;
//         end else begin
//             // אם יש כתיבה (Write) וה-Enable דלוק
//             if (reg_vif.p_write && reg_vif.p_sel && reg_vif.p_enable) begin
//                 case (reg_vif.p_addr)
//                     ADDR_MODE:     shadow_mode_reg     <= reg_vif.p_wdata;
//                     ADDR_DROP_CFG: shadow_drop_cfg_reg <= reg_vif.p_wdata;
//                 endcase
//             end
//         end
//     end

//     // חילוץ שדות ספציפיים מתוך הרגיסטרים לנוחות
//     wire drop_enable = shadow_drop_cfg_reg[0]; // נניח שזה ביט 0
//     wire [1:0] mode  = shadow_mode_reg[1:0];

//     // =================================================================
//     // 2. Assertions: הלוגיקה שחוצה אינטרפייסים
//     // =================================================================

//     // --- בדיקה 1: חוק שימור החומר (Sanity) ---
//     // אם נכנס מידע, וה-DROP כבוי, חייב לצאת משהו תוך זמן סביר (נניח 20 מחזורים)
//     property p_latency_check;
//         @(posedge clk) disable iff (rst)
//         (in_vif.in_valid && in_vif.in_ready && !drop_enable) |-> 
//         ##[1:20] (out_vif.out_valid);
//     endproperty

//     a_latency_check: assert property(p_latency_check)
//         else `uvm_error("SVA", "Latency Violation: Packet entered but didn't exit in time!")

//     // --- בדיקה 2: Drop Logic ---
//     // אם DROP דלוק, והגיע פאקט עם ה-Opcode הבעייתי - אסור שיצא Valid!
//     // (זו דוגמה פשוטה, במימוש מלא צריך לוודא שזה ה-ID הנכון)
//     property p_drop_check;
//         @(posedge clk) disable iff (rst)
//         (in_vif.in_valid && in_vif.in_ready && drop_enable && (in_vif.in_opcode == 4'hA)) |-> 
//         ##[1:20] (!out_vif.out_valid); // דורש חידוד, כי אולי יוצאים פאקטים אחרים
//     endproperty
    
//     // --- בדיקה 3: יציבות (Stability) ---
//     // אסור ש-Valid ירד באמצע טרנזקציה אם ה-Ready נמוך
//     property p_stable_in_valid;
//         @(posedge clk) disable iff (rst)
//         (in_vif.in_valid && !in_vif.in_ready) |=> $stable(in_vif.in_valid);
//     endproperty

//     a_stable_in_valid: assert property(p_stable_in_valid)
//         else `uvm_error("SVA", "Protocol Violation: Valid dropped before Ready!");


// endmodule