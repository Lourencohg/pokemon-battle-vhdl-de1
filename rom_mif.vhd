-- rom_mif.vhd - ROM generica inicializada por arquivo .mif

-- O arquivo .mif deve estar na pasta do projeto do Quartus.
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity rom_mif is
  generic (
    largura_dado : integer := 4;          -- bits por palavra
    bits_end     : integer := 14;         -- 2^bits_end enderecos
    mif          : string  := "sprites.mif"
  );
  port (
    clock    :in  std_logic;
    endereco :in  std_logic_vector(bits_end - 1 downto 0);
    dado     :out std_logic_vector(largura_dado - 1 downto 0)
  );
end entity;

architecture rtl of rom_mif is
  constant N_END : integer := 2**bits_end;
  type t_rom is array (0 to N_END - 1) of std_logic_vector(largura_dado - 1 downto 0);
  signal rom : t_rom;
  attribute ram_init_file : string;
  attribute ram_init_file of rom : signal is mif;
begin
  process(clock)
  begin
    if rising_edge(clock) then
      dado <= rom(to_integer(unsigned(endereco)));
    end if;
  end process;
end architecture;
