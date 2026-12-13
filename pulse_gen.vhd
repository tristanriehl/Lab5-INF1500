----------------------------------------------------------------------------------
-- INF1500 - Laboratoire 5
-- Module : pulse_gen
-- Description : Generateur de pulsion unique synchrone (machine de Moore a 3 etats).
--               Genere une impulsion d'exactement un cycle d'horloge sur front montant
--               du signal d'entree btn_in.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity pulse_gen is
    Port (
        clk       : in  STD_LOGIC;
        btn_in    : in  STD_LOGIC;
        pulse_out : out STD_LOGIC
    );
end pulse_gen;

architecture Behavioral of pulse_gen is
    type state_type is (S_IDLE, S_PULSE, S_HELD);
    signal state : state_type := S_IDLE;
begin

    process(clk)
    begin
        if rising_edge(clk) then
            case state is
                when S_IDLE =>
                    if btn_in = '1' then
                        state <= S_PULSE;
                    else
                        state <= S_IDLE;
                    end if;

                when S_PULSE =>
                    if btn_in = '1' then
                        state <= S_HELD;
                    else
                        state <= S_IDLE;
                    end if;

                when S_HELD =>
                    if btn_in = '0' then
                        state <= S_IDLE;
                    else
                        state <= S_HELD;
                    end if;
            end case;
        end if;
    end process;

    -- Sortie de Moore : depend uniquement de l'etat courant
    pulse_out <= '1' when state = S_PULSE else '0';

end Behavioral;
