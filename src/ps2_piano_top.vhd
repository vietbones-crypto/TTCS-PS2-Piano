library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ps2_piano_top is
    Port (
        clk      : in  STD_LOGIC;                     -- 100 MHz (E3)
        rst      : in  STD_LOGIC;                     -- BTN0 (D9): Reset
        btn_test : in  STD_LOGIC;                     -- BTN1 (C9): Giu de test coi (880Hz / 1760Hz)
        sw_debug : in  STD_LOGIC;                     -- SW0  (A8): Gat len de soi day CLK/DATA tren LED
        sw_oct   : in  STD_LOGIC;                     -- SW1  (C11): Gat len de tang +1 quang (keu to nhat)
        ps2_clk  : in  STD_LOGIC;                     -- JA2  (B11)
        ps2_data : in  STD_LOGIC;                     -- JA1  (G13)
        buzzer   : out STD_LOGIC;                     -- JA3  (A11)
        led      : out STD_LOGIC_VECTOR(3 downto 0)   -- LD4..LD7
    );
end ps2_piano_top;

architecture Behavioral of ps2_piano_top is
    signal s_scan_code   : STD_LOGIC_VECTOR(7 downto 0);
    signal s_scan_valid  : STD_LOGIC;
    signal s_note_period : unsigned(19 downto 0);
    signal s_mux_period  : unsigned(19 downto 0);
    signal s_note_led    : STD_LOGIC_VECTOR(3 downto 0);
    signal s_valid_seen  : STD_LOGIC := '0';
begin
    u_rx : entity work.ps2_rx
        port map (
            clk        => clk,
            rst        => rst,
            ps2_clk    => ps2_clk,
            ps2_data   => ps2_data,
            scan_code  => s_scan_code,
            scan_valid => s_scan_valid
        );

    u_dec : entity work.note_decoder
        port map (
            clk         => clk,
            rst         => rst,
            scan_code   => s_scan_code,
            scan_valid  => s_scan_valid,
            half_period => s_note_period,
            note_led    => s_note_led
        );

    -- Giu BTN1 phat not La cao (880 Hz; gat them SW1 len thanh 1760 Hz keu rat to)
    s_mux_period <= to_unsigned(56818, 20) when btn_test = '1' else s_note_period;

    u_tone : entity work.tone_generator
        port map (
            clk         => clk,
            rst         => rst,
            sw_high_oct => sw_oct,
            half_period => s_mux_period,
            buzzer      => buzzer
        );

    -- Giu co bao da nhan duoc it nhat 1 khung PS/2 hop le (xoa bang BTN0)
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                s_valid_seen <= '0';
            elsif s_scan_valid = '1' then
                s_valid_seen <= '1';
            end if;
        end if;
    end process;

    -- SW0 = 0: LED hien so not nhac | SW0 = 1: LED soi truc tiep tin hieu day
    led <= ('1' & s_valid_seen & ps2_data & ps2_clk) when sw_debug = '1' else s_note_led;
end Behavioral;