----------------------------------------------------------------------------------
-- INF1500 - Laboratoire 5
-- Module : Main (Top-Level Design)
-- Description : Interconnexion des 5 modules du systeme :
--               debounce, pulse_gen, rng, FSM_CORE et gestAffichage.
--               Le parametre generique SIM_MODE permet de contourner debounce
--               lors des simulations comportementales completes.
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;

entity Main is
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
end Main;

architecture Structural of Main is

    component debounce is
        Generic (
            counter_size : INTEGER := 19
        );
        Port (
            clk    : in  STD_LOGIC;
            button : in  STD_LOGIC;
            result : out STD_LOGIC
        );
    end component;

    component pulse_gen is
        Port (
            clk       : in  STD_LOGIC;
            btn_in    : in  STD_LOGIC;
            pulse_out : out STD_LOGIC
        );
    end component;

    component rng is
        Port (
            clk   : in  STD_LOGIC;
            seed  : in  STD_LOGIC_VECTOR (7 downto 0);
            load  : in  STD_LOGIC;
            value : out STD_LOGIC_VECTOR (15 downto 0)
        );
    end component;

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

    component gestAffichage is
        Port (
            CLK       : in  STD_LOGIC;
            DISP0     : in  STD_LOGIC_VECTOR (4 downto 0);
            DISP1     : in  STD_LOGIC_VECTOR (4 downto 0);
            DISP2     : in  STD_LOGIC_VECTOR (4 downto 0);
            DISP3     : in  STD_LOGIC_VECTOR (4 downto 0);
            DISP4     : in  STD_LOGIC_VECTOR (4 downto 0);
            DISP5     : in  STD_LOGIC_VECTOR (4 downto 0);
            DISP6     : in  STD_LOGIC_VECTOR (4 downto 0);
            DISP7     : in  STD_LOGIC_VECTOR (4 downto 0);
            SEVEN_SEG : out STD_LOGIC_VECTOR (7 downto 0);
            AN        : out STD_LOGIC_VECTOR (7 downto 0)
        );
    end component;

    signal s_btnc_debounced : STD_LOGIC := '0';
    signal s_ok_pulse       : STD_LOGIC := '0';
    signal s_seed_cnt       : unsigned(7 downto 0) := (others => '0');
    signal s_rng_val        : STD_LOGIC_VECTOR(15 downto 0);

    signal s_disp0, s_disp1, s_disp2, s_disp3 : STD_LOGIC_VECTOR(4 downto 0);
    signal s_disp4, s_disp5, s_disp6, s_disp7 : STD_LOGIC_VECTOR(4 downto 0);

begin

    -- Compteur libre pour initialiser la graine du RNG lors d'un reset (BTNU)
    process(CLK)
    begin
        if rising_edge(CLK) then
            s_seed_cnt <= s_seed_cnt + 1;
        end if;
    end process;

    -- Filtre anti-rebond sur BTNC (desactive en mode simulation si SIM_MODE = TRUE)
    GEN_DEBOUNCE_REAL : if not SIM_MODE generate
        U_DEBOUNCE : debounce
            generic map (
                counter_size => 19
            )
            port map (
                clk    => CLK,
                button => BTNC,
                result => s_btnc_debounced
            );
    end generate;

    GEN_DEBOUNCE_SIM : if SIM_MODE generate
        s_btnc_debounced <= BTNC;
    end generate;

    -- Generateur de pulsion unique sur le signal debounced de BTNC
    U_PULSE_GEN : pulse_gen
        port map (
            clk       => CLK,
            btn_in    => s_btnc_debounced,
            pulse_out => s_ok_pulse
        );

    -- Generateur de nombres pseudo-aleatoires (LFSR 16 bits)
    U_RNG : rng
        port map (
            clk   => CLK,
            seed  => std_logic_vector(s_seed_cnt),
            load  => BTNU,
            value => s_rng_val
        );

    -- Machine a etats principale du jeu
    U_FSM_CORE : FSM_CORE
        port map (
            CLK   => CLK,
            RST   => BTNU,
            OK    => s_ok_pulse,
            L     => BTNL,
            R     => BTNR,
            sw    => SW,
            rng   => s_rng_val,
            Disp0 => s_disp0,
            Disp1 => s_disp1,
            Disp2 => s_disp2,
            Disp3 => s_disp3,
            Disp4 => s_disp4,
            Disp5 => s_disp5,
            Disp6 => s_disp6,
            Disp7 => s_disp7,
            LD    => LD
        );

    -- Gestionnaire des 8 afficheurs 7-segments
    U_GEST_AFFICHAGE : gestAffichage
        port map (
            CLK       => CLK,
            DISP0     => s_disp0,
            DISP1     => s_disp1,
            DISP2     => s_disp2,
            DISP3     => s_disp3,
            DISP4     => s_disp4,
            DISP5     => s_disp5,
            DISP6     => s_disp6,
            DISP7     => s_disp7,
            SEVEN_SEG => SEVEN_SEG,
            AN        => AN
        );

end Structural;
