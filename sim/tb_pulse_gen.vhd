----------------------------------------------------------------------------------
-- INF1500 - Laboratoire 5
-- Banc de test : tb_pulse_gen
-- Description : Validation exhaustive de la machine a etats pulse_gen.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_pulse_gen is
end tb_pulse_gen;

architecture Behavioral of tb_pulse_gen is

    component pulse_gen is
        Port (
            clk       : in  STD_LOGIC;
            btn_in    : in  STD_LOGIC;
            pulse_out : out STD_LOGIC
        );
    end component;

    signal clk       : STD_LOGIC := '0';
    signal btn_in    : STD_LOGIC := '0';
    signal pulse_out : STD_LOGIC;

    constant CLK_PERIOD : time := 10 ns;

begin

    UUT : pulse_gen
        port map (
            clk       => clk,
            btn_in    => btn_in,
            pulse_out => pulse_out
        );

    -- Horloge 100 MHz
    clk_process : process
    begin
        clk <= '0';
        wait for CLK_PERIOD / 2;
        clk <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    -- Stimuli et assertions
    stim_proc : process
    begin
        -- Etat initial : btn_in = 0 -> pulse_out = 0
        btn_in <= '0';
        wait for CLK_PERIOD * 2;
        assert pulse_out = '0' report "Erreur : pulse_out doit etre a 0 au repos" severity error;

        -- Appui long (5 cycles d'horloge) : une seule impulsion attendue
        btn_in <= '1';
        wait for CLK_PERIOD;
        wait for 1 ns;
        assert pulse_out = '1' report "Erreur : pulse_out doit passer a 1 sur front montant de btn_in" severity error;

        wait for CLK_PERIOD;
        assert pulse_out = '0' report "Erreur : pulse_out doit retomber a 0 apres 1 cycle" severity error;

        wait for CLK_PERIOD * 3;
        assert pulse_out = '0' report "Erreur : pulse_out doit rester a 0 tant que btn_in = 1" severity error;

        -- Relachement puis repos
        btn_in <= '0';
        wait for CLK_PERIOD * 2;
        assert pulse_out = '0' report "Erreur : pulse_out doit rester a 0 apres relachement" severity error;

        -- Appui court (1 seul cycle)
        btn_in <= '1';
        wait for CLK_PERIOD;
        wait for 1 ns;
        assert pulse_out = '1' report "Erreur : pulse_out doit passer a 1 pour un appui court" severity error;

        btn_in <= '0';
        wait for CLK_PERIOD;
        assert pulse_out = '0' report "Erreur : pulse_out doit retomber a 0 apres appui court" severity error;

        -- Second appui long
        wait for CLK_PERIOD;
        btn_in <= '1';
        wait for CLK_PERIOD;
        wait for 1 ns;
        assert pulse_out = '1' report "Erreur : deuxieme appui non detecte" severity error;
        wait for CLK_PERIOD;
        assert pulse_out = '0' report "Erreur : deuxieme impulsion trop longue" severity error;

        btn_in <= '0';
        wait for CLK_PERIOD * 2;

        report "SUCCES : tb_pulse_gen termine sans erreur." severity note;
        wait;
    end process;

end Behavioral;
