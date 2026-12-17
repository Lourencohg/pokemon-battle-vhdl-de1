
-- Saidas para o bloco seguinte (renderer):
--   x, y      : coordenada do pixel visivel (0..639, 0..479)
--   video_on  : '1' quando (x, y) esta na area visivel
--   hs, vs    : pulsos de sincronismo (ainda NAO atrasados)


library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity vga_sync is
  port (
    clock      :in  std_logic;                      -- 50 MHz (PIN_L1)
    pixel_tick :out std_logic;                      -- '1' um ciclo a cada 2 (25 MHz)
    hs         :out std_logic;
    vs         :out std_logic;
    video_on   :out std_logic;
    x          :out std_logic_vector(9 downto 0);   -- 0..639
    y          :out std_logic_vector(9 downto 0)    -- 0..479
  );
end entity;

architecture rtl of vga_sync is
  -- Constantes do VGA (iguais a Pratica 06)
  constant max_contador_h : integer := 800;
  constant max_contador_v : integer := 525;
  constant retrace_H      : integer := 96;
  constant retrace_V      : integer := 2;
  constant backporch      : integer := 48;
  constant topborder      : integer := 33;
  constant inicio_H       : integer := retrace_H + backporch;  -- 144
  constant inicio_V       : integer := retrace_V + topborder;  -- 35

  signal tick           : std_logic := '0';
  signal contador_hsync : integer range 0 to max_contador_h - 1 := 0;
  signal contador_vsync : integer range 0 to max_contador_v - 1 := 0;
begin

  -- Divisor de frequencia: 50 MHz -> habilitacao de 25 MHz
  process(clock)
  begin
    if rising_edge(clock) then
      tick <= not tick;
    end if;
  end process;

  -- Contadores horizontal e vertical (avancam so quando tick = '1')
  process(clock)
  begin
    if rising_edge(clock) then
      if tick = '1' then
        if contador_hsync = max_contador_h - 1 then
          contador_hsync <= 0;
          if contador_vsync = max_contador_v - 1 then
            contador_vsync <= 0;
          else
            contador_vsync <= contador_vsync + 1;
          end if;
        else
          contador_hsync <= contador_hsync + 1;
        end if;
      end if;
    end if;
  end process;

  -- Sincronismos (registrados, ativos em nivel baixo durante o retrace)
  process(clock)
  begin
    if rising_edge(clock) then
      if contador_hsync < retrace_H then hs <= '0'; else hs <= '1'; end if;
      if contador_vsync < retrace_V then vs <= '0'; else vs <= '1'; end if;

      if (contador_hsync >= inicio_H) and (contador_hsync < inicio_H + 640) and
         (contador_vsync >= inicio_V) and (contador_vsync < inicio_V + 480) then
        video_on <= '1';
        x <= std_logic_vector(to_unsigned(contador_hsync - inicio_H, 10));
        y <= std_logic_vector(to_unsigned(contador_vsync - inicio_V, 10));
      else
        video_on <= '0';
        x <= (others => '0');
        y <= (others => '0');
      end if;
    end if;
  end process;

  pixel_tick <= tick;

end architecture;
