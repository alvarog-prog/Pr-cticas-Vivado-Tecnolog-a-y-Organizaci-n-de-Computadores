----------------------------------------------------------------------------------
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity lab2 is
  port(
    clk, rst, button, switch : in  std_logic;
    slow_clock               : out std_logic;                    
    LEDs                     : out std_logic_vector(4 downto 0); 
    anodes                   : out std_logic_vector(3 downto 0);  
    cathodes                 : out std_logic_vector(6 downto 0)  
  );
end lab2;

architecture Behavioral of lab2 is

component clock_divider is
    port( clk_in:  in std_logic;
          clk_out: out std_logic );
end component;

component conv_7seg is
    port ( x       : in   STD_LOGIC_VECTOR (3 downto 0);
           display : out  STD_LOGIC_VECTOR (6 downto 0) );
end component;


component debouncer is
    port (
        rst             : in std_logic;
        clk             : in std_logic;
        x               : in std_logic;
        xDeb            : out std_logic;
        xDebFallingEdge : out std_logic;
        xDebRisingEdge  : out std_logic
    );
end component;

type STATES is (Initial,Fast, Intermediate, Slow, Error,L14, L3, L2, L1, L0);
signal STATE, NEXT_STATE: STATES;

signal button_deb : std_logic;
signal clk_slow : std_logic;
signal nums: std_logic_vector (3 downto 0);


begin

 deb : debouncer
    port map(
        rst            => '1',
        clk           => clk,
        x              => button,
        xDeb            => button_deb,
        xDebFallingEdge => open,
        xDebRisingEdge  => open    );

 divider : clock_divider
    port map (
    clk_in  => clk,
    clk_out => clk_slow );

slow_clock <= clk_slow;


conv : conv_7seg 
    port map ( x       => nums,
           display => cathodes
    );

SYNC: process(clk_slow)
begin
    if rising_edge(clk_slow) then
        if rst = '1' then STATE <= Initial;
        else STATE <= NEXT_STATE;
        end if;
    end if;
end process SYNC;

COMB: process(STATE,button_deb, switch)
begin

 NEXT_STATE <= STATE;
 nums <= "0000";
 LEDs <= "00000";
 anodes <= "1111";
 
    case STATE is  
    WHEN Initial => NEXT_STATE <= L14;
    WHEN L14 => 
    LEDs(4) <= '1';
    NEXT_STATE <= Fast;
    WHEN Fast => 
            if (button_deb = '1') then NEXT_STATE <= L3;
            else NEXT_STATE <= Intermediate;
            end if;     
    WHEN Intermediate => 
            if (button_deb = '1') then NEXT_STATE <= L2;
            else NEXT_STATE <= Slow;
            end if;
    WHEN Slow => 
            if (button_deb = '1') then NEXT_STATE <= L1;
            else NEXT_STATE <= Error;
            end if; 
    WHEN Error => 
    NEXT_STATE <= L0;
    WHEN L0 => 
    LEDs(0) <= '1';
    anodes(0) <= '0';
        if switch = '1' then NEXT_STATE <= Initial;
        end if;
    WHEN L1 => 
    LEDs(1) <= '1';
    anodes(0) <= '0';
    nums <= "0001";
        if switch = '1' then NEXT_STATE <= Initial;
        end if;
    WHEN L2 => 
    LEDs(2) <= '1';
    anodes(0) <= '0';
    nums <= "0010";
        if switch = '1' then NEXT_STATE <= Initial;
        end if;
    WHEN L3 => 
    LEDs(3) <= '1';
    anodes(0) <= '0';
    nums <= "0011";
        if switch = '1' then NEXT_STATE <= Initial;
        end if;            
    WHEN others => NEXT_STATE <= Initial;            
    end case;
end process;


                
end behavioral;