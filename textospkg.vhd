
package textospkg is

  constant N_MSG   : natural := 47;
  constant TAM_MSG : natural := 26;

  -- caracteres especiais
  constant C_ESPACO : natural := 0;
  constant C_EXCL   : natural := 1;   -- '!'
  constant C_CURSOR : natural := 30;  -- triangulo do cursor

  constant M_O_QUE_VAI      : natural := 0;
  constant M_FAZER          : natural := 1;
  constant M_LUTAR          : natural := 2;
  constant M_MOCHILA        : natural := 3;
  constant M_POKEMON        : natural := 4;
  constant M_FUGIR          : natural := 5;
  constant M_USOU           : natural := 6;
  constant M_NAO_FUGIR1     : natural := 7;
  constant M_NAO_FUGIR2     : natural := 8;
  constant M_MOCHILA_VAZIA  : natural := 9;
  constant M_VAI            : natural := 10;
  constant M_INIMIGO        : natural := 11;
  constant M_ERROU          : natural := 12;
  constant M_NADA           : natural := 13;
  constant M_CRITICO        : natural := 14;
  constant M_SUPER          : natural := 15;
  constant M_POUCO          : natural := 16;
  constant M_DESMAIOU       : natural := 17;
  constant M_ENVIOU         : natural := 18;
  constant M_NAO_PODE       : natural := 19;
  constant M_VENCEU         : natural := 20;
  constant M_PERDEU         : natural := 21;
  constant M_SEU_TIME       : natural := 22;
  constant M_POCAO          : natural := 23;
  constant M_REVIVER        : natural := 24;
  constant M_DESMAIADO      : natural := 25;
  constant M_EM_CAMPO       : natural := 26;
  constant M_USOU_POCAO     : natural := 27;
  constant M_USOU_REVIVER   : natural := 28;
  constant M_OPO_POCAO      : natural := 29;
  constant M_REVIVIDO       : natural := 30;
  constant M_SEM_ITEM       : natural := 31;
  constant M_HP_CHEIO       : natural := 32;
  constant M_SEM_EFEITO     : natural := 33;
  constant M_ENVENENADO     : natural := 34;
  constant M_ADORMECEU      : natural := 35;
  constant M_PARALISADO     : natural := 36;
  constant M_DORMINDO       : natural := 37;
  constant M_ACORDOU        : natural := 38;
  constant M_NAO_MOVE       : natural := 39;
  constant M_VENENO         : natural := 40;
  constant M_ST_ENV         : natural := 41;
  constant M_ST_DOR         : natural := 42;
  constant M_ST_PAR         : natural := 43;
  constant M_SIGLA_ENV      : natural := 44;
  constant M_SIGLA_DOR      : natural := 45;
  constant M_SIGLA_PAR      : natural := 46;

  -- telas de mensagem pedidas pela batalha (entrada msg_tela do fsm_menu)
  constant TL_USOU      : natural := 0;   -- <NOME> [INIMIGO] USOU / <GOLPE>!
  constant TL_ERROU     : natural := 1;   -- O ATAQUE ERROU!
  constant TL_NADA      : natural := 2;   -- MAS NADA ACONTECEU!
  constant TL_CRITICO   : natural := 3;   -- UM ACERTO CRITICO!
  constant TL_SUPER     : natural := 4;   -- E SUPER EFETIVO!
  constant TL_POUCO     : natural := 5;   -- NAO E MUITO EFETIVO...
  constant TL_DESMAIOU  : natural := 6;   -- <NOME> [INIMIGO] / DESMAIOU!
  constant TL_ENVIOU    : natural := 7;   -- O OPONENTE ENVIOU / <NOME>!
  constant TL_VAI       : natural := 8;   -- VAI, <NOME>!
  constant TL_NAO_PODE  : natural := 9;   -- <NOME> / NAO PODE LUTAR!
  constant TL_VENCEU    : natural := 10;   -- VOCE VENCEU A BATALHA!
  constant TL_PERDEU    : natural := 11;   -- VOCE PERDEU A BATALHA!
  constant TL_FRASE     : natural := 12;   -- MSGS(msg_arg) na linha 1
  constant TL_NOME_MSG  : natural := 13;   -- <NOME> [INIMIGO] / MSGS(msg_arg)

  type t_msg      is array (0 to TAM_MSG-1) of natural range 0 to 63;
  type t_msgs     is array (0 to N_MSG-1) of t_msg;
  type t_msg_tams is array (0 to N_MSG-1) of natural range 0 to TAM_MSG;

  constant MSGS : t_msgs := (
    M_O_QUE_VAI => (47, 0, 49, 53, 37, 0, 54, 33, 41, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- O QUE VAI
	 
    M_FAZER => (38, 33, 58, 37, 50, 31, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- FAZER?
	 
    M_LUTAR => (44, 53, 52, 33, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- LUTAR
	 
    M_MOCHILA => (45, 47, 35, 40, 41, 44, 33, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- MOCHILA
	 
    M_POKEMON => (48, 47, 43, 37, 45, 47, 46, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- POKEMON
	 
	 
    M_FUGIR => (38, 53, 39, 41, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- FUGIR
	 
	 
	 
    M_USOU => (53, 51, 47, 53, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- USOU
	 
	 
    M_NAO_FUGIR1 => (46, 33, 47, 0, 36, 33, 0, 48, 33, 50, 33, 0, 38, 53, 39, 41, 50, 0, 36, 37, 0, 53, 45, 33, 0, 0),  -- NAO DA PARA FUGIR DE UMA
	 
    M_NAO_FUGIR2 => (34, 33, 52, 33, 44, 40, 33, 0, 36, 37, 0, 52, 50, 37, 41, 46, 33, 36, 47, 50, 1, 0, 0, 0, 0, 0),  -- BATALHA DE TREINADOR!
	 
    M_MOCHILA_VAZIA => (33, 0, 45, 47, 35, 40, 41, 44, 33, 0, 37, 51, 52, 33, 0, 54, 33, 58, 41, 33, 14, 0, 0, 0, 0, 0),  -- A MOCHILA ESTA VAZIA.
	 
    M_VAI => (54, 33, 41, 12, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- VAI,
	 
	 
    M_INIMIGO => (41, 46, 41, 45, 41, 39, 47, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- INIMIGO
	 
    M_ERROU => (47, 0, 33, 52, 33, 49, 53, 37, 0, 37, 50, 50, 47, 53, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- O ATAQUE ERROU!
	 
    M_NADA => (45, 33, 51, 0, 46, 33, 36, 33, 0, 33, 35, 47, 46, 52, 37, 35, 37, 53, 1, 0, 0, 0, 0, 0, 0, 0),  -- MAS NADA ACONTECEU!
	 
    M_CRITICO => (53, 45, 0, 33, 35, 37, 50, 52, 47, 0, 35, 50, 41, 52, 41, 35, 47, 1, 0, 0, 0, 0, 0, 0, 0, 0),  -- UM ACERTO CRITICO!
	 
    M_SUPER => (37, 0, 51, 53, 48, 37, 50, 0, 37, 38, 37, 52, 41, 54, 47, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- E SUPER EFETIVO!
	 
    M_POUCO => (46, 33, 47, 0, 37, 0, 45, 53, 41, 52, 47, 0, 37, 38, 37, 52, 41, 54, 47, 14, 14, 14, 0, 0, 0, 0),  -- NAO E MUITO EFETIVO...
	 
    M_DESMAIOU => (36, 37, 51, 45, 33, 41, 47, 53, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- DESMAIOU!
	 
    M_ENVIOU => (47, 0, 47, 48, 47, 46, 37, 46, 52, 37, 0, 37, 46, 54, 41, 47, 53, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- O OPONENTE ENVIOU
	 
	 
    M_NAO_PODE => (46, 33, 47, 0, 48, 47, 36, 37, 0, 44, 53, 52, 33, 50, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- NAO PODE LUTAR!
	 
	 
	 
    M_VENCEU => (54, 47, 35, 37, 0, 54, 37, 46, 35, 37, 53, 0, 33, 0, 34, 33, 52, 33, 44, 40, 33, 1, 0, 0, 0, 0),  -- VOCE VENCEU A BATALHA!
	 
    M_PERDEU => (54, 47, 35, 37, 0, 48, 37, 50, 36, 37, 53, 0, 33, 0, 34, 33, 52, 33, 44, 40, 33, 1, 0, 0, 0, 0),  -- VOCE PERDEU A BATALHA!
	 
    M_SEU_TIME => (51, 37, 53, 0, 52, 41, 45, 37, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- SEU TIME
	 
    M_POCAO => (48, 47, 35, 33, 47, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- POCAO
	 
	 
    M_REVIVER => (50, 37, 54, 41, 54, 37, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- REVIVER
	 
    M_DESMAIADO => (36, 37, 51, 45, 33, 41, 33, 36, 47, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- DESMAIADO
	 
    M_EM_CAMPO => (37, 45, 0, 35, 33, 45, 48, 47, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- EM CAMPO
	 
    M_USOU_POCAO => (54, 47, 35, 37, 0, 53, 51, 47, 53, 0, 53, 45, 33, 0, 48, 47, 35, 33, 47, 1, 0, 0, 0, 0, 0, 0),  -- VOCE USOU UMA POCAO!
	 
    M_USOU_REVIVER => (54, 47, 35, 37, 0, 53, 51, 47, 53, 0, 53, 45, 0, 50, 37, 54, 41, 54, 37, 50, 1, 0, 0, 0, 0, 0),  -- VOCE USOU UM REVIVER!
	 
    M_OPO_POCAO => (47, 0, 47, 48, 47, 46, 37, 46, 52, 37, 0, 53, 51, 47, 53, 0, 53, 45, 33, 0, 48, 47, 35, 33, 47, 1),  -- O OPONENTE USOU UMA POCAO!
	 
    M_REVIVIDO => (38, 47, 41, 0, 50, 37, 54, 41, 54, 41, 36, 47, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- FOI REVIVIDO!
	 
    M_SEM_ITEM => (54, 47, 35, 37, 0, 46, 33, 47, 0, 52, 37, 45, 0, 37, 51, 51, 37, 0, 41, 52, 37, 45, 1, 0, 0, 0),  -- VOCE NAO TEM ESSE ITEM!
	 
    M_HP_CHEIO => (47, 0, 40, 48, 0, 42, 33, 0, 37, 51, 52, 33, 0, 35, 40, 37, 41, 47, 1, 0, 0, 0, 0, 0, 0, 0),  -- O HP JA ESTA CHEIO!
	 
    M_SEM_EFEITO => (46, 33, 47, 0, 52, 37, 50, 41, 33, 0, 37, 38, 37, 41, 52, 47, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- NAO TERIA EFEITO.
	 
    M_ENVENENADO => (38, 47, 41, 0, 37, 46, 54, 37, 46, 37, 46, 33, 36, 47, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- FOI ENVENENADO!
	 
    M_ADORMECEU => (33, 36, 47, 50, 45, 37, 35, 37, 53, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- ADORMECEU!
	 
    M_PARALISADO => (38, 41, 35, 47, 53, 0, 48, 33, 50, 33, 44, 41, 51, 33, 36, 47, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- FICOU PARALISADO!
	 
    M_DORMINDO => (37, 51, 52, 33, 0, 36, 47, 50, 45, 41, 46, 36, 47, 14, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- ESTA DORMINDO.
	 
    M_ACORDOU => (33, 35, 47, 50, 36, 47, 53, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- ACORDOU!
	 
    M_NAO_MOVE => (48, 33, 50, 33, 44, 41, 51, 33, 36, 47, 12, 0, 46, 33, 47, 0, 51, 37, 0, 45, 47, 54, 37, 1, 0, 0),  -- PARALISADO, NAO SE MOVE!
	 
    M_VENENO => (51, 47, 38, 50, 37, 53, 0, 35, 47, 45, 0, 47, 0, 54, 37, 46, 37, 46, 47, 1, 0, 0, 0, 0, 0, 0),  -- SOFREU COM O VENENO!
	 
    M_ST_ENV => (37, 46, 54, 37, 46, 37, 46, 33, 36, 47, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- ENVENENADO
	 
    M_ST_DOR => (36, 47, 50, 45, 41, 46, 36, 47, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- DORMINDO
	 
    M_ST_PAR => (48, 33, 50, 33, 44, 41, 51, 33, 36, 47, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- PARALISADO
	 
	 
    M_SIGLA_ENV => (37, 46, 54, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- ENV
	 
    M_SIGLA_DOR => (36, 47, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0),  -- DOR
	 
    M_SIGLA_PAR => (48, 33, 50, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0)   -- PAR
  );

  constant MSG_TAM : t_msg_tams := (M_O_QUE_VAI => 9, M_FAZER => 6, M_LUTAR => 5, M_MOCHILA => 7, M_POKEMON => 7, M_FUGIR => 5, M_USOU => 4, M_NAO_FUGIR1 => 24, M_NAO_FUGIR2 => 21, M_MOCHILA_VAZIA => 21, M_VAI => 4, M_INIMIGO => 7, M_ERROU => 15, M_NADA => 19, M_CRITICO => 18, M_SUPER => 16, M_POUCO => 22, M_DESMAIOU => 9, M_ENVIOU => 17, M_NAO_PODE => 15, M_VENCEU => 22, M_PERDEU => 22, M_SEU_TIME => 8, M_POCAO => 5, M_REVIVER => 7, M_DESMAIADO => 9, M_EM_CAMPO => 8, M_USOU_POCAO => 20, M_USOU_REVIVER => 21, M_OPO_POCAO => 26, M_REVIVIDO => 13, M_SEM_ITEM => 23, M_HP_CHEIO => 19, M_SEM_EFEITO => 17, M_ENVENENADO => 15, M_ADORMECEU => 10, M_PARALISADO => 17, M_DORMINDO => 14, M_ACORDOU => 8, M_NAO_MOVE => 24, M_VENENO => 20, M_ST_ENV => 10, M_ST_DOR => 8, M_ST_PAR => 10, M_SIGLA_ENV => 3, M_SIGLA_DOR => 3, M_SIGLA_PAR => 3);

end package textospkg;
