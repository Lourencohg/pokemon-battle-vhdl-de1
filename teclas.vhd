
--   W = cima   S = baixo   A = esquerda   D = direita
--   Z ou ENTER = confirma (botao A)       X ou BACKSPACE = volta (botao B)

library ieee;
use ieee.std_logic_1164.all;

entity teclas is
  port (
    clock    :in  std_logic;                      -- 50 MHz
    mcode    :in  std_logic_vector(7 downto 0);   -- saida do bloco Teclado
    cima     :out std_logic;
    baixo    :out std_logic;
    esq      :out std_logic;
    dir      :out std_logic;
    confirma :out std_logic;
    volta    :out std_logic
  );
end entity;



architecture rtl of teclas is
  constant K_W     : std_logic_vector(7 downto 0) := x"1D";
  constant K_S     : std_logic_vector(7 downto 0) := x"1B";
  constant K_A     : std_logic_vector(7 downto 0) := x"1C";
  constant K_D     : std_logic_vector(7 downto 0) := x"23";
  constant K_Z     : std_logic_vector(7 downto 0) := x"1A";
  constant K_ENTER : std_logic_vector(7 downto 0) := x"5A";
  constant K_X     : std_logic_vector(7 downto 0) := x"22";
  constant K_BKSP  : std_logic_vector(7 downto 0) := x"66";

  signal s1, s2   : std_logic_vector(7 downto 0) := (others => '0');
  signal atual    : std_logic_vector(7 downto 0) := (others => '0');
  signal anterior : std_logic_vector(7 downto 0) := (others => '0');
begin

  process(clock)
    variable nova : boolean;
  begin
    if rising_edge(clock) then
      -- sincronizacao (mudanca de dominio de clock)
      s1 <= mcode;
      s2 <= s1;
      -- so aceita o valor se ficou igual por 2 ciclos seguidos
      if s1 = s2 then
        atual <= s2;
      end if;
      anterior <= atual;

      nova := (atual /= anterior) and (atual /= x"00");

      cima     <= '0';
      baixo    <= '0';
      esq      <= '0';
      dir      <= '0';
      confirma <= '0';
      volta    <= '0';
      if nova then
			if atual = K_W then 
				cima <= '1'; 
			end if;
			
			if atual = K_S then 
				baixo <= '1'; 
			end if;
			
			if atual = K_A then 
				esq <= '1'; 
			end if;
			
			if atual = K_D then dir <= '1'; 
			end if;
			
			if atual = K_Z or atual = K_ENTER then 
				confirma <= '1'; 
			end if;
			
			if atual = K_X or atual = K_BKSP  then 
				volta <= '1'; 
			end if;
   
			end if;

		end if;

	 end process;

end architecture;
