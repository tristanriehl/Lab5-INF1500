----------------------------------------------------------------------------------
-- INF1500 - Laboratoire 5
-- Module : FSM_CORE
-- Description : Machine a etats gerant la logique du jeu d'entrainement a la
--               representation binaire (Modes 0 et 1).
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity FSM_CORE is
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
end FSM_CORE;

architecture Behavioral of FSM_CORE is

    -- Codes de symboles pour gestAffichage.to7Seg
    constant CHAR_0     : STD_LOGIC_VECTOR(4 downto 0) := "00000"; -- 0 / O
    constant CHAR_1     : STD_LOGIC_VECTOR(4 downto 0) := "00001"; -- 1
    constant CHAR_5     : STD_LOGIC_VECTOR(4 downto 0) := "00101"; -- 5 / S
    constant CHAR_6     : STD_LOGIC_VECTOR(4 downto 0) := "00110"; -- 6
    constant CHAR_D     : STD_LOGIC_VECTOR(4 downto 0) := "01101"; -- d
    constant CHAR_E     : STD_LOGIC_VECTOR(4 downto 0) := "01110"; -- E
    constant CHAR_R     : STD_LOGIC_VECTOR(4 downto 0) := "10000"; -- r
    constant CHAR_C     : STD_LOGIC_VECTOR(4 downto 0) := "10010"; -- c
    constant CHAR_L     : STD_LOGIC_VECTOR(4 downto 0) := "10011"; -- L
    constant CHAR_V     : STD_LOGIC_VECTOR(4 downto 0) := "10100"; -- v / u
    constant CHAR_BLANK : STD_LOGIC_VECTOR(4 downto 0) := "11111"; -- eteint

    type game_state_type is (
        S_MODE_SELECT,
        S_PLAY,
        S_GOOD,
        S_ERR,
        S_GAME_OVER,
        S_SCORE
    );

    signal state    : game_state_type := S_MODE_SELECT;
    signal mode     : STD_LOGIC := '0'; -- '0' = Mode 0, '1' = Mode 1
    signal lives    : integer range 0 to 3 := 3;
    signal target   : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');
    signal hint_reg : STD_LOGIC_VECTOR(7 downto 0) := (others => '0');

    -- Compteur BCD du score (000 a 999)
    signal score_u  : unsigned(3 downto 0) := (others => '0');
    signal score_t  : unsigned(3 downto 0) := (others => '0');
    signal score_h  : unsigned(3 downto 0) := (others => '0');

    signal lives_leds : STD_LOGIC_VECTOR(2 downto 0);

