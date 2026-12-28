library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tb_ps2_piano_top is
end tb_ps2_piano_top;

architecture Behavioral of tb_ps2_piano_top is
    constant CLK_PERIOD     : time := 10 ns;      -- 100 MHz
    constant PS2_HALF_PER   : time := 30 us;      -- ~16.7 kHz PS/2 clock

    signal clk      : STD_LOGIC := '0';
    signal rst      : STD_LOGIC := '1';
    signal btn_test : STD_LOGIC := '0';
    signal sw_debug : STD_LOGIC := '0';
    signal sw_oct   : STD_LOGIC := '0';
    signal ps2_clk  : STD_LOGIC := '1';
    signal ps2_data : STD_LOGIC := '1';
    signal buzzer   : STD_LOGIC;
    signal led      : STD_LOGIC_VECTOR(3 downto 0);

    -- Gui 1 khung 11-bit PS/2 chuan (Start=0, Data LSB-first, Odd Parity, Stop=1)
    procedure send_ps2_byte(
        constant data_byte : in STD_LOGIC_VECTOR(7 downto 0);
        signal clk_line    : out STD_LOGIC;
        signal data_line   : out STD_LOGIC
    ) is
        variable parity_bit : STD_LOGIC := '1';
        variable frame      : STD_LOGIC_VECTOR(10 downto 0);
    begin
        for i in 0 to 7 loop
            parity_bit := parity_bit xor data_byte(i);
        end loop;

        frame := '1' & parity_bit & data_byte & '0';

        for i in 0 to 10 loop
            data_line <= frame(i);
            wait for PS2_HALF_PER;
            clk_line <= '0';
            wait for PS2_HALF_PER;
            clk_line <= '1';
            wait for PS2_HALF_PER;
        end loop;

        data_line <= '1';
        wait for 200 us;
    end procedure;
begin
    uut : entity work.ps2_piano_top
        port map (
            clk      => clk,
            rst      => rst,
            btn_test => btn_test,
            sw_debug => sw_debug,
            sw_oct   => sw_oct,
            ps2_clk  => ps2_clk,
            ps2_data => ps2_data,
            buzzer   => buzzer,
            led      => led
        );

    -- Clock 100 MHz
    clk_proc : process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    stim_proc : process
        variable toggle_cnt : integer := 0;
        variable prev_buz   : STD_LOGIC;
    begin
        -- 1. Reset ban dau
        rst      <= '1';
        btn_test <= '0';
        sw_debug <= '0';
        sw_oct   <= '0';
        ps2_clk  <= '1';
        ps2_data <= '1';
        wait for 200 ns;
        rst <= '0';
        wait for 200 ns;

        assert led = "0000" and buzzer = '0'
            report "Loi: Trang thai sau reset khong dung" severity failure;

        -- 2. Test coi doc lap bang BTN1 (SW1 = 0 va SW1 = 1)
        btn_test <= '1';
        sw_oct   <= '0';
        prev_buz := buzzer;
        toggle_cnt := 0;
        for i in 0 to 200000 loop
            wait for CLK_PERIOD;
            if buzzer /= prev_buz then
                toggle_cnt := toggle_cnt + 1;
                prev_buz := buzzer;
            end if;
        end loop;
        assert toggle_cnt > 0
            report "Loi: BTN1 khong tao xung buzzer (SW1=0)" severity failure;

        sw_oct <= '1';
        wait for 500 us;
        btn_test <= '0';
        wait for 200 us;

        -- 3. Che do Debug (SW0 = 1) + gui phim A (x"1C")
        sw_debug <= '1';
        send_ps2_byte(x"1C", ps2_clk, ps2_data);
        assert led(2) = '1'
            report "Loi: s_valid_seen (led(2)) khong bat sau khi nhan khung PS/2" severity failure;

        -- Reset co debug bang BTN0
        rst <= '1';
        wait for 100 ns;
        rst <= '0';
        wait for 100 ns;
        assert led(2) = '0'
            report "Loi: BTN0 khong xoa duoc led(2)" severity failure;

        -- 4. Che do choi dan (SW0 = 0): nhan A (x"1C") -> nha (F0, 1C)
        sw_debug <= '0';
        sw_oct   <= '0';
        send_ps2_byte(x"1C", ps2_clk, ps2_data);
        assert led = "0001"
            report "Loi: note_led khong ra 0001 cho phim A" severity failure;

        prev_buz := buzzer;
        toggle_cnt := 0;
        for i in 0 to 300000 loop
            wait for CLK_PERIOD;
            if buzzer /= prev_buz then
                toggle_cnt := toggle_cnt + 1;
                prev_buz := buzzer;
            end if;
        end loop;
        assert toggle_cnt > 0
            report "Loi: buzzer khong dao dong khi giu phim A" severity failure;

        -- Nha phim A
        send_ps2_byte(x"F0", ps2_clk, ps2_data);
        send_ps2_byte(x"1C", ps2_clk, ps2_data);
        wait for 500 us;
        assert led = "0000" and buzzer = '0'
            report "Loi: Sau khi nha phim A, LED/buzzer chua ve 0" severity failure;

        report "PASS: Tat ca cac testbench PS/2 Piano deu dat!" severity note;
        wait;
    end process;
end Behavioral;