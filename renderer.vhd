library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pokedexpkg.all;
use work.textospkg.all;    -- siglas de status (ENV, DOR, PAR)
use work.spritespkg.all;   -- SPR_Y: altura de cada sprite (gerado por gerar_sprites.py)

ENTITY renderer IS
  PORT (
    clock      :in  std_logic;                     -- 50 MHz
    x          :in  std_logic_vector(9 downto 0);
    y          :in  std_logic_vector(9 downto 0);
    video_on   :in  std_logic;
    hs_in      :in  std_logic;
    vs_in      :in  std_logic;
    -- estado do jogo
    
	 jog_sel    :in  std_logic;                     -- Pokemon do jogador em campo (0/1)
    op_sel     :in  std_logic;                     -- Pokemon do oponente em campo (0/1)
    hp_jog     :in  std_logic_vector(8 downto 0);  -- HP atual do jogador em campo
    hp_op      :in  std_logic_vector(8 downto 0);  -- HP atual do oponente em campo
    st_jog     :in  std_logic_vector(1 downto 0) := "00";  -- status: 01 ENV, 10 DOR, 11 PAR
    st_op      :in  std_logic_vector(1 downto 0) := "00";
    divisoria  :in  std_logic := '1';              -- '1' = mostra a divisoria do menu
    -- escrita na caixa de texto
    -- (podem ficar desligadas por enquanto: valem '0' se nao forem ligadas)
    
	 
	 texto_we   :in  std_logic := '0';
    texto_end  :in  std_logic_vector(7 downto 0) := (others => '0');  -- linha(2..0) & coluna(4..0)
    texto_dado :in  std_logic_vector(5 downto 0) := (others => '0');  -- codigo do caractere (ASCII-32)
    -- VGA
	 
	 
    vga_R      :out std_logic_vector(3 downto 0);
    vga_G      :out std_logic_vector(3 downto 0);
    vga_B      :out std_logic_vector(3 downto 0);
    vga_hs     :out std_logic;
    vga_vs     :out std_logic
  );
end entity;

