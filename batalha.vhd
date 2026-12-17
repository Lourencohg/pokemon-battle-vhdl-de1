-- Nº aleatorios: LFSR de 24 bits que avanca todo ciclo de clock.
--23..16 precisao   15..8 chance do efeito secundario   4..0 fator do dano
--   9..6 critico      13..12 golpe do oponente   14 desempate de velocidade
--   19..18 decisao do oponente   21..20 paralisia   1..0 duracao do sono

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use work.pokedexpkg.all;
use work.textospkg.all;


entity batalha is
  generic (
    DIV_DRENO : natural := 19;
    SEMENTE   : std_logic_vector(23 downto 0) := x"ACE1B5"   -- valor inicial do LFSR (teste)
  );
  port (
    clock       : in  std_logic;                     -- 50 MHz
    chave_reset : in  std_logic := '0';             
    -- do fsm_menu
	 
    acao_valida : in  std_logic;
    acao_tipo   : in  std_logic_vector(1 downto 0);  -- 00 golpe, 01 item, 10 troca
    acao_golpe  : in  std_logic_vector(1 downto 0);  -- golpe 0..3 / item 0 Pocao 1 Reviver
    msg_ok      : in  std_logic;
    
	 -- para o fsm_menu
	 
    pede_acao   : out std_logic;
    msg_req     : out std_logic;
    msg_tela    : out std_logic_vector(3 downto 0);
    msg_pk      : out std_logic_vector(1 downto 0);
    msg_golpe   : out std_logic_vector(1 downto 0);
    msg_inim    : out std_logic;
    msg_arg     : out std_logic_vector(5 downto 0);  -- mensagem (M_xxx) das telas genericas
    -- estado do jogo (renderer, fsm_menu, display)
    jog_sel     : out std_logic;
    op_sel      : out std_logic;
    hp_jog      : out std_logic_vector(8 downto 0);
    hp_op       : out std_logic_vector(8 downto 0);
    st_jog      : out std_logic_vector(1 downto 0);  -- status: 00 nenhum, 01 veneno,
    st_op       : out std_logic_vector(1 downto 0);  --         10 sono, 11 paralisia
    hp_j0       : out std_logic_vector(8 downto 0);
    hp_j1       : out std_logic_vector(8 downto 0);
    st_j0       : out std_logic_vector(1 downto 0);
    st_j1       : out std_logic_vector(1 downto 0);
    pocoes      : out std_logic_vector(1 downto 0);
    revivers    : out std_logic_vector(1 downto 0)
  );
end entity;


architecture rtl of batalha is

  type t_estado is (B_INICIO, B_INICIO2, B_ESPERA_ACAO, B_ACAO_JOG, B_ACAO_OPO, B_ATAQUES,
                    B_ATAQUE, B_ATAQUE2, B_ACERTO, B_DRENO, B_CURA, B_POS_DANO, B_DESMAIO,
                    B_FIM_ATAQUE, B_VEN_J, B_VEN_O, B_NOVO_TURNO, B_ESPERA_Z, B_FIM);
  type t_acao_j is (AJ_GOLPE, AJ_TROCA, AJ_POCAO, AJ_REVIVER);
  type t_acao_o is (AO_GOLPE, AO_TROCA, AO_POCAO);

  type t_hp2 is array (0 to 1) of natural range 0 to 511;
  type t_st2 is array (0 to 1) of natural range 0 to 3;

  constant JOG : std_logic := '0';
  constant OPO : std_logic := '1';
  constant ST_NENHUM : natural := 0;
  constant ST_VENENO : natural := 1;
  constant ST_SONO   : natural := 2;
  constant ST_PAR    : natural := 3;

  signal estado    : t_estado := B_INICIO;
  signal volta     : t_estado := B_INICIO;           -- para onde ir depois do Z
  signal depois    : t_estado := B_VEN_J;            -- para onde ir depois dos ataques

  signal hp_j, hp_o     : t_hp2 := (0, 0);
  signal st_jr, st_or   : t_st2 := (0, 0);
  signal sono_j, sono_o : t_st2 := (0, 0);   -- turnos de sono restantes
  
  signal cj, co         : natural range 0 to 1 := 0;
  signal n_pocao        : natural range 0 to 3 := 2;
  signal n_reviver      : natural range 0 to 3 := 1;
  signal n_pocao_o      : natural range 0 to 3 := 2;

  signal lfsr      : std_logic_vector(23 downto 0) := SEMENTE;
  signal z_pend    : std_logic := '0';

  -- turno
  signal acao_j    : t_acao_j := AJ_GOLPE;
  signal acao_o    : t_acao_o := AO_GOLPE;
  signal g_jog     : natural range 0 to 3 := 0;
  signal g_opo     : natural range 0 to 3 := 0;
  signal atac      : std_logic := JOG;               -- quem ataca (o outro lado sofre)
  signal restam    : natural range 0 to 2 := 0;

  -- ataque atual
  signal dano      : natural range 0 to 511 := 0;    -- pontos de HP a tirar
  signal cura      : natural range 0 to 511 := 0;    -- pontos de HP a devolver
  signal lado_cura : std_logic := JOG;
  signal critico   : std_logic := '0';
  signal efet      : natural range 0 to 3 := 2;
  signal errou     : std_logic := '0';
  signal sec       : std_logic := '0';               -- efeito secundario pendente
  signal ef_golpe  : natural range 0 to 3 := 0;      -- status que o golpe causa
  signal div_cnt   : unsigned(DIV_DRENO downto 0) := (others => '0');

  signal pede_r    : std_logic := '0';
  signal rst_s     : std_logic_vector(2 downto 0) := "000";   -- SW[0] sincronizada

  function pk_de(lado : std_logic; c : natural) return natural is
  begin
    if lado = JOG then return TIME_JOGADOR(c); else return TIME_OPONENTE(c); end if;
  end function;

  function msg_efeito(st : natural) return natural is
  begin
    case st is
      when ST_VENENO => return M_ENVENENADO;
      when ST_SONO   => return M_ADORMECEU;
      when others    => return M_PARALISADO;
    end case;
  end function;

