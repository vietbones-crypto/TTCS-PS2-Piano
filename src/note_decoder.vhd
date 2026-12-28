library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity note_decoder is
    Port (
        clk         : in  STD_LOGIC;
        rst         : in  STD_LOGIC;
        scan_code   : in  STD_LOGIC_VECTOR(7 downto 0);
        scan_valid  : in  STD_LOGIC;
        half_period : out unsigned(19 downto 0);
        note_led    : out STD_LOGIC_VECTOR(3 downto 0)
    );
end note_decoder;

architecture Behavioral of note_decoder is
    signal break_flag : STD_LOGIC := '0';
    signal ext_flag   : STD_LOGIC := '0';
    signal active_key : STD_LOGIC_VECTOR(7 downto 0) := x"00";
begin
    -- Xu ly ma nhan / ma nha F0 / ma mo rong E0
    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' then
                break_flag <= '0';
                ext_flag   <= '0';
                active_key <= x"00";
            elsif scan_valid = '1' then
                if scan_code = x"E0" then
                    ext_flag <= '1';
                elsif scan_code = x"F0" then
                    break_flag <= '1';
                else
                    if break_flag = '1' then
                        if ext_flag = '0' and scan_code = active_key then
                            active_key <= x"00";
                        end if;
                        break_flag <= '0';
                        ext_flag   <= '0';
                    else
                        if ext_flag = '0' then
                            active_key <= scan_code;
                        end if;
                        ext_flag <= '0';
                    end if;
                end if;
            end if;
        end if;
    end process;

    -- Bang tra 24 not nhac: nua chu ky = 100 MHz / (2 * f_note)
    -- note_led hien thi thu tu not trong quang tam (1=Do .. 12=Si)
    process(active_key)
    begin
        case active_key is
            -- Quang tram (Hang duoi: Z X C V B N M -> C4..B4)
            when x"1A" => half_period <= to_unsigned(191113, 20); note_led <= "0001"; -- Z: C4  (261.63 Hz)
            when x"22" => half_period <= to_unsigned(170262, 20); note_led <= "0011"; -- X: D4  (293.66 Hz)
            when x"21" => half_period <= to_unsigned(151686, 20); note_led <= "0101"; -- C: E4  (329.63 Hz)
            when x"2A" => half_period <= to_unsigned(143173, 20); note_led <= "0110"; -- V: F4  (349.23 Hz)
            when x"32" => half_period <= to_unsigned(127553, 20); note_led <= "1000"; -- B: G4  (392.00 Hz)
            when x"31" => half_period <= to_unsigned(113636, 20); note_led <= "1010"; -- N: A4  (440.00 Hz)
            when x"3A" => half_period <= to_unsigned(101239, 20); note_led <= "1100"; -- M: B4  (493.88 Hz)

            -- Quang chinh (Hang giua + phim den: A..J, W E T Y U -> C5..B5)
            when x"1C" => half_period <= to_unsigned(95556,  20); note_led <= "0001"; -- A: C5  (523.25 Hz)
            when x"1D" => half_period <= to_unsigned(90193,  20); note_led <= "0010"; -- W: C#5 (554.37 Hz)
            when x"1B" => half_period <= to_unsigned(85131,  20); note_led <= "0011"; -- S: D5  (587.33 Hz)
            when x"24" => half_period <= to_unsigned(80353,  20); note_led <= "0100"; -- E: D#5 (622.25 Hz)
            when x"23" => half_period <= to_unsigned(75843,  20); note_led <= "0101"; -- D: E5  (659.25 Hz)
            when x"2B" => half_period <= to_unsigned(71586,  20); note_led <= "0110"; -- F: F5  (698.46 Hz)
            when x"2C" => half_period <= to_unsigned(67569,  20); note_led <= "0111"; -- T: F#5 (739.99 Hz)
            when x"34" => half_period <= to_unsigned(63776,  20); note_led <= "1000"; -- G: G5  (783.99 Hz)
            when x"35" => half_period <= to_unsigned(60197,  20); note_led <= "1001"; -- Y: G#5 (830.61 Hz)
            when x"33" => half_period <= to_unsigned(56818,  20); note_led <= "1010"; -- H: A5  (880.00 Hz)
            when x"3C" => half_period <= to_unsigned(53629,  20); note_led <= "1011"; -- U: A#5 (932.33 Hz)
            when x"3B" => half_period <= to_unsigned(50619,  20); note_led <= "1100"; -- J: B5  (987.77 Hz)

            -- Quang cao mo rong (K O L P ; -> C6..E6)
            when x"42" => half_period <= to_unsigned(47778,  20); note_led <= "0001"; -- K: C6  (1046.50 Hz)
            when x"44" => half_period <= to_unsigned(45096,  20); note_led <= "0010"; -- O: C#6 (1108.73 Hz)
            when x"4B" => half_period <= to_unsigned(42566,  20); note_led <= "0011"; -- L: D6  (1174.66 Hz)
            when x"4D" => half_period <= to_unsigned(40176,  20); note_led <= "0100"; -- P: D#6 (1244.51 Hz)
            when x"4C" => half_period <= to_unsigned(37922,  20); note_led <= "0101"; -- ;: E6  (1318.51 Hz)

            when others =>
                half_period <= (others => '0');
                note_led    <= "0000";
        end case;
    end process;
end Behavioral;