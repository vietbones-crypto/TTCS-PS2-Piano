library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity ps2_rx is
    Port (
        clk        : in  STD_LOGIC; -- 100 MHz
        rst        : in  STD_LOGIC; -- Reset muc cao (BTN0)
        ps2_clk    : in  STD_LOGIC;
        ps2_data   : in  STD_LOGIC;
        scan_code  : out STD_LOGIC_VECTOR(7 downto 0);
        scan_valid : out STD_LOGIC
    );
end ps2_rx;

architecture Behavioral of ps2_rx is
    signal ps2_clk_sync  : STD_LOGIC_VECTOR(1 downto 0) := "11";
    signal ps2_data_sync : STD_LOGIC_VECTOR(1 downto 0) := "11";
    signal clk_db_cnt    : unsigned(5 downto 0) := (others => '0');
    signal ps2_clk_clean : STD_LOGIC := '1';
    signal ps2_clk_prev  : STD_LOGIC := '1';

    signal shift_reg     : STD_LOGIC_VECTOR(10 downto 0) := (others => '0');
    signal bit_cnt       : integer range 0 to 10 := 0;
    signal timeout_cnt   : unsigned(17 downto 0) := (others => '0');
begin
    process(clk)
        variable v_frame     : STD_LOGIC_VECTOR(10 downto 0);
        variable v_parity_ok : STD_LOGIC;
    begin
        if rising_edge(clk) then
            if rst = '1' then
                ps2_clk_sync  <= "11";
                ps2_data_sync <= "11";
                clk_db_cnt    <= (others => '0');
                ps2_clk_clean <= '1';
                ps2_clk_prev  <= '1';
                shift_reg     <= (others => '0');
                bit_cnt       <= 0;
                timeout_cnt   <= (others => '0');
                scan_code     <= (others => '0');
                scan_valid    <= '0';
            else
                scan_valid <= '0';

                -- Dong bo 2 tang chong nhieu
                ps2_clk_sync  <= ps2_clk_sync(0) & ps2_clk;
                ps2_data_sync <= ps2_data_sync(0) & ps2_data;

                -- Loc nhieu cho ps2_clk (~640 ns)
                if ps2_clk_sync(1) = ps2_clk_clean then
                    clk_db_cnt <= (others => '0');
                else
                    if clk_db_cnt = 63 then
                        ps2_clk_clean <= ps2_clk_sync(1);
                        clk_db_cnt    <= (others => '0');
                    else
                        clk_db_cnt <= clk_db_cnt + 1;
                    end if;
                end if;

                ps2_clk_prev <= ps2_clk_clean;

                -- Bat canh xuong cua ps2_clk
                if ps2_clk_prev = '1' and ps2_clk_clean = '0' then
                    timeout_cnt <= (others => '0');
                    v_frame     := ps2_data_sync(1) & shift_reg(10 downto 1);
                    shift_reg   <= v_frame;

                    if bit_cnt = 10 then
                        bit_cnt <= 0;
                        v_parity_ok := v_frame(1) xor v_frame(2) xor v_frame(3) xor v_frame(4) xor
                                       v_frame(5) xor v_frame(6) xor v_frame(7) xor v_frame(8) xor v_frame(9);
                        -- Kiem tra Start=0, Stop=1, Odd Parity=1
                        if v_frame(0) = '0' and v_frame(10) = '1' and v_parity_ok = '1' then
                            scan_code  <= v_frame(8 downto 1);
                            scan_valid <= '1';
                        end if;
                    else
                        bit_cnt <= bit_cnt + 1;
                    end if;

                -- Tu dong reset bo dem neu dut giua chung (> 2 ms)
                elsif bit_cnt > 0 then
                    if timeout_cnt = 200000 then
                        bit_cnt     <= 0;
                        timeout_cnt <= (others => '0');
                    else
                        timeout_cnt <= timeout_cnt + 1;
                    end if;
                end if;
            end if;
        end if;
    end process;
end Behavioral;