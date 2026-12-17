-- Teclas: W/A/S/D movem o cursor (grade 2x2), Z/Enter confirma, X/Backspace volta.

-- acao_tipo: "00" = golpe (acao_golpe = 0..3), "01" = item (0 Pocao, 1 Reviver),
--            "10" = trocar Pokemon, "11" = fugir
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pokedexpkg.all;
use work.textospkg.all;

ENTITY fsm_menu IS
PORT (
	clock       :IN  std_logic;                     -- 50 MHz
    
	cima        :IN  std_logic; --
	baixo       :IN  std_logic;
	esq         :IN  std_logic;
	dir         :IN  std_logic;
	confirma    :IN  std_logic;
	volta       :IN  std_logic;
   -- do bloco batalha
    
	pede_acao   :IN  std_logic;                     -- '1' = esperando a escolha do jogador
	jog_sel     :IN  std_logic;                     -- Pokemon do jogador em campo
	msg_req     :IN  std_logic;                     -- pulso: mostrar msg
	msg_tela    :IN  std_logic_vector(3 downto 0);  -- TL_xxx
	msg_pk      :IN  std_logic_vector(1 downto 0);  -- Pokemon (indice da pokedex)
	msg_golpe   :IN  std_logic_vector(1 downto 0);  -- golpe (0..3) do Pokemon
	msg_inim    :IN  std_logic;                     -- '1' = Pokemon do oponente
	msg_arg     :IN  std_logic_vector(5 downto 0); 
	pocoes      :IN  std_logic_vector(1 downto 0);  -- quantidades (tela da mochila)
	revivers    :IN  std_logic_vector(1 downto 0);
 
	--
	acao_valida :OUT std_logic;                     -- pulso de 1 ciclo
	acao_tipo   :OUT std_logic_vector(1 downto 0);
	acao_golpe  :OUT std_logic_vector(1 downto 0);
	msg_ok      :OUT std_logic;                     --aperto do Z na msg
	 
	--Renderer
	divisoria   :OUT std_logic;
	texto_we    :OUT std_logic;
	texto_end   :OUT std_logic_vector(7 downto 0);
	texto_dado  :OUT std_logic_vector(5 downto 0)
  );
  
END entity;

