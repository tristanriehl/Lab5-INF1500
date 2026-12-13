----------------------------------------------------------------------------------
-- INF1500 - Laboratoire 5
-- Banc de test : tb_fsm_core
-- Description : Validation fonctionnelle complete de FSM_CORE (Mode 0, Mode 1,
--               succes, echecs, indices, fin de partie, score et reset).
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_fsm_core is
end tb_fsm_core;

architecture Behavioral of tb_fsm_core is

    component FSM_CORE is
        Port (
            CLK   : in  STD_LOGIC;
            RST   : in  STD_LOGIC;
            OK    : in  STD_LOGIC;
            L     : in  STD_LOGIC;
            R     : in  STD_LOGIC;
            sw    : in  STD_LOGIC_VECTOR (15 downto 0);
            rng   : in  STD_LOGIC_VECTOR (15 downto 0);
            Disp0 : out STD_LOGIC_VECTOR (4 downto 0);
            Disp1 : out STD_LOGIC_VECTOR (4 downto 0);
            Disp2 : out STD_LOGIC_VECTOR (4 downto 0);
            Disp3 : out STD_LOGIC_VECTOR (4 downto 0);
            Disp4 : out STD_LOGIC_VECTOR (4 downto 0);
            Disp5 : out STD_LOGIC_VECTOR (4 downto 0);
            Disp6 : out STD_LOGIC_VECTOR (4 downto 0);
            Disp7 : out STD_LOGIC_VECTOR (4 downto 0);
            LD    : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

    signal CLK, RST, OK, L, R : STD_LOGIC := '0';
    signal sw, rng, LD        : STD_LOGIC_VECTOR(15 downto 0) := (others => '0');
    signal Disp0, Disp1, Disp2, Disp3 : STD_LOGIC_VECTOR(4 downto 0);
    signal Disp4, Disp5, Disp6, Disp7 : STD_LOGIC_VECTOR(4 downto 0);

    constant CLK_PERIOD : time := 10 ns;

    -- Constantes d'affichage attendues
    constant CHAR_0     : STD_LOGIC_VECTOR(4 downto 0) := "00000";
    constant CHAR_1     : STD_LOGIC_VECTOR(4 downto 0) := "00001";
    constant CHAR_5     : STD_LOGIC_VECTOR(4 downto 0) := "00101";
    constant CHAR_6     : STD_LOGIC_VECTOR(4 downto 0) := "00110";
    constant CHAR_D     : STD_LOGIC_VECTOR(4 downto 0) := "01101";
    constant CHAR_E     : STD_LOGIC_VECTOR(4 downto 0) := "01110";
    constant CHAR_R     : STD_LOGIC_VECTOR(4 downto 0) := "10000";
    constant CHAR_C     : STD_LOGIC_VECTOR(4 downto 0) := "10010";
    constant CHAR_L     : STD_LOGIC_VECTOR(4 downto 0) := "10011";
    constant CHAR_V     : STD_LOGIC_VECTOR(4 downto 0) := "10100";
    constant CHAR_BLANK : STD_LOGIC_VECTOR(4 downto 0) := "11111";

begin

    UUT : FSM_CORE
        port map (
            CLK => CLK, RST => RST, OK => OK, L => L, R => R,
            sw => sw, rng => rng,
            Disp0 => Disp0, Disp1 => Disp1, Disp2 => Disp2, Disp3 => Disp3,
            Disp4 => Disp4, Disp5 => Disp5, Disp6 => Disp6, Disp7 => Disp7,
            LD => LD
        );

    clk_process : process
    begin
        CLK <= '0';
        wait for CLK_PERIOD / 2;
        CLK <= '1';
        wait for CLK_PERIOD / 2;
    end process;

    stim_proc : process
        procedure pulse_ok is
        begin
            OK <= '1';
            wait for CLK_PERIOD;
            OK <= '0';
            wait for 1 ns;
        end procedure;
    begin
        -- 1. Reset initial -> S_MODE_SELECT (LuL0, LD15..13 = 111)
        RST <= '1';
        wait for CLK_PERIOD * 2;
        RST <= '0';
        wait for 1 ns;
        assert Disp3 = CHAR_L and Disp2 = CHAR_V and Disp1 = CHAR_L and Disp0 = CHAR_0
            report "Erreur : LuL0 attendu au demarrage" severity error;
        assert LD(15 downto 13) = "111" and LD(12 downto 0) = "0000000000000"
            report "Erreur : 3 essais attendus sur LD15..13" severity error;

        -- =====================================================================
        -- TEST MODE 0
        -- =====================================================================
        -- Bascule R -> L pour confirmer la selection Mode 0
        R <= '1'; wait for CLK_PERIOD; R <= '0'; wait for 1 ns;
        assert Disp0 = CHAR_1 report "Erreur : LuL1 attendu apres R" severity error;
        L <= '1'; wait for CLK_PERIOD; L <= '0'; wait for 1 ns;
        assert Disp0 = CHAR_0 report "Erreur : LuL0 attendu apres L" severity error;

        -- Demarrer la partie (rng = 0x07 -> "07")
        rng <= x"0007";
        pulse_ok;
        assert Disp1 = "00000" and Disp0 = "00111"
            report "Erreur : affichage hex 07 attendu" severity error;

        -- Actionner les interrupteurs pour 7 (0b00000111)
        sw <= x"0007";
        wait for 2 ns;
        assert LD(15 downto 13) = "111" and LD(12 downto 0) = "0000000000111"
            report "Erreur : LD doivent suivre SW en S_PLAY" severity error;

        -- Valider -> S_GOOD ("600d", toutes les DEL allumees)
        pulse_ok;
        assert Disp3 = CHAR_6 and Disp2 = CHAR_0 and Disp1 = CHAR_0 and Disp0 = CHAR_D
            report "Erreur : 600d attendu" severity error;
        assert LD = x"FFFF" report "Erreur : toutes les DEL doivent etre allumees en S_GOOD" severity error;

        -- Continuer avec nouveau nombre rng = 0xA5
        rng <= x"00A5";
        pulse_ok;
        assert Disp1 = "01010" and Disp0 = "00101"
            report "Erreur : affichage hex A5 attendu" severity error;

        -- Mauvaise reponse en Mode 0 (sw = 0x0000) -> S_ERR ("Errr", LD15..13 = 110, autres = 0)
        sw <= x"0000";
        pulse_ok;
        assert Disp3 = CHAR_E and Disp2 = CHAR_R and Disp1 = CHAR_R and Disp0 = CHAR_R
            report "Erreur : Errr attendu" severity error;
        assert LD(15 downto 13) = "110" and LD(12 downto 0) = "0000000000000"
            report "Erreur : 2 essais et aucune DEL d'indice attendus en Mode 0" severity error;

        -- Continuer -> meme nombre 0xA5 conserve
        pulse_ok;
        assert Disp1 = "01010" and Disp0 = "00101"
            report "Erreur : meme nombre A5 doit etre conserve apres echec" severity error;

        -- Deuxieme erreur -> 1 essai restant
        pulse_ok;
        assert LD(15 downto 13) = "100" report "Erreur : 1 essai restant attendu" severity error;
        pulse_ok;

        -- Troisieme erreur -> 0 essai restant -> S_ERR puis S_GAME_OVER ("OuEr")
        pulse_ok;
        assert LD(15 downto 13) = "000" report "Erreur : 0 essai restant attendu" severity error;
        pulse_ok;
        assert Disp3 = CHAR_0 and Disp2 = CHAR_V and Disp1 = CHAR_E and Disp0 = CHAR_R
            report "Erreur : OuEr attendu" severity error;
        assert LD = x"0000" report "Erreur : toutes DEL eteintes en OuEr" severity error;

        -- Passer a S_SCORE ("Sc01")
        pulse_ok;
        assert Disp3 = CHAR_5 and Disp2 = CHAR_C and Disp1 = "00000" and Disp0 = "00001"
            report "Erreur : score Sc01 attendu" severity error;

        -- Retour a S_MODE_SELECT
        pulse_ok;
        assert Disp3 = CHAR_L and Disp0 = CHAR_0 report "Erreur : retour a LuL0 attendu" severity error;

        -- =====================================================================
        -- TEST MODE 1 (avec indices sur DEL)
        -- =====================================================================
        R <= '1'; wait for CLK_PERIOD; R <= '0'; wait for 1 ns;
        assert Disp0 = CHAR_1 report "Erreur : LuL1 attendu" severity error;

        -- rng = 0x05 (0b00000101), sw = 0x0004 (SW2 seulement)
        rng <= x"0005";
        pulse_ok;
        sw <= x"0004";
        wait for 2 ns;
        pulse_ok;
        -- En Mode 1 : XNOR(0b00000100, 0b00000101) = 0b11111110 (bit 0 faux, bits 7..1 justes)
        assert Disp3 = CHAR_E and LD(15 downto 13) = "110" and LD(7 downto 0) = "11111110"
            report "Erreur : indice Mode 1 incorrect sur LD7..0" severity error;

        -- Continuer et tester le reset asynchrone/synchrone via RST (BTNU)
        pulse_ok;
        RST <= '1';
        wait for CLK_PERIOD;
        RST <= '0';
        wait for 1 ns;
        assert Disp3 = CHAR_L and Disp0 = CHAR_0 and LD(15 downto 13) = "111"
            report "Erreur : RST doit ramener a LuL0 avec 3 essais" severity error;

        report "SUCCES : tb_fsm_core termine sans erreur." severity note;
        wait;
    end process;

end Behavioral;
