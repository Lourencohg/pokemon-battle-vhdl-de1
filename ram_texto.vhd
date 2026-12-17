library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity ram_texto is
  generic (mif : string := "texto.mif");
  port (
    clock    : in  std_logic;
    -- escrita
    we       : in  std_logic;
    end_esc  : in  std_logic_vector(7 downto 0);
    dado_esc : in  std_logic_vector(5 downto 0);
    -- leitura
    end_lei  : in  std_logic_vector(7 downto 0);
    dado_lei : out std_logic_vector(5 downto 0)
  );
end entity;

architecture rtl of ram_texto is
  type t_ram is array (0 to 255) of std_logic_vector(5 downto 0);
  signal ram : t_ram;
  attribute ram_init_file : string;
  attribute ram_init_file of ram : signal is mif;
begin
  process(clock)
  begin
    if rising_edge(clock) then
      if we = '1' then
        ram(to_integer(unsigned(end_esc))) <= dado_esc;
      end if;
      dado_lei <= ram(to_integer(unsigned(end_lei)));
    end if;
  end process;
end architecture;