architecture rtl of fsm_menu is

  type t_tela   is (T_MENU, T_GOLPES, T_FUGIR, T_MOCHILA, T_BATALHA);
  type t_estado is (E_MENSAGEM, E_MENU, E_GOLPES, E_MOCHILA, E_LOCAL);
  type t_fase   is (W_LIMPA, W_CAMPOS);
  type t_fonte  is (F_NADA, F_MSG, F_NOME, F_GOLPE, F_CHAR);

  -- um campo de texto de uma tela
  type t_campo is record
    fonte : t_fonte;
    idx   : natural range 0 to 63;   -- mensagem, golpe ou codigo do caractere
    lin   : natural range 0 to 5;    -- linha dentro da caixa (1 e 3 sao as de texto)
    col   : natural range 0 to 31;
    tam   : natural range 0 to 26;
  end record;

  constant NADA : t_campo := (F_NADA, 0, 0, 0, 0);
  constant C_X    : natural := 56;   -- 'X'
  constant C_ZERO : natural := 16;   -- '0'

  function msg(m : natural; l : natural; c : natural) return t_campo is
  begin
    return (F_MSG, m, l, c, MSG_TAM(m));
  end function;

  -- k-esimo campo da tela
  --   cm/cg = cursores, pk = Pokemon do texto, g = golpe, inim = oponente, tl = TL_xxx
  function campo(tela : t_tela; k : natural; cm, cg : unsigned(1 downto 0); cb : std_logic;
                 pk : natural; g : natural; inim : std_logic; tl : natural; arg : natural;
                 npoc, nrev : natural) return t_campo is
    variable n  : natural range 0 to 10;    -- tamanho do nome
    variable ni : natural range 0 to 31;    -- coluna depois de "<NOME> [INIMIGO]"
  begin
    n := NOME_TAM(pk);
    if inim = '1' then ni := 3 + n + 8; else ni := 3 + n; end if;

    case tela is
      when T_MENU =>
        case k is
          when 0 => return msg(M_O_QUE_VAI, 1, 2);
          
			 when 1 => return msg(M_FAZER,     3, 2);
          
			 when 2 => return msg(M_LUTAR,     1, 14);
          
			 when 3 => return msg(M_MOCHILA,   1, 22);
          
			 when 4 => return msg(M_POKEMON,   3, 14);
			 
          when 5 => return msg(M_FUGIR,     3, 22);
          when 6 => return (F_CHAR, C_CURSOR, 1 + 2 * to_integer(cm(1 downto 1)),
                            13 + 8 * to_integer(cm(0 downto 0)), 1);
          when others => return NADA;
        end case;

      when T_GOLPES =>
        if k <= 3 then
          return (F_GOLPE, k, 1 + 2 * (k / 2), 3 + 14 * (k mod 2), GOLPE_TAM(pk, k));
        elsif k = 4 then
          return (F_CHAR, C_CURSOR, 1 + 2 * to_integer(cg(1 downto 1)),
                  2 + 14 * to_integer(cg(0 downto 0)), 1);
        else
          return NADA;
        end if;

      when T_FUGIR =>
        case k is
          when 0 => return msg(M_NAO_FUGIR1, 1, 2);
          when 1 => return msg(M_NAO_FUGIR2, 3, 2);
          when others => return NADA;
        end case;

      when T_MOCHILA =>                       -- >POCAO    X2 / REVIVER  X1
        case k is
          when 0 => return msg(M_POCAO,   1, 3);
          when 1 => return (F_CHAR, C_X, 1, 12, 1);
          when 2 => return (F_CHAR, C_ZERO + npoc, 1, 13, 1);
          when 3 => return msg(M_REVIVER, 3, 3);
          when 4 => return (F_CHAR, C_X, 3, 12, 1);
          when 5 => return (F_CHAR, C_ZERO + nrev, 3, 13, 1);
          when 6 => if cb = '0' then 
								return (F_CHAR, C_CURSOR, 1, 2, 1);
                    else 
								return (F_CHAR, C_CURSOR, 3, 2, 1); 
						  end if;
						  
          when others => return NADA;
        END CASE;

      when T_BATALHA =>
        case tl is
          when TL_USOU =>                       -- <NOME> [INIMIGO] USOU / <GOLPE>!
            case k is
              when 0 => return (F_NOME, 0, 1, 2, n);
              when 1 => if inim = '1' then 
									return msg(M_INIMIGO, 1, 3 + n);
                        else 
									return msg(M_USOU, 1, 3 + n); 
								end if;
								
              when 2 => if inim = '1' then 
									return msg(M_USOU, 1, ni);
                        else 
									return NADA; 
								end if;
								
              when 3 => return (F_GOLPE, g, 3, 2, GOLPE_TAM(pk, g));
              
				  when 4 => return (F_CHAR, C_EXCL, 3, 2 + GOLPE_TAM(pk, g), 1);
              
				  when others => return NADA;
            end case;
				
          when TL_DESMAIOU =>                   -- <NOME> [INIMIGO] / DESMAIOU!
            case k is
              when 0 => return (F_NOME, 0, 1, 2, n);
              when 1 => return msg(M_DESMAIOU, 3, 2);
              when 2 => if inim = '1' then return msg(M_INIMIGO, 1, 3 + n);
                        else return NADA; end if;
              when others => return NADA;
            end case;
				
			
          when TL_ENVIOU =>                     -- O OPONENTE ENVIOU / <NOME>!
            case k is
              when 0 => return msg(M_ENVIOU, 1, 2);
              when 1 => return (F_NOME, 0, 3, 2, n);
              when 2 => return (F_CHAR, C_EXCL, 3, 2 + n, 1);
              when others => return NADA;
            END CASE;
         
			WHEN TL_VAI =>                        -- VAI, <NOME>!
            case k Is
              when 0 => return msg(M_VAI, 1, 2);
              when 1 => return (F_NOME, 0, 1, 7, n);
              when 2 => return (F_CHAR, C_EXCL, 1, 7 + n, 1);
              when others => return NADA;
            end case;
          
			 when TL_FRASE =>                      -- MSGS(arg)
            IF k = 0 THEN 
					RETURN msg(arg, 1, 2); 
				else 
					return NADA; 
				end if;
          
			 when TL_NOME_MSG =>                   -- <NOME> [INIMIGO] / MSGS(arg)
            case k is
              when 0 => return (F_NOME, 0, 1, 2, n);
              when 1 => return msg(arg, 3, 2);
              when 2 => if inim = '1' then 
									return msg(M_INIMIGO, 1, 3 + n);

								else return NADA; 
								
								end if;
              when others => return NADA;
            end case;
          when TL_NAO_PODE =>                   -- <NOME> / NAO PODE LUTAR!
            case k is
              when 0 => return (F_NOME, 0, 1, 2, n);
              when 1 => return msg(M_NAO_PODE, 3, 2);
              when others => return NADA;
            end case;
          when others =>                        -- telas de uma frase so
            if k = 0 then
              case tl is
                when TL_ERROU   => return msg(M_ERROU, 1, 2);
                when TL_NADA    => return msg(M_NADA, 1, 2);
                when TL_CRITICO => return msg(M_CRITICO, 1, 2);
                when TL_SUPER   => return msg(M_SUPER, 1, 2);
                when TL_POUCO   => return msg(M_POUCO, 1, 2);
                when TL_VENCEU  => return msg(M_VENCEU, 1, 2);
                when TL_PERDEU  => return msg(M_PERDEU, 1, 2);
                when others     => return NADA;
              end case;
            else
              return NADA;
            end if;
        end case;
    end case;
  end function;

  -- i-esimo caractere de um campo
  function caractere(c : t_campo; i : natural; pk : natural) return natural is
  begin
    case c.fonte is
      when F_MSG   => return MSGS(c.idx)(i);
      when F_NOME  => if i <= 9 then return NOMES(pk)(i); else return 0; end if;
      when F_GOLPE => if i <= 11 then return NOMES_GOLPE(pk, c.idx)(i); else return 0; end if;
      when F_CHAR  => return c.idx;
      when F_NADA  => return 0;
    end case;
  end function;

  signal estado    : t_estado := E_MENSAGEM;
  signal tela      : t_tela   := T_BATALHA;
  signal cm, cg    : unsigned(1 downto 0) := "00";
  signal cb        : std_logic := '0';               -- cusor da mochila
  signal t_arg     : natural range 0 to 63 := 0;
  signal p_arg     : natural range 0 to 63 := 0;
  signal tipo_r    : std_logic_vector(1 downto 0) := "00";
  signal golpe_r   : std_logic_vector(1 downto 0) := "00";

  -- Pokemon / golpe / oponente / tela usados no texto da tela atual
  signal t_pk      : natural range 0 to N_POKEMON - 1 := 0;
  signal t_g       : natural range 0 to 3 := 0;
  signal t_inim    : std_logic := '0';
  signal t_tl      : natural range 0 to 15 := 0;

  
  -- pedidos guardados (a ideia é não se perder)
  signal pend_msg  : std_logic := '0';
  signal pend_menu : std_logic := '0';
  signal p_tl      : natural range 0 to 15 := 0;
  signal p_pk      : natural range 0 to 3 := 0;
  signal p_g       : natural range 0 to 3 := 0;
  signal p_inim    : std_logic := '0';
  signal pede_ant  : std_logic := '0';

  -- escritor de telas
  signal w_ativo   : std_logic := '0';
  signal w_fase    : t_fase := W_LIMPA;
  signal w_end     : natural range 0 to 255 := 0;
  signal w_k       : natural range 0 to 7 := 0;
  signal w_i       : natural range 0 to 31 := 0;

  signal pk_campo  : natural range 0 to N_POKEMON - 1;