begin

    -- Encodage des 3 essais restants sur LD15..LD13
    with lives select
        lives_leds <= "111" when 3,
                      "110" when 2,
                      "100" when 1,
                      "000" when others;

    -- Logique sequentielle : transitions d'etats et mise a jour des registres
    process(CLK)
    begin
        if rising_edge(CLK) then
            if RST = '1' then
                state    <= S_MODE_SELECT;
                mode     <= '0';
                lives    <= 3;
                target   <= (others => '0');
                hint_reg <= (others => '0');
                score_u  <= (others => '0');
                score_t  <= (others => '0');
                score_h  <= (others => '0');
            else
                case state is
                    when S_MODE_SELECT =>
                        if L = '1' and R = '0' then
                            mode <= '0';
                        elsif R = '1' and L = '0' then
                            mode <= '1';
                        end if;

                        if OK = '1' then
                            target  <= rng(7 downto 0);
                            lives   <= 3;
                            score_u <= (others => '0');
                            score_t <= (others => '0');
                            score_h <= (others => '0');
                            state   <= S_PLAY;
                        end if;

                    when S_PLAY =>
                        if OK = '1' then
                            if sw = ("00000000" & target) then
                                -- Bonne reponse : +1 point en BCD
                                if score_u = 9 then
                                    score_u <= (others => '0');
                                    if score_t = 9 then
                                        score_t <= (others => '0');
                                        if score_h < 9 then
                                            score_h <= score_h + 1;
                                        end if;
                                    else
                                        score_t <= score_t + 1;
                                    end if;
                                else
                                    score_u <= score_u + 1;
                                end if;
                                state <= S_GOOD;
                            else
                                -- Mauvaise reponse : sauvegarde des indices (Mode 1) et perte d'un essai
                                hint_reg <= not (sw(7 downto 0) xor target);
                                if lives > 0 then
                                    lives <= lives - 1;
                                end if;
                                state <= S_ERR;
                            end if;
                        end if;

                    when S_GOOD =>
                        if OK = '1' then
                            target <= rng(7 downto 0);
                            state  <= S_PLAY;
                        end if;

                    when S_ERR =>
                        if OK = '1' then
                            if lives = 0 then
                                state <= S_GAME_OVER;
                            else
                                state <= S_PLAY;
                            end if;
                        end if;

                    when S_GAME_OVER =>
                        if OK = '1' then
                            state <= S_SCORE;
                        end if;

                    when S_SCORE =>
                        if OK = '1' then
                            mode    <= '0';
                            lives   <= 3;
                            score_u <= (others => '0');
                            score_t <= (others => '0');
                            score_h <= (others => '0');
                            state   <= S_MODE_SELECT;
                        end if;
                end case;
            end if;
        end if;
    end process;

    -- Logique combinatoire des sorties (afficheurs 7-segments et DEL)
    process(state, mode, lives_leds, target, hint_reg, sw, score_u, score_t, score_h)
    begin
        -- Valeurs par defaut
        Disp0 <= CHAR_BLANK;
        Disp1 <= CHAR_BLANK;
        Disp2 <= CHAR_BLANK;
        Disp3 <= CHAR_BLANK;
        Disp4 <= CHAR_BLANK;
        Disp5 <= CHAR_BLANK;
        Disp6 <= CHAR_BLANK;
        Disp7 <= CHAR_BLANK;
        LD    <= (others => '0');

        case state is
            when S_MODE_SELECT =>
                -- Affiche "LuL0" ou "LuL1" et LD15..LD13 allumes (3 essais)
                Disp3 <= CHAR_L;
                Disp2 <= CHAR_V;
                Disp1 <= CHAR_L;
                if mode = '0' then
                    Disp0 <= CHAR_0;
                else
                    Disp0 <= CHAR_1;
                end if;
                LD(15 downto 13) <= lives_leds;

            when S_PLAY =>
                -- Affiche le nombre 8 bits en hexadecimal (ex: "07", "4A")
                Disp1 <= '0' & target(7 downto 4);
                Disp0 <= '0' & target(3 downto 0);
                -- LD15..LD13 : essais restants ; LD12..LD0 : etat des interrupteurs
                LD(15 downto 13) <= lives_leds;
                LD(12 downto 0)  <= sw(12 downto 0);

            when S_GOOD =>
                -- Affiche "600d" et allume toutes les DEL
                Disp3 <= CHAR_6;
                Disp2 <= CHAR_0;
                Disp1 <= CHAR_0;
                Disp0 <= CHAR_D;
                LD    <= (others => '1');

            when S_ERR =>
                -- Affiche "Errr", met a jour LD15..LD13 et donne l'indice en Mode 1
                Disp3 <= CHAR_E;
                Disp2 <= CHAR_R;
                Disp1 <= CHAR_R;
                Disp0 <= CHAR_R;
                LD(15 downto 13) <= lives_leds;
                if mode = '1' then
                    LD(7 downto 0) <= hint_reg;
                end if;

            when S_GAME_OVER =>
                -- Affiche "OuEr" et eteint toutes les DEL
                Disp3 <= CHAR_0;
                Disp2 <= CHAR_V;
                Disp1 <= CHAR_E;
                Disp0 <= CHAR_R;
                LD    <= (others => '0');

            when S_SCORE =>
                -- Affiche "ScXX" (ou "ScXXX" si >= 100) et eteint toutes les DEL
                if score_h = 0 then
                    Disp3 <= CHAR_5;
                    Disp2 <= CHAR_C;
                    Disp1 <= '0' & std_logic_vector(score_t);
                    Disp0 <= '0' & std_logic_vector(score_u);
                else
                    Disp4 <= CHAR_5;
                    Disp3 <= CHAR_C;
                    Disp2 <= '0' & std_logic_vector(score_h);
                    Disp1 <= '0' & std_logic_vector(score_t);
                    Disp0 <= '0' & std_logic_vector(score_u);
                end if;
                LD <= (others => '0');
        end case;
    end process;

end Behavioral;