begin

  process(clock)
    variable pa, pd   : natural range 0 to N_POKEMON - 1;  -- dsadsada atacante / denfesnsor
    variable g        : natural range 0 to 3;
    variable ent      : t_entrada_dano;
    variable d        : natural range 0 to 1023;
    variable hpd      : natural range 0 to 511;
    variable outro    : natural range 0 to 1;
    variable mx       : natural range 0 to 511;
    variable vj, vo   : natural range 0 to 255;
    variable st_a     : natural range 0 to 3;               -- status do atacante
    variable st_d     : natural range 0 to 3;               -- status do defender
    variable ok_troca, ok_pocao : boolean;

    -- mostra uma mensagem
    procedure pedir(tl : natural; pk : natural; gg : natural; inim : std_logic; arg : natural) is
    begin
      msg_req   <= '1';
      msg_tela  <= std_logic_vector(to_unsigned(tl, 4));
      msg_pk    <= std_logic_vector(to_unsigned(pk, 2));
      msg_golpe <= std_logic_vector(to_unsigned(gg, 2));
      msg_inim  <= inim;
      msg_arg   <= std_logic_vector(to_unsigned(arg, 6));
      z_pend    <= '0';
    end procedure;

    -- mostra uma mensagem  espera o Z e vai p prox
    procedure mostrar(tl : natural; pk : natural; gg : natural; inim : std_logic; arg : natural;
                      prox : t_estado) is
    begin
      pedir(tl, pk, gg, inim, arg);
      volta  <= prox;
      estado <= B_ESPERA_Z;
    end procedure;

    -- frase simples: "MSGS(m)"
    procedure frase(m : natural; prox : t_estado) is
    begin
      mostrar(TL_FRASE, 0, 0, JOG, m, prox);
    end procedure;

    -- "<NOME> [INIMIGO] / MSGS(m)"
    procedure nome_msg(pk : natural; inim : std_logic; m : natural; prox : t_estado) is
    begin
      mostrar(TL_NOME_MSG, pk, 0, inim, m, prox);
    end procedure;

  begin
    if rising_edge(clock) then
      msg_req <= '0';

      -- LFSR : x^24 + x^23 + x^22 + x^17 + 1
      if lfsr(0) = '1' then
        lfsr <= ('0' & lfsr(23 downto 1)) xor x"E10000";
      else
        lfsr <= '0' & lfsr(23 downto 1);
      end if;

      if msg_ok = '1' then 
			z_pend <= '1'; 
		end if;

      -- SW[0]: sincrniza e detect a subida da chave)
      rst_s <= rst_s(1 downto 0) & chave_reset;

      if rst_s(2) = '0' and rst_s(1) = '1' then
        estado <= B_INICIO;
        pede_r <= '0';

      else
        case estado is

          -- inicio da batalha
          when B_INICIO =>
            hp_j <= (POKEDEX(TIME_JOGADOR(0)).hp_max,  POKEDEX(TIME_JOGADOR(1)).hp_max);
            hp_o <= (POKEDEX(TIME_OPONENTE(0)).hp_max, POKEDEX(TIME_OPONENTE(1)).hp_max);
            st_jr <= (0, 0);  st_or <= (0, 0);
            sono_j <= (0, 0); sono_o <= (0, 0);
            cj <= 0;  co <= 0;
            n_pocao <= 2;  n_reviver <= 1;  n_pocao_o <= 2;
            pede_r <= '0';
            mostrar(TL_ENVIOU, TIME_OPONENTE(0), 0, OPO, 0, B_INICIO2);

          when B_INICIO2 =>
            mostrar(TL_VAI, TIME_JOGADOR(0), 0, JOG, 0, B_NOVO_TURNO);

         -- esperar
          when B_ESPERA_ACAO =>
            if acao_valida = '1' and acao_tipo /= "11" then
              pede_r <= '0';
              outro := 1 - cj;
              mx := POKEDEX(pk_de(JOG, cj)).hp_max;

				  
              -- decisao do oponente
              g_opo  <= to_integer(unsigned(lfsr(13 downto 12)));
              acao_o <= AO_GOLPE;
              if hp_o(co) * 4 < POKEDEX(pk_de(OPO, co)).hp_max then     -- caso HP baixo
                ok_pocao := n_pocao_o > 0;
                ok_troca := hp_o(1 - co) > 0;
                if lfsr(18) = '1' and ok_pocao then
                  acao_o <= AO_POCAO;
                elsif lfsr(19) = '1' and ok_troca then
                  acao_o <= AO_TROCA;
                end if;
              
				  end if;

              case acao_tipo is
                when "00" =>                                     -- golpe
                  acao_j <= AJ_GOLPE;
                  g_jog  <= to_integer(unsigned(acao_golpe));
                  estado <= B_ACAO_JOG;
						
                when "10" =>                                     -- troca
                  if hp_j(outro) = 0 then
                    mostrar(TL_NAO_PODE, pk_de(JOG, outro), 0, JOG, 0, B_NOVO_TURNO);
                  else
                    acao_j <= AJ_TROCA;
                    estado <= B_ACAO_JOG;
                  end if;
						
                when others =>                                   -- item
                  if acao_golpe(0) = '0' then                    -- Pocao
                    if n_pocao = 0 then
                      frase(M_SEM_ITEM, B_NOVO_TURNO);
                    elsif hp_j(cj) >= mx then
                      frase(M_HP_CHEIO, B_NOVO_TURNO);
                    else
                      acao_j <= AJ_POCAO;
                      estado <= B_ACAO_JOG;
                    end if;
                  else                                           -- Reviver
                    if n_reviver = 0 then
                      frase(M_SEM_ITEM, B_NOVO_TURNO);
                    elsif hp_j(outro) > 0 then
                      frase(M_SEM_EFEITO, B_NOVO_TURNO);
                    else
                      acao_j <= AJ_REVIVER;
                      estado <= B_ACAO_JOG;
                    end if;
                  end if;
              end case;
            end if;

          --troca/item do jogador
          when B_ACAO_JOG =>
            outro := 1 - cj;
            case acao_j is
              when AJ_GOLPE =>
                estado <= B_ACAO_OPO;
              when AJ_TROCA =>
                cj <= outro;

                mostrar(TL_VAI, pk_de(JOG, outro), 0, JOG, 0, B_ACAO_OPO);
              when AJ_POCAO =>
                n_pocao <= n_pocao - 1;
                mx := POKEDEX(pk_de(JOG, cj)).hp_max;
                if mx / 2 < mx - hp_j(cj) then 
							cura <= mx / 2; 
					 
					 else cura <= mx - hp_j(cj); 
					 
					 end if;
					 
                lado_cura <= JOG;
                pedir(TL_FRASE, 0, 0, JOG, M_USOU_POCAO);
                volta <= B_ACAO_OPO;
                div_cnt <= (others => '0');
                estado <= B_CURA;
					 
              when AJ_REVIVER =>
                n_reviver <= n_reviver - 1;
                hp_j(outro)  <= POKEDEX(pk_de(JOG, outro)).hp_max / 2;
                st_jr(outro) <= ST_NENHUM;
                nome_msg(pk_de(JOG, outro), JOG, M_REVIVIDO, B_ACAO_OPO);
            end case;

          --troca/item do oponente
          when B_ACAO_OPO =>
            outro := 1 - co;
            case acao_o is
              when AO_GOLPE =>
                estado <= B_ATAQUES;
              when AO_TROCA =>
                co <= outro;
                mostrar(TL_ENVIOU, pk_de(OPO, outro), 0, OPO, 0, B_ATAQUES);
              when AO_POCAO =>
                n_pocao_o <= n_pocao_o - 1;
                mx := POKEDEX(pk_de(OPO, co)).hp_max;
                
					 if mx / 2 < mx - hp_o(co) then 
						cura <= mx / 2; 
					 
					 else 
						cura <= mx - hp_o(co); 
					 
					 end if;
                lado_cura <= OPO;
                pedir(TL_FRASE, 0, 0, JOG, M_OPO_POCAO);
                volta <= B_ATAQUES;
                div_cnt <= (others => '0');
                estado <= B_CURA;
            end case;

          --ataques
          when B_ATAQUES =>
            depois <= B_VEN_J;
            vj := POKEDEX(pk_de(JOG, cj)).velocidade;
            vo := POKEDEX(pk_de(OPO, co)).velocidade;
            if st_jr(cj) = ST_PAR then 
					vj := vj / 4; 
				end if;
            
				if st_or(co) = ST_PAR then 
					vo := vo / 4; 
				end if;
            
				if acao_j = AJ_GOLPE and acao_o = AO_GOLPE then
              restam <= 2;
				  
              if vj > vo or (vj = vo and lfsr(14) = '1') then 
						atac <= JOG; 
				  else 
						atac <= OPO; 
				  
				  end if;
              estado <= B_ATAQUE;
            elsif acao_j = AJ_GOLPE then
              restam <= 1;  atac <= JOG;  estado <= B_ATAQUE;
            elsif acao_o = AO_GOLPE then
              restam <= 1;  atac <= OPO;  estado <= B_ATAQUE;
            else
              estado <= B_VEN_J;
            end if;

          -- sono / paralisia
          when B_ATAQUE =>
            if atac = JOG then pa := pk_de(JOG, cj); st_a := st_jr(cj);
            else
					pa := pk_de(OPO, co); st_a := st_or(co); 
					end if;
            
				if st_a = ST_SONO then
              if (atac = JOG and sono_j(cj) > 0) or (atac = OPO and sono_o(co) > 0) then
                if atac = JOG then 
							sono_j(cj) <= sono_j(cj) - 1; 
					 else 
							sono_o(co) <= sono_o(co) - 1; 
				
					 end if;
           
					 nome_msg(pa, atac, M_DORMINDO, B_FIM_ATAQUE);
              else
                if atac = JOG then 
							st_jr(cj) <= ST_NENHUM; 
					 
					 else 
							st_or(co) <= ST_NENHUM; 
					 
					 end if;
					 
                nome_msg(pa, atac, M_ACORDOU, B_ATAQUE2);
              end if;
            elsif st_a = ST_PAR and lfsr(21 downto 20) = "00" then
              nome_msg(pa, atac, M_NAO_MOVE, B_FIM_ATAQUE);
            else
              estado <= B_ATAQUE2;
            end if;

          -- o golpe em si
          when B_ATAQUE2 =>
            if atac = JOG then
              pa := pk_de(JOG, cj); pd := pk_de(OPO, co); g := g_jog;
            else
              pa := pk_de(OPO, co); pd := pk_de(JOG, cj); g := g_opo;
            end if;
            pedir(TL_USOU, pa, g, atac, 0);                        -- "X USOU Y!"
            ef_golpe <= t_efeito'pos(GOLPES(pa, g).efeito);
            critico <= '0';  efet <= 2;  sec <= '0';
				
            if to_integer(unsigned(lfsr(23 downto 16))) >= GOLPES(pa, g).precisao then
              errou  <= '1';                                       -- errou
              volta  <= B_FIM_ATAQUE;
              estado <= B_ACERTO;
				  
            elsif GOLPES(pa, g).so_status then
              errou  <= '0';                                       -- golpe de status
              volta  <= B_FIM_ATAQUE;
              estado <= B_ACERTO;
            else
				
              ent := TAB_DANO(pa, g, pd);
              d := (ent.dano * (224 + to_integer(unsigned(lfsr(4 downto 0))))) / 256;
              
				  if lfsr(9 downto 6) = "0000" then
                d := d * 2;
                critico <= '1';
              end if;
				  
              if d = 0 then 
						d := 1; 
				  end if;
				  
              if atac = JOG then 
						hpd := hp_o(co); 
				  else 
						hpd := hp_j(cj); 
				  end if;
				  
              if d > hpd then d := hpd; end if;
              dano <= d;
              efet <= ent.efet;
              -- efeito secundario (ex.: Thunder 30% paralisia)
              if GOLPES(pa, g).efeito /= EF_NENHUM and
                 to_integer(unsigned(lfsr(15 downto 8))) < GOLPES(pa, g).chance then
                sec <= '1';
              end if;
              div_cnt <= (others => '0');
              estado <= B_DRENO;
            end if;

          -- errou, ou golpe de status: espera o Z na "USOU" e mostra o resultado
          when B_ACERTO =>
            if z_pend = '1' then
				
					if atac = JOG then 
						pd := pk_de(OPO, co); st_d := st_or(co);
					else               
						pd := pk_de(JOG, cj); st_d := st_jr(cj); 
					end if;
				
              if errou = '1' then
                frase(M_ERROU, B_FIM_ATAQUE);
              elsif st_d /= ST_NENHUM then
                frase(M_NADA, B_FIM_ATAQUE);                       -- ja tem status
              else
				  
                if atac = JOG then 
						st_or(co) <= ef_golpe; 
					 else 
						st_jr(cj) <= ef_golpe; 
					 end if;
					 
                if atac = JOG then 
					 
							sono_o(co) <= 1 + to_integer(unsigned(lfsr(1 downto 0))) mod 3;
                else               
							sono_j(cj) <= 1 + to_integer(unsigned(lfsr(1 downto 0))) mod 3; 
					 end if;
					 
                nome_msg(pd, not atac, msg_efeito(ef_golpe), B_FIM_ATAQUE);
              end if;
				  
            end if;

          -- HP descendo 1 ponto por vez (do lado que NAO e "atac")
          when B_DRENO =>
            if dano = 0 then
              volta  <= B_POS_DANO;
              estado <= B_ESPERA_Z;
            else
              div_cnt <= div_cnt + 1;
              if div_cnt(DIV_DRENO) = '1' then
                div_cnt <= (others => '0');
                dano <= dano - 1;
                if atac = JOG then 
						hp_o(co) <= hp_o(co) - 1;
                else               
						hp_j(cj) <= hp_j(cj) - 1; 
					 end if;
              end if;
            end if;

          -- HP subindo 1 ponto por vez (Pocao)
          when B_CURA =>
            if cura = 0 then
              estado <= B_ESPERA_Z;                                -- volta ja definido
            else
              div_cnt <= div_cnt + 1;
              if div_cnt(DIV_DRENO) = '1' then
                div_cnt <= (others => '0');
                cura <= cura - 1;
                if lado_cura = JOG then 
						hp_j(cj) <= hp_j(cj) + 1;
                else                    
						hp_o(co) <= hp_o(co) + 1; 
					 end if;
              end if;
            end if;

          when B_POS_DANO =>
            if atac = JOG then 
					pd := pk_de(OPO, co); hpd := hp_o(co); st_d := st_or(co);
            else               
					pd := pk_de(JOG, cj); hpd := hp_j(cj); st_d := st_jr(cj); 
				end if;
            if critico = '1' then
              critico <= '0';
              frase(M_CRITICO, B_POS_DANO);
            elsif efet = 3 then
              efet <= 2;
              frase(M_SUPER, B_POS_DANO);
            elsif efet = 1 then
              efet <= 2;
              frase(M_POUCO, B_POS_DANO);
            elsif hpd = 0 then
              sec <= '0';
              mostrar(TL_DESMAIOU, pd, 0, not atac, 0, B_DESMAIO);
				  
            elsif sec = '1' then
              sec <= '0';
				  
              if st_d = ST_NENHUM then
                if atac = JOG then 
						st_or(co) <= ef_golpe; 
					 else 
						st_jr(cj) <= ef_golpe; 
					 end if;
					 
                if atac = JOG then 
							sono_o(co) <= 1 + to_integer(unsigned(lfsr(1 downto 0))) mod 3;
                else               
							sono_j(cj) <= 1 + to_integer(unsigned(lfsr(1 downto 0))) mod 3; 
					 end if;
					 
                nome_msg(pd, not atac, msg_efeito(ef_golpe), B_FIM_ATAQUE);
              else
                estado <= B_FIM_ATAQUE;
              end if;
            else
              estado <= B_FIM_ATAQUE;
            end if;

          -- o lado que nao e "atac" desmaiou: entra o outro Pokemon ou acaba
          when B_DESMAIO =>
            if atac = JOG then                                     -- desmaiou o do oponente
              st_or(co) <= ST_NENHUM;
              outro := 1 - co;
              if hp_o(outro) > 0 then
                co <= outro;
                mostrar(TL_ENVIOU, pk_de(OPO, outro), 0, OPO, 0, depois);
              else
                mostrar(TL_VENCEU, 0, 0, JOG, 0, B_FIM);
              end if;
            else                                                   -- desmaiou o do jogador
              st_jr(cj) <= ST_NENHUM;
              outro := 1 - cj;
              if hp_j(outro) > 0 then
                cj <= outro;
                mostrar(TL_VAI, pk_de(JOG, outro), 0, JOG, 0, depois);
              else
                mostrar(TL_PERDEU, 0, 0, JOG, 0, B_FIM);
              end if;
            end if;
            restam <= 0;                                           -- quem desmaiou nao ataca

          when B_FIM_ATAQUE =>
			 
            if restam = 2 then
              restam <= 1;
				  
              atac <= not atac;
              estado <= B_ATAQUE;
            else
              estado <= depois;
            end if;

          -- vwnnw no fim do turno
          when B_VEN_J =>
            depois <= B_VEN_O;
            restam <= 0;
            if st_jr(cj) = ST_VENENO and hp_j(cj) > 0 then
              d := POKEDEX(pk_de(JOG, cj)).dano_veneno;
              if d = 0 then 
						d := 1; 
				  end if;
				  
              if d > hp_j(cj) then d := hp_j(cj); 
				  end if;
				  
              dano <= d;
              atac <= OPO;                                         -- burn baby burn
              critico <= '0';  efet <= 2;  sec <= '0';
              pedir(TL_NOME_MSG, pk_de(JOG, cj), 0, JOG, M_VENENO);
              div_cnt <= (others => '0');
              estado <= B_DRENO;
            else
              estado <= B_VEN_O;
            end if;

          when B_VEN_O =>
            depois <= B_NOVO_TURNO;
            restam <= 0;
            if st_or(co) = ST_VENENO and hp_o(co) > 0 then
              d := POKEDEX(pk_de(OPO, co)).dano_veneno;
				  
              if d = 0 then d := 1; 
				  end if;
              
				  if d > hp_o(co) then d := hp_o(co); 
				  end if;
				  
              dano <= d;
              atac <= JOG;                                         -- o oponente "sofre"
              critico <= '0';  efet <= 2;  sec <= '0';
              pedir(TL_NOME_MSG, pk_de(OPO, co), 0, OPO, M_VENENO);
              div_cnt <= (others => '0');
              estado <= B_DRENO;
            else
				
              estado <= B_NOVO_TURNO;
            end if;

          when B_NOVO_TURNO =>
            pede_r <= '1';                                         -- volta ao menu
            estado <= B_ESPERA_ACAO;

          -- apertando a freneticamente no gameboy para acabar logo
          when B_ESPERA_Z =>
            IF z_pend = '1' then
              z_pend <= '0';
              estado <= volta;
            end if;

          when B_FIM =>                                            -- o trabalho desgraçado
            estado <= B_INICIO;
        end case;
      end if;
    end if;
  end process;

  pede_acao <= pede_r;
  jog_sel   <= '0' when cj = 0 else '1';
  op_sel    <= '0' when co = 0 else '1';
  hp_jog    <= std_logic_vector(to_unsigned(hp_j(cj), 9));
  hp_op     <= std_logic_vector(to_unsigned(hp_o(co), 9));
  st_jog    <= std_logic_vector(to_unsigned(st_jr(cj), 2));
  st_op     <= std_logic_vector(to_unsigned(st_or(co), 2));
  hp_j0     <= std_logic_vector(to_unsigned(hp_j(0), 9));
  hp_j1     <= std_logic_vector(to_unsigned(hp_j(1), 9));
  st_j0     <= std_logic_vector(to_unsigned(st_jr(0), 2));
  st_j1     <= std_logic_vector(to_unsigned(st_jr(1), 2));
  pocoes    <= std_logic_vector(to_unsigned(n_pocao, 2));
  revivers  <= std_logic_vector(to_unsigned(n_reviver, 2));

end architecture;
