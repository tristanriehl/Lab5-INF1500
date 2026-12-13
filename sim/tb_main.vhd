----------------------------------------------------------------------------------
-- INF1500 - Laboratoire 5
-- Banc de test : tb_main
-- Description : Simulation comportementale du systeme complet Main
--               (avec SIM_MODE = TRUE pour contourner debounce).
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_main is
end tb_main;

architecture Behavioral of tb_main is

    component Main is
        Generic (
            SIM_MODE : BOOLEAN := FALSE
        );
        Port (
            CLK       : in  STD_LOGIC;
            BTNC      : in  STD_LOGIC;
            BTNU      : in  STD_LOGIC;
            BTNL      : in  STD_LOGIC;
            BTNR      : in  STD_LOGIC;
            SW        : in  STD_LOGIC_VECTOR (15 downto 0);
            LD        : out STD_LOGIC_VECTOR (15 downto 0);
            SEVEN_SEG : out STD_LOGIC_VECTOR (7 downto 0);
            AN        : out STD_LOGIC_VECTOR (7 downto 0)
        );
    end component;

    signal CLK, BTNC, BTNU, BTNL, BTNR : STD_LOGIC := '0';
    signal SW, LD                      : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    signal SEVEN_SEG, AN               : STD_LOGIC_VECTOR(7 downto 0);

    constant CLK_PERIOD : time := 10 ns;

begin

    -- Instanciation avec SIM_MODE = TRUE (contourne debounce comme demande)
    UUT : Main
        generic map (
            SIM_MODE => TRUE
        )
        port map (
            CLK => CLK, BTNC => BTNC, BTNU => BTNU, BTNL => BTNL, BTNR => BTNR,
            SW => SW, LD => LD, SEVEN_SEG => SEVEN_SEG, AN => AN
        );

    clk_process : process
    begin
        CLK <= '0';
        wait for CLK_PERIOD / 2;
        CLK <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    stim_proc : process
        procedure press_btnc is
        begin
            BTNC <= '1';
            wait for CLK_PERIOD * 4;
            BTNC <= '0';
            wait for CLK_PERIOD * 4;
        end procedure;
    begin
        -- Reset initial (BTNU)
        BTNU <= '1';
        wait for CLK_PERIOD * 3;
        BTNU <= '0';
        wait for CLK_PERIOD * 5;

        -- Selection Mode 1 puis retour Mode 0
        BTNR <= '1';
        wait for CLK_PERIOD * 2;
        BTNR <= '0';
        wait for CLK_PERIOD * 2;

        BTNL <= '1';
        wait for CLK_PERIOD * 2;
        BTNL <= '0';
        wait for CLK_PERIOD * 2;

        -- Lancer la partie
        press_btnc;

        -- Actionner des interrupteurs et verifier que les DEL repondent
        SW <= x"000F";
        wait for CLK_PERIOD * 3;
        assert LD(3 downto 0) = "1111" report "Erreur : LD3..0 doivent suivre SW3..0" severity error;

        -- Soumettre (probablement incorrect -> Errr et perte d'un essai)
        press_btnc;
        wait for CLK_PERIOD * 2;

        -- Continuer, perdre les 2 autres essais pour observer OuEr et Sc00
        press_btnc; -- retour en S_PLAY
        press_btnc; -- 2e erreur
        press_btnc; -- retour en S_PLAY
        press_btnc; -- 3e erreur
        press_btnc; -- OuEr
        press_btnc; -- Sc00
        press_btnc; -- retour a LuL0

        -- Reset via BTNU
        BTNU <= '1';
        wait for CLK_PERIOD * 2;
        BTNU <= '0';
        wait for CLK_PERIOD * 5;

        report "SUCCES : tb_main termine." severity note;
        wait;
    end process;

end Behavioral;