architecture rtl of renderer is
  -- Area do jogo na tela 640x480
  constant OFS_X : integer := 80;
  constant OFS_Y : integer := 80;

  
  -- Sprites
  -- x fixo; a altura (y) de cada sprite vem de SPR_Y no pacote spritespkg
  constant OP_X  : integer := 144;
  constant JOG_X : integer := 40;
  consTANt TAM   : integer := 64;

  
  -- Plataformas: elipses com raio_x = 4 * raio_y  ->  dx^2 + 16*dy^2 <= raio_x^2
  constant OP_CX  : integer := 176; constant OP_CY  : integer := 62;  constant OP_RX  : integer := 40;
  
  constant JOG_CX : integer := 72;  constant JOG_CY : integer := 110; constant JOG_RX : integer := 56;

  -- Caixas de informacao
  constant IO_X0 : integer := 8;   constant IO_X1 : integer := 111;
  constant IO_Y0 : integer := 8;   constant IO_Y1 : integer := 39;
  constant IJ_X0 : integer := 128; constant IJ_X1 : integer := 231;
  constant IJ_Y0 : integer := 72;  constant IJ_Y1 : integer := 111;

  -- Barras de HP (moldura; o preenchimento fica 1 pixel para dentro, 48 x 3)
  constant BO_X0 : integer := 43;  constant BO_Y0 : integer := 26;
  constant BJ_X0 : integer := 163; constant BJ_Y0 : integer := 90;
  constant BARRA : integer := 48;

  -- Caixa de texto
  constant CAIXA_Y : integer := 112;

  -- Cores (RRRRGGGGBBBB)
  constant COR_FUNDO      : std_logic_vector(11 downto 0) := x"EFD";
  constant COR_PLATAFORMA : std_logic_vector(11 downto 0) := x"AC7";
  constant COR_BORDA      : std_logic_vector(11 downto 0) := x"CCC";
  constant COR_CAIXA      : std_logic_vector(11 downto 0) := x"246";
  constant COR_INFO       : std_logic_vector(11 downto 0) := x"FFE";
  constant COR_ESCURO     : std_logic_vector(11 downto 0) := x"333";
  constant COR_BARRA_VAZ  : std_logic_vector(11 downto 0) := x"555";
  constant COR_VERDE      : std_logic_vector(11 downto 0) := x"5E7";
  constant COR_AMARELO    : std_logic_vector(11 downto 0) := x"EC2";
  constant COR_VERMELHO   : std_logic_vector(11 downto 0) := x"E33";
  constant COR_BRANCO     : std_logic_vector(11 downto 0) := x"FFF";
  CONSTANT COR_PRETO      : std_logic_vector(11 downto 0) := x"000";

  -- Codigos de caractere usados no HUD (ASCII - 32)
  constant C_H     : integer := 40;  -- 'H'
  constant C_P     : integer := 48;  -- 'P'
  constant C_BARRA : integer := 15;  -- '/'
  constant C_ZERO  : integer := 16;  -- '0'

  type t_dig is array (0 to 2) of integer range 0 to 9;

  -- binario (0..511) -> 3 digitos decimais (algoritmo double dabble)
  function para_bcd(n : integer range 0 to 511) return t_dig is
    variable bin : unsigned(8 downto 0);
    variable bcd : unsigned(11 downto 0) := (others => '0');
    variable r   : t_dig;
  begin
    bin := to_unsigned(n, 9);
    for i in 8 downto 0 loop
      
		if bcd(3 downto 0)  > 4 then bcd(3 downto 0)  := bcd(3 downto 0)  + 3; 
		end if;
      
		if bcd(7 downto 4)  > 4 then bcd(7 downto 4)  := bcd(7 downto 4)  + 3; 
		end if;
      
		if bcd(11 downto 8) > 4 then bcd(11 downto 8) := bcd(11 downto 8) + 3; 
		end if;
      
		bcd := bcd(10 downto 0) & bin(i);
    end loop;
    r(0) := to_integer(bcd(11 downto 8));   -- centenas
    r(1) := to_integer(bcd(7 downto 4));    -- dezenas
    r(2) := to_integer(bcd(3 downto 0));    -- unidades
    return r;
  end function;

  -- ---- dados do HUD (atualizados continuamente) ----
  signal pk_j, pk_o         : integer range 0 to N_POKEMON - 1 := 0;
  signal larg_j, larg_o     : integer range 0 to BARRA := 0;
  signal cor_bj, cor_bo     : std_logic_vector(11 downto 0) := COR_VERDE;
  SIGNAL dig_hp, dig_max    : t_dig := (0, 0, 0);

  -- ---- Estagio 1 ----
  signal e1_gx, e1_gy   : integer range 0 to 255 := 0;
  signal e1_area        : std_logic := '0';
  signal e1_sprite      : std_logic := '0';
  signal e1_slot        : unsigned(1 downto 0) := "00";
  signal end_sprite     : std_logic_vector(13 downto 0) := (others => '0');
  signal end_texto      : std_logic_vector(7 downto 0) := (others => '0');

  -- ---- Estagio 2 ----
  signal e2_area        : std_logic := '0';
  signal e2_sprite      : std_logic := '0';
  signal e2_slot        : unsigned(1 downto 0) := "00";
  signal e2_fundo       : std_logic_vector(11 downto 0) := (others => '0');
  signal e2_dialogo     : std_logic := '0';
  signal e2_char_hud    : integer range 0 to 63 := 0;
  signal e2_px, e2_py   : integer range 0 to 7 := 0;
  signal indice_cor     : std_logic_vector(3 downto 0);
  signal char_ram       : std_logic_vector(5 downto 0);
  signal char_sel       : std_logic_vector(5 downto 0);
  signal end_paleta     : std_logic_vector(5 downto 0);
  signal end_fonte      : std_logic_vector(8 downto 0);


  
  signal e3_area        : std_logic := '0';
  signal e3_usa_sprite  : std_logic := '0';
  signal e3_tem_char    : std_logic := '0';
  signal e3_px          : integer range 0 to 7 := 0;
  signal e3_fundo       : std_logic_vector(11 downto 0) := (others => '0');
  signal e3_cor_texto   : std_logic_vector(11 downto 0) := (others => '0');
  signal cor_paleta     : std_logic_vector(11 downto 0);
  signal linha_fonte    : std_logic_vector(7 downto 0);

  signal hs_atraso, vs_atraso : std_logic_vector(3 downto 0) := (others => '1');