begin

  pk_campo <= TIME_JOGADOR(0) when jog_sel = '0' else TIME_JOGADOR(1);

  process(clock)
    variable c : t_campo;
    procedure desenhar(t : t_tela) is
    begin
      tela    <= t;
      w_ativo <= '1';
      w_fase  <= W_LIMPA;
      w_end   <= 0;
    end procedure;
  begin
    if rising_edge(clock) THEN
      texto_we    <= '0';
      acao_valida <= '0';
      msg_ok      <= '0';

      -- P/ guarda pedidos da batalha -> talvez possa tirar isso depois
      pede_ant <= pede_acao;
      
		IF msg_req = '1' THEN
        pend_msg <= '1';
        p_tl   <= to_integer(unsigned(msg_tela));
        p_pk   <= to_integer(unsigned(msg_pk));
        p_g    <= to_integer(unsigned(msg_golpe));
        p_inim <= msg_inim;
        p_arg  <= to_integer(unsigned(msg_arg));
      END IF;
		
      If pede_acao = '1' and pede_ant = '0' then
        pend_menu <= '1';
      end if;

      if w_ativo = '1' then
        --
        case w_fase is
          when W_LIMPA =>
            texto_we   <= '1';
            texto_end  <= std_logic_vector(to_unsigned(w_end, 8));
            texto_dado <= (others => '0');
            
				if w_end = 255 then
              w_fase <= W_CAMPOS;
              w_k <= 0;
              w_i <= 0;
            else
              w_end <= w_end + 1;
            
				end if;

				
          when W_CAMPOS =>
            c := campo(tela, w_k, cm, cg, cb, t_pk, t_g, t_inim, t_tl, t_arg,
                       to_integer(unsigned(pocoes)), to_integer(unsigned(revivers)));
            
				if c.fonte = F_NADA and w_k >= 5 then
              w_ativo <= '0';                         -- tela pronta
            
				elsif w_i >= c.tam then
              w_i <= 0;                               -- proximo campo
              if w_k = 7 then w_ativo <= '0'; else w_k <= w_k + 1; end if;
            
				else
              texto_we   <= '1';
              texto_end  <= std_logic_vector(to_unsigned(c.lin, 3)) &
                            std_logic_vector(to_unsigned(c.col + w_i, 5));
              texto_dado <= std_logic_vector(to_unsigned(caractere(c, w_i, t_pk), 6));
              w_i <= w_i + 1;
            
				end if;

			end case;

		elsif pend_msg = '1' then
			-- mensagem pedida pela batalha
			pend_msg <= '0';
			t_tl   <= p_tl;
			t_pk   <= p_pk;
			t_g    <= p_g;
			t_inim <= p_inim;
			t_arg  <= p_arg;
			estado <= E_MENSAGEM;
			desenhar(T_BATALHA);

		elsif pend_menu = '1' then
        -- ação do jog
        pend_menu <= '0';
        cm <= "00";
        t_pk <= pk_campo;
        estado <= E_MENU;
        desenhar(T_MENU);

      else
        -- teclas
        case estado is
          when E_MENSAGEM =>
            if confirma = '1' then
              msg_ok <= '1';
            end if;

          when E_MENU =>
            if esq = '1' then cm(0) <= '0'; desenhar(T_MENU); 
				end if;
				
            if dir = '1' then cm(0) <= '1'; desenhar(T_MENU); 
				end if;
				
            if cima = '1' then cm(1) <= '0'; desenhar(T_MENU); 
				end if;
				
            if baixo = '1' then cm(1) <= '1'; desenhar(T_MENU); 
				end if;
				
            if confirma = '1' then
              case cm is
                when "00" =>                           -- LUTAR
                  t_pk <= pk_campo;
                  estado <= E_GOLPES;
                  desenhar(T_GOLPES);
						
                when "01" =>                           -- MOCHILA
                  cb <= '0';
                  estado <= E_MOCHILA;
                  desenhar(T_MOCHILA);
						
                when "10" =>                           -- POKEMON (troca)
                  acao_valida <= '1'; tipo_r <= "10";
                  estado <= E_MENSAGEM;                -- a batalha responde
                when others =>        
					 -- FUGIR
                  acao_valida <= '1'; tipo_r <= "11";
                  estado <= E_LOCAL;
                  desenhar(T_FUGIR);
              END CASE;
            end if;

			when E_GOLPES =>
				if esq = '1' then cg(0) <= '0'; desenhar(T_GOLPES); end if;
            if dir = '1' then cg(0) <= '1'; desenhar(T_GOLPES); end if;
            if cima = '1' then cg(1) <= '0'; desenhar(T_GOLPES); end if;
            if baixo = '1' then cg(1) <= '1'; desenhar(T_GOLPES); end if;
            if volta = '1' then
					estado <= E_MENU;
					desenhar(T_MENU);
            elsif confirma = '1' then
					acao_valida <= '1';
					tipo_r      <= "00";
					golpe_r     <= std_logic_vector(cg);
					estado <= E_MENSAGEM;                    -- a batalha responde
            end if;

          
			when E_MOCHILA =>
				if cima = '1' then cb <= '0'; desenhar(T_MOCHILA); end if;
            if baixo = '1' then cb <= '1'; desenhar(T_MOCHILA); end if;
            if volta = '1' then
					estado <= E_MENU;
					desenhar(T_MENU);
            elsif confirma = '1' then
					acao_valida <= '1';
					tipo_r      <= "01";
					golpe_r     <= '0' & cb;
					estado <= E_MENSAGEM;                    -- Resposta da batalha
            end if;

          when E_LOCAL =>                              -- "Run away fast as you can" não da para fugir bebê
            if confirma = '1' or volta = '1' then
              estado <= E_MENU;
              desenhar(T_MENU);
            end if;

			end case;
    
		end if;
    
	 end if;
	 
  end process;

  acao_tipo  <= tipo_r;
  acao_golpe <= golpe_r;
  divisoria  <= '1' when tela = T_MENU else '0';

end architecture;
