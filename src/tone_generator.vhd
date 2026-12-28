library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity tone_generator is
    Port (
        clk         : in  STD_LOGIC;
        rst         : in  STD_LOGIC;
        sw_high_oct : in  STD_LOGIC; -- SW1 = 1: tang +1 quang tam cho coi keu to hon
        half_period : in  unsigned(19 downto 0);
        buzzer      : out STD_LOGIC
    );
end tone_generator;

architecture Behavioral of tone_generator is
    signal cnt        : unsigned(19 downto 0) := (others => '0');
    signal eff_period : unsigned(19 downto 0);
    signal wave       : STD_LOGIC := '0';
begin
    -- SW1 = 1: chia doi chu ky (tang gap doi tan so -> +1 quang tam)
    eff_period <= ('0' & half_period(19 downto 1)) when sw_high_oct = '1' else half_period;

    process(clk)
    begin
        if rising_edge(clk) then
            if rst = '1' or eff_period = 0 then
                cnt  <= (others => '0');
                wave <= '0';
            elsif cnt >= eff_period - 1 then
                cnt  <= (others => '0');
                wave <= not wave;
            else
                cnt <= cnt + 1;
            end if;
        end if;
    end process;

    buzzer <= wave;
end Behavioral;