begin

  --Memorias
  rom_sprites : entity work.rom_mif
  
    generic map (largura_dado => 4, bits_end => 14, mif => "sprites.mif")
    port map (clock => clock, endereco => end_sprite, dado => indice_cor);

  rom_paletas : entity work.rom_mif
  
    generic map (largura_dado => 12, bits_end => 6, mif => "paletas.mif")
    port map (clock => clock, endereco => end_paleta, dado => cor_paleta);

  rom_fonte : entity work.rom_mif
  
    generic map (largura_dado => 8, bits_end => 9, mif => "fonte.mif")
    port map (clock => clock, endereco => end_fonte, dado => linha_fonte);

  ram_caixa : entity work.ram_texto
    generic map (mif => "texto.mif")
    port map (clock => clock, we => texto_we, end_esc => texto_end, dado_esc => texto_dado,
              end_lei => end_texto, dado_lei => char_ram);

  end_paleta <= std_logic_vector(e2_slot) & indice_cor;
  char_sel   <= char_ram when e2_dialogo = '1' else std_logic_vector(to_unsigned(e2_char_hud, 6));
  end_fonte  <= char_sel & std_logic_vector(to_unsigned(e2_py, 3));


  -- HUD
  process(clock)
    variable pj, po       : integer range 0 to N_POKEMON - 1;
    variable hj, ho       : integer range 0 to 511;
    variable lj, lo       : integer range 0 to 511;
  begin
    if rising_edge(clock) then
      if jog_sel = '0' then pj := TIME_JOGADOR(0);  else pj := TIME_JOGADOR(1);  end if;
      if op_sel  = '0' then po := TIME_OPONENTE(0); else po := TIME_OPONENTE(1); end if;
      pk_j <= pj;
      pk_o <= po;

      -- HP limitado ao maximo do Pokemon
      hj := to_integer(unsigned(hp_jog));
      ho := to_integer(unsigned(hp_op));
      if hj > POKEDEX(pj).hp_max then hj := POKEDEX(pj).hp_max; end if;
      if ho > POKEDEX(po).hp_max then ho := POKEDEX(po).hp_max; end if;

      -- largura = arredonda para cima (hp * k) / 256  -> sem divisor
      lj := (hj * POKEDEX(pj).k_barra + 255) / 256;
      lo := (ho * POKEDEX(po).k_barra + 255) / 256;
      if lj > BARRA then lj := BARRA; 
		end if;
		
      if lo > BARRA then lo := BARRA; 
		end if;
		
      larg_j <= lj;
      larg_o <= lo;

      -- cor: verde > 50%, amarelo > 20%, vermelho <= 20%
      if    lj > 24 then cor_bj <= COR_VERDE;
      elsif lj > 9  then cor_bj <= COR_AMARELO;
      else               cor_bj <= COR_VERMELHO; 
		end if;
		
      if    lo > 24 then cor_bo <= COR_VERDE;
      elsif lo > 9  then cor_bo <= COR_AMARELO;
      else               cor_bo <= COR_VERMELHO; 
		end if;

      dig_hp  <= para_bcd(hj);
      dig_max <= para_bcd(POKEDEX(pj).hp_max);
    end if;
  end process;

  -- E1: coordenadas do jogo, endereco do sprite e da RAM de texto
  process(clock)
    variable px, py : integer range 0 to 1023;
    variable gx, gy : integer range 0 to 511;
    variable lx, ly : integer range 0 to 63;
    variable slot   : unsigned(1 downto 0);
    variable lin    : integer range 0 to 7;
    variable oy, jy : integer range 0 to 159;
  begin
    if rising_edge(clock) then
      px := to_integer(unsigned(x));
      py := to_integer(unsigned(y));

      e1_area   <= '0';
      e1_sprite <= '0';
      slot := "00";
      lx := 0; ly := 0;
      gx := 0; gy := 0;

      -- altura do sprite em campo de cada lado (cada sprite tem a sua)
      if op_sel  = '0' then oy := SPR_Y(2); else oy := SPR_Y(3); end if;
      if jog_sel = '0' then jy := SPR_Y(0); else jy := SPR_Y(1); end if;

      if video_on = '1' and px >= OFS_X and px < OFS_X + 480 and
         py >= OFS_Y and py < OFS_Y + 320 then
        gx := (px - OFS_X) / 2;
        gy := (py - OFS_Y) / 2;
        e1_area <= '1';

        if gx >= OP_X and gx < OP_X + TAM and gy >= oy and gy < oy + TAM then
          e1_sprite <= '1';
          slot := "1" & op_sel;            -- slots 2/3 = oponente (frente)
          lx := gx - OP_X;  ly := gy - oy;
        elsif gx >= JOG_X and gx < JOG_X + TAM and gy >= jy and gy < jy + TAM and
              gy < CAIXA_Y then                -- a caixa de texto cobre a parte de baixo
          e1_sprite <= '1';
          slot := "0" & jog_sel;           -- slots 0/1 = jogador (costas)
          lx := gx - JOG_X; ly := gy - jy;
        end if;
      end if;

      e1_gx   <= gx;
      e1_gy   <= gy;
      e1_slot <= slot;
      end_sprite <= std_logic_vector(slot) &
                    std_logic_vector(to_unsigned(ly, 6)) &
                    std_logic_vector(to_unsigned(lx, 6));

      -- RAM de texto: linha dentro da caixa (celula 14..19 -> 0..5) e coluna
      if gy >= CAIXA_Y then lin := (gy - CAIXA_Y) / 8; else lin := 0; end if;
      end_texto <= std_logic_vector(to_unsigned(lin, 3)) &
                   std_logic_vector(to_unsigned(gx / 8, 5));
    end if;
  end process;

  -- E2: cor do fundo, barras, caixas e caractere do HUD
  --     (neste ciclo a ROM de sprites e a RAM de texto respondem)
  process(clock)
    variable gx, gy : integer range 0 to 255;
    variable col    : integer range 0 to 31;
    variable lin    : integer range 0 to 31;
    variable dxo, dyo, dxj, dyj : integer range -255 to 255;
    variable cor    : std_logic_vector(11 downto 0);
    variable ch     : integer range 0 to 63;
  begin
    if rising_edge(clock) then
      gx := e1_gx;  gy := e1_gy;
      col := gx / 8; lin := gy / 8;
      dxo := gx - OP_CX;  dyo := gy - OP_CY;
      dxj := gx - JOG_CX; dyj := gy - JOG_CY;

      -- ---------- fundo e caixas ----------
      if gy >= CAIXA_Y then
        if gy < CAIXA_Y + 2 or gy > 157 or gx < 2 or gx > 237 then
          cor := COR_BORDA;
        elsif divisoria = '1' and (gx = 100 or gx = 101) then   -- divisoria do menu
          cor := COR_BORDA;
        else
          cor := COR_CAIXA;
        end if;

      elsif gx >= IO_X0 and gx <= IO_X1 and gy >= IO_Y0 and gy <= IO_Y1 then
        -- caixa de informacao do oponente
        if gx = IO_X0 or gx = IO_X1 or gy = IO_Y0 or gy = IO_Y1 then
          cor := COR_ESCURO;
        elsif gx >= BO_X0 and gx <= BO_X0 + BARRA + 1 and gy >= BO_Y0 and gy <= BO_Y0 + 4 then
          if gx = BO_X0 or gx = BO_X0 + BARRA + 1 or gy = BO_Y0 or gy = BO_Y0 + 4 then
            cor := COR_ESCURO;
          elsif gx - BO_X0 - 1 < larg_o then
            cor := cor_bo;
          else
            cor := COR_BARRA_VAZ;
          end if;
        else
          cor := COR_INFO;
        end if;

      elsif gx >= IJ_X0 and gx <= IJ_X1 and gy >= IJ_Y0 and gy <= IJ_Y1 then
        -- caixa de informacao do jogador
        if gx = IJ_X0 or gx = IJ_X1 or gy = IJ_Y0 or gy = IJ_Y1 then
          cor := COR_ESCURO;
        elsif gx >= BJ_X0 and gx <= BJ_X0 + BARRA + 1 and gy >= BJ_Y0 and gy <= BJ_Y0 + 4 then
          if gx = BJ_X0 or gx = BJ_X0 + BARRA + 1 or gy = BJ_Y0 or gy = BJ_Y0 + 4 then
            cor := COR_ESCURO;
          elsif gx - BJ_X0 - 1 < larg_j then
            cor := cor_bj;
          else
            cor := COR_BARRA_VAZ;
          end if;
        else
          cor := COR_INFO;
        end if;

      elsif dxo * dxo + 16 * dyo * dyo <= OP_RX * OP_RX or
            dxj * dxj + 16 * dyj * dyj <= JOG_RX * JOG_RX then
        cor := COR_PLATAFORMA;
      else
        cor := COR_FUNDO;
      end if;
      e2_fundo <= cor;

      -- ---------- caractere do HUD (celula lin, col) ----------
      ch := 0;
      if lin = 2 and col >= 2 and col <= 11 then
        ch := NOMES(pk_o)(col - 2);                         -- nome do oponente
      elsif lin = 3 and col = 3 then ch := C_H;
      elsif lin = 3 and col = 4 then ch := C_P;
      elsif lin = 10 and col >= 17 and col <= 26 then
        ch := NOMES(pk_j)(col - 17);                        -- nome do jogador
      elsif lin = 11 and col = 18 then ch := C_H;
      elsif lin = 11 and col = 19 then ch := C_P;
      elsif lin = 12 then                                   -- "hhh/mmm"
        case col is
          when 21 => if dig_hp(0) /= 0 then ch := C_ZERO + dig_hp(0); end if;
          when 22 => if dig_hp(0) /= 0 or dig_hp(1) /= 0 then ch := C_ZERO + dig_hp(1); end if;
          when 23 => ch := C_ZERO + dig_hp(2);
          when 24 => ch := C_BARRA;
          when 25 => if dig_max(0) /= 0 then ch := C_ZERO + dig_max(0); end if;
          when 26 => ch := C_ZERO + dig_max(1);
          when 27 => ch := C_ZERO + dig_max(2);
          when others => null;
        end case;
      end if;
      -- sigla do status: oponente na linha 4 (col 9..11), jogador na linha 12 (col 17..19)
      if lin = 4 and col >= 9 and col <= 11 and st_op /= "00" then
        case st_op is
          when "01"   => ch := MSGS(M_SIGLA_ENV)(col - 9);
          when "10"   => ch := MSGS(M_SIGLA_DOR)(col - 9);
          when others => ch := MSGS(M_SIGLA_PAR)(col - 9);
        end case;
      elsif lin = 12 and col >= 17 and col <= 19 and st_jog /= "00" then
        case st_jog is
          when "01"   => ch := MSGS(M_SIGLA_ENV)(col - 17);
          when "10"   => ch := MSGS(M_SIGLA_DOR)(col - 17);
          when others => ch := MSGS(M_SIGLA_PAR)(col - 17);
        end case;
      end if;
      e2_char_hud <= ch;

      if gy >= CAIXA_Y then e2_dialogo <= '1'; else e2_dialogo <= '0'; end if;
      e2_px <= gx mod 8;
      e2_py <= gy mod 8;

      e2_area   <= e1_area;
      e2_sprite <= e1_sprite;
      e2_slot   <= e1_slot;
    end if;
  end process;

  --paleta e fonte respondem neste ciclo; decide sprite e cor do texto
  process(clock)
  begin
    if rising_edge(clock) then
      e3_area  <= e2_area;
      e3_fundo <= e2_fundo;
      e3_px    <= e2_px;

      if e2_sprite = '1' and indice_cor /= "0000" then
        e3_usa_sprite <= '1';
      else
        e3_usa_sprite <= '0';
      end if;

      if char_sel /= "000000" then e3_tem_char <= '1'; else e3_tem_char <= '0'; 
		end if;

      if e2_dialogo = '1' then e3_cor_texto <= COR_BRANCO;
      else                     e3_cor_texto <= COR_ESCURO; 
		end if;
    end if;
  end process;

  --  saida registrada (texto > sprite > fundo)
  process(clock)
    variable cor : std_logic_vector(11 downto 0);
  begin
    if rising_edge(clock) then
      if e3_area = '0' then
        cor := COR_PRETO;
      elsif e3_tem_char = '1' and linha_fonte(7 - e3_px) = '1' then
        cor := e3_cor_texto;
      elsif e3_usa_sprite = '1' then
        cor := cor_paleta;
      else
        cor := e3_fundo;
      end if;
      vga_R <= cor(11 downto 8);
      vga_G <= cor(7 downto 4);
      vga_B <= cor(3 downto 0);

      hs_atraso <= hs_atraso(2 downto 0) & hs_in;
      vs_atraso <= vs_atraso(2 downto 0) & vs_in;
    end if;
  end process;

  vga_hs <= hs_atraso(3);
  vga_vs <= vs_atraso(3);

end architecture;
