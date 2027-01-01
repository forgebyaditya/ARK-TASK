`timescale 1ns/1ps
module tb_seatbelt_warning;
    reg clk = 0, reset = 1, ignition = 0, belt_fastened = 0, vehicle_moving = 0;
    wire warning_led, buzzer;
    integer errors = 0;
    seatbelt_warning dut (
        .clk(clk), .reset(reset), .ignition(ignition),
        .belt_fastened(belt_fastened), .vehicle_moving(vehicle_moving),
        .warning_led(warning_led), .buzzer(buzzer)
    );

    reg [3:0] test_case = 0;
    always #5 clk = ~clk;

    task tick;
        begin @(posedge clk); #1; end
    endtask

    task check;
        input expected_led, expected_buzzer;
        begin
            if ({warning_led, buzzer} !== {expected_led, expected_buzzer}) begin
                errors = errors + 1;
                $display("FAIL case %0d at %0t", test_case, $time);
            end
        end
    endtask

    initial begin
        $dumpfile("seatbelt.vcd");
        $dumpvars(0, tb_seatbelt_warning);
        tick; check(0, 0); reset = 0;
        // Belt fastened before timeout.
        test_case = 1; ignition = 1; tick; check(1, 0);
        repeat (2) tick; check(1, 0);
        belt_fastened = 1; tick; check(0, 0);
        // Belt never fastened: timeout after five cycles.
        test_case = 2; belt_fastened = 0; tick; check(1, 0);
        repeat (4) tick; check(1, 0);
        tick; check(1, 1);
        repeat (2) tick; check(1, 1);
        ignition = 0; tick; check(0, 0);
        // Movement during warning.
        test_case = 3; ignition = 1; tick; check(1, 0);
        vehicle_moving = 1; tick; check(1, 1);
        vehicle_moving = 0; tick; check(1, 1);
        belt_fastened = 1; tick; check(0, 0);
        // Ignition off mid-count; restart gets a full interval.
        test_case = 4; belt_fastened = 0; tick; check(1, 0);
        repeat (2) tick; ignition = 0; tick; check(0, 0);
        ignition = 1; tick; check(1, 0);
        repeat (4) tick; check(1, 0); tick; check(1, 1);
        reset = 1; tick; check(0, 0);
        // Movement already asserted on activation.
        test_case = 5; reset = 0; vehicle_moving = 1;
        tick; check(1, 1);
        belt_fastened = 1; tick; check(0, 0);
        if (errors == 0) $display("PASS"); else $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